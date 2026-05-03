package handlers

import (
	"encoding/json"
	"fleet-management/internal/api/middleware"
	"fleet-management/internal/database"
	"fleet-management/internal/models"
	"net/http"
	"time"

	"github.com/gin-gonic/gin"
)

type AdvancedReportHandler struct{}

func NewAdvancedReportHandler() *AdvancedReportHandler { return &AdvancedReportHandler{} }

// ─── helpers ────────────────────────────────────────────────────────────────

func dateFilters(c *gin.Context) (string, string) {
	return c.DefaultQuery("date_from", ""), c.DefaultQuery("date_to", "")
}

// ─── Report History ──────────────────────────────────────────────────────────

func (h *AdvancedReportHandler) GetHistory(c *gin.Context) {
	userID := middleware.GetUserID(c)
	db := database.GetDB()

	type HistoryRow struct {
		ReportType  string    `json:"report_type"`
		GeneratedAt time.Time `json:"generated_at"`
		RowCount    int       `json:"row_count"`
	}

	var rows []HistoryRow
	db.Model(&models.ReportHistory{}).
		Select("report_type, MAX(generated_at) as generated_at, row_count").
		Where("user_id = ?", userID).
		Group("report_type").
		Order("generated_at DESC").
		Scan(&rows)

	result := map[string]HistoryRow{}
	for _, r := range rows {
		result[r.ReportType] = r
	}
	c.JSON(http.StatusOK, models.SuccessResponse(result))
}

func (h *AdvancedReportHandler) RecordHistory(c *gin.Context) {
	userID := middleware.GetUserID(c)

	var req struct {
		ReportType string `json:"report_type" binding:"required"`
		RowCount   int    `json:"row_count"`
		Parameters any    `json:"parameters"`
	}
	if err := c.ShouldBindJSON(&req); err != nil {
		c.JSON(http.StatusBadRequest, models.ErrorResponse(err.Error()))
		return
	}

	paramsJSON, _ := json.Marshal(req.Parameters)
	history := models.ReportHistory{
		UserID:      userID,
		ReportType:  req.ReportType,
		GeneratedAt: time.Now().UTC(),
		Parameters:  models.JSON(paramsJSON),
		RowCount:    req.RowCount,
	}

	db := database.GetDB()
	db.Create(&history)
	c.JSON(http.StatusCreated, models.SuccessResponse(history))
}

// ─── 1. Vehicle Summary Report ───────────────────────────────────────────────

func (h *AdvancedReportHandler) VehicleSummary(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)
	db := database.GetDB()
	dateFrom, dateTo := dateFilters(c)
	vehicleID := c.Query("vehicle_id")
	filterUserID := c.Query("filter_user_id")

	type Row struct {
		VehicleNumber  string  `json:"vehicle_number"`
		VehicleName    string  `json:"vehicle_name"`
		DistanceKm     float64 `json:"distance_km"`
		RunningTimeH   float64 `json:"running_time_h"`
		IdleTimeH      float64 `json:"idle_time_h"`
		FuelConsumedL  float64 `json:"fuel_consumed_l"`
		TripsCount     int64   `json:"trips_count"`
		AvgSpeedKmh    float64 `json:"avg_speed_kmh"`
		MaxSpeedKmh    int16   `json:"max_speed_kmh"`
		OverspeedCount int64   `json:"overspeed_count"`
	}

	q := db.Table("vehicles v").
		Select(`v.registration_number as vehicle_number, v.name as vehicle_name,
			COALESCE(SUM(t.distance_m)/1000,0) as distance_km,
			COALESCE(SUM(t.duration_seconds)/3600,0) as running_time_h,
			COALESCE(SUM(t.idle_time_seconds)/3600,0) as idle_time_h,
			COALESCE(SUM(t.fuel_consumed_l),0) as fuel_consumed_l,
			COUNT(t.id) as trips_count,
			COALESCE(AVG(t.avg_speed_kmh),0) as avg_speed_kmh,
			COALESCE(MAX(t.max_speed_kmh),0) as max_speed_kmh,
			COALESCE(SUM(t.overspeed_count),0) as overspeed_count`).
		Joins("LEFT JOIN trips t ON t.vehicle_id = v.id AND t.status = 'completed'").
		Where("v.deleted_at IS NULL").
		Group("v.id")

	if !isAdmin {
		q = q.Where("v.user_id = ?", userID)
	} else if filterUserID != "" {
		q = q.Where("v.user_id = ?", filterUserID)
	}

	if dateFrom != "" {
		q = q.Where("t.start_timestamp >= ? OR t.id IS NULL", dateFrom)
	}
	if dateTo != "" {
		q = q.Where("t.start_timestamp <= ? OR t.id IS NULL", dateTo)
	}
	if vehicleID != "" {
		q = q.Where("v.id = ?", vehicleID)
	}

	var rows []Row
	q.Scan(&rows)
	c.JSON(http.StatusOK, models.SuccessResponse(rows))
}

// ─── 2. Vehicle Movement Report ──────────────────────────────────────────────

func (h *AdvancedReportHandler) VehicleMovement(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)
	db := database.GetDB()
	dateFrom, dateTo := dateFilters(c)
	vehicleID := c.Query("vehicle_id")
	filterUserID := c.Query("filter_user_id")

	type Row struct {
		TripID         uint    `json:"trip_id"`
		VehicleNumber  string  `json:"vehicle_number"`
		VehicleName    string  `json:"vehicle_name"`
		DriverName     string  `json:"driver_name"`
		StartTime      string  `json:"start_time"`
		EndTime        string  `json:"end_time"`
		StartAddress   string  `json:"start_address"`
		EndAddress     string  `json:"end_address"`
		DistanceKm     float64 `json:"distance_km"`
		DurationH      float64 `json:"duration_h"`
		AvgSpeedKmh    float64 `json:"avg_speed_kmh"`
		MaxSpeedKmh    int16   `json:"max_speed_kmh"`
		OverspeedCount int     `json:"overspeed_count"`
	}

	q := db.Table("trips t").
		Select(`t.id as trip_id,
			v.registration_number as vehicle_number, v.name as vehicle_name,
			CONCAT(COALESCE(d.first_name,''),' ',COALESCE(d.last_name,'')) as driver_name,
			t.start_timestamp as start_time, t.end_timestamp as end_time,
			t.start_address, t.end_address,
			COALESCE(t.distance_m/1000,0) as distance_km,
			COALESCE(t.duration_seconds/3600,0) as duration_h,
			t.avg_speed_kmh, t.max_speed_kmh, t.overspeed_count`).
		Joins("JOIN vehicles v ON v.id = t.vehicle_id").
		Joins("LEFT JOIN drivers d ON d.id = t.driver_id").
		Where("t.status = 'completed'").
		Order("t.start_timestamp DESC")

	if !isAdmin {
		q = q.Where("t.user_id = ?", userID)
	} else if filterUserID != "" {
		q = q.Where("t.user_id = ?", filterUserID)
	}

	if dateFrom != "" {
		q = q.Where("t.start_timestamp >= ?", dateFrom)
	}
	if dateTo != "" {
		q = q.Where("t.start_timestamp <= ?", dateTo)
	}
	if vehicleID != "" {
		q = q.Where("t.vehicle_id = ?", vehicleID)
	}

	var rows []Row
	q.Scan(&rows)
	c.JSON(http.StatusOK, models.SuccessResponse(rows))
}

