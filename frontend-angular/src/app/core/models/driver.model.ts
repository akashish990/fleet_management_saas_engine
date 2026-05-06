export type DriverStatus = 'active' | 'inactive' | 'on_leave' | 'terminated' | 'on_trip';

export interface Driver {
  id: number;
  uuid: string;
  first_name: string;
  last_name: string;
  email?: string;
  phone?: string;
  license_number?: string;
  license_expiry?: string;
  license_type?: string;
  employee_id?: string;
  ibutton_key?: string;
  ibutton_id?: string;
  address?: string;
  date_of_birth?: string;
  joining_date?: string;
  status?: DriverStatus;
  avatar_url?: string;
  vehicle_id?: number | null;
  current_vehicle_id?: number | null;
  vehicle?: { id: number; name: string; plate_number?: string; registration_number?: string };
  performance_score?: number;
  created_at?: string;
  updated_at?: string;
}

export interface DriverCreate {
  first_name: string;
  last_name: string;
  email?: string;
  phone?: string;
  license_number?: string;
  license_expiry?: string;
  license_type?: string;
  employee_id?: string;
  ibutton_key?: string;
  ibutton_id?: string;
  address?: string;
  status?: string;
}

export interface DriverUpdate extends Partial<DriverCreate> {}

export interface DriverPerformance {
  id?: number;
  driver?: Driver;
  driver_id: number;
  total_trips: number;
  total_distance?: number;
  total_distance_m?: number;
  avg_speed?: number;
  avg_speed_kmh?: number;
  harsh_braking?: number;
  harsh_acceleration?: number;
  harsh_brake_count?: number;
  overspeeding?: number;
  overspeed_count?: number;
  idle_time?: number;
  fuel_consumed?: number;
  score?: number;
  overall_score?: number;
  safety_score?: number;
  efficiency_score?: number;
  grade?: string;
  period_from?: string;
  period_to?: string;
}
