package handlers

import (
	"fleet-management/internal/api/middleware"
	"fleet-management/internal/database"
	"fleet-management/internal/models"
	"net/http"
	"strconv"
	"time"

	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
)

type TripHandler struct{}

func NewTripHandler() *TripHandler { return &TripHandler{} }

func (h *TripHandler) List(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)

	db := database.GetDB()
	query := db.Preload("Vehicle").Preload("Driver")

	if !isAdmin {
		query = query.Where("user_id = ?", userID)
	}

	if vehicleID := c.Query("vehicle_id"); vehicleID != "" {
		query = query.Where("vehicle_id = ?", vehicleID)
	}
	if driverID := c.Query("driver_id"); driverID != "" {
		query = query.Where("driver_id = ?", driverID)
	}
	if status := c.Query("status"); status != "" {
		query = query.Where("status = ?", status)
	}
	if dateFrom := c.Query("date_from"); dateFrom != "" {
		query = query.Where("start_timestamp >= ?", dateFrom)
	}
	if dateTo := c.Query("date_to"); dateTo != "" {
		if len(dateTo) == 10 {
			dateTo = dateTo + " 23:59:59"
		}
		query = query.Where("start_timestamp <= ?", dateTo)
	}

	page, _ := strconv.Atoi(c.DefaultQuery("page", "1"))
	pageSize, _ := strconv.Atoi(c.DefaultQuery("page_size", "20"))
	if page < 1 {
		page = 1
	}

	var total int64
	query.Model(&models.Trip{}).Count(&total)

	var trips []models.Trip
	query.Offset((page - 1) * pageSize).Limit(pageSize).Order("start_timestamp DESC").Find(&trips)

	c.JSON(http.StatusOK, models.SuccessResponse(models.PaginatedResponse{
		Data:       trips,
		Total:      total,
		Page:       page,
		PageSize:   pageSize,
		TotalPages: int((total + int64(pageSize) - 1) / int64(pageSize)),
	}))
}

func (h *TripHandler) Get(c *gin.Context) {
	id := c.Param("id")
	db := database.GetDB()

	var trip models.Trip
	if err := db.Preload("Vehicle").Preload("Driver").Where("id = ?", id).First(&trip).Error; err != nil {
		c.JSON(http.StatusNotFound, models.ErrorResponse("Trip not found"))
		return
	}

	c.JSON(http.StatusOK, models.SuccessResponse(trip))
}

func (h *TripHandler) Create(c *gin.Context) {
	userID := middleware.GetUserID(c)

	var trip models.Trip
	if err := c.ShouldBindJSON(&trip); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}

	trip.UUID = uuid.New().String()
	trip.UserID = userID
	trip.TripType = "manual"
	trip.Status = "ongoing"

	db := database.GetDB()
	if err := db.Create(&trip).Error; err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to create trip"))
		return
	}

	c.JSON(http.StatusCreated, models.SuccessResponse(trip))
}

func (h *TripHandler) Update(c *gin.Context) {
	id := c.Param("id")
	db := database.GetDB()

	var trip models.Trip
	if err := db.Where("id = ?", id).First(&trip).Error; err != nil {
		c.JSON(http.StatusNotFound, models.ErrorResponse("Trip not found"))
		return
	}

	if err := c.ShouldBindJSON(&trip); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}

	if err := db.Save(&trip).Error; err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to update trip"))
		return
	}

	c.JSON(http.StatusOK, models.SuccessResponse(trip))
}

func (h *TripHandler) Delete(c *gin.Context) {
	id := c.Param("id")
	db := database.GetDB()

	if result := db.Where("id = ?", id).Delete(&models.Trip{}); result.RowsAffected == 0 {
		c.JSON(http.StatusNotFound, models.ErrorResponse("Trip not found"))
		return
	}

	c.JSON(http.StatusOK, models.MessageResponse("Trip deleted"))
}

func (h *TripHandler) GetRoute(c *gin.Context) {
	id := c.Param("id")
	db := database.GetDB()

	var trip models.Trip
	if err := db.Where("id = ?", id).First(&trip).Error; err != nil {
		c.JSON(http.StatusNotFound, models.ErrorResponse("Trip not found"))
		return
	}

	var points []models.TelemetryData
	endTime := trip.EndTimestamp
	if endTime == nil {
		now := time.Now().UTC()
		endTime = &now
	}
	db.Where("vehicle_id = ? AND timestamp BETWEEN ? AND ?",
		trip.VehicleID, trip.StartTimestamp, endTime).
		Select("id, latitude, longitude, speed_kmh, timestamp, ignition, movement").
		Order("timestamp ASC").Find(&points)

	c.JSON(http.StatusOK, models.SuccessResponse(points))
}

func (h *TripHandler) GetSummary(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)
	db := database.GetDB()

	period := c.DefaultQuery("period", "month")
	var dateCondition string
	switch period {
	case "today":
		dateCondition = "DATE(start_timestamp) = CURRENT_DATE"
	case "week":
		dateCondition = "start_timestamp >= CURRENT_TIMESTAMP - INTERVAL '7 days'"
	case "month":
		dateCondition = "start_timestamp >= CURRENT_TIMESTAMP - INTERVAL '30 days'"
	default:
		dateCondition = "start_timestamp >= CURRENT_TIMESTAMP - INTERVAL '30 days'"
	}

	var summary struct {
		TotalTrips      int64   `json:"total_trips"`
		TotalDistanceKm float64 `json:"total_distance_km"`
		TotalDurationH  float64 `json:"total_duration_h"`
		AvgSpeedKmh     float64 `json:"avg_speed_kmh"`
		MaxSpeedKmh     int16   `json:"max_speed_kmh"`
	}

	q := db.Model(&models.Trip{}).Where("status = 'completed' AND " + dateCondition)
	if !isAdmin {
		q = q.Where("user_id = ?", userID)
	}
	q.Select(`COUNT(*) as total_trips,
			COALESCE(SUM(distance_m)/1000, 0) as total_distance_km,
			COALESCE(SUM(duration_seconds)/3600, 0) as total_duration_h,
			COALESCE(AVG(avg_speed_kmh), 0) as avg_speed_kmh,
			COALESCE(MAX(max_speed_kmh), 0) as max_speed_kmh`).
		Scan(&summary)

	c.JSON(http.StatusOK, models.SuccessResponse(summary))
}
