package models

import (
	"database/sql/driver"
	"encoding/json"
	"fmt"
	"time"
)

// JSON helper type
type JSON json.RawMessage

func (j JSON) Value() (driver.Value, error) {
	if j == nil {
		return nil, nil
	}
	return string(j), nil
}

func (j *JSON) Scan(value interface{}) error {
	if value == nil {
		*j = nil
		return nil
	}
	s, ok := value.([]byte)
	if !ok {
		return fmt.Errorf("failed to unmarshal JSON: %v", value)
	}
	*j = s
	return nil
}

func (j JSON) MarshalJSON() ([]byte, error) {
	if j == nil {
		return []byte("null"), nil
	}
	return j, nil
}

// FlexString accepts JSON string OR number from GPS devices (e.g. ibutton sent as 0 or "abc123").
type FlexString string

func (fs *FlexString) UnmarshalJSON(data []byte) error {
	s := string(data)
	if len(s) >= 2 && s[0] == '"' {
		// Already a JSON string — strip quotes
		*fs = FlexString(s[1 : len(s)-1])
		return nil
	}
	// Number or other scalar — store as-is
	*fs = FlexString(s)
	return nil
}

func (fs FlexString) MarshalJSON() ([]byte, error) {
	return json.Marshal(string(fs))
}

func (fs FlexString) Value() (driver.Value, error) {
	return string(fs), nil
}

func (fs *FlexString) Scan(value interface{}) error {
	if value == nil {
		*fs = ""
		return nil
	}
	switch v := value.(type) {
	case []byte:
		*fs = FlexString(v)
	case string:
		*fs = FlexString(v)
	default:
		*fs = FlexString(fmt.Sprintf("%v", v))
	}
	return nil
}

// FlexBool accepts JSON true/false AND numeric 0/1 from GPS devices.
type FlexBool bool

func (fb *FlexBool) UnmarshalJSON(data []byte) error {
	switch string(data) {
	case "true", "1":
		*fb = true
	case "false", "0", "null":
		*fb = false
	default:
		return fmt.Errorf("cannot unmarshal %s into bool", data)
	}
	return nil
}

func (fb FlexBool) MarshalJSON() ([]byte, error) {
	return json.Marshal(bool(fb))
}

func (fb FlexBool) Value() (driver.Value, error) {
	return bool(fb), nil
}

func (fb *FlexBool) Scan(value interface{}) error {
	if value == nil {
		*fb = false
		return nil
	}
	switch v := value.(type) {
	case bool:
		*fb = FlexBool(v)
	case int64:
		*fb = FlexBool(v != 0)
	case []byte:
		*fb = FlexBool(len(v) > 0 && v[0] != 0)
	default:
		return fmt.Errorf("cannot scan %T into FlexBool", value)
	}
	return nil
}

// ============================================================
// ROLES & PERMISSIONS
// ============================================================

type Role struct {
	ID          uint      `gorm:"primaryKey" json:"id"`
	Name        string    `gorm:"size:100;uniqueIndex;not null" json:"name"`
	DisplayName string    `gorm:"size:150;not null" json:"display_name"`
	Description string    `gorm:"type:text" json:"description"`
	IsSystem    bool      `gorm:"default:false" json:"is_system"`
	CreatedAt   time.Time `json:"created_at"`
	UpdatedAt   time.Time `json:"updated_at"`
}

func (Role) TableName() string { return "roles" }

type Permission struct {
	ID          uint   `gorm:"primaryKey" json:"id"`
	Module      string `gorm:"size:100;not null" json:"module"`
	Action      string `gorm:"size:100;not null" json:"action"`
	Description string `gorm:"type:text" json:"description"`
}

func (Permission) TableName() string { return "permissions" }

// ============================================================
// USERS
// ============================================================

type User struct {
	ID                   uint       `gorm:"primaryKey" json:"id"`
	UUID                 string     `gorm:"size:36;uniqueIndex" json:"uuid"`
	Email                string     `gorm:"size:255;uniqueIndex;not null" json:"email"`
	PasswordHash         string     `gorm:"size:255;not null" json:"-"`
	FirstName            string     `gorm:"size:100;not null" json:"first_name"`
	LastName             string     `gorm:"size:100;not null" json:"last_name"`
	Phone                string     `gorm:"size:20" json:"phone"`
	AvatarURL            string     `gorm:"size:500" json:"avatar_url"`
	RoleID               *uint      `json:"role_id"`
	Role                 *Role      `gorm:"foreignKey:RoleID" json:"role,omitempty"`
	IsAdmin              bool       `gorm:"default:false" json:"is_admin"`
	IsActive             bool       `gorm:"default:true" json:"is_active"`
	EmailVerified        bool       `gorm:"default:false" json:"email_verified"`
	LastLoginAt          *time.Time `json:"last_login_at"`
	PasswordResetToken   string     `gorm:"size:255" json:"-"`
	PasswordResetExpires *time.Time `json:"-"`
	Country              string     `gorm:"size:100;default:''" json:"country"`
	Timezone             string     `gorm:"size:100;default:'UTC'" json:"timezone"`
	Language             string     `gorm:"size:10;default:'en'" json:"language"`
	NotificationPrefs    JSON       `gorm:"type:json" json:"notification_prefs"`
	CreatedBy            *uint      `json:"created_by"`
	CreatedAt            time.Time  `json:"created_at"`
	UpdatedAt            time.Time  `json:"updated_at"`
	DeletedAt            *time.Time `gorm:"index" json:"deleted_at,omitempty"`
}

func (User) TableName() string { return "users" }

func (u *User) FullName() string {
	return u.FirstName + " " + u.LastName
}

// ============================================================
// DEVICES & VEHICLES
// ============================================================