// ─── 3. Vehicle Movement Summary ─────────────────────────────────────────────

func (h *AdvancedReportHandler) VehicleMovementSummary(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)
	db := database.GetDB()
	dateFrom, dateTo := dateFilters(c)
	vehicleID := c.Query("vehicle_id")
	filterUserID := c.Query("filter_user_id")

	type Row struct {
		VehicleNumber   string  `json:"vehicle_number"`
		VehicleName     string  `json:"vehicle_name"`
		TotalTrips      int64   `json:"total_trips"`
		TotalDistanceKm float64 `json:"total_distance_km"`
		TotalRunningH   float64 `json:"total_running_h"`
		TotalIdleH      float64 `json:"total_idle_h"`
		MaxSpeedKmh     int16   `json:"max_speed_kmh"`
		AvgSpeedKmh     float64 `json:"avg_speed_kmh"`
		OverspeedCount  int64   `json:"overspeed_count"`
	}

	q := db.Table("vehicles v").
		Select(`v.registration_number as vehicle_number, v.name as vehicle_name,
			COUNT(t.id) as total_trips,
			COALESCE(SUM(t.distance_m)/1000,0) as total_distance_km,
			COALESCE(SUM(t.duration_seconds)/3600,0) as total_running_h,
			COALESCE(SUM(t.idle_time_seconds)/3600,0) as total_idle_h,
			COALESCE(MAX(t.max_speed_kmh),0) as max_speed_kmh,
			COALESCE(AVG(t.avg_speed_kmh),0) as avg_speed_kmh,
			COALESCE(SUM(t.overspeed_count),0) as overspeed_count`).
		Joins("LEFT JOIN trips t ON t.vehicle_id = v.id AND t.status = 'completed'").
		Where("v.deleted_at IS NULL").
		Group("v.id")

	if !isAdmin {
		q = q.Where("v.user_id = ?", userID)
	} else if filterUserID != "" {
		q = q.Where("v.user_id = ?", filterUserID)
	}

	if dateFrom != "" {
		q = q.Where("t.start_timestamp >= ? OR t.id IS NULL", dateFrom)
	}
	if dateTo != "" {
		q = q.Where("t.start_timestamp <= ? OR t.id IS NULL", dateTo)
	}
	if vehicleID != "" {
		q = q.Where("v.id = ?", vehicleID)
	}

	var rows []Row
	q.Scan(&rows)
	c.JSON(http.StatusOK, models.SuccessResponse(rows))
}

// ─── 4. Ignition Instances Report ────────────────────────────────────────────

func (h *AdvancedReportHandler) IgnitionInstances(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)
	db := database.GetDB()
	dateFrom, dateTo := dateFilters(c)
	vehicleID := c.Query("vehicle_id")
	filterUserID := c.Query("filter_user_id")

	type Row struct {
		VehicleNumber   string  `json:"vehicle_number"`
		VehicleName     string  `json:"vehicle_name"`
		IgnitionOnTime  string  `json:"ignition_on_time"`
		IgnitionOffTime string  `json:"ignition_off_time"`
		DurationH       float64 `json:"duration_h"`
		DistanceKm      float64 `json:"distance_km"`
		StartAddress    string  `json:"start_address"`
	}

	q := db.Table("trips t").
		Select(`v.registration_number as vehicle_number, v.name as vehicle_name,
			t.start_timestamp as ignition_on_time,
			COALESCE(t.end_timestamp, NOW()) as ignition_off_time,
			COALESCE(t.duration_seconds/3600,0) as duration_h,
			COALESCE(t.distance_m/1000,0) as distance_km,
			t.start_address`).
		Joins("JOIN vehicles v ON v.id = t.vehicle_id").
		Order("t.start_timestamp DESC")

	if !isAdmin {
		q = q.Where("t.user_id = ?", userID)
	} else if filterUserID != "" {
		q = q.Where("t.user_id = ?", filterUserID)
	}

	if dateFrom != "" {
		q = q.Where("t.start_timestamp >= ?", dateFrom)
	}
	if dateTo != "" {
		q = q.Where("t.start_timestamp <= ?", dateTo)
	}
	if vehicleID != "" {
		q = q.Where("t.vehicle_id = ?", vehicleID)
	}

	var rows []Row
	q.Scan(&rows)
	c.JSON(http.StatusOK, models.SuccessResponse(rows))
}

// ─── 5. Idling Report ────────────────────────────────────────────────────────

func (h *AdvancedReportHandler) IdlingReport(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)
	db := database.GetDB()
	dateFrom, dateTo := dateFilters(c)
	vehicleID := c.Query("vehicle_id")
	filterUserID := c.Query("filter_user_id")

	type Row struct {
		VehicleNumber  string  `json:"vehicle_number"`
		VehicleName    string  `json:"vehicle_name"`
		Date           string  `json:"date"`
		TotalIdleTimeH float64 `json:"total_idle_time_h"`
		IdleTripsCount int64   `json:"idle_trips_count"`
	}

	q := db.Table("trips t").
		Select(`v.registration_number as vehicle_number, v.name as vehicle_name,
			DATE(t.start_timestamp) as date,
			COALESCE(SUM(t.idle_time_seconds)/3600,0) as total_idle_time_h,
			COUNT(t.id) as idle_trips_count`).
		Joins("JOIN vehicles v ON v.id = t.vehicle_id").
		Where("t.idle_time_seconds > 0").
		Group("v.id, DATE(t.start_timestamp)").
		Order("date DESC")

	if !isAdmin {
		q = q.Where("t.user_id = ?", userID)
	} else if filterUserID != "" {
		q = q.Where("t.user_id = ?", filterUserID)
	}

	if dateFrom != "" {
		q = q.Where("t.start_timestamp >= ?", dateFrom)
	}
	if dateTo != "" {
		q = q.Where("t.start_timestamp <= ?", dateTo)
	}
	if vehicleID != "" {
		q = q.Where("t.vehicle_id = ?", vehicleID)
	}

	var rows []Row
	q.Scan(&rows)
	c.JSON(http.StatusOK, models.SuccessResponse(rows))
}

