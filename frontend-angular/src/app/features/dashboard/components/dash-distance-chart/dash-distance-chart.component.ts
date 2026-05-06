import { Component, Input, OnChanges, ChangeDetectionStrategy, computed, signal, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { NgxEchartsDirective } from 'ngx-echarts';
import { DailyAnalytic } from '@core/models/dashboard.model';
import { ThemeService } from '@core/services/theme.service';
import type { EChartsOption } from 'echarts';

const DAYS = ['Sun','Mon','Tue','Wed','Thu','Fri','Sat'];
function fmtDate(d: string): string {
  try { const dt = new Date(d); return isNaN(dt.getTime()) ? d.slice(0,3) : DAYS[dt.getDay()]; } catch { return d; }
}

@Component({
  selector: 'app-dash-distance-chart',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [CommonModule, NgxEchartsDirective],
  template: `
    <div class="card">
      <div class="card-hdr">
        <div class="card-hdr-left">
          <div class="card-icon-sm">
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none"><path d="M3 12h18M15 6l6 6-6 6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/></svg>
          </div>
          <div>
            <div class="card-label">Distance Traveled</div>
            <div class="card-val">{{ total() | number:'1.0-0' }} km
              <span class="trend-up">↑ 12.4% vs last week</span>
            </div>
          </div>
        </div>
      </div>
      <div echarts [options]="chartOptions()" class="chart"></div>
    </div>
  `,
  styles: [`
    .card { background:var(--bg-card);border-radius:12px;border:1px solid var(--border-subtle);padding:14px 16px;height:100%;display:flex;flex-direction:column;backdrop-filter:var(--card-backdrop);box-shadow:var(--card-shadow); }
    .card-hdr { display:flex;align-items:flex-start;justify-content:space-between;margin-bottom:4px;flex-shrink:0; }
    .card-hdr-left { display:flex;align-items:flex-start;gap:8px; }
    .card-icon-sm { width:26px;height:26px;border-radius:7px;background:rgba(16,185,129,0.15);color:#34D399;display:flex;align-items:center;justify-content:center;flex-shrink:0;margin-top:2px; }
    .card-label { font-size:11px;color:var(--text-muted);font-weight:500;margin-bottom:1px; }
    .card-val { font-size:20px;font-weight:700;color:var(--text-primary);display:flex;align-items:baseline;gap:8px; }
    .trend-up { font-size:11px;color:#10B981;font-weight:500; }
    .chart { flex:1;min-height:0; }
  `]
})
export class DashDistanceChartComponent implements OnChanges {
  @Input() dailyStats: DailyAnalytic[] | null = null;

  private readonly themeService = inject(ThemeService);
  private readonly _d = signal<{ labels: string[]; values: number[] }>({
    labels: ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'],
    values: [3200, 3800, 4100, 3600, 3900, 3200, 2900]
  });

  ngOnChanges(): void {
    if (this.dailyStats?.length) {
      const hasDist = this.dailyStats.some(d => (d.distance ?? 0) > 0);
      this._d.set({
        labels: this.dailyStats.map(d => fmtDate(d.date)),
        values: hasDist ? this.dailyStats.map(d => d.distance ?? 0) : [3200,3800,4100,3600,3900,3200,2900]
      });
    }
  }

  total = computed(() => this._d().values.reduce((a, b) => a + b, 0));

  chartOptions = computed<EChartsOption>(() => {
    const d = this._d();
    const cc = this.themeService.chartColors();
    return {
      backgroundColor: 'transparent',
      grid: { left: 44, right: 16, top: 8, bottom: 24 },
      tooltip: {
        trigger: 'axis', backgroundColor: cc.tooltipBg, borderColor: cc.tooltipBorder,
        textStyle: { color: cc.tooltipText, fontSize: 12 },
        formatter: (p: any) => `${p[0].name}: <b>${Number(p[0].value).toLocaleString()} km</b>`
      },
      xAxis: {
        type: 'category', data: d.labels,
        axisLine: { lineStyle: { color: cc.axisColor } }, axisTick: { show: false },
        axisLabel: { color: cc.axisLabel, fontSize: 11 }
      },
      yAxis: {
        type: 'value', axisLine: { show: false }, axisTick: { show: false },
        splitLine: { lineStyle: { color: cc.splitLine } },
        axisLabel: { color: cc.axisLabel, fontSize: 11 }
      },
      series: [{
        type: 'line', data: d.values, smooth: true, symbolSize: 5, symbol: 'circle',
        lineStyle: { color: '#10B981', width: 2.5 },
        itemStyle: { color: '#10B981', borderColor: cc.pieBorder, borderWidth: 2 },
        areaStyle: { color: { type:'linear', x:0, y:0, x2:0, y2:1, colorStops:[{offset:0,color:'rgba(16,185,129,0.22)'},{offset:1,color:'rgba(16,185,129,0.01)'}] } }
      }]
    };
  });
}
