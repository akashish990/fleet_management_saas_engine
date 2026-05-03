package services

import (
	"sync"
	"time"

	"fleet-management/internal/models"

	"github.com/google/uuid"
	"go.uber.org/zap"
	"gorm.io/gorm"
)

// TripService auto-detects trips from ignition changes in telemetry data.
type TripService struct {
	db     *gorm.DB
	logger *zap.Logger
	mu     sync.Mutex
}

func NewTripService(db *gorm.DB, logger *zap.Logger) *TripService {
	return &TripService{db: db, logger: logger}
}

// ProcessTelemetry is called after a new telemetry record is persisted.
func (s *TripService) ProcessTelemetry(t *models.TelemetryData, vehicleID uint) {
	s.mu.Lock()
	defer s.mu.Unlock()

	var vehicle models.Vehicle
	if err := s.db.First(&vehicle, vehicleID).Error; err != nil {
		return
	}

	// Find active driver assignment
	var assignment models.DriverVehicleAssignment
	s.db.Where("vehicle_id = ? AND is_active = ?", vehicleID, true).
		Order("assigned_at DESC").
		First(&assignment)

	var ongoingTrip models.Trip
	hasOngoing := s.db.Where("vehicle_id = ? AND status = 'ongoing'", vehicleID).
		First(&ongoingTrip).Error == nil

	ts := t.Timestamp

	// If ignition is on but there's a stale ongoing trip, close it and start fresh.
	// This handles missed ignition-off events (device went offline, UUID bug, etc.)
	if bool(t.Ignition) && hasOngoing {
		var prevTelemetry models.TelemetryData
		s.db.Where("vehicle_id = ? AND id != ?", vehicleID, t.ID).
			Order("timestamp DESC").First(&prevTelemetry)
		// If gap > 5 minutes or the previous telemetry had ignition off, the old trip is stale
		gapTooLong := prevTelemetry.ID == 0 || ts.Sub(prevTelemetry.Timestamp) > 5*time.Minute
		prevWasOff := prevTelemetry.ID > 0 && !bool(prevTelemetry.Ignition)
		if gapTooLong || prevWasOff {
			s.closeTrip(&ongoingTrip, &prevTelemetry, prevTelemetry.Timestamp)
			hasOngoing = false
		}
	}

	if bool(t.Ignition) && !hasOngoing {
		trip := models.Trip{
			UUID:           uuid.New().String(),
			VehicleID:      vehicleID,
			UserID:         vehicle.UserID,
			StartTimestamp: ts,
			StartLatitude:  t.Latitude,
			StartLongitude: t.Longitude,
			StartOdometerM: t.OdometerM,
			TripType:       "automatic",
			Status:         "ongoing",
		}
		if assignment.DriverID != 0 {
			trip.DriverID = &assignment.DriverID
		}
		if err := s.db.Create(&trip).Error; err != nil {
			s.logger.Error("failed to create auto trip", zap.Error(err))
		}
		return
	}

	if !bool(t.Ignition) && hasOngoing {
		s.closeTrip(&ongoingTrip, t, ts)
	}
}

func (s *TripService) closeTrip(trip *models.Trip, last *models.TelemetryData, endTime time.Time) {
	duration := int(endTime.Sub(trip.StartTimestamp).Seconds())
	if duration < 0 {
		duration = 0
	}

	var distResult struct{ TotalDist int64 }
	s.db.Raw(`
		SELECT COALESCE(MAX(odometer_m) - MIN(odometer_m), 0) AS total_dist
		FROM telemetry_data
		WHERE vehicle_id = ? AND timestamp BETWEEN ? AND ?`,
		trip.VehicleID, trip.StartTimestamp, endTime,
	).Scan(&distResult)

	var speedResult struct {
		MaxSpeed float64
		AvgSpeed float64
	}
	s.db.Raw(`
		SELECT MAX(speed_kmh) AS max_speed, AVG(speed_kmh) AS avg_speed
		FROM telemetry_data
		WHERE vehicle_id = ? AND timestamp BETWEEN ? AND ?`,
		trip.VehicleID, trip.StartTimestamp, endTime,
	).Scan(&speedResult)

	maxSpeed := int16(speedResult.MaxSpeed)
	endOdo := last.OdometerM

	updates := map[string]interface{}{
		"status":           "completed",
		"end_timestamp":    endTime,
		"end_latitude":     last.Latitude,
		"end_longitude":    last.Longitude,
		"end_odometer_m":   endOdo,
		"distance_m":       distResult.TotalDist,
		"duration_seconds": duration,
		"max_speed_kmh":    maxSpeed,
		"avg_speed_kmh":    speedResult.AvgSpeed,
	}

	if err := s.db.Model(trip).Updates(updates).Error; err != nil {
		s.logger.Error("failed to close auto trip", zap.Error(err))
	}
}

// CloseStaleTrips closes trips where vehicle has had no telemetry for >30 minutes.
func (s *TripService) CloseStaleTrips() {
	s.mu.Lock()
	defer s.mu.Unlock()

	cutoff := time.Now().UTC().Add(-30 * time.Minute)

	var staleTrips []models.Trip
	s.db.Where("status = 'ongoing' AND start_timestamp < ?", cutoff).Find(&staleTrips)

	for _, trip := range staleTrips {
		var lastTelemetry models.TelemetryData
		if err := s.db.Where("vehicle_id = ?", trip.VehicleID).
			Order("timestamp DESC").
			First(&lastTelemetry).Error; err != nil {
			continue
		}

		if lastTelemetry.Timestamp.Before(cutoff) {
			s.closeTrip(&trip, &lastTelemetry, lastTelemetry.Timestamp)
			s.logger.Info("closed stale trip",
				zap.Uint("trip_id", trip.ID),
				zap.Uint("vehicle_id", trip.VehicleID),
			)
		}
	}
}