// ─── 6. Idling Instances Report ──────────────────────────────────────────────

func (h *AdvancedReportHandler) IdlingInstances(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)
	db := database.GetDB()
	dateFrom, dateTo := dateFilters(c)
	vehicleID := c.Query("vehicle_id")
	filterUserID := c.Query("filter_user_id")

	type Row struct {
		VehicleNumber string  `json:"vehicle_number"`
		VehicleName   string  `json:"vehicle_name"`
		AlertTime     string  `json:"alert_time"`
		DurationMin   float64 `json:"duration_min"`
		Location      string  `json:"location"`
		Severity      string  `json:"severity"`
	}

	q := db.Table("alert_notifications an").
		Select(`v.registration_number as vehicle_number, v.name as vehicle_name,
			an.triggered_at as alert_time,
			0.0 as duration_min,
			'' as location,
			an.severity`).
		Joins("JOIN vehicles v ON v.id = an.vehicle_id").
		Where("an.alert_type = 'idle'").
		Order("an.triggered_at DESC")

	if !isAdmin {
		var vehicleIDs []uint
		vq := db.Model(&models.Vehicle{}).Where("user_id = ? AND deleted_at IS NULL", userID)
		if vehicleID != "" {
			vq = vq.Where("id = ?", vehicleID)
		}
		vq.Pluck("id", &vehicleIDs)
		if len(vehicleIDs) > 0 {
			q = q.Where("an.vehicle_id IN ?", vehicleIDs)
		} else {
			c.JSON(http.StatusOK, models.SuccessResponse([]Row{}))
			return
		}
	} else if filterUserID != "" {
		var vehicleIDs []uint
		vq := db.Model(&models.Vehicle{}).Where("user_id = ? AND deleted_at IS NULL", filterUserID)
		if vehicleID != "" {
			vq = vq.Where("id = ?", vehicleID)
		}
		vq.Pluck("id", &vehicleIDs)
		if len(vehicleIDs) > 0 {
			q = q.Where("an.vehicle_id IN ?", vehicleIDs)
		}
	} else if vehicleID != "" {
		q = q.Where("an.vehicle_id = ?", vehicleID)
	}

	if dateFrom != "" {
		q = q.Where("an.triggered_at >= ?", dateFrom)
	}
	if dateTo != "" {
		q = q.Where("an.triggered_at <= ?", dateTo)
	}

	var rows []Row
	q.Scan(&rows)
	c.JSON(http.StatusOK, models.SuccessResponse(rows))
}

// ─── 7. Idling on Trips Report ───────────────────────────────────────────────

func (h *AdvancedReportHandler) IdlingOnTrips(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)
	db := database.GetDB()
	dateFrom, dateTo := dateFilters(c)
	vehicleID := c.Query("vehicle_id")
	filterUserID := c.Query("filter_user_id")

	type Row struct {
		TripID        uint    `json:"trip_id"`
		VehicleNumber string  `json:"vehicle_number"`
		VehicleName   string  `json:"vehicle_name"`
		AlertTime     string  `json:"alert_time"`
		IdleTimeMin   float64 `json:"idle_time_min"`
		TripStart     string  `json:"trip_start"`
		TripEnd       string  `json:"trip_end"`
	}

	q := db.Table("alert_notifications an").
		Select(`an.id as trip_id, v.registration_number as vehicle_number, v.name as vehicle_name,
			an.triggered_at as alert_time,
			0.0 as idle_time_min,
			t.start_timestamp as trip_start,
			t.end_timestamp as trip_end`).
		Joins("JOIN vehicles v ON v.id = an.vehicle_id").
		Joins("LEFT JOIN trips t ON t.vehicle_id = an.vehicle_id AND an.triggered_at BETWEEN t.start_timestamp AND COALESCE(t.end_timestamp, NOW())").
		Where("an.alert_type = 'idle'").
		Order("an.triggered_at DESC")

	if !isAdmin {
		q = q.Where("v.user_id = ?", userID)
	} else if filterUserID != "" {
		q = q.Where("v.user_id = ?", filterUserID)
	}

	if vehicleID != "" {
		q = q.Where("an.vehicle_id = ?", vehicleID)
	}
	if dateFrom != "" {
		q = q.Where("an.triggered_at >= ?", dateFrom)
	}
	if dateTo != "" {
		q = q.Where("an.triggered_at <= ?", dateTo)
	}

	var rows []Row
	q.Scan(&rows)
	c.JSON(http.StatusOK, models.SuccessResponse(rows))
}

// ─── 8. Stoppage Instances Report ────────────────────────────────────────────

