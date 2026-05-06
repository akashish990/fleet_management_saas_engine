package handlers

import (
	"fleet-management/internal/api/middleware"
	"fleet-management/internal/database"
	"fleet-management/internal/models"
	"log"
	"math"
	"net/http"
	"strconv"
	"time"

	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
)

type VehicleHandler struct{}

func NewVehicleHandler() *VehicleHandler { return &VehicleHandler{} }

func (h *VehicleHandler) List(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)

	db := database.GetDB()
	query := db.Preload("Device").Preload("Vendor")

	if !isAdmin {
		query = query.Where("user_id = ? AND deleted_at IS NULL", userID)
	} else {
		query = query.Where("deleted_at IS NULL").Preload("User")
	}

	// Filters
	if status := c.Query("status"); status != "" {
		query = query.Where("status = ?", status)
	}
	if vehicleType := c.Query("type"); vehicleType != "" {
		query = query.Where("vehicle_type = ?", vehicleType)
	}
	if search := c.Query("search"); search != "" {
		query = query.Where("name LIKE ? OR registration_number LIKE ? OR vin LIKE ?",
			"%"+search+"%", "%"+search+"%", "%"+search+"%")
	}

	page, _ := strconv.Atoi(c.DefaultQuery("page", "1"))
	pageSize, _ := strconv.Atoi(c.DefaultQuery("page_size", "20"))
	if page < 1 {
		page = 1
	}
	if pageSize > 100 {
		pageSize = 100
	}

	var total int64
	query.Model(&models.Vehicle{}).Count(&total)

	var vehicles []models.Vehicle
	query.Offset((page - 1) * pageSize).Limit(pageSize).Order("created_at DESC").Find(&vehicles)

	// Attach last positions and driver names in bulk
	if len(vehicles) > 0 {
		vids := make([]uint, len(vehicles))
		for i, v := range vehicles {
			vids[i] = v.ID
		}

		// Bulk-load active driver assignments
		type driverRow struct {
			VehicleID  uint   `gorm:"column:vehicle_id"`
			DriverID   uint   `gorm:"column:driver_id"`
			DriverName string `gorm:"column:driver_name"`
		}
		var driverRows []driverRow
		db.Raw(`SELECT dva.vehicle_id, d.id as driver_id,
				CONCAT(d.first_name, ' ', d.last_name) as driver_name
			FROM driver_vehicle_assignments dva
			JOIN drivers d ON d.id = dva.driver_id
			WHERE dva.vehicle_id IN ? AND dva.is_active = true`, vids).Scan(&driverRows)
		driverMap := make(map[uint]driverRow)
		for _, r := range driverRows {
			driverMap[r.VehicleID] = r
		}

		for i := range vehicles {
			if r, ok := driverMap[vehicles[i].ID]; ok {
				vehicles[i].DriverName = r.DriverName
				vehicles[i].AssignedDriverID = &r.DriverID
			}
			var pos models.VehicleLastPosition
			if err := db.Where("vehicle_id = ?", vehicles[i].ID).First(&pos).Error; err == nil {
				attachIgnitionOnTelemetryFallbacks(&pos, vehicles[i].IMEI)
				vehicles[i].LastPosition = &pos
			}
		}
	}

	c.JSON(http.StatusOK, models.SuccessResponse(models.PaginatedResponse{
		Data:       vehicles,
		Total:      total,
		Page:       page,
		PageSize:   pageSize,
		TotalPages: int((total + int64(pageSize) - 1) / int64(pageSize)),
	}))
}

func (h *VehicleHandler) Get(c *gin.Context) {
	id := c.Param("id")
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)

	db := database.GetDB()
	var vehicle models.Vehicle
	query := db.Preload("Device").Preload("Vendor").Preload("User")

	if isAdmin {
		query = query.Where("id = ? AND deleted_at IS NULL", id)
	} else {
		query = query.Where("id = ? AND user_id = ? AND deleted_at IS NULL", id, userID)
	}

	if err := query.First(&vehicle).Error; err != nil {
		c.JSON(http.StatusNotFound, models.ErrorResponse("Vehicle not found"))
		return
	}

	var pos models.VehicleLastPosition
	if err := db.Where("vehicle_id = ?", vehicle.ID).First(&pos).Error; err == nil {
		attachIgnitionOnTelemetryFallbacks(&pos, vehicle.IMEI)
		vehicle.LastPosition = &pos
	}

	c.JSON(http.StatusOK, models.SuccessResponse(vehicle))
}

