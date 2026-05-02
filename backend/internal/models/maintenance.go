package models

import "time"

type MaintenanceSchedule struct {
	ID                    uint             `gorm:"primaryKey" json:"id"`
	VehicleID             uint             `gorm:"not null" json:"vehicle_id"`
	Vehicle               *Vehicle         `gorm:"foreignKey:VehicleID" json:"vehicle,omitempty"`
	MaintenanceTypeID     *uint            `json:"maintenance_type_id"`
	MaintenanceType       *MaintenanceType `gorm:"foreignKey:MaintenanceTypeID" json:"maintenance_type,omitempty"`
	Title                 string           `gorm:"size:300;not null" json:"title"`
	IntervalDays          int              `json:"interval_days"`
	IntervalKm            int              `json:"interval_km"`
	LastServiceDate       *time.Time       `json:"last_service_date"`
	LastServiceOdometerM  int64            `json:"last_service_odometer_m"`
	NextDueDate           *time.Time       `json:"next_due_date"`
	NextDueOdometerM      int64            `json:"next_due_odometer_m"`
	AlertDaysBefore       int              `gorm:"default:7" json:"alert_days_before"`
	AlertKmBefore         int              `gorm:"default:500" json:"alert_km_before"`
	IsActive              bool             `gorm:"default:true" json:"is_active"`
	CreatedAt             time.Time        `json:"created_at"`
	UpdatedAt             time.Time        `json:"updated_at"`
}

func (MaintenanceSchedule) TableName() string { return "maintenance_schedules" }
