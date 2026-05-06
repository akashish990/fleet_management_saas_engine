import { ApplicationConfig, provideZoneChangeDetection, isDevMode } from '@angular/core';
import { provideRouter, withComponentInputBinding, withViewTransitions } from '@angular/router';
import { provideHttpClient, withInterceptors } from '@angular/common/http';
import { provideAnimationsAsync } from '@angular/platform-browser/animations/async';
import { provideStore } from '@ngrx/store';
import { provideEffects } from '@ngrx/effects';
import { provideStoreDevtools } from '@ngrx/store-devtools';
import { en_US, provideNzI18n } from 'ng-zorro-antd/i18n';
import { provideNzIcons } from 'ng-zorro-antd/icon';
import { registerLocaleData } from '@angular/common';
import en from '@angular/common/locales/en';
import { provideEchartsCore } from 'ngx-echarts';
import * as echarts from 'echarts';
import { NZ_ICONS } from './shared/constants/nz-icons.constant';
import { APP_ROUTES } from './app.routes';
import { authInterceptor } from '@core/interceptors/auth.interceptor';
import { responseInterceptor } from '@core/interceptors/response.interceptor';
import { authReducer } from '@core/store/auth/auth.reducer';
import { AuthEffects } from '@core/store/auth/auth.effects';
import { AUTH_STATE_KEY } from '@core/store/auth/auth.state';

registerLocaleData(en);

export const appConfig: ApplicationConfig = {
  providers: [
    provideZoneChangeDetection({ eventCoalescing: true }),
    provideRouter(APP_ROUTES, withComponentInputBinding(), withViewTransitions()),
    provideHttpClient(withInterceptors([authInterceptor, responseInterceptor])),
    provideAnimationsAsync(),
    provideNzI18n(en_US),
    provideNzIcons(NZ_ICONS),
    provideStore({ [AUTH_STATE_KEY]: authReducer }),
    provideEffects([AuthEffects]),
    provideStoreDevtools({ maxAge: 25, logOnly: !isDevMode() }),
    provideEchartsCore({ echarts }),
  ]
};
