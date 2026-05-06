import { Component, OnInit, inject } from '@angular/core';
import { RouterOutlet } from '@angular/router';
import { Store } from '@ngrx/store';
import { TokenService } from '@core/services/token.service';
import { AuthService } from '@core/services/auth.service';
import * as AuthActions from '@core/store/auth/auth.actions';

@Component({
  selector: 'app-root',
  standalone: true,
  imports: [RouterOutlet],
  template: `<router-outlet />`
})
export class AppComponent implements OnInit {
  private readonly store = inject(Store);
  private readonly tokenService = inject(TokenService);
  private readonly authService = inject(AuthService);

  ngOnInit(): void {
    this.restoreSession();
  }

  private restoreSession(): void {
    if (!this.tokenService.hasToken()) return;
    this.authService.me().subscribe({
      next: user => {
        const token = this.tokenService.getToken() ?? '';
        const refreshToken = this.tokenService.getRefreshToken() ?? '';
        this.store.dispatch(AuthActions.restoreSession({ user, token, refreshToken }));
      },
      error: () => this.tokenService.clearTokens()
    });
  }
}