type Device struct {
	ID              uint       `gorm:"primaryKey" json:"id"`
	IMEI            string     `gorm:"size:20;uniqueIndex;not null" json:"imei"`
	Codec           string     `gorm:"size:20;default:'codec8e'" json:"codec"`
	Name            string     `gorm:"size:200" json:"name"`
	Model           string     `gorm:"size:100" json:"model"`
	FirmwareVersion string     `gorm:"size:50" json:"firmware_version"`
	SimNumber       string     `gorm:"size:20" json:"sim_number"`
	IsActive        bool       `gorm:"default:true" json:"is_active"`
	LastSeenAt      *time.Time `json:"last_seen_at"`
	AssignedUserID  *uint      `json:"assigned_user_id"`
	AssignedUser    *User      `gorm:"foreignKey:AssignedUserID" json:"assigned_user,omitempty"`
	CreatedAt       time.Time  `json:"created_at"`
	UpdatedAt       time.Time  `json:"updated_at"`
}

func (Device) TableName() string { return "devices" }

type Vendor struct {
	ID            uint      `gorm:"primaryKey" json:"id"`
	Name          string    `gorm:"size:200;not null" json:"name"`
	ContactPerson string    `gorm:"size:150" json:"contact_person"`
	Email         string    `gorm:"size:255" json:"email"`
	Phone         string    `gorm:"size:20" json:"phone"`
	Address       string    `gorm:"type:text" json:"address"`
	City          string    `gorm:"size:100" json:"city"`
	State         string    `gorm:"size:100" json:"state"`
	Country       string    `gorm:"size:100" json:"country"`
	PostalCode    string    `gorm:"size:20" json:"postal_code"`
	VendorType    string    `gorm:"type:enum('fuel','maintenance','insurance','leasing','other');default:'other'" json:"vendor_type"`
	Notes         string    `gorm:"type:text" json:"notes"`
	IsActive      bool      `gorm:"default:true" json:"is_active"`
	CreatedBy     *uint     `json:"created_by"`
	CreatedAt     time.Time `json:"created_at"`
	UpdatedAt     time.Time `json:"updated_at"`
}

func (Vendor) TableName() string { return "vendors" }

type Vehicle struct {
	ID                 uint       `gorm:"primaryKey" json:"id"`
	UUID               string     `gorm:"size:36;uniqueIndex" json:"uuid"`
	UserID             uint       `gorm:"not null" json:"user_id"`
	User               *User      `gorm:"foreignKey:UserID" json:"user,omitempty"`
	DeviceID           *uint      `json:"device_id"`
	Device             *Device    `gorm:"foreignKey:DeviceID" json:"device,omitempty"`
	VendorID           *uint      `json:"vendor_id"`
	Vendor             *Vendor    `gorm:"foreignKey:VendorID" json:"vendor,omitempty"`
	Name               string     `gorm:"size:200;not null" json:"name"`
	RegistrationNumber string     `gorm:"size:50;not null" json:"registration_number"`
	VIN                string     `gorm:"size:50" json:"vin"`
	Make               string     `gorm:"size:100" json:"make"`
	Model              string     `gorm:"size:100" json:"model"`
	Year               int        `json:"year"`
	Color              string     `gorm:"size:50" json:"color"`
	FuelType           string     `gorm:"type:enum('petrol','diesel','electric','hybrid','cng','lpg');default:'petrol'" json:"fuel_type"`
	VehicleType        string     `gorm:"type:enum('car','truck','bus','motorcycle','van','trailer','other');default:'car'" json:"vehicle_type"`
	CapacityKg         float64    `json:"capacity_kg"`
	SeatingCapacity    int        `json:"seating_capacity"`
	PurchaseDate       *time.Time `json:"purchase_date"`
	PurchasePrice      float64    `json:"purchase_price"`
	InsuranceNumber    string     `gorm:"size:100" json:"insurance_number"`
	InsuranceExpiry    *time.Time `json:"insurance_expiry"`
	RegistrationExpiry *time.Time `json:"registration_expiry"`
	OdometerM          int64      `gorm:"default:0" json:"odometer_m"`
	Status             string     `gorm:"type:enum('active','inactive','maintenance','decommissioned');default:'active'" json:"status"`
	AvatarURL          string     `gorm:"size:500" json:"avatar_url"`
	Notes              string     `gorm:"type:text" json:"notes"`
	IMEI               string     `gorm:"size:20;column:imei" json:"imei"`
	CreatedAt          time.Time  `json:"created_at"`
	UpdatedAt          time.Time  `json:"updated_at"`
	DeletedAt          *time.Time `gorm:"index" json:"deleted_at,omitempty"`

	// Virtual fields
	LastPosition     *VehicleLastPosition `gorm:"-" json:"last_position,omitempty"`
	DriverName       string               `gorm:"-" json:"driver_name,omitempty"`
	AssignedDriverID *uint                `gorm:"-" json:"assigned_driver_id,omitempty"`
}

func (Vehicle) TableName() string { return "vehicles" }

// ============================================================
// TELEMETRY
// ============================================================

