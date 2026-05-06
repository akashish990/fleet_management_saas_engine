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
import { NzAlertModule } from 'ng-zorro-antd/alert';
import { NzToolTipModule } from 'ng-zorro-antd/tooltip';
import { NgxEchartsDirective } from 'ngx-echarts';
import type { EChartsOption } from 'echarts';
import { AiService } from '@core/services/ai.service';
import { VehicleService } from '@core/services/vehicle.service';
import { ThemeService } from '@core/services/theme.service';
import { Vehicle } from '@core/models/vehicle.model';
import { PageHeaderService } from '../../../../layout/page-header/page-header.service';

interface FuelItem {
  vehicleId?: number;
  vehicleName: string;
  distance: number;
  idleTimeMinutes: number;
  estimatedFuelUsed: number;
  estimatedFuelWasted: number;
  efficiencyScore: number;
  topWastageReason: string;
  recommendation: string;
}

@Component({
  selector: 'app-fuel-efficiency',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, FormsModule, NzTableModule, NzTagModule, NzSelectModule,
    NzDatePickerModule, NzButtonModule, NzIconModule, NzSpinModule,
    NzProgressModule, NzEmptyModule, NzAlertModule, NzToolTipModule, NgxEchartsDirective
  ],
  templateUrl: './fuel-efficiency.component.html',
  styleUrls: ['./fuel-efficiency.component.scss']
})
export class FuelEfficiencyComponent implements OnInit, AfterViewInit, OnDestroy {
  private readonly ai = inject(AiService);
  private readonly vehicleService = inject(VehicleService);
  private readonly themeService = inject(ThemeService);
  private readonly pageHeader = inject(PageHeaderService);

  @ViewChild('pageHeaderActions') private pageHeaderActions?: TemplateRef<unknown>;

  loading = signal(false);
  data = signal<FuelItem[]>([]);
  apiSummary = signal<Record<string, unknown>>({});

  ngAfterViewInit(): void { this.pageHeader.setActions(this.pageHeaderActions ?? null); }
  ngOnDestroy(): void { this.pageHeader.clearActions(this.pageHeaderActions); }
  activeView = signal<'overview' | 'vehicles'>('overview');
  vehicles = signal<Vehicle[]>([]);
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
    const server = this.apiSummary();
    if (Object.keys(server).length) {
      return {
        wasted: Number(server['estimatedFuelWasted'] ?? 0).toFixed(1),
        savings: Math.round(Number(server['potentialSavings'] ?? 0)).toLocaleString('en-IN'),
        worstVehicle: String(server['worstEfficiencyVehicle'] ?? 'N/A'),
        totalIdle: Math.round(Number(server['totalIdleTimeMinutes'] ?? 0)),
      };
    }
    const wasted = items.reduce((s, i) => s + (i.estimatedFuelWasted ?? 0), 0);
    const savings = wasted * 90;
    const worstItem = items.reduce((w, i) => (i.efficiencyScore < (w?.efficiencyScore ?? 101) ? i : w), items[0]);
    const totalIdle = items.reduce((s, i) => s + (i.idleTimeMinutes ?? 0), 0);
    return {
      wasted: wasted.toFixed(1),
      savings: Math.round(savings).toLocaleString('en-IN'),
      worstVehicle: worstItem?.vehicleName ?? '—',
      totalIdle: Math.round(totalIdle),
    };
  });

  idleChartOptions = computed<EChartsOption>(() => {
    const top = [...this.data()].sort((a, b) => b.idleTimeMinutes - a.idleTimeMinutes).slice(0, 12);
    const cc = this.themeService.chartColors();
    return {
      backgroundColor: 'transparent',
      grid: { left: 42, right: 14, top: 20, bottom: 52 },
      tooltip: {
        trigger: 'axis',
        axisPointer: { type: 'shadow' },
        backgroundColor: cc.tooltipBg,
        borderColor: cc.tooltipBorder,
        textStyle: { color: cc.tooltipText, fontSize: 12 }
      },
      xAxis: {
        type: 'category',
        data: top.map(i => i.vehicleName),
        axisLabel: { color: cc.axisLabel, fontSize: 10, rotate: 28 },
        axisLine: { lineStyle: { color: cc.axisColor } },
        axisTick: { show: false }
      },
      yAxis: {
        type: 'value',
        axisLabel: { color: cc.axisLabel, fontSize: 10 },
        splitLine: { lineStyle: { color: cc.splitLine } }
      },
      series: [{
        name: 'Idle Time (min)',
        type: 'bar',
        data: top.map(i => Math.round(i.idleTimeMinutes ?? 0)),
        barMaxWidth: 26,
        itemStyle: {
          borderRadius: [5, 5, 0, 0],
          color: { type: 'linear', x: 0, y: 0, x2: 0, y2: 1, colorStops: [{ offset: 0, color: '#F59E0B' }, { offset: 1, color: 'rgba(245,158,11,0.28)' }] }
        }
      }]
    };
  });

  scoreChartOptions = computed<EChartsOption>(() => {
    const top = [...this.data()].sort((a, b) => b.efficiencyScore - a.efficiencyScore).slice(0, 12);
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
        name: 'Efficiency Score',
        type: 'bar',
        data: top.map(i => ({
          value: Math.round(i.efficiencyScore ?? 0),
          itemStyle: { color: this.scoreColor(i.efficiencyScore ?? 0) }
        })),
        barMaxWidth: 26,
        itemStyle: { borderRadius: [5, 5, 0, 0] }
      }]
    };
  });

  sorted = computed(() => [...this.data()].sort((a, b) => a.efficiencyScore - b.efficiencyScore));

  ngOnInit(): void {
    this.vehicleService.list({ per_page: 200 } as never).subscribe(r => this.vehicles.set(r.data));
    this.load();
  }

  load(): void {
    this.loading.set(true);
    const [from, to] = this.dateRange();
    const params: Record<string, unknown> = { date_from: this.fmt(from), date_to: this.fmt(to) };
    if (this.selectedVehicle()) params['vehicle_id'] = this.selectedVehicle();
    this.ai.getFuelEfficiency(params as never).subscribe({
      next: (res: unknown) => {
        const payload = ((res as Record<string, unknown>)?.['data'] ?? res) as Record<string, unknown> | FuelItem[];
        const arr: FuelItem[] = Array.isArray(payload)
          ? payload
          : ((payload as Record<string, unknown>)?.['vehicles'] as FuelItem[]) ?? [];
        this.apiSummary.set((!Array.isArray(payload) && ((payload as Record<string, unknown>)?.['summary'] as Record<string, unknown>)) || {});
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

  scoreStatus(s: number): 'success' | 'normal' | 'exception' {
    return s >= 80 ? 'success' : s >= 60 ? 'normal' : 'exception';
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
