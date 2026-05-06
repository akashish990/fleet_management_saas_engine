import { Component, Input, OnChanges, ChangeDetectionStrategy, computed, signal, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { NgxEchartsDirective } from 'ngx-echarts';
import { FleetStatus } from '@core/models/dashboard.model';
import { ThemeService } from '@core/services/theme.service';
import type { EChartsOption } from 'echarts';

@Component({
  selector: 'app-dash-fleet-status',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [CommonModule, NgxEchartsDirective],
  template: `
    <div class="card">
      <div class="card-hdr">
        <div class="card-hdr-left">
          <div class="card-icon-sm">
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none"><circle cx="12" cy="12" r="3" stroke="currentColor" stroke-width="2"/><path d="M12 1v4M12 19v4M4.22 4.22l2.83 2.83M16.95 16.95l2.83 2.83M1 12h4M19 12h4M4.22 19.78l2.83-2.83M16.95 7.05l2.83-2.83" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/></svg>
          </div>
          <span class="card-title">Fleet Status</span>
        </div>
        <span class="card-total">{{ total() }} Vehicles</span>
      </div>
      <div echarts [options]="chartOptions()" class="chart"></div>
      <div class="legend">
        @for (item of legendItems(); track item.name) {
          <div class="legend-row">
            <span class="legend-dot" [style.background]="item.color"></span>
            <span class="legend-name">{{ item.name }}</span>
            <span class="legend-count">{{ item.value }}</span>
            <span class="legend-pct" [style.color]="item.color">{{ item.pct }}%</span>
          </div>
        }
      </div>
    </div>
  `,
  styles: [`
    .card { background:var(--bg-card);border-radius:12px;border:1px solid var(--border-subtle);height:100%;display:flex;flex-direction:column;padding:14px 16px;overflow:hidden;backdrop-filter:var(--card-backdrop);box-shadow:var(--card-shadow); }
    .card-hdr { display:flex;align-items:center;justify-content:space-between;margin-bottom:4px;flex-shrink:0; }
    .card-hdr-left { display:flex;align-items:center;gap:8px; }
    .card-icon-sm { width:26px;height:26px;border-radius:7px;background:rgba(16,185,129,0.15);color:#34D399;display:flex;align-items:center;justify-content:center;flex-shrink:0; }
    .card-title { font-weight:600;font-size:14px;color:var(--text-primary); }
    .card-total { font-size:11px;color:var(--text-disabled);font-weight:500; }
    .chart { flex:1;min-height:0; }
    .legend { display:grid;grid-template-columns:1fr 1fr;gap:6px 12px;flex-shrink:0; }
    .legend-row { display:flex;align-items:center;gap:6px; }
    .legend-dot { width:7px;height:7px;border-radius:50%;flex-shrink:0; }
    .legend-name { font-size:11px;color:var(--text-muted);flex:1; }
    .legend-count { font-size:11px;font-weight:600;color:var(--text-tertiary); }
    .legend-pct { font-size:10px;font-weight:600;min-width:34px;text-align:right; }
  `]
})
export class DashFleetStatusComponent implements OnChanges {
  @Input() fleetStatus: FleetStatus | null = null;

  private readonly themeService = inject(ThemeService);
  private readonly _s = signal<FleetStatus>({ running: 952, idle: 180, stopped: 78, offline: 35 });

  ngOnChanges(): void { if (this.fleetStatus) this._s.set(this.fleetStatus); }

  total = computed(() => { const s = this._s(); return s.running + s.idle + s.stopped + s.offline; });

  legendItems = computed(() => {
    const s = this._s(); const t = this.total() || 1;
    return [
      { name: 'Moving',  value: s.running, color: '#10B981', pct: ((s.running/t)*100).toFixed(1) },
      { name: 'Idle',    value: s.idle,    color: '#F59E0B', pct: ((s.idle/t)*100).toFixed(1) },
      { name: 'Stopped', value: s.stopped, color: '#EF4444', pct: ((s.stopped/t)*100).toFixed(1) },
      { name: 'Offline', value: s.offline, color: '#64748B', pct: ((s.offline/t)*100).toFixed(1) },
    ];
  });

  chartOptions = computed<EChartsOption>(() => {
    const s = this._s();
    const cc = this.themeService.chartColors();
    return {
      backgroundColor: 'transparent',
      tooltip: {
        trigger: 'item', formatter: '{b}: {c} ({d}%)',
        backgroundColor: cc.tooltipBg, borderColor: cc.tooltipBorder,
        textStyle: { color: cc.tooltipText, fontSize: 12 }
      },
      series: [{
        type: 'pie', radius: ['56%', '78%'], center: ['50%', '48%'],
        avoidLabelOverlap: false,
        label: {
          show: true, position: 'center',
          formatter: () => `{v|${this.total()}}\n{l|Total}`,
          rich: {
            v: { fontSize: 26, fontWeight: 700, color: cc.labelPrimary, lineHeight: 34 },
            l: { fontSize: 11, color: cc.labelMuted, lineHeight: 16 }
          }
        },
        emphasis: { scale: true, scaleSize: 4 },
        data: [
          { value: s.running, name: 'Moving',  itemStyle: { color: '#10B981' } },
          { value: s.idle,    name: 'Idle',    itemStyle: { color: '#F59E0B' } },
          { value: s.stopped, name: 'Stopped', itemStyle: { color: '#EF4444' } },
          { value: s.offline, name: 'Offline', itemStyle: { color: '#64748B' } },
        ],
        itemStyle: { borderRadius: 4, borderWidth: 2, borderColor: cc.pieBorder }
      }]
    };
  });
}
