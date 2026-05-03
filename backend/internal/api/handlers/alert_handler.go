package handlers

import (
	"encoding/json"
	"fleet-management/internal/api/middleware"
	"fleet-management/internal/database"
	"fleet-management/internal/models"
	"net/http"
	"strconv"
	"time"

	"github.com/gin-gonic/gin"
)

type AlertHandler struct{}

func NewAlertHandler() *AlertHandler { return &AlertHandler{} }

func (h *AlertHandler) ListRules(c *gin.Context) {
	userID := middleware.GetUserID(c)

	db := database.GetDB()
	var rules []models.AlertRule
	db.Where("user_id = ?", userID).Order("created_at DESC").Find(&rules)

	c.JSON(http.StatusOK, models.SuccessResponse(rules))
}

func (h *AlertHandler) CreateRule(c *gin.Context) {
	userID := middleware.GetUserID(c)

	var req struct {
		Name            string  `json:"name" binding:"required"`
		AlertType       string  `json:"alert_type" binding:"required"`
		ThresholdValue  float64 `json:"threshold_value"`
		ThresholdUnit   string  `json:"threshold_unit"`
		VehicleIDs      []uint  `json:"vehicle_ids"`
		GeofenceID      *uint   `json:"geofence_id"`
		NotifyEmail     bool    `json:"notify_email"`
		NotifySMS       bool    `json:"notify_sms"`
		NotifyPush      bool    `json:"notify_push"`
		CooldownMinutes int     `json:"cooldown_minutes"`
	}
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}

	if req.CooldownMinutes < 1 {
		req.CooldownMinutes = 5
	}

	rule := models.AlertRule{
		UserID:          userID,
		Name:            req.Name,
		AlertType:       req.AlertType,
		ThresholdValue:  req.ThresholdValue,
		ThresholdUnit:   req.ThresholdUnit,
		GeofenceID:      req.GeofenceID,
		NotifyEmail:     req.NotifyEmail,
		NotifySMS:       req.NotifySMS,
		NotifyPush:      req.NotifyPush,
		CooldownMinutes: req.CooldownMinutes,
		IsActive:        true,
	}

	// Marshal vehicle_ids explicitly so the JSONB column receives valid JSON.
	if len(req.VehicleIDs) > 0 {
		b, _ := json.Marshal(req.VehicleIDs)
		rule.VehicleIDs = models.JSON(b)
	}

	db := database.GetDB()
	if err := db.Create(&rule).Error; err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to create alert rule: "+err.Error()))
		return
	}

	c.JSON(http.StatusCreated, models.SuccessResponse(rule))
}

func (h *AlertHandler) UpdateRule(c *gin.Context) {
	id := c.Param("id")
	userID := middleware.GetUserID(c)

	db := database.GetDB()
	var rule models.AlertRule
	if err := db.Where("id = ? AND user_id = ?", id, userID).First(&rule).Error; err != nil {
		c.JSON(http.StatusNotFound, models.ErrorResponse("Alert rule not found"))
		return
	}

	var req struct {
		Name            string  `json:"name" binding:"required"`
		AlertType       string  `json:"alert_type" binding:"required"`
		ThresholdValue  float64 `json:"threshold_value"`
		ThresholdUnit   string  `json:"threshold_unit"`
		VehicleIDs      []uint  `json:"vehicle_ids"`
		GeofenceID      *uint   `json:"geofence_id"`
		NotifyEmail     bool    `json:"notify_email"`
		NotifySMS       bool    `json:"notify_sms"`
		NotifyPush      bool    `json:"notify_push"`
		CooldownMinutes int     `json:"cooldown_minutes"`
		IsActive        bool    `json:"is_active"`
	}
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}

	if req.CooldownMinutes < 1 {
		req.CooldownMinutes = 5
	}

	rule.Name = req.Name
	rule.AlertType = req.AlertType
	rule.ThresholdValue = req.ThresholdValue
	rule.ThresholdUnit = req.ThresholdUnit
	rule.GeofenceID = req.GeofenceID
	rule.NotifyEmail = req.NotifyEmail
	rule.NotifySMS = req.NotifySMS
	rule.NotifyPush = req.NotifyPush
	rule.CooldownMinutes = req.CooldownMinutes
	rule.IsActive = req.IsActive

	if len(req.VehicleIDs) > 0 {
		b, _ := json.Marshal(req.VehicleIDs)
		rule.VehicleIDs = models.JSON(b)
	} else {
		rule.VehicleIDs = nil
	}

	if err := db.Save(&rule).Error; err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to update alert rule: "+err.Error()))
		return
	}
	c.JSON(http.StatusOK, models.SuccessResponse(rule))
}

