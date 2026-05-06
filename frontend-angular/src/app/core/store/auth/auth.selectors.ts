import { createFeatureSelector, createSelector } from '@ngrx/store';
import { AuthState, AUTH_STATE_KEY } from './auth.state';

const selectAuthState = createFeatureSelector<AuthState>(AUTH_STATE_KEY);

export const selectCurrentUser = createSelector(selectAuthState, s => s.user);
export const selectIsAuthenticated = createSelector(selectAuthState, s => s.isAuthenticated);
export const selectAuthLoading = createSelector(selectAuthState, s => s.loading);
export const selectAuthError = createSelector(selectAuthState, s => s.error);
export const selectToken = createSelector(selectAuthState, s => s.token);
export const selectIsAdmin = createSelector(selectAuthState, s => s.user?.is_admin ?? false);
export const selectUserFullName = createSelector(
  selectCurrentUser,
  user => user ? `${user.first_name} ${user.last_name}` : ''
);
