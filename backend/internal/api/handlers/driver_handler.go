package handlers

import (
	"fleet-management/internal/api/middleware"
	"fleet-management/internal/database"
	"fleet-management/internal/models"
	"net/http"
	"strconv"

	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
)

type DriverHandler struct{}

func NewDriverHandler() *DriverHandler { return &DriverHandler{} }

func (h *DriverHandler) List(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)

	db := database.GetDB()
	query := db.Where("deleted_at IS NULL")

	if !isAdmin {
		query = query.Where("user_id = ?", userID)
	}

	if status := c.Query("status"); status != "" {
		query = query.Where("status = ?", status)
	}
	if search := c.Query("search"); search != "" {
		query = query.Where("first_name LIKE ? OR last_name LIKE ? OR phone LIKE ? OR license_number LIKE ?",
			"%"+search+"%", "%"+search+"%", "%"+search+"%", "%"+search+"%")
	}

	page, _ := strconv.Atoi(c.DefaultQuery("page", "1"))
	pageSize, _ := strconv.Atoi(c.DefaultQuery("page_size", "20"))
	if page < 1 {
		page = 1
	}

	var total int64
	query.Model(&models.Driver{}).Count(&total)

	var drivers []models.Driver
	query.Offset((page - 1) * pageSize).Limit(pageSize).Order("created_at DESC").Find(&drivers)

	for i := range drivers {
		var assignment models.DriverVehicleAssignment
		if err := db.Where("driver_id = ? AND is_active = ?", drivers[i].ID, true).First(&assignment).Error; err == nil {
			drivers[i].CurrentVehicleID = &assignment.VehicleID
		}
	}

	c.JSON(http.StatusOK, models.SuccessResponse(models.PaginatedResponse{
		Data:       drivers,
		Total:      total,
		Page:       page,
		PageSize:   pageSize,
		TotalPages: int((total + int64(pageSize) - 1) / int64(pageSize)),
	}))
}

func (h *DriverHandler) Get(c *gin.Context) {
	id := c.Param("id")
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)

	db := database.GetDB()
	var driver models.Driver
	query := db.Where("deleted_at IS NULL")

	if !isAdmin {
		query = query.Where("user_id = ?", userID)
	}

	if err := query.Where("id = ?", id).First(&driver).Error; err != nil {
		c.JSON(http.StatusNotFound, models.ErrorResponse("Driver not found"))
		return
	}

	var assignment models.DriverVehicleAssignment
	if err := db.Where("driver_id = ? AND is_active = ?", driver.ID, true).First(&assignment).Error; err == nil {
		driver.CurrentVehicleID = &assignment.VehicleID
	}

	c.JSON(http.StatusOK, models.SuccessResponse(driver))
}

func (h *DriverHandler) Create(c *gin.Context) {
	userID := middleware.GetUserID(c)

	var driver models.Driver
	if err := c.ShouldBindJSON(&driver); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}

	driver.UUID = uuid.New().String()
	driver.UserID = userID

	db := database.GetDB()
	if err := db.Create(&driver).Error; err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to create driver"))
		return
	}

	c.JSON(http.StatusCreated, models.SuccessResponse(driver))
}

func (h *DriverHandler) Update(c *gin.Context) {
	id := c.Param("id")
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)

	db := database.GetDB()
	var driver models.Driver
	query := db.Where("id = ? AND deleted_at IS NULL", id)
	if !isAdmin {
		query = query.Where("user_id = ?", userID)
	}

	if err := query.First(&driver).Error; err != nil {
		c.JSON(http.StatusNotFound, models.ErrorResponse("Driver not found"))
		return
	}

	if err := c.ShouldBindJSON(&driver); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}

	if err := db.Save(&driver).Error; err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to update driver"))
		return
	}

	c.JSON(http.StatusOK, models.SuccessResponse(driver))
}

func (h *DriverHandler) Delete(c *gin.Context) {
	id := c.Param("id")
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)

	db := database.GetDB()
	query := db.Where("id = ? AND deleted_at IS NULL", id)
	if !isAdmin {
		query = query.Where("user_id = ?", userID)
	}

	if result := query.Delete(&models.Driver{}); result.RowsAffected == 0 {
		c.JSON(http.StatusNotFound, models.ErrorResponse("Driver not found"))
		return
	}

	c.JSON(http.StatusOK, models.MessageResponse("Driver deleted successfully"))
}

func (h *DriverHandler) AssignVehicle(c *gin.Context) {
	driverID := c.Param("id")

	var req struct {
		VehicleID uint `json:"vehicle_id" binding:"required"`
	}
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}

	db := database.GetDB()

	// Deactivate any previous assignment for this vehicle
	db.Model(&models.DriverVehicleAssignment{}).
		Where("vehicle_id = ? AND is_active = ?", req.VehicleID, true).
		Updates(map[string]interface{}{"is_active": 0})

	assignment := models.DriverVehicleAssignment{
		DriverID:  uintFromString(driverID),
		VehicleID: req.VehicleID,
		IsActive:  true,
	}

	if err := db.Create(&assignment).Error; err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to assign vehicle"))
		return
	}

	c.JSON(http.StatusOK, models.MessageResponse("Vehicle assigned to driver successfully"))
}

func (h *DriverHandler) GetPerformance(c *gin.Context) {
	id := c.Param("id")
	db := database.GetDB()

	var scores []models.DriverPerformanceScore
	db.Preload("Driver").Where("driver_id = ?", id).
		Order("period_start DESC").Limit(12).Find(&scores)

	c.JSON(http.StatusOK, models.SuccessResponse(scores))
}

func (h *DriverHandler) IdentifyByIButton(c *gin.Context) {
	var req struct {
		IbuttonID string `json:"ibutton_id" binding:"required"`
	}
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}

	db := database.GetDB()
	var driver models.Driver
	if err := db.Where("ibutton_id = ? AND deleted_at IS NULL", req.IbuttonID).First(&driver).Error; err != nil {
		c.JSON(http.StatusNotFound, models.ErrorResponse("Driver not found for this iButton ID"))
		return
	}

	c.JSON(http.StatusOK, models.SuccessResponse(driver))
}

type DriverVehicleAssignment = models.DriverVehicleAssignment

func uintFromString(s string) uint {
	v, _ := strconv.ParseUint(s, 10, 64)
	return uint(v)
}
