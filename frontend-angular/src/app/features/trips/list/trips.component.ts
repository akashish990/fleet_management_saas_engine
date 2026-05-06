import {
  AfterViewInit, Component, ChangeDetectionStrategy, inject, signal, OnDestroy, OnInit, computed, TemplateRef, ViewChild
} from '@angular/core';
import { CommonModule } from '@angular/common';
import { ReactiveFormsModule, FormBuilder, FormGroup } from '@angular/forms';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzTagModule } from 'ng-zorro-antd/tag';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzDatePickerModule } from 'ng-zorro-antd/date-picker';
import { NzFormModule } from 'ng-zorro-antd/form';
import { NzSpaceModule } from 'ng-zorro-antd/space';
import { NzToolTipModule } from 'ng-zorro-antd/tooltip';
import { NzEmptyModule } from 'ng-zorro-antd/empty';
import { NzPopconfirmModule } from 'ng-zorro-antd/popconfirm';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzDrawerModule } from 'ng-zorro-antd/drawer';
import { NzDescriptionsModule } from 'ng-zorro-antd/descriptions';
import { TripService } from '@core/services/trip.service';
import { VehicleService } from '@core/services/vehicle.service';
import { DriverService } from '@core/services/driver.service';
import { Trip, TripStatus } from '@core/models/trip.model';
import { RoutePoint } from '@core/models/trip.model';
import { Vehicle } from '@core/models/vehicle.model';
import { Driver } from '@core/models/driver.model';
import { PageHeaderService } from '../../../layout/page-header/page-header.service';

@Component({
  selector: 'app-trips',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, ReactiveFormsModule, NzCardModule, NzTableModule, NzButtonModule,
    NzIconModule, NzTagModule, NzSelectModule, NzDatePickerModule, NzFormModule,
    NzSpaceModule, NzToolTipModule, NzEmptyModule, NzPopconfirmModule,
    NzDrawerModule, NzDescriptionsModule
  ],
  templateUrl: './trips.component.html',
  styleUrls: ['./trips.component.scss']
})
export class TripsComponent implements OnInit, AfterViewInit, OnDestroy {
  private readonly tripService = inject(TripService);
  private readonly vehicleService = inject(VehicleService);
  private readonly driverService = inject(DriverService);
  private readonly message = inject(NzMessageService);
  private readonly fb = inject(FormBuilder);
  private readonly pageHeader = inject(PageHeaderService);

  @ViewChild('pageHeaderActions') private pageHeaderActions?: TemplateRef<unknown>;

  trips = signal<Trip[]>([]);
  total = signal(0);
  loading = signal(true);
  pageIndex = signal(1);
  pageSize = signal(20);

  vehicles = signal<Vehicle[]>([]);
  drivers = signal<Driver[]>([]);
  vehiclesLoading = signal(false);
  summary = signal<{ total_trips?: number; total_distance_km?: number; avg_speed_kmh?: number; max_speed_kmh?: number } | null>(null);
  detailOpen = signal(false);
  selectedTrip = signal<Trip | null>(null);
  routePoints = signal<RoutePoint[]>([]);
  routeLoading = signal(false);

  filterForm: FormGroup = this.fb.group({
    vehicle_id: [null],
    driver_id: [null],
    status: [null],
    date_from:  [null],
    date_to:    [null],
  });

  statusColors: Record<TripStatus, string> = {
    active:    'processing',
    ongoing:   'processing',
    completed: 'success',
    cancelled: 'error'
  };

  totalDistance = computed(() =>
    this.trips().reduce((sum, t) => sum + this.distanceKm(t), 0)
  );

  ngOnInit(): void {
    this.loadVehicles();
    this.driverService.list({ page_size: 100 }).subscribe({ next: r => this.drivers.set(r.data) });
    this.tripService.getSummary({ period: 'month' }).subscribe({ next: s => this.summary.set(s) });
    this.load();
  }

  ngAfterViewInit(): void {
    this.pageHeader.setActions(this.pageHeaderActions ?? null);
  }

  ngOnDestroy(): void {
    this.pageHeader.clearActions(this.pageHeaderActions);
  }

  loadVehicles(): void {
    this.vehiclesLoading.set(true);
    this.vehicleService.list({ page_size: 200 }).subscribe({
      next: res => { this.vehicles.set(res.data); this.vehiclesLoading.set(false); },
      error: () => this.vehiclesLoading.set(false)
    });
  }

  load(): void {
    this.loading.set(true);
    const f = this.filterForm.value;

    const params: Record<string, unknown> = {
      page:     this.pageIndex(),
      page_size: this.pageSize(),
    };
    if (f.vehicle_id) params['vehicle_id'] = f.vehicle_id;
    if (f.driver_id) params['driver_id'] = f.driver_id;
    if (f.status) params['status'] = f.status;
    if (f.date_from)  params['date_from']  = this.formatDate(f.date_from);
    if (f.date_to)    params['date_to']    = this.formatDate(f.date_to);

    this.tripService.list(params as Record<string, unknown> as Parameters<TripService['list']>[0]).subscribe({
      next: res => {
        this.trips.set(res.data);
        this.total.set(res.total);
        this.loading.set(false);
      },
      error: () => this.loading.set(false)
    });
  }

  applyFilter(): void {
    this.pageIndex.set(1);
    this.load();
  }

  clearFilter(): void {
    this.filterForm.reset({ vehicle_id: null, driver_id: null, status: null, date_from: null, date_to: null });
    this.pageIndex.set(1);
    this.load();
  }

  deleteTrip(id: number): void {
    this.tripService.delete(id).subscribe({
      next: () => { this.message.success('Trip deleted'); this.load(); },
      error: err => this.message.error(err?.error?.message || 'Delete failed')
    });
  }

  viewTrip(t: Trip): void {
    this.selectedTrip.set(t);
    this.detailOpen.set(true);
    this.routePoints.set([]);
    this.routeLoading.set(true);
    this.tripService.getRoute(t.id).subscribe({
      next: points => {
        this.routePoints.set(points.filter(p => p.latitude && p.longitude && (p.latitude !== 0 || p.longitude !== 0)));
        this.routeLoading.set(false);
      },
      error: () => this.routeLoading.set(false)
    });
  }

  closeDetail(): void {
    this.detailOpen.set(false);
    this.selectedTrip.set(null);
    this.routePoints.set([]);
  }

  onPageChange(page: number): void {
    this.pageIndex.set(page);
    this.load();
  }

  formatDate(d: Date | null): string {
    if (!d) return '';
    return d.toISOString().split('T')[0];
  }

  formatDuration(value: number | undefined): string {
    if (!value) return '-';
    const minutes = value > 1000 ? Math.round(value / 60) : value;
    const h = Math.floor(minutes / 60);
    const m = Math.round(minutes % 60);
    return h > 0 ? `${h}h ${m}m` : `${m}m`;
  }

  statusColor(status: TripStatus): string {
    return this.statusColors[status] || 'default';
  }

  tripStart(t: Trip): string | undefined { return t.start_timestamp || t.start_time; }
  tripEnd(t: Trip): string | undefined { return t.end_timestamp || t.end_time; }
  distanceKm(t: Trip): number { return t.distance_m != null ? t.distance_m / 1000 : (t.distance || 0); }
  durationValue(t: Trip): number | undefined { return t.duration_seconds ?? t.duration; }
  avgSpeed(t: Trip): number | undefined { return t.avg_speed_kmh ?? t.avg_speed; }
  maxSpeed(t?: Trip): number | undefined { return t ? (t.max_speed_kmh ?? t.max_speed) : undefined; }
}
