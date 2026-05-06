export type TripStatus = 'active' | 'ongoing' | 'completed' | 'cancelled';

export interface Trip {
  id: number;
  uuid: string;
  vehicle_id: number;
  driver_id?: number | null;
  status: TripStatus;
  start_time?: string;
  end_time?: string;
  start_timestamp?: string;
  end_timestamp?: string;
  start_location?: string;
  end_location?: string;
  start_lat?: number;
  start_lng?: number;
  end_lat?: number;
  end_lng?: number;
  distance?: number;
  distance_m?: number;
  duration?: number;
  duration_seconds?: number;
  avg_speed?: number;
  avg_speed_kmh?: number;
  max_speed?: number;
  max_speed_kmh?: number;
  overspeed_count?: number;
  harsh_brake_count?: number;
  idle_time_seconds?: number;
  fuel_consumed?: number;
  vehicle?: { id: number; name: string; plate_number?: string; registration_number?: string };
  driver?: { id: number; first_name: string; last_name: string };
  created_at?: string;
}

export interface TripSummary {
  total_trips: number;
  total_distance?: number;
  total_distance_km?: number;
  total_duration: number;
  avg_speed?: number;
  avg_speed_kmh?: number;
  max_speed_kmh?: number;
  fuel_consumed?: number;
}

export interface RoutePoint {
  latitude: number;
  longitude: number;
  speed: number;
  speed_kmh?: number;
  timestamp: string;
  heading?: number;
  angle_deg?: number;
  event_type?: string;
}
