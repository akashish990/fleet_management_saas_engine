export type ReportType =
  | 'trips' | 'expenses' | 'maintenance' | 'driver-performance'
  | 'vehicle-utilization' | 'movement' | 'idling' | 'geofence'
  | 'fuel' | 'speeding' | 'harsh-events' | 'alerts'
  | 'distance' | 'driver-scorecard' | 'fleet-summary'
  | 'vehicle-summary' | 'vehicle-movement' | 'vehicle-movement-summary'
  | 'ignition-instances' | 'idling-instances' | 'idling-on-trips'
  | 'stoppage-instances' | 'alert-log' | 'document-detail'
  | 'driver-activity' | 'current-status' | 'daily-distance'
  | 'movement-by-geofence' | 'geofence-trip-count'
  | 'maintenance-completed' | 'trip-performance' | 'completed-trips'
  | 'ongoing-trips' | 'expense-report' | 'immobilization-log'
  | 'rotation-instances' | 'time-interval-distance'
  | 'speed-range-distance';

export interface ReportParams {
  report_type: ReportType;
  date_from: string;
  date_to: string;
  vehicle_id?: number | null;
  driver_id?: number | null;
  group_id?: number | null;
  user_id?: number | null;
  filter_user_id?: string | number | null;
  alert_type?: string | null;
  format?: 'json' | 'csv' | 'pdf';
}

export interface ReportData {
  headers?: string[];
  rows?: Record<string, unknown>[];
  summary?: Record<string, unknown>;
  chart_data?: unknown[];
  [key: string]: unknown;
}

export interface ScorecardData {
  driver_id: number;
  driver_name: string;
  total_trips: number;
  total_distance: number;
  avg_speed: number;
  harsh_braking: number;
  harsh_acceleration: number;
  overspeeding: number;
  score: number;
  grade: string;
  period_from: string;
  period_to: string;
}
