import { Injectable, inject } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '@env/environment';
import { DateRangeParams } from '@core/models/api-response.model';

export interface AIInsight {
  id: number;
  type: string;
  title: string;
  description: string;
  severity?: string;
  vehicle_id?: number;
  driver_id?: number;
  is_dismissed?: boolean;
  created_at?: string;
  vehicle?: { id: number; name: string };
  driver?: { id: number; first_name: string; last_name: string };
}

@Injectable({ providedIn: 'root' })
export class AiService {
  private readonly http = inject(HttpClient);
  private readonly base = `${environment.apiUrl}`;

  getInsights(): Observable<AIInsight[]> {
    return this.http.get<AIInsight[]>(`${this.base}/ai/insights`);
  }

  generateInsights(): Observable<AIInsight[]> {
    return this.http.post<AIInsight[]>(`${this.base}/ai/insights/generate`, {});
  }

  dismissInsight(id: number): Observable<void> {
    return this.http.put<void>(`${this.base}/ai/insights/${id}/dismiss`, {});
  }

  getDriverIntelligence(params: DateRangeParams & { driver_id?: number; vehicle_id?: number }): Observable<unknown> {
    const p = new HttpParams({ fromObject: params as unknown as Record<string, string> });
    return this.http.get(`${this.base}/ai/driver-intelligence`, { params: p });
  }

  getRiskAnomalies(params: DateRangeParams & { vehicle_id?: number; severity?: string; type?: string }): Observable<unknown> {
    const p = new HttpParams({ fromObject: params as unknown as Record<string, string> });
    return this.http.get(`${this.base}/ai/risk-anomalies`, { params: p });
  }

  getFuelEfficiency(params: DateRangeParams & { vehicle_id?: number }): Observable<unknown> {
    const p = new HttpParams({ fromObject: params as unknown as Record<string, string> });
    return this.http.get(`${this.base}/ai/fuel-efficiency`, { params: p });
  }

  getFleetUtilization(params: DateRangeParams & { vehicle_id?: number }): Observable<unknown> {
    const p = new HttpParams({ fromObject: params as unknown as Record<string, string> });
    return this.http.get(`${this.base}/ai/fleet-utilization`, { params: p });
  }

  getSmartInsights(params: DateRangeParams & { vehicle_id?: number; priority?: string; category?: string }): Observable<unknown> {
    const p = new HttpParams({ fromObject: params as unknown as Record<string, string> });
    return this.http.get(`${this.base}/ai/smart-insights`, { params: p });
  }
}
