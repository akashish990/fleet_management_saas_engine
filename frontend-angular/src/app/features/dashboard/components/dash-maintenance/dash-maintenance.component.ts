import { Component, Input, ChangeDetectionStrategy, computed, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { NgxEchartsDirective } from 'ngx-echarts';
import { ThemeService } from '@core/services/theme.service';
import type { EChartsOption } from 'echarts';

interface MaintenanceStats { completed: number; inProgress: number; dueSoon: number; overdue: number; }

@Component({
  selector: 'app-dash-maintenance',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [CommonModule, NgxEchartsDirective],
  template: `
    <div class="card">
      <div class="card-hdr">
        <div class="card-hdr-left">
          <div class="card-icon-sm">
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none"><path d="M14.7 6.3a1 1 0 000 1.4l1.6 1.6a1 1 0 001.4 0l3.77-3.77a6 6 0 01-7.94 7.94l-6.91 6.91a2.12 2.12 0 01-3-3l6.91-6.91a6 6 0 017.94-7.94l-3.76 3.76z" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/></svg>
          </div>
          <span class="card-title">Maintenance</span>
        </div>
      </div>
      <div class="chart-wrap">
        <div echarts [options]="chartOptions()" class="chart"></div>
        <div class="center">
          <div class="center-val">{{ total }}</div>
          <div class="center-lbl">Tasks</div>
        </div>
      </div>
      <div class="legend">
        @for (item of legendItems; track item.label) {
          <div class="legend-row">
            <span class="legend-dot" [style.background]="item.color"></span>
            <span class="legend-label">{{ item.label }}</span>
            <span class="legend-count" [style.color]="item.color">{{ item.count }}</span>
            <span class="legend-pct">({{ pct(item.count) }}%)</span>
          </div>
        }
      </div>
    </div>
  `,
  styles: [`
    .card { background:var(--bg-card);border-radius:12px;border:1px solid var(--border-subtle);padding:14px 16px;height:100%;display:flex;flex-direction:column;overflow:hidden;backdrop-filter:var(--card-backdrop);box-shadow:var(--card-shadow); }
    .card-hdr { display:flex;align-items:center;justify-content:space-between;margin-bottom:4px;flex-shrink:0;gap:6px;min-width:0; }
    .card-hdr-left { display:flex;align-items:center;gap:8px;min-width:0;flex:1; }
    .card-icon-sm { width:26px;height:26px;border-radius:7px;background:rgba(239,68,68,0.15);color:#FCA5A5;display:flex;align-items:center;justify-content:center;flex-shrink:0; }
    .card-title { font-weight:600;font-size:13px;color:var(--text-primary);white-space:nowrap;overflow:hidden;text-overflow:ellipsis; }
    .chart-wrap { position:relative;flex:1;min-height:150px; }
    .chart { width:100%;height:100%;min-height:150px; }
    .center { position:absolute;top:50%;left:50%;transform:translate(-50%,-50%);text-align:center;pointer-events:none; }
    .center-val { font-size:26px;font-weight:700;color:var(--text-primary);line-height:1; }
    .center-lbl { font-size:11px;color:var(--text-muted); }
    .legend { display:flex;flex-direction:column;gap:5px;flex-shrink:0; }
    .legend-row { display:flex;align-items:center;gap:7px; }
    .legend-dot { width:7px;height:7px;border-radius:50%;flex-shrink:0; }
    .legend-label { font-size:11px;color:var(--text-tertiary);flex:1; }
    .legend-count { font-size:11px;font-weight:700; }
    .legend-pct { font-size:10px;color:var(--text-muted); }
  `]
})
export class DashMaintenanceComponent {
  @Input() data: MaintenanceStats | null = null;

  private readonly themeService = inject(ThemeService);

  private get _d(): MaintenanceStats {
    return this.data ?? { completed: 18, inProgress: 6, dueSoon: 7, overdue: 3 };
  }

  get total(): number { const d = this._d; return d.completed + d.inProgress + d.dueSoon + d.overdue; }

  get legendItems() {
    const d = this._d;
    return [
      { label: 'Completed',   count: d.completed,  color: '#10B981' },
      { label: 'In Progress', count: d.inProgress, color: '#4F46E5' },
      { label: 'Due Soon',    count: d.dueSoon,    color: '#F59E0B' },
      { label: 'Overdue',     count: d.overdue,    color: '#EF4444' },
    ];
  }

  pct(count: number): string { return ((count / (this.total || 1)) * 100).toFixed(0); }

  chartOptions = computed<EChartsOption>(() => {
    const d = this._d;
    const cc = this.themeService.chartColors();
    return {
      backgroundColor: 'transparent',
      tooltip: {
        trigger: 'item', formatter: '{b}: {c} ({d}%)',
        backgroundColor: cc.tooltipBg, borderColor: cc.tooltipBorder,
        textStyle: { color: cc.tooltipText, fontSize: 12 }
      },
      series: [{
        type: 'pie', radius: ['52%', '76%'], center: ['50%', '50%'],
        data: [
          { value: d.completed,  name: 'Completed',   itemStyle: { color: '#10B981' } },
          { value: d.inProgress, name: 'In Progress',  itemStyle: { color: '#4F46E5' } },
          { value: d.dueSoon,    name: 'Due Soon',     itemStyle: { color: '#F59E0B' } },
          { value: d.overdue,    name: 'Overdue',      itemStyle: { color: '#EF4444' } },
        ],
        label: { show: false },
        itemStyle: { borderRadius: 4, borderWidth: 2, borderColor: cc.pieBorder }
      }]
    };
  });
}
