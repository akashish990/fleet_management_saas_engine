package handlers

import (
	"fleet-management/internal/api/middleware"
	"fleet-management/internal/database"
	"fleet-management/internal/models"
	"net/http"

	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
)

type GeofenceHandler struct{}

func NewGeofenceHandler() *GeofenceHandler { return &GeofenceHandler{} }

func (h *GeofenceHandler) List(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)

	db := database.GetDB()
	query := db.Where("deleted_at IS NULL")
	if !isAdmin {
		query = query.Where("user_id = ?", userID)
	}

	var geofences []models.Geofence
	query.Order("created_at DESC").Find(&geofences)

	c.JSON(http.StatusOK, models.SuccessResponse(geofences))
}

func (h *GeofenceHandler) Get(c *gin.Context) {
	id := c.Param("id")
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)

	db := database.GetDB()
	var geofence models.Geofence
	query := db.Where("id = ? AND deleted_at IS NULL", id)
	if !isAdmin {
		query = query.Where("user_id = ?", userID)
	}

	if err := query.First(&geofence).Error; err != nil {
		c.JSON(http.StatusNotFound, models.ErrorResponse("Geofence not found"))
		return
	}

	// Get assigned vehicles
	var assignments []models.GeofenceVehicleAssignment
	db.Where("geofence_id = ?", geofence.ID).Find(&assignments)

	c.JSON(http.StatusOK, models.SuccessResponse(gin.H{
		"geofence":    geofence,
		"assignments": assignments,
	}))
}

func (h *GeofenceHandler) Create(c *gin.Context) {
	userID := middleware.GetUserID(c)

	var req struct {
		Name        string  `json:"name" binding:"required"`
		Description string  `json:"description"`
		ShapeType   string  `json:"shape_type" binding:"required"`
		CenterLat   float64 `json:"center_lat"`
		CenterLng   float64 `json:"center_lng"`
		RadiusM     float64 `json:"radius_m"`
		Color       string  `json:"color"`
		IsActive    *bool   `json:"is_active"`
	}
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}

	color := req.Color
	if color == "" {
		color = "#FF5733"
	}
	isActive := true
	if req.IsActive != nil {
		isActive = *req.IsActive
	}
	radiusM := req.RadiusM
	if radiusM <= 0 {
		radiusM = 500
	}

	geofence := models.Geofence{
		UUID:        uuid.New().String(),
		UserID:      userID,
		Name:        req.Name,
		Description: req.Description,
		ShapeType:   req.ShapeType,
		CenterLat:   req.CenterLat,
		CenterLng:   req.CenterLng,
		RadiusM:     radiusM,
		Color:       color,
		IsActive:    isActive,
	}

	db := database.GetDB()
	if err := db.Create(&geofence).Error; err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to create geofence: "+err.Error()))
		return
	}

	c.JSON(http.StatusCreated, models.SuccessResponse(geofence))
}

func (h *GeofenceHandler) Update(c *gin.Context) {
	id := c.Param("id")
	userID := middleware.GetUserID(c)

	db := database.GetDB()
	var geofence models.Geofence
	if err := db.Where("id = ? AND user_id = ? AND deleted_at IS NULL", id, userID).First(&geofence).Error; err != nil {
		c.JSON(http.StatusNotFound, models.ErrorResponse("Geofence not found"))
		return
	}

	if err := c.ShouldBindJSON(&geofence); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}

	db.Save(&geofence)
	c.JSON(http.StatusOK, models.SuccessResponse(geofence))
}

func (h *GeofenceHandler) Delete(c *gin.Context) {
	id := c.Param("id")
	userID := middleware.GetUserID(c)

	db := database.GetDB()
	if result := db.Where("id = ? AND user_id = ?", id, userID).Delete(&models.Geofence{}); result.RowsAffected == 0 {
		c.JSON(http.StatusNotFound, models.ErrorResponse("Geofence not found"))
		return
	}

	c.JSON(http.StatusOK, models.MessageResponse("Geofence deleted"))
}

func (h *GeofenceHandler) AssignVehicle(c *gin.Context) {
	id := c.Param("id")

	var req struct {
		VehicleID    uint `json:"vehicle_id" binding:"required"`
		AlertOnEnter bool `json:"alert_on_enter"`
		AlertOnExit  bool `json:"alert_on_exit"`
	}
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}

	db := database.GetDB()
	geofenceID := uintFromString(id)

	assignment := models.GeofenceVehicleAssignment{
		GeofenceID:   geofenceID,
		VehicleID:    req.VehicleID,
		AlertOnEnter: req.AlertOnEnter,
		AlertOnExit:  req.AlertOnExit,
	}

	// Upsert
	db.Where("geofence_id = ? AND vehicle_id = ?", geofenceID, req.VehicleID).
		Assign(assignment).FirstOrCreate(&assignment)

	c.JSON(http.StatusOK, models.MessageResponse("Vehicle assigned to geofence"))
}

func (h *GeofenceHandler) UnassignVehicle(c *gin.Context) {
	id := c.Param("id")
	vehicleID := c.Param("vehicle_id")

	db := database.GetDB()
	db.Where("geofence_id = ? AND vehicle_id = ?", id, vehicleID).Delete(&models.GeofenceVehicleAssignment{})

	c.JSON(http.StatusOK, models.MessageResponse("Vehicle removed from geofence"))
}

func (h *GeofenceHandler) GetAssigned(c *gin.Context) {
	userID := middleware.GetUserID(c)
	db := database.GetDB()

	type AssignedGeofence struct {
		models.Geofence
		VehicleCount int `json:"vehicle_count"`
	}

	var results []AssignedGeofence
	db.Table("geofences g").
		Select("g.*, COUNT(gva.vehicle_id) as vehicle_count").
		Joins("LEFT JOIN geofence_vehicle_assignments gva ON gva.geofence_id = g.id").
		Where("g.user_id = ? AND g.deleted_at IS NULL", userID).
		Group("g.id").
		Find(&results)

	c.JSON(http.StatusOK, models.SuccessResponse(results))
}

func (h *GeofenceHandler) ListEvents(c *gin.Context) {
	id := c.Param("id")
	db := database.GetDB()

	var events []models.GeofenceEvent
	db.Where("geofence_id = ?", id).Order("timestamp DESC").Limit(100).Find(&events)

	c.JSON(http.StatusOK, models.SuccessResponse(events))
}

type GeofenceEvent = models.GeofenceEvent
