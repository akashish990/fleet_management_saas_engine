import {
  Component, ChangeDetectionStrategy, inject, signal, OnInit, OnDestroy,
  AfterViewInit, ChangeDetectorRef
} from '@angular/core';
import { CommonModule } from '@angular/common';
import { ReactiveFormsModule, FormsModule, FormBuilder, FormGroup } from '@angular/forms';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzSliderModule } from 'ng-zorro-antd/slider';
import { NzSpinModule } from 'ng-zorro-antd/spin';
import { NzTagModule } from 'ng-zorro-antd/tag';
import { NzEmptyModule } from 'ng-zorro-antd/empty';
import { NzDatePickerModule } from 'ng-zorro-antd/date-picker';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzFormModule } from 'ng-zorro-antd/form';
import * as L from 'leaflet';
import { TripService } from '@core/services/trip.service';
import { VehicleService } from '@core/services/vehicle.service';
import { Trip, RoutePoint } from '@core/models/trip.model';
import { Vehicle } from '@core/models/vehicle.model';

@Component({
  selector: 'app-route-replay',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, FormsModule, ReactiveFormsModule, NzCardModule, NzButtonModule,
    NzIconModule, NzSelectModule, NzSliderModule, NzSpinModule,
    NzTagModule, NzEmptyModule, NzFormModule, NzDatePickerModule
  ],
  templateUrl: './route-replay.component.html',
  styleUrls: ['./route-replay.component.scss']
})
export class RouteReplayComponent implements OnInit, AfterViewInit, OnDestroy {
  private readonly tripService = inject(TripService);
  private readonly vehicleService = inject(VehicleService);
  private readonly message = inject(NzMessageService);
  private readonly cdr = inject(ChangeDetectorRef);

  vehicles = signal<Vehicle[]>([]);
  trips = signal<Trip[]>([]);
  routePoints = signal<RoutePoint[]>([]);

  selectedVehicleId = signal<number | null>(null);
  selectedTripId = signal<number | null>(null);
  selectedDate = signal<Date>(new Date());
  sliderIndex = signal(0);
  playing = signal(false);
  loadingTrips = signal(false);
  loadingRoute = signal(false);

  private map: L.Map | null = null;
  private routeLayer: L.Polyline | null = null;
  private vehicleMarker: L.Marker | null = null;
  private playInterval: ReturnType<typeof setInterval> | null = null;

  currentPoint = signal<RoutePoint | null>(null);

  ngOnInit(): void {
    this.loadVehicles();
  }

  ngAfterViewInit(): void {
    this.initMap();
  }

  ngOnDestroy(): void {
    this.stopPlayback();
    if (this.map) {
      this.map.remove();
      this.map = null;
    }
  }

