package handlers

import (
	"fleet-management/internal/api/middleware"
	"fleet-management/internal/database"
	"fleet-management/internal/models"
	"log"
	"net/http"
	"strings"
	"time"

	"github.com/gin-gonic/gin"
	"gorm.io/gorm"
)

type DashboardHandler struct{}

func NewDashboardHandler() *DashboardHandler { return &DashboardHandler{} }

type VehicleStatus struct {
	ID                          uint       `json:"id"`
	Name                        string     `json:"name"`
	RegistrationNumber          string     `json:"registration_number"`
	VehicleType                 string     `json:"vehicle_type"`
	Status                      string     `json:"status"`
	Latitude                    float64    `json:"latitude"`
	Longitude                   float64    `json:"longitude"`
	AngleDeg                    int16      `json:"angle_deg"`
	SpeedKmh                    int16      `json:"speed_kmh"`
	Ignition                    bool       `json:"ignition"`
	Movement                    bool       `json:"movement"`
	GsmSignal                   int8       `json:"gsm_signal"`
	ExternalVoltageMv           int        `json:"external_voltage_mv"`
	BatteryVoltageMv            int        `json:"battery_voltage_mv"`
	FuelLevelPct                *float64   `json:"fuelLevelPct"`
	FuelSource                  string     `json:"fuelSource"`
	VehicleBatteryVoltage       *float64   `json:"vehicleBatteryVoltage"`
	VehicleBatteryVoltageSource string     `json:"vehicleBatteryVoltageSource"`
	OdometerM                   int64      `json:"odometer_m"`
	Satellites                  int8       `json:"satellites"`
	Address                     string     `json:"address"`
	LastSeen                    *time.Time `json:"last_seen"`
	LastUpdateUtc               string     `json:"lastUpdateUtc"`
	LastUpdateLocal             string     `json:"lastUpdateLocal"`
	LastUpdateDisplay           string     `json:"lastUpdateDisplay"`
	Timezone                    string     `json:"timezone"`
	DriverName                  string     `json:"driver_name"`
	DistanceTodayKm             float64    `json:"distance_today_km"`
}

func (h *DashboardHandler) GetStats(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)
	db := database.GetDB()

	var stats models.DashboardStats

	vehicleQuery := db.Model(&models.Vehicle{}).Where("deleted_at IS NULL")
	driverQuery := db.Model(&models.Driver{}).Where("deleted_at IS NULL")
	tripQuery := db.Model(&models.Trip{})
	alertQuery := db.Model(&models.AlertNotification{})

	if !isAdmin {
		vehicleQuery = vehicleQuery.Where("user_id = ?", userID)
		driverQuery = driverQuery.Where("user_id = ?", userID)
		tripQuery = tripQuery.Where("user_id = ?", userID)

		var vehicleIDs []uint
		db.Model(&models.Vehicle{}).Where("user_id = ? AND deleted_at IS NULL", userID).Pluck("id", &vehicleIDs)
		if len(vehicleIDs) > 0 {
			alertQuery = alertQuery.Where("vehicle_id IN ?", vehicleIDs)
		}
	}

	vehicleQuery.Count(&stats.TotalVehicles)
	vehicleQuery.Where("status = 'active'").Count(&stats.ActiveVehicles)
	driverQuery.Count(&stats.TotalDrivers)
	driverQuery.Where("status = 'active'").Count(&stats.ActiveDrivers)
	tripTodayQ := db.Model(&models.Trip{}).Where("DATE(start_timestamp) = CURRENT_DATE")
	if !isAdmin {
		tripTodayQ = tripTodayQ.Where("user_id = ?", userID)
	}
	tripTodayQ.Count(&stats.TotalTripsToday)
	alertQuery.Where("is_read = ?", false).Count(&stats.AlertsUnread)

	// Distance today
	var distanceResult struct{ Total float64 }
	distQ := db.Model(&models.Trip{}).Where("DATE(start_timestamp) = CURRENT_DATE AND status = 'completed'")
	if !isAdmin {
		distQ = distQ.Where("user_id = ?", userID)
	}
	distQ.Select("COALESCE(SUM(distance_m)/1000, 0) as total").Scan(&distanceResult)
	stats.DistanceTodayKm = distanceResult.Total

	// Vehicle statuses from last position cache
	type StatusCount struct {
		Status string
		Count  int64
	}

	// Online (seen in last 5 min)
	db.Model(&models.VehicleLastPosition{}).
		Where("updated_at >= CURRENT_TIMESTAMP - INTERVAL '5 minutes'").Count(&stats.VehiclesOnline)

	// Idle (ignition on, speed=0)
	db.Model(&models.VehicleLastPosition{}).
		Where("ignition = ? AND speed_kmh = 0", true).Count(&stats.VehiclesIdle)

	// Stopped (ignition off)
	db.Model(&models.VehicleLastPosition{}).
		Where("ignition = ?", false).Count(&stats.VehiclesStopped)

	// Maintenance due
	var mainDue int64
	maintQ := db.Model(&models.MaintenanceSchedule{}).
		Where("is_active = ? AND next_due_date <= CURRENT_DATE + INTERVAL '7 days'", true)
	if !isAdmin {
		var userVehicleIDs []uint
		db.Model(&models.Vehicle{}).Where("user_id = ? AND deleted_at IS NULL", userID).Pluck("id", &userVehicleIDs)
		if len(userVehicleIDs) > 0 {
			maintQ = maintQ.Where("vehicle_id IN ?", userVehicleIDs)
		} else {
			maintQ = maintQ.Where("1 = 0")
		}
	}
	maintQ.Count(&mainDue)
	stats.MaintenanceDue = mainDue

	c.JSON(http.StatusOK, models.SuccessResponse(stats))
}

