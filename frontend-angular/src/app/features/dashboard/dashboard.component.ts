import {
  AfterViewInit, Component, ChangeDetectionStrategy, inject, signal, OnInit, OnDestroy, computed, TemplateRef, ViewChild
} from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { Router } from '@angular/router';
import { Store } from '@ngrx/store';
import { forkJoin, interval, Subscription } from 'rxjs';
import { DashboardService } from '@core/services/dashboard.service';
import { AlertService } from '@core/services/alert.service';
import { ReportService } from '@core/services/report.service';
import { TripService } from '@core/services/trip.service';
import { AdminService } from '@core/services/admin.service';
import { selectCurrentUser } from '@core/store/auth/auth.selectors';
import { DashboardStats, DashboardAnalytics, FleetVehicleStatus } from '@core/models/dashboard.model';
import { AlertNotification } from '@core/models/alert.model';
import { DriverPerformance } from '@core/models/driver.model';
import { Trip } from '@core/models/trip.model';
import { User } from '@core/models/user.model';
import { environment } from '@env/environment';
import { PageHeaderService } from '../../layout/page-header/page-header.service';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzDatePickerModule } from 'ng-zorro-antd/date-picker';
import { NzSelectModule } from 'ng-zorro-antd/select';

import { DashKpiBarComponent } from './components/dash-kpi-bar/dash-kpi-bar.component';
import { DashLiveMapComponent } from './components/dash-live-map/dash-live-map.component';
import { DashAlertsFeedComponent } from './components/dash-alerts-feed/dash-alerts-feed.component';
import { DashFleetStatusComponent } from './components/dash-fleet-status/dash-fleet-status.component';
import { DashFuelChartComponent } from './components/dash-fuel-chart/dash-fuel-chart.component';
import { DashDistanceChartComponent } from './components/dash-distance-chart/dash-distance-chart.component';
import { DashVehicleUtilComponent } from './components/dash-vehicle-util/dash-vehicle-util.component';
import { DashTopVehiclesComponent } from './components/dash-top-vehicles/dash-top-vehicles.component';
import { DashDriverTableComponent } from './components/dash-driver-table/dash-driver-table.component';
import { DashDriverScoreComponent } from './components/dash-driver-score/dash-driver-score.component';
import { DashActiveTripsComponent } from './components/dash-active-trips/dash-active-trips.component';
import { DashMaintenanceComponent } from './components/dash-maintenance/dash-maintenance.component';
import { DashCostChartComponent } from './components/dash-cost-chart/dash-cost-chart.component';

@Component({
  selector: 'app-dashboard',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule,
    FormsModule, NzButtonModule, NzDatePickerModule, NzSelectModule,
    DashKpiBarComponent, DashLiveMapComponent, DashAlertsFeedComponent,
    DashFleetStatusComponent, DashFuelChartComponent, DashDistanceChartComponent,
    DashVehicleUtilComponent, DashTopVehiclesComponent, DashDriverTableComponent,
    DashDriverScoreComponent, DashActiveTripsComponent, DashMaintenanceComponent,
    DashCostChartComponent
  ],
  templateUrl: './dashboard.component.html',
  styleUrls: ['./dashboard.component.scss']
})
export class DashboardComponent implements OnInit, AfterViewInit, OnDestroy {
  private readonly dashService = inject(DashboardService);
  private readonly alertService = inject(AlertService);
  private readonly reportService = inject(ReportService);
  private readonly tripService = inject(TripService);
  private readonly adminService = inject(AdminService);
  private readonly router = inject(Router);
  private readonly store = inject(Store);
  private readonly pageHeader = inject(PageHeaderService);

  @ViewChild('pageHeaderActions') private pageHeaderActions?: TemplateRef<unknown>;

  readonly currentUser = this.store.selectSignal(selectCurrentUser);

  stats = signal<DashboardStats | null>(null);
  analytics = signal<DashboardAnalytics | null>(null);
  recentAlerts = signal<AlertNotification[]>([]);
  fleetVehicles = signal<FleetVehicleStatus[]>([]);
  driverPerformance = signal<DriverPerformance[]>([]);
  vehicleSummaries = signal<Record<string, unknown>[]>([]);
  activeTrips = signal<Trip[]>([]);
  maintenanceStats = signal<{ completed: number; inProgress: number; dueSoon: number; overdue: number } | null>(null);
  costSummary = signal<{ total: number; trend?: number; series: { label: string; value: number }[]; breakdown: { label: string; value: number; color: string }[] } | null>(null);
  users = signal<User[]>([]);

  period = signal<'today' | '7d' | '30d' | 'custom'>('7d');
  dateRange = signal<[Date, Date] | null>(null);
  filterUserId = signal<string>('');

  isAdmin = computed(() => !!this.currentUser()?.is_admin);