  private initMap(): void {
    this.map = L.map('replay-map', {
      center: [20.5937, 78.9629],
      zoom: 5,
      zoomControl: true
    });

    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
      attribution: '© OpenStreetMap contributors',
      maxZoom: 19
    }).addTo(this.map);
  }

  loadVehicles(): void {
    this.vehicleService.list({ page_size: 200 }).subscribe({
      next: res => this.vehicles.set(res.data),
      error: () => this.message.error('Failed to load vehicles')
    });
  }

  onVehicleChange(vehicleId: number): void {
    this.selectedVehicleId.set(vehicleId);
    this.selectedTripId.set(null);
    this.trips.set([]);
    this.routePoints.set([]);
    this.clearMap();
    this.loadTrips(vehicleId);
  }

  onDateChange(date: Date | null): void {
    if (date) this.selectedDate.set(date);
    const vehicleId = this.selectedVehicleId();
    if (vehicleId) this.loadTrips(vehicleId);
  }

  loadTrips(vehicleId: number): void {
    this.loadingTrips.set(true);
    const day = this.selectedDate();
    const from = new Date(day); from.setHours(0, 0, 0, 0);
    const to = new Date(day); to.setHours(23, 59, 59, 999);
    this.tripService.list({
      vehicle_id: vehicleId,
      date_from: this.fmt(from),
      date_to: this.fmt(to),
      page_size: 50
    }).subscribe({
      next: res => { this.trips.set(res.data); this.loadingTrips.set(false); this.cdr.markForCheck(); },
      error: () => { this.message.error('Failed to load trips'); this.loadingTrips.set(false); }
    });
  }

  onTripChange(tripId: number): void {
    this.selectedTripId.set(tripId);
    this.sliderIndex.set(0);
    this.stopPlayback();
    this.clearMap();
    this.loadRoute(tripId);
  }

  loadRoute(tripId: number): void {
    this.loadingRoute.set(true);
    this.tripService.getRoute(tripId).subscribe({
      next: points => {
        const clean = points.filter(p => p.latitude && p.longitude && (p.latitude !== 0 || p.longitude !== 0));
        this.routePoints.set(clean);
        this.sliderIndex.set(0);
        this.loadingRoute.set(false);
        this.cdr.markForCheck();
        if (clean.length > 0) {
          this.drawRoute(clean);
          this.updateMarker(clean[0]);
        }
      },
      error: () => { this.message.error('Failed to load route'); this.loadingRoute.set(false); }
    });
  }

  private drawRoute(points: RoutePoint[]): void {
    if (!this.map) return;
    const latlngs = points.map(p => [p.latitude, p.longitude] as L.LatLngTuple);
    this.routeLayer = L.polyline(latlngs, { color: '#4F46E5', weight: 3, opacity: 0.8 }).addTo(this.map);

    if (latlngs.length > 0) {
      L.marker(latlngs[0], { icon: this.createIcon('green') })
        .bindPopup('Start').addTo(this.map);
      L.marker(latlngs[latlngs.length - 1], { icon: this.createIcon('red') })
        .bindPopup('End').addTo(this.map);
      this.map.fitBounds(this.routeLayer.getBounds(), { padding: [40, 40] });
    }
  }

  private updateMarker(point: RoutePoint): void {
    if (!this.map) return;
    const latlng: L.LatLngTuple = [point.latitude, point.longitude];
    if (this.vehicleMarker) {
      this.vehicleMarker.setLatLng(latlng);
    } else {
      this.vehicleMarker = L.marker(latlng, { icon: this.createIcon('blue') })
        .bindPopup(`Speed: ${this.pointSpeed(point)} km/h`).addTo(this.map);
    }
    this.vehicleMarker.getPopup()?.setContent(`Speed: ${this.pointSpeed(point)} km/h<br>${point.timestamp}`);
    this.currentPoint.set(point);
    this.cdr.markForCheck();
  }

  private createIcon(color: 'green' | 'red' | 'blue'): L.Icon {
    const colors = { green: '#10B981', red: '#EF4444', blue: '#4F46E5' };
    const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24">
      <circle cx="12" cy="12" r="8" fill="${colors[color]}" stroke="white" stroke-width="2"/>
    </svg>`;
    return L.icon({
      iconUrl: `data:image/svg+xml;base64,${btoa(svg)}`,
      iconSize: [24, 24],
      iconAnchor: [12, 12]
    });
  }

  private clearMap(): void {
    if (this.routeLayer) { this.routeLayer.remove(); this.routeLayer = null; }
    if (this.vehicleMarker) { this.vehicleMarker.remove(); this.vehicleMarker = null; }
    this.currentPoint.set(null);
  }

  onSliderChange(idx: number): void {
    this.sliderIndex.set(idx);
    const points = this.routePoints();
    if (points[idx]) { this.updateMarker(points[idx]); }
  }

  togglePlayback(): void {
    if (this.playing()) { this.stopPlayback(); } else { this.startPlayback(); }
  }

  private startPlayback(): void {
    const points = this.routePoints();
    if (!points.length) return;
    this.playing.set(true);
    this.playInterval = setInterval(() => {
      const next = this.sliderIndex() + 1;
      if (next >= points.length) { this.stopPlayback(); return; }
      this.sliderIndex.set(next);
      this.updateMarker(points[next]);
    }, 200);
  }

  private stopPlayback(): void {
    if (this.playInterval) { clearInterval(this.playInterval); this.playInterval = null; }
    this.playing.set(false);
  }

  resetReplay(): void {
    this.stopPlayback();
    this.sliderIndex.set(0);
    const points = this.routePoints();
    if (points.length) { this.updateMarker(points[0]); }
  }

  get sliderMax(): number { return Math.max(0, this.routePoints().length - 1); }

  pointSpeed(p: RoutePoint): number { return p.speed_kmh ?? p.speed ?? 0; }

  private fmt(d: Date): string {
    return d.toISOString().replace('T', ' ').slice(0, 19);
  }

  tripLabel(t: Trip): string {
    const start = new Date(t.start_timestamp || t.start_time || '').toLocaleDateString();
    return `Trip #${t.id} – ${start} (${t.distance ? t.distance.toFixed(1) + ' km' : t.status})`;
  }
}