func (h *AlertHandler) DeleteRule(c *gin.Context) {
	id := c.Param("id")
	userID := middleware.GetUserID(c)

	db := database.GetDB()
	if result := db.Where("id = ? AND user_id = ?", id, userID).Delete(&models.AlertRule{}); result.RowsAffected == 0 {
		c.JSON(http.StatusNotFound, models.ErrorResponse("Alert rule not found"))
		return
	}

	c.JSON(http.StatusOK, models.MessageResponse("Alert rule deleted"))
}

func (h *AlertHandler) ListNotifications(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)

	db := database.GetDB()
	query := db.Preload("Vehicle")

	if !isAdmin {
		// Get vehicles owned by user
		var vehicleIDs []uint
		db.Model(&models.Vehicle{}).Where("user_id = ?", userID).Pluck("id", &vehicleIDs)
		if len(vehicleIDs) > 0 {
			query = query.Where("vehicle_id IN ?", vehicleIDs)
		}
	}

	if severity := c.Query("severity"); severity != "" {
		query = query.Where("severity = ?", severity)
	}
	if isRead := c.Query("is_read"); isRead != "" {
		query = query.Where("is_read = ?", isRead == "true")
	}
	if alertType := c.Query("type"); alertType != "" {
		query = query.Where("alert_type = ?", alertType)
	}

	page, _ := strconv.Atoi(c.DefaultQuery("page", "1"))
	pageSize, _ := strconv.Atoi(c.DefaultQuery("page_size", "50"))
	if page < 1 {
		page = 1
	}

	var total int64
	query.Model(&models.AlertNotification{}).Count(&total)

	var notifications []models.AlertNotification
	query.Offset((page - 1) * pageSize).Limit(pageSize).Order("triggered_at DESC").Find(&notifications)

	c.JSON(http.StatusOK, models.SuccessResponse(models.PaginatedResponse{
		Data:       notifications,
		Total:      total,
		Page:       page,
		PageSize:   pageSize,
		TotalPages: int((total + int64(pageSize) - 1) / int64(pageSize)),
	}))
}

func (h *AlertHandler) MarkRead(c *gin.Context) {
	id := c.Param("id")
	db := database.GetDB()

	db.Model(&models.AlertNotification{}).Where("id = ?", id).Update("is_read", true)
	c.JSON(http.StatusOK, models.MessageResponse("Alert marked as read"))
}

func (h *AlertHandler) MarkAllRead(c *gin.Context) {
	userID := middleware.GetUserID(c)
	db := database.GetDB()

	var vehicleIDs []uint
	db.Model(&models.Vehicle{}).Where("user_id = ?", userID).Pluck("id", &vehicleIDs)

	db.Model(&models.AlertNotification{}).
		Where("vehicle_id IN ? AND is_read = ?", vehicleIDs, false).
		Update("is_read", true)

	c.JSON(http.StatusOK, models.MessageResponse("All alerts marked as read"))
}

func (h *AlertHandler) Acknowledge(c *gin.Context) {
	id := c.Param("id")
	userID := middleware.GetUserID(c)
	now := time.Now().UTC()

	db := database.GetDB()
	db.Model(&models.AlertNotification{}).Where("id = ?", id).
		Updates(map[string]interface{}{
			"acknowledged_at": now,
			"acknowledged_by": userID,
		})

	c.JSON(http.StatusOK, models.MessageResponse("Alert acknowledged"))
}

func (h *AlertHandler) GetUnreadCount(c *gin.Context) {
	userID := middleware.GetUserID(c)
	db := database.GetDB()

	var vehicleIDs []uint
	db.Model(&models.Vehicle{}).Where("user_id = ?", userID).Pluck("id", &vehicleIDs)

	var count int64
	if len(vehicleIDs) > 0 {
		db.Model(&models.AlertNotification{}).
			Where("vehicle_id IN ? AND is_read = ?", vehicleIDs, false).Count(&count)
	}

	c.JSON(http.StatusOK, models.SuccessResponse(gin.H{"count": count}))
}
