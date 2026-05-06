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
  selector: 'app-dash-fuel-chart',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [CommonModule, NgxEchartsDirective],
  template: `
    <div class="card">
      <div class="card-hdr">
        <div class="card-hdr-left">
          <div class="card-icon-sm">
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none"><path d="M3 22V6a2 2 0 012-2h8a2 2 0 012 2v16M14 10h2a2 2 0 012 2v4a2 2 0 002 2" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/><path d="M3 22h12" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/><rect x="6" y="10" width="5" height="4" rx="1" stroke="currentColor" stroke-width="1.5"/></svg>
          </div>
          <div>
            <div class="card-label">Fuel Consumption</div>
            <div class="card-val">{{ totalFuel() | number:'1.0-0' }} L
              <span class="trend-up">↑ 4.3% vs last week</span>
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
    .card-icon-sm { width:26px;height:26px;border-radius:7px;background:rgba(79,70,229,0.15);color:#818CF8;display:flex;align-items:center;justify-content:center;flex-shrink:0;margin-top:2px; }
    .card-label { font-size:11px;color:var(--text-muted);font-weight:500;margin-bottom:1px; }
    .card-val { font-size:20px;font-weight:700;color:var(--text-primary);display:flex;align-items:baseline;gap:8px; }
    .trend-up { font-size:11px;color:#10B981;font-weight:500; }
    .chart { flex:1;min-height:0; }
  `]
})
export class DashFuelChartComponent implements OnChanges {
  @Input() dailyStats: DailyAnalytic[] | null = null;

  private readonly themeService = inject(ThemeService);
  private readonly _d = signal<{ labels: string[]; values: number[] }>({
    labels: ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'],
    values: [1200, 1050, 1380, 1250, 1310, 980, 1050]
  });

  ngOnChanges(): void {
    if (this.dailyStats?.length) {
      const hasFuel = this.dailyStats.some(d => (d.fuel_consumed ?? 0) > 0);
      this._d.set({
        labels: this.dailyStats.map(d => fmtDate(d.date)),
        values: hasFuel ? this.dailyStats.map(d => d.fuel_consumed ?? 0) : [1200,1050,1380,1250,1310,980,1050]
      });
    }
  }

  totalFuel = computed(() => this._d().values.reduce((a, b) => a + b, 0));

  chartOptions = computed<EChartsOption>(() => {
    const d = this._d();
    const cc = this.themeService.chartColors();
    return {
      backgroundColor: 'transparent',
      grid: { left: 44, right: 16, top: 8, bottom: 24 },
      tooltip: {
        trigger: 'axis', axisPointer: { type: 'shadow' },
        backgroundColor: cc.tooltipBg, borderColor: cc.tooltipBorder,
        textStyle: { color: cc.tooltipText, fontSize: 12 },
        formatter: (p: any) => `${p[0].name}: <b>${Number(p[0].value).toLocaleString()} L</b>`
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
        type: 'bar', data: d.values, barWidth: '55%',
        itemStyle: {
          color: { type:'linear', x:0, y:0, x2:0, y2:1, colorStops:[{offset:0,color:'#4F46E5'},{offset:1,color:'rgba(79,70,229,0.35)'}] },
          borderRadius: [4,4,0,0]
        },
        emphasis: { itemStyle: { color: { type:'linear', x:0, y:0, x2:0, y2:1, colorStops:[{offset:0,color:'#6366F1'},{offset:1,color:'rgba(99,102,241,0.5)'}] } } }
      }]
    };
  });
}
