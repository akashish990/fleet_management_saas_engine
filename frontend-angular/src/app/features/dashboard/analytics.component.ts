import {
  AfterViewInit, Component, ChangeDetectionStrategy, inject, signal, computed, OnDestroy, OnInit, TemplateRef, ViewChild
} from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzDatePickerModule } from 'ng-zorro-antd/date-picker';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzSpinModule } from 'ng-zorro-antd/spin';
import { NzEmptyModule } from 'ng-zorro-antd/empty';
import { NgxEchartsDirective } from 'ngx-echarts';
import type { EChartsOption } from 'echarts';
import { DashboardService } from '@core/services/dashboard.service';
import { AdminService } from '@core/services/admin.service';
import { DailyAnalytic } from '@core/models/dashboard.model';
import { PageHeaderService } from '../../layout/page-header/page-header.service';

@Component({
  selector: 'app-analytics',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, FormsModule, NzSelectModule, NzDatePickerModule,
    NzButtonModule, NzIconModule, NzSpinModule, NzEmptyModule, NgxEchartsDirective
  ],
  templateUrl: './analytics.component.html',
  styleUrls: ['./analytics.component.scss']
})
export class AnalyticsComponent implements OnInit, AfterViewInit, OnDestroy {
  private readonly dashService = inject(DashboardService);
  private readonly adminService = inject(AdminService);
  private readonly pageHeader = inject(PageHeaderService);

  @ViewChild('pageHeaderActions') private pageHeaderActions?: TemplateRef<unknown>;

  loading = signal(false);
  analytics = signal<DailyAnalytic[]>([]);
  users = signal<{ id: number; first_name: string; last_name: string; email: string }[]>([]);
  selectedUserId = signal<number | null>(null);
  activePreset = signal('7d');
  dateRange = signal<[Date, Date]>(this.last7Days());

  presets = [
    { key: '1d', label: 'Today' },
    { key: 'yesterday', label: 'Yesterday' },
    { key: '7d', label: '7 Days' },
    { key: '30d', label: '30 Days' },
  ];

  summary = computed(() => {
    const daily = this.analytics();
    const totalTrips = daily.reduce((s, d) => s + (d.trips ?? 0), 0);
    const totalDist = daily.reduce((s, d) => s + (d.distance ?? 0), 0);
    const avgDay = daily.length ? totalDist / daily.length : 0;
    const totalAlerts = 0;
    return { totalTrips, totalDist: totalDist.toFixed(1), avgDay: avgDay.toFixed(1), totalAlerts };
  });

  trendChartOptions = computed<EChartsOption>(() => {
    const daily = this.analytics();
    return {
      color: ['#6366f1', '#22c55e'],
      grid: { left: 56, right: 48, top: 42, bottom: 34 },
      legend: { top: 4, textStyle: { color: '#64748b', fontWeight: 700 } },
      tooltip: { trigger: 'axis' },
      xAxis: {
        type: 'category',
        data: daily.map(d => d.date),
        boundaryGap: false,
        axisLabel: { color: '#94a3b8', fontSize: 11 },
        axisLine: { lineStyle: { color: 'rgba(148,163,184,0.3)' } },
        axisTick: { show: false }
      },
      yAxis: [
        {
          type: 'value',
          name: 'Distance',
          nameTextStyle: { color: '#94a3b8' },
          axisLabel: { color: '#94a3b8', fontSize: 11 },
          splitLine: { lineStyle: { color: 'rgba(148,163,184,0.16)' } }
        },
        {
          type: 'value',
          name: 'Trips',
          nameTextStyle: { color: '#94a3b8' },
          axisLabel: { color: '#94a3b8', fontSize: 11 },
          splitLine: { show: false }
        }
      ],
      series: [
        {
          name: 'Distance (km)',
          type: 'line',
          smooth: true,
          yAxisIndex: 0,
          data: daily.map(d => d.distance ?? 0),
          areaStyle: { color: 'rgba(99,102,241,0.12)' },
          symbolSize: 7,
          lineStyle: { width: 3 }
        },
        {
          name: 'Trips',
          type: 'line',
          smooth: true,
          yAxisIndex: 1,
          data: daily.map(d => d.trips ?? 0),
          symbolSize: 7,
          lineStyle: { width: 3 }
        }
      ]
    };
  });

  comparisonChartOptions = computed<EChartsOption>(() => {
    const daily = this.analytics();
    return {
      color: ['#6366f1', '#22c55e'],
      grid: { left: 48, right: 18, top: 42, bottom: 34 },
      legend: { top: 4, textStyle: { color: '#64748b', fontWeight: 700 } },
      tooltip: { trigger: 'axis', axisPointer: { type: 'shadow' } },
      xAxis: {
        type: 'category',
        data: daily.map(d => d.date),
        axisLabel: { color: '#94a3b8', fontSize: 11 },
        axisLine: { lineStyle: { color: 'rgba(148,163,184,0.3)' } },
        axisTick: { show: false }
      },
      yAxis: {
        type: 'value',
        axisLabel: { color: '#94a3b8', fontSize: 11 },
        splitLine: { lineStyle: { color: 'rgba(148,163,184,0.16)' } }
      },
      series: [
        { name: 'Distance (km)', type: 'bar', data: daily.map(d => d.distance ?? 0), barMaxWidth: 26, itemStyle: { borderRadius: [7, 7, 0, 0] } },
        { name: 'Trips', type: 'bar', data: daily.map(d => d.trips ?? 0), barMaxWidth: 26, itemStyle: { borderRadius: [7, 7, 0, 0] } }
      ]
    };
  });

  ngOnInit(): void {
    this.adminService.listUsers({ per_page: 200 }).subscribe({ next: res => this.users.set(res.data as never) });
    this.load();
  }

  ngAfterViewInit(): void {
    this.pageHeader.setActions(this.pageHeaderActions ?? null);
  }

  ngOnDestroy(): void {
    this.pageHeader.clearActions(this.pageHeaderActions);
  }

  load(): void {
    this.loading.set(true);
    const [from, to] = this.dateRange();
    const params: Record<string, unknown> = {
      date_from: from.toISOString().split('T')[0],
      date_to: to.toISOString().split('T')[0],
    };
    if (this.selectedUserId()) params['user_id'] = this.selectedUserId();
    this.dashService.getAnalytics(params as never).subscribe({
      next: res => {
        this.analytics.set(res.daily_stats ?? []);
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
    else if (p === 'yesterday') { from.setDate(from.getDate() - 1); from.setHours(0, 0, 0, 0); to.setDate(to.getDate() - 1); to.setHours(23, 59, 59, 999); }
    else if (p === '7d') { from.setDate(from.getDate() - 6); from.setHours(0, 0, 0, 0); }
    else if (p === '30d') { from.setDate(from.getDate() - 29); from.setHours(0, 0, 0, 0); }
    this.dateRange.set([from, to]);
    this.load();
  }

  onRangeChange(r: [Date, Date] | null): void {
    if (r) { this.dateRange.set(r); this.activePreset.set(''); this.load(); }
  }

  private last7Days(): [Date, Date] {
    const from = new Date(); from.setDate(from.getDate() - 6); from.setHours(0, 0, 0, 0);
    const to = new Date(); to.setHours(23, 59, 59, 999);
    return [from, to];
  }
}