func (h *VehicleHandler) Create(c *gin.Context) {
	userID := middleware.GetUserID(c)

	var vehicle models.Vehicle
	if err := c.ShouldBindJSON(&vehicle); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}

	vehicle.UUID = uuid.New().String()
	// Always set UserID — admin can override it via JSON, but must not be 0
	if vehicle.UserID == 0 {
		vehicle.UserID = userID
	}

	db := database.GetDB()
	if err := db.Create(&vehicle).Error; err != nil {
		log.Printf("[ERROR] Create vehicle: %v", err)
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to create vehicle: "+err.Error()))
		return
	}

	c.JSON(http.StatusCreated, models.SuccessResponse(vehicle))
}

func (h *VehicleHandler) Update(c *gin.Context) {
	id := c.Param("id")
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)

	db := database.GetDB()
	var vehicle models.Vehicle

	if isAdmin {
		db.Where("id = ? AND deleted_at IS NULL", id).First(&vehicle)
	} else {
		db.Where("id = ? AND user_id = ? AND deleted_at IS NULL", id, userID).First(&vehicle)
	}

	if vehicle.ID == 0 {
		c.JSON(http.StatusNotFound, models.ErrorResponse("Vehicle not found"))
		return
	}

	if err := c.ShouldBindJSON(&vehicle); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}

	if err := db.Save(&vehicle).Error; err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to update vehicle"))
		return
	}

	c.JSON(http.StatusOK, models.SuccessResponse(vehicle))
}

func (h *VehicleHandler) Delete(c *gin.Context) {
	id := c.Param("id")
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)

	db := database.GetDB()
	query := db.Where("deleted_at IS NULL")
	if !isAdmin {
		query = query.Where("user_id = ?", userID)
	}

	result := query.Where("id = ?", id).Delete(&models.Vehicle{})
	if result.RowsAffected == 0 {
		c.JSON(http.StatusNotFound, models.ErrorResponse("Vehicle not found"))
		return
	}

	c.JSON(http.StatusOK, models.MessageResponse("Vehicle deleted successfully"))
}

func (h *VehicleHandler) GetStats(c *gin.Context) {
	id := c.Param("id")
	userID := middleware.GetUserID(c)

	db := database.GetDB()
	var vehicle models.Vehicle
	if err := db.Where("id = ? AND user_id = ? AND deleted_at IS NULL", id, userID).First(&vehicle).Error; err != nil {
		c.JSON(http.StatusNotFound, models.ErrorResponse("Vehicle not found"))
		return
	}

	var stats struct {
		TotalTrips      int64   `json:"total_trips"`
		TotalDistanceKm float64 `json:"total_distance_km"`
		TotalDurationH  float64 `json:"total_duration_h"`
		MaxSpeed        int16   `json:"max_speed_kmh"`
		AvgSpeed        float64 `json:"avg_speed_kmh"`
		IdleTimeH       float64 `json:"idle_time_h"`
		OverspeedCount  int64   `json:"overspeed_count"`
	}

	db.Model(&models.Trip{}).Where("vehicle_id = ? AND status = 'completed'", vehicle.ID).Count(&stats.TotalTrips)
	db.Model(&models.Trip{}).Where("vehicle_id = ? AND status = 'completed'", vehicle.ID).
		Select("COALESCE(SUM(distance_m)/1000,0) as total_distance_km, COALESCE(SUM(duration_seconds)/3600,0) as total_duration_h, COALESCE(MAX(max_speed_kmh),0) as max_speed, COALESCE(AVG(avg_speed_kmh),0) as avg_speed, COALESCE(SUM(idle_time_seconds)/3600,0) as idle_time_h, COALESCE(SUM(overspeed_count),0) as overspeed_count").
		Scan(&stats)

	c.JSON(http.StatusOK, models.SuccessResponse(stats))
}

