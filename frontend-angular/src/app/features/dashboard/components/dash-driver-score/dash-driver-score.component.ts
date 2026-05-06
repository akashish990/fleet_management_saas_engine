import { Component, ChangeDetectionStrategy, computed, inject, Input } from '@angular/core';
import { CommonModule } from '@angular/common';
import { NgxEchartsDirective } from 'ngx-echarts';
import { ThemeService } from '@core/services/theme.service';
import type { EChartsOption } from 'echarts';

@Component({
  selector: 'app-dash-driver-score',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [CommonModule, NgxEchartsDirective],
  template: `
    <div class="card">
      <div class="card-hdr">
        <div class="card-hdr-left">
          <div class="card-icon-sm">
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none"><path d="M12 20V10M18 20V4M6 20v-4" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>
          </div>
          <span class="card-title">Driver Score Distribution</span>
        </div>
      </div>
      <div class="chart-wrap">
        <div echarts [options]="chartOptions()" class="chart"></div>
        <div class="center-lbl">
          <div class="center-val">{{ totalDrivers }}</div>
          <div class="center-sub">Drivers</div>
        </div>
      </div>
      <div class="legend">
        @for (item of legend; track item.label) {
          <div class="legend-item">
            <span class="legend-dot" [style.background]="item.color"></span>
            <span class="legend-label">{{ item.label }}</span>
            <span class="legend-range">{{ item.range }}</span>
            <span class="legend-count" [style.color]="item.color">{{ item.count }}</span>
          </div>
        }
      </div>
    </div>
  `,
  styles: [`
    .card { background:var(--bg-card);border-radius:12px;border:1px solid var(--border-subtle);padding:14px 16px;height:100%;display:flex;flex-direction:column;overflow:hidden;backdrop-filter:var(--card-backdrop);box-shadow:var(--card-shadow); }
    .card-hdr { display:flex;align-items:center;justify-content:space-between;margin-bottom:4px;flex-shrink:0; }
    .card-hdr-left { display:flex;align-items:center;gap:8px; }
    .card-icon-sm { width:26px;height:26px;border-radius:7px;background:rgba(16,185,129,0.15);color:#34D399;display:flex;align-items:center;justify-content:center;flex-shrink:0; }
    .card-title { font-weight:600;font-size:14px;color:var(--text-primary); }
    .chart-wrap { position:relative;flex:1;min-height:150px; }
    .chart { width:100%;height:100%;min-height:150px; }
    .center-lbl { position:absolute;top:50%;left:50%;transform:translate(-50%,-50%);text-align:center;pointer-events:none; }
    .center-val { font-size:22px;font-weight:700;color:var(--text-primary);line-height:1; }
    .center-sub { font-size:10px;color:var(--text-muted); }
    .legend { display:grid;grid-template-columns:1fr 1fr;gap:5px 12px;flex-shrink:0; }
    .legend-item { display:flex;align-items:center;gap:6px; }
    .legend-dot { width:7px;height:7px;border-radius:50%;flex-shrink:0; }
    .legend-label { font-size:11px;font-weight:500;color:var(--text-secondary); }
    .legend-range { font-size:10px;color:var(--text-muted);flex:1; }
    .legend-count { font-size:12px;font-weight:700; }
  `]
})
export class DashDriverScoreComponent {
  private readonly themeService = inject(ThemeService);

  @Input() legendData: { label: string; range: string; count: number; color: string }[] | null = null;

  private fallbackLegend = [
    { label: 'Excellent', range: '80-100', count: 32, color: '#10B981' },
    { label: 'Good',      range: '60-80',  count: 58, color: '#4F46E5' },
    { label: 'Average',   range: '40-60',  count: 24, color: '#F59E0B' },
    { label: 'Poor',      range: '0-40',   count: 10, color: '#EF4444' },
  ];

  get legend() {
    return this.legendData?.some(i => i.count > 0) ? this.legendData : this.fallbackLegend;
  }

  get totalDrivers(): number { return this.legend.reduce((sum, i) => sum + i.count, 0); }

  chartOptions = computed<EChartsOption>(() => {
    const cc = this.themeService.chartColors();
    return {
      backgroundColor: 'transparent',
      tooltip: {
        trigger: 'item', formatter: '{b}: {c} ({d}%)',
        backgroundColor: cc.tooltipBg, borderColor: cc.tooltipBorder,
        textStyle: { color: cc.tooltipText, fontSize: 12 }
      },
      series: [{
        type: 'pie', radius: ['52%', '78%'], center: ['50%', '50%'],
        data: this.legend.map(i => ({ value: i.count, name: i.label, itemStyle: { color: i.color } })),
        label: { show: false },
        itemStyle: { borderRadius: 4, borderWidth: 2, borderColor: cc.pieBorder }
      }]
    };
  });
}