func (h *AdvancedReportHandler) StoppageInstances(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)
	db := database.GetDB()
	dateFrom, dateTo := dateFilters(c)
	vehicleID := c.Query("vehicle_id")
	filterUserID := c.Query("filter_user_id")

	type Row struct {
		VehicleNumber string  `json:"vehicle_number"`
		VehicleName   string  `json:"vehicle_name"`
		StopTime      string  `json:"stop_time"`
		ResumeTime    string  `json:"resume_time"`
		DurationMin   float64 `json:"duration_min"`
		Location      string  `json:"location"`
	}

	q := db.Table("alert_notifications an").
		Select(`v.registration_number as vehicle_number, v.name as vehicle_name,
			an.triggered_at as stop_time,
			an.triggered_at as resume_time,
			0.0 as duration_min,
			'' as location`).
		Joins("JOIN vehicles v ON v.id = an.vehicle_id").
		Where("an.alert_type IN ('geofence_exit','overspeed')").
		Order("an.triggered_at DESC")

	if !isAdmin {
		var vehicleIDs []uint
		vq := db.Model(&models.Vehicle{}).Where("user_id = ? AND deleted_at IS NULL", userID)
		if vehicleID != "" {
			vq = vq.Where("id = ?", vehicleID)
		}
		vq.Pluck("id", &vehicleIDs)
		if len(vehicleIDs) > 0 {
			q = q.Where("an.vehicle_id IN ?", vehicleIDs)
		} else {
			c.JSON(http.StatusOK, models.SuccessResponse([]Row{}))
			return
		}
	} else if filterUserID != "" {
		var vehicleIDs []uint
		vq := db.Model(&models.Vehicle{}).Where("user_id = ? AND deleted_at IS NULL", filterUserID)
		if vehicleID != "" {
			vq = vq.Where("id = ?", vehicleID)
		}
		vq.Pluck("id", &vehicleIDs)
		if len(vehicleIDs) > 0 {
			q = q.Where("an.vehicle_id IN ?", vehicleIDs)
		}
	} else if vehicleID != "" {
		q = q.Where("an.vehicle_id = ?", vehicleID)
	}

	if dateFrom != "" {
		q = q.Where("an.triggered_at >= ?", dateFrom)
	}
	if dateTo != "" {
		q = q.Where("an.triggered_at <= ?", dateTo)
	}

	var rows []Row
	q.Scan(&rows)
	c.JSON(http.StatusOK, models.SuccessResponse(rows))
}

// ─── 9. Alert Log Report ─────────────────────────────────────────────────────

func (h *AdvancedReportHandler) AlertLog(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)
	db := database.GetDB()
	dateFrom, dateTo := dateFilters(c)
	vehicleID := c.Query("vehicle_id")
	alertType := c.Query("alert_type")
	filterUserID := c.Query("filter_user_id")

	type Row struct {
		VehicleNumber  string `json:"vehicle_number"`
		VehicleName    string `json:"vehicle_name"`
		AlertType      string `json:"alert_type"`
		Title          string `json:"title"`
		Severity       string `json:"severity"`
		TriggeredAt    string `json:"triggered_at"`
		IsRead         bool   `json:"is_read"`
		IsAcknowledged bool   `json:"is_acknowledged"`
	}

	q := db.Table("alert_notifications an").
		Select(`v.registration_number as vehicle_number, v.name as vehicle_name,
			an.alert_type, an.title, an.severity,
			an.triggered_at, an.is_read, an.is_acknowledged`).
		Joins("JOIN vehicles v ON v.id = an.vehicle_id").
		Order("an.triggered_at DESC")

	if !isAdmin {
		var vehicleIDs []uint
		vq := db.Model(&models.Vehicle{}).Where("user_id = ? AND deleted_at IS NULL", userID)
		if vehicleID != "" {
			vq = vq.Where("id = ?", vehicleID)
		}
		vq.Pluck("id", &vehicleIDs)
		if len(vehicleIDs) > 0 {
			q = q.Where("an.vehicle_id IN ?", vehicleIDs)
		} else {
			c.JSON(http.StatusOK, models.SuccessResponse([]Row{}))
			return
		}
	} else if filterUserID != "" {
		var vehicleIDs []uint
		vq := db.Model(&models.Vehicle{}).Where("user_id = ? AND deleted_at IS NULL", filterUserID)
		if vehicleID != "" {
			vq = vq.Where("id = ?", vehicleID)
		}
		vq.Pluck("id", &vehicleIDs)
		if len(vehicleIDs) > 0 {
			q = q.Where("an.vehicle_id IN ?", vehicleIDs)
		}
	} else if vehicleID != "" {
		q = q.Where("an.vehicle_id = ?", vehicleID)
	}

	if alertType != "" {
		q = q.Where("an.alert_type = ?", alertType)
	}
	if dateFrom != "" {
		q = q.Where("an.triggered_at >= ?", dateFrom)
	}
	if dateTo != "" {
		q = q.Where("an.triggered_at <= ?", dateTo)
	}

	var rows []Row
	q.Scan(&rows)
	c.JSON(http.StatusOK, models.SuccessResponse(rows))
}

// ─── 10. Detailed Document Report ────────────────────────────────────────────

func (h *AdvancedReportHandler) DocumentDetail(c *gin.Context) {
	db := database.GetDB()
	entityType := c.Query("entity_type")
	expiringSoon := c.Query("expiring_soon")

	q := db.Model(&models.Document{}).Where("is_active = ?", true)
	if entityType != "" {
		q = q.Where("entity_type = ?", entityType)
	}
	if expiringSoon == "true" {
		q = q.Where("expiry_date <= CURRENT_DATE + INTERVAL '30 days' AND expiry_date >= CURRENT_DATE")
	}

	var docs []models.Document
	q.Order("expiry_date ASC").Find(&docs)
	c.JSON(http.StatusOK, models.SuccessResponse(docs))
}

// ─── 11. Driver Activity Log ─────────────────────────────────────────────────

func (h *AdvancedReportHandler) DriverActivity(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)
	db := database.GetDB()
	dateFrom, dateTo := dateFilters(c)
	driverID := c.Query("driver_id")
	filterUserID := c.Query("filter_user_id")

	type Row struct {
		DriverName      string  `json:"driver_name"`
		EmployeeID      string  `json:"employee_id"`
		VehicleNumber   string  `json:"vehicle_number"`
		VehicleName     string  `json:"vehicle_name"`
		AssignedFrom    string  `json:"assigned_from"`
		AssignedTo      string  `json:"assigned_to"`
		TripsCount      int64   `json:"trips_count"`
		TotalDistanceKm float64 `json:"total_distance_km"`
		TotalDurationH  float64 `json:"total_duration_h"`
	}

	q := db.Table("driver_vehicle_assignments dva").
		Select(`CONCAT(d.first_name,' ',d.last_name) as driver_name,
			d.employee_id,
			v.registration_number as vehicle_number, v.name as vehicle_name,
			dva.assigned_at as assigned_from,
			dva.unassigned_at as assigned_to,
			COUNT(DISTINCT t.id) as trips_count,
			COALESCE(SUM(t.distance_m)/1000,0) as total_distance_km,
			COALESCE(SUM(t.duration_seconds)/3600,0) as total_duration_h`).
		Joins("JOIN drivers d ON d.id = dva.driver_id").
		Joins("JOIN vehicles v ON v.id = dva.vehicle_id").
		Joins("LEFT JOIN trips t ON t.driver_id = d.id AND t.vehicle_id = v.id").
		Group("dva.id").
		Order("dva.assigned_at DESC")

	if !isAdmin {
		q = q.Where("d.user_id = ?", userID)
	} else if filterUserID != "" {
		q = q.Where("d.user_id = ?", filterUserID)
	}

	if driverID != "" {
		q = q.Where("d.id = ?", driverID)
	}
	if dateFrom != "" {
		q = q.Where("dva.assigned_at >= ?", dateFrom)
	}
	if dateTo != "" {
		q = q.Where("dva.assigned_at <= ?", dateTo)
	}

	var rows []Row
	q.Scan(&rows)
	c.JSON(http.StatusOK, models.SuccessResponse(rows))
}