func (h *DashboardHandler) GetFleetStatus(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)
	db := database.GetDB()

	var vehicles []VehicleStatus
	userTimezone := resolveUserTimezone(db, userID)
	q := db.Table("vehicles v").
		Select(`v.id, v.name, v.registration_number, v.vehicle_type, v.status,
			COALESCE(vlp.latitude, 0) as latitude,
			COALESCE(vlp.longitude, 0) as longitude,
			COALESCE(vlp.angle_deg, 0) as angle_deg,
			COALESCE(vlp.speed_kmh, 0) as speed_kmh,
			COALESCE(vlp.ignition, false) as ignition,
			COALESCE(vlp.movement, false) as movement,
			COALESCE(vlp.gsm_signal, 0) as gsm_signal,
			COALESCE(vlp.external_voltage_mv, 0) as external_voltage_mv,
			COALESCE(vlp.battery_voltage_mv, 0) as battery_voltage_mv,
			ignition_on_td.obd_fuel_level_pct as fuel_level_pct,
			CASE
				WHEN ignition_on_td.obd_fuel_level_pct IS NOT NULL THEN 'latest_ignition_on_telemetry'
				ELSE ''
			END as fuel_source,
			ignition_on_td.external_voltage_v as vehicle_battery_voltage,
			CASE
				WHEN ignition_on_td.external_voltage_v IS NOT NULL THEN 'latest_ignition_on_telemetry'
				ELSE ''
			END as vehicle_battery_voltage_source,
			COALESCE(vlp.odometer_m, 0) as odometer_m,
			COALESCE(vlp.satellites, 0) as satellites,
			COALESCE(vlp.address, '') as address,
			vlp.timestamp as last_seen,
			CONCAT(COALESCE(d.first_name,''), ' ', COALESCE(d.last_name,'')) as driver_name,
			COALESCE((
				SELECT SUM(t.distance_m) / 1000.0
				FROM trips t
				WHERE t.vehicle_id = v.id
				  AND t.status = 'completed'
				  AND DATE(t.start_timestamp) = CURRENT_DATE
			), 0) as distance_today_km`).
		Joins("LEFT JOIN vehicle_last_positions vlp ON vlp.vehicle_id = v.id").
		Joins(`LEFT JOIN LATERAL (
			SELECT
				td.obd_fuel_level_pct,
				td.external_voltage_v,
				td.timestamp
			FROM telemetry_data td
			WHERE td.imei = v.imei
			  AND td.ignition = 1
			  AND (
				td.obd_fuel_level_pct IS NOT NULL
				OR td.external_voltage_v IS NOT NULL
			  )
			ORDER BY td.timestamp DESC
			LIMIT 1
		) ignition_on_td ON true`).
		Joins("LEFT JOIN driver_vehicle_assignments dva ON dva.vehicle_id = v.id AND dva.is_active = ?", true).
		Joins("LEFT JOIN drivers d ON d.id = dva.driver_id").
		Where("v.deleted_at IS NULL")

	if !isAdmin {
		q = q.Where("v.user_id = ?", userID)
	}

	q.Find(&vehicles)
	for i := range vehicles {
		applyLastUpdateDisplayFields(&vehicles[i], userTimezone)
	}

	c.JSON(http.StatusOK, models.SuccessResponse(vehicles))
}

