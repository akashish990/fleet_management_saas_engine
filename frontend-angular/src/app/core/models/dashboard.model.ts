export interface DashboardStats {
  total_vehicles: number;
  online_vehicles: number;
  vehicles_online?: number;
  vehicles_idle?: number;
  vehicles_stopped?: number;
  active_drivers: number;
  unread_alerts: number;
  alerts_unread?: number;
  total_vehicles_trend?: number;
  online_vehicles_trend?: number;
  active_drivers_trend?: number;
  unread_alerts_trend?: number;
}

export interface FleetStatus {
  running: number;
  idle: number;
  stopped: number;
  offline: number;
}

export interface DailyAnalytic {
  date: string;
  trips: number;
  distance: number;
  idle_time?: number;
  fuel_consumed?: number;
}

export interface DashboardAnalytics {
  daily_stats: DailyAnalytic[];
  fleet_status: FleetStatus;
  mini_stats?: {
    trips_today: number;
    distance_today: number;
    maintenance_due: number;
  };
}

export interface TelemetryData {
  vehicle_id: number;
  latitude: number;
  longitude: number;
  speed: number;
  heading?: number;
  ignition?: boolean;
  fuel_level?: number;
  timestamp: string;
  status?: 'running' | 'idle' | 'stopped' | 'offline';
  vehicle?: {
    id: number;
    name: string;
    plate_number: string;
    type?: string;
  };
}

export interface FleetVehicleStatus {
  id: number;
  name: string;
  registration_number: string;
  vehicle_type: string;
  status: string;
  latitude: number;
  longitude: number;
  angle_deg: number;
  speed_kmh: number;
  ignition: boolean;
  movement: boolean;
  gsm_signal: number;
  external_voltage_mv: number;
  battery_voltage_mv: number;
  odometer_m: number;
  satellites: number;
  address: string;
  last_seen: string;
  driver_name: string;
  distance_today_km?: number;
}
