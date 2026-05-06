import { Component, Input, Output, EventEmitter, ChangeDetectionStrategy } from '@angular/core';
import { CommonModule, DatePipe } from '@angular/common';
import { Trip } from '@core/models/trip.model';

const MOCK: Partial<Trip>[] = [
  { id: 1, vehicle: { id: 1, name: 'Truck 01', plate_number: 'KA01AB1234' }, driver: { id: 1, first_name: 'John',    last_name: 'Driver' }, start_location: 'Bangalore', end_location: 'Mysore',     status: 'active', start_time: new Date(Date.now()-14400000).toISOString(), distance: 120, avg_speed: 45 },
  { id: 2, vehicle: { id: 2, name: 'Truck 02', plate_number: 'KA03CD5678' }, driver: { id: 2, first_name: 'Peter',   last_name: 'John'   }, start_location: 'Bangalore', end_location: 'Chennai',    status: 'active', start_time: new Date(Date.now()-25200000).toISOString(), distance: 280, avg_speed: 52 },
  { id: 3, vehicle: { id: 3, name: 'Truck 03', plate_number: 'KA02EF3456' }, driver: { id: 3, first_name: 'Samuel',  last_name: 'Thomas' }, start_location: 'Bangalore', end_location: 'Hubli',      status: 'active', start_time: new Date(Date.now()-32400000).toISOString(), distance: 0,   avg_speed: 0  },
  { id: 4, vehicle: { id: 4, name: 'Truck 04', plate_number: 'KA05GH6789' }, driver: { id: 4, first_name: 'David',   last_name: 'Mathew' }, start_location: 'Bangalore', end_location: 'Mangalore',  status: 'active', start_time: new Date(Date.now()-28800000).toISOString(), distance: 210, avg_speed: 48 },
  { id: 5, vehicle: { id: 5, name: 'Truck 05', plate_number: 'KA01IJ2345' }, driver: { id: 5, first_name: 'Michael', last_name: 'Brown'  }, start_location: 'Bangalore', end_location: 'Coimbatore', status: 'active', start_time: new Date(Date.now()-21600000).toISOString(), distance: 230, avg_speed: 60 },
];

