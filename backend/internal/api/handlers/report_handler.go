package handlers

import (
	"fleet-management/internal/api/middleware"
	"fleet-management/internal/database"
	"fleet-management/internal/models"
	"net/http"
	"sort"
	"strconv"
	"time"

	"github.com/gin-gonic/gin"
)

type ReportHandler struct{}

func NewReportHandler() *ReportHandler { return &ReportHandler{} }

func (h *ReportHandler) GenerateTrip(c *gin.Context) {
	userID := middleware.GetUserID(c)
	db := database.GetDB()

	dateFrom := c.Query("date_from")
	dateTo := c.Query("date_to")
	vehicleID := c.Query("vehicle_id")
	driverID := c.Query("driver_id")

	query := db.Preload("Vehicle").Preload("Driver").Where("user_id = ?", userID)

	if dateFrom != "" {
		query = query.Where("start_timestamp >= ?", dateFrom)
	}
	if dateTo != "" {
		query = query.Where("start_timestamp <= ?", dateTo)
	}
	if vehicleID != "" {
		query = query.Where("vehicle_id = ?", vehicleID)
	}
	if driverID != "" {
		query = query.Where("driver_id = ?", driverID)
	}

	var trips []models.Trip
	query.Where("status = 'completed'").Order("start_timestamp DESC").Find(&trips)

	// Summary
	var summary struct {
		TotalTrips     int64   `json:"total_trips"`
		TotalDistKm    float64 `json:"total_distance_km"`
		TotalDurationH float64 `json:"total_duration_h"`
		AvgSpeedKmh    float64 `json:"avg_speed_kmh"`
		MaxSpeedKmh    int16   `json:"max_speed_kmh"`
		TotalOverspeed int64   `json:"total_overspeed"`
		TotalIdleH     float64 `json:"total_idle_h"`
	}

	db.Model(&models.Trip{}).Where("user_id = ?", userID).
		Select(`COUNT(*) as total_trips,
			COALESCE(SUM(distance_m)/1000, 0) as total_dist_km,
			COALESCE(SUM(duration_seconds)/3600, 0) as total_duration_h,
			COALESCE(AVG(avg_speed_kmh), 0) as avg_speed_kmh,
			COALESCE(MAX(max_speed_kmh), 0) as max_speed_kmh,
			COALESCE(SUM(overspeed_count), 0) as total_overspeed,
			COALESCE(SUM(idle_time_seconds)/3600, 0) as total_idle_h`).Scan(&summary)

	c.JSON(http.StatusOK, models.SuccessResponse(gin.H{
		"trips":   trips,
		"summary": summary,
	}))
}

func (h *ReportHandler) GenerateExpense(c *gin.Context) {
	userID := middleware.GetUserID(c)
	db := database.GetDB()

	dateFrom := c.DefaultQuery("date_from", "")
	dateTo := c.DefaultQuery("date_to", "")

	query := db.Preload("Vehicle").Preload("Driver").Preload("Category").Where("user_id = ?", userID)

	if dateFrom != "" {
		query = query.Where("expense_date >= ?", dateFrom)
	}
	if dateTo != "" {
		query = query.Where("expense_date <= ?", dateTo)
	}

	var expenses []models.Expense
	query.Order("expense_date DESC").Find(&expenses)

	type CategorySummary struct {
		Category string  `json:"category"`
		Total    float64 `json:"total"`
		Count    int64   `json:"count"`
	}
	var categorySummary []CategorySummary
	db.Table("expenses e").
		Select("COALESCE(ec.name, 'Other') as category, SUM(e.amount) as total, COUNT(*) as count").
		Joins("LEFT JOIN expense_categories ec ON ec.id = e.category_id").
		Where("e.user_id = ?", userID).
		Group("ec.name").Scan(&categorySummary)

	c.JSON(http.StatusOK, models.SuccessResponse(gin.H{
		"expenses":         expenses,
		"category_summary": categorySummary,
	}))
}

