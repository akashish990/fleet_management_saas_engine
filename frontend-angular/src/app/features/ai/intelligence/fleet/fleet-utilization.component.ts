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
import { NgxEchartsDirective } from 'ngx-echarts';
import type { EChartsOption } from 'echarts';
import { AiService } from '@core/services/ai.service';
import { VehicleService } from '@core/services/vehicle.service';
import { ThemeService } from '@core/services/theme.service';
import { Vehicle } from '@core/models/vehicle.model';
import { PageHeaderService } from '../../../../layout/page-header/page-header.service';

interface FleetUtilItem {
  vehicleId?: number;
  vehicleName: string;
  groupName: string;
  trips: number;
  distance: number;
  activeTimeMinutes: number;
  idleTimeMinutes: number;
  utilizationPercentage: number;
  category: string;
}

@Component({
  selector: 'app-fleet-utilization',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, FormsModule, NzTableModule, NzTagModule, NzSelectModule,
    NzDatePickerModule, NzButtonModule, NzIconModule, NzSpinModule,
    NzProgressModule, NzEmptyModule, NgxEchartsDirective
  ],
  templateUrl: './fleet-utilization.component.html',
  styleUrls: ['./fleet-utilization.component.scss']
})
export class FleetUtilizationComponent implements OnInit, AfterViewInit, OnDestroy {
  private readonly ai = inject(AiService);
  private readonly vehicleService = inject(VehicleService);
  private readonly themeService = inject(ThemeService);
  private readonly pageHeader = inject(PageHeaderService);

  @ViewChild('pageHeaderActions') private pageHeaderActions?: TemplateRef<unknown>;

  loading = signal(false);
  data = signal<FleetUtilItem[]>([]);
  apiSummary = signal<Record<string, number>>({});
  activeView = signal<'overview' | 'vehicles'>('overview');
  vehicles = signal<Vehicle[]>([]);

  ngAfterViewInit(): void { this.pageHeader.setActions(this.pageHeaderActions ?? null); }
  ngOnDestroy(): void { this.pageHeader.clearActions(this.pageHeaderActions); }
  activePreset = signal('7d');
  dateRange = signal<[Date, Date]>(this.last7Days());
  selectedVehicle = signal<number | null>(null);

  presets = [
    { key: '1d', label: 'Today' },
    { key: '7d', label: '7 Days' },
    { key: '30d', label: '30 Days' },
  ];

  summary = computed(() => {
    const items = this.data();
    const cc = this.themeService.chartColors();
    const server = this.apiSummary();
    if (Object.keys(server).length) {
      return {
        avgUtil: Math.round(server['averageUtilization'] ?? 0),
        underutilized: server['underutilizedVehicles'] ?? 0,
        overused: server['overusedVehicles'] ?? 0,
        totalTrips: server['totalTrips'] ?? 0
      };
    }
    if (!items.length) return { avgUtil: 0, underutilized: 0, overused: 0, totalTrips: 0 };
    const avgUtil = Math.round(items.reduce((s, i) => s + (i.utilizationPercentage ?? 0), 0) / items.length);
    const underutilized = items.filter(i => i.category === 'Underutilized').length;
    const overused = items.filter(i => i.category === 'Overused').length;
    const totalTrips = items.reduce((s, i) => s + (i.trips ?? 0), 0);
    return { avgUtil, underutilized, overused, totalTrips };
  });