func (h *VehicleHandler) GetHistory(c *gin.Context) {
	id := c.Param("id")
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)
	db := database.GetDB()

	var vehicle models.Vehicle
	vehicleQuery := db.Preload("Device").Preload("Vendor").Where("id = ? AND deleted_at IS NULL", id)
	if !isAdmin {
		vehicleQuery = vehicleQuery.Where("user_id = ?", userID)
	}
	if err := vehicleQuery.First(&vehicle).Error; err != nil {
		c.JSON(http.StatusNotFound, models.ErrorResponse("Vehicle not found"))
		return
	}

	end := time.Now()
	start := end.Add(-24 * time.Hour)
	if q := c.Query("from"); q != "" {
		if parsed, err := time.Parse(time.RFC3339, q); err == nil {
			start = parsed
		} else if parsed, err := time.Parse("2006-01-02", q); err == nil {
			start = parsed
		}
	}
	if q := c.Query("to"); q != "" {
		if parsed, err := time.Parse(time.RFC3339, q); err == nil {
			end = parsed
		} else if parsed, err := time.Parse("2006-01-02", q); err == nil {
			end = parsed.Add(24*time.Hour - time.Second)
		}
	}
	if end.Before(start) {
		start, end = end, start
	}

	var telemetry []models.TelemetryData
	limit, _ := strconv.Atoi(c.DefaultQuery("limit", "10000"))
	if limit < 100 {
		limit = 100
	}
	if limit > 20000 {
		limit = 20000
	}
	// telemetry_data has no vehicle_id column — resolve via IMEI
	if vehicle.IMEI != "" {
		db.Where("imei = ? AND timestamp BETWEEN ? AND ?", vehicle.IMEI, start, end).
			Order("timestamp ASC").
			Limit(limit).
			Find(&telemetry)
	}

	var alerts []models.AlertNotification
	db.Where("vehicle_id = ? AND triggered_at BETWEEN ? AND ?", vehicle.ID, start, end).
		Order("triggered_at ASC").
		Limit(500).
		Find(&alerts)

	var lastPosition models.VehicleLastPosition
	if err := db.Where("vehicle_id = ?", vehicle.ID).First(&lastPosition).Error; err == nil {
		vehicle.LastPosition = &lastPosition
	}

	type HistoryPoint struct {
		ID          uint      `json:"id"`
		Timestamp   time.Time `json:"timestamp"`
		Latitude    float64   `json:"latitude"`
		Longitude   float64   `json:"longitude"`
		SpeedKmh    int16     `json:"speed_kmh"`
		Ignition    bool      `json:"ignition"`
		Movement    bool      `json:"movement"`
		AngleDeg    int16     `json:"angle_deg"`
		Satellites  int8      `json:"satellites"`
		GsmSignal   int8      `json:"gsm_signal"`
		ExternalMv  int       `json:"external_voltage_mv"`
		BatteryMv   int       `json:"battery_voltage_mv"`
		OdometerM   int64     `json:"odometer_m"`
		EventIoName string    `json:"event_io_name"`
	}

	points := make([]HistoryPoint, 0, len(telemetry))
	var distanceKm float64
	var travelSeconds int64
	var stoppedSeconds int64
	var idleSeconds int64
	var maxSpeed int16
	var lastValid *HistoryPoint

	for _, row := range telemetry {
		rowOdometer := row.TotalOdometerM
		if rowOdometer == 0 && row.OdometerM != 0 {
			rowOdometer = row.OdometerM
		}
		point := HistoryPoint{
			ID:          row.ID,
			Timestamp:   row.Timestamp,
			Latitude:    row.Latitude,
			Longitude:   row.Longitude,
			SpeedKmh:    row.SpeedKmh,
			Ignition:    bool(row.Ignition),
			Movement:    bool(row.Movement),
			AngleDeg:    row.AngleDeg, // reads heading_deg via column tag
			Satellites:  row.Satellites,
			GsmSignal:   row.GsmSignal,
			ExternalMv:  int(row.ExternalVoltageV * 1000), // convert volts → mv
			BatteryMv:   int(row.BatteryVoltageV * 1000),  // convert volts → mv
			OdometerM:   rowOdometer,
			EventIoName: row.EventIoName,
		}
		if point.Latitude == 0 && point.Longitude == 0 {
			continue
		}
		if point.SpeedKmh > maxSpeed {
			maxSpeed = point.SpeedKmh
		}
		if lastValid != nil {
			delta := int64(point.Timestamp.Sub(lastValid.Timestamp).Seconds())
			if delta < 0 {
				delta = 0
			}
			if delta > 600 {
				delta = 600
			}
			if lastValid.Movement && lastValid.SpeedKmh > 0 {
				travelSeconds += delta
				distanceKm += haversineKm(lastValid.Latitude, lastValid.Longitude, point.Latitude, point.Longitude)
			} else if lastValid.Ignition {
				idleSeconds += delta
			} else {
				stoppedSeconds += delta
			}
		}
		points = append(points, point)
		lastValid = &points[len(points)-1]
	}

	var startLocation any
	var endLocation any
	if len(points) > 0 {
		startLocation = points[0]
		endLocation = points[len(points)-1]
	}

	response := gin.H{
		"vehicle": vehicle,
		"range": gin.H{
			"from": start,
			"to":   end,
		},
		"points": points,
		"alerts": alerts,
		"summary": gin.H{
			"point_count":     len(points),
			"alert_count":     len(alerts),
			"distance_km":     math.Round(distanceKm*100) / 100,
			"travel_seconds":  travelSeconds,
			"stopped_seconds": stoppedSeconds,
			"idle_seconds":    idleSeconds,
			"max_speed_kmh":   maxSpeed,
			"start_location":  startLocation,
			"end_location":    endLocation,
			"has_more_points": len(telemetry) == limit,
		},
	}

	c.JSON(http.StatusOK, models.SuccessResponse(response))
}