// ─── 12. Current Vehicle Movement Status ─────────────────────────────────────

func (h *AdvancedReportHandler) CurrentStatus(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)
	db := database.GetDB()
	filterUserID := c.Query("filter_user_id")

	type Row struct {
		VehicleNumber string  `json:"vehicle_number"`
		VehicleName   string  `json:"vehicle_name"`
		VehicleType   string  `json:"vehicle_type"`
		Status        string  `json:"status"`
		SpeedKmh      int16   `json:"speed_kmh"`
		Ignition      bool    `json:"ignition"`
		Movement      bool    `json:"movement"`
		Latitude      float64 `json:"latitude"`
		Longitude     float64 `json:"longitude"`
		LastSeen      string  `json:"last_seen"`
		DriverName    string  `json:"driver_name"`
		GsmSignal     int8    `json:"gsm_signal"`
	}

	q := db.Table("vehicles v").
		Select(`v.registration_number as vehicle_number, v.name as vehicle_name,
			v.vehicle_type,
			CASE WHEN vlp.updated_at >= CURRENT_TIMESTAMP - INTERVAL '5 minutes' THEN
				CASE WHEN vlp.ignition AND vlp.speed_kmh > 0 THEN 'Moving'
					WHEN vlp.ignition THEN 'Idle'
					ELSE 'Stopped' END
			ELSE 'Offline' END as status,
			COALESCE(vlp.speed_kmh,0) as speed_kmh,
			COALESCE(vlp.ignition,false) as ignition,
			COALESCE(vlp.movement,false) as movement,
			COALESCE(vlp.latitude,0) as latitude,
			COALESCE(vlp.longitude,0) as longitude,
			vlp.updated_at as last_seen,
			CONCAT(COALESCE(d.first_name,''),' ',COALESCE(d.last_name,'')) as driver_name,
			COALESCE(vlp.gsm_signal,0) as gsm_signal`).
		Joins("LEFT JOIN vehicle_last_positions vlp ON vlp.vehicle_id = v.id").
		Joins("LEFT JOIN driver_vehicle_assignments dva ON dva.vehicle_id = v.id AND dva.is_active = ?", true).
		Joins("LEFT JOIN drivers d ON d.id = dva.driver_id").
		Where("v.deleted_at IS NULL")

	if !isAdmin {
		q = q.Where("v.user_id = ?", userID)
	} else if filterUserID != "" {
		q = q.Where("v.user_id = ?", filterUserID)
	}

	var rows []Row
	q.Scan(&rows)
	c.JSON(http.StatusOK, models.SuccessResponse(rows))
}

// ─── 13. Daily Distance Report ───────────────────────────────────────────────

func (h *AdvancedReportHandler) DailyDistance(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)
	db := database.GetDB()
	dateFrom, dateTo := dateFilters(c)
	vehicleID := c.Query("vehicle_id")
	filterUserID := c.Query("filter_user_id")

	type Row struct {
		Date          string  `json:"date"`
		VehicleNumber string  `json:"vehicle_number"`
		VehicleName   string  `json:"vehicle_name"`
		DistanceKm    float64 `json:"distance_km"`
		TripsCount    int64   `json:"trips_count"`
		RunningTimeH  float64 `json:"running_time_h"`
	}

	q := db.Table("trips t").
		Select(`DATE(t.start_timestamp) as date,
			v.registration_number as vehicle_number, v.name as vehicle_name,
			COALESCE(SUM(t.distance_m)/1000,0) as distance_km,
			COUNT(t.id) as trips_count,
			COALESCE(SUM(t.duration_seconds)/3600,0) as running_time_h`).
		Joins("JOIN vehicles v ON v.id = t.vehicle_id").
		Where("t.status = 'completed'").
		Group("DATE(t.start_timestamp), v.id").
		Order("date DESC, v.name ASC")

	if !isAdmin {
		q = q.Where("t.user_id = ?", userID)
	} else if filterUserID != "" {
		q = q.Where("t.user_id = ?", filterUserID)
	}

	if dateFrom != "" {
		q = q.Where("t.start_timestamp >= ?", dateFrom)
	}
	if dateTo != "" {
		q = q.Where("t.start_timestamp <= ?", dateTo)
	}
	if vehicleID != "" {
		q = q.Where("t.vehicle_id = ?", vehicleID)
	}

	var rows []Row
	q.Scan(&rows)
	c.JSON(http.StatusOK, models.SuccessResponse(rows))
}

// ─── 14. Movement by Geofences ───────────────────────────────────────────────

