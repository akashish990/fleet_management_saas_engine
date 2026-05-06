import { Injectable, inject } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '@env/environment';
import { ReportParams, ReportData, ScorecardData } from '@core/models/report.model';
import { DriverPerformance } from '@core/models/driver.model';

@Injectable({ providedIn: 'root' })
export class ReportService {
  private readonly http = inject(HttpClient);
  private readonly base = `${environment.apiUrl}/reports`;

  getReport(params: ReportParams): Observable<ReportData> {
    const p = this.params(params);
    return this.http.get<ReportData>(this.base, { params: p });
  }

  getAdvancedReport(reportType: string, params?: Partial<ReportParams>): Observable<unknown> {
    return this.http.get<unknown>(`${this.base}/${reportType}`, { params: this.params(params) });
  }

  getHistory(): Observable<Record<string, { generated_at: string; row_count: number }>> {
    return this.http.get<Record<string, { generated_at: string; row_count: number }>>(`${this.base}/history`);
  }

  recordHistory(body: { report_type: string; row_count: number; parameters?: Record<string, unknown> }): Observable<unknown> {
    return this.http.post<unknown>(`${this.base}/history`, body);
  }

  getScorecard(params: { date_from: string; date_to: string; driver_id?: number }): Observable<ScorecardData[]> {
    const p = this.params(params);
    return this.http.get<ScorecardData[]>(`${this.base}/scorecard`, { params: p });
  }

  getDriverPerformance(): Observable<DriverPerformance[]> {
    return this.http.get<DriverPerformance[]>(`${this.base}/driver-performance`);
  }

  exportReport(params: ReportParams): Observable<Blob> {
    const p = this.params({ ...params, format: 'csv' });
    return this.http.get(`${this.base}/export`, { params: p, responseType: 'blob' });
  }

  private params(source?: object): HttpParams {
    let p = new HttpParams();
    Object.entries(source ?? {}).forEach(([key, value]) => {
      if (value !== undefined && value !== null && value !== '') p = p.set(key, String(value));
    });
    return p;
  }
}
