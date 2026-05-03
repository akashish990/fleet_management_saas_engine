package services

import (
	"encoding/json"
	"fmt"
	"math"
	"strings"
	"time"

	"fleet-management/internal/models"

	"go.uber.org/zap"
	"gorm.io/gorm"
)

type AlertService struct {
	db     *gorm.DB
	logger *zap.Logger
}

func NewAlertService(db *gorm.DB, logger *zap.Logger) *AlertService {
	return &AlertService{db: db, logger: logger}
}

// EvaluateTelemetry checks all active alert rules and geofences against an incoming telemetry record.
func (s *AlertService) EvaluateTelemetry(t *models.TelemetryData) {
	if t.VehicleID == nil {
		return
	}
	vehicleID := *t.VehicleID

	// Run geofence enter/exit detection first
	s.evaluateGeofences(t, vehicleID)

	var rules []models.AlertRule
	if err := s.db.Where("is_active = ?", true).Find(&rules).Error; err != nil {
		s.logger.Error("failed to fetch alert rules", zap.Error(err))
		return
	}

	for _, rule := range rules {
		if !s.appliesToVehicle(rule, vehicleID) {
			continue
		}
		if s.isOnCooldown(rule, vehicleID) {
			continue
		}

		notif := s.evaluate(rule, t, vehicleID)
		if notif == nil {
			continue
		}

		if err := s.db.Create(notif).Error; err != nil {
			s.logger.Error("failed to create alert notification", zap.Error(err))
		}
	}
}

// appliesToVehicle returns true when the rule has no vehicle filter or the vehicle is in the list.
func (s *AlertService) appliesToVehicle(rule models.AlertRule, vehicleID uint) bool {
	if len(rule.VehicleIDs) == 0 {
		return true
	}
	var ids []uint
	if err := json.Unmarshal(rule.VehicleIDs, &ids); err != nil || len(ids) == 0 {
		return true
	}
	for _, id := range ids {
		if id == vehicleID {
			return true
		}
	}
	return false
}

// isOnCooldown returns true if this rule already fired for this vehicle within the cooldown window.
func (s *AlertService) isOnCooldown(rule models.AlertRule, vehicleID uint) bool {
	if rule.CooldownMinutes <= 0 {
		return false
	}
	cutoff := time.Now().UTC().Add(-time.Duration(rule.CooldownMinutes) * time.Minute)
	var count int64
	s.db.Model(&models.AlertNotification{}).
		Where("alert_rule_id = ? AND vehicle_id = ? AND triggered_at > ?", rule.ID, vehicleID, cutoff).
		Count(&count)
	return count > 0
}

func (s *AlertService) evaluate(rule models.AlertRule, t *models.TelemetryData, vehicleID uint) *models.AlertNotification {
	vid := vehicleID
	rid := rule.ID

	base := &models.AlertNotification{
		AlertRuleID: &rid,
		VehicleID:   &vid,
		AlertType:   rule.AlertType,
		Severity:    "warning",
		Latitude:    t.Latitude,
		Longitude:   t.Longitude,
		TriggeredAt: t.Timestamp,
	}

	speed := float64(t.SpeedKmh)
	threshold := rule.ThresholdValue

	switch rule.AlertType {
	case "overspeed":
		if speed <= threshold {
			return nil
		}
		base.Title = fmt.Sprintf("Overspeed Alert — %.0f km/h", speed)
		base.Message = fmt.Sprintf("Vehicle exceeded speed limit of %.0f km/h (current: %.0f km/h)", threshold, speed)
		base.Severity = "warning"
		if speed > threshold*1.3 {
			base.Severity = "critical"
		}
		base.Value = speed
		base.Unit = "km/h"

	case "ignition_on":
		if !bool(t.Ignition) {
			return nil
		}
		// Only fire if previous state was off
		var prev models.TelemetryData
		if err := s.db.Where("vehicle_id = ? AND id < ?", vehicleID, t.ID).
			Order("id DESC").First(&prev).Error; err == nil && bool(prev.Ignition) {
			return nil
		}
		base.Title = "Ignition On"
		base.Message = "Vehicle ignition turned on"
		base.Severity = "info"

	case "ignition_off":
		if bool(t.Ignition) {
			return nil
		}
		var prev models.TelemetryData
		if err := s.db.Where("vehicle_id = ? AND id < ?", vehicleID, t.ID).
			Order("id DESC").First(&prev).Error; err == nil && !bool(prev.Ignition) {
			return nil
		}
		base.Title = "Ignition Off"
		base.Message = "Vehicle ignition turned off"
		base.Severity = "info"

	case "harsh_brake":
		if speed == 0 {
			return nil
		}
		// Detect harsh braking: compare with previous speed
		var prev models.TelemetryData
		if err := s.db.Where("vehicle_id = ? AND id < ?", vehicleID, t.ID).
			Order("id DESC").First(&prev).Error; err != nil {
			return nil
		}
		decel := float64(prev.SpeedKmh) - speed
		minDecel := threshold
		if minDecel <= 0 {
			minDecel = 20
		}
		if decel < minDecel {
			return nil
		}
		base.Title = "Harsh Braking Detected"
		base.Message = fmt.Sprintf("Vehicle decelerated %.0f km/h in one interval", decel)
		base.Severity = "warning"
		base.Value = decel
		base.Unit = "km/h"

	case "harsh_accel":
		var prev models.TelemetryData
		if err := s.db.Where("vehicle_id = ? AND id < ?", vehicleID, t.ID).
			Order("id DESC").First(&prev).Error; err != nil {
			return nil
		}
		accel := speed - float64(prev.SpeedKmh)
		minAccel := threshold
		if minAccel <= 0 {
			minAccel = 20
		}
		if accel < minAccel {
			return nil
		}
		base.Title = "Harsh Acceleration Detected"
		base.Message = fmt.Sprintf("Vehicle accelerated %.0f km/h in one interval", accel)
		base.Severity = "warning"
		base.Value = accel
		base.Unit = "km/h"

	case "low_battery":
		battMv := float64(t.BatteryVoltageV) * 1000
		thresholdMv := threshold
		if thresholdMv <= 0 {
			thresholdMv = 3600 // default: 3.6V
		}
		if battMv == 0 || battMv >= thresholdMv {
			return nil
		}
		base.Title = "Low Battery"
		base.Message = fmt.Sprintf("Device battery at %.0f mV (threshold: %.0f mV)", battMv, thresholdMv)
		base.Severity = "critical"
		base.Value = battMv
		base.Unit = "mV"

	case "no_gps":
		if t.Satellites > 0 {
			return nil
		}
		base.Title = "No GPS Signal"
		base.Message = "Vehicle GPS signal lost (0 satellites)"
		base.Severity = "warning"

	case "sos":
		// SOS triggered via digital_input or specific io event
		if t.EventIoID != 246 && !bool(t.DigitalInput1) {
			return nil
		}
		base.Title = "SOS Alert"
		base.Message = "Emergency SOS triggered by driver"
		base.Severity = "critical"

	default:
		return nil
	}

	return base
}

