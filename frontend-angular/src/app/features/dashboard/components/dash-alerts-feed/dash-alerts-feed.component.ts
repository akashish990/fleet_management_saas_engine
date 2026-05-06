import { Component, Input, Output, EventEmitter, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';
import { AlertNotification } from '@core/models/alert.model';

const MOCK_ALERTS: Partial<AlertNotification>[] = [
  { id: 1, type: 'speeding',      message: '112 km/h — MG Road, Bangalore',  severity: 'critical', is_read: false, created_at: new Date(Date.now()-120000).toISOString(),   vehicle: { id: 1, name: 'KA01AB1234', plate_number: 'KA01AB1234' } as any },
  { id: 2, type: 'geofence',      message: 'Outer Ring Road exit detected',   severity: 'high',    is_read: false, created_at: new Date(Date.now()-300000).toISOString(),   vehicle: { id: 2, name: 'KA03CD5678', plate_number: 'KA03CD5678' } as any },
  { id: 3, type: 'fuel',          message: 'Abnormal fuel drop — Whitefield', severity: 'high',    is_read: true,  created_at: new Date(Date.now()-600000).toISOString(),   vehicle: { id: 3, name: 'KA05EF9012', plate_number: 'KA05EF9012' } as any },
  { id: 4, type: 'maintenance',   message: 'Engine check required',           severity: 'medium',  is_read: true,  created_at: new Date(Date.now()-1800000).toISOString(),  vehicle: { id: 4, name: 'KA02GH3456', plate_number: 'KA02GH3456' } as any },
  { id: 5, type: 'harsh_braking', message: '3 events — Koramangala',          severity: 'critical',is_read: true,  created_at: new Date(Date.now()-2700000).toISOString(),  vehicle: { id: 5, name: 'KA01AB4321', plate_number: 'KA01AB4321' } as any },
  { id: 6, type: 'idle',          message: 'Idling > 30 min — Hebbal',        severity: 'medium',  is_read: true,  created_at: new Date(Date.now()-3600000).toISOString(),  vehicle: { id: 6, name: 'KA04CD7890', plate_number: 'KA04CD7890' } as any },
];

const ICON: Record<string, string> = {
  speeding:           `<svg width="14" height="14" viewBox="0 0 24 24" fill="none"><path d="M13 2L3 14h9l-1 8 10-12h-9l1-8z" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/></svg>`,
  geofence:           `<svg width="14" height="14" viewBox="0 0 24 24" fill="none"><path d="M12 2C8.13 2 5 5.13 5 9c0 5.25 7 13 7 13s7-7.75 7-13c0-3.87-3.13-7-7-7z" stroke="currentColor" stroke-width="1.8"/><circle cx="12" cy="9" r="2.5" fill="currentColor"/></svg>`,
  fuel:               `<svg width="14" height="14" viewBox="0 0 24 24" fill="none"><path d="M3 22V6a2 2 0 012-2h8a2 2 0 012 2v16M14 10h2a2 2 0 012 2v4a2 2 0 002 2" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/><path d="M3 22h12" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/><rect x="6" y="10" width="5" height="4" rx="1" stroke="currentColor" stroke-width="1.5"/></svg>`,
  maintenance:        `<svg width="14" height="14" viewBox="0 0 24 24" fill="none"><path d="M14.7 6.3a1 1 0 000 1.4l1.6 1.6a1 1 0 001.4 0l3.77-3.77a6 6 0 01-7.94 7.94l-6.91 6.91a2.12 2.12 0 01-3-3l6.91-6.91a6 6 0 017.94-7.94l-3.76 3.76z" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/></svg>`,
  harsh_braking:      `<svg width="14" height="14" viewBox="0 0 24 24" fill="none"><circle cx="12" cy="12" r="10" stroke="currentColor" stroke-width="1.8"/><path d="M12 8v5" stroke="currentColor" stroke-width="2" stroke-linecap="round"/><circle cx="12" cy="16" r="1" fill="currentColor"/></svg>`,
  harsh_acceleration: `<svg width="14" height="14" viewBox="0 0 24 24" fill="none"><path d="M13 2L3 14h9l-1 8 10-12h-9l1-8z" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"/></svg>`,
  idle:               `<svg width="14" height="14" viewBox="0 0 24 24" fill="none"><circle cx="12" cy="12" r="10" stroke="currentColor" stroke-width="1.8"/><path d="M12 8v4l3 3" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/></svg>`,
  custom:             `<svg width="14" height="14" viewBox="0 0 24 24" fill="none"><path d="M18 8A6 6 0 006 8c0 7-3 9-3 9h18s-3-2-3-9M13.73 21a2 2 0 01-3.46 0" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/></svg>`,
};

const SEV_COLOR: Record<string, string> = {
  critical: '#EF4444', high: '#F97316', medium: '#F59E0B', warning: '#EAB308', low: '#0EA5E9', info: '#6366F1',
};
const SEV_BG: Record<string, string> = {
  critical: 'rgba(239,68,68,0.14)', high: 'rgba(249,115,22,0.14)', medium: 'rgba(245,158,11,0.14)',
  warning: 'rgba(234,179,8,0.14)', low: 'rgba(14,165,233,0.14)', info: 'rgba(99,102,241,0.14)',
};

@Component({
  selector: 'app-dash-alerts-feed',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [CommonModule],
  template: `
    <div class="card">
      <div class="card-hdr">
        <div class="card-hdr-left">
          <div class="card-icon-sm" style="background:rgba(239,68,68,0.12);color:#EF4444">
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none"><path d="M18 8A6 6 0 006 8c0 7-3 9-3 9h18s-3-2-3-9M13.73 21a2 2 0 01-3.46 0" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>
          </div>
          <span class="card-hdr-title">Alerts</span>
          <span class="badge-count">{{ display.length }}</span>
        </div>
        <a class="card-hdr-link" (click)="viewAll.emit()">View all</a>
      </div>
      <div class="list">
        @for (a of display; track a.id) {
          <div class="row" [class.row-unread]="!a.is_read">
            <div class="row-icon" [style.background]="iconBg(a.severity||'')" [style.color]="iconColor(a.severity||'')" [innerHTML]="alertIcon(a.type||'')"></div>
            <div class="row-body">
              <div class="row-vehicle">{{ a.vehicle?.plate_number || 'Unknown' }}</div>
              <div class="row-msg">{{ a.message }}</div>
              <div class="row-time">{{ timeAgo(a.created_at||'') }}</div>
            </div>
            <span class="row-badge" [style.background]="badgeBg(a.severity||'')" [style.color]="iconColor(a.severity||'')">{{ a.severity }}</span>
          </div>
        }
      </div>
    </div>
  `,
  styles: [`
    .card { background:var(--bg-card);border-radius:12px;border:1px solid var(--border-subtle);height:100%;display:flex;flex-direction:column;overflow:hidden;backdrop-filter:var(--card-backdrop);box-shadow:var(--card-shadow); }
    .card-hdr { display:flex;align-items:center;justify-content:space-between;padding:12px 16px;border-bottom:1px solid var(--border-subtle);flex-shrink:0; }
    .card-hdr-left { display:flex;align-items:center;gap:8px; }
    .card-icon-sm { width:26px;height:26px;border-radius:7px;display:flex;align-items:center;justify-content:center;flex-shrink:0; }
    .card-hdr-title { font-weight:600;font-size:14px;color:var(--text-primary); }
    .badge-count { background:rgba(239,68,68,0.15);color:#EF4444;font-size:10px;font-weight:700;padding:1px 6px;border-radius:99px; }
    .card-hdr-link { font-size:12px;color:#6366F1;cursor:pointer;font-weight:500; }
    .card-hdr-link:hover { text-decoration:underline; }
    .list { flex:1;overflow-y:auto; }
    .list::-webkit-scrollbar { width:3px; }
    .list::-webkit-scrollbar-thumb { background:var(--scrollbar-thumb);border-radius:99px; }
    .row { display:flex;align-items:flex-start;gap:10px;padding:10px 16px;border-bottom:1px solid var(--border-subtle);transition:background 0.15s;position:relative; }
    .row:hover { background:var(--bg-hover); }
    .row-unread { background:rgba(99,102,241,0.04); }
    .row-unread::before { content:'';width:3px;position:absolute;left:0;top:0;bottom:0;background:#6366F1;border-radius:0 2px 2px 0; }
    .row-icon { width:32px;height:32px;border-radius:9px;display:flex;align-items:center;justify-content:center;flex-shrink:0; }
    .row-body { flex:1;min-width:0; }
    .row-vehicle { font-size:11px;font-weight:600;color:#6366F1;line-height:1.3; }
    .row-msg { font-size:12px;color:var(--text-secondary);white-space:nowrap;overflow:hidden;text-overflow:ellipsis;margin:2px 0; }
    .row-time { font-size:10px;color:var(--text-disabled); }
    .row-badge { font-size:10px;font-weight:600;padding:2px 7px;border-radius:99px;flex-shrink:0;text-transform:capitalize;align-self:flex-start; }
  `]
})
export class DashAlertsFeedComponent {
  @Input() alerts: AlertNotification[] | null = null;
  @Output() viewAll = new EventEmitter<void>();

  get display(): Partial<AlertNotification>[] {
    return this.alerts?.length ? this.alerts : MOCK_ALERTS as any;
  }

  alertIcon(type: string): string { return ICON[type] || ICON['custom']; }
  iconColor(sev: string): string  { return SEV_COLOR[sev] || '#94A3B8'; }
  iconBg(sev: string): string     { return SEV_BG[sev]   || 'rgba(148,163,184,0.1)'; }
  badgeBg(sev: string): string    { return SEV_BG[sev]   || 'rgba(148,163,184,0.1)'; }

  timeAgo(iso: string): string {
    if (!iso) return '';
    const d = Math.floor((Date.now() - new Date(iso).getTime()) / 1000);
    if (d < 60)    return `${d}s ago`;
    if (d < 3600)  return `${Math.floor(d / 60)}m ago`;
    if (d < 86400) return `${Math.floor(d / 3600)}h ago`;
    return `${Math.floor(d / 86400)}d ago`;
  }
}