  topVehicles = computed(() => this.vehicleSummaries()
    .map((r, idx) => {
      const id = this.cell(r, 'vehicle_number') || this.cell(r, 'vehicle_name') || `Vehicle ${idx + 1}`;
      const distance = Number(this.cell(r, 'distance_km') ?? this.cell(r, 'total_distance_km') ?? 0);
      const fuel = Number(this.cell(r, 'fuel_consumed_l') ?? this.cell(r, 'fuel_consumed') ?? 0);
      return { rank: idx + 1, id: String(id), kmpl: fuel > 0 ? Number((distance / fuel).toFixed(1)) : 0 };
    })
    .filter(v => v.kmpl > 0)
    .sort((a, b) => b.kmpl - a.kmpl)
    .slice(0, 5)
    .map((v, idx) => ({ ...v, rank: idx + 1 })));

  driverRows = computed(() => this.driverPerformance()
    .map((d, idx) => ({
      rank: idx + 1,
      name: this.driverName(d),
      score: Math.round(d.overall_score ?? d.score ?? d.safety_score ?? 0)
    }))
    .filter(d => d.score > 0)
    .sort((a, b) => b.score - a.score)
    .slice(0, 5)
    .map((d, idx) => ({ ...d, rank: idx + 1 })));

  driverScoreLegend = computed(() => {
    const rows = this.driverPerformance().map(d => Math.round(d.overall_score ?? d.score ?? 0));
    return [
      { label: 'Excellent', range: '80-100', count: rows.filter(s => s >= 80).length, color: '#10B981' },
      { label: 'Good', range: '60-80', count: rows.filter(s => s >= 60 && s < 80).length, color: '#4F46E5' },
      { label: 'Average', range: '40-60', count: rows.filter(s => s >= 40 && s < 60).length, color: '#F59E0B' },
      { label: 'Poor', range: '0-40', count: rows.filter(s => s < 40).length, color: '#EF4444' },
    ];
  });

  private pollSub?: Subscription;

  ngOnInit(): void {
    if (this.isAdmin()) {
      this.adminService.listUsers({ page_size: 200 } as never).subscribe({ next: r => this.users.set((r.data ?? []).filter(u => !u.is_admin)), error: () => { } });
    }
    this.loadAll();
    this.pollSub = interval(environment.pollingInterval).subscribe(() => this.loadAll());
  }

  ngAfterViewInit(): void {
    this.pageHeader.setActions(this.pageHeaderActions ?? null);
  }

  ngOnDestroy(): void {
    this.pollSub?.unsubscribe();
    this.pageHeader.clearActions(this.pageHeaderActions);
  }

  private loadAll(): void {
    const params = this.filterParams();
    this.dashService.getStats(params).subscribe({ next: v => this.stats.set(this.unwrapOne<DashboardStats>(v)), error: () => { } });
    this.dashService.getAnalytics(params).subscribe({ next: v => this.analytics.set(this.unwrapOne<DashboardAnalytics>(v)), error: () => { } });
    this.dashService.getFleetStatus({ filter_user_id: this.filterUserId() || undefined }).subscribe({ next: v => this.fleetVehicles.set(this.unwrapArray<FleetVehicleStatus>(v)), error: () => { } });
    this.alertService.listNotifications({ page: 1, page_size: 8 } as never).subscribe({ next: v => this.recentAlerts.set(v.data ?? []), error: () => { } });
    this.reportService.getDriverPerformance().subscribe({ next: v => this.driverPerformance.set(this.unwrapArray<DriverPerformance>(v)), error: () => { } });
    this.reportService.getAdvancedReport('vehicle-summary', params).subscribe({ next: v => this.vehicleSummaries.set(this.extractRows(v)), error: () => { } });
    forkJoin({
      ongoing: this.tripService.list({ page_size: 8, status: 'ongoing', ...params } as never),
      active: this.tripService.list({ page_size: 8, status: 'active', ...params } as never)
    }).subscribe({
      next: ({ ongoing, active }) => {
        const merged = [...(ongoing.data ?? []), ...(active.data ?? [])];
        const unique = Array.from(new Map(merged.map(t => [t.id, t])).values()).slice(0, 8);
        this.activeTrips.set(unique);
      },
      error: () => { }
    });
    this.dashService.getMaintenanceUpcoming({ days: 30, filter_user_id: this.filterUserId() || undefined }).subscribe({ next: v => this.maintenanceStats.set(this.mapMaintenance(v)), error: () => { } });
    this.dashService.getExpenseSummary(params).subscribe({ next: v => this.costSummary.set(this.mapExpenseSummary(v)), error: () => { } });
  }

  navigateTo(route: string): void { this.router.navigate([route]); }

  setPeriod(period: 'today' | '7d' | '30d'): void {
    this.period.set(period);
    this.dateRange.set(null);
    this.loadAll();
  }

  onRangeChange(range: [Date, Date] | null): void {
    this.dateRange.set(range);
    this.period.set(range ? 'custom' : '7d');
    this.loadAll();
  }

  onUserFilterChange(value: string | null): void {
    this.filterUserId.set(value || '');
    this.loadAll();
  }

