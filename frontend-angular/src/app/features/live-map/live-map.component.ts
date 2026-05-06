import {
  Component, ChangeDetectionStrategy, inject, signal, OnDestroy,
  AfterViewInit, computed, NgZone, TemplateRef, ViewChild
} from '@angular/core';
import { ThemeService } from '@core/services/theme.service';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { Router } from '@angular/router';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzTagModule } from 'ng-zorro-antd/tag';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzSpinModule } from 'ng-zorro-antd/spin';
import { NzToolTipModule } from 'ng-zorro-antd/tooltip';
import { NzDrawerModule } from 'ng-zorro-antd/drawer';
import { NzModalModule } from 'ng-zorro-antd/modal';
import { NzSwitchModule } from 'ng-zorro-antd/switch';
import { NzSliderModule } from 'ng-zorro-antd/slider';
import { NzDividerModule } from 'ng-zorro-antd/divider';
import * as L from 'leaflet';
import { timer, Subscription, switchMap, firstValueFrom } from 'rxjs';
import { DashboardService } from '@core/services/dashboard.service';
import { TripService } from '@core/services/trip.service';
import { FleetVehicleStatus } from '@core/models/dashboard.model';
import { PageHeaderService } from '../../layout/page-header/page-header.service';

// ── Constants ────────────────────────────────────────────────────────

const STATUS_CONFIG: Record<'running' | 'idle' | 'stopped', { label: string; fill: string; bg: string; text: string }> = {
  running: { label: 'Running', fill: '#10B981', bg: '#D1FAE5', text: '#065F46' },
  idle:    { label: 'Idle',    fill: '#F59E0B', bg: '#FEF3C7', text: '#92400E' },
  stopped: { label: 'Stopped', fill: '#EF4444', bg: '#FEE2E2', text: '#991B1B' },
};

type StatusKey = keyof typeof STATUS_CONFIG;

const VEHICLE_ICON_DIRS: Record<string, string> = {
  car: 'Cars', cars: 'Cars', truck: 'Truck', bus: 'Bus', van: 'Van',
  motorcycle: 'MoterCycle', motercycle: 'MoterCycle', trailer: 'Trailer',
};

