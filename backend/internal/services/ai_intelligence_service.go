package services

import (
	"fmt"
	"math"
	"sort"
	"strings"
	"time"

	"gorm.io/gorm"
)

type AIIntelligenceService struct {
	db *gorm.DB
}

func NewAIIntelligenceService(db *gorm.DB) *AIIntelligenceService {
	return &AIIntelligenceService{db: db}
}

type AIQuery struct {
	UserID     uint
	IsAdmin    bool
	From       time.Time
	To         time.Time
	VehicleID  string
	DriverID   string
	Severity   string
	Type       string
	Category   string
	Priority   string
	SpeedLimit int
}

func DefaultAIRange() (time.Time, time.Time) {
	to := time.Now().UTC()
	return to.AddDate(0, 0, -7), to
}

func (s *AIIntelligenceService) vehicleScope(q AIQuery) (string, []interface{}) {
	where := []string{"v.deleted_at IS NULL"}
	args := []interface{}{}
	if !q.IsAdmin {
		where = append(where, "v.user_id = ?")
		args = append(args, q.UserID)
	}
	if q.VehicleID != "" {
		where = append(where, "v.id = ?")
		args = append(args, q.VehicleID)
	}
	return strings.Join(where, " AND "), args
}

func (s *AIIntelligenceService) DriverIntelligence(q AIQuery) (map[string]interface{}, error) {
	if q.SpeedLimit <= 0 {
		q.SpeedLimit = 80
	}
	scope, scopeArgs := s.vehicleScope(q)
	driverFilter := ""
	if q.DriverID != "" {
		driverFilter = " AND d.id = ?"
		scopeArgs = append(scopeArgs, q.DriverID)
	}

	type row struct {
		DriverID          uint
		DriverName        string
		VehicleID         uint
		VehicleName       string
		TotalTrips        int64
		TotalDistance     float64
		AverageSpeed      float64
		MaxSpeed          int
		OverspeedEvents   int64
		HarshBraking      int64
		HarshAcceleration int64
		IdleDuration      float64
	}
	var rows []row
	err := s.db.Raw(fmt.Sprintf(`
		SELECT d.id AS driver_id,
		       TRIM(CONCAT(COALESCE(d.first_name,''), ' ', COALESCE(d.last_name,''))) AS driver_name,
		       v.id AS vehicle_id,
		       v.name AS vehicle_name,
		       COALESCE(tr.total_trips, 0) AS total_trips,
		       COALESCE(tr.total_distance, 0) AS total_distance,
		       COALESCE(ta.average_speed, 0) AS average_speed,
		       COALESCE(ta.max_speed, 0) AS max_speed,
		       COALESCE(ta.overspeed_events, 0) AS overspeed_events,
		       COALESCE(ta.harsh_braking, 0) AS harsh_braking,
		       COALESCE(ta.harsh_acceleration, 0) AS harsh_acceleration,
		       COALESCE(ta.idle_duration, 0) AS idle_duration
		FROM drivers d
		JOIN driver_vehicle_assignments dva ON dva.driver_id = d.id AND dva.is_active = true
		JOIN vehicles v ON v.id = dva.vehicle_id
		LEFT JOIN (
			SELECT driver_id, vehicle_id, COUNT(*) AS total_trips, COALESCE(SUM(distance_m), 0) / 1000 AS total_distance
			FROM trips
			WHERE start_timestamp BETWEEN ? AND ?
			GROUP BY driver_id, vehicle_id
		) tr ON tr.driver_id = d.id AND tr.vehicle_id = v.id
		LEFT JOIN (
			SELECT vehicle_id,
			       COALESCE(AVG(NULLIF(speed_kmh, 0)), 0) AS average_speed,
			       COALESCE(MAX(speed_kmh), 0) AS max_speed,
			       SUM(CASE WHEN speed_kmh > ? THEN 1 ELSE 0 END) AS overspeed_events,
			       SUM(CASE WHEN LOWER(COALESCE(event_io_name,'')) LIKE '%%brak%%' OR (prev_ts IS NOT NULL AND EXTRACT(EPOCH FROM (timestamp - prev_ts)) <= 30 AND COALESCE(prev_speed, speed_kmh) - speed_kmh >= 25) THEN 1 ELSE 0 END) AS harsh_braking,
			       SUM(CASE WHEN LOWER(COALESCE(event_io_name,'')) LIKE '%%accel%%' OR (prev_ts IS NOT NULL AND EXTRACT(EPOCH FROM (timestamp - prev_ts)) <= 30 AND speed_kmh - COALESCE(prev_speed, speed_kmh) >= 25) THEN 1 ELSE 0 END) AS harsh_acceleration,
			       SUM(CASE WHEN COALESCE(ignition,0) = 1 AND COALESCE(speed_kmh,0) = 0 THEN 5 ELSE 0 END) AS idle_duration
			FROM (
				SELECT v2.id AS vehicle_id, t.timestamp, t.speed_kmh, t.ignition, '' AS event_io_name,
				       LAG(t.speed_kmh) OVER (PARTITION BY v2.id ORDER BY t.timestamp) AS prev_speed,
				       LAG(t.timestamp) OVER (PARTITION BY v2.id ORDER BY t.timestamp) AS prev_ts
				FROM telemetry_data t
				JOIN vehicles v2 ON v2.imei = t.imei AND v2.deleted_at IS NULL
				WHERE t.timestamp BETWEEN ? AND ?
			) telemetry_window
			GROUP BY vehicle_id
		) ta ON ta.vehicle_id = v.id
		WHERE %s %s AND d.deleted_at IS NULL
		ORDER BY driver_name`, scope, driverFilter),
		append([]interface{}{q.From, q.To, q.SpeedLimit, q.From, q.To}, scopeArgs...)...,
	).Scan(&rows).Error
	if err != nil {
		return nil, err
	}

	drivers := []map[string]interface{}{}
	var totalScore, highRisk, totalOverspeed, totalHarsh float64
	for _, r := range rows {
		harsh := float64(r.HarshBraking + r.HarshAcceleration)
		score := clamp(100-float64(r.OverspeedEvents)*0.8-harsh*1.5-(r.IdleDuration/60)*0.35, 0, 100)
		grade := gradeForScore(score)
		if score < 60 {
			highRisk++
		}
		totalScore += score
		totalOverspeed += float64(r.OverspeedEvents)
		totalHarsh += harsh
		drivers = append(drivers, map[string]interface{}{
			"driverId":            r.DriverID,
			"driverName":          blankFallback(r.DriverName, "Unassigned Driver"),
			"vehicleId":           r.VehicleID,
			"vehicleName":         r.VehicleName,
			"totalTrips":          r.TotalTrips,
			"totalDistance":       round(r.TotalDistance, 1),
			"averageSpeed":        round(r.AverageSpeed, 1),
			"maxSpeed":            r.MaxSpeed,
			"overspeedEvents":     r.OverspeedEvents,
			"harshBraking":        r.HarshBraking,
			"harshAcceleration":   r.HarshAcceleration,
			"idleDurationMinutes": int(math.Round(r.IdleDuration)),
			"riskScore":           int(math.Round(100 - score)),
			"score":               int(math.Round(score)),
			"grade":               grade,
		})
	}
	avg := 0.0
	if len(drivers) > 0 {
		avg = totalScore / float64(len(drivers))
	}
	return map[string]interface{}{
		"summary": map[string]interface{}{
			"averageDriverScore":   int(math.Round(avg)),
			"highRiskDrivers":      int(highRisk),
			"totalOverspeedEvents": int(totalOverspeed),
			"totalHarshEvents":     int(totalHarsh),
		},
		"drivers": drivers,
	}, nil
}

