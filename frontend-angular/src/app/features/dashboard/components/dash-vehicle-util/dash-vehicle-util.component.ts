import { Component, Input, OnChanges, ChangeDetectionStrategy, computed, signal, inject } from '@angular/core';
import { CommonModule } from '@angular/common';
import { NgxEchartsDirective } from 'ngx-echarts';
import { FleetStatus } from '@core/models/dashboard.model';
import { ThemeService } from '@core/services/theme.service';
import type { EChartsOption } from 'echarts';

@Component({
  selector: 'app-dash-vehicle-util',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [CommonModule, NgxEchartsDirective],
  template: `
    <div class="card">
      <div class="card-hdr">
        <div class="card-hdr-left">
          <div class="card-icon-sm">
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none"><path d="M12 22c5.523 0 10-4.477 10-10S17.523 2 12 2 2 6.477 2 12s4.477 10 10 10z" stroke="currentColor" stroke-width="1.8"/><path d="M12 6v6l4 2" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/></svg>
          </div>
          <span class="card-title">Vehicle Utilization</span>
        </div>
      </div>
      <div class="util-big">
        <span class="util-pct">{{ utilRate() }}%</span>
        <span class="util-trend">↑ 6.8% vs last week</span>
      </div>
      <div echarts [options]="chartOptions()" class="chart"></div>
      <div class="items">
        @for (item of items(); track item.label) {
          <div class="item-row">
            <span class="item-dot" [style.background]="item.color"></span>
            <span class="item-label">{{ item.label }}</span>
            <span class="item-pct" [style.color]="item.color">{{ item.pct }}%</span>
          </div>
        }
      </div>
    </div>
  `,
  styles: [`
    .card { background:var(--bg-card);border-radius:12px;border:1px solid var(--border-subtle);padding:14px 16px;height:100%;display:flex;flex-direction:column;overflow:hidden;backdrop-filter:var(--card-backdrop);box-shadow:var(--card-shadow); }
    .card-hdr { display:flex;align-items:center;justify-content:space-between;margin-bottom:2px;flex-shrink:0; }
    .card-hdr-left { display:flex;align-items:center;gap:8px; }
    .card-icon-sm { width:26px;height:26px;border-radius:7px;background:rgba(245,158,11,0.15);color:#FCD34D;display:flex;align-items:center;justify-content:center;flex-shrink:0; }
    .card-title { font-weight:600;font-size:14px;color:var(--text-primary); }
    .util-big { display:flex;align-items:baseline;gap:8px;flex-shrink:0; }
    .util-pct { font-size:30px;font-weight:700;color:var(--text-primary);letter-spacing:-1px; }
    .util-trend { font-size:11px;color:#10B981;font-weight:500; }
    .chart { flex:1;min-height:0; }
    .items { display:flex;flex-direction:column;gap:5px;flex-shrink:0; }
    .item-row { display:flex;align-items:center;gap:8px; }
    .item-dot { width:7px;height:7px;border-radius:50%;flex-shrink:0; }
    .item-label { font-size:11px;color:var(--text-muted);flex:1; }
    .item-pct { font-size:11px;font-weight:600; }
  `]
})
export class DashVehicleUtilComponent implements OnChanges {
  @Input() fleetStatus: FleetStatus | null = null;

  private readonly themeService = inject(ThemeService);
  private readonly _s = signal<FleetStatus>({ running: 952, idle: 180, stopped: 78, offline: 35 });
  ngOnChanges(): void { if (this.fleetStatus) this._s.set(this.fleetStatus); }
  private total = () => { const s = this._s(); return s.running + s.idle + s.stopped + s.offline || 1; };
  utilRate = computed(() => ((this._s().running / this.total()) * 100).toFixed(1));

  items = computed(() => {
    const s = this._s(); const t = this.total();
    return [
      { label: 'Moving',  color: '#10B981', pct: ((s.running/t)*100).toFixed(1) },
      { label: 'Idle',    color: '#F59E0B', pct: ((s.idle/t)*100).toFixed(1) },
      { label: 'Stopped', color: '#EF4444', pct: ((s.stopped/t)*100).toFixed(1) },
      { label: 'Offline', color: '#64748B', pct: ((s.offline/t)*100).toFixed(1) },
    ];
  });

  chartOptions = computed<EChartsOption>(() => {
    const s = this._s();
    const cc = this.themeService.chartColors();
    return {
      backgroundColor: 'transparent',
      tooltip: { show: false },
      series: [{
        type: 'pie', radius: ['62%', '82%'], center: ['50%', '50%'],
        data: [
          { value: s.running, name: 'Moving',  itemStyle: { color: '#10B981' } },
          { value: s.idle,    name: 'Idle',    itemStyle: { color: '#F59E0B' } },
          { value: s.stopped, name: 'Stopped', itemStyle: { color: '#EF4444' } },
          { value: s.offline, name: 'Offline', itemStyle: { color: '#334155' } },
        ],
        label: {
          show: true, position: 'center',
          formatter: () => `{v|${this.utilRate()}%}`,
          rich: { v: { fontSize: 16, fontWeight: 700, color: cc.labelPrimary } }
        },
        itemStyle: { borderRadius: 3, borderWidth: 2, borderColor: cc.pieBorder }
      }]
    };
  });
}
