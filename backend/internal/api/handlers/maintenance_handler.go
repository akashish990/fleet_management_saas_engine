package handlers

import (
	"fleet-management/internal/api/middleware"
	"fleet-management/internal/database"
	"fleet-management/internal/models"
	"net/http"
	"strconv"

	"github.com/gin-gonic/gin"
)

type MaintenanceHandler struct{}

func NewMaintenanceHandler() *MaintenanceHandler { return &MaintenanceHandler{} }

func (h *MaintenanceHandler) ListRecords(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)

	db := database.GetDB()
	query := db.Preload("Vehicle").Preload("MaintenanceType").Preload("Vendor")

	if !isAdmin {
		var vehicleIDs []uint
		db.Model(&models.Vehicle{}).Where("user_id = ?", userID).Pluck("id", &vehicleIDs)
		query = query.Where("vehicle_id IN ?", vehicleIDs)
	}

	if vehicleID := c.Query("vehicle_id"); vehicleID != "" {
		query = query.Where("vehicle_id = ?", vehicleID)
	}
	if status := c.Query("status"); status != "" {
		query = query.Where("status = ?", status)
	}
	if dateFrom := c.Query("date_from"); dateFrom != "" {
		query = query.Where("service_date >= ?", dateFrom)
	}
	if dateTo := c.Query("date_to"); dateTo != "" {
		query = query.Where("service_date <= ?", dateTo)
	}

	page, _ := strconv.Atoi(c.DefaultQuery("page", "1"))
	pageSize, _ := strconv.Atoi(c.DefaultQuery("page_size", "20"))
	if page < 1 {
		page = 1
	}

	var total int64
	query.Model(&models.MaintenanceRecord{}).Count(&total)

	var records []models.MaintenanceRecord
	query.Offset((page - 1) * pageSize).Limit(pageSize).Order("service_date DESC").Find(&records)

	c.JSON(http.StatusOK, models.SuccessResponse(models.PaginatedResponse{
		Data:       records,
		Total:      total,
		Page:       page,
		PageSize:   pageSize,
		TotalPages: int((total + int64(pageSize) - 1) / int64(pageSize)),
	}))
}

func (h *MaintenanceHandler) CreateRecord(c *gin.Context) {
	userID := middleware.GetUserID(c)

	var record models.MaintenanceRecord
	if err := c.ShouldBindJSON(&record); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}

	record.CreatedBy = &userID

	db := database.GetDB()
	if err := db.Create(&record).Error; err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to create maintenance record"))
		return
	}

	c.JSON(http.StatusCreated, models.SuccessResponse(record))
}

func (h *MaintenanceHandler) UpdateRecord(c *gin.Context) {
	id := c.Param("id")
	db := database.GetDB()

	var record models.MaintenanceRecord
	if err := db.Where("id = ?", id).First(&record).Error; err != nil {
		c.JSON(http.StatusNotFound, models.ErrorResponse("Maintenance record not found"))
		return
	}

	if err := c.ShouldBindJSON(&record); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}

	db.Save(&record)
	c.JSON(http.StatusOK, models.SuccessResponse(record))
}

func (h *MaintenanceHandler) DeleteRecord(c *gin.Context) {
	id := c.Param("id")
	db := database.GetDB()

	if result := db.Where("id = ?", id).Delete(&models.MaintenanceRecord{}); result.RowsAffected == 0 {
		c.JSON(http.StatusNotFound, models.ErrorResponse("Record not found"))
		return
	}

	c.JSON(http.StatusOK, models.MessageResponse("Record deleted"))
}

func (h *MaintenanceHandler) ListSchedules(c *gin.Context) {
	vehicleID := c.Query("vehicle_id")
	db := database.GetDB()

	var schedules []models.MaintenanceSchedule
	query := db.Preload("MaintenanceType")
	if vehicleID != "" {
		query = query.Where("vehicle_id = ?", vehicleID)
	}
	query.Where("is_active = ?", true).Find(&schedules)

	c.JSON(http.StatusOK, models.SuccessResponse(schedules))
}

func (h *MaintenanceHandler) CreateSchedule(c *gin.Context) {
	var schedule models.MaintenanceSchedule
	if err := c.ShouldBindJSON(&schedule); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}

	db := database.GetDB()
	if err := db.Create(&schedule).Error; err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to create schedule"))
		return
	}

	c.JSON(http.StatusCreated, models.SuccessResponse(schedule))
}

func (h *MaintenanceHandler) GetUpcoming(c *gin.Context) {
	userID := middleware.GetUserID(c)
	db := database.GetDB()

	var vehicleIDs []uint
	db.Model(&models.Vehicle{}).Where("user_id = ?", userID).Pluck("id", &vehicleIDs)

	var schedules []models.MaintenanceSchedule
	db.Preload("MaintenanceType").
		Where("vehicle_id IN ? AND is_active = ? AND next_due_date <= CURRENT_DATE + INTERVAL '30 days'", vehicleIDs, true).
		Order("next_due_date ASC").Find(&schedules)

	c.JSON(http.StatusOK, models.SuccessResponse(schedules))
}

func (h *MaintenanceHandler) ListTypes(c *gin.Context) {
	db := database.GetDB()
	var types []models.MaintenanceType
	db.Where("is_active = ?", true).Find(&types)
	c.JSON(http.StatusOK, models.SuccessResponse(types))
}

type MaintenanceSchedule = models.MaintenanceSchedule