func (s *AIIntelligenceService) RiskAnomalies(q AIQuery) (map[string]interface{}, error) {
	scope, args := s.vehicleScope(q)
	type vehicleRow struct {
		VehicleID   uint
		VehicleName string
		DriverName  string
		Latitude    float64
		Longitude   float64
		LastSeen    *time.Time
		Ignition    bool
		Satellites  int
	}
	var vehicles []vehicleRow
	if err := s.db.Raw(fmt.Sprintf(`
		SELECT v.id AS vehicle_id, v.name AS vehicle_name,
		       TRIM(CONCAT(COALESCE(d.first_name,''), ' ', COALESCE(d.last_name,''))) AS driver_name,
		       COALESCE(vlp.latitude,0) AS latitude, COALESCE(vlp.longitude,0) AS longitude,
		       vlp.timestamp AS last_seen, COALESCE(vlp.ignition,false) AS ignition, COALESCE(vlp.satellites,0) AS satellites
		FROM vehicles v
		LEFT JOIN vehicle_last_positions vlp ON vlp.vehicle_id = v.id
		LEFT JOIN driver_vehicle_assignments dva ON dva.vehicle_id = v.id AND dva.is_active = true
		LEFT JOIN drivers d ON d.id = dva.driver_id
		WHERE %s`, scope), args...).Scan(&vehicles).Error; err != nil {
		return nil, err
	}

	anomalies := []map[string]interface{}{}
	add := func(v vehicleRow, typ, sev, desc, rec string, start, end interface{}, lat, lon float64) {
		anomalies = append(anomalies, map[string]interface{}{
			"id":             fmt.Sprintf("%d-%s-%d", v.VehicleID, strings.ReplaceAll(strings.ToLower(typ), " ", "-"), len(anomalies)+1),
			"vehicleId":      v.VehicleID,
			"vehicleName":    v.VehicleName,
			"driverName":     blankFallback(v.DriverName, "Not assigned"),
			"type":           typ,
			"severity":       sev,
			"location":       fmt.Sprintf("%.6f, %.6f", lat, lon),
			"latitude":       lat,
			"longitude":      lon,
			"startTime":      start,
			"endTime":        end,
			"description":    desc,
			"recommendation": rec,
		})
	}

	for _, v := range vehicles {
		if v.LastSeen == nil || time.Since(*v.LastSeen) > 2*time.Hour {
			sev := "Medium"
			if v.LastSeen == nil || time.Since(*v.LastSeen) > 24*time.Hour {
				sev = "High"
			}
			add(v, "Device Offline", sev, "No recent telemetry update was received.", "Check device power, SIM connectivity, and installation.", v.LastSeen, time.Now(), v.Latitude, v.Longitude)
		}
		if v.Ignition && (v.Satellites <= 2 || v.Latitude == 0 || v.Longitude == 0) {
			add(v, "GPS Signal Anomaly", "Medium", "Ignition is on but GPS quality is low or invalid.", "Inspect GPS antenna placement and device health.", v.LastSeen, v.LastSeen, v.Latitude, v.Longitude)
		}
	}

	type alertRow struct {
		VehicleID   uint
		VehicleName string
		DriverName  string
		AlertType   string
		Severity    string
		Title       string
		Message     string
		Latitude    float64
		Longitude   float64
		TriggeredAt time.Time
	}
	var alerts []alertRow
	alertArgs := append([]interface{}{q.From, q.To}, args...)
	if err := s.db.Raw(fmt.Sprintf(`
		SELECT v.id AS vehicle_id, v.name AS vehicle_name,
		       TRIM(CONCAT(COALESCE(d.first_name,''), ' ', COALESCE(d.last_name,''))) AS driver_name,
		       a.alert_type, COALESCE(a.severity,'warning') AS severity, a.title, a.message,
		       COALESCE(a.latitude,0) AS latitude, COALESCE(a.longitude,0) AS longitude, a.triggered_at
		FROM alert_notifications a
		JOIN vehicles v ON v.id = a.vehicle_id
		LEFT JOIN driver_vehicle_assignments dva ON dva.vehicle_id = v.id AND dva.is_active = true
		LEFT JOIN drivers d ON d.id = dva.driver_id
		WHERE a.triggered_at BETWEEN ? AND ? AND %s
		ORDER BY a.triggered_at DESC LIMIT 300`, scope), alertArgs...).Scan(&alerts).Error; err != nil {
		return nil, err
	}
	for _, a := range alerts {
		typ, sev := anomalyType(a.AlertType, a.Severity, a.Title)
		v := vehicleRow{VehicleID: a.VehicleID, VehicleName: a.VehicleName, DriverName: a.DriverName}
		add(v, typ, sev, blankFallback(a.Message, a.Title), recommendationForAnomaly(typ), a.TriggeredAt, a.TriggeredAt, a.Latitude, a.Longitude)
	}

	if q.Severity != "" || q.Type != "" {
		filtered := anomalies[:0]
		for _, a := range anomalies {
			if q.Severity != "" && !strings.EqualFold(fmt.Sprint(a["severity"]), q.Severity) {
				continue
			}
			if q.Type != "" && !strings.EqualFold(fmt.Sprint(a["type"]), q.Type) {
				continue
			}
			filtered = append(filtered, a)
		}
		anomalies = filtered
	}
	summary := map[string]int{"highRiskAnomalies": 0, "suspiciousStops": 0, "routeDeviations": 0, "offlineDevices": 0}
	for _, a := range anomalies {
		if a["severity"] == "High" {
			summary["highRiskAnomalies"]++
		}
		switch a["type"] {
		case "Suspicious Stop":
			summary["suspiciousStops"]++
		case "Route Deviation":
			summary["routeDeviations"]++
		case "Device Offline":
			summary["offlineDevices"]++
		}
	}
	return map[string]interface{}{"summary": summary, "anomalies": anomalies}, nil
}