func resolveUserTimezone(db *gorm.DB, userID uint) string {
	var user struct {
		Timezone string
		Country  string
	}
	if userID != 0 {
		if err := db.Raw("SELECT timezone, country FROM users WHERE id = ?", userID).Scan(&user).Error; err != nil {
			log.Printf("failed to load user timezone for user %d: %v", userID, err)
		}
	}

	if timezone := validTimezoneOrEmpty(user.Timezone); timezone != "" {
		return timezone
	}
	if timezone := timezoneForCountry(user.Country); timezone != "" {
		return timezone
	}
	return "UTC"
}

func validTimezoneOrEmpty(timezone string) string {
	timezone = strings.TrimSpace(timezone)
	if timezone == "" {
		return ""
	}
	if _, err := time.LoadLocation(timezone); err != nil {
		log.Printf("invalid user timezone %q, falling back to UTC", timezone)
		return ""
	}
	return timezone
}

func timezoneForCountry(country string) string {
	country = strings.ToUpper(strings.TrimSpace(country))
	if country == "" {
		return ""
	}
	for _, item := range CountryList {
		if strings.EqualFold(item.Code, country) {
			return validTimezoneOrEmpty(item.Timezone)
		}
	}
	return ""
}

func applyLastUpdateDisplayFields(vehicle *VehicleStatus, userTimezone string) {
	if vehicle == nil {
		return
	}
	vehicle.Timezone = validTimezoneOrEmpty(userTimezone)
	if vehicle.Timezone == "" {
		vehicle.Timezone = "UTC"
	}
	if vehicle.LastSeen == nil || vehicle.LastSeen.IsZero() {
		return
	}

	utcTime := time.Date(
		vehicle.LastSeen.Year(), vehicle.LastSeen.Month(), vehicle.LastSeen.Day(),
		vehicle.LastSeen.Hour(), vehicle.LastSeen.Minute(), vehicle.LastSeen.Second(),
		vehicle.LastSeen.Nanosecond(), time.UTC,
	)
	location, err := time.LoadLocation(vehicle.Timezone)
	if err != nil {
		log.Printf("invalid display timezone %q, using UTC: %v", vehicle.Timezone, err)
		location = time.UTC
		vehicle.Timezone = "UTC"
	}
	localTime := utcTime.In(location)
	vehicle.LastSeen = &utcTime
	vehicle.LastUpdateUtc = utcTime.Format(time.RFC3339)
	vehicle.LastUpdateLocal = localTime.Format(time.RFC3339)
	vehicle.LastUpdateDisplay = localTime.Format("02 Jan 2006, 15:04:05")
}