func attachIgnitionOnTelemetryFallbacks(pos *models.VehicleLastPosition, imei string) {
	if pos == nil || imei == "" {
		return
	}

	var row struct {
		FuelLevelPct     *float64
		ExternalVoltageV *float64
	}

	if err := database.GetDB().Raw(`
		SELECT
			td.obd_fuel_level_pct AS fuel_level_pct,
			td.external_voltage_v AS external_voltage_v
		FROM telemetry_data td
		WHERE td.imei = ?
		  AND td.ignition = 1
		  AND (
			td.obd_fuel_level_pct IS NOT NULL
			OR td.external_voltage_v IS NOT NULL
		  )
		ORDER BY td.timestamp DESC
		LIMIT 1`, imei).Scan(&row).Error; err != nil {
		return
	}

	if row.FuelLevelPct != nil {
		pos.FuelLevelPct = row.FuelLevelPct
		pos.FuelSource = "latest_ignition_on_telemetry"
	}
	if row.ExternalVoltageV != nil {
		pos.VehicleBatteryVoltage = row.ExternalVoltageV
		pos.VehicleBatteryVoltageSource = "latest_ignition_on_telemetry"
	}
}

func haversineKm(lat1, lon1, lat2, lon2 float64) float64 {
	const earthRadiusKm = 6371.0
	toRadians := func(degrees float64) float64 { return degrees * math.Pi / 180 }
	dLat := toRadians(lat2 - lat1)
	dLon := toRadians(lon2 - lon1)
	rLat1 := toRadians(lat1)
	rLat2 := toRadians(lat2)
	a := math.Sin(dLat/2)*math.Sin(dLat/2) + math.Cos(rLat1)*math.Cos(rLat2)*math.Sin(dLon/2)*math.Sin(dLon/2)
	return earthRadiusKm * 2 * math.Atan2(math.Sqrt(a), math.Sqrt(1-a))
}

func (h *VehicleHandler) AssignDevice(c *gin.Context) {
	id := c.Param("id")

	var req struct {
		DeviceID *uint `json:"device_id"`
	}
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}

	db := database.GetDB()
	if err := db.Model(&models.Vehicle{}).Where("id = ?", id).Update("device_id", req.DeviceID).Error; err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to assign device"))
		return
	}

	vehicleID, _ := strconv.ParseUint(id, 10, 64)

	if req.DeviceID != nil {
		// Copy the device IMEI onto the vehicle so telemetry can resolve it
		var device models.Device
		if err := db.Where("id = ?", *req.DeviceID).First(&device).Error; err == nil && device.IMEI != "" {
			db.Model(&models.Vehicle{}).Where("id = ?", id).Update("imei", device.IMEI)
			// Backfill last position from existing telemetry for this IMEI
			backfillLastPosition(nil, uint(vehicleID), device.IMEI)
		}
	} else {
		// Unassigning device — clear the IMEI
		db.Model(&models.Vehicle{}).Where("id = ?", id).Update("imei", "")
	}

	c.JSON(http.StatusOK, models.MessageResponse("Device assigned successfully"))
}

