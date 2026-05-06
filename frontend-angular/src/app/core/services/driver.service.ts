import { Injectable, inject } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '@env/environment';
import { Driver, DriverCreate, DriverUpdate, DriverPerformance } from '@core/models/driver.model';
import { PaginatedResponse, PaginationParams, DateRangeParams } from '@core/models/api-response.model';

@Injectable({ providedIn: 'root' })
export class DriverService {
  private readonly http = inject(HttpClient);
  private readonly base = `${environment.apiUrl}/drivers`;

  list(params?: PaginationParams): Observable<PaginatedResponse<Driver>> {
    const p = this.params(params);
    return this.http.get<PaginatedResponse<Driver>>(this.base, { params: p });
  }

  get(id: number): Observable<Driver> {
    return this.http.get<Driver>(`${this.base}/${id}`);
  }

  create(body: DriverCreate): Observable<Driver> {
    return this.http.post<Driver>(this.base, body);
  }

  update(id: number, body: DriverUpdate): Observable<Driver> {
    return this.http.put<Driver>(`${this.base}/${id}`, body);
  }

  delete(id: number): Observable<void> {
    return this.http.delete<void>(`${this.base}/${id}`);
  }

  assignVehicle(driverId: number, vehicleId: number | null): Observable<Driver> {
    return this.http.post<Driver>(`${this.base}/${driverId}/assign-vehicle`, { vehicle_id: vehicleId });
  }

  getPerformance(driverId: number, range: DateRangeParams): Observable<DriverPerformance> {
    const p = this.params(range);
    return this.http.get<DriverPerformance>(`${this.base}/${driverId}/performance`, { params: p });
  }

  identify(ibuttonKey: string): Observable<Driver> {
    return this.http.post<Driver>(`${this.base}/identify`, { ibutton_key: ibuttonKey });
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