  private filterParams(): Record<string, string> {
    const params: Record<string, string> = {};
    if (this.filterUserId()) params['filter_user_id'] = this.filterUserId();
    const custom = this.dateRange();
    if (custom) {
      params['date_from'] = this.fmt(custom[0]);
      params['date_to'] = this.fmt(custom[1]);
      return params;
    }
    params['period'] = this.period();
    if (this.period() === 'today') {
      const d = new Date();
      params['date_from'] = this.fmt(d);
      params['date_to'] = this.fmt(d);
    }
    return params;
  }

  private extractRows(res: unknown): Record<string, unknown>[] {
    const data = (res as Record<string, unknown>)?.['data'] ?? res;
    return this.findRows(data);
  }

  private findRows(value: unknown): Record<string, unknown>[] {
    if (Array.isArray(value)) return value as Record<string, unknown>[];
    if (!value || typeof value !== 'object') return [];
    const obj = value as Record<string, unknown>;
    for (const key of ['rows', 'items', 'data', 'results', 'vehicles', 'trips', 'drivers']) {
      const found = this.findRows(obj[key]);
      if (found.length) return found;
    }
    return [];
  }

  private unwrapArray<T>(res: unknown): T[] {
    const data = (res as Record<string, unknown>)?.['data'] ?? res;
    return Array.isArray(data) ? data as T[] : [];
  }

  private unwrapOne<T>(res: unknown): T {
    return (((res as Record<string, unknown>)?.['data'] ?? res) as T);
  }

  private mapMaintenance(res: unknown): { completed: number; inProgress: number; dueSoon: number; overdue: number } {
    const rows = this.extractRows(res);
    if (!rows.length && res && typeof res === 'object') {
      const r = ((res as Record<string, unknown>)['data'] ?? res) as Record<string, unknown>;
      return {
        completed: Number(r['completed'] ?? r['completed_count'] ?? 0),
        inProgress: Number(r['in_progress'] ?? r['inProgress'] ?? 0),
        dueSoon: Number(r['due_soon'] ?? r['dueSoon'] ?? r['upcoming'] ?? 0),
        overdue: Number(r['overdue'] ?? 0)
      };
    }
    const now = Date.now();
    const soon = now + 30 * 86400000;
    return {
      completed: rows.filter(r => String(r['status']).toLowerCase() === 'completed').length,
      inProgress: rows.filter(r => ['in_progress', 'scheduled'].includes(String(r['status']).toLowerCase())).length,
      dueSoon: rows.filter(r => {
        const d = new Date(String(r['due_date'] ?? r['scheduled_date'] ?? r['next_due_date'] ?? '')).getTime();
        return Number.isFinite(d) && d >= now && d <= soon;
      }).length,
      overdue: rows.filter(r => {
        const d = new Date(String(r['due_date'] ?? r['scheduled_date'] ?? r['next_due_date'] ?? '')).getTime();
        return Number.isFinite(d) && d < now && String(r['status']).toLowerCase() !== 'completed';
      }).length
    };
  }

  private mapExpenseSummary(res: unknown): { total: number; trend?: number; series: { label: string; value: number }[]; breakdown: { label: string; value: number; color: string }[] } {
    const payload = ((res as Record<string, unknown>)?.['data'] ?? res) as Record<string, unknown>;
    const byCategory = (payload?.['by_category'] ?? payload?.['categories'] ?? {}) as Record<string, unknown>;
    const colors = ['#4F46E5', '#10B981', '#F59E0B', '#EF4444', '#0EA5E9'];
    const breakdown = Object.entries(byCategory).map(([label, value], index) => ({
      label: this.title(label),
      value: Number((value as Record<string, unknown>)?.['amount'] ?? value ?? 0),
      color: colors[index % colors.length]
    })).filter(x => x.value > 0);
    const seriesRows = this.findRows(payload?.['series'] ?? payload?.['monthly'] ?? payload?.['daily'] ?? []);
    const series = seriesRows.map((r, idx) => ({
      label: String(r['date'] ?? r['month'] ?? r['label'] ?? idx + 1),
      value: Number(r['amount'] ?? r['total'] ?? r['value'] ?? 0)
    }));
    const total = Number(payload?.['total'] ?? payload?.['total_amount'] ?? breakdown.reduce((s, i) => s + i.value, 0));
    return { total, trend: Number(payload?.['trend'] ?? payload?.['trend_pct'] ?? 0), series, breakdown };
  }

  private driverName(d: DriverPerformance): string {
    if (d.driver) return `${d.driver.first_name ?? ''} ${d.driver.last_name ?? ''}`.trim();
    return `Driver ${d.driver_id}`;
  }

  private cell(row: Record<string, unknown>, key: string): unknown {
    if (row[key] != null) return row[key];
    const vehicle = row['vehicle'] as Record<string, unknown> | undefined;
    if (key === 'vehicle_name') return vehicle?.['name'];
    if (key === 'vehicle_number') return vehicle?.['registration_number'] || vehicle?.['plate_number'];
    return undefined;
  }

  private title(value: string): string {
    return value.replace(/_/g, ' ').replace(/\b\w/g, c => c.toUpperCase());
  }

  private fmt(d: Date): string {
    return d.toISOString().split('T')[0];
  }
}
