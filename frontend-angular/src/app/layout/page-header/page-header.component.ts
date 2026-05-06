import { CommonModule } from '@angular/common';
import { ChangeDetectionStrategy, Component, OnInit, inject, signal } from '@angular/core';
import { ActivatedRoute, NavigationEnd, NavigationStart, Router, RouterLink } from '@angular/router';
import { filter } from 'rxjs';
import { NzBreadCrumbModule } from 'ng-zorro-antd/breadcrumb';
import { faIconClass } from '@core/utils/fa-icon.util';
import { PageHeaderService } from './page-header.service';

interface Crumb {
  label: string;
  url: string;
}

@Component({
  selector: 'app-page-header',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [CommonModule, RouterLink, NzBreadCrumbModule],
  template: `
    <div class="page-shell-header">
      <div class="ph-left">
        <div class="ph-icon"><i [ngClass]="iconClass()"></i></div>
        <div class="ph-copy">
          <h1>{{ title() }}</h1>
          @if (breadcrumbs().length > 1) {
            <nz-breadcrumb class="ph-crumbs">
              @for (crumb of breadcrumbs(); track crumb.url; let last = $last) {
                <nz-breadcrumb-item>
                  @if (!last) {
                    <a [routerLink]="crumb.url">{{ crumb.label }}</a>
                  } @else {
                    <span>{{ crumb.label }}</span>
                  }
                </nz-breadcrumb-item>
              }
            </nz-breadcrumb>
          }
        </div>
      </div>
      @if (header.actions(); as actions) {
        <div class="ph-actions">
          <ng-container [ngTemplateOutlet]="actions"></ng-container>
        </div>
      }
    </div>
  `,
  styleUrls: ['./page-header.component.scss']
})
export class PageHeaderComponent implements OnInit {
  private readonly router = inject(Router);
  private readonly route = inject(ActivatedRoute);
  readonly header = inject(PageHeaderService);

  title = signal('Dashboard');
  breadcrumbs = signal<Crumb[]>([{ label: 'Dashboard', url: '/dashboard' }]);
  iconClass = signal(faIconClass('dashboard'));

  private readonly iconByRoot: Record<string, string> = {
    dashboard: 'dashboard',
    'live-map': 'environment',
    analytics: 'line-chart',
    'ai-insights': 'bulb',
    'ai-intelligence': 'robot',
    vehicles: 'car',
    'vehicle-groups': 'appstore',
    drivers: 'team',
    trips: 'swap',
    alerts: 'alert',
    geofence: 'pushpin',
    reports: 'file-text',
    scorecard: 'trophy',
    maintenance: 'tool',
    fuel: 'thunderbolt',
    expenses: 'dollar',
    documents: 'folder',
    vendors: 'shop',
    subscription: 'credit-card',
    support: 'customer-service',
    admin: 'key',
    profile: 'user',
  };

  ngOnInit(): void {
    this.update();
    this.router.events.pipe(filter(e => e instanceof NavigationStart)).subscribe(() => this.header.clearActions());
    this.router.events.pipe(filter(e => e instanceof NavigationEnd)).subscribe(() => this.update());
  }

  private update(): void {
    const crumbs: Crumb[] = [];
    let current = this.route.root;
    let url = '';

    while (current.firstChild) {
      current = current.firstChild;
      const segment = current.snapshot.url.map(s => s.path).join('/');
      if (segment) url += `/${segment}`;
      const label = current.snapshot.data['breadcrumb'] as string | undefined;
      if (label) crumbs.push({ label, url: url || '/dashboard' });
    }

    const nextCrumbs = crumbs.length ? crumbs : [{ label: 'Dashboard', url: '/dashboard' }];
    const root = this.router.url.split('?')[0].split('/').filter(Boolean)[0] || 'dashboard';
    this.breadcrumbs.set(nextCrumbs);
    this.title.set(nextCrumbs[nextCrumbs.length - 1]?.label || 'Dashboard');
    this.iconClass.set(faIconClass(this.iconByRoot[root] || 'dashboard'));
  }
}