type TelemetryData struct {
	ID           uint      `gorm:"primaryKey" json:"id"`
	IMEI         string    `gorm:"size:20;not null;index" json:"imei"`
	DeviceID     *uint     `gorm:"-" json:"device_id"`  // not a DB column — resolved in handler
	VehicleID    *uint     `gorm:"-" json:"vehicle_id"` // not a DB column — resolved in handler
	Timestamp    time.Time `gorm:"not null;index" json:"timestamp"`
	Priority     int8      `gorm:"default:0" json:"priority"`
	PriorityName string    `gorm:"-" json:"priority_name"` // no DB column
	Longitude    float64   `json:"longitude"`
	Latitude     float64   `json:"latitude"`
	AltitudeM    int16     `gorm:"default:0" json:"altitude_m"`
	// DB column is heading_deg; JSON keeps angle_deg for device/API compatibility
	AngleDeg       int16    `gorm:"column:heading_deg;default:0" json:"angle_deg"`
	Satellites     int8     `gorm:"default:0" json:"satellites"`
	SpeedKmh       int16    `gorm:"default:0" json:"speed_kmh"`
	EventIoID      int      `gorm:"default:0" json:"event_io_id"`
	EventIoName    string   `gorm:"-" json:"event_io_name"` // no DB column
	Ignition       FlexBool `gorm:"default:false" json:"ignition"`
	Movement       FlexBool `gorm:"default:false" json:"movement"`
	DataMode       int8     `gorm:"default:0" json:"data_mode"`
	GsmSignal      int8     `gorm:"default:0" json:"gsm_signal"`
	SleepMode      int8     `gorm:"default:0" json:"sleep_mode"`
	Io6            int      `gorm:"-" json:"io_6"`  // no DB column
	Io69           int8     `gorm:"-" json:"io_69"` // no DB column
	DigitalInput1  FlexBool `gorm:"default:false" json:"digital_input_1"`
	DigitalOutput1 FlexBool `gorm:"default:false" json:"digital_output_1"`
	DigitalInput2  FlexBool `gorm:"default:false" json:"digital_input_2"`
	DigitalInput3  FlexBool `gorm:"default:false" json:"digital_input_3"`
	Io252          int8     `gorm:"-" json:"io_252"` // no DB column
	Io181          int16    `gorm:"-" json:"io_181"` // no DB column
	Io182          int16    `gorm:"-" json:"io_182"` // no DB column
	// DB stores volts; JSON field renamed to match — used by updateLastPosition (×1000 → mv)
	ExternalVoltageV  float32    `gorm:"column:external_voltage_v;default:0" json:"external_voltage_v"`
	GsmAreaCode       int        `gorm:"default:0" json:"gsm_area_code"`
	BatteryVoltageV   float32    `gorm:"column:battery_voltage_v;default:0" json:"battery_voltage_v"`
	BatteryCurrentMa  int        `gorm:"-" json:"battery_current_ma"` // DB col is battery_current_a
	AnalogInput1      int        `gorm:"-" json:"analog_input_1"`     // DB col is analog_input_1_v
	AxisX             int        `gorm:"-" json:"axis_x"`             // DB col is axis_x_mg
	AxisY             int        `gorm:"-" json:"axis_y"`             // DB col is axis_y_mg
	AxisZ             int        `gorm:"-" json:"axis_z"`             // DB col is axis_z_mg
	ActiveGsmOperator int        `gorm:"default:0" json:"active_gsm_operator"`
	TripOdometerM     int64      `gorm:"default:0" json:"trip_odometer_m"`
	TotalOdometerM    int64      `gorm:"default:0" json:"total_odometer_m"`
	OdometerM         int64      `gorm:"-" json:"odometer_m"`                      // no dedicated DB column; use total_odometer_m
	ExtVoltageMv      int        `gorm:"-" json:"ext_voltage_mv"`                  // duplicate/legacy — no DB column
	Ibutton           FlexString `gorm:"column:ibutton_id;size:50" json:"ibutton"` // DB col is ibutton_id
	Codec             string     `gorm:"size:20" json:"codec"`
	RawData           JSON       `gorm:"type:json" json:"raw_data,omitempty"`
	CreatedAt         time.Time  `json:"created_at"`
}

func (TelemetryData) TableName() string { return "telemetry_data" }

type VehicleLastPosition struct {
	VehicleID                   uint      `gorm:"primaryKey" json:"vehicle_id"`
	IMEI                        string    `gorm:"size:20" json:"imei"`
	Latitude                    float64   `json:"latitude"`
	Longitude                   float64   `json:"longitude"`
	AltitudeM                   int16     `json:"altitude_m"`
	AngleDeg                    int16     `json:"angle_deg"`
	SpeedKmh                    int16     `json:"speed_kmh"`
	Ignition                    bool      `json:"ignition"`
	Movement                    bool      `json:"movement"`
	GsmSignal                   int8      `json:"gsm_signal"`
	ExternalVoltageMv           int       `json:"external_voltage_mv"`
	BatteryVoltageMv            int       `json:"battery_voltage_mv"`
	FuelLevelPct                *float64  `gorm:"-" json:"fuelLevelPct,omitempty"`
	FuelSource                  string    `gorm:"-" json:"fuelSource,omitempty"`
	VehicleBatteryVoltage       *float64  `gorm:"-" json:"vehicleBatteryVoltage,omitempty"`
	VehicleBatteryVoltageSource string    `gorm:"-" json:"vehicleBatteryVoltageSource,omitempty"`
	OdometerM                   int64     `json:"odometer_m"`
	Satellites                  int8      `json:"satellites"`
	Address                     string    `gorm:"size:500" json:"address"`
	Timestamp                   time.Time `gorm:"autoUpdateTime:false" json:"timestamp"`
	UpdatedAt                   time.Time `gorm:"autoUpdateTime:false" json:"updated_at"`
}

func (VehicleLastPosition) TableName() string { return "vehicle_last_positions" }

// ============================================================
// DRIVERS
// ============================================================

type Driver struct {
	ID               uint       `gorm:"primaryKey" json:"id"`
	UUID             string     `gorm:"size:36;uniqueIndex" json:"uuid"`
	UserID           uint       `gorm:"not null" json:"user_id"`
	User             *User      `gorm:"foreignKey:UserID" json:"user,omitempty"`
	FirstName        string     `gorm:"size:100;not null" json:"first_name"`
	LastName         string     `gorm:"size:100;not null" json:"last_name"`
	Email            string     `gorm:"size:255" json:"email"`
	Phone            string     `gorm:"size:20" json:"phone"`
	AvatarURL        string     `gorm:"size:500" json:"avatar_url"`
	LicenseNumber    string     `gorm:"size:100" json:"license_number"`
	LicenseType      string     `gorm:"size:50" json:"license_type"`
	LicenseExpiry    *time.Time `json:"license_expiry"`
	DateOfBirth      *time.Time `json:"date_of_birth"`
	Address          string     `gorm:"type:text" json:"address"`
	City             string     `gorm:"size:100" json:"city"`
	State            string     `gorm:"size:100" json:"state"`
	Country          string     `gorm:"size:100" json:"country"`
	IbuttonID        string     `gorm:"size:50" json:"ibutton_id"`
	RfidTag          string     `gorm:"size:50" json:"rfid_tag"`
	EmployeeID       string     `gorm:"size:50" json:"employee_id"`
	JoiningDate      *time.Time `json:"joining_date"`
	Status           string     `gorm:"type:enum('active','inactive','on_leave','terminated');default:'active'" json:"status"`
	PerformanceScore float64    `gorm:"type:decimal(5,2);default:0" json:"performance_score"`
	Notes            string     `gorm:"type:text" json:"notes"`
	CreatedAt        time.Time  `json:"created_at"`
	UpdatedAt        time.Time  `json:"updated_at"`
	DeletedAt        *time.Time `gorm:"index" json:"deleted_at,omitempty"`

	CurrentVehicleID *uint `gorm:"-" json:"current_vehicle_id"`
}