func (h *ReportHandler) GenerateMaintenance(c *gin.Context) {
	userID := middleware.GetUserID(c)
	db := database.GetDB()

	var vehicleIDs []uint
	db.Model(&models.Vehicle{}).Where("user_id = ?", userID).Pluck("id", &vehicleIDs)

	var records []models.MaintenanceRecord
	db.Preload("Vehicle").Preload("MaintenanceType").Preload("Vendor").
		Where("vehicle_id IN ?", vehicleIDs).
		Order("service_date DESC").Find(&records)

	var totalCost struct{ Total float64 }
	db.Model(&models.MaintenanceRecord{}).Where("vehicle_id IN ?", vehicleIDs).
		Select("COALESCE(SUM(cost), 0) as total").Scan(&totalCost)

	c.JSON(http.StatusOK, models.SuccessResponse(gin.H{
		"records":    records,
		"total_cost": totalCost.Total,
	}))
}

func (h *ReportHandler) GenerateDriverPerformance(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)
	db := database.GetDB()

	// Default to current month; allow ?year=&month= overrides
	now := time.Now().UTC()
	year, month := now.Year(), int(now.Month())
	if y := c.Query("year"); y != "" {
		if v, err := strconv.Atoi(y); err == nil {
			year = v
		}
	}
	if m := c.Query("month"); m != "" {
		if v, err := strconv.Atoi(m); err == nil && v >= 1 && v <= 12 {
			month = v
		}
	}
	periodStart := time.Date(year, time.Month(month), 1, 0, 0, 0, 0, time.Local)
	periodEnd := periodStart.AddDate(0, 1, 0).Add(-time.Second)

	driverQ := db.Where("deleted_at IS NULL AND status = 'active'")
	if !isAdmin {
		driverQ = driverQ.Where("user_id = ?", userID)
	}
	var drivers []models.Driver
	if err := driverQ.Find(&drivers).Error; err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to fetch drivers"))
		return
	}

	scores := make([]models.DriverPerformanceScore, 0, len(drivers))
	for i := range drivers {
		var result struct {
			TotalTrips      int
			TotalDistanceM  int64
			TotalDurationS  int64
			OverspeedCount  int
			HarshBrakeCount int
			HarshAccelCount int
			AvgSpeed        float64
		}
		db.Raw(`
			SELECT
				COUNT(*) AS total_trips,
				COALESCE(SUM(distance_m), 0) AS total_distance_m,
				COALESCE(SUM(duration_seconds), 0) AS total_duration_s,
				COALESCE(SUM(overspeed_count), 0) AS overspeed_count,
				COALESCE(SUM(harsh_brake_count), 0) AS harsh_brake_count,
				COALESCE(SUM(harsh_accel_count), 0) AS harsh_accel_count,
				COALESCE(AVG(avg_speed_kmh), 0) AS avg_speed
			FROM trips
			WHERE driver_id = ? AND status = 'completed'
			  AND start_timestamp BETWEEN ? AND ?
		`, drivers[i].ID, periodStart, periodEnd).Scan(&result)

		safety := 100.0
		if result.TotalTrips > 0 {
			safety -= float64(result.OverspeedCount) / float64(result.TotalTrips) * 100 * 0.5
			safety -= float64(result.HarshBrakeCount) / float64(result.TotalTrips) * 100 * 0.3
			safety -= float64(result.HarshAccelCount) / float64(result.TotalTrips) * 100 * 0.2
		}
		if safety < 0 {
			safety = 0
		}
		efficiency := 100.0
		if result.AvgSpeed > 0 && result.AvgSpeed < 20 {
			efficiency = 60
		} else if result.AvgSpeed > 100 {
			efficiency -= (result.AvgSpeed - 100) * 0.5
			if efficiency < 0 {
				efficiency = 0
			}
		}
		overall := safety*0.5 + efficiency*0.3 + 100.0*0.2

		d := drivers[i]
		scores = append(scores, models.DriverPerformanceScore{
			DriverID:        d.ID,
			Driver:          &d,
			PeriodStart:     periodStart,
			PeriodEnd:       periodEnd,
			PeriodType:      "monthly",
			TotalTrips:      result.TotalTrips,
			TotalDistanceM:  result.TotalDistanceM,
			TotalDurationS:  result.TotalDurationS,
			OverspeedCount:  result.OverspeedCount,
			HarshBrakeCount: result.HarshBrakeCount,
			HarshAccelCount: result.HarshAccelCount,
			SafetyScore:     safety,
			EfficiencyScore: efficiency,
			OverallScore:    overall,
		})
	}

	sort.Slice(scores, func(i, j int) bool {
		return scores[i].OverallScore > scores[j].OverallScore
	})
	for i := range scores {
		scores[i].Rank = i + 1
	}

	c.JSON(http.StatusOK, models.SuccessResponse(scores))
}

