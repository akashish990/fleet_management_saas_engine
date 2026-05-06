import { Injectable, inject } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '@env/environment';
import { Trip, TripSummary, RoutePoint } from '@core/models/trip.model';
import { PaginatedResponse, PaginationParams, DateRangeParams } from '@core/models/api-response.model';

@Injectable({ providedIn: 'root' })
export class TripService {
  private readonly http = inject(HttpClient);
  private readonly base = `${environment.apiUrl}/trips`;

  list(params?: PaginationParams & DateRangeParams & { vehicle_id?: number | string | null; driver_id?: number | string | null }): Observable<PaginatedResponse<Trip>> {
    const p = this.params(params);
    return this.http.get<PaginatedResponse<Trip>>(this.base, { params: p });
  }

  get(id: number): Observable<Trip> {
    return this.http.get<Trip>(`${this.base}/${id}`);
  }

  getRoute(id: number): Observable<RoutePoint[]> {
    return this.http.get<RoutePoint[]>(`${this.base}/${id}/route`);
  }

  getSummary(params?: DateRangeParams & { vehicle_id?: number; period?: string }): Observable<TripSummary> {
    const p = this.params(params);
    return this.http.get<TripSummary>(`${this.base}/summary`, { params: p });
  }

  delete(id: number): Observable<void> {
    return this.http.delete<void>(`${this.base}/${id}`);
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