func (Driver) TableName() string { return "drivers" }

func (d *Driver) FullName() string {
	return d.FirstName + " " + d.LastName
}

// ============================================================
// TRIPS
// ============================================================

type Trip struct {
	ID              uint       `gorm:"primaryKey" json:"id"`
	UUID            string     `gorm:"size:36;uniqueIndex" json:"uuid"`
	VehicleID       uint       `gorm:"not null" json:"vehicle_id"`
	Vehicle         *Vehicle   `gorm:"foreignKey:VehicleID" json:"vehicle,omitempty"`
	DriverID        *uint      `json:"driver_id"`
	Driver          *Driver    `gorm:"foreignKey:DriverID" json:"driver,omitempty"`
	UserID          uint       `gorm:"not null" json:"user_id"`
	StartTimestamp  time.Time  `gorm:"not null" json:"start_timestamp"`
	EndTimestamp    *time.Time `json:"end_timestamp"`
	StartLatitude   float64    `json:"start_latitude"`
	StartLongitude  float64    `json:"start_longitude"`
	EndLatitude     float64    `json:"end_latitude"`
	EndLongitude    float64    `json:"end_longitude"`
	StartAddress    string     `gorm:"size:500" json:"start_address"`
	EndAddress      string     `gorm:"size:500" json:"end_address"`
	DistanceM       int64      `gorm:"default:0" json:"distance_m"`
	DurationSeconds int        `gorm:"default:0" json:"duration_seconds"`
	MaxSpeedKmh     int16      `gorm:"default:0" json:"max_speed_kmh"`
	AvgSpeedKmh     float64    `gorm:"type:decimal(6,2);default:0" json:"avg_speed_kmh"`
	IdleTimeSeconds int        `gorm:"default:0" json:"idle_time_seconds"`
	OverspeedCount  int        `gorm:"default:0" json:"overspeed_count"`
	HarshBrakeCount int        `gorm:"default:0" json:"harsh_brake_count"`
	HarshAccelCount int        `gorm:"default:0" json:"harsh_accel_count"`
	FuelConsumedL   float64    `gorm:"type:decimal(8,2)" json:"fuel_consumed_l"`
	StartOdometerM  int64      `json:"start_odometer_m"`
	EndOdometerM    int64      `json:"end_odometer_m"`
	TripType        string     `gorm:"type:enum('automatic','manual');default:'automatic'" json:"trip_type"`
	Status          string     `gorm:"type:enum('ongoing','completed','cancelled');default:'ongoing'" json:"status"`
	Notes           string     `gorm:"type:text" json:"notes"`
	CreatedAt       time.Time  `json:"created_at"`
	UpdatedAt       time.Time  `json:"updated_at"`
}

func (Trip) TableName() string { return "trips" }

// ============================================================
// GEOFENCES
// ============================================================

type Geofence struct {
	ID          uint       `gorm:"primaryKey" json:"id"`
	UUID        string     `gorm:"size:36;uniqueIndex" json:"uuid"`
	UserID      uint       `gorm:"not null" json:"user_id"`
	Name        string     `gorm:"size:200;not null" json:"name"`
	Description string     `gorm:"type:text" json:"description"`
	ShapeType   string     `gorm:"type:enum('circle','polygon','rectangle');not null" json:"shape_type"`
	CenterLat   float64    `json:"center_lat"`
	CenterLng   float64    `json:"center_lng"`
	RadiusM     float64    `gorm:"type:decimal(10,2)" json:"radius_m"`
	Coordinates JSON       `gorm:"type:json" json:"coordinates"`
	Color       string     `gorm:"size:20;default:'#FF5733'" json:"color"`
	IsActive    bool       `gorm:"default:true" json:"is_active"`
	CreatedAt   time.Time  `json:"created_at"`
	UpdatedAt   time.Time  `json:"updated_at"`
	DeletedAt   *time.Time `gorm:"index" json:"deleted_at,omitempty"`

	Vehicles []Vehicle `gorm:"many2many:geofence_vehicle_assignments;" json:"vehicles,omitempty"`
}

func (Geofence) TableName() string { return "geofences" }

type GeofenceVehicleAssignment struct {
	ID           uint      `gorm:"primaryKey" json:"id"`
	GeofenceID   uint      `gorm:"not null" json:"geofence_id"`
	VehicleID    uint      `gorm:"not null" json:"vehicle_id"`
	AlertOnEnter bool      `gorm:"default:true" json:"alert_on_enter"`
	AlertOnExit  bool      `gorm:"default:true" json:"alert_on_exit"`
	AssignedAt   time.Time `gorm:"default:CURRENT_TIMESTAMP" json:"assigned_at"`
}

func (GeofenceVehicleAssignment) TableName() string { return "geofence_vehicle_assignments" }

// ============================================================
// VEHICLE GROUPS
// ============================================================

type VehicleGroup struct {
	ID           uint       `gorm:"primaryKey" json:"id"`
	UUID         string     `gorm:"size:36;uniqueIndex" json:"uuid"`
	UserID       uint       `gorm:"not null" json:"user_id"`
	Name         string     `gorm:"size:200;not null" json:"name"`
	Description  string     `gorm:"type:text" json:"description"`
	IsSystem     bool       `gorm:"default:false" json:"is_system"`
	VehicleCount int        `gorm:"-" json:"vehicle_count"`
	CreatedAt    time.Time  `json:"created_at"`
	UpdatedAt    time.Time  `json:"updated_at"`
	DeletedAt    *time.Time `gorm:"index" json:"deleted_at,omitempty"`
}

func (VehicleGroup) TableName() string { return "vehicle_groups" }

type VehicleGroupAssignment struct {
	ID             uint      `gorm:"primaryKey" json:"id"`
	VehicleGroupID uint      `gorm:"not null;index" json:"vehicle_group_id"`
	VehicleID      uint      `gorm:"not null;index" json:"vehicle_id"`
	AssignedAt     time.Time `gorm:"autoCreateTime:false;default:CURRENT_TIMESTAMP" json:"assigned_at"`
}

