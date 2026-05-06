import { createActionGroup, emptyProps, props } from '@ngrx/store';
import { User, LoginRequest } from '@core/models/user.model';

export const AuthActions = createActionGroup({
  source: 'Auth',
  events: {
    'Login': props<{ credentials: LoginRequest }>(),
    'Login Success': props<{ user: User; token: string; refreshToken: string }>(),
    'Login Failure': props<{ error: string }>(),
    'Logout': emptyProps(),
    'Update User': props<{ user: Partial<User> }>(),
    'Restore Session': props<{ user: User; token: string; refreshToken: string }>(),
  }
});

export const {
  login,
  loginSuccess,
  loginFailure,
  logout,
  updateUser,
  restoreSession,
} = AuthActions;
