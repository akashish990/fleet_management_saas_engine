package models

import "time"

type GeofenceEvent struct {
	ID         uint      `gorm:"primaryKey" json:"id"`
	GeofenceID uint      `gorm:"not null" json:"geofence_id"`
	VehicleID  uint      `gorm:"not null" json:"vehicle_id"`
	EventType  string    `gorm:"type:enum('enter','exit');not null" json:"event_type"`
	Latitude   float64   `json:"latitude"`
	Longitude  float64   `json:"longitude"`
	Timestamp  time.Time `gorm:"not null" json:"timestamp"`
	CreatedAt  time.Time `json:"created_at"`
}

func (GeofenceEvent) TableName() string { return "geofence_events" }

type DriverVehicleAssignment struct {
	ID           uint       `gorm:"primaryKey" json:"id"`
	DriverID     uint       `gorm:"not null" json:"driver_id"`
	VehicleID    uint       `gorm:"not null" json:"vehicle_id"`
	AssignedAt   time.Time  `gorm:"default:CURRENT_TIMESTAMP" json:"assigned_at"`
	UnassignedAt *time.Time `json:"unassigned_at"`
	IsActive     bool       `gorm:"default:true" json:"is_active"`
	CreatedBy    *uint      `json:"created_by"`
}

func (DriverVehicleAssignment) TableName() string { return "driver_vehicle_assignments" }