func (VehicleGroupAssignment) TableName() string { return "vehicle_group_assignments" }

// ============================================================
// ALERTS
// ============================================================

type AlertRule struct {
	ID                 uint      `gorm:"primaryKey" json:"id"`
	UserID             uint      `gorm:"not null" json:"user_id"`
	Name               string    `gorm:"size:200;not null" json:"name"`
	AlertType          string    `gorm:"size:50;not null" json:"alert_type"`
	ThresholdValue     float64   `gorm:"type:decimal(10,2)" json:"threshold_value"`
	ThresholdUnit      string    `gorm:"size:20" json:"threshold_unit"`
	VehicleIDs         JSON      `gorm:"type:json" json:"vehicle_ids"`
	GeofenceID         *uint     `json:"geofence_id"`
	NotifyEmail        bool      `gorm:"default:true" json:"notify_email"`
	NotifySMS          bool      `gorm:"default:false" json:"notify_sms"`
	NotifyPush         bool      `gorm:"default:true" json:"notify_push"`
	NotificationEmails JSON      `gorm:"type:json" json:"notification_emails"`
	CooldownMinutes    int       `gorm:"default:5" json:"cooldown_minutes"`
	IsActive           bool      `gorm:"default:true" json:"is_active"`
	CreatedAt          time.Time `json:"created_at"`
	UpdatedAt          time.Time `json:"updated_at"`
}

func (AlertRule) TableName() string { return "alert_rules" }

type AlertNotification struct {
	ID             uint       `gorm:"primaryKey" json:"id"`
	AlertRuleID    *uint      `json:"alert_rule_id"`
	VehicleID      *uint      `json:"vehicle_id"`
	Vehicle        *Vehicle   `gorm:"foreignKey:VehicleID" json:"vehicle,omitempty"`
	DriverID       *uint      `json:"driver_id"`
	AlertType      string     `gorm:"size:100;not null" json:"alert_type"`
	Severity       string     `gorm:"type:enum('info','warning','critical');default:'warning'" json:"severity"`
	Title          string     `gorm:"size:300;not null" json:"title"`
	Message        string     `gorm:"type:text;not null" json:"message"`
	Latitude       float64    `json:"latitude"`
	Longitude      float64    `json:"longitude"`
	Value          float64    `gorm:"type:decimal(10,2)" json:"value"`
	Unit           string     `gorm:"size:20" json:"unit"`
	IsRead         bool       `gorm:"default:false" json:"is_read"`
	AcknowledgedAt *time.Time `json:"acknowledged_at"`
	AcknowledgedBy *uint      `json:"acknowledged_by"`
	TriggeredAt    time.Time  `gorm:"not null" json:"triggered_at"`
	CreatedAt      time.Time  `json:"created_at"`
}

func (AlertNotification) TableName() string { return "alert_notifications" }

// ============================================================
// MAINTENANCE
// ============================================================

type MaintenanceType struct {
	ID          uint   `gorm:"primaryKey" json:"id"`
	Name        string `gorm:"size:200;not null" json:"name"`
	Description string `gorm:"type:text" json:"description"`
	IsActive    bool   `gorm:"default:true" json:"is_active"`
}

func (MaintenanceType) TableName() string { return "maintenance_types" }

type MaintenanceRecord struct {
	ID                   uint             `gorm:"primaryKey" json:"id"`
	VehicleID            uint             `gorm:"not null" json:"vehicle_id"`
	Vehicle              *Vehicle         `gorm:"foreignKey:VehicleID" json:"vehicle,omitempty"`
	MaintenanceTypeID    *uint            `json:"maintenance_type_id"`
	MaintenanceType      *MaintenanceType `gorm:"foreignKey:MaintenanceTypeID" json:"maintenance_type,omitempty"`
	VendorID             *uint            `json:"vendor_id"`
	Vendor               *Vendor          `gorm:"foreignKey:VendorID" json:"vendor,omitempty"`
	Title                string           `gorm:"size:300;not null" json:"title"`
	Description          string           `gorm:"type:text" json:"description"`
	ServiceDate          time.Time        `gorm:"not null" json:"service_date"`
	NextServiceDate      *time.Time       `json:"next_service_date"`
	NextServiceOdometerM int64            `json:"next_service_odometer_m"`
	OdometerAtService    int64            `json:"odometer_at_service"`
	Cost                 float64          `gorm:"type:decimal(12,2)" json:"cost"`
	Currency             string           `gorm:"size:3;default:'USD'" json:"currency"`
	InvoiceNumber        string           `gorm:"size:100" json:"invoice_number"`
	PerformedBy          string           `gorm:"size:200" json:"performed_by"`
	Status               string           `gorm:"type:enum('scheduled','in_progress','completed','cancelled');default:'completed'" json:"status"`
	Notes                string           `gorm:"type:text" json:"notes"`
	AttachmentURLs       JSON             `gorm:"type:json" json:"attachment_urls"`
	CreatedBy            *uint            `json:"created_by"`
	CreatedAt            time.Time        `json:"created_at"`
	UpdatedAt            time.Time        `json:"updated_at"`
}

func (MaintenanceRecord) TableName() string { return "maintenance_records" }

// ============================================================
// EXPENSES
// ============================================================

type ExpenseCategory struct {
	ID       uint   `gorm:"primaryKey" json:"id"`
	Name     string `gorm:"size:100;not null" json:"name"`
	Icon     string `gorm:"size:50" json:"icon"`
	Color    string `gorm:"size:20" json:"color"`
	IsActive bool   `gorm:"default:true" json:"is_active"`
}

func (ExpenseCategory) TableName() string { return "expense_categories" }

