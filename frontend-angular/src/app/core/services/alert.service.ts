import { Injectable, inject } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '@env/environment';
import {
  AlertNotification, AlertRule, AlertRuleCreate, UnreadCount
} from '@core/models/alert.model';
import { PaginatedResponse, PaginationParams } from '@core/models/api-response.model';

@Injectable({ providedIn: 'root' })
export class AlertService {
  private readonly http = inject(HttpClient);
  private readonly base = `${environment.apiUrl}/alerts`;

  listNotifications(params?: PaginationParams & { page_size?: number; severity?: string; is_read?: string; type?: string }): Observable<PaginatedResponse<AlertNotification>> {
    const p = this.params(params);
    return this.http.get<PaginatedResponse<AlertNotification>>(`${this.base}/notifications`, { params: p });
  }

  markRead(id: number): Observable<void> {
    return this.http.put<void>(`${this.base}/notifications/${id}/read`, {});
  }

  markAllRead(): Observable<void> {
    return this.http.put<void>(`${this.base}/notifications/read-all`, {});
  }

  acknowledge(id: number): Observable<void> {
    return this.http.put<void>(`${this.base}/notifications/${id}/acknowledge`, {});
  }

  getUnreadCount(): Observable<UnreadCount> {
    return this.http.get<UnreadCount>(`${this.base}/unread-count`);
  }

  listRules(params?: PaginationParams): Observable<AlertRule[]> {
    const p = this.params(params);
    return this.http.get<AlertRule[]>(`${this.base}/rules`, { params: p });
  }

  createRule(body: AlertRuleCreate): Observable<AlertRule> {
    return this.http.post<AlertRule>(`${this.base}/rules`, body);
  }

  updateRule(id: number, body: Partial<AlertRuleCreate>): Observable<AlertRule> {
    return this.http.put<AlertRule>(`${this.base}/rules/${id}`, body);
  }

  deleteRule(id: number): Observable<void> {
    return this.http.delete<void>(`${this.base}/rules/${id}`);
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