const TILE_LAYERS = {
  voyager:   { url: 'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png',      attribution: '&copy; OpenStreetMap &copy; CARTO' },
  road:      { url: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',                             attribution: '&copy; OpenStreetMap' },
  light:     { url: 'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',                attribution: '&copy; OpenStreetMap &copy; CARTO' },
  satellite: { url: 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}', attribution: '&copy; Esri' },
  dark:      { url: 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',                 attribution: '&copy; OpenStreetMap &copy; CARTO' },
} as const;

type MapStyle = keyof typeof TILE_LAYERS;

export interface StyleOption {
  key: MapStyle;
  label: string;
  bg: string;
  previewUrl: string;
}

const STYLE_OPTIONS: StyleOption[] = [
  { key: 'voyager',   label: 'Fleet',     bg: '#e7f0ed', previewUrl: 'https://a.basemaps.cartocdn.com/rastertiles/voyager/10/609/391.png' },
  { key: 'road',      label: 'Road',      bg: '#e8efe9', previewUrl: 'https://a.tile.openstreetmap.org/10/609/391.png' },
  { key: 'light',     label: 'Light',     bg: '#f5f5f0', previewUrl: 'https://a.basemaps.cartocdn.com/light_all/10/609/391.png' },
  { key: 'satellite', label: 'Satellite', bg: '#2d4a3e', previewUrl: 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/10/391/609' },
  { key: 'dark',      label: 'Dark',      bg: '#1a1a2e', previewUrl: 'https://a.basemaps.cartocdn.com/dark_all/10/609/391.png' },
];

@Component({
  selector: 'app-live-map',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, FormsModule,
    NzButtonModule, NzIconModule, NzTagModule, NzInputModule, NzSpinModule, NzToolTipModule,
    NzDrawerModule, NzModalModule, NzSwitchModule, NzSliderModule, NzDividerModule,
  ],
  templateUrl: './live-map.component.html',
  styleUrls: ['./live-map.component.scss']
})
export class LiveMapComponent implements AfterViewInit, OnDestroy {
  private readonly dashService = inject(DashboardService);
  private readonly tripService = inject(TripService);
  private readonly router = inject(Router);
  private readonly ngZone = inject(NgZone);
  private readonly themeService = inject(ThemeService);
  private readonly pageHeader = inject(PageHeaderService);

  @ViewChild('pageHeaderActions') private pageHeaderActions?: TemplateRef<unknown>;

  // ── Data ──────────────────────────────────────────────────────────
  vehicles = signal<FleetVehicleStatus[]>([]);
  loading = signal(true);
  isFetching = signal(false);

  // ── UI State ──────────────────────────────────────────────────────
  searchText = signal('');
  filterStatus = signal<'all' | StatusKey>('all');
  selectedVehicle = signal<FleetVehicleStatus | null>(null);
  detailModalOpen = signal(false);
  mapOptionsOpen = signal(false);

  // ── Applied map options ───────────────────────────────────────────
  mapStyle = signal<MapStyle>('voyager');
  showVehicleNumber = signal(true);
  iconSize = signal(30);

  // ── Draft map options (in drawer) ─────────────────────────────────
  draftStyle = signal<MapStyle>('voyager');
  draftShowVehicleNumber = signal(true);
  draftShowTraffic = signal(false);
  draftShowGeofence = signal(false);
  draftIconSize = signal(30);

  // ── Computed ──────────────────────────────────────────────────────
  filteredVehicles = computed(() => {
    const q = this.searchText().toLowerCase();
    const fs = this.filterStatus();
    return this.vehicles().filter(v => {
      const matchSearch = !q ||
        v.name?.toLowerCase().includes(q) ||
        v.registration_number?.toLowerCase().includes(q);
      const matchStatus = fs === 'all' || this.getStatusKey(v) === fs;
      return matchSearch && matchStatus;
    });
  });

  counts = computed(() => ({
    running: this.vehicles().filter(v => this.getStatusKey(v) === 'running').length,
    idle:    this.vehicles().filter(v => this.getStatusKey(v) === 'idle').length,
    stopped: this.vehicles().filter(v => this.getStatusKey(v) === 'stopped').length,
    offline: this.vehicles().filter(v => !v.last_seen || this.minutesSince(v.last_seen) > 5).length,
  }));

  // ── Template-accessible constants ─────────────────────────────────
  readonly STATUS_CONFIG = STATUS_CONFIG;
  readonly STYLE_OPTIONS = STYLE_OPTIONS;
  readonly STATUS_FILTER_KEYS: StatusKey[] = ['running', 'idle', 'stopped'];
  readonly nullFormatter = null;

  // ── Leaflet internals ─────────────────────────────────────────────
  private map: L.Map | null = null;
  private tileLayer: L.TileLayer | null = null;
  private markers = new Map<number, L.Marker>();
  private routePolyline: L.Polyline | null = null;
  private pollSub?: Subscription;
  private firstLoad = true;
  private lastFitKey = '';

  // ─────────────────────────────────────────────────────────────────
  ngAfterViewInit(): void {
    this.pageHeader.setActions(this.pageHeaderActions ?? null);
    // Expose a global so Leaflet popup buttons can call Angular router.
    (window as any).__fleetNavTo = (id: number, tab: 'live' | 'history' = 'live') => {
      this.ngZone.run(() => this.navigateToVehicle(id, tab));
    };
    this.initMap();
    this.startPolling();
  }

  ngOnDestroy(): void {
    delete (window as any).__fleetNavTo;
    this.pollSub?.unsubscribe();
    this.pageHeader.clearActions(this.pageHeaderActions);
    this.map?.remove();
    this.map = null;
  }

  private initMap(): void {
    this.map = L.map('live-map', { center: [20.5937, 78.9629], zoom: 5, zoomControl: true });
    const cfg = TILE_LAYERS[this.mapStyle()];
    this.tileLayer = L.tileLayer(cfg.url, { attribution: cfg.attribution, maxZoom: 19 }).addTo(this.map);

    // Register global for popup navigation (already set in ngAfterViewInit but safe to redo here).
    (window as any).__fleetNavTo = (id: number, tab: 'live' | 'history' = 'live') => {
      this.ngZone.run(() => this.navigateToVehicle(id, tab));
    };
  }

  private startPolling(): void {
    this.pollSub = timer(0, 3000).pipe(
      switchMap(() => { this.isFetching.set(true); return this.dashService.getFleetStatus(); })
    ).subscribe({
      next: data => {
        this.vehicles.set(data);
        this.loading.set(false);
        this.isFetching.set(false);
        this.updateMarkers();
      },
      error: () => { this.loading.set(false); this.isFetching.set(false); }
    });
  }

  refetch(): void {
    this.isFetching.set(true);
    this.dashService.getFleetStatus().subscribe({
      next: data => { this.vehicles.set(data); this.isFetching.set(false); this.updateMarkers(); },
      error: () => this.isFetching.set(false)
    });
  }

  // ── Status helpers ────────────────────────────────────────────────

  statusPillBg(key: StatusKey): string {
    const fill = STATUS_CONFIG[key].fill;
    return this.themeService.theme() === 'light'
      ? STATUS_CONFIG[key].bg
      : `${fill}26`;
  }

  getStatusKey(v: FleetVehicleStatus): StatusKey {
    if (!v.last_seen || this.minutesSince(v.last_seen) > 5) return 'stopped';
    if (v.ignition && v.movement) return 'running';
    if (v.ignition && !v.movement) return 'idle';
    return 'stopped';
  }

  private getIconState(v: FleetVehicleStatus): string {
    if (!v.last_seen || this.minutesSince(v.last_seen) > 5) return 'Offline';
    if (v.status === 'maintenance' || v.status === 'decommissioned') return 'Immobilize';
    if (v.satellites > 0 && v.satellites < 4) return 'LowGPS';
    if (v.ignition && v.movement) return 'Moving';
    if (v.ignition && !v.movement) return 'Idel';
    return 'Stopped';
  }

  private minutesSince(dateStr: string): number {
    return Math.floor((Date.now() - new Date(dateStr).getTime()) / 60000);
  }

  formatStatusAge(v: FleetVehicleStatus): string {
    const st = this.getStatusKey(v);
    const label = STATUS_CONFIG[st].label;
    if (!v.last_seen) return `${label}: no recent data`;
    const minutes = Math.max(0, this.minutesSince(v.last_seen));
    if (minutes < 1) return `${label}: just now`;
    if (minutes < 60) return `${label}: ${minutes} min`;
    const hours = Math.floor(minutes / 60);
    const mins = minutes % 60;
    if (hours < 24) return `${label}: ${hours} hr${hours > 1 ? 's' : ''}${mins ? ` ${mins} min` : ''}`;
    const days = Math.floor(hours / 24);
    const remH = hours % 24;
    return `${label}: ${days} day${days > 1 ? 's' : ''}${remH ? ` ${remH} hrs` : ''}`;
  }

  formatAddress(v: FleetVehicleStatus): string {
    return v.address?.trim() || `Near ${this.formatCoordinates(v)}`;
  }

  formatCoordinates(v: FleetVehicleStatus): string {
    if (!v.latitude || !v.longitude) return 'Coordinates unavailable';
    return `${Number(v.latitude).toFixed(6)}, ${Number(v.longitude).toFixed(6)}`;
  }

  formatLastSeen(v: FleetVehicleStatus): string {
    if (!v.last_seen) return 'Unknown';
    return new Date(v.last_seen).toLocaleString('en-GB', {
      day: '2-digit', month: 'short', year: 'numeric',
      hour: '2-digit', minute: '2-digit', second: '2-digit'
    });
  }

  batteryVoltage(v: FleetVehicleStatus): string {
    return v.battery_voltage_mv ? `${(v.battery_voltage_mv / 1000).toFixed(2)} V` : 'N/A';
  }

  gsmStrength(v: FleetVehicleStatus): string {
    return `${Math.min(100, (v.gsm_signal || 0) * 20)} %`;
  }

  odometer(v: FleetVehicleStatus): string {
    return v.odometer_m ? `${(v.odometer_m / 1000).toFixed(1)} km` : 'N/A';
  }

  filterToggle(key: StatusKey): void {
    this.filterStatus.set(this.filterStatus() === key ? 'all' : key);
    // Refit map to newly filtered set (mirrors React FleetBounds behaviour)
    if (this.map) this.updateMarkers();
  }

  onSearchChange(value: string): void {
    this.searchText.set(value);
    if (this.map) this.updateMarkers();
  }

  // ── Leaflet ───────────────────────────────────────────────────────

  private updateMarkers(): void {
    if (!this.map) return;
    // Use filteredVehicles so the map mirrors the sidebar filter (same as React)
    const data = this.filteredVehicles();
    const showLabel = this.showVehicleNumber();
    const size = this.iconSize();
    const seen = new Set<number>();
    const validPositions: L.LatLngExpression[] = [];

    for (const v of data) {
      if (!v.latitude || !v.longitude || (v.latitude === 0 && v.longitude === 0)) continue;
      seen.add(v.id);
      const latlng: L.LatLngTuple = [v.latitude, v.longitude];
      validPositions.push(latlng);
      const icon = this.createVehicleIcon(v, size, showLabel ? v.registration_number : undefined);
      const popup = this.buildPopup(v);

      const existing = this.markers.get(v.id);
      if (existing) {
        existing.setLatLng(latlng).setIcon(icon).setPopupContent(popup);
      } else {
        const marker = L.marker(latlng, { icon }).bindPopup(popup, {
          className: 'fleet-popup',
          closeButton: false,
          autoPan: true,
          offset: [0, -4],
          minWidth: 330,
          maxWidth: 360,
        });
        // Use vehicle id to look up the latest data at click time, avoiding stale closure
        const vehicleId = v.id;
        marker.on('click', () => this.ngZone.run(() => {
          const latest = this.vehicles().find(x => x.id === vehicleId);
          if (latest) this.selectVehicle(latest);
        }));
        marker.addTo(this.map!);
        this.markers.set(v.id, marker);
      }
    }

    for (const [id, marker] of this.markers) {
      if (!seen.has(id)) { marker.remove(); this.markers.delete(id); }
    }

    // Auto-fit: on first load snap to fleet; after that only refit when the set of vehicles changes
    if (validPositions.length > 0) {
      const fitKey = [...seen].sort().join(',');
      if (this.firstLoad) {
        this.firstLoad = false;
        this.lastFitKey = fitKey;
        if (validPositions.length === 1) {
          this.map.setView(validPositions[0] as L.LatLngExpression, 13);
        } else {
          this.map.fitBounds(L.latLngBounds(validPositions as L.LatLngTuple[]), {
            paddingTopLeft: [28, 28], paddingBottomRight: [28, 28], maxZoom: 12, animate: true,
          });
        }
      } else if (fitKey !== this.lastFitKey) {
        // New vehicle appeared or disappeared — refit quietly
        this.lastFitKey = fitKey;
        if (validPositions.length > 1 && !this.detailModalOpen()) {
          this.map.fitBounds(L.latLngBounds(validPositions as L.LatLngTuple[]), {
            paddingTopLeft: [28, 28], paddingBottomRight: [28, 28], maxZoom: 12, animate: true,
          });
        }
      }
    }
  }

  private createVehicleIcon(v: FleetVehicleStatus, size: number, label?: string): L.DivIcon {
    const folder = VEHICLE_ICON_DIRS[(v.vehicle_type || 'car').toLowerCase()] || 'Cars';
    const state = this.getIconState(v);
    const iconUrl = `/VehicleIcons/${folder}/${state}.png`;
    const imageSize = Math.max(18, size);
    const stColor = STATUS_CONFIG[this.getStatusKey(v)].fill;
    const labelHtml = label
      ? `<div class="fleet-marker-label">${label}</div>`
      : '';

    return L.divIcon({
      html: `<div class="fleet-marker">
        <img class="fleet-marker-img"
          src="${iconUrl}"
          style="width:${imageSize}px;height:auto;transform:rotate(${v.angle_deg || 0}deg);"
          onerror="this.style.display='none';this.nextElementSibling.style.display='block';" />
        <div class="fleet-marker-fallback" style="display:none;width:${imageSize}px;height:${imageSize}px;border-radius:50%;background:${stColor};border:2px solid white;box-shadow:0 2px 6px rgba(0,0,0,0.3);"></div>
        ${labelHtml}
      </div>`,
      className: 'fleet-marker-shell',
      iconSize: [Math.max(imageSize + 42, 92), imageSize + (label ? 22 : 0)],
      iconAnchor: [Math.max(imageSize + 42, 92) / 2, imageSize / 2],
      popupAnchor: [0, -(imageSize / 2 + 6)],
    });
  }

  private buildPopup(v: FleetVehicleStatus): string {
    const st = STATUS_CONFIG[this.getStatusKey(v)];
    return `<div style="width:330px;font-family:Inter,Arial,sans-serif;">
      <div style="padding:16px 16px 12px;background:linear-gradient(135deg,#0f172a,#164e63);">
        <div style="display:flex;justify-content:space-between;gap:12px;align-items:flex-start;">
          <div style="min-width:0;">
            <div style="font-size:21px;font-weight:900;line-height:1;color:#fff;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;">${v.registration_number || v.name}</div>
            <div style="margin-top:7px;color:#bae6fd;font-size:12px;font-weight:700;">${v.name || 'Vehicle'} / ${this.formatStatusAge(v)}</div>
          </div>
          <div style="border-radius:999px;background:${st.bg};color:${st.text};padding:4px 9px;font-size:11px;font-weight:900;white-space:nowrap;">${st.label}</div>
        </div>
        <div style="display:flex;gap:8px;margin-top:13px;color:#e2e8f0;font-size:12px;font-weight:750;line-height:1.35;">
          <span style="color:#5eead4;">Location</span>
          <span style="overflow:hidden;display:-webkit-box;-webkit-line-clamp:2;-webkit-box-orient:vertical;">${this.formatAddress(v)}</span>
        </div>
      </div>
      <div style="padding:12px 14px 14px;background:var(--bg-card);color:var(--text-primary);">
        <div style="display:grid;grid-template-columns:repeat(3,1fr);gap:8px;margin-bottom:12px;">
          <div style="border:1px solid var(--border-medium);border-radius:10px;padding:8px;background:var(--bg-card-elevated);">
            <div style="font-size:10px;color:var(--text-muted);font-weight:800;text-transform:uppercase;">Speed</div>
            <div style="margin-top:4px;font-size:13px;font-weight:900;">${v.speed_kmh || 0} km/h</div>
          </div>
          <div style="border:1px solid var(--border-medium);border-radius:10px;padding:8px;background:var(--bg-card-elevated);">
            <div style="font-size:10px;color:var(--text-muted);font-weight:800;text-transform:uppercase;">Ignition</div>
            <div style="margin-top:4px;font-size:13px;font-weight:900;">${v.ignition ? 'ON' : 'OFF'}</div>
          </div>
          <div style="border:1px solid var(--border-medium);border-radius:10px;padding:8px;background:var(--bg-card-elevated);">
            <div style="font-size:10px;color:var(--text-muted);font-weight:800;text-transform:uppercase;">Battery</div>
            <div style="margin-top:4px;font-size:13px;font-weight:900;">${this.batteryVoltage(v)}</div>
          </div>
        </div>
        <div style="display:grid;grid-template-columns:1fr 1fr;gap:8px;margin-bottom:12px;font-size:12px;">
          <div><span style="display:block;color:var(--text-muted);font-weight:800;">Driver</span><strong>${v.driver_name?.trim() || 'Unassigned'}</strong></div>
          <div><span style="display:block;color:var(--text-muted);font-weight:800;">Coordinates</span><strong>${this.formatCoordinates(v)}</strong></div>
        </div>
        <div style="display:grid;grid-template-columns:1fr 1fr;gap:8px;">
          <button onclick="window.__fleetNavTo(${v.id}, 'live')" style="height:36px;border:0;border-radius:9px;background:#0f766e;color:#fff;font-size:12px;font-weight:900;cursor:pointer;">Open live</button>
          <button onclick="window.__fleetNavTo(${v.id}, 'history')" style="height:36px;border:1px solid var(--border-medium);border-radius:9px;background:var(--bg-card);color:var(--text-primary);font-size:12px;font-weight:900;cursor:pointer;">History</button>
        </div>
      </div>
    </div>`;
  }

  previewVehicle(v: FleetVehicleStatus): void {
    if (this.selectedVehicle()?.id === v.id) return;
    this.selectVehicle(v);
  }

  selectVehicle(v: FleetVehicleStatus, openDetails = false): void {
    this.selectedVehicle.set(v);
    if (openDetails) { this.detailModalOpen.set(true); }
    if (v.latitude && v.longitude) {
      const marker = this.markers.get(v.id);
      const openPopup = () => marker?.openPopup();
      if (this.map) {
        this.map.once('moveend', openPopup);
        this.map.flyTo([v.latitude, v.longitude], 16, { animate: true, duration: 0.45 });
      } else {
        openPopup();
      }
    }
    this.loadRoute(v);
  }

  private async loadRoute(v: FleetVehicleStatus): Promise<void> {
    this.drawRoute([]);
    try {
      const today = new Date().toISOString().split('T')[0];
      const response = await firstValueFrom(
        this.tripService.list({ vehicle_id: v.id, date_from: today })
      );
      const trips: any[] = (response as any).data || [];
      const activeTrip = trips.find((t: any) => t.status === 'active' || t.status === 'ongoing');
      if (activeTrip) {
        const routePoints = await firstValueFrom(this.tripService.getRoute(activeTrip.id));
        const points: [number, number][] = (routePoints as any[])
          .filter(p => p.latitude && p.longitude)
          .map(p => [p.latitude, p.longitude] as [number, number]);
        this.drawRoute(points);
      }
    } catch { /* silently ignore */ }
  }

  private drawRoute(points: [number, number][]): void {
    if (this.routePolyline) { this.routePolyline.remove(); this.routePolyline = null; }
    if (!this.map || points.length < 2) return;
    this.routePolyline = L.polyline(points, {
      color: '#4F46E5', weight: 4, opacity: 0.75, dashArray: '8,5'
    }).addTo(this.map);
  }

  fitAll(): void {
    if (!this.map || this.markers.size === 0) return;
    const bounds = L.latLngBounds([...this.markers.values()].map(m => m.getLatLng()));
    this.map.fitBounds(bounds, { padding: [40, 40], maxZoom: 12, animate: true });
  }

  // ── Map Options Drawer ────────────────────────────────────────────

  openMapOptions(): void {
    this.draftStyle.set(this.mapStyle());
    this.draftShowVehicleNumber.set(this.showVehicleNumber());
    this.draftIconSize.set(this.iconSize());
    this.mapOptionsOpen.set(true);
  }

  closeMapOptions(): void {
    this.mapOptionsOpen.set(false);
  }

  setDraftStyle(style: MapStyle): void {
    this.draftStyle.set(style);
  }

  applyMapOptions(): void {
    const newStyle = this.draftStyle();
    if (newStyle !== this.mapStyle()) {
      this.mapStyle.set(newStyle);
      if (this.map && this.tileLayer) {
        this.tileLayer.remove();
        const cfg = TILE_LAYERS[newStyle];
        this.tileLayer = L.tileLayer(cfg.url, { attribution: cfg.attribution, maxZoom: 19 }).addTo(this.map);
      }
    }
    this.showVehicleNumber.set(this.draftShowVehicleNumber());
    this.iconSize.set(this.draftIconSize());
    this.mapOptionsOpen.set(false);
    this.updateMarkers();
  }

  // ── Detail Modal ──────────────────────────────────────────────────

  openDetailModal(v: FleetVehicleStatus): void {
    this.selectedVehicle.set(v);
    this.detailModalOpen.set(true);
  }

  closeModal(): void {
    this.detailModalOpen.set(false);
    this.drawRoute([]);
  }

  navigateToVehicle(id: number, tab: 'live' | 'history' = 'live'): void {
    this.router.navigate(['/vehicles', id, 'details'], { queryParams: { tab } });
  }

  getDetailFields(v: FleetVehicleStatus): Array<{ label: string; value: string | number }> {
    return [
      { label: 'Vehicle',               value: v.name },
      { label: 'Driver',                value: v.driver_name?.trim() || 'Unassigned' },
      { label: 'Fuel',                  value: 'N/A' },
      { label: 'Temperature',           value: 'N/A' },
      { label: 'GPS Satellites',        value: v.satellites || 'N/A' },
      { label: 'Ignition',              value: v.ignition ? 'ON' : 'OFF' },
      { label: 'Speed',                 value: `${v.speed_kmh || 0} km/h` },
      { label: 'Vehicle Battery Voltage', value: this.batteryVoltage(v) },
      { label: 'Device Battery %',      value: v.battery_voltage_mv ? `${Math.min(100, Math.round((v.battery_voltage_mv / 4200) * 100))} %` : 'N/A' },
      { label: 'Orientation Value',     value: v.angle_deg || 0 },
      { label: 'Device External Power', value: v.external_voltage_mv ? 'ON' : 'N/A' },
      { label: 'GSM Strength',          value: this.gsmStrength(v) },
      { label: 'Status Duration',       value: this.formatStatusAge(v) },
      { label: 'Device Odometer Value', value: this.odometer(v) },
      { label: 'Coordinates',           value: this.formatCoordinates(v) },
      { label: 'Last Update',           value: this.formatLastSeen(v) },
    ];
  }

  hideImgOnError(event: Event): void {
    (event.target as HTMLElement).style.display = 'none';
  }
}