  utilizationMixOptions = computed<EChartsOption>(() => {
    const items = this.data();
    const cc = this.themeService.chartColors();
    const counts = {
      'Optimally Used': items.filter(i => i.category === 'Optimally Used').length,
      Underutilized: items.filter(i => i.category === 'Underutilized').length,
      Overused: items.filter(i => i.category === 'Overused').length,
      'Offline/Inactive': items.filter(i => i.category === 'Offline/Inactive' || i.category === 'Offline').length,
    };
    const data = Object.entries(counts).map(([name, value]) => ({ name, value }));
    return {
      color: ['#22c55e', '#f59e0b', '#ef4444', '#94a3b8'],
      backgroundColor: 'transparent',
      tooltip: {
        trigger: 'item',
        backgroundColor: cc.tooltipBg,
        borderColor: cc.tooltipBorder,
        textStyle: { color: cc.tooltipText, fontSize: 12 },
        formatter: '{b}<br/><strong>{c}</strong> vehicles ({d}%)'
      },
      legend: {
        type: 'plain',
        bottom: 4,
        left: 'center',
        itemWidth: 14,
        itemHeight: 8,
        itemGap: 14,
        textStyle: { color: cc.axisLabel, fontSize: 11, fontWeight: 600 }
      },
      series: [{
        name: 'Utilization',
        type: 'pie',
        radius: ['50%', '70%'],
        center: ['50%', '42%'],
        minAngle: 6,
        avoidLabelOverlap: true,
        label: { show: false },
        labelLine: { show: false },
        emphasis: {
          scaleSize: 5,
          label: {
            show: true,
            position: 'center',
            formatter: '{b}\n{d}%',
            color: cc.tooltipText,
            fontSize: 13,
            fontWeight: 800,
            lineHeight: 20
          }
        },
        itemStyle: { borderRadius: 7, borderColor: cc.pieBorder, borderWidth: 3 },
        data
      }]
    };
  });

  topUtilizationOptions = computed<EChartsOption>(() => {
    const top = [...this.data()].sort((a, b) => b.utilizationPercentage - a.utilizationPercentage).slice(0, 12);
    const cc = this.themeService.chartColors();
    return {
      backgroundColor: 'transparent',
      grid: { left: 36, right: 14, top: 20, bottom: 52 },
      tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' }, backgroundColor: cc.tooltipBg, borderColor: cc.tooltipBorder, textStyle: { color: cc.tooltipText, fontSize: 12 } },
      xAxis: {
        type: 'category',
        data: top.map(i => i.vehicleName),
        axisLabel: { color: cc.axisLabel, fontSize: 10, rotate: 28 },
        axisLine: { lineStyle: { color: cc.axisColor } },
        axisTick: { show: false }
      },
      yAxis: {
        type: 'value',
        min: 0,
        max: 100,
        axisLabel: { color: cc.axisLabel, fontSize: 10 },
        splitLine: { lineStyle: { color: cc.splitLine } }
      },
      series: [{
        name: 'Utilization %',
        type: 'bar',
        data: top.map(i => ({
          value: Math.round(i.utilizationPercentage ?? 0),
          itemStyle: { color: this.utilColor(i.utilizationPercentage ?? 0) }
        })),
        barMaxWidth: 26,
        itemStyle: { borderRadius: [7, 7, 0, 0] }
      }]
    };
  });

  sorted = computed(() => [...this.data()].sort((a, b) => b.utilizationPercentage - a.utilizationPercentage));

  ngOnInit(): void {
    this.vehicleService.list({ per_page: 200 } as never).subscribe(r => this.vehicles.set(r.data));
    this.load();
  }

  load(): void {
    this.loading.set(true);
    const [from, to] = this.dateRange();
    const params: Record<string, unknown> = { date_from: this.fmt(from), date_to: this.fmt(to) };
    if (this.selectedVehicle()) params['vehicle_id'] = this.selectedVehicle();
    this.ai.getFleetUtilization(params as never).subscribe({
      next: (res: unknown) => {
        const payload = ((res as Record<string, unknown>)?.['data'] ?? res) as Record<string, unknown> | FleetUtilItem[];
        const arr: FleetUtilItem[] = Array.isArray(payload)
          ? payload
          : ((payload as Record<string, unknown>)?.['vehicles'] as FleetUtilItem[]) ?? [];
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

  categoryColor(c: string): string {
    const m: Record<string, string> = {
      'Optimally Used': 'success', Underutilized: 'warning', Overused: 'error', 'Offline/Inactive': 'default', Offline: 'default'
    };
    return m[c] ?? 'default';
  }

  utilColor(u: number): string {
    if (u >= 70 && u <= 90) return '#22c55e';
    if (u < 40 || u > 95) return '#ef4444';
    return '#f59e0b';
  }

  fmtMins(m: number): string {
    const h = Math.floor(m / 60), min = Math.round(m % 60);
    return h > 0 ? `${h}h ${min}m` : `${min}m`;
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