func (s *AIIntelligenceService) FuelEfficiency(q AIQuery) (map[string]interface{}, error) {
	scope, args := s.vehicleScope(q)
	type row struct {
		VehicleID    uint
		VehicleName  string
		Distance     float64
		IdleMinutes  float64
		MoveMinutes  float64
		FuelConsumed float64
	}
	var rows []row
	err := s.db.Raw(fmt.Sprintf(`
		SELECT v.id AS vehicle_id, v.name AS vehicle_name,
		       COALESCE(tr.distance,0) AS distance,
		       COALESCE(ta.idle_minutes,0) AS idle_minutes,
		       COALESCE(ta.move_minutes,0) AS move_minutes,
		       COALESCE(tr.fuel_consumed,0) AS fuel_consumed
		FROM vehicles v
		LEFT JOIN (
			SELECT vehicle_id, COALESCE(SUM(distance_m),0)/1000 AS distance, COALESCE(SUM(fuel_consumed_l),0) AS fuel_consumed
			FROM trips
			WHERE start_timestamp BETWEEN ? AND ?
			GROUP BY vehicle_id
		) tr ON tr.vehicle_id=v.id
		LEFT JOIN (
			SELECT v2.id AS vehicle_id,
			       COALESCE(SUM(CASE WHEN COALESCE(ignition,0)=1 AND COALESCE(speed_kmh,0)=0 THEN 5 ELSE 0 END),0) AS idle_minutes,
			       COALESCE(SUM(CASE WHEN COALESCE(speed_kmh,0)>2 THEN 5 ELSE 0 END),0) AS move_minutes
			FROM telemetry_data t
			JOIN vehicles v2 ON v2.imei = t.imei AND v2.deleted_at IS NULL
			WHERE t.timestamp BETWEEN ? AND ?
			GROUP BY v2.id
		) ta ON ta.vehicle_id=v.id
		WHERE %s
		ORDER BY v.name`, scope), append([]interface{}{q.From, q.To, q.From, q.To}, args...)...).Scan(&rows).Error
	if err != nil {
		return nil, err
	}
	vehicles := []map[string]interface{}{}
	totalWaste, totalIdle, savings := 0.0, 0.0, 0.0
	worstName := ""
	worstScore := 101.0
	for _, r := range rows {
		estimatedUsed := r.Distance/11.5 + r.IdleMinutes/60*0.8
		used := r.FuelConsumed
		if used <= 0 {
			used = estimatedUsed
		}
		waste := r.IdleMinutes / 60 * 0.8
		score := clamp(100-(r.IdleMinutes/60)*2-(waste*1.2), 0, 100)
		if score < worstScore {
			worstScore, worstName = score, r.VehicleName
		}
		totalWaste += waste
		totalIdle += r.IdleMinutes
		savings += waste * 105
		reason := "Efficient driving pattern"
		rec := "Maintain current driving and idling behavior."
		if r.IdleMinutes > 120 {
			reason = "Excessive idle time"
			rec = "Reduce unnecessary idling and coach assigned driver."
		}
		vehicles = append(vehicles, map[string]interface{}{
			"vehicleId":           r.VehicleID,
			"vehicleName":         r.VehicleName,
			"distance":            round(r.Distance, 1),
			"idleTimeMinutes":     int(math.Round(r.IdleMinutes)),
			"movementTimeMinutes": int(math.Round(r.MoveMinutes)),
			"fuelUsed":            nil,
			"estimatedFuelUsed":   round(estimatedUsed, 1),
			"estimatedFuelWasted": round(waste, 1),
			"efficiencyScore":     int(math.Round(score)),
			"topWastageReason":    reason,
			"recommendation":      rec,
			"isEstimated":         true,
		})
	}
	return map[string]interface{}{
		"summary": map[string]interface{}{
			"estimatedFuelWasted":    round(totalWaste, 1),
			"potentialSavings":       int(math.Round(savings)),
			"worstEfficiencyVehicle": worstName,
			"totalIdleTimeMinutes":   int(math.Round(totalIdle)),
		},
		"vehicles": vehicles,
	}, nil
}

