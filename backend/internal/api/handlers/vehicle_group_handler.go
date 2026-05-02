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

type VehicleGroupHandler struct{}

func NewVehicleGroupHandler() *VehicleGroupHandler { return &VehicleGroupHandler{} }

// EnsureAllVehiclesGroup creates or updates the system all_vehicles group for the user.
// It syncs all current vehicles into that group.
func EnsureAllVehiclesGroup(userID uint) {
	db := database.GetDB()

	var group models.VehicleGroup
	db.Where("user_id = ? AND is_system = true AND deleted_at IS NULL", userID).First(&group)

	if group.ID == 0 {
		group = models.VehicleGroup{
			UUID:     uuid.New().String(),
			UserID:   userID,
			Name:     "all_vehicles",
			IsSystem: true,
		}
		db.Create(&group)
	}

	// Sync: fetch all vehicle IDs for this user
	var vehicleIDs []uint
	db.Model(&models.Vehicle{}).
		Where("user_id = ? AND deleted_at IS NULL", userID).
		Pluck("id", &vehicleIDs)

	// Remove any assignments not in current vehicle list
	if len(vehicleIDs) > 0 {
		db.Where("vehicle_group_id = ? AND vehicle_id NOT IN ?", group.ID, vehicleIDs).
			Delete(&models.VehicleGroupAssignment{})
	} else {
		db.Where("vehicle_group_id = ?", group.ID).Delete(&models.VehicleGroupAssignment{})
	}

	// Insert missing assignments
	for _, vid := range vehicleIDs {
		var existing models.VehicleGroupAssignment
		if db.Where("vehicle_group_id = ? AND vehicle_id = ?", group.ID, vid).First(&existing).Error != nil {
			db.Create(&models.VehicleGroupAssignment{
				VehicleGroupID: group.ID,
				VehicleID:      vid,
			})
		}
	}
}

func (h *VehicleGroupHandler) List(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)
	search := c.Query("search")

	// Ensure system group is up to date
	EnsureAllVehiclesGroup(userID)

	db := database.GetDB()

	page, _ := strconv.Atoi(c.DefaultQuery("page", "1"))
	pageSize, _ := strconv.Atoi(c.DefaultQuery("page_size", "20"))
	if page < 1 {
		page = 1
	}
	if pageSize < 1 || pageSize > 100 {
		pageSize = 20
	}

	// Use Model (not Table alias) so GORM applies soft-delete clause correctly
	baseQ := db.Model(&models.VehicleGroup{}).
		Select("vehicle_groups.*, COUNT(vga.vehicle_id) as vehicle_count").
		Joins("LEFT JOIN vehicle_group_assignments vga ON vga.vehicle_group_id = vehicle_groups.id").
		Group("vehicle_groups.id").
		Order("vehicle_groups.is_system DESC, vehicle_groups.created_at DESC")

	if !isAdmin {
		baseQ = baseQ.Where("vehicle_groups.user_id = ?", userID)
	}
	if search != "" {
		baseQ = baseQ.Where("vehicle_groups.name LIKE ?", "%"+search+"%")
	}

	// Count using a simple query to avoid GROUP BY interference
	countQ := db.Model(&models.VehicleGroup{})
	if !isAdmin {
		countQ = countQ.Where("user_id = ?", userID)
	}
	if search != "" {
		countQ = countQ.Where("name LIKE ?", "%"+search+"%")
	}
	var total int64
	countQ.Count(&total)

	type GroupWithCount struct {
		models.VehicleGroup
		VehicleCount int `json:"vehicle_count" gorm:"column:vehicle_count"`
	}

	var groups []GroupWithCount
	if err := baseQ.Offset((page - 1) * pageSize).Limit(pageSize).Find(&groups).Error; err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to fetch vehicle groups: "+err.Error()))
		return
	}

	totalPages := int((total + int64(pageSize) - 1) / int64(pageSize))
	c.JSON(http.StatusOK, models.SuccessResponse(models.PaginatedResponse{
		Data:       groups,
		Total:      total,
		Page:       page,
		PageSize:   pageSize,
		TotalPages: totalPages,
	}))
}

