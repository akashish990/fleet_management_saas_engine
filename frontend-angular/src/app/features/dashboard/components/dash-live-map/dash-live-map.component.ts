import {
  Component, Input, OnChanges, OnDestroy, AfterViewInit, effect,
  ChangeDetectionStrategy, ElementRef, ViewChild, PLATFORM_ID, inject
} from '@angular/core';
import { CommonModule, isPlatformBrowser } from '@angular/common';
import { FleetVehicleStatus } from '@core/models/dashboard.model';
import { ThemeService } from '@core/services/theme.service';
import { Router } from '@angular/router';

const MOCK_VEHICLES: Partial<FleetVehicleStatus>[] = [
  { id: 1, name: 'KA01AB1234', registration_number: 'KA01AB1234', status: 'running', latitude: 12.9716, longitude: 77.5946, speed_kmh: 45, driver_name: 'John Driver',    address: 'MG Road, Bangalore' },
  { id: 2, name: 'KA03CD5678', registration_number: 'KA03CD5678', status: 'idle',    latitude: 12.9352, longitude: 77.6245, speed_kmh: 0,  driver_name: 'Peter John',    address: 'Outer Ring Road' },
  { id: 3, name: 'KA02EF3456', registration_number: 'KA02EF3456', status: 'running', latitude: 13.0012, longitude: 77.5552, speed_kmh: 62, driver_name: 'Samuel Thomas', address: 'Hebbal, Bangalore' },
  { id: 4, name: 'KA05GH6789', registration_number: 'KA05GH6789', status: 'stopped', latitude: 12.9080, longitude: 77.6480, speed_kmh: 0,  driver_name: 'David Mathew',  address: 'Koramangala' },
  { id: 5, name: 'KA06IJ0123', registration_number: 'KA06IJ0123', status: 'running', latitude: 12.9800, longitude: 77.7200, speed_kmh: 55, driver_name: 'Robert John',   address: 'Whitefield, Bangalore' },
  { id: 6, name: 'KA07KL4567', registration_number: 'KA07KL4567', status: 'idle',    latitude: 12.9450, longitude: 77.5200, speed_kmh: 0,  driver_name: 'Michael Brown', address: 'Jayanagar, Bangalore' },
];

@Component({
  selector: 'app-dash-live-map',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [CommonModule],
  template: `
    <div class="map-card">
      <div class="map-header">
        <div class="map-title">
          <svg width="14" height="14" viewBox="0 0 24 24" fill="none"><path d="M12 2C8.13 2 5 5.13 5 9c0 5.25 7 13 7 13s7-7.75 7-13c0-3.87-3.13-7-7-7zm0 9.5c-1.38 0-2.5-1.12-2.5-2.5S10.62 6.5 12 6.5s2.5 1.12 2.5 2.5S13.38 11.5 12 11.5z" fill="#6366F1"/></svg>
          Live Fleet Map
        </div>
        <div class="map-controls">
          <select class="map-select">
            <option>All Vehicles</option>
            <option>Moving</option>
            <option>Idle</option>
            <option>Stopped</option>
          </select>
          <button class="map-fullscreen" type="button" (click)="openLiveMap()" title="Open full live map">Open</button>
        </div>
      </div>
      <div class="map-body" #mapContainer></div>
      <div class="map-legend">
        <span class="dot dot--moving"></span> Moving
        <span class="dot dot--idle"></span> Idle
        <span class="dot dot--stopped"></span> Stopped
        <span class="dot dot--offline"></span> Offline
      </div>
    </div>
  `,
  styles: [`
    :host {
      display: block;
      position: relative;
      z-index: 0;
    }
    .map-card {
      position: relative;
      z-index: 0;
      isolation: isolate;
      background: var(--bg-card);
      border-radius: 12px;
      border: 1px solid var(--border-subtle);
      backdrop-filter: var(--card-backdrop);
      box-shadow: var(--card-shadow);
      overflow: hidden;
      height: 100%;
      display: flex;
      flex-direction: column;
    }
    .map-header {
      display: flex;
      align-items: center;
      justify-content: space-between;
      padding: 12px 16px;
      border-bottom: 1px solid var(--border-subtle);
      flex-shrink: 0;
    }
    .map-title {
      display: flex;
      align-items: center;
      gap: 8px;
      font-weight: 600;
      font-size: 14px;
      color: var(--text-primary);
    }
    .map-controls { display: flex; align-items: center; gap: 8px; }
    .map-select {
      border: 1px solid var(--select-border);
      border-radius: 8px;
      padding: 5px 10px;
      font-size: 12px;
      color: var(--select-text);
      background: var(--select-bg);
      cursor: pointer;
      outline: none;
    }
    .map-fullscreen {
      background: var(--select-bg);
      border: 1px solid var(--select-border);
      border-radius: 8px;
      min-width: 46px;
      height: 30px;
      cursor: pointer;
      font-size: 11px;
      font-weight: 700;
      color: var(--select-text);
      display: flex;
      align-items: center;
      justify-content: center;
    }
    .map-body {
      position: relative;
      z-index: 0;
      flex: 1;
      min-height: 300px;
    }
    :host ::ng-deep .map-body .leaflet-container,
    :host ::ng-deep .map-body .leaflet-pane,
    :host ::ng-deep .map-body .leaflet-top,
    :host ::ng-deep .map-body .leaflet-bottom,
    :host ::ng-deep .map-body .leaflet-control-container {
      z-index: 0 !important;
    }
    :host ::ng-deep .map-body .leaflet-control {
      z-index: 1 !important;
    }
    :host ::ng-deep .map-body .leaflet-popup-pane {
      z-index: 2 !important;
    }
    .map-legend {
      display: flex;
      align-items: center;
      gap: 16px;
      padding: 8px 16px;
      font-size: 11px;
      color: var(--text-muted);
      border-top: 1px solid var(--border-subtle);
      flex-shrink: 0;
    }
    .dot {
      display: inline-block;
      width: 8px;
      height: 8px;
      border-radius: 50%;
    }
    .dot--moving  { background: #10B981; }
    .dot--idle    { background: #F59E0B; }
    .dot--stopped { background: #EF4444; }
    .dot--offline { background: #94A3B8; }
  `]
})
export class DashLiveMapComponent implements AfterViewInit, OnChanges, OnDestroy {
  @Input() vehicles: FleetVehicleStatus[] | null = null;
  @ViewChild('mapContainer', { static: true }) mapContainer!: ElementRef;

