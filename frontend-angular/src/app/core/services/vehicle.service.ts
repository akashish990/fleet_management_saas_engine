import { Injectable, inject } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '@env/environment';
import {
  Vehicle, VehicleCreate, VehicleUpdate,
  VehicleGroup, VehicleGroupCreate,
  VehicleStats, VehicleHistoryEntry
} from '@core/models/vehicle.model';
import { PaginatedResponse, PaginationParams, DateRangeParams } from '@core/models/api-response.model';

@Injectable({ providedIn: 'root' })
export class VehicleService {
  private readonly http = inject(HttpClient);
  private readonly base = `${environment.apiUrl}/vehicles`;
  private readonly groupBase = `${environment.apiUrl}/vehicle-groups`;

  list(params?: PaginationParams): Observable<PaginatedResponse<Vehicle>> {
    const p = this.params(params);
    return this.http.get<PaginatedResponse<Vehicle>>(this.base, { params: p });
  }

  get(id: number): Observable<Vehicle> {
    return this.http.get<Vehicle>(`${this.base}/${id}`);
  }

  create(body: VehicleCreate): Observable<Vehicle> {
    return this.http.post<Vehicle>(this.base, body);
  }

  update(id: number, body: VehicleUpdate): Observable<Vehicle> {
    return this.http.put<Vehicle>(`${this.base}/${id}`, body);
  }

  delete(id: number): Observable<void> {
    return this.http.delete<void>(`${this.base}/${id}`);
  }

  getStats(id: number, range?: DateRangeParams): Observable<VehicleStats> {
    const p = this.params(range);
    return this.http.get<VehicleStats>(`${this.base}/${id}/stats`, { params: p });
  }

  getHistory(id: number, range: { from?: string; to?: string; limit?: number }): Observable<any> {
    const p = this.params(range);
    return this.http.get<any>(`${this.base}/${id}/history`, { params: p });
  }

  assignDevice(vehicleId: number, deviceId: number | null): Observable<Vehicle> {
    return this.http.put<Vehicle>(`${this.base}/${vehicleId}/device`, { device_id: deviceId });
  }

  // Groups
  listGroups(params?: PaginationParams): Observable<PaginatedResponse<VehicleGroup>> {
    const p = this.params(params);
    return this.http.get<PaginatedResponse<VehicleGroup>>(this.groupBase, { params: p });
  }

  getGroup(id: number): Observable<VehicleGroup> {
    return this.http.get<VehicleGroup>(`${this.groupBase}/${id}`);
  }

  createGroup(body: VehicleGroupCreate): Observable<VehicleGroup> {
    return this.http.post<VehicleGroup>(this.groupBase, body);
  }

  updateGroup(id: number, body: VehicleGroupCreate): Observable<VehicleGroup> {
    return this.http.put<VehicleGroup>(`${this.groupBase}/${id}`, body);
  }

  deleteGroup(id: number): Observable<void> {
    return this.http.delete<void>(`${this.groupBase}/${id}`);
  }

  private params(source?: object): HttpParams {
    let params = new HttpParams();
    Object.entries(source || {}).forEach(([key, value]) => {
      if (value !== undefined && value !== null && value !== '') {
        params = params.set(key, String(value));
      }
    });
    return params;
  }
}