@Component({
  selector: 'app-dash-active-trips',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [CommonModule, DatePipe],
  template: `
    <div class="card">
      <div class="card-hdr">
        <div class="card-hdr-left">
          <div class="card-icon-sm">
            <svg width="14" height="14" viewBox="0 0 24 24" fill="none"><path d="M12 2C8.13 2 5 5.13 5 9c0 5.25 7 13 7 13s7-7.75 7-13c0-3.87-3.13-7-7-7z" stroke="currentColor" stroke-width="1.8"/><circle cx="12" cy="9" r="2.5" fill="currentColor"/></svg>
          </div>
          <span class="card-title">Active Trips <span class="title-count">({{ displayTrips.length }})</span></span>
        </div>
        <div class="card-actions">
          <a class="view-all" (click)="viewAll.emit()">View all →</a>
          <div class="search-wrap">
            <svg width="12" height="12" viewBox="0 0 24 24" fill="none"><circle cx="11" cy="11" r="8" stroke="currentColor" stroke-width="2"/><path d="m21 21-4.35-4.35" stroke="currentColor" stroke-width="2" stroke-linecap="round"/></svg>
            <input type="text" placeholder="Search trips..." class="search-input">
          </div>
        </div>
      </div>
      <div class="table-wrap">
        <table class="trips-table">
          <thead>
            <tr>
              <th>Vehicle</th><th>Driver</th><th>Route</th><th>Status</th><th>Started</th><th>Distance</th><th>Actions</th>
            </tr>
          </thead>
          <tbody>
            @for (trip of displayTrips; track trip.id) {
              <tr class="trip-row">
                <td class="cell-vehicle">{{ trip.vehicle?.plate_number }}</td>
                <td class="cell-driver">{{ trip.driver?.first_name }} {{ trip.driver?.last_name }}</td>
                <td class="cell-route">{{ trip.start_location }} → {{ trip.end_location }}</td>
                <td>
                  <span class="badge" [class]="'badge-' + (trip.status || 'active')">
                    <span class="badge-dot"></span>{{ trip.status || 'active' }}
                  </span>
                </td>
                <td class="cell-time">{{ trip.start_time | date:'HH:mm' }}</td>
                <td class="cell-dist">{{ trip.distance || 0 }} km</td>
                <td class="cell-actions">
                  <button class="action-btn" title="View on map">
                    <svg width="13" height="13" viewBox="0 0 24 24" fill="none"><path d="M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z" stroke="currentColor" stroke-width="2"/><circle cx="12" cy="12" r="3" stroke="currentColor" stroke-width="2"/></svg>
                  </button>
                  <button class="action-btn" title="Track">
                    <svg width="13" height="13" viewBox="0 0 24 24" fill="none"><path d="M12 2C8.13 2 5 5.13 5 9c0 5.25 7 13 7 13s7-7.75 7-13c0-3.87-3.13-7-7-7z" stroke="currentColor" stroke-width="2"/></svg>
                  </button>
                </td>
              </tr>
            }
          </tbody>
        </table>
      </div>
    </div>
  `,
  styles: [`
    .card { background:var(--bg-card);border-radius:12px;border:1px solid var(--border-subtle);padding:14px 16px;height:100%;display:flex;flex-direction:column;overflow:hidden;backdrop-filter:var(--card-backdrop);box-shadow:var(--card-shadow); }
    .card-hdr { display:flex;align-items:center;justify-content:space-between;margin-bottom:10px;flex-wrap:wrap;gap:8px;flex-shrink:0; }
    .card-hdr-left { display:flex;align-items:center;gap:8px; }
    .card-icon-sm { width:26px;height:26px;border-radius:7px;background:rgba(14,165,233,0.15);color:#67E8F9;display:flex;align-items:center;justify-content:center;flex-shrink:0; }
    .card-title { font-weight:600;font-size:14px;color:var(--text-primary); }
    .title-count { color:var(--text-muted);font-weight:400; }
    .card-actions { display:flex;align-items:center;gap:10px; }
    .view-all { font-size:12px;color:#6366F1;cursor:pointer;font-weight:500;white-space:nowrap; }
    .view-all:hover { text-decoration:underline; }
    .search-wrap { display:flex;align-items:center;gap:6px;border:1px solid var(--border-medium);border-radius:8px;padding:4px 10px;background:var(--bg-input);color:var(--text-muted); }
    .search-input { border:none;outline:none;background:none;font-size:12px;color:var(--text-secondary);width:120px; }
    .search-input::placeholder { color:var(--text-muted); }
    .table-wrap { flex:1;overflow:auto;min-height:0; }
    .table-wrap::-webkit-scrollbar { width:4px;height:4px; }
    .table-wrap::-webkit-scrollbar-track { background:transparent; }
    .table-wrap::-webkit-scrollbar-thumb { background:var(--scrollbar-thumb);border-radius:99px; }
    .table-wrap::-webkit-scrollbar-thumb:hover { background:var(--scrollbar-thumb-hover); }
    .table-wrap::-webkit-scrollbar-corner { background:transparent; }
    .trips-table { width:100%;border-collapse:collapse;min-width:560px; }
    .trips-table th { font-size:10px;color:var(--text-muted);font-weight:600;text-transform:uppercase;letter-spacing:0.5px;padding:5px 10px;border-bottom:1px solid var(--border-medium);text-align:left;white-space:nowrap;position:sticky;top:0;background:var(--bg-card);z-index:1; }
    .trips-table td { font-size:12px;color:var(--text-tertiary);padding:8px 10px;border-bottom:1px solid var(--border-subtle); }
    .trips-table tr:last-child td { border-bottom:none; }
    .trip-row:hover td { background:var(--bg-hover); }
    .cell-vehicle { font-weight:600;color:#818CF8; }
    .cell-driver { color:var(--text-secondary);font-weight:500; }
    .cell-route { color:var(--text-muted);white-space:nowrap; }
    .cell-time { white-space:nowrap; }
    .cell-dist { font-weight:600;color:var(--text-secondary); }
    .badge { display:inline-flex;align-items:center;gap:4px;padding:3px 8px;border-radius:99px;font-size:10px;font-weight:600;text-transform:capitalize;white-space:nowrap; }
    .badge-dot { width:5px;height:5px;border-radius:50%;background:currentColor;flex-shrink:0; }
    .badge-active { background:rgba(16,185,129,0.12);color:#10B981; }
    .badge-completed { background:rgba(99,102,241,0.12);color:#6366F1; }
    .badge-idle { background:rgba(245,158,11,0.12);color:#F59E0B; }
    .cell-actions { display:flex;gap:4px;align-items:center; }
    .action-btn { background:none;border:1px solid var(--border-medium);border-radius:6px;width:26px;height:26px;display:flex;align-items:center;justify-content:center;cursor:pointer;color:var(--text-muted);transition:all 0.15s; }
    .action-btn:hover { background:rgba(99,102,241,0.1);color:#818CF8;border-color:rgba(99,102,241,0.3); }
  `]
})
export class DashActiveTripsComponent {
  @Input() trips: Trip[] | null = null;
  @Output() viewAll = new EventEmitter<void>();
  get displayTrips(): Partial<Trip>[] { return this.trips === null ? MOCK as any : this.trips; }
}