func (h *DashboardHandler) GetAnalytics(c *gin.Context) {
	userID := middleware.GetUserID(c)
	isAdmin := middleware.IsAdmin(c)
	db := database.GetDB()

	dateFrom := c.Query("date_from")
	dateTo := c.Query("date_to")

	if dateFrom == "" || dateTo == "" {
		period := c.DefaultQuery("period", "7d")
		var interval string
		switch period {
		case "30d":
			interval = "30"
		case "90d":
			interval = "90"
		default:
			interval = "7"
		}
		days := 7
		if interval == "30" {
			days = 30
		} else if interval == "90" {
			days = 90
		}
		now := time.Now()
		dateFrom = now.AddDate(0, 0, -days).Format("2006-01-02 00:00:00")
		dateTo = now.Format("2006-01-02 23:59:59")
	}

	// Admin can filter by a specific user_id, or see all-fleet data
	filterUserID := c.Query("filter_user_id")

	type DailyStats struct {
		Date       string  `json:"date"`
		Trips      int64   `json:"trips"`
		DistanceKm float64 `json:"distance_km"`
		DurationH  float64 `json:"duration_h"`
	}

	var dailyStats []DailyStats
	if isAdmin && filterUserID != "" {
		db.Raw(`SELECT DATE(start_timestamp) as date,
			COUNT(*) as trips,
			COALESCE(SUM(distance_m)/1000, 0) as distance_km,
			COALESCE(SUM(duration_seconds)/3600, 0) as duration_h
			FROM trips
			WHERE user_id = ? AND status = 'completed' AND start_timestamp >= ? AND start_timestamp <= ?
			GROUP BY DATE(start_timestamp) ORDER BY date`, filterUserID, dateFrom, dateTo).Scan(&dailyStats)
	} else if !isAdmin {
		db.Raw(`SELECT DATE(start_timestamp) as date,
			COUNT(*) as trips,
			COALESCE(SUM(distance_m)/1000, 0) as distance_km,
			COALESCE(SUM(duration_seconds)/3600, 0) as duration_h
			FROM trips
			WHERE user_id = ? AND status = 'completed' AND start_timestamp >= ? AND start_timestamp <= ?
			GROUP BY DATE(start_timestamp) ORDER BY date`, userID, dateFrom, dateTo).Scan(&dailyStats)
	} else {
		db.Raw(`SELECT DATE(start_timestamp) as date,
			COUNT(*) as trips,
			COALESCE(SUM(distance_m)/1000, 0) as distance_km,
			COALESCE(SUM(duration_seconds)/3600, 0) as duration_h
			FROM trips
			WHERE status = 'completed' AND start_timestamp >= ? AND start_timestamp <= ?
			GROUP BY DATE(start_timestamp) ORDER BY date`, dateFrom, dateTo).Scan(&dailyStats)
	}

	type AlertBreakdown struct {
		AlertType string `json:"alert_type"`
		Count     int64  `json:"count"`
	}

	var alertBreakdown []AlertBreakdown
	if isAdmin && filterUserID == "" {
		db.Model(&models.AlertNotification{}).
			Select("alert_type, COUNT(*) as count").
			Where("triggered_at >= ? AND triggered_at <= ?", dateFrom, dateTo).
			Group("alert_type").Scan(&alertBreakdown)
	} else {
		targetUID := userID
		if isAdmin && filterUserID != "" {
			targetUID = 0
		}
		var vehicleIDs []uint
		if isAdmin && filterUserID != "" {
			db.Model(&models.Vehicle{}).Where("user_id = ? AND deleted_at IS NULL", filterUserID).Pluck("id", &vehicleIDs)
		} else {
			db.Model(&models.Vehicle{}).Where("user_id = ? AND deleted_at IS NULL", targetUID).Pluck("id", &vehicleIDs)
		}
		if len(vehicleIDs) > 0 {
			db.Model(&models.AlertNotification{}).
				Select("alert_type, COUNT(*) as count").
				Where("vehicle_id IN ? AND triggered_at >= ? AND triggered_at <= ?", vehicleIDs, dateFrom, dateTo).
				Group("alert_type").Scan(&alertBreakdown)
		}
	}

	c.JSON(http.StatusOK, models.SuccessResponse(gin.H{
		"daily_stats":     dailyStats,
		"alert_breakdown": alertBreakdown,
	}))
}
