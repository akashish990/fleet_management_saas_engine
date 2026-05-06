import {
  Component, ChangeDetectionStrategy, ChangeDetectorRef, inject,
  signal, computed, OnInit, AfterViewInit, OnDestroy, NgZone, TemplateRef, ViewChild
} from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ActivatedRoute, Router } from '@angular/router';
import { Subscription, timer } from 'rxjs';
import { switchMap } from 'rxjs/operators';
import * as L from 'leaflet';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzSpinModule } from 'ng-zorro-antd/spin';
import { NzDatePickerModule } from 'ng-zorro-antd/date-picker';
import { NzSliderModule } from 'ng-zorro-antd/slider';
import { NzCheckboxModule } from 'ng-zorro-antd/checkbox';
import { NzDrawerModule } from 'ng-zorro-antd/drawer';
import { NzDividerModule } from 'ng-zorro-antd/divider';
import { NzEmptyModule } from 'ng-zorro-antd/empty';
import { NzToolTipModule } from 'ng-zorro-antd/tooltip';
import { NzSwitchModule } from 'ng-zorro-antd/switch';
import { VehicleService } from '@core/services/vehicle.service';
import { PageHeaderService } from '../../../layout/page-header/page-header.service';

// ── Map config ─────────────────────────────────────────────────────────────
const TILE_LAYERS = {
  voyager: { url: 'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png', attribution: '© CARTO' },
  road: { url: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', attribution: '© OpenStreetMap' },
  light: { url: 'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png', attribution: '© CARTO' },
  satellite: { url: 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}', attribution: '© Esri' },
  dark: { url: 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png', attribution: '© CARTO' },
} as const;
type MapStyle = keyof typeof TILE_LAYERS;
type HistoryFilter = 'all' | 'movements' | 'stoppages' | 'alerts';

const VEHICLE_ICON_DIRS: Record<string, string> = {
  car: 'Cars', cars: 'Cars', truck: 'Truck', bus: 'Bus', van: 'Van',
  motorcycle: 'MoterCycle', motercycle: 'MoterCycle', trailer: 'Trailer',
};

const STYLE_OPTIONS = [
  { key: 'voyager' as MapStyle, label: 'Voyager', bg: '#e8f0e4', previewUrl: '' },
  { key: 'road' as MapStyle, label: 'Road', bg: '#f0ede4', previewUrl: '' },
  { key: 'light' as MapStyle, label: 'Light', bg: '#f7f4ef', previewUrl: '' },
  { key: 'satellite' as MapStyle, label: 'Satellite', bg: '#1a2d3a', previewUrl: '' },
  { key: 'dark' as MapStyle, label: 'Dark', bg: '#2a2f3e', previewUrl: '' },
];

@Component({
  selector: 'app-vehicle-detail',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, FormsModule,
    NzButtonModule, NzIconModule, NzSpinModule, NzDatePickerModule,
    NzSliderModule, NzCheckboxModule, NzDrawerModule, NzDividerModule,
    NzEmptyModule, NzToolTipModule, NzSwitchModule,
  ],
  templateUrl: './vehicle-detail.component.html',
  styleUrls: ['./vehicle-detail.component.scss'],
})
export class VehicleDetailComponent implements OnInit, AfterViewInit, OnDestroy {
  private route = inject(ActivatedRoute);
  private router = inject(Router);
  private svc = inject(VehicleService);
  private ngZone = inject(NgZone);
  private cdr = inject(ChangeDetectorRef);
  private pageHeader = inject(PageHeaderService);

  @ViewChild('pageHeaderActions') private pageHeaderActions?: TemplateRef<unknown>;

  // ── Core state ─────────────────────────────────────────────────────────
  vehicleId = 0;
  tab = signal<'live' | 'history'>('live');
  vehicle = signal<any>(null);
  loading = signal(true);

  // ── History state ───────────────────────────────────────────────────────
  historyData = signal<any>(null);
  historyLoading = signal(false);
  range = signal<[Date, Date]>([new Date(Date.now() - 3 * 86400000), new Date()]);
  historyFilter = signal<HistoryFilter>('all');
  showStops = signal(true);
  showAlerts = signal(true);

  // ── Playback ────────────────────────────────────────────────────────────
  isPlaying = signal(false);
  playbackIndex = signal(0);
  playbackSpeed = signal(1);

  // ── Map options ─────────────────────────────────────────────────────────
  mapStyle = signal<MapStyle>('voyager');
  iconSize = signal(34);
  mapOptionsOpen = signal(false);
  draftStyle = signal<MapStyle>('voyager');
  draftIconSize = signal(34);
  draftShowLabel = signal(true);

  // ── Subscriptions / timers ──────────────────────────────────────────────
  private pollSub?: Subscription;
  private playbackTimer?: ReturnType<typeof setInterval>;

  // ── Leaflet handles ─────────────────────────────────────────────────────
  private map: L.Map | null = null;
  private tileLayer: L.TileLayer | null = null;
  private liveMarker: L.Marker | null = null;
  private routePolyline: L.Polyline | null = null;
  private startMarker: L.Marker | null = null;
  private playbackMarker: L.Marker | null = null;
  private alertMarkers: L.Marker[] = [];

  // ── Computed ────────────────────────────────────────────────────────────
  livePoint = computed(() => this.vehicle()?.last_position);

  liveStatus = computed(() => {
    const pos = this.livePoint();
    if (!pos?.timestamp) return { label: 'Device Offline', color: '#FF2D4D', iconState: 'Offline' };
    const mins = (Date.now() - new Date(pos.timestamp).getTime()) / 60000;
    if (mins > 5) return { label: 'Device Offline', color: '#FF2D4D', iconState: 'Offline' };
    if (pos.ignition && pos.movement) return { label: 'Running', color: '#16A34A', iconState: 'Moving' };
    if (pos.ignition) return { label: 'Idle', color: '#F59E0B', iconState: 'Idel' };
    return { label: 'Stopped', color: '#EF4444', iconState: 'Stopped' };
  });

  offlineDuration = computed(() => {
    const pos = this.livePoint();
    if (!pos?.timestamp) return '';
    return this.formatDuration(Math.floor((Date.now() - new Date(pos.timestamp).getTime()) / 1000));
  });

  points = computed(() =>
    (this.historyData()?.points || []).filter((p: any) => p.latitude && p.longitude)
  );

  historyAlerts = computed(() =>
    (this.historyData()?.alerts || []).filter((a: any) => a.latitude && a.longitude)
  );

  summary = computed(() => this.historyData()?.summary || {});

  maxPlaybackIndex = computed(() => Math.max(this.points().length - 1, 0));

  playbackPoint = computed(() => {
    const pts = this.points();
    if (!pts.length) return null;
    return pts[Math.min(this.playbackIndex(), pts.length - 1)];
  });

  derived = computed(() => {
    const pts = this.points();
    const stopsSecs = this.showStops() ? 600 : 0;
    const movementRows: any[] = [];
    const stoppageRows: any[] = [];
    const alertRows: any[] = [];
    let current: any = null;

    const closeSegment = (endPoint: any) => {
      if (!current || !endPoint) return;
      const dur = Math.max(0, Math.floor((new Date(endPoint.timestamp).getTime() - new Date(current.start.timestamp).getTime()) / 1000));
      let dist = 0;
      for (let i = 1; i < current.points.length; i++) dist += this.haversineKm(current.points[i - 1], current.points[i]);
      const row = {
        type: current.type,
        title: current.type === 'movement' ? 'Movement' : current.type === 'idle' ? 'Idle stoppage' : 'Stopped',
        point: current.start, endPoint,
        time: current.start.timestamp,
        endTime: endPoint.timestamp,
        durationSeconds: dur, distanceKm: dist,
        maxSpeed: Math.max(...current.points.map((p: any) => Number(p.speed_kmh || 0))),
      };
      if (current.type === 'movement') {
        movementRows.push(row);
      } else if (dur >= stopsSecs) {
        stoppageRows.push(row);
      }
    };

    pts.forEach((point: any, index: number) => {
      const speed = Number(point.speed_kmh || 0);
      if (speed >= 140) {
        alertRows.push({
          type: 'alert', title: 'High Speed', point, time: point.timestamp, speed,
          message: `Speed ${speed} km/h at ${this.formatCoords(point)}`
        });
      }
      const state = this.pointState(point);
      const type = state === 'moving' ? 'movement' : state === 'idle' ? 'idle' : 'stoppage';
      if (!current) { current = { type, start: point, points: [point] }; return; }
      if (current.type !== type) { closeSegment(pts[index - 1]); current = { type, start: point, points: [point] }; return; }
      current.points.push(point);
    });
    if (current && pts.length) closeSegment(pts[pts.length - 1]);
    return { movementRows, stoppageRows, alertRows };
  });

  events = computed(() => {
    const pts = this.points();
    const alts = this.historyAlerts();
    const filter = this.historyFilter();
    const sa = this.showAlerts();
    const ss = this.showStops();
    const { movementRows, stoppageRows, alertRows } = this.derived();
    const rows: any[] = [];
    if (filter === 'all' && pts[0]) rows.push({ type: 'start', title: 'Start location', point: pts[0], time: pts[0].timestamp });
    if (filter === 'all' || filter === 'movements') rows.push(...movementRows);
    if ((filter === 'all' || filter === 'stoppages') && ss) rows.push(...stoppageRows);
    if ((filter === 'all' || filter === 'alerts') && sa) {
      rows.push(...alertRows);
      alts.forEach((a: any) => rows.push({ type: 'alert', title: a.title || a.alert_type, message: a.message, point: a, time: a.triggered_at, speed: a.value }));
    }
    if (filter === 'all' && pts.length > 1) rows.push({ type: 'end', title: 'End location', point: pts[pts.length - 1], time: pts[pts.length - 1].timestamp });
    return rows.sort((a, b) => new Date(a.time).getTime() - new Date(b.time).getTime());
  });

  eventCounts = computed(() => {
    const pts = this.points();
    const sa = this.showAlerts();
    const ss = this.showStops();
    const { movementRows, stoppageRows, alertRows } = this.derived();
    const alts = this.historyAlerts();
    return {
      all: (pts.length > 0 ? 1 : 0) + movementRows.length + (ss ? stoppageRows.length : 0) + (sa ? alertRows.length + alts.length : 0) + (pts.length > 1 ? 1 : 0),
      movements: movementRows.length,
      stoppages: stoppageRows.length,
      alerts: alertRows.length + alts.length,
    };
  });

  readonly STYLE_OPTIONS = STYLE_OPTIONS;
  readonly SPEED_OPTIONS = [1, 2, 5, 10];
  readonly nullFormatter = (_: number) => '';
  readonly playbackTipFormatter = (v: number) => {
    const pts = this.points();
    return pts[v] ? this.formatDate(pts[v].timestamp) : '';
  };

  // ── Lifecycle ───────────────────────────────────────────────────────────
  ngOnInit(): void {
    this.vehicleId = Number(this.route.snapshot.paramMap.get('id'));
    const tab = this.route.snapshot.queryParamMap.get('tab');
    if (tab === 'history' || tab === 'live') {
      this.tab.set(tab);
    }
    this.startPolling();
  }

  ngAfterViewInit(): void {
    this.pageHeader.setActions(this.pageHeaderActions ?? null);
    this.ngZone.runOutsideAngular(() => this.initMap());
    if (this.tab() === 'history') {
      this.ngZone.run(() => this.loadHistory());
    }
  }

  ngOnDestroy(): void {
    this.pollSub?.unsubscribe();
    this.pageHeader.clearActions(this.pageHeaderActions);
    this.stopPlaybackTimer();
    this.map?.remove();
    this.map = null;
  }

  // ── Polling ─────────────────────────────────────────────────────────────
  private startPolling(): void {
    this.pollSub = timer(0, 3000).pipe(
      switchMap(() => this.svc.get(this.vehicleId))
    ).subscribe({
      next: (v: any) => {
        this.vehicle.set(v);
        this.loading.set(false);
        if (this.tab() === 'live') this.updateLiveMap();
        this.cdr.markForCheck();
      },
      error: () => { this.loading.set(false); this.cdr.markForCheck(); },
    });
  }

  // ── Map init ─────────────────────────────────────────────────────────────
  private initMap(): void {
    this.map = L.map('vehicle-detail-map', { center: [20.5937, 78.9629], zoom: 5, zoomControl: true });
    const cfg = TILE_LAYERS[this.mapStyle()];
    this.tileLayer = L.tileLayer(cfg.url, { attribution: cfg.attribution, maxZoom: 19 }).addTo(this.map);
  }

  // ── Live map ─────────────────────────────────────────────────────────────
  updateLiveMap(): void {
    if (!this.map) return;
    const pos = this.livePoint();
    if (!pos?.latitude || !pos?.longitude) return;
    const latlng: [number, number] = [Number(pos.latitude), Number(pos.longitude)];
    const icon = this.buildVehicleIcon(this.vehicle()?.type, this.liveStatus().iconState, pos.angle_deg || 0, this.iconSize(), this.vehicleTitle());
    if (!this.liveMarker) {
      this.liveMarker = L.marker(latlng, { icon }).addTo(this.map!);
      this.map!.setView(latlng, 14);
    } else {
      this.liveMarker.setLatLng(latlng).setIcon(icon);
    }
  }

  // ── History map ───────────────────────────────────────────────────────────
  private clearHistoryLayers(): void {
    this.routePolyline?.remove(); this.routePolyline = null;
    this.startMarker?.remove(); this.startMarker = null;
    this.playbackMarker?.remove(); this.playbackMarker = null;
    this.alertMarkers.forEach(m => m.remove()); this.alertMarkers = [];
  }

  updateHistoryMap(): void {
    if (!this.map) return;
    this.clearHistoryLayers();
    const pts = this.points();
    if (!pts.length) return;
    const positions = pts.map((p: any) => [Number(p.latitude), Number(p.longitude)] as [number, number]);
    this.routePolyline = L.polyline(positions, { color: '#2B8FDB', weight: 6, opacity: 0.82 }).addTo(this.map!);
    this.startMarker = L.marker(positions[0], {
      icon: this.buildVehicleIcon(this.vehicle()?.type, 'Stopped', pts[0].angle_deg || 0, this.iconSize(), 'Start'),
    }).addTo(this.map!);
    this.map!.fitBounds(L.latLngBounds(positions), { padding: [70, 70], maxZoom: 14 });
    this.updatePlaybackMarker();
  }

  updatePlaybackMarker(): void {
    if (!this.map) return;
    const pt = this.playbackPoint();
    if (!pt) return;
    const state = this.pointState(pt);
    const iconState = state === 'moving' ? 'Moving' : state === 'idle' ? 'Idel' : 'Stopped';
    const icon = this.buildVehicleIcon(this.vehicle()?.type, iconState, pt.angle_deg || 0, this.iconSize(), this.vehicleTitle());
    const latlng: [number, number] = [Number(pt.latitude), Number(pt.longitude)];
    if (!this.playbackMarker) {
      this.playbackMarker = L.marker(latlng, { icon }).addTo(this.map!);
    } else {
      this.playbackMarker.setLatLng(latlng).setIcon(icon);
    }
    if (this.isPlaying()) this.map!.panTo(latlng, { animate: true, duration: 0.25 });
  }

  // ── Tab switching ─────────────────────────────────────────────────────────
  switchTab(tab: 'live' | 'history'): void {
    this.tab.set(tab);
    if (tab === 'live') {
      this.clearHistoryLayers();
      this.stopPlaybackTimer();
      this.isPlaying.set(false);
      this.updateLiveMap();
    } else {
      this.liveMarker?.remove(); this.liveMarker = null;
      if (this.historyData()) this.updateHistoryMap();
      else this.loadHistory();
    }
  }

  // ── History load ──────────────────────────────────────────────────────────
  loadHistory(): void {
    this.historyLoading.set(true);
    this.isPlaying.set(false);
    this.playbackIndex.set(0);
    this.stopPlaybackTimer();
    const [from, to] = this.range();
    this.svc.getHistory(this.vehicleId, {
      from: from.toISOString(), to: to.toISOString(), limit: 10000,
    }).subscribe({
      next: (data: any) => {
        this.historyData.set(data);
        this.historyLoading.set(false);
        this.updateHistoryMap();
        this.cdr.markForCheck();
      },
      error: () => { this.historyLoading.set(false); this.cdr.markForCheck(); },
    });
  }

  onRangeChange(range: [Date, Date] | null): void {
    if (range?.[0] && range?.[1]) { this.range.set(range); this.historyData.set(null); }
  }

  // ── Playback ──────────────────────────────────────────────────────────────
  togglePlayback(): void {
    if (this.points().length < 2) return;
    this.isPlaying() ? this.stopPlaybackTimer() : this.startPlaybackTimer();
  }

  private startPlaybackTimer(): void {
    this.isPlaying.set(true);
    const speed = this.playbackSpeed();
    this.playbackTimer = setInterval(() => {
      this.ngZone.run(() => {
        const idx = this.playbackIndex();
        if (idx >= this.points().length - 1) {
          this.stopPlaybackTimer();
        } else {
          this.playbackIndex.set(idx + 1);
          this.updatePlaybackMarker();
        }
        this.cdr.markForCheck();
      });
    }, Math.max(45, 350 / speed));
  }

  private stopPlaybackTimer(): void {
    if (this.playbackTimer) { clearInterval(this.playbackTimer); this.playbackTimer = undefined; }
    this.isPlaying.set(false);
  }

  setPlaybackIndex(value: number): void {
    this.stopPlaybackTimer();
    this.playbackIndex.set(value);
    this.updatePlaybackMarker();
  }

  setPlaybackSpeed(speed: number): void {
    const wasPlaying = this.isPlaying();
    this.stopPlaybackTimer();
    this.playbackSpeed.set(speed);
    if (wasPlaying) this.startPlaybackTimer();
  }

  // ── Filter ────────────────────────────────────────────────────────────────
  setFilter(f: string): void { this.historyFilter.set(f as HistoryFilter); }

  // ── Map options ───────────────────────────────────────────────────────────
  openMapOptions(): void {
    this.draftStyle.set(this.mapStyle());
    this.draftIconSize.set(this.iconSize());
    this.mapOptionsOpen.set(true);
  }
  closeMapOptions(): void { this.mapOptionsOpen.set(false); }

  applyMapOptions(): void {
    const ns = this.draftStyle();
    if (ns !== this.mapStyle() && this.map) {
      this.tileLayer?.remove();
      const cfg = TILE_LAYERS[ns];
      this.tileLayer = L.tileLayer(cfg.url, { attribution: cfg.attribution, maxZoom: 19 }).addTo(this.map);
      this.mapStyle.set(ns);
    }
    this.iconSize.set(this.draftIconSize());
    this.mapOptionsOpen.set(false);
  }

  hideImgOnError(e: Event): void { (e.target as HTMLElement).style.display = 'none'; }

  // ── Helpers ───────────────────────────────────────────────────────────────
  vehicleTitle(): string {
    const v = this.vehicle();
    return v?.registration_number || v?.name || 'Vehicle';
  }

  driverName(): string {
    const v = this.vehicle();
    if (v?.driver) return `${v.driver.first_name || ''} ${v.driver.last_name || ''}`.trim();
    return v?.driver_name || 'Not Assigned';
  }

  formatDuration(seconds?: number): string {
    const total = Math.max(0, Math.floor(seconds || 0));
    const days = Math.floor(total / 86400);
    const hours = Math.floor((total % 86400) / 3600);
    const mins = Math.floor((total % 3600) / 60);
    if (days) return `${days}d : ${hours}h : ${mins}m`;
    if (hours) return `${hours}h : ${mins}m`;
    return `${mins}m`;
  }

  formatCoords(point: any): string {
    if (!point?.latitude || !point?.longitude) return 'Coordinates unavailable';
    return `${Number(point.latitude).toFixed(6)}, ${Number(point.longitude).toFixed(6)}`;
  }

  formatDate(date: string | Date | null): string {
    if (!date) return '';
    const d = new Date(date);
    const M = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][d.getMonth()];
    const day = String(d.getDate()).padStart(2, '0');
    const h = d.getHours(); const m = String(d.getMinutes()).padStart(2, '0');
    const ampm = h >= 12 ? 'PM' : 'AM';
    return `${M} ${day}, ${h % 12 || 12}:${m} ${ampm}`;
  }

  formatDateFull(date: string | Date | null): string {
    if (!date) return '';
    const d = new Date(date);
    const M = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][d.getMonth()];
    const day = String(d.getDate()).padStart(2, '0');
    const h = d.getHours(); const m = String(d.getMinutes()).padStart(2, '0');
    const s = String(d.getSeconds()).padStart(2, '0');
    const ampm = h >= 12 ? 'PM' : 'AM';
    return `${day} ${M} ${d.getFullYear()}, ${h % 12 || 12}:${m}:${s} ${ampm}`;
  }

  private pointState(point: any): 'moving' | 'idle' | 'stopped' {
    if ((point?.speed_kmh || 0) > 2 || point?.movement) return 'moving';
    if (point?.ignition) return 'idle';
    return 'stopped';
  }

  private haversineKm(a: any, b: any): number {
    const toRad = (v: number) => v * Math.PI / 180;
    const dLat = toRad(b.latitude - a.latitude);
    const dLon = toRad(b.longitude - a.longitude);
    const h = Math.sin(dLat / 2) ** 2 + Math.cos(toRad(a.latitude)) * Math.cos(toRad(b.latitude)) * Math.sin(dLon / 2) ** 2;
    return 6371 * 2 * Math.atan2(Math.sqrt(h), Math.sqrt(1 - h));
  }

  private buildVehicleIcon(type = 'car', state = 'Moving', angle = 0, size = 34, label?: string): L.DivIcon {
    const folder = VEHICLE_ICON_DIRS[(type || '').toLowerCase()] || VEHICLE_ICON_DIRS['car'];
    return L.divIcon({
      className: 'vd-marker-shell',
      html: `<div class="vd-marker">
        <img src="/VehicleIcons/${folder}/${state}.png" style="width:${size}px;height:auto;transform:rotate(${angle}deg)" />
        ${label ? `<span>${label}</span>` : ''}
      </div>`,
      iconSize: [92, size + 24],
      iconAnchor: [46, size / 2],
      popupAnchor: [0, -(size / 2 + 8)],
    });
  }

  goBack(): void { this.router.navigate(['/vehicles']); }
}