func (h *VehicleGroupHandler) Get(c *gin.Context) {
	id := c.Param("id")
	userID := middleware.GetUserID(c)

	db := database.GetDB()
	var group models.VehicleGroup
	if err := db.Where("id = ? AND user_id = ? AND deleted_at IS NULL", id, userID).First(&group).Error; err != nil {
		c.JSON(http.StatusNotFound, models.ErrorResponse("Vehicle group not found"))
		return
	}

	// Load assigned vehicles
	var assignments []models.VehicleGroupAssignment
	db.Where("vehicle_group_id = ?", group.ID).Find(&assignments)

	vehicleIDs := make([]uint, 0, len(assignments))
	for _, a := range assignments {
		vehicleIDs = append(vehicleIDs, a.VehicleID)
	}

	var vehicles []models.Vehicle
	if len(vehicleIDs) > 0 {
		db.Where("id IN ? AND deleted_at IS NULL", vehicleIDs).Find(&vehicles)
	}

	c.JSON(http.StatusOK, models.SuccessResponse(gin.H{
		"group":    group,
		"vehicles": vehicles,
	}))
}

func (h *VehicleGroupHandler) Create(c *gin.Context) {
	userID := middleware.GetUserID(c)

	var req struct {
		Name        string `json:"name" binding:"required"`
		Description string `json:"description"`
		VehicleIDs  []uint `json:"vehicle_ids"`
	}
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}

	db := database.GetDB()

	// Prevent creating a group named all_vehicles manually
	if req.Name == "all_vehicles" {
		c.JSON(http.StatusBadRequest, models.ErrorResponse("'all_vehicles' is a reserved group name"))
		return
	}

	group := models.VehicleGroup{
		UUID:        uuid.New().String(),
		UserID:      userID,
		Name:        req.Name,
		Description: req.Description,
		IsSystem:    false,
	}

	if err := db.Create(&group).Error; err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to create vehicle group"))
		return
	}

	// Assign vehicles
	for _, vid := range req.VehicleIDs {
		db.Create(&models.VehicleGroupAssignment{
			VehicleGroupID: group.ID,
			VehicleID:      vid,
		})
	}

	group.VehicleCount = len(req.VehicleIDs)
	c.JSON(http.StatusCreated, models.SuccessResponse(group))
}

func (h *VehicleGroupHandler) Update(c *gin.Context) {
	id := c.Param("id")
	userID := middleware.GetUserID(c)

	db := database.GetDB()
	var group models.VehicleGroup
	if err := db.Where("id = ? AND user_id = ? AND is_system = false AND deleted_at IS NULL", id, userID).First(&group).Error; err != nil {
		c.JSON(http.StatusNotFound, models.ErrorResponse("Vehicle group not found"))
		return
	}

	var req struct {
		Name        string `json:"name" binding:"required"`
		Description string `json:"description"`
		VehicleIDs  []uint `json:"vehicle_ids"`
	}
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}

	if req.Name == "all_vehicles" {
		c.JSON(http.StatusBadRequest, models.ErrorResponse("'all_vehicles' is a reserved group name"))
		return
	}

	group.Name = req.Name
	group.Description = req.Description
	db.Save(&group)

	// Replace assignments
	db.Where("vehicle_group_id = ?", group.ID).Delete(&models.VehicleGroupAssignment{})
	for _, vid := range req.VehicleIDs {
		db.Create(&models.VehicleGroupAssignment{
			VehicleGroupID: group.ID,
			VehicleID:      vid,
		})
	}

	group.VehicleCount = len(req.VehicleIDs)
	c.JSON(http.StatusOK, models.SuccessResponse(group))
}

func (h *VehicleGroupHandler) Delete(c *gin.Context) {
	id := c.Param("id")
	userID := middleware.GetUserID(c)

	db := database.GetDB()

	var group models.VehicleGroup
	if err := db.Where("id = ? AND user_id = ? AND is_system = false AND deleted_at IS NULL", id, userID).First(&group).Error; err != nil {
		c.JSON(http.StatusNotFound, models.ErrorResponse("Vehicle group not found or cannot be deleted"))
		return
	}

	// Remove assignments then soft-delete the group
	db.Where("vehicle_group_id = ?", group.ID).Delete(&models.VehicleGroupAssignment{})
	db.Delete(&group)

	c.JSON(http.StatusOK, models.MessageResponse("Vehicle group deleted"))
}
