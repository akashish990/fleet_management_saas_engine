export type VehicleStatus = 'active' | 'inactive' | 'maintenance' | 'decommissioned' | 'running' | 'idle' | 'stopped' | 'offline';

export interface VehicleLastPosition {
  vehicle_id: number;
  imei: string;
  latitude: number;
  longitude: number;
  altitude_m: number;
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
  timestamp: string;
}

export interface Vehicle {
  id: number;
  uuid: string;
  name: string;
  registration_number?: string;
  plate_number?: string;
  vehicle_type?: string;
  type?: string;
  make?: string;
  model?: string;
  year?: number;
  color?: string;
  vin?: string;
  fuel_type?: string;
  capacity?: number;
  status?: VehicleStatus;
  device_id?: number | null;
  driver_id?: number | null;
  group_id?: number | null;
  group?: VehicleGroup;
  device?: { id: number; imei: string; serial_number?: string };
  driver?: { id: number; first_name: string; last_name: string };
  last_position?: VehicleLastPosition;
  driver_name?: string;
  assigned_driver_id?: number;
  distance_today_km?: number;
  odometer_m?: number;
  insurance_number?: string;
  insurance_expiry?: string;
  registration_expiry?: string;
  purchase_date?: string;
  notes?: string;
  created_at?: string;
  updated_at?: string;
}

export interface VehicleCreate {
  name: string;
  registration_number?: string;
  plate_number?: string;
  vehicle_type?: string;
  type?: string;
  make?: string;
  model?: string;
  year?: number;
  color?: string;
  vin?: string;
  fuel_type?: string;
  capacity?: number;
  group_id?: number | null;
  status?: string;
  odometer_m?: number;
  insurance_number?: string;
  insurance_expiry?: string | null;
  registration_expiry?: string | null;
  purchase_date?: string | null;
  notes?: string;
}

export interface VehicleUpdate extends Partial<VehicleCreate> {}

export interface VehicleGroup {
  id: number;
  name: string;
  description?: string;
  vehicle_count?: number;
  vehicles?: Vehicle[];
  is_system?: boolean;
  created_at?: string;
}

export interface VehicleGroupCreate {
  name: string;
  description?: string;
  vehicle_ids?: number[];
}

export interface VehicleStats {
  total_distance?: number;
  total_trips?: number;
  avg_speed?: number;
  fuel_consumed?: number;
  idle_time?: number;
  uptime_percentage?: number;
}

export interface VehicleHistoryEntry {
  id: number;
  latitude: number;
  longitude: number;
  speed: number;
  heading?: number;
  timestamp: string;
  ignition?: boolean;
  fuel_level?: number;
}