type Expense struct {
	ID             uint             `gorm:"primaryKey" json:"id"`
	UserID         uint             `gorm:"not null" json:"user_id"`
	User           *User            `gorm:"foreignKey:UserID" json:"user,omitempty"`
	VehicleID      *uint            `json:"vehicle_id"`
	Vehicle        *Vehicle         `gorm:"foreignKey:VehicleID" json:"vehicle,omitempty"`
	DriverID       *uint            `json:"driver_id"`
	Driver         *Driver          `gorm:"foreignKey:DriverID" json:"driver,omitempty"`
	VendorID       *uint            `json:"vendor_id"`
	Vendor         *Vendor          `gorm:"foreignKey:VendorID" json:"vendor,omitempty"`
	CategoryID     *uint            `json:"category_id"`
	Category       *ExpenseCategory `gorm:"foreignKey:CategoryID" json:"category,omitempty"`
	Title          string           `gorm:"size:300;not null" json:"title"`
	Description    string           `gorm:"type:text" json:"description"`
	Amount         float64          `gorm:"type:decimal(12,2);not null" json:"amount"`
	Currency       string           `gorm:"size:3;default:'USD'" json:"currency"`
	ExpenseDate    time.Time        `gorm:"not null" json:"expense_date"`
	PaymentMethod  string           `gorm:"type:enum('cash','card','bank_transfer','other');default:'cash'" json:"payment_method"`
	ReceiptURL     string           `gorm:"size:500" json:"receipt_url"`
	AttachmentURLs JSON             `gorm:"type:json" json:"attachment_urls"`
	IsApproved     bool             `gorm:"default:false" json:"is_approved"`
	ApprovedBy     *uint            `json:"approved_by"`
	ApprovedAt     *time.Time       `json:"approved_at"`
	Notes          string           `gorm:"type:text" json:"notes"`
	// Enhanced fields
	ExpenseType   string `gorm:"size:50" json:"expense_type"`
	Location      string `gorm:"size:500" json:"location"`
	RecipientType string `gorm:"size:50" json:"recipient_type"`
	InvoiceNumber string `gorm:"size:100" json:"invoice_number"`

	Documents []ExpenseDocument `gorm:"foreignKey:ExpenseID" json:"documents,omitempty"`
	DocCount  int64             `gorm:"-" json:"doc_count"`
	CreatedAt time.Time         `json:"created_at"`
	UpdatedAt time.Time         `json:"updated_at"`
}

func (Expense) TableName() string { return "expenses" }

type ExpenseDocument struct {
	ID         uint      `gorm:"primaryKey" json:"id"`
	ExpenseID  uint      `gorm:"not null;index" json:"expense_id"`
	FileName   string    `gorm:"size:300;not null" json:"file_name"`
	FilePath   string    `gorm:"size:500;default:''" json:"file_path"`
	FileSize   int64     `gorm:"default:0" json:"file_size"`
	FileData   []byte    `gorm:"type:bytea" json:"-"`
	UploadedAt time.Time `gorm:"default:CURRENT_TIMESTAMP" json:"uploaded_at"`
}

func (ExpenseDocument) TableName() string { return "expense_documents" }

// ============================================================
// DOCUMENTS
// ============================================================

type Document struct {
	ID             uint       `gorm:"primaryKey" json:"id"`
	UserID         uint       `gorm:"not null" json:"user_id"`
	EntityType     string     `gorm:"type:enum('vehicle','driver','vendor','company');not null" json:"entity_type"`
	EntityID       uint       `gorm:"not null" json:"entity_id"`
	DocumentType   string     `gorm:"size:100;not null" json:"document_type"`
	Name           string     `gorm:"size:300;not null" json:"name"`
	FileURL        string     `gorm:"size:500;not null" json:"file_url"`
	FileSizeBytes  int64      `json:"file_size_bytes"`
	MimeType       string     `gorm:"size:100" json:"mime_type"`
	IssueDate      *time.Time `json:"issue_date"`
	ExpiryDate     *time.Time `json:"expiry_date"`
	DocumentNumber string     `gorm:"size:100" json:"document_number"`
	Notes          string     `gorm:"type:text" json:"notes"`
	IsActive       bool       `gorm:"default:true" json:"is_active"`
	CreatedAt      time.Time  `json:"created_at"`
	UpdatedAt      time.Time  `json:"updated_at"`
}

func (Document) TableName() string { return "documents" }

// ============================================================
// SUBSCRIPTIONS
// ============================================================

type SubscriptionPlan struct {
	ID           uint      `gorm:"primaryKey" json:"id"`
	Name         string    `gorm:"size:100;not null" json:"name"`
	Description  string    `gorm:"type:text" json:"description"`
	PriceMonthly float64   `gorm:"type:decimal(10,2)" json:"price_monthly"`
	PriceYearly  float64   `gorm:"type:decimal(10,2)" json:"price_yearly"`
	Currency     string    `gorm:"size:3;default:'USD'" json:"currency"`
	MaxVehicles  int       `json:"max_vehicles"`
	MaxUsers     int       `json:"max_users"`
	MaxDrivers   int       `json:"max_drivers"`
	Features     JSON      `gorm:"type:json" json:"features"`
	IsActive     bool      `gorm:"default:true" json:"is_active"`
	CreatedAt    time.Time `json:"created_at"`
	UpdatedAt    time.Time `json:"updated_at"`
}

func (SubscriptionPlan) TableName() string { return "subscription_plans" }

type UserSubscription struct {
	ID     uint              `gorm:"primaryKey" json:"id"`
	UserID uint              `gorm:"not null" json:"user_id"`
	User   *User             `gorm:"foreignKey:UserID" json:"user,omitempty"`
	PlanID uint              `gorm:"not null" json:"plan_id"`
	Plan   *SubscriptionPlan `gorm:"foreignKey:PlanID" json:"plan,omitempty"`
	// Keep enum shape aligned with the existing database; startup does not auto-migrate these tables.
	BillingCycle string     `gorm:"type:enum('monthly','yearly');default:'monthly'" json:"billing_cycle"`
	StartDate    time.Time  `gorm:"not null" json:"start_date"`
	EndDate      *time.Time `json:"end_date"`
	// Expanded enum includes pending_payment in the PostgreSQL schema.
	Status        string     `gorm:"type:enum('active','cancelled','expired','trial','pending_payment');default:'pending_payment'" json:"status"`
	PaymentMethod string     `gorm:"size:100" json:"payment_method"`
	LastBilledAt  *time.Time `json:"last_billed_at"`
	NextBillingAt *time.Time `json:"next_billing_at"`
	AmountPaid    float64    `gorm:"type:decimal(10,2)" json:"amount_paid"`
	Notes         string     `gorm:"type:text" json:"notes"`
	// License columns are provided by the migrated PostgreSQL schema.
	LicenseKey       string     `gorm:"size:200" json:"license_key"`
	LicenseExpiresAt *time.Time `json:"license_expires_at"`
	RenewedAt        *time.Time `json:"renewed_at"`
	RenewalCount     int        `gorm:"default:0" json:"renewal_count"`
	PaymentID        *uint      `json:"payment_id"`
	AssignedBy       *uint      `json:"assigned_by"`
	AssignedByUser   *User      `gorm:"foreignKey:AssignedBy" json:"assigned_by_user,omitempty"`
	IsTestMode       bool       `gorm:"default:false" json:"is_test_mode"`
	CreatedAt        time.Time  `json:"created_at"`
	UpdatedAt        time.Time  `json:"updated_at"`
}

