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
import { NzEmptyModule } from 'ng-zorro-antd/empty';
import { NzToolTipModule } from 'ng-zorro-antd/tooltip';
import { AiService } from '@core/services/ai.service';
import { VehicleService } from '@core/services/vehicle.service';
import { Vehicle } from '@core/models/vehicle.model';
import { PageHeaderService } from '../../../../layout/page-header/page-header.service';

interface AnomalyItem {
  id?: number;
  severity: string;
  vehicleName: string;
  driverName: string;
  type: string;
  location: string;
  startTime: string;
  description: string;
  recommendation: string;
}

@Component({
  selector: 'app-risk-anomalies',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, FormsModule, NzTableModule, NzTagModule, NzSelectModule,
    NzDatePickerModule, NzButtonModule, NzIconModule, NzSpinModule,
    NzEmptyModule, NzToolTipModule
  ],
  templateUrl: './risk-anomalies.component.html',
  styleUrls: ['./risk-anomalies.component.scss']
})
export class RiskAnomaliesComponent implements OnInit, AfterViewInit, OnDestroy {
  private readonly ai = inject(AiService);
  private readonly vehicleService = inject(VehicleService);
  private readonly pageHeader = inject(PageHeaderService);

  @ViewChild('pageHeaderActions') private pageHeaderActions?: TemplateRef<unknown>;

  loading = signal(false);
  data = signal<AnomalyItem[]>([]);
  apiSummary = signal<Record<string, number>>({});
  activeView = signal<'overview' | 'timeline'>('overview');
  vehicles = signal<Vehicle[]>([]);
  activePreset = signal('7d');
  dateRange = signal<[Date, Date]>(this.last7Days());
  selectedVehicle = signal<number | null>(null);
  selectedSeverity = signal<string | null>(null);

  ngAfterViewInit(): void { this.pageHeader.setActions(this.pageHeaderActions ?? null); }
  ngOnDestroy(): void { this.pageHeader.clearActions(this.pageHeaderActions); }
  selectedType = signal<string | null>(null);

  presets = [
    { key: '1d', label: 'Today' },
    { key: '7d', label: '7 Days' },
    { key: '30d', label: '30 Days' },
  ];

  severities = ['High', 'Medium', 'Low'];
  anomalyTypes = ['Suspicious Stop', 'Route Deviation', 'Device Offline', 'GPS Signal Anomaly', 'Unusual Movement'];

  summary = computed(() => {
    const items = this.data();
    const server = this.apiSummary();
    if (Object.keys(server).length) {
      return {
        high: server['highRiskAnomalies'] ?? 0,
        suspicious: server['suspiciousStops'] ?? 0,
        deviation: server['routeDeviations'] ?? 0,
        offline: server['offlineDevices'] ?? 0,
      };
    }
    return {
      high: items.filter(i => i.severity === 'High').length,
      suspicious: items.filter(i => i.type === 'Suspicious Stop').length,
      deviation: items.filter(i => i.type === 'Route Deviation').length,
      offline: items.filter(i => i.type === 'Device Offline').length,
    };
  });

  filtered = computed(() => {
    let items = this.data();
    if (this.selectedSeverity()) items = items.filter(i => i.severity === this.selectedSeverity());
    if (this.selectedType()) items = items.filter(i => i.type === this.selectedType());
    return items;
  });

  ngOnInit(): void {
    this.vehicleService.list({ per_page: 200 } as never).subscribe(r => this.vehicles.set(r.data));
    this.load();
  }

  load(): void {
    this.loading.set(true);
    const [from, to] = this.dateRange();
    const params: Record<string, unknown> = { date_from: this.fmt(from), date_to: this.fmt(to) };
    if (this.selectedVehicle()) params['vehicle_id'] = this.selectedVehicle();
    if (this.selectedSeverity()) params['severity'] = this.selectedSeverity();
    if (this.selectedType()) params['type'] = this.selectedType();
    this.ai.getRiskAnomalies(params as never).subscribe({
      next: (res: unknown) => {
        const payload = ((res as Record<string, unknown>)?.['data'] ?? res) as Record<string, unknown> | AnomalyItem[];
        const arr: AnomalyItem[] = Array.isArray(payload)
          ? payload
          : ((payload as Record<string, unknown>)?.['anomalies'] as AnomalyItem[]) ?? [];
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

  severityColor(s: string): string {
    const m: Record<string, string> = { High: 'error', Medium: 'warning', Low: 'processing' };
    return m[s] ?? 'default';
  }

  severityDot(s: string): string {
    const m: Record<string, string> = { High: '#ef4444', Medium: '#f59e0b', Low: '#3b82f6' };
    return m[s] ?? '#94a3b8';
  }

  fmtTime(t: string): string {
    if (!t) return '—';
    try { return new Date(t).toLocaleString('en-IN', { dateStyle: 'medium', timeStyle: 'short' }); }
    catch { return t; }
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
