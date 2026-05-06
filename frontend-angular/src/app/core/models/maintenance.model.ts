export type MaintenanceStatus = 'pending' | 'in_progress' | 'completed' | 'cancelled';

export interface MaintenanceRecord {
  id: number;
  vehicle_id: number;
  type_id?: number;
  title: string;
  description?: string;
  status: MaintenanceStatus;
  cost?: number;
  odometer?: number;
  performed_at?: string;
  next_due_date?: string;
  vendor_id?: number;
  notes?: string;
  vehicle?: { id: number; name: string; plate_number: string };
  type?: { id: number; name: string };
  vendor?: { id: number; name: string };
  created_at?: string;
}

export interface MaintenanceRecordCreate {
  vehicle_id: number;
  title: string;
  description?: string;
  status?: MaintenanceStatus;
  type_id?: number;
  cost?: number;
  odometer?: number;
  performed_at?: string;
  next_due_date?: string;
  vendor_id?: number;
  notes?: string;
}

export interface MaintenanceSchedule {
  id: number;
  vehicle_id: number;
  type_id?: number;
  title: string;
  interval_days?: number;
  interval_km?: number;
  last_performed?: string;
  next_due?: string;
  is_active?: boolean;
  vehicle?: { id: number; name: string; plate_number: string };
}

export interface MaintenanceType {
  id: number;
  name: string;
  description?: string;
}
