import { Component, Input, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule } from '@angular/common';

interface DriverRow { rank: number; name: string; score: number; }

const MOCK: DriverRow[] = [
  { rank: 1, name: 'Peter John',     score: 92 },
  { rank: 2, name: 'Samuel Thomas',  score: 88 },
  { rank: 3, name: 'David Mathew',   score: 76 },
  { rank: 4, name: 'Michael Brown',  score: 65 },
  { rank: 5, name: 'Robert Johnson', score: 58 },
];

@Component({
  selector: 'app-dash-driver-table',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [CommonModule],
  template: `
    <div class="card">
      <div class="card-hdr">
        <div class="card-hdr-left">
          <div class="card-icon-sm">
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none"><path d="M17 21v-2a4 4 0 00-4-4H5a4 4 0 00-4 4v2" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/><circle cx="9" cy="7" r="4" stroke="currentColor" stroke-width="1.8"/><path d="M23 21v-2a4 4 0 00-3-3.87M16 3.13a4 4 0 010 7.75" stroke="currentColor" stroke-width="1.8" stroke-linecap="round"/></svg>
          </div>
          <span class="card-title">Driver Performance</span>
        </div>
      </div>
      <div class="list-head">
        <span class="col-rank">#</span>
        <span class="col-name">Driver</span>
        <span class="col-score">Score</span>
      </div>
      <div class="list">
        @for (d of displayData; track d.rank) {
          <div class="d-row">
            <span class="d-rank">{{ d.rank }}</span>
            <div class="d-driver">
              <div class="d-avatar">{{ initials(d.name) }}</div>
              <span class="d-name">{{ d.name }}</span>
            </div>
            <div class="d-score-wrap">
              <div class="score-bar">
                <div class="score-fill" [style.width.%]="d.score" [style.background]="scoreColor(d.score)"></div>
              </div>
              <span class="d-score" [style.color]="scoreColor(d.score)">{{ d.score }}</span>
            </div>
          </div>
        }
      </div>
      <a class="view-all">View all drivers →</a>
    </div>
  `,
  styles: [`
    .card { background:var(--bg-card);border-radius:12px;border:1px solid var(--border-subtle);padding:14px 16px;height:100%;display:flex;flex-direction:column;overflow:hidden;backdrop-filter:var(--card-backdrop);box-shadow:var(--card-shadow); }
    .card-hdr { display:flex;align-items:center;justify-content:space-between;margin-bottom:8px;flex-shrink:0; }
    .card-hdr-left { display:flex;align-items:center;gap:8px; }
    .card-icon-sm { width:26px;height:26px;border-radius:7px;background:rgba(99,102,241,0.15);color:#818CF8;display:flex;align-items:center;justify-content:center;flex-shrink:0; }
    .card-title { font-weight:600;font-size:14px;color:var(--text-primary); }
    .list-head { display:flex;align-items:center;padding-bottom:6px;border-bottom:1px solid var(--border-medium);flex-shrink:0; }
    .col-rank  { font-size:10px;color:var(--text-muted);font-weight:600;text-transform:uppercase;letter-spacing:0.5px;width:24px;flex-shrink:0; }
    .col-name  { font-size:10px;color:var(--text-muted);font-weight:600;text-transform:uppercase;letter-spacing:0.5px;flex:1; }
    .col-score { font-size:10px;color:var(--text-muted);font-weight:600;text-transform:uppercase;letter-spacing:0.5px;width:110px;flex-shrink:0;text-align:right; }
    .list { flex:1;display:flex;flex-direction:column;gap:8px;padding-top:7px;overflow-y:auto;min-height:0; }
    .list::-webkit-scrollbar { width:4px; }
    .list::-webkit-scrollbar-track { background:transparent; }
    .list::-webkit-scrollbar-thumb { background:var(--scrollbar-thumb);border-radius:99px; }
    .list::-webkit-scrollbar-thumb:hover { background:var(--scrollbar-thumb-hover); }
    .d-row { display:flex;align-items:center;gap:10px;flex-shrink:0;padding:2px 0; }
    .d-rank { width:24px;font-size:12px;font-weight:600;color:var(--text-muted);flex-shrink:0; }
    .d-driver { display:flex;align-items:center;gap:8px;flex:1;min-width:0; }
    .d-avatar { width:26px;height:26px;border-radius:50%;background:linear-gradient(135deg,#4F46E5,#7C3AED);display:flex;align-items:center;justify-content:center;font-size:9px;font-weight:700;color:#fff;flex-shrink:0; }
    .d-name { font-size:12px;font-weight:500;color:var(--text-secondary);white-space:nowrap;overflow:hidden;text-overflow:ellipsis; }
    .d-score-wrap { display:flex;align-items:center;gap:8px;width:110px;flex-shrink:0; }
    .score-bar { flex:1;height:4px;background:var(--border-subtle);border-radius:99px;overflow:hidden; }
    .score-fill { height:100%;border-radius:99px;transition:width 0.5s ease; }
    .d-score { font-size:12px;font-weight:700;width:24px;text-align:right;flex-shrink:0; }
    .view-all { margin-top:6px;font-size:12px;color:#6366F1;cursor:pointer;text-align:center;display:block;padding-top:7px;border-top:1px solid var(--border-medium);flex-shrink:0; }
    .view-all:hover { text-decoration:underline; }
  `]
})
export class DashDriverTableComponent {
  @Input() drivers: DriverRow[] | null = null;
  get displayData(): DriverRow[] { return this.drivers === null ? MOCK : this.drivers; }

  initials(name: string): string {
    return name.split(' ').map(n => n[0]).join('').slice(0, 2).toUpperCase();
  }

  scoreColor(score: number): string {
    if (score >= 80) return '#10B981';
    if (score >= 60) return '#4F46E5';
    if (score >= 40) return '#F59E0B';
    return '#EF4444';
  }
}