func (s *AIIntelligenceService) FleetUtilization(q AIQuery) (map[string]interface{}, error) {
	scope, args := s.vehicleScope(q)
	type row struct {
		VehicleID     uint
		VehicleName   string
		GroupName     string
		Trips         int64
		Distance      float64
		ActiveMinutes float64
		IdleMinutes   float64
	}
	var rows []row
	err := s.db.Raw(fmt.Sprintf(`
		SELECT v.id AS vehicle_id, v.name AS vehicle_name, COALESCE(vg.name,'Ungrouped') AS group_name,
		       COALESCE(tr.trips,0) AS trips,
		       COALESCE(tr.distance,0) AS distance,
		       COALESCE(ta.active_minutes,0) AS active_minutes,
		       COALESCE(ta.idle_minutes,0) AS idle_minutes
		FROM vehicles v
		LEFT JOIN vehicle_group_assignments vga ON vga.vehicle_id=v.id
		LEFT JOIN vehicle_groups vg ON vg.id=vga.vehicle_group_id
		LEFT JOIN (
			SELECT vehicle_id, COUNT(*) AS trips, COALESCE(SUM(distance_m),0)/1000 AS distance
			FROM trips
			WHERE start_timestamp BETWEEN ? AND ?
			GROUP BY vehicle_id
		) tr ON tr.vehicle_id=v.id
		LEFT JOIN (
			SELECT v2.id AS vehicle_id,
			       COALESCE(SUM(CASE WHEN COALESCE(speed_kmh,0)>2 THEN 5 ELSE 0 END),0) AS active_minutes,
			       COALESCE(SUM(CASE WHEN COALESCE(ignition,0)=1 AND COALESCE(speed_kmh,0)=0 THEN 5 ELSE 0 END),0) AS idle_minutes
			FROM telemetry_data t
			JOIN vehicles v2 ON v2.imei = t.imei AND v2.deleted_at IS NULL
			WHERE t.timestamp BETWEEN ? AND ?
			GROUP BY v2.id
		) ta ON ta.vehicle_id=v.id
		WHERE %s
		ORDER BY v.name`, scope), append([]interface{}{q.From, q.To, q.From, q.To}, args...)...).Scan(&rows).Error
	if err != nil {
		return nil, err
	}
	available := math.Max(q.To.Sub(q.From).Minutes(), 1)
	vehicles := []map[string]interface{}{}
	totalUtil := 0.0
	under, over, totalTrips := 0, 0, int64(0)
	for _, r := range rows {
		util := clamp(r.ActiveMinutes/available*100, 0, 100)
		cat := "Optimally Used"
		if util < 1 {
			cat = "Offline/Inactive"
		} else if util < 30 {
			cat = "Underutilized"
			under++
		} else if util > 80 {
			cat = "Overused"
			over++
		}
		totalUtil += util
		totalTrips += r.Trips
		vehicles = append(vehicles, map[string]interface{}{
			"vehicleId":             r.VehicleID,
			"vehicleName":           r.VehicleName,
			"groupName":             r.GroupName,
			"trips":                 r.Trips,
			"distance":              round(r.Distance, 1),
			"activeTimeMinutes":     int(math.Round(r.ActiveMinutes)),
			"idleTimeMinutes":       int(math.Round(r.IdleMinutes)),
			"utilizationPercentage": int(math.Round(util)),
			"category":              cat,
		})
	}
	avg := 0.0
	if len(rows) > 0 {
		avg = totalUtil / float64(len(rows))
	}
	return map[string]interface{}{
		"summary": map[string]interface{}{
			"averageUtilization":    int(math.Round(avg)),
			"underutilizedVehicles": under,
			"overusedVehicles":      over,
			"totalTrips":            totalTrips,
		},
		"vehicles": vehicles,
	}, nil
}

