import { Component, Input, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';

interface TopVehicle { rank: number; id: string; kmpl: number; }

const MOCK: TopVehicle[] = [
  { rank: 1, id: 'KA01AB1234', kmpl: 12.4 },
  { rank: 2, id: 'KA03CD5678', kmpl: 11.8 },
  { rank: 3, id: 'KA02EF3456', kmpl: 10.9 },
  { rank: 4, id: 'KA06GH6789', kmpl:  9.7 },
  { rank: 5, id: 'KA04IJ9012', kmpl:  8.6 },
];

@Component({
  selector: 'app-dash-top-vehicles',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [CommonModule],
  template: `
    <div class="card">
      <div class="card-hdr">
        <div class="card-hdr-left">
          <div class="card-icon-sm">
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none"><path d="M12 2l3.09 6.26L22 9.27l-5 4.87 1.18 6.88L12 17.77l-6.18 3.25L7 14.14 2 9.27l6.91-1.01L12 2z" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/></svg>
          </div>
          <span class="card-title">Top Vehicles by Mileage</span>
        </div>
      </div>
      <div class="list">
        @for (v of displayData; track v.rank) {
          <div class="v-row">
            <span class="v-rank" [class]="'v-rank-' + v.rank">{{ v.rank }}</span>
            <span class="v-id">{{ v.id }}</span>
            <div class="v-bar-wrap">
              <div class="v-bar" [style.width.%]="(v.kmpl / maxKmpl) * 100"></div>
            </div>
            <span class="v-val">{{ v.kmpl }} km/l</span>
          </div>
        }
      </div>
      <a class="view-link">View full report →</a>
    </div>
  `,
  styles: [`
    .card { background:var(--bg-card);border-radius:12px;border:1px solid var(--border-subtle);padding:14px 16px;height:100%;display:flex;flex-direction:column;overflow:hidden;backdrop-filter:var(--card-backdrop);box-shadow:var(--card-shadow); }
    .card-hdr { display:flex;align-items:center;justify-content:space-between;margin-bottom:12px;flex-shrink:0; }
    .card-hdr-left { display:flex;align-items:center;gap:8px; }
    .card-icon-sm { width:26px;height:26px;border-radius:7px;background:rgba(245,158,11,0.15);color:#FCD34D;display:flex;align-items:center;justify-content:center;flex-shrink:0; }
    .card-title { font-weight:600;font-size:14px;color:var(--text-primary); }
    .list { display:flex;flex-direction:column;gap:11px;flex:1;overflow-y:auto;min-height:0; }
    .v-row { display:flex;align-items:center;gap:10px;flex-shrink:0; }
    .v-rank { width:22px;height:22px;border-radius:6px;display:flex;align-items:center;justify-content:center;font-size:11px;font-weight:700;flex-shrink:0;background:var(--border-subtle);color:var(--text-muted); }
    .v-rank-1 { background:rgba(245,158,11,0.18);color:#F59E0B; }
    .v-rank-2 { background:rgba(148,163,184,0.14);color:var(--text-tertiary); }
    .v-rank-3 { background:rgba(180,83,9,0.14);color:#B45309; }
    .v-id { font-size:12px;font-weight:500;color:var(--text-secondary);width:96px;flex-shrink:0; }
    .v-bar-wrap { flex:1;height:5px;background:var(--border-subtle);border-radius:99px;overflow:hidden; }
    .v-bar { height:100%;background:linear-gradient(90deg,#4F46E5,#7C3AED);border-radius:99px;transition:width 0.6s ease; }
    .v-val { font-size:12px;font-weight:600;color:var(--text-tertiary);width:58px;text-align:right;flex-shrink:0; }
    .view-link { margin-top:10px;font-size:12px;color:#6366F1;cursor:pointer;text-align:center;display:block;padding-top:8px;border-top:1px solid var(--border-subtle);flex-shrink:0; }
    .view-link:hover { text-decoration:underline; }
  `]
})
export class DashTopVehiclesComponent {
  @Input() topVehicles: TopVehicle[] | null = null;
  get displayData(): TopVehicle[] { return this.topVehicles === null ? MOCK : this.topVehicles; }
  get maxKmpl(): number { return Math.max(...this.displayData.map(v => v.kmpl), 15); }
}
