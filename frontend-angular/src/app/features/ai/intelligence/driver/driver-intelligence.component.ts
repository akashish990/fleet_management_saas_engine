import {
  AfterViewInit, Component, ChangeDetectionStrategy, inject, signal, computed, OnDestroy, OnInit, TemplateRef, ViewChild
} from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzTagModule } from 'ng-zorro-antd/tag';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzDatePickerModule } from 'ng-zorro-antd/date-picker';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzSpinModule } from 'ng-zorro-antd/spin';
import { NzProgressModule } from 'ng-zorro-antd/progress';
import { NzEmptyModule } from 'ng-zorro-antd/empty';
import { NzToolTipModule } from 'ng-zorro-antd/tooltip';
import { AiService } from '@core/services/ai.service';
import { VehicleService } from '@core/services/vehicle.service';
import { DriverService } from '@core/services/driver.service';
import { Vehicle } from '@core/models/vehicle.model';
import { Driver } from '@core/models/driver.model';
import { PageHeaderService } from '../../../../layout/page-header/page-header.service';

export interface DriverIntelItem {
  driverId?: number;
  vehicleId?: number;
  driverName: string;
  vehicleName: string;
  totalTrips: number;
  totalDistance: number;
  averageSpeed: number;
  maxSpeed: number;
  overspeedEvents: number;
  harshBraking: number;
  harshAcceleration: number;
  idleDurationMinutes: number;
  score: number;
  grade: string;
}

@Component({
  selector: 'app-driver-intelligence',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, FormsModule, NzTableModule, NzTagModule, NzSelectModule,
    NzDatePickerModule, NzButtonModule, NzIconModule, NzSpinModule,
    NzProgressModule, NzEmptyModule, NzToolTipModule
  ],
  templateUrl: './driver-intelligence.component.html',
  styleUrls: ['./driver-intelligence.component.scss']
})
export class DriverIntelligenceComponent implements OnInit, AfterViewInit, OnDestroy {
  private readonly ai = inject(AiService);
  private readonly vehicleService = inject(VehicleService);
  private readonly driverService = inject(DriverService);
  private readonly pageHeader = inject(PageHeaderService);

  @ViewChild('pageHeaderActions') private pageHeaderActions?: TemplateRef<unknown>;

  loading = signal(false);
  data = signal<DriverIntelItem[]>([]);
  apiSummary = signal<Record<string, number>>({});
  activeView = signal<'overview' | 'leaderboard'>('overview');
  vehicles = signal<Vehicle[]>([]);
  drivers = signal<Driver[]>([]);
  activePreset = signal('7d');
  dateRange = signal<[Date, Date]>(this.last7Days());
  selectedVehicle = signal<number | null>(null);
  selectedDriver = signal<number | null>(null);

  ngAfterViewInit(): void { this.pageHeader.setActions(this.pageHeaderActions ?? null); }
  ngOnDestroy(): void { this.pageHeader.clearActions(this.pageHeaderActions); }

  presets = [
    { key: '1d', label: 'Today' },
    { key: '7d', label: '7 Days' },
    { key: '30d', label: '30 Days' },
  ];

  summary = computed(() => {
    const items = this.data();
    const server = this.apiSummary();
    if (Object.keys(server).length) {
      return {
        avgScore: Math.round(server['averageDriverScore'] ?? 0),
        highRisk: server['highRiskDrivers'] ?? 0,
        overspeed: server['totalOverspeedEvents'] ?? 0,
        harsh: server['totalHarshEvents'] ?? 0
      };
    }
    if (!items.length) return { avgScore: 0, highRisk: 0, overspeed: 0, harsh: 0 };
    const avgScore = Math.round(items.reduce((s, i) => s + (i.score ?? 0), 0) / items.length);
    const highRisk = items.filter(i => (i.score ?? 0) < 60).length;
    const overspeed = items.reduce((s, i) => s + (i.overspeedEvents ?? 0), 0);
    const harsh = items.reduce((s, i) => s + (i.harshBraking ?? 0) + (i.harshAcceleration ?? 0), 0);
    return { avgScore, highRisk, overspeed, harsh };
  });

  sorted = computed(() =>
    [...this.data()].sort((a, b) => (b.score ?? 0) - (a.score ?? 0))
  );

  ngOnInit(): void {
    this.vehicleService.list({ per_page: 200 } as never).subscribe(r => this.vehicles.set(r.data));
    this.driverService.list({ per_page: 200 } as never).subscribe(r => this.drivers.set(r.data));
    this.load();
  }

  load(): void {
    this.loading.set(true);
    const [from, to] = this.dateRange();
    const params: Record<string, unknown> = { date_from: this.fmt(from), date_to: this.fmt(to) };
    if (this.selectedVehicle()) params['vehicle_id'] = this.selectedVehicle();
    if (this.selectedDriver()) params['driver_id'] = this.selectedDriver();
    this.ai.getDriverIntelligence(params as never).subscribe({
      next: (res: unknown) => {
        const payload = ((res as Record<string, unknown>)?.['data'] ?? res) as Record<string, unknown> | DriverIntelItem[];
        const arr: DriverIntelItem[] = Array.isArray(payload)
          ? payload
          : ((payload as Record<string, unknown>)?.['drivers'] as DriverIntelItem[]) ?? [];
        this.apiSummary.set((!Array.isArray(payload) && ((payload as Record<string, unknown>)?.['summary'] as Record<string, number>)) || {});
        this.data.set(arr);
        this.loading.set(false);
      },
      error: () => this.loading.set(false)
    });
  }

  setPreset(p: string): void {
    this.activePreset.set(p);
    const from = new Date(), to = new Date();
    to.setHours(23, 59, 59, 999);
    if (p === '1d') from.setHours(0, 0, 0, 0);
    else if (p === '7d') { from.setDate(from.getDate() - 6); from.setHours(0, 0, 0, 0); }
    else if (p === '30d') { from.setDate(from.getDate() - 29); from.setHours(0, 0, 0, 0); }
    this.dateRange.set([from, to]);
    this.load();
  }

  onRangeChange(r: [Date, Date] | null): void {
    if (r) { this.dateRange.set(r); this.activePreset.set(''); this.load(); }
  }

  scoreColor(s: number): string {
    return s >= 80 ? '#22c55e' : s >= 60 ? '#f59e0b' : '#ef4444';
  }

  gradeTag(g: string): string {
    const m: Record<string, string> = { A: 'success', B: 'processing', C: 'warning', D: 'error', F: 'error' };
    return m[g] ?? 'default';
  }

  scoreStatus(s: number): 'success' | 'normal' | 'exception' {
    return s >= 80 ? 'success' : s >= 60 ? 'normal' : 'exception';
  }

  rankBg(i: number): string {
    if (i === 0) return '#ffd700';
    if (i === 1) return '#c0c0c0';
    if (i === 2) return '#cd7f32';
    return '#e2e8f0';
  }

  private last7Days(): [Date, Date] {
    const from = new Date(); from.setDate(from.getDate() - 6); from.setHours(0, 0, 0, 0);
    const to = new Date(); to.setHours(23, 59, 59, 999);
    return [from, to];
  }

  private fmt(d: Date): string {
    return d.toISOString().replace('T', ' ').slice(0, 19);
  }
}
