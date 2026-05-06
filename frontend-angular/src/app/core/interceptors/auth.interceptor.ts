import { HttpInterceptorFn, HttpRequest, HttpHandlerFn, HttpErrorResponse } from '@angular/common/http';
import { inject } from '@angular/core';
import { BehaviorSubject, catchError, filter, switchMap, take, throwError } from 'rxjs';
import { Router } from '@angular/router';
import { TokenService } from '@core/services/token.service';
import { AuthService } from '@core/services/auth.service';

let isRefreshing = false;
const refreshToken$ = new BehaviorSubject<string | null>(null);

export const authInterceptor: HttpInterceptorFn = (req: HttpRequest<unknown>, next: HttpHandlerFn) => {
  const tokenService = inject(TokenService);
  const authService  = inject(AuthService);
  const router       = inject(Router);

  const token = tokenService.getToken();
  const authReq = token ? req.clone({ setHeaders: { Authorization: `Bearer ${token}` } }) : req;

  return next(authReq).pipe(
    catchError((error: HttpErrorResponse) => {
      if (error.status !== 401 || req.url.includes('/auth/')) {
        return throwError(() => error);
      }

      if (isRefreshing) {
        // Queue this request until refresh completes
        return refreshToken$.pipe(
          filter(t => t !== null),
          take(1),
          switchMap(t => next(req.clone({ setHeaders: { Authorization: `Bearer ${t!}` } })))
        );
      }

      isRefreshing = true;
      refreshToken$.next(null);

      return authService.refreshToken().pipe(
        switchMap(res => {
          isRefreshing = false;
          refreshToken$.next(res.token);
          return next(req.clone({ setHeaders: { Authorization: `Bearer ${res.token}` } }));
        }),
        catchError(refreshErr => {
          isRefreshing = false;
          refreshToken$.next(null);
          tokenService.clearTokens();
          router.navigate(['/login']);
          return throwError(() => refreshErr);
        })
      );
    })
  );
};
