import { Component, ChangeDetectionStrategy, computed, inject, Input } from '@angular/core';
import { CommonModule } from '@angular/common';
import { NgxEchartsDirective } from 'ngx-echarts';
import { ThemeService } from '@core/services/theme.service';
import type { EChartsOption } from 'echarts';

interface CostModel {
  total: number;
  trend?: number;
  series: { label: string; value: number }[];
  breakdown: { label: string; value: number; color: string }[];
}

@Component({
  selector: 'app-dash-cost-chart',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [CommonModule, NgxEchartsDirective],
  template: `
    <div class="card">
      <div class="card-hdr">
        <div class="card-hdr-left">
          <div class="card-icon-sm">
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none"><path d="M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2z" stroke="currentColor" stroke-width="1.8"/><path d="M15 9H9.5a2.5 2.5 0 000 5H12a2.5 2.5 0 010 5H9M12 7v2M12 17v2" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/></svg>
          </div>
          <span class="card-title">Cost Overview</span>
        </div>
        <span class="period-chip">API</span>
      </div>
      <div class="card-val-row">
        <span class="rupee">₹</span>
        <span class="amount">{{ model.total | number:'1.0-0' }}</span>
        <span class="trend-up">{{ (model.trend || 0) >= 0 ? '↑' : '↓' }} {{ model.trend || 0 }}% vs selected period</span>
      </div>
      <div echarts [options]="chartOptions()" class="chart"></div>
      <div class="breakdown">
        @for (item of model.breakdown.slice(0, 4); track item.label) {
          <div class="bk-item">
            <span class="bk-dot" [style.background]="item.color"></span>
            <span class="bk-label">{{ item.label }}</span>
            <span class="bk-bar-wrap"><span class="bk-bar" [style.width.%]="pct(item.value)" [style.background]="item.color"></span></span>
            <span class="bk-val">₹{{ item.value | number:'1.0-0' }} <span class="bk-pct">({{ pct(item.value) }}%)</span></span>
          </div>
        }
      </div>
    </div>
  `,
  styles: [`
    .card { background:var(--bg-card);border-radius:12px;border:1px solid var(--border-subtle);padding:14px 16px;height:100%;display:flex;flex-direction:column;overflow:hidden;backdrop-filter:var(--card-backdrop);box-shadow:var(--card-shadow); }
    .card-hdr { display:flex;align-items:center;justify-content:space-between;margin-bottom:4px;flex-shrink:0;gap:6px;min-width:0; }
    .card-hdr-left { display:flex;align-items:center;gap:8px;min-width:0;flex:1; }
    .card-icon-sm { width:26px;height:26px;border-radius:7px;background:rgba(139,92,246,0.15);color:#A78BFA;display:flex;align-items:center;justify-content:center;flex-shrink:0; }
    .card-title { font-weight:600;font-size:13px;color:var(--text-primary);white-space:nowrap;overflow:hidden;text-overflow:ellipsis; }
    .period-chip { border:1px solid var(--border-subtle);border-radius:999px;padding:2px 8px;font-size:10px;color:var(--text-muted);background:var(--bg-card-elevated);font-weight:800; }
    .card-val-row { display:flex;align-items:baseline;gap:5px;flex-shrink:0;margin-bottom:2px;flex-wrap:wrap; }
    .rupee { font-size:13px;font-weight:600;color:var(--text-muted); }
    .amount { font-size:20px;font-weight:700;color:var(--text-primary);letter-spacing:-0.5px; }
    .trend-up { font-size:10px;color:#10B981;font-weight:500; }
    .chart { flex:1;min-height:90px; }
    .breakdown { display:flex;flex-direction:column;gap:5px;flex-shrink:0; }
    .bk-item { display:flex;align-items:center;gap:6px; }
    .bk-dot { width:7px;height:7px;border-radius:50%;flex-shrink:0; }
    .bk-label { font-size:10px;color:var(--text-tertiary);width:72px;flex-shrink:0;overflow:hidden;text-overflow:ellipsis;white-space:nowrap; }
    .bk-bar-wrap { flex:1;height:3px;background:var(--border-subtle);border-radius:99px;overflow:hidden; }
    .bk-bar { height:100%;border-radius:99px;display:block; }
    .bk-val { font-size:10px;color:var(--text-secondary);font-weight:500;white-space:nowrap;width:100px;text-align:right;flex-shrink:0; }
    .bk-pct { color:var(--text-muted); }
  `]
})
export class DashCostChartComponent {
  private readonly themeService = inject(ThemeService);
  @Input() data: CostModel | null = null;

  get model(): CostModel {
    return this.data ?? {
      total: 245600,
      trend: 6.4,
      series: [{ label: '1 May', value: 38000 }, { label: '15 May', value: 46000 }, { label: '29 May', value: 55000 }],
      breakdown: [
        { label: 'Fuel', value: 145600, color: '#4F46E5' },
        { label: 'Maintenance', value: 45200, color: '#10B981' },
        { label: 'Others', value: 54800, color: '#F59E0B' },
      ]
    };
  }

  pct(value: number): number {
    return this.model.total > 0 ? Math.round((value / this.model.total) * 100) : 0;
  }

  chartOptions = computed<EChartsOption>(() => {
    const cc = this.themeService.chartColors();
    const series = this.model.series.length ? this.model.series : [{ label: 'No data', value: 0 }];
    return {
      backgroundColor: 'transparent',
      grid: { left: 40, right: 10, top: 6, bottom: 20 },
      tooltip: {
        trigger: 'axis',
        backgroundColor: cc.tooltipBg, borderColor: cc.tooltipBorder,
        textStyle: { color: cc.tooltipText, fontSize: 12 },
        formatter: (p: any) => `${p[0].name}: <b>₹ ${Number(p[0].value).toLocaleString()}</b>`
      },
      xAxis: {
        type: 'category',
        data: series.map(i => i.label),
        axisLine: { lineStyle: { color: cc.axisColor } },
        axisTick: { show: false },
        axisLabel: { color: cc.axisLabel, fontSize: 10 }
      },
      yAxis: {
        type: 'value',
        axisLine: { show: false }, axisTick: { show: false },
        splitLine: { lineStyle: { color: cc.splitLine } },
        axisLabel: { color: cc.axisLabel, fontSize: 9, formatter: (v: number) => `₹${(v / 1000).toFixed(0)}K` }
      },
      series: [{
        type: 'line',
        data: series.map(i => i.value),
        smooth: true, symbolSize: 5,
        lineStyle: { color: '#8B5CF6', width: 2 },
        itemStyle: { color: '#8B5CF6', borderColor: cc.pieBorder, borderWidth: 2 },
        areaStyle: {
          color: {
            type: 'linear', x: 0, y: 0, x2: 0, y2: 1,
            colorStops: [
              { offset: 0, color: 'rgba(139,92,246,0.25)' },
              { offset: 1, color: 'rgba(139,92,246,0.01)' }
            ]
          }
        }
      }]
    };
  });
}
