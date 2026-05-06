import { Injectable, inject } from '@angular/core';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Observable } from 'rxjs';
import { environment } from '@env/environment';
import { User, UserCreate } from '@core/models/user.model';
import { PaginatedResponse, PaginationParams } from '@core/models/api-response.model';

export interface Device {
  id: number;
  imei: string;
  serial_number?: string;
  model?: string;
  firmware?: string;
  is_active?: boolean;
  vehicle_id?: number | null;
  vehicle?: { id: number; name: string; plate_number: string };
  created_at?: string;
}

export interface RolePermission {
  id: number;
  name: string;
  display_name: string;
  permissions?: Record<string, boolean>;
  user_count?: number;
}

@Injectable({ providedIn: 'root' })
export class AdminService {
  private readonly http = inject(HttpClient);
  private readonly base = `${environment.apiUrl}/admin`;

  // Users
  listUsers(params?: PaginationParams): Observable<PaginatedResponse<User>> {
    const p = new HttpParams({ fromObject: { ...(params || {}) } as Record<string, string> });
    return this.http.get<PaginatedResponse<User>>(`${this.base}/users`, { params: p });
  }

  getUser(id: number): Observable<User> {
    return this.http.get<User>(`${this.base}/users/${id}`);
  }

  createUser(body: UserCreate): Observable<User> {
    return this.http.post<User>(`${this.base}/users`, body);
  }

  updateUser(id: number, body: Partial<UserCreate>): Observable<User> {
    return this.http.put<User>(`${this.base}/users/${id}`, body);
  }

  deleteUser(id: number): Observable<void> {
    return this.http.delete<void>(`${this.base}/users/${id}`);
  }

  resetPassword(id: number, newPassword: string): Observable<void> {
    return this.http.put<void>(`${this.base}/users/${id}/reset-password`, { new_password: newPassword });
  }

  toggleUserStatus(id: number): Observable<User> {
    return this.http.put<User>(`${this.base}/users/${id}/toggle-status`, {});
  }

  // Roles
  listRoles(): Observable<RolePermission[]> {
    return this.http.get<RolePermission[]>(`${this.base}/roles`);
  }

  createRole(body: Partial<RolePermission>): Observable<RolePermission> {
    return this.http.post<RolePermission>(`${this.base}/roles`, body);
  }

  updateRole(id: number, body: Partial<RolePermission>): Observable<RolePermission> {
    return this.http.put<RolePermission>(`${this.base}/roles/${id}`, body);
  }

  // Devices
  listDevices(params?: PaginationParams): Observable<PaginatedResponse<Device>> {
    const p = new HttpParams({ fromObject: { ...(params || {}) } as Record<string, string> });
    return this.http.get<PaginatedResponse<Device>>(`${this.base}/devices`, { params: p });
  }

  createDevice(body: Partial<Device>): Observable<Device> {
    return this.http.post<Device>(`${this.base}/devices`, body);
  }

  updateDevice(id: number, body: Partial<Device>): Observable<Device> {
    return this.http.put<Device>(`${this.base}/devices/${id}`, body);
  }
}