// evaluateGeofences detects enter/exit transitions for all geofences this vehicle is assigned to.
func (s *AlertService) evaluateGeofences(t *models.TelemetryData, vehicleID uint) {
	var assignments []models.GeofenceVehicleAssignment
	if err := s.db.Where("vehicle_id = ?", vehicleID).Find(&assignments).Error; err != nil || len(assignments) == 0 {
		return
	}

	for _, asgn := range assignments {
		var gf models.Geofence
		if err := s.db.First(&gf, asgn.GeofenceID).Error; err != nil || !gf.IsActive {
			continue
		}

		insideNow := s.isInsideGeofence(&gf, t.Latitude, t.Longitude)

		// Determine previous state from the last geofence event
		var lastEvent models.GeofenceEvent
		wasInside := false
		if s.db.Where("geofence_id = ? AND vehicle_id = ?", gf.ID, vehicleID).
			Order("timestamp DESC").First(&lastEvent).Error == nil {
			wasInside = lastEvent.EventType == "enter"
		}

		var eventType string
		switch {
		case insideNow && !wasInside:
			eventType = "enter"
		case !insideNow && wasInside:
			eventType = "exit"
		default:
			continue
		}

		// Record the geofence event
		s.db.Create(&models.GeofenceEvent{
			GeofenceID: gf.ID,
			VehicleID:  vehicleID,
			EventType:  eventType,
			Latitude:   t.Latitude,
			Longitude:  t.Longitude,
			Timestamp:  t.Timestamp,
		})

		// Only fire alert if assignment has the flag enabled
		if eventType == "enter" && !asgn.AlertOnEnter {
			continue
		}
		if eventType == "exit" && !asgn.AlertOnExit {
			continue
		}

		alertType := "geofence_" + eventType
		title := fmt.Sprintf("Geofence %s: %s", strings.Title(eventType), gf.Name)
		msg := fmt.Sprintf("Vehicle %sed the '%s' geofence boundary", eventType, gf.Name)

		// Find matching active alert rules for this geofence event type
		var rules []models.AlertRule
		s.db.Where("alert_type = ? AND is_active = ? AND (geofence_id = ? OR geofence_id IS NULL)",
			alertType, true, gf.ID).Find(&rules)

		// If no specific rules, still create a system notification
		if len(rules) == 0 {
			vid := vehicleID
			s.db.Create(&models.AlertNotification{
				VehicleID:   &vid,
				AlertType:   alertType,
				Severity:    "warning",
				Title:       title,
				Message:     msg,
				Latitude:    t.Latitude,
				Longitude:   t.Longitude,
				TriggeredAt: t.Timestamp,
			})
			continue
		}

		for _, rule := range rules {
			if s.isOnCooldown(rule, vehicleID) {
				continue
			}
			rid := rule.ID
			vid := vehicleID
			s.db.Create(&models.AlertNotification{
				AlertRuleID: &rid,
				VehicleID:   &vid,
				AlertType:   alertType,
				Severity:    "warning",
				Title:       title,
				Message:     msg,
				Latitude:    t.Latitude,
				Longitude:   t.Longitude,
				TriggeredAt: t.Timestamp,
			})
		}
	}
}

func (s *AlertService) isInsideGeofence(g *models.Geofence, lat, lng float64) bool {
	if g.ShapeType == "circle" {
		return haversineM(lat, lng, g.CenterLat, g.CenterLng) <= g.RadiusM
	}
	return false
}

func haversineM(lat1, lng1, lat2, lng2 float64) float64 {
	const R = 6371000.0
	phi1 := lat1 * math.Pi / 180
	phi2 := lat2 * math.Pi / 180
	dPhi := (lat2 - lat1) * math.Pi / 180
	dLam := (lng2 - lng1) * math.Pi / 180
	a := math.Sin(dPhi/2)*math.Sin(dPhi/2) +
		math.Cos(phi1)*math.Cos(phi2)*math.Sin(dLam/2)*math.Sin(dLam/2)
	return R * 2 * math.Atan2(math.Sqrt(a), math.Sqrt(1-a))
}
