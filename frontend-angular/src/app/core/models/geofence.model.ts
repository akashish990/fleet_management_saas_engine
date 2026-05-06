export type GeofenceType = 'polygon' | 'circle';
export type GeofenceEventType = 'enter' | 'exit';

export interface GeofenceCoordinate {
  lat: number;
  lng: number;
}

export interface Geofence {
  id: number;
  name: string;
  type: GeofenceType;
  coordinates: GeofenceCoordinate[];
  radius?: number;
  center_lat?: number;
  center_lng?: number;
  is_active?: boolean;
  vehicle_ids?: number[];
  created_at?: string;
}

export interface GeofenceCreate {
  name: string;
  type: GeofenceType;
  coordinates: GeofenceCoordinate[];
  radius?: number;
  center_lat?: number;
  center_lng?: number;
}

export interface GeofenceEvent {
  id: number;
  geofence_id: number;
  vehicle_id: number;
  event_type: GeofenceEventType;
  timestamp: string;
  vehicle?: { id: number; name: string; plate_number: string };
  geofence?: { id: number; name: string };
}