func (h *ReportHandler) ListSaved(c *gin.Context) {
	userID := middleware.GetUserID(c)
	db := database.GetDB()

	var reports []models.SavedReport
	db.Where("user_id = ? AND is_active = ?", userID, true).Order("created_at DESC").Find(&reports)

	c.JSON(http.StatusOK, models.SuccessResponse(reports))
}

func (h *ReportHandler) SaveReport(c *gin.Context) {
	userID := middleware.GetUserID(c)

	var report models.SavedReport
	if err := c.ShouldBindJSON(&report); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}

	report.UserID = userID
	db := database.GetDB()
	if err := db.Create(&report).Error; err != nil {
		c.JSON(http.StatusInternalServerError, models.ErrorResponse("Failed to save report"))
		return
	}

	c.JSON(http.StatusCreated, models.SuccessResponse(report))
}

func (h *ReportHandler) DeleteSaved(c *gin.Context) {
	id := c.Param("id")
	userID := middleware.GetUserID(c)
	db := database.GetDB()

	db.Where("id = ? AND user_id = ?", id, userID).Delete(&models.SavedReport{})
	c.JSON(http.StatusOK, models.MessageResponse("Report deleted"))
}

func (h *ReportHandler) VehicleUtilization(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)
	db := database.GetDB()
	filterUserID := c.Query("filter_user_id")

	type VehicleUtil struct {
		VehicleID      uint    `json:"vehicle_id"`
		VehicleName    string  `json:"vehicle_name"`
		RegNumber      string  `json:"registration_number"`
		OwnerName      string  `json:"owner_name"`
		TotalTrips     int64   `json:"total_trips"`
		TotalDistKm    float64 `json:"total_distance_km"`
		TotalDurationH float64 `json:"total_duration_h"`
		UtilizationPct float64 `json:"utilization_pct"`
	}

	var results []VehicleUtil

	query := db.Table("vehicles v").
		Select(`v.id as vehicle_id, v.name as vehicle_name, v.registration_number as reg_number,
			CONCAT(COALESCE(u.first_name,''), ' ', COALESCE(u.last_name,'')) as owner_name,
			COUNT(t.id) as total_trips,
			COALESCE(SUM(t.distance_m)/1000, 0) as total_dist_km,
			COALESCE(SUM(t.duration_seconds)/3600, 0) as total_duration_h,
			ROUND(COALESCE(SUM(t.duration_seconds), 0) / (30 * 24 * 3600) * 100, 2) as utilization_pct`).
		Joins("LEFT JOIN users u ON u.id = v.user_id").
		Joins("LEFT JOIN trips t ON t.vehicle_id = v.id AND t.start_timestamp >= CURRENT_TIMESTAMP - INTERVAL '30 days'").
		Where("v.deleted_at IS NULL").
		Group("v.id, v.name, v.registration_number, u.first_name, u.last_name").
		Order("total_dist_km DESC")

	if isAdmin && filterUserID != "" {
		query = query.Where("v.user_id = ?", filterUserID)
	} else if !isAdmin {
		query = query.Where("v.user_id = ?", userID)
	}
	// isAdmin && filterUserID == "" → no extra WHERE, shows all vehicles

	query.Scan(&results)

	c.JSON(http.StatusOK, models.SuccessResponse(results))
}