func (h *AdvancedReportHandler) MovementByGeofence(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)
	db := database.GetDB()
	dateFrom, dateTo := dateFilters(c)
	vehicleID := c.Query("vehicle_id")
	filterUserID := c.Query("filter_user_id")

	type Row struct {
		GeofenceName  string `json:"geofence_name"`
		VehicleNumber string `json:"vehicle_number"`
		VehicleName   string `json:"vehicle_name"`
		EventType     string `json:"event_type"`
		EventTime     string `json:"event_time"`
		DriverName    string `json:"driver_name"`
	}

	q := db.Table("geofence_events ge").
		Select(`g.name as geofence_name,
			v.registration_number as vehicle_number, v.name as vehicle_name,
			ge.event_type,
			ge.event_time,
			CONCAT(COALESCE(d.first_name,''),' ',COALESCE(d.last_name,'')) as driver_name`).
		Joins("JOIN geofences g ON g.id = ge.geofence_id").
		Joins("JOIN vehicles v ON v.id = ge.vehicle_id").
		Joins("LEFT JOIN driver_vehicle_assignments dva ON dva.vehicle_id = v.id AND dva.is_active = ?", true).
		Joins("LEFT JOIN drivers d ON d.id = dva.driver_id").
		Order("ge.event_time DESC")

	if !isAdmin {
		var vehicleIDs []uint
		vq := db.Model(&models.Vehicle{}).Where("user_id = ? AND deleted_at IS NULL", userID)
		if vehicleID != "" {
			vq = vq.Where("id = ?", vehicleID)
		}
		vq.Pluck("id", &vehicleIDs)
		if len(vehicleIDs) > 0 {
			q = q.Where("ge.vehicle_id IN ?", vehicleIDs)
		} else {
			c.JSON(http.StatusOK, models.SuccessResponse([]Row{}))
			return
		}
	} else if filterUserID != "" {
		var vehicleIDs []uint
		vq := db.Model(&models.Vehicle{}).Where("user_id = ? AND deleted_at IS NULL", filterUserID)
		if vehicleID != "" {
			vq = vq.Where("id = ?", vehicleID)
		}
		vq.Pluck("id", &vehicleIDs)
		if len(vehicleIDs) > 0 {
			q = q.Where("ge.vehicle_id IN ?", vehicleIDs)
		}
	} else if vehicleID != "" {
		q = q.Where("ge.vehicle_id = ?", vehicleID)
	}

	if dateFrom != "" {
		q = q.Where("ge.event_time >= ?", dateFrom)
	}
	if dateTo != "" {
		q = q.Where("ge.event_time <= ?", dateTo)
	}

	var rows []Row
	q.Scan(&rows)
	c.JSON(http.StatusOK, models.SuccessResponse(rows))
}

// ─── 15. Geofence Trip Count ─────────────────────────────────────────────────

func (h *AdvancedReportHandler) GeofenceTripCount(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)
	db := database.GetDB()
	dateFrom, dateTo := dateFilters(c)
	filterUserID := c.Query("filter_user_id")

	type Row struct {
		GeofenceName  string `json:"geofence_name"`
		VehicleNumber string `json:"vehicle_number"`
		VehicleName   string `json:"vehicle_name"`
		EnterCount    int64  `json:"enter_count"`
		ExitCount     int64  `json:"exit_count"`
	}

	q := db.Table("geofence_events ge").
		Select(`g.name as geofence_name,
			v.registration_number as vehicle_number, v.name as vehicle_name,
			SUM(CASE WHEN ge.event_type='enter' THEN 1 ELSE 0 END) as enter_count,
			SUM(CASE WHEN ge.event_type='exit' THEN 1 ELSE 0 END) as exit_count`).
		Joins("JOIN geofences g ON g.id = ge.geofence_id").
		Joins("JOIN vehicles v ON v.id = ge.vehicle_id").
		Group("g.id, v.id").
		Order("enter_count DESC")

	if !isAdmin {
		var vehicleIDs []uint
		db.Model(&models.Vehicle{}).Where("user_id = ? AND deleted_at IS NULL", userID).Pluck("id", &vehicleIDs)
		if len(vehicleIDs) > 0 {
			q = q.Where("ge.vehicle_id IN ?", vehicleIDs)
		} else {
			c.JSON(http.StatusOK, models.SuccessResponse([]Row{}))
			return
		}
	} else if filterUserID != "" {
		var vehicleIDs []uint
		db.Model(&models.Vehicle{}).Where("user_id = ? AND deleted_at IS NULL", filterUserID).Pluck("id", &vehicleIDs)
		if len(vehicleIDs) > 0 {
			q = q.Where("ge.vehicle_id IN ?", vehicleIDs)
		}
	}

	if dateFrom != "" {
		q = q.Where("ge.event_time >= ?", dateFrom)
	}
	if dateTo != "" {
		q = q.Where("ge.event_time <= ?", dateTo)
	}

	var rows []Row
	q.Scan(&rows)
	c.JSON(http.StatusOK, models.SuccessResponse(rows))
}

// ─── 16. Completed Maintenance ───────────────────────────────────────────────

func (h *AdvancedReportHandler) MaintenanceCompleted(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)
	db := database.GetDB()
	dateFrom, dateTo := dateFilters(c)
	vehicleID := c.Query("vehicle_id")
	filterUserID := c.Query("filter_user_id")

	var vehicleIDs []uint
	if !isAdmin {
		vq := db.Model(&models.Vehicle{}).Where("user_id = ? AND deleted_at IS NULL", userID)
		if vehicleID != "" {
			vq = vq.Where("id = ?", vehicleID)
		}
		vq.Pluck("id", &vehicleIDs)
	} else if filterUserID != "" {
		vq := db.Model(&models.Vehicle{}).Where("user_id = ? AND deleted_at IS NULL", filterUserID)
		if vehicleID != "" {
			vq = vq.Where("id = ?", vehicleID)
		}
		vq.Pluck("id", &vehicleIDs)
	}

	q := db.Preload("Vehicle").Preload("MaintenanceType").Preload("Vendor").
		Where("status = 'completed'").
		Order("service_date DESC")

	if len(vehicleIDs) > 0 {
		q = q.Where("vehicle_id IN ?", vehicleIDs)
	} else if !isAdmin {
		c.JSON(http.StatusOK, models.SuccessResponse([]models.MaintenanceRecord{}))
		return
	} else if vehicleID != "" {
		q = q.Where("vehicle_id = ?", vehicleID)
	}

	if dateFrom != "" {
		q = q.Where("service_date >= ?", dateFrom)
	}
	if dateTo != "" {
		q = q.Where("service_date <= ?", dateTo)
	}

	var records []models.MaintenanceRecord
	q.Find(&records)
	c.JSON(http.StatusOK, models.SuccessResponse(records))
}

// ─── 17. Trip Performance Report ─────────────────────────────────────────────

