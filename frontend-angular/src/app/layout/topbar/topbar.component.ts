import { Component, Input, Output, EventEmitter, ChangeDetectionStrategy, inject, signal, OnInit, OnDestroy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { Router, RouterLink } from '@angular/router';
import { NzLayoutModule } from 'ng-zorro-antd/layout';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzDropDownModule } from 'ng-zorro-antd/dropdown';
import { NzAvatarModule } from 'ng-zorro-antd/avatar';
import { NzBadgeModule } from 'ng-zorro-antd/badge';
import { NzMenuModule } from 'ng-zorro-antd/menu';
import { NzDividerModule } from 'ng-zorro-antd/divider';
import { User } from '@core/models/user.model';
import { AuthService } from '@core/services/auth.service';
import { AlertService } from '@core/services/alert.service';
import { ThemeService, Theme } from '@core/services/theme.service';
import { interval, Subscription, switchMap } from 'rxjs';
import { environment } from '@env/environment';

@Component({
  selector: 'app-topbar',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, RouterLink, NzLayoutModule, NzIconModule, NzButtonModule,
    NzDropDownModule, NzAvatarModule, NzBadgeModule, NzMenuModule, NzDividerModule
  ],
  templateUrl: './topbar.component.html',
  styleUrls: ['./topbar.component.scss']
})
export class TopbarComponent implements OnInit, OnDestroy {
  @Input() collapsed = false;
  @Input() user: User | null = null;
  @Output() toggleSidebar = new EventEmitter<void>();

  private readonly authService  = inject(AuthService);
  private readonly alertService = inject(AlertService);
  private readonly router       = inject(Router);
  readonly themeService         = inject(ThemeService);

  unreadCount = signal(0);
  private pollSub?: Subscription;

  readonly themes: { id: Theme; label: string; short: string; icon: string }[] = [
    {
      id: 'dark',
      label: 'Dark',
      short: 'Dark',
      icon: `<svg width="14" height="14" viewBox="0 0 24 24" fill="none"><path d="M21 12.79A9 9 0 1 1 11.21 3 7 7 0 0 0 21 12.79z" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/></svg>`
    },
    {
      id: 'glass',
      label: 'Glass',
      short: 'Glass',
      icon: `<svg width="14" height="14" viewBox="0 0 24 24" fill="none"><path d="M12 3L4 9v12h16V9L12 3z" stroke="currentColor" stroke-width="1.8" stroke-linejoin="round"/><path d="M8 21V12h8v9" stroke="currentColor" stroke-width="1.8" stroke-linejoin="round"/></svg>`
    },
    {
      id: 'light',
      label: 'Light',
      short: 'Light',
      icon: `<svg width="14" height="14" viewBox="0 0 24 24" fill="none"><circle cx="12" cy="12" r="4" stroke="currentColor" stroke-width="2"/><path d="M12 2v2M12 20v2M4.22 4.22l1.42 1.42M18.36 18.36l1.42 1.42M2 12h2M20 12h2M4.22 19.78l1.42-1.42M18.36 5.64l1.42-1.42" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>`
    }
  ];

  get initials(): string {
    if (!this.user) return '?';
    return `${this.user.first_name[0]}${this.user.last_name[0]}`.toUpperCase();
  }

  get fullName(): string {
    if (!this.user) return '';
    return `${this.user.first_name} ${this.user.last_name}`;
  }

  ngOnInit(): void {
    this.loadUnreadCount();
    this.pollSub = interval(environment.alertPollingInterval).pipe(
      switchMap(() => this.alertService.getUnreadCount())
    ).subscribe(res => this.unreadCount.set(res.count));
  }

  ngOnDestroy(): void {
    this.pollSub?.unsubscribe();
  }

  private loadUnreadCount(): void {
    this.alertService.getUnreadCount().subscribe(res => this.unreadCount.set(res.count));
  }

  logout(): void {
    this.authService.logout();
  }

  navigateTo(route: string): void {
    this.router.navigate([route]);
  }
}
