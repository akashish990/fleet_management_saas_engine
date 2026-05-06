import { Injectable, inject } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '@env/environment';
import { Geofence, GeofenceCreate, GeofenceEvent } from '@core/models/geofence.model';
import { PaginationParams, DateRangeParams } from '@core/models/api-response.model';

@Injectable({ providedIn: 'root' })
export class GeofenceService {
  private readonly http = inject(HttpClient);
  private readonly base = `${environment.apiUrl}/geofences`;

  list(params?: PaginationParams): Observable<Geofence[]> {
    const p = new HttpParams({ fromObject: { ...(params || {}) } as Record<string, string> });
    return this.http.get<Geofence[]>(this.base, { params: p });
  }

  get(id: number): Observable<Geofence> {
    return this.http.get<Geofence>(`${this.base}/${id}`);
  }

  create(body: GeofenceCreate): Observable<Geofence> {
    return this.http.post<Geofence>(this.base, body);
  }

  update(id: number, body: Partial<GeofenceCreate>): Observable<Geofence> {
    return this.http.put<Geofence>(`${this.base}/${id}`, body);
  }

  delete(id: number): Observable<void> {
    return this.http.delete<void>(`${this.base}/${id}`);
  }

  assignVehicle(id: number, vehicleId: number): Observable<void> {
    return this.http.post<void>(`${this.base}/${id}/assign-vehicle`, { vehicle_id: vehicleId });
  }

  unassignVehicle(id: number, vehicleId: number): Observable<void> {
    return this.http.delete<void>(`${this.base}/${id}/unassign-vehicle/${vehicleId}`);
  }

  getEvents(id: number, params?: DateRangeParams): Observable<GeofenceEvent[]> {
    const p = new HttpParams({ fromObject: { ...(params || {}) } as Record<string, string> });
    return this.http.get<GeofenceEvent[]>(`${this.base}/${id}/events`, { params: p });
  }
}
