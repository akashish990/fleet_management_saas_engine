package services

import (
	"time"

	"fleet-management/internal/models"

	"go.uber.org/zap"
	"gorm.io/gorm"
)

// PerformanceService calculates driver performance scores from trip data.
type PerformanceService struct {
	db     *gorm.DB
	logger *zap.Logger
}

func NewPerformanceService(db *gorm.DB, logger *zap.Logger) *PerformanceService {
	return &PerformanceService{db: db, logger: logger}
}

// CalculateMonthly computes and upserts performance scores for all active drivers.
func (s *PerformanceService) CalculateMonthly(year int, month time.Month) {
	start := time.Date(year, month, 1, 0, 0, 0, 0, time.UTC)
	end := start.AddDate(0, 1, 0).Add(-time.Second)

	var drivers []models.Driver
	if err := s.db.Where("status = 'active' AND deleted_at IS NULL").Find(&drivers).Error; err != nil {
		s.logger.Error("failed to fetch drivers", zap.Error(err))
		return
	}

	for _, driver := range drivers {
		score := s.computeScore(driver.ID, start, end)
		score.DriverID = driver.ID
		score.PeriodType = "monthly"
		score.PeriodStart = start
		score.PeriodEnd = end

		var existing models.DriverPerformanceScore
		err := s.db.Where("driver_id = ? AND period_type = ? AND period_start = ?",
			driver.ID, "monthly", start).First(&existing).Error
		if err == nil {
			s.db.Model(&existing).Updates(map[string]interface{}{
				"total_trips":       score.TotalTrips,
				"total_distance_m":  score.TotalDistanceM,
				"total_duration_s":  score.TotalDurationS,
				"overspeed_count":   score.OverspeedCount,
				"harsh_brake_count": score.HarshBrakeCount,
				"harsh_accel_count": score.HarshAccelCount,
				"safety_score":      score.SafetyScore,
				"efficiency_score":  score.EfficiencyScore,
				"overall_score":     score.OverallScore,
			})
		} else {
			s.db.Create(&score)
		}
	}

	// Update rank ordering
	s.db.Exec(`
		UPDATE driver_performance_scores dps
		JOIN (
			SELECT id, RANK() OVER (PARTITION BY period_start ORDER BY overall_score DESC) AS r
			FROM driver_performance_scores
			WHERE period_type = 'monthly' AND period_start = ?
		) ranked ON dps.id = ranked.id
		SET dps.rank = ranked.r`, start)

	s.logger.Info("driver performance scores calculated",
		zap.Int("drivers", len(drivers)),
		zap.String("period", start.Format("2006-01")),
	)
}

func (s *PerformanceService) computeScore(driverID uint, start, end time.Time) models.DriverPerformanceScore {
	var result struct {
		TotalTrips      int
		TotalDistanceM  int64
		TotalDurationS  int64
		OverspeedCount  int
		HarshBrakeCount int
		HarshAccelCount int
		AvgSpeed        float64
	}

	s.db.Raw(`
		SELECT
			COUNT(*)                              AS total_trips,
			COALESCE(SUM(distance_m), 0)          AS total_distance_m,
			COALESCE(SUM(duration_seconds), 0)    AS total_duration_s,
			COALESCE(SUM(overspeed_count), 0)     AS overspeed_count,
			COALESCE(SUM(harsh_brake_count), 0)   AS harsh_brake_count,
			COALESCE(SUM(harsh_accel_count), 0)   AS harsh_accel_count,
			COALESCE(AVG(avg_speed_kmh), 0)       AS avg_speed
		FROM trips
		WHERE driver_id = ? AND status = 'completed'
		  AND start_timestamp BETWEEN ? AND ?
	`, driverID, start, end).Scan(&result)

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

	overall := safety*0.5 + efficiency*0.3 + 100*0.2

	return models.DriverPerformanceScore{
		TotalTrips:      result.TotalTrips,
		TotalDistanceM:  result.TotalDistanceM,
		TotalDurationS:  result.TotalDurationS,
		OverspeedCount:  result.OverspeedCount,
		HarshBrakeCount: result.HarshBrakeCount,
		HarshAccelCount: result.HarshAccelCount,
		SafetyScore:     safety,
		EfficiencyScore: efficiency,
		OverallScore:    overall,
	}
}