// GetDriverInfo returns the registration number and currently assigned driver name for a vehicle.
// Used by the expense form to auto-populate vehicle details on selection.
func (h *VehicleHandler) GetDriverInfo(c *gin.Context) {
	id := c.Param("id")
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)
	db := database.GetDB()

	var vehicle models.Vehicle
	q := db.Where("deleted_at IS NULL")
	if !isAdmin {
		q = q.Where("id = ? AND user_id = ?", id, userID)
	} else {
		q = q.Where("id = ?", id)
	}
	if err := q.First(&vehicle).Error; err != nil {
		c.JSON(http.StatusNotFound, models.ErrorResponse("Vehicle not found"))
		return
	}

	driverName := ""
	var assignment models.DriverVehicleAssignment
	if err := db.Where("vehicle_id = ? AND is_active = ?", vehicle.ID, true).First(&assignment).Error; err == nil {
		var driver models.Driver
		if err := db.Where("id = ?", assignment.DriverID).First(&driver).Error; err == nil {
			driverName = driver.FullName()
		}
	}

	var driverID *uint
	if assignment.DriverID != 0 {
		driverID = &assignment.DriverID
	}
	c.JSON(http.StatusOK, models.SuccessResponse(gin.H{
		"registration_number": vehicle.RegistrationNumber,
		"driver_name":         driverName,
		"driver_id":           driverID,
	}))
}

// backfillLastPosition seeds vehicle_last_positions with the most recent telemetry
// row for the given IMEI. Called after a device is assigned so the live map
// shows the vehicle immediately without waiting for the next live packet.
func backfillLastPosition(_ interface{}, vehicleID uint, imei string) {
	gdb := database.GetDB()

	var row struct {
		Latitude         float64
		Longitude        float64
		AltitudeM        int16
		HeadingDeg       int16
		SpeedKmh         int16
		Ignition         int8
		Movement         int8
		GsmSignal        int8
		ExternalVoltageV float32
		BatteryVoltageV  float32
		TotalOdometerM   int64
		Satellites       int8
		Timestamp        time.Time
	}

	err := gdb.Raw(`
		SELECT latitude, longitude, altitude_m, heading_deg, speed_kmh,
		       ignition, movement, gsm_signal,
		       COALESCE(external_voltage_v, 0) AS external_voltage_v,
		       COALESCE(battery_voltage_v, 0)  AS battery_voltage_v,
		       COALESCE(total_odometer_m, 0)   AS total_odometer_m,
		       COALESCE(satellites, 0)         AS satellites,
		       timestamp
		FROM telemetry_data
		WHERE imei = ?
		ORDER BY timestamp DESC
		LIMIT 1`, imei).Scan(&row).Error

	if err != nil || row.Timestamp.IsZero() {
		return
	}

	pos := models.VehicleLastPosition{
		VehicleID:         vehicleID,
		IMEI:              imei,
		Latitude:          row.Latitude,
		Longitude:         row.Longitude,
		AltitudeM:         row.AltitudeM,
		AngleDeg:          row.HeadingDeg,
		SpeedKmh:          row.SpeedKmh,
		Ignition:          row.Ignition == 1,
		Movement:          row.Movement == 1,
		GsmSignal:         row.GsmSignal,
		ExternalVoltageMv: int(row.ExternalVoltageV * 1000),
		BatteryVoltageMv:  int(row.BatteryVoltageV * 1000),
		OdometerM:         row.TotalOdometerM,
		Satellites:        row.Satellites,
		Timestamp:         row.Timestamp.UTC(),
		UpdatedAt:         time.Now().UTC(),
	}

	gdb.Save(&pos)
}