  private readonly platformId = inject(PLATFORM_ID);
  private readonly themeService = inject(ThemeService);
  private readonly router = inject(Router);
  private map: any;
  private tileLayer: any;
  private markers: any[] = [];
  private L: any;

  constructor() {
    effect(() => {
      const theme = this.themeService.theme();
      if (this.map && this.L) {
        this.updateTileLayer(theme);
        this.renderMarkers();
      }
    });
  }

  async ngAfterViewInit(): Promise<void> {
    if (!isPlatformBrowser(this.platformId)) return;
    const L = await import('leaflet');
    this.L = L;

    this.map = L.map(this.mapContainer.nativeElement, { zoomControl: true, attributionControl: false })
      .setView([12.9716, 77.5946], 12);

    this.updateTileLayer(this.themeService.theme());
    this.renderMarkers();
  }

  ngOnChanges(): void { if (this.map) this.renderMarkers(); }
  ngOnDestroy(): void { this.map?.remove(); }

  openLiveMap(): void {
    this.router.navigate(['/live-map']);
  }

  private updateTileLayer(theme: string): void {
    if (!this.L || !this.map) return;
    if (this.tileLayer) {
      this.tileLayer.remove();
    }
    const url = theme === 'light'
      ? 'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png'
      : 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png';
    this.tileLayer = this.L.tileLayer(url, { subdomains: 'abcd', maxZoom: 19 }).addTo(this.map);
  }

  private renderMarkers(): void {
    if (!this.L || !this.map) return;
    this.markers.forEach(m => m.remove());
    this.markers = [];

    const isLight = this.themeService.theme() === 'light';
    const popupBg       = isLight ? '#FFFFFF' : 'var(--bg-card-elevated)';
    const popupHdrBg    = isLight ? '#F8FAFC' : 'rgba(255,255,255,0.04)';
    const popupTitle    = isLight ? '#0F172A' : '#F1F5F9';
    const popupBody     = isLight ? '#64748B' : '#94A3B8';

    const data = (this.vehicles?.length ? this.vehicles : MOCK_VEHICLES) as FleetVehicleStatus[];
    const colorMap: Record<string, string> = { running: '#10B981', idle: '#F59E0B', stopped: '#EF4444', offline: '#94A3B8' };

    data.forEach(v => {
      if (!v.latitude || !v.longitude) return;
      const color = colorMap[v.status] || '#94A3B8';
      const icon = this.L.divIcon({
        html: `<div style="width:14px;height:14px;border-radius:50%;background:${color};border:2px solid rgba(255,255,255,0.8);box-shadow:0 0 10px ${color};cursor:pointer;"></div>`,
        className: '', iconSize: [14, 14], iconAnchor: [7, 7]
      });

      const popup = `
        <div style="font-family:Inter,sans-serif;min-width:190px;background:${popupBg};border-radius:10px;overflow:hidden">
          <div style="padding:10px 12px;background:${popupHdrBg};display:flex;align-items:center;justify-content:space-between">
            <b style="font-size:13px;color:${popupTitle}">${v.registration_number || v.name}</b>
            <span style="font-size:10px;padding:2px 8px;border-radius:99px;background:${color}25;color:${color};font-weight:700;text-transform:capitalize">${v.status}</span>
          </div>
          <div style="padding:10px 12px;font-size:12px;color:${popupBody};display:flex;flex-direction:column;gap:5px">
            <span>🚗 <b style="color:${popupTitle}">${v.speed_kmh ?? 0} km/h</b></span>
            <span>👤 <b style="color:${popupTitle}">${v.driver_name || 'No driver'}</b></span>
            <span>📍 ${v.address || 'Unknown'}</span>
          </div>
        </div>`;

      const marker = this.L.marker([v.latitude, v.longitude], { icon })
        .bindPopup(popup, { maxWidth: 240, className: 'fleet-popup' })
        .addTo(this.map);
      this.markers.push(marker);
    });
  }
}
