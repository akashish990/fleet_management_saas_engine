export interface Document {
  id: number;
  vehicle_id?: number;
  driver_id?: number;
  title: string;
  type?: string;
  file_url: string;
  expiry_date?: string;
  notes?: string;
  vehicle?: { id: number; name: string; plate_number: string };
  driver?: { id: number; first_name: string; last_name: string };
  created_at?: string;
}

export interface DocumentCreate {
  vehicle_id?: number;
  driver_id?: number;
  title: string;
  type?: string;
  file_url: string;
  expiry_date?: string;
  notes?: string;
}