func (h *AdvancedReportHandler) TripPerformance(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)
	db := database.GetDB()
	dateFrom, dateTo := dateFilters(c)
	vehicleID := c.Query("vehicle_id")
	driverID := c.Query("driver_id")
	filterUserID := c.Query("filter_user_id")

	type Row struct {
		TripID          uint    `json:"trip_id"`
		VehicleNumber   string  `json:"vehicle_number"`
		VehicleName     string  `json:"vehicle_name"`
		DriverName      string  `json:"driver_name"`
		StartTime       string  `json:"start_time"`
		EndTime         string  `json:"end_time"`
		DistanceKm      float64 `json:"distance_km"`
		DurationH       float64 `json:"duration_h"`
		AvgSpeedKmh     float64 `json:"avg_speed_kmh"`
		MaxSpeedKmh     int16   `json:"max_speed_kmh"`
		OverspeedCount  int     `json:"overspeed_count"`
		HarshBrakeCount int     `json:"harsh_brake_count"`
		HarshAccelCount int     `json:"harsh_accel_count"`
		IdleTimeH       float64 `json:"idle_time_h"`
		FuelConsumedL   float64 `json:"fuel_consumed_l"`
		StartAddress    string  `json:"start_address"`
		EndAddress      string  `json:"end_address"`
	}

	q := db.Table("trips t").
		Select(`t.id as trip_id,
			v.registration_number as vehicle_number, v.name as vehicle_name,
			CONCAT(COALESCE(d.first_name,''),' ',COALESCE(d.last_name,'')) as driver_name,
			t.start_timestamp as start_time, t.end_timestamp as end_time,
			COALESCE(t.distance_m/1000,0) as distance_km,
			COALESCE(t.duration_seconds/3600,0) as duration_h,
			t.avg_speed_kmh, t.max_speed_kmh,
			t.overspeed_count, t.harsh_brake_count, t.harsh_accel_count,
			COALESCE(t.idle_time_seconds/3600,0) as idle_time_h,
			COALESCE(t.fuel_consumed_l,0) as fuel_consumed_l,
			t.start_address, t.end_address`).
		Joins("JOIN vehicles v ON v.id = t.vehicle_id").
		Joins("LEFT JOIN drivers d ON d.id = t.driver_id").
		Where("t.status = 'completed'").
		Order("t.start_timestamp DESC")

	if !isAdmin {
		q = q.Where("t.user_id = ?", userID)
	} else if filterUserID != "" {
		q = q.Where("t.user_id = ?", filterUserID)
	}

	if dateFrom != "" {
		q = q.Where("t.start_timestamp >= ?", dateFrom)
	}
	if dateTo != "" {
		q = q.Where("t.start_timestamp <= ?", dateTo)
	}
	if vehicleID != "" {
		q = q.Where("t.vehicle_id = ?", vehicleID)
	}
	if driverID != "" {
		q = q.Where("t.driver_id = ?", driverID)
	}

	var rows []Row
	q.Scan(&rows)
	c.JSON(http.StatusOK, models.SuccessResponse(rows))
}

// ─── 18. Completed Trips ─────────────────────────────────────────────────────

func (h *AdvancedReportHandler) CompletedTrips(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)
	db := database.GetDB()
	dateFrom, dateTo := dateFilters(c)
	vehicleID := c.Query("vehicle_id")
	filterUserID := c.Query("filter_user_id")

	q := db.Preload("Vehicle").Preload("Driver").
		Where("status = 'completed'").
		Order("start_timestamp DESC")

	if !isAdmin {
		q = q.Where("user_id = ?", userID)
	} else if filterUserID != "" {
		q = q.Where("user_id = ?", filterUserID)
	}

	if dateFrom != "" {
		q = q.Where("start_timestamp >= ?", dateFrom)
	}
	if dateTo != "" {
		q = q.Where("start_timestamp <= ?", dateTo)
	}
	if vehicleID != "" {
		q = q.Where("vehicle_id = ?", vehicleID)
	}

	var trips []models.Trip
	q.Find(&trips)
	c.JSON(http.StatusOK, models.SuccessResponse(trips))
}

// ─── 19. Ongoing Trips ───────────────────────────────────────────────────────

func (h *AdvancedReportHandler) OngoingTrips(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)
	db := database.GetDB()
	vehicleID := c.Query("vehicle_id")
	filterUserID := c.Query("filter_user_id")

	q := db.Preload("Vehicle").Preload("Driver").
		Where("status = 'ongoing'").
		Order("start_timestamp DESC")

	if !isAdmin {
		q = q.Where("user_id = ?", userID)
	} else if filterUserID != "" {
		q = q.Where("user_id = ?", filterUserID)
	}

	if vehicleID != "" {
		q = q.Where("vehicle_id = ?", vehicleID)
	}

	var trips []models.Trip
	q.Find(&trips)
	c.JSON(http.StatusOK, models.SuccessResponse(trips))
}

// ─── 20. Standard Driver Scorecard ───────────────────────────────────────────

func (h *AdvancedReportHandler) DriverScorecard(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)
	db := database.GetDB()
	dateFrom, dateTo := dateFilters(c)
	driverID := c.Query("driver_id")
	filterUserID := c.Query("filter_user_id")

	q := db.Preload("Driver").
		Order("overall_score DESC")

	if !isAdmin {
		q = q.Where("driver_id IN (SELECT id FROM drivers WHERE user_id = ? AND deleted_at IS NULL)", userID)
	} else if filterUserID != "" {
		q = q.Where("driver_id IN (SELECT id FROM drivers WHERE user_id = ? AND deleted_at IS NULL)", filterUserID)
	}

	if driverID != "" {
		q = q.Where("driver_id = ?", driverID)
	}
	if dateFrom != "" {
		q = q.Where("period_start >= ?", dateFrom)
	}
	if dateTo != "" {
		q = q.Where("period_end <= ?", dateTo)
	}

	var scores []models.DriverPerformanceScore
	q.Find(&scores)
	c.JSON(http.StatusOK, models.SuccessResponse(scores))
}

// ─── 21. Expense Report (extended) ───────────────────────────────────────────

func (h *AdvancedReportHandler) ExpenseReport(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)
	db := database.GetDB()
	dateFrom, dateTo := dateFilters(c)
	vehicleID := c.Query("vehicle_id")
	filterUserID := c.Query("filter_user_id")

	q := db.Preload("Vehicle").Preload("Driver").Preload("Category").Preload("Vendor").
		Order("expense_date DESC")

	if !isAdmin {
		q = q.Where("user_id = ?", userID)
	} else if filterUserID != "" {
		q = q.Where("user_id = ?", filterUserID)
	}

	if dateFrom != "" {
		q = q.Where("expense_date >= ?", dateFrom)
	}
	if dateTo != "" {
		q = q.Where("expense_date <= ?", dateTo)
	}
	if vehicleID != "" {
		q = q.Where("vehicle_id = ?", vehicleID)
	}

	var expenses []models.Expense
	q.Find(&expenses)
	c.JSON(http.StatusOK, models.SuccessResponse(expenses))
}

