package handlers

import (
	"encoding/json"
	"fleet-management/internal/database"
	"fleet-management/internal/models"
	"fleet-management/internal/services"
	"fleet-management/internal/websocket"
	"net/http"
	"time"

	"github.com/gin-gonic/gin"
)

type TelemetryHandler struct {
	tripSvc  *services.TripService
	alertSvc *services.AlertService
}

func NewTelemetryHandler(tripSvc *services.TripService, alertSvc *services.AlertService) *TelemetryHandler {
	return &TelemetryHandler{tripSvc: tripSvc, alertSvc: alertSvc}
}

// Ingest receives raw telemetry from devices
func (h *TelemetryHandler) Ingest(c *gin.Context) {
	var payload models.TelemetryData
	if err := c.ShouldBindJSON(&payload); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse("Invalid telemetry payload: "+err.Error()))
		return
	}

	db := database.GetDB()

	// Resolve vehicle directly by IMEI
	var vehicle models.Vehicle
	if err := db.Where("imei = ? AND deleted_at IS NULL", payload.IMEI).First(&vehicle).Error; err == nil {
		payload.VehicleID = &vehicle.ID
	}

	// Also track device for last_seen_at updates
	var device models.Device
	if err := db.Where("imei = ?", payload.IMEI).First(&device).Error; err == nil {
		payload.DeviceID = &device.ID
	}

	// Store raw JSON
	rawBytes, _ := json.Marshal(payload)
	payload.RawData = models.JSON(rawBytes)

	if payload.Timestamp.IsZero() {
		payload.Timestamp = time.Now().UTC()
	}

	if err := db.Create(&payload).Error; err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to store telemetry"))
		return
	}

	// Update last position cache and process trip detection (synchronous — order matters)
	if payload.VehicleID != nil {
		updateLastPosition(db, payload)
		h.tripSvc.ProcessTelemetry(&payload, *payload.VehicleID)
		go h.alertSvc.EvaluateTelemetry(&payload)
	}

	// Broadcast to WebSocket clients
	go func() {
		if payload.VehicleID != nil {
			wsMsg, _ := json.Marshal(map[string]interface{}{
				"type":       "telemetry",
				"vehicle_id": *payload.VehicleID,
				"data":       payload,
			})
			websocket.Hub.Broadcast(wsMsg)
		}
	}()

	c.JSON(http.StatusOK, models.MessageResponse("Telemetry received"))
}

// IngestBatch handles batch telemetry from devices
func (h *TelemetryHandler) IngestBatch(c *gin.Context) {
	var payloads []models.TelemetryData
	if err := c.ShouldBindJSON(&payloads); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}

	db := database.GetDB()
	for i := range payloads {
		// Resolve vehicle directly by IMEI
		var vehicle models.Vehicle
		if err := db.Where("imei = ? AND deleted_at IS NULL", payloads[i].IMEI).First(&vehicle).Error; err == nil {
			payloads[i].VehicleID = &vehicle.ID
		}
		// Also track device for last_seen_at updates
		var device models.Device
		if err := db.Where("imei = ?", payloads[i].IMEI).First(&device).Error; err == nil {
			payloads[i].DeviceID = &device.ID
		}
		if payloads[i].Timestamp.IsZero() {
			payloads[i].Timestamp = time.Now().UTC()
		}
	}

	if err := db.CreateInBatches(&payloads, 100).Error; err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to store batch telemetry"))
		return
	}

	// Update last positions and process trip detection (synchronous — order matters)
	for i := range payloads {
		if payloads[i].VehicleID != nil {
			updateLastPosition(db, payloads[i])
			h.tripSvc.ProcessTelemetry(&payloads[i], *payloads[i].VehicleID)
			go h.alertSvc.EvaluateTelemetry(&payloads[i])
		}
	}

	c.JSON(http.StatusOK, models.SuccessResponse(gin.H{"ingested": len(payloads)}))
}

func (h *TelemetryHandler) GetLatest(c *gin.Context) {
	vehicleID := c.Param("vehicle_id")
	db := database.GetDB()

	var pos models.VehicleLastPosition
	if err := db.Where("vehicle_id = ?", vehicleID).First(&pos).Error; err != nil {
		c.JSON(http.StatusNotFound, models.ErrorResponse("No position data found"))
		return
	}

	c.JSON(http.StatusOK, models.SuccessResponse(pos))
}

func (h *TelemetryHandler) GetAllLatest(c *gin.Context) {
	db := database.GetDB()

	type VehiclePosition struct {
		models.VehicleLastPosition
		VehicleName string `json:"vehicle_name"`
		RegNumber   string `json:"registration_number"`
	}

	var positions []VehiclePosition
	db.Table("vehicle_last_positions vlp").
		Select("vlp.*, v.name as vehicle_name, v.registration_number").
		Joins("JOIN vehicles v ON v.id = vlp.vehicle_id").
		Where("v.deleted_at IS NULL").
		Find(&positions)

	c.JSON(http.StatusOK, models.SuccessResponse(positions))
}

func updateLastPosition(_ interface{}, t models.TelemetryData) {
	if t.VehicleID == nil {
		return
	}

	db2 := database.GetDB()
	// Resolve best odometer value: TotalOdometerM is the DB column;
	// OdometerM is a JSON-only legacy field some devices send.
	odometer := t.TotalOdometerM
	if odometer == 0 && t.OdometerM != 0 {
		odometer = t.OdometerM
	}

	pos := models.VehicleLastPosition{
		VehicleID:         *t.VehicleID,
		IMEI:              t.IMEI,
		Latitude:          t.Latitude,
		Longitude:         t.Longitude,
		AltitudeM:         t.AltitudeM,
		AngleDeg:          t.AngleDeg, // AngleDeg now reads from heading_deg column
		SpeedKmh:          t.SpeedKmh,
		Ignition:          bool(t.Ignition),
		Movement:          bool(t.Movement),
		GsmSignal:         t.GsmSignal,
		ExternalVoltageMv: int(t.ExternalVoltageV * 1000), // DB stores volts → convert to mv
		BatteryVoltageMv:  int(t.BatteryVoltageV * 1000),  // DB stores volts → convert to mv
		OdometerM:         odometer,
		Satellites:        t.Satellites,
		Timestamp:         t.Timestamp.UTC(),
		UpdatedAt:         time.Now().UTC(),
	}

	db2.Save(&pos)

	// Update vehicle odometer
	if odometer > 0 {
		db2.Model(&models.Vehicle{}).Where("id = ?", *t.VehicleID).Update("odometer_m", odometer)
	}

	// Update device last seen
	if t.DeviceID != nil {
		db2.Model(&models.Device{}).Where("id = ?", *t.DeviceID).Update("last_seen_at", t.Timestamp)
	}
}