func (s *AIIntelligenceService) SmartInsights(q AIQuery) (map[string]interface{}, error) {
	driverData, err := s.DriverIntelligence(q)
	if err != nil {
		return nil, err
	}
	riskData, err := s.RiskAnomalies(q)
	if err != nil {
		return nil, err
	}
	fuelData, err := s.FuelEfficiency(q)
	if err != nil {
		return nil, err
	}
	utilData, err := s.FleetUtilization(q)
	if err != nil {
		return nil, err
	}

	insights := []map[string]interface{}{}
	addInsight := func(priority, category, title, text, impact, rec string, vehicleID, vehicleName interface{}, evidence map[string]interface{}) {
		insights = append(insights, map[string]interface{}{
			"id":                 fmt.Sprintf("i%d", len(insights)+1),
			"priority":           priority,
			"category":           category,
			"title":              title,
			"insight":            text,
			"impact":             impact,
			"recommendation":     rec,
			"relatedVehicleId":   vehicleID,
			"relatedVehicleName": vehicleName,
			"evidence":           evidence,
		})
	}
	for _, item := range driverData["drivers"].([]map[string]interface{}) {
		if item["score"].(int) < 60 || item["overspeedEvents"].(int64) > 10 {
			addInsight("High", "Driver Intelligence", "Risky driving pattern detected",
				fmt.Sprintf("%s has a low driver score with repeated overspeed or harsh behavior.", item["driverName"]),
				"Safety risk and higher wear cost", "Schedule coaching and review recent trips.", item["vehicleId"], item["vehicleName"], item)
		}
	}
	for _, item := range riskData["anomalies"].([]map[string]interface{}) {
		if item["severity"] == "High" {
			addInsight("Critical", "Risk & Anomalies", fmt.Sprint(item["type"]), fmt.Sprint(item["description"]), "Immediate operational risk", fmt.Sprint(item["recommendation"]), item["vehicleId"], item["vehicleName"], item)
		}
	}
	for _, item := range fuelData["vehicles"].([]map[string]interface{}) {
		if item["efficiencyScore"].(int) < 70 {
			addInsight("Medium", "Fuel Efficiency", "Idle fuel wastage detected",
				fmt.Sprintf("%s has %d minutes of idle time.", item["vehicleName"], item["idleTimeMinutes"]),
				fmt.Sprintf("Estimated waste %.1f L", item["estimatedFuelWasted"]), "Reduce unnecessary idling and monitor driver behavior.", item["vehicleId"], item["vehicleName"], item)
		}
	}
	for _, item := range utilData["vehicles"].([]map[string]interface{}) {
		if item["category"] == "Underutilized" || item["category"] == "Overused" {
			priority := "Medium"
			if item["category"] == "Overused" {
				priority = "High"
			}
			addInsight(priority, "Fleet Utilization", fmt.Sprintf("%s vehicle", item["category"]),
				fmt.Sprintf("%s is %s at %d%% utilization.", item["vehicleName"], item["category"], item["utilizationPercentage"]),
				"Operational balance opportunity", "Review assignment, route planning, and vehicle rotation.", item["vehicleId"], item["vehicleName"], item)
		}
	}
	if q.Priority != "" || q.Category != "" {
		filtered := insights[:0]
		for _, item := range insights {
			if q.Priority != "" && !strings.EqualFold(fmt.Sprint(item["priority"]), q.Priority) {
				continue
			}
			if q.Category != "" && !strings.EqualFold(fmt.Sprint(item["category"]), q.Category) {
				continue
			}
			filtered = append(filtered, item)
		}
		insights = filtered
	}
	sort.SliceStable(insights, func(i, j int) bool {
		return priorityRank(fmt.Sprint(insights[i]["priority"])) > priorityRank(fmt.Sprint(insights[j]["priority"]))
	})
	summary := map[string]int{"criticalInsights": 0, "costSavingOpportunities": 0, "safetyRisks": 0, "operationalRecommendations": 0}
	for _, item := range insights {
		switch item["priority"] {
		case "Critical":
			summary["criticalInsights"]++
		}
		switch item["category"] {
		case "Fuel Efficiency":
			summary["costSavingOpportunities"]++
		case "Driver Intelligence", "Risk & Anomalies":
			summary["safetyRisks"]++
		case "Fleet Utilization":
			summary["operationalRecommendations"]++
		}
	}
	return map[string]interface{}{"summary": summary, "insights": insights}, nil
}

