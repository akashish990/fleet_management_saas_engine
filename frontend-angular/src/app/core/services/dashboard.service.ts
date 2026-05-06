import { Injectable, inject } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '@env/environment';
import { DashboardStats, DashboardAnalytics, TelemetryData, FleetVehicleStatus } from '@core/models/dashboard.model';
import { DateRangeParams } from '@core/models/api-response.model';

@Injectable({ providedIn: 'root' })
export class DashboardService {
  private readonly http = inject(HttpClient);
  private readonly base = `${environment.apiUrl}`;

  getStats(range?: DateRangeParams & { period?: string; filter_user_id?: string | number }): Observable<DashboardStats> {
    return this.http.get<DashboardStats>(`${this.base}/dashboard/stats`, { params: this.params(range) });
  }

  getAnalytics(range?: DateRangeParams & { period?: string; filter_user_id?: string | number }): Observable<DashboardAnalytics> {
    return this.http.get<DashboardAnalytics>(`${this.base}/dashboard/analytics`, { params: this.params(range) });
  }

  getLatestTelemetry(): Observable<TelemetryData[]> {
    return this.http.get<TelemetryData[]>(`${this.base}/telemetry/latest`);
  }

  getAllLatestTelemetry(): Observable<TelemetryData[]> {
    return this.http.get<TelemetryData[]>(`${this.base}/telemetry/all-latest`);
  }

  getFleetStatus(params?: { filter_user_id?: string | number; status?: string; search?: string }): Observable<FleetVehicleStatus[]> {
    return this.http.get<FleetVehicleStatus[]>(`${this.base}/dashboard/fleet-status`, { params: this.params(params) });
  }

  getExpenseSummary(range?: DateRangeParams & { period?: string; filter_user_id?: string | number }): Observable<unknown> {
    return this.http.get<unknown>(`${this.base}/expenses/summary`, { params: this.params(range) });
  }

  getMaintenanceUpcoming(params?: { days?: number; filter_user_id?: string | number }): Observable<unknown> {
    return this.http.get<unknown>(`${this.base}/maintenance/upcoming`, { params: this.params(params) });
  }

  private params(source?: object): HttpParams {
    let params = new HttpParams();
    Object.entries(source || {}).forEach(([key, value]) => {
      if (value !== undefined && value !== null && value !== '') params = params.set(key, String(value));
    });
    return params;
  }
}