func (UserSubscription) TableName() string { return "user_subscriptions" }

// SubscriptionPayment tracks every payment transaction (pending → confirmed/rejected)
type SubscriptionPayment struct {
	ID             uint              `gorm:"primaryKey" json:"id"`
	UserID         uint              `gorm:"not null;index" json:"user_id"`
	User           *User             `gorm:"foreignKey:UserID" json:"user,omitempty"`
	PlanID         uint              `gorm:"not null" json:"plan_id"`
	Plan           *SubscriptionPlan `gorm:"foreignKey:PlanID" json:"plan,omitempty"`
	SubscriptionID *uint             `json:"subscription_id"` // set after admin confirms

	// Payment details submitted by user
	Amount          float64    `gorm:"type:decimal(10,2);not null" json:"amount"`
	Currency        string     `gorm:"size:10;default:'USD'" json:"currency"`
	BillingCycle    string     `gorm:"size:20;default:'monthly'" json:"billing_cycle"`
	PaymentMethod   string     `gorm:"size:50;default:'bank_transfer'" json:"payment_method"`
	TransactionID   string     `gorm:"size:200" json:"transaction_id"`   // bank ref entered by user
	ReferenceNumber string     `gorm:"size:200" json:"reference_number"` // internal ref
	ReceiptURL      string     `gorm:"size:500" json:"receipt_url"`
	PaymentDate     *time.Time `json:"payment_date"`
	Notes           string     `gorm:"type:text" json:"notes"`

	// Status: pending → confirmed / rejected
	Status string `gorm:"size:20" json:"status"`

	// Admin review fields
	ConfirmedBy     *uint      `json:"confirmed_by"`
	ConfirmedByUser *User      `gorm:"foreignKey:ConfirmedBy" json:"confirmed_by_user,omitempty"`
	ConfirmedAt     *time.Time `json:"confirmed_at"`
	RejectionReason string     `gorm:"type:text" json:"rejection_reason"`

	CreatedAt time.Time `json:"created_at"`
	UpdatedAt time.Time `json:"updated_at"`
}

func (SubscriptionPayment) TableName() string { return "subscription_payments" }

// ============================================================
// SUPPORT TICKETS
// ============================================================

type SupportTicket struct {
	ID             uint       `gorm:"primaryKey" json:"id"`
	UUID           string     `gorm:"size:36;uniqueIndex" json:"uuid"`
	UserID         uint       `gorm:"not null" json:"user_id"`
	User           *User      `gorm:"foreignKey:UserID" json:"user,omitempty"`
	AssignedTo     *uint      `json:"assigned_to"`
	Subject        string     `gorm:"size:500;not null" json:"subject"`
	Description    string     `gorm:"type:text;not null" json:"description"`
	Category       string     `gorm:"type:enum('technical','billing','account','feature_request','bug','other');default:'technical'" json:"category"`
	Priority       string     `gorm:"type:enum('low','medium','high','urgent');default:'medium'" json:"priority"`
	Status         string     `gorm:"type:enum('open','in_progress','waiting','resolved','closed');default:'open'" json:"status"`
	Resolution     string     `gorm:"type:text" json:"resolution"`
	ResolvedAt     *time.Time `json:"resolved_at"`
	AttachmentURLs JSON       `gorm:"type:json" json:"attachment_urls"`
	CreatedAt      time.Time  `json:"created_at"`
	UpdatedAt      time.Time  `json:"updated_at"`

	Replies []SupportTicketReply `gorm:"foreignKey:TicketID" json:"replies,omitempty"`
}

func (SupportTicket) TableName() string { return "support_tickets" }

type SupportTicketReply struct {
	ID          uint      `gorm:"primaryKey" json:"id"`
	TicketID    uint      `gorm:"not null" json:"ticket_id"`
	UserID      uint      `gorm:"not null" json:"user_id"`
	User        *User     `gorm:"foreignKey:UserID" json:"user,omitempty"`
	Message     string    `gorm:"type:text;not null" json:"message"`
	IsInternal  bool      `gorm:"default:false" json:"is_internal"`
	Attachments JSON      `gorm:"type:json" json:"attachments"`
	CreatedAt   time.Time `json:"created_at"`
}

func (SupportTicketReply) TableName() string { return "support_ticket_replies" }

// ============================================================
// AI INSIGHTS
// ============================================================

type AIInsight struct {
	ID             uint       `gorm:"primaryKey" json:"id"`
	UserID         *uint      `json:"user_id"`
	VehicleID      *uint      `json:"vehicle_id"`
	Vehicle        *Vehicle   `gorm:"foreignKey:VehicleID" json:"vehicle,omitempty"`
	DriverID       *uint      `json:"driver_id"`
	Driver         *Driver    `gorm:"foreignKey:DriverID" json:"driver,omitempty"`
	InsightType    string     `gorm:"size:100;not null" json:"insight_type"`
	Title          string     `gorm:"size:300;not null" json:"title"`
	Description    string     `gorm:"type:text;not null" json:"description"`
	Severity       string     `gorm:"type:enum('info','warning','critical');default:'info'" json:"severity"`
	Recommendation string     `gorm:"type:text" json:"recommendation"`
	IsDismissed    bool       `gorm:"default:false" json:"is_dismissed"`
	ExpiresAt      *time.Time `json:"expires_at"`
	Metadata       JSON       `gorm:"type:json" json:"metadata"`
	CreatedAt      time.Time  `json:"created_at"`
}