// ─── 22. Immobilization Log (stub) ───────────────────────────────────────────

func (h *AdvancedReportHandler) ImmobilizationLog(c *gin.Context) {
	type Row struct {
		Date            string `json:"date"`
		VehicleNumber   string `json:"vehicle_number"`
		Type            string `json:"type"`
		Status          string `json:"status"`
		RequestedBy     string `json:"requested_by"`
		Reason          string `json:"reason"`
		CreatedTime     string `json:"created_time"`
		UpdatedTime     string `json:"updated_time"`
		VehicleLocation string `json:"vehicle_location"`
	}
	c.JSON(http.StatusOK, models.SuccessResponse([]Row{}))
}

// ─── 23. Rotation Instances (stub) ───────────────────────────────────────────

func (h *AdvancedReportHandler) RotationInstances(c *gin.Context) {
	type Row struct {
		Date          string  `json:"date"`
		VehicleNumber string  `json:"vehicle_number"`
		Direction     string  `json:"direction"`
		SpeedRpm      float64 `json:"speed_rpm"`
		Rotations     int     `json:"rotations"`
		Timestamp     string  `json:"timestamp"`
	}
	c.JSON(http.StatusOK, models.SuccessResponse([]Row{}))
}

// ─── 24. Time Interval Distance ──────────────────────────────────────────────

func (h *AdvancedReportHandler) TimeIntervalDistance(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)
	db := database.GetDB()
	dateFrom, dateTo := dateFilters(c)
	vehicleID := c.Query("vehicle_id")
	interval := c.DefaultQuery("interval_hours", "1")
	filterUserID := c.Query("filter_user_id")

	type Row struct {
		PeriodStart   string  `json:"period_start"`
		PeriodEnd     string  `json:"period_end"`
		VehicleNumber string  `json:"vehicle_number"`
		VehicleName   string  `json:"vehicle_name"`
		DistanceKm    float64 `json:"distance_km"`
		AvgSpeedKmh   float64 `json:"avg_speed_kmh"`
	}

	q := db.Table("trips t").
		Select(`TO_CHAR(DATE_TRUNC('hour', t.start_timestamp), 'YYYY-MM-DD HH24:00:00') as period_start,
			TO_CHAR(DATE_TRUNC('hour', t.start_timestamp) + (? * INTERVAL '1 hour'), 'YYYY-MM-DD HH24:00:00') as period_end,
			v.registration_number as vehicle_number, v.name as vehicle_name,
			COALESCE(SUM(t.distance_m)/1000,0) as distance_km,
			COALESCE(AVG(t.avg_speed_kmh),0) as avg_speed_kmh`, interval).
		Joins("JOIN vehicles v ON v.id = t.vehicle_id").
		Where("t.status = 'completed'").
		Group("DATE_TRUNC('hour', t.start_timestamp), v.id, v.registration_number, v.name").
		Order("period_start DESC")

	if !isAdmin {
		q = q.Where("t.user_id = ?", userID)
	} else if filterUserID != "" {
		q = q.Where("t.user_id = ?", filterUserID)
	}

	if dateFrom != "" {
		q = q.Where("t.start_timestamp >= ?", dateFrom)
	}
	if dateTo != "" {
		q = q.Where("t.start_timestamp <= ?", dateTo)
	}
	if vehicleID != "" {
		q = q.Where("t.vehicle_id = ?", vehicleID)
	}

	var rows []Row
	q.Scan(&rows)
	c.JSON(http.StatusOK, models.SuccessResponse(rows))
}

// ─── 25. Speed Range Distance ────────────────────────────────────────────────

func (h *AdvancedReportHandler) SpeedRangeDistance(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)
	db := database.GetDB()
	dateFrom, dateTo := dateFilters(c)
	vehicleID := c.Query("vehicle_id")
	filterUserID := c.Query("filter_user_id")

	type Row struct {
		VehicleNumber   string  `json:"vehicle_number"`
		VehicleName     string  `json:"vehicle_name"`
		Range0to40Km    float64 `json:"range_0_40_km"`
		Range40to80Km   float64 `json:"range_40_80_km"`
		Range80to120Km  float64 `json:"range_80_120_km"`
		RangeAbove120Km float64 `json:"range_above_120_km"`
		TotalKm         float64 `json:"total_km"`
	}

	q := db.Table("trips t").
		Select(`v.registration_number as vehicle_number, v.name as vehicle_name,
			COALESCE(SUM(CASE WHEN t.max_speed_kmh <= 40 THEN t.distance_m/1000 ELSE 0 END),0) as range_0_40_km,
			COALESCE(SUM(CASE WHEN t.max_speed_kmh > 40 AND t.max_speed_kmh <= 80 THEN t.distance_m/1000 ELSE 0 END),0) as range_40_80_km,
			COALESCE(SUM(CASE WHEN t.max_speed_kmh > 80 AND t.max_speed_kmh <= 120 THEN t.distance_m/1000 ELSE 0 END),0) as range_80_120_km,
			COALESCE(SUM(CASE WHEN t.max_speed_kmh > 120 THEN t.distance_m/1000 ELSE 0 END),0) as range_above_120_km,
			COALESCE(SUM(t.distance_m)/1000,0) as total_km`).
		Joins("JOIN vehicles v ON v.id = t.vehicle_id").
		Where("t.status = 'completed'").
		Group("v.id")

	if !isAdmin {
		q = q.Where("t.user_id = ?", userID)
	} else if filterUserID != "" {
		q = q.Where("t.user_id = ?", filterUserID)
	}

	if dateFrom != "" {
		q = q.Where("t.start_timestamp >= ?", dateFrom)
	}
	if dateTo != "" {
		q = q.Where("t.start_timestamp <= ?", dateTo)
	}
	if vehicleID != "" {
		q = q.Where("t.vehicle_id = ?", vehicleID)
	}

	var rows []Row
	q.Scan(&rows)
	c.JSON(http.StatusOK, models.SuccessResponse(rows))
}
