import { Injectable, inject } from '@angular/core';
import { HttpClient } from '@angular/common/http';
import { Router } from '@angular/router';
import { Store } from '@ngrx/store';
import { Observable, tap } from 'rxjs';
import { environment } from '@env/environment';
import { AuthResponse, LoginRequest, User, UserUpdate, ChangePasswordRequest } from '@core/models/user.model';
import { TokenService } from './token.service';
import * as AuthActions from '@core/store/auth/auth.actions';

@Injectable({ providedIn: 'root' })
export class AuthService {
  private readonly http = inject(HttpClient);
  private readonly tokenService = inject(TokenService);
  private readonly router = inject(Router);
  private readonly store = inject(Store);
  private readonly base = environment.apiUrl;

  login(body: LoginRequest): Observable<AuthResponse> {
    return this.http.post<AuthResponse>(`${this.base}/auth/login`, body).pipe(
      tap(res => this.tokenService.setTokens(res.token, res.refresh_token))
    );
  }

  me(): Observable<User> {
    return this.http.get<User>(`${this.base}/auth/me`);
  }

  updateProfile(body: UserUpdate): Observable<User> {
    return this.http.put<User>(`${this.base}/auth/profile`, body);
  }

  changePassword(body: ChangePasswordRequest): Observable<void> {
    return this.http.put<void>(`${this.base}/auth/change-password`, body);
  }

  refreshToken(): Observable<AuthResponse> {
    const refreshToken = this.tokenService.getRefreshToken();
    return this.http.post<AuthResponse>(`${this.base}/auth/refresh`, { refresh_token: refreshToken }).pipe(
      tap(res => this.tokenService.setTokens(res.token, res.refresh_token))
    );
  }

  logout(): void {
    this.tokenService.clearTokens();
    this.store.dispatch(AuthActions.logout());
    this.router.navigate(['/login']);
  }
}