func anomalyType(alertType, severity, title string) (string, string) {
	sev := "Low"
	if strings.EqualFold(severity, "critical") {
		sev = "High"
	} else if strings.EqualFold(severity, "warning") {
		sev = "Medium"
	}
	switch alertType {
	case "idle", "custom":
		if strings.Contains(strings.ToLower(title), "stop") {
			return "Suspicious Stop", sev
		}
		return "Unusual Movement", sev
	case "no_gps":
		return "GPS Signal Anomaly", sev
	case "overspeed", "harsh_brake", "harsh_accel":
		return "Unusual Movement", sev
	case "geofence_exit", "geofence_enter":
		return "Route Deviation", sev
	default:
		return "Unusual Movement", sev
	}
}

func recommendationForAnomaly(typ string) string {
	switch typ {
	case "Suspicious Stop":
		return "Verify stop reason with driver and compare against planned route."
	case "Route Deviation":
		return "Review trip route and confirm dispatch authorization."
	case "GPS Signal Anomaly":
		return "Inspect GPS antenna, device mounting, and signal coverage."
	case "Device Offline":
		return "Check device power, SIM balance, and last known installation status."
	default:
		return "Review vehicle timeline and contact the assigned driver."
	}
}

func gradeForScore(score float64) string {
	if score >= 85 {
		return "Excellent"
	}
	if score >= 75 {
		return "Good"
	}
	if score >= 60 {
		return "Average"
	}
	return "Risky"
}

func priorityRank(priority string) int {
	switch priority {
	case "Critical":
		return 4
	case "High":
		return 3
	case "Medium":
		return 2
	default:
		return 1
	}
}

func clamp(value, min, max float64) float64 {
	if value < min {
		return min
	}
	if value > max {
		return max
	}
	return value
}

func round(value float64, places int) float64 {
	pow := math.Pow10(places)
	return math.Round(value*pow) / pow
}

func blankFallback(value, fallback string) string {
	if strings.TrimSpace(value) == "" {
		return fallback
	}
	return strings.TrimSpace(value)
}
