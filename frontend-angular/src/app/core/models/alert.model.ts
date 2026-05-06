export type AlertSeverity = 'info' | 'warning' | 'critical' | 'low' | 'medium' | 'high';
export type AlertType =
  'overspeed' | 'ignition_on' | 'ignition_off' | 'geofence_enter' | 'geofence_exit' |
  'idle' | 'harsh_brake' | 'harsh_accel' | 'low_battery' | 'maintenance_due' |
  'no_gps' | 'sos' | string;

export interface AlertNotification {
  id: number;
  alert_rule_id?: number;
  vehicle_id?: number;
  driver_id?: number;
  alert_type: AlertType;
  type?: AlertType;
  severity: AlertSeverity;
  title: string;
  message: string;
  value?: number;
  unit?: string;
  is_read: boolean;
  acknowledged_at?: string;
  triggered_at: string;
  created_at: string;
  vehicle?: { id: number; name: string; plate_number?: string; registration_number?: string };
  driver?: { id: number; first_name: string; last_name: string };
}

export interface AlertRule {
  id: number;
  name: string;
  alert_type: AlertType;
  threshold_value?: number;
  threshold_unit?: string;
  is_active: boolean;
  vehicle_ids?: number[];
  notify_email?: boolean;
  notify_sms?: boolean;
  notify_push?: boolean;
  cooldown_minutes?: number;
  created_at?: string;
}

export interface AlertRuleCreate {
  name: string;
  alert_type: AlertType;
  threshold_value?: number;
  threshold_unit?: string;
  vehicle_ids?: number[];
  is_active?: boolean;
  notify_email?: boolean;
  notify_sms?: boolean;
  notify_push?: boolean;
  cooldown_minutes?: number;
}

export interface UnreadCount {
  count: number;
}
