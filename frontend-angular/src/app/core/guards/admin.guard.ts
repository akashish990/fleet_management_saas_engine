import { inject } from '@angular/core';
import { CanActivateFn, Router } from '@angular/router';
import { Store } from '@ngrx/store';
import { map, take, combineLatest } from 'rxjs';
import { selectIsAuthenticated, selectCurrentUser } from '@core/store/auth/auth.selectors';

export const adminGuard: CanActivateFn = () => {
  const store = inject(Store);
  const router = inject(Router);

  return combineLatest([
    store.select(selectIsAuthenticated),
    store.select(selectCurrentUser)
  ]).pipe(
    take(1),
    map(([isAuthenticated, user]) => {
      if (isAuthenticated && user?.is_admin) return true;
      return router.createUrlTree(['/dashboard']);
    })
  );
};