func (AIInsight) TableName() string { return "ai_insights" }

// ============================================================
// DRIVER PERFORMANCE
// ============================================================

type DriverPerformanceScore struct {
	ID              uint      `gorm:"primaryKey" json:"id"`
	DriverID        uint      `gorm:"not null" json:"driver_id"`
	Driver          *Driver   `gorm:"foreignKey:DriverID" json:"driver,omitempty"`
	VehicleID       *uint     `json:"vehicle_id"`
	PeriodStart     time.Time `gorm:"not null" json:"period_start"`
	PeriodEnd       time.Time `gorm:"not null" json:"period_end"`
	PeriodType      string    `gorm:"type:enum('daily','weekly','monthly');default:'monthly'" json:"period_type"`
	TotalTrips      int       `gorm:"default:0" json:"total_trips"`
	TotalDistanceM  int64     `gorm:"default:0" json:"total_distance_m"`
	TotalDurationS  int64     `gorm:"default:0" json:"total_duration_s"`
	OverspeedCount  int       `gorm:"default:0" json:"overspeed_count"`
	HarshBrakeCount int       `gorm:"default:0" json:"harsh_brake_count"`
	HarshAccelCount int       `gorm:"default:0" json:"harsh_accel_count"`
	IdleTimeS       int       `gorm:"default:0" json:"idle_time_s"`
	FuelConsumedL   float64   `gorm:"type:decimal(10,2)" json:"fuel_consumed_l"`
	SafetyScore     float64   `gorm:"type:decimal(5,2);default:100" json:"safety_score"`
	EfficiencyScore float64   `gorm:"type:decimal(5,2);default:100" json:"efficiency_score"`
	OverallScore    float64   `gorm:"type:decimal(5,2);default:100" json:"overall_score"`
	Rank            int       `json:"rank"`
	CreatedAt       time.Time `json:"created_at"`
}

func (DriverPerformanceScore) TableName() string { return "driver_performance_scores" }

// ============================================================
// REPORT HISTORY
// ============================================================

type ReportHistory struct {
	ID          uint      `gorm:"primaryKey" json:"id"`
	UserID      uint      `gorm:"not null;index" json:"user_id"`
	ReportType  string    `gorm:"size:100;not null" json:"report_type"`
	GeneratedAt time.Time `gorm:"not null" json:"generated_at"`
	Parameters  JSON      `gorm:"type:json" json:"parameters"`
	RowCount    int       `gorm:"default:0" json:"row_count"`
}

func (ReportHistory) TableName() string { return "report_history" }

// ============================================================
// SAVED REPORTS
// ============================================================

type SavedReport struct {
	ID             uint       `gorm:"primaryKey" json:"id"`
	UserID         uint       `gorm:"not null" json:"user_id"`
	Name           string     `gorm:"size:200;not null" json:"name"`
	ReportType     string     `gorm:"size:50;not null" json:"report_type"`
	Parameters     JSON       `gorm:"type:json" json:"parameters"`
	ScheduleCron   string     `gorm:"size:100" json:"schedule_cron"`
	DeliveryEmails JSON       `gorm:"type:json" json:"delivery_emails"`
	LastRunAt      *time.Time `json:"last_run_at"`
	IsActive       bool       `gorm:"default:true" json:"is_active"`
	CreatedAt      time.Time  `json:"created_at"`
	UpdatedAt      time.Time  `json:"updated_at"`
}

func (SavedReport) TableName() string { return "saved_reports" }

// ============================================================
// REQUEST/RESPONSE TYPES
// ============================================================

type LoginRequest struct {
	Email    string `json:"email" binding:"required,email"`
	Password string `json:"password" binding:"required,min=6"`
}

type RegisterUserRequest struct {
	Email     string `json:"email" binding:"required,email"`
	Password  string `json:"password" binding:"required,min=8"`
	FirstName string `json:"first_name" binding:"required"`
	LastName  string `json:"last_name" binding:"required"`
	Phone     string `json:"phone"`
	RoleID    *uint  `json:"role_id"`
	Country   string `json:"country"`
	Timezone  string `json:"timezone"`
}

type AuthResponse struct {
	Token        string `json:"token"`
	RefreshToken string `json:"refresh_token"`
	ExpiresIn    int    `json:"expires_in"`
	User         *User  `json:"user"`
}

type PaginatedResponse struct {
	Data       interface{} `json:"data"`
	Total      int64       `json:"total"`
	Page       int         `json:"page"`
	PageSize   int         `json:"page_size"`
	TotalPages int         `json:"total_pages"`
}

type APIResponse struct {
	Success bool        `json:"success"`
	Message string      `json:"message,omitempty"`
	Data    interface{} `json:"data,omitempty"`
	Error   string      `json:"error,omitempty"`
}

func SuccessResponse(data interface{}) APIResponse {
	return APIResponse{Success: true, Data: data}
}

func ErrorResponse(msg string) APIResponse {
	return APIResponse{Success: false, Error: msg}
}

func MessageResponse(msg string) APIResponse {
	return APIResponse{Success: true, Message: msg}
}

// ============================================================
// DASHBOARD STATS
// ============================================================

type DashboardStats struct {
	TotalVehicles   int64   `json:"total_vehicles"`
	ActiveVehicles  int64   `json:"active_vehicles"`
	TotalDrivers    int64   `json:"total_drivers"`
	ActiveDrivers   int64   `json:"active_drivers"`
	TotalTripsToday int64   `json:"total_trips_today"`
	DistanceTodayKm float64 `json:"distance_today_km"`
	AlertsUnread    int64   `json:"alerts_unread"`
	VehiclesOnline  int64   `json:"vehicles_online"`
	VehiclesIdle    int64   `json:"vehicles_idle"`
	VehiclesStopped int64   `json:"vehicles_stopped"`
	FuelCostMonth   float64 `json:"fuel_cost_month"`
	MaintenanceDue  int64   `json:"maintenance_due"`
}
