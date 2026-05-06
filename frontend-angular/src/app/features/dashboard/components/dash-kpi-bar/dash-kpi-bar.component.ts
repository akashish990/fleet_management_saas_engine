import { Component, Input, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { DashboardStats, DashboardAnalytics } from '@core/models/dashboard.model';

interface KpiCard {
  label: string;
  value: string | number;
  sub?: string;
  trend?: number;
  trendLabel: string;
  accentColor: string;
  iconColor: string;
  iconBg: string;
  sparkColor: string;
}

@Component({
  selector: 'app-dash-kpi-bar',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [CommonModule],
  template: `
    <div class="kpi-bar">
      @for (card of cards; track card.label) {
        <div class="kpi-card" [style.border-top]="'3px solid ' + card.accentColor">
          <div class="kpi-top">
            <span class="kpi-label">{{ card.label }}</span>
            <div class="kpi-icon" [style.background]="card.iconBg" [style.color]="card.iconColor">
              <ng-container [ngSwitch]="card.label">
                <ng-container *ngSwitchCase="'Total Vehicles'">
                  <svg width="18" height="18" viewBox="0 0 24 24" fill="none"><path d="M1 9h22M5 4h14a2 2 0 012 2v10a2 2 0 01-2 2H5a2 2 0 01-2-2V6a2 2 0 012-2z" stroke="currentColor" stroke-width="1.8" stroke-linejoin="round"/><circle cx="7.5" cy="18" r="2" stroke="currentColor" stroke-width="1.5"/><circle cx="16.5" cy="18" r="2" stroke="currentColor" stroke-width="1.5"/></svg>
                </ng-container>
                <ng-container *ngSwitchCase="'Active Vehicles'">
                  <svg width="18" height="18" viewBox="0 0 24 24" fill="none"><path d="M22 12h-4l-3 9L9 3l-3 9H2" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/></svg>
                </ng-container>
                <ng-container *ngSwitchCase="'Total Distance'">
                  <svg width="18" height="18" viewBox="0 0 24 24" fill="none"><path d="M3 12h18M15 6l6 6-6 6" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/></svg>
                </ng-container>
                <ng-container *ngSwitchCase="'Fuel Consumed'">
                  <svg width="18" height="18" viewBox="0 0 24 24" fill="none"><path d="M3 22V6a2 2 0 012-2h8a2 2 0 012 2v16M14 10h2a2 2 0 012 2v4a2 2 0 002 2" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/><path d="M3 22h12" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/><rect x="6" y="10" width="5" height="4" rx="1" stroke="currentColor" stroke-width="1.5"/></svg>
                </ng-container>
                <ng-container *ngSwitchCase="'Active Alerts'">
                  <svg width="18" height="18" viewBox="0 0 24 24" fill="none"><path d="M18 8A6 6 0 006 8c0 7-3 9-3 9h18s-3-2-3-9M13.73 21a2 2 0 01-3.46 0" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/></svg>
                </ng-container>
                <ng-container *ngSwitchDefault>
                  <svg width="18" height="18" viewBox="0 0 24 24" fill="none"><rect x="3" y="4" width="18" height="18" rx="2" stroke="currentColor" stroke-width="1.8"/><path d="M16 2v4M8 2v4M3 10h18" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/></svg>
                </ng-container>
              </ng-container>
            </div>
          </div>
          <div class="kpi-value">{{ card.value }}</div>
          @if (card.sub) { <div class="kpi-sub">{{ card.sub }}</div> }
          @if (card.trend !== undefined) {
            <div class="kpi-trend" [class.kpi-trend-up]="card.trend >= 0" [class.kpi-trend-down]="card.trend < 0">
              <svg width="10" height="10" viewBox="0 0 24 24" fill="none">
                <path [attr.d]="card.trend >= 0 ? 'M18 15l-6-6-6 6' : 'M6 9l6 6 6-6'" stroke="currentColor" stroke-width="2.5" stroke-linecap="round"/>
              </svg>
              {{ card.trend >= 0 ? '+' : '' }}{{ card.trend }}% {{ card.trendLabel }}
            </div>
          }
          <div class="kpi-spark">
            <svg viewBox="0 0 80 28" fill="none" preserveAspectRatio="none" style="width:100%;height:24px">
              <polyline [attr.points]="spark(card.trend ?? 5)" stroke-width="1.5" fill="none" stroke-linecap="round" stroke-linejoin="round" [attr.stroke]="card.sparkColor"/>
            </svg>
          </div>
        </div>
      }
    </div>
  `,
  styles: [`
    .kpi-bar {
      display: grid;
      grid-template-columns: repeat(6, 1fr);
      gap: 14px;
    }
    @media (max-width: 1400px) { .kpi-bar { grid-template-columns: repeat(3, 1fr); } }
    @media (max-width: 768px)  { .kpi-bar { grid-template-columns: repeat(2, 1fr); } }

    .kpi-card {
      background: var(--bg-card);
      border-radius: 12px;
      padding: 14px 16px 10px;
      border: 1px solid var(--border-subtle);
      border-top-width: 3px;
      display: flex;
      flex-direction: column;
      gap: 4px;
      cursor: pointer;
      transition: transform 0.18s, box-shadow 0.18s, background 0.3s;
      backdrop-filter: var(--card-backdrop);
      box-shadow: var(--card-shadow);
    }
    .kpi-card:hover {
      transform: translateY(-2px);
      box-shadow: var(--card-shadow-hover);
    }
    .kpi-top { display:flex;align-items:center;justify-content:space-between;margin-bottom:2px; }
    .kpi-label { font-size:11px;color:var(--text-muted);font-weight:600;text-transform:uppercase;letter-spacing:0.4px; }
    .kpi-icon { width:36px;height:36px;border-radius:50%;display:flex;align-items:center;justify-content:center;flex-shrink:0; }
    .kpi-value { font-size:24px;font-weight:700;color:var(--text-primary);line-height:1.15;letter-spacing:-0.5px; }
    .kpi-sub { font-size:11px;color:var(--text-disabled);margin-top:-2px; }
    .kpi-trend { display:inline-flex;align-items:center;gap:3px;font-size:11px;font-weight:600;padding:2px 7px;border-radius:99px;width:fit-content; }
    .kpi-trend-up   { background:rgba(16,185,129,0.12);color:#10B981; }
    .kpi-trend-down { background:rgba(239,68,68,0.12);color:#EF4444; }
    .kpi-spark { margin-top:4px;opacity:0.7; }
  `]
})
export class DashKpiBarComponent {
  @Input() stats: DashboardStats | null = null;
  @Input() analytics: DashboardAnalytics | null = null;

  get cards(): KpiCard[] {
    const s = this.stats;
    const a = this.analytics;
    const totalFuel = a?.daily_stats?.reduce((t, d) => t + (d.fuel_consumed ?? 0), 0) ?? 0;
    const totalDist = a?.daily_stats?.reduce((t, d) => t + (d.distance ?? 0), 0) ?? 0;
    const total = s?.total_vehicles ?? 0;
    const active = s?.online_vehicles ?? s?.vehicles_online ?? 0;
    const activePct = total > 0 ? Math.min(100, Math.round((active / total) * 100)) : 0;

    return [
      {
        label: 'Total Vehicles', value: total.toLocaleString(),
        trend: s?.total_vehicles_trend ?? 8.5, trendLabel: 'vs last week',
        accentColor: '#4F46E5', iconColor: '#818CF8', iconBg: 'rgba(79,70,229,0.2)', sparkColor: '#4F46E5'
      },
      {
        label: 'Active Vehicles', value: active.toLocaleString(),
        sub: `${activePct}% of total`, trend: s?.online_vehicles_trend ?? 5.2, trendLabel: 'vs last week',
        accentColor: '#10B981', iconColor: '#34D399', iconBg: 'rgba(16,185,129,0.2)', sparkColor: '#10B981'
      },
      {
        label: 'Total Distance', value: `${totalDist.toLocaleString()} km`,
        trend: 12.4, trendLabel: 'vs last week',
        accentColor: '#8B5CF6', iconColor: '#A78BFA', iconBg: 'rgba(139,92,246,0.2)', sparkColor: '#8B5CF6'
      },
      {
        label: 'Fuel Consumed', value: `${totalFuel.toLocaleString()} L`,
        trend: 4.3, trendLabel: 'vs last week',
        accentColor: '#EF4444', iconColor: '#FCA5A5', iconBg: 'rgba(239,68,68,0.2)', sparkColor: '#EF4444'
      },
      {
        label: 'Active Alerts', value: s?.unread_alerts ?? s?.alerts_unread ?? 0,
        trend: s?.unread_alerts_trend ?? 15.6, trendLabel: 'vs yesterday',
        accentColor: '#F59E0B', iconColor: '#FCD34D', iconBg: 'rgba(245,158,11,0.2)', sparkColor: '#F59E0B'
      },
      {
        label: 'Maintenance Due', value: a?.mini_stats?.maintenance_due ?? 0,
        trend: 13.3, trendLabel: 'vs last week',
        accentColor: '#0EA5E9', iconColor: '#67E8F9', iconBg: 'rgba(14,165,233,0.2)', sparkColor: '#0EA5E9'
      }
    ];
  }

  spark(trend: number): string {
    const up   = [24, 20, 22, 16, 20, 13, 16, 10, 12, 8, 10, 6, 8, 4];
    const down = [4, 8, 6, 12, 8, 15, 11, 18, 14, 20, 16, 22, 18, 24];
    const pts  = trend >= 0 ? up : down;
    return pts.map((y, i) => `${i * 6},${y}`).join(' ');
  }
}
