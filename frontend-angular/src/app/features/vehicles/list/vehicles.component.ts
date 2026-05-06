import {
  AfterViewInit, Component, ChangeDetectionStrategy, inject, signal, OnDestroy, OnInit, computed, TemplateRef, ViewChild
} from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { Router } from '@angular/router';
import { ReactiveFormsModule, FormBuilder, FormGroup, Validators } from '@angular/forms';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzModalModule, NzModalService } from 'ng-zorro-antd/modal';
import { NzFormModule } from 'ng-zorro-antd/form';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzDatePickerModule } from 'ng-zorro-antd/date-picker';
import { NzInputNumberModule } from 'ng-zorro-antd/input-number';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzTagModule } from 'ng-zorro-antd/tag';
import { NzPopconfirmModule } from 'ng-zorro-antd/popconfirm';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzSpaceModule } from 'ng-zorro-antd/space';
import { NzToolTipModule } from 'ng-zorro-antd/tooltip';
import { NzEmptyModule } from 'ng-zorro-antd/empty';
import { VehicleService } from '@core/services/vehicle.service';
import { Vehicle, VehicleCreate } from '@core/models/vehicle.model';
import { StatusBadgeComponent } from '@shared/components/status-badge/status-badge.component';
import { PageHeaderService } from '../../../layout/page-header/page-header.service';

@Component({
  selector: 'app-vehicles',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, FormsModule, ReactiveFormsModule, NzCardModule, NzTableModule, NzButtonModule,
    NzIconModule, NzModalModule, NzFormModule, NzInputModule, NzSelectModule,
    NzTagModule, NzPopconfirmModule, NzSpaceModule, NzToolTipModule, NzEmptyModule,
    NzDatePickerModule, NzInputNumberModule, StatusBadgeComponent
  ],
  templateUrl: './vehicles.component.html',
  styleUrls: ['./vehicles.component.scss']
})
export class VehiclesComponent implements OnInit, AfterViewInit, OnDestroy {
  private readonly vehicleService = inject(VehicleService);
  private readonly modal = inject(NzModalService);
  private readonly message = inject(NzMessageService);
  private readonly router = inject(Router);
  private readonly fb = inject(FormBuilder);
  private readonly pageHeader = inject(PageHeaderService);

  @ViewChild('pageHeaderActions') private pageHeaderActions?: TemplateRef<unknown>;

  vehicles = signal<Vehicle[]>([]);
  total = signal(0);
  loading = signal(true);
  saving = signal(false);

  modalVisible = signal(false);
  editingVehicle = signal<Vehicle | null>(null);

  pageIndex = signal(1);
  pageSize = signal(20);
  searchText = signal('');
  statusFilter = signal<string | null>(null);
  typeFilter = signal<string | null>(null);

  form: FormGroup = this.fb.group({
    name:         ['', [Validators.required]],
    registration_number: ['', [Validators.required]],
    vehicle_type: ['car', [Validators.required]],
    make:         [''],
    model:        [''],
    year:         [null],
    color:        [''],
    vin:          [''],
    fuel_type:    [''],
    status:       ['active'],
    odometer_km:  [null],
    insurance_number: [''],
    insurance_expiry: [null],
    registration_expiry: [null],
    purchase_date: [null],
    notes: [''],
  });

  readonly vehicleTypes = ['car', 'truck', 'bus', 'van', 'motorcycle', 'trailer'];
  readonly fuelTypes = ['petrol', 'diesel', 'electric', 'hybrid', 'cng'];

  get modalTitle(): string {
    return this.editingVehicle() ? 'Edit Vehicle' : 'Add Vehicle';
  }

  ngOnInit(): void { this.load(); }

  ngAfterViewInit(): void {
    this.pageHeader.setActions(this.pageHeaderActions ?? null);
  }

  ngOnDestroy(): void {
    this.pageHeader.clearActions(this.pageHeaderActions);
  }

  load(): void {
    this.loading.set(true);
    this.vehicleService.list({
      page: this.pageIndex(),
      page_size: this.pageSize(),
      search: this.searchText() || undefined,
      status: this.statusFilter() || undefined,
      type: this.typeFilter() || undefined
    }).subscribe({
      next: res => {
        this.vehicles.set(res.data);
        this.total.set(res.total);
        this.loading.set(false);
      },
      error: () => this.loading.set(false)
    });
  }

  openCreate(): void {
    this.editingVehicle.set(null);
    this.form.reset();
    this.modalVisible.set(true);
  }

  openEdit(v: Vehicle): void {
    this.editingVehicle.set(v);
    this.form.patchValue({
      ...v,
      registration_number: v.registration_number || v.plate_number,
      vehicle_type: v.vehicle_type || v.type,
      odometer_km: v.odometer_m ? Math.round(v.odometer_m / 1000) : null,
      insurance_expiry: v.insurance_expiry ? new Date(v.insurance_expiry) : null,
      registration_expiry: v.registration_expiry ? new Date(v.registration_expiry) : null,
      purchase_date: v.purchase_date ? new Date(v.purchase_date) : null,
    });
    this.modalVisible.set(true);
  }

  closeModal(): void { this.modalVisible.set(false); }

  save(): void {
    if (this.form.invalid) { this.form.markAllAsTouched(); return; }
    this.saving.set(true);
    const raw = this.form.value;
    const val: VehicleCreate = {
      ...raw,
      insurance_expiry: raw.insurance_expiry?.toISOString?.() ?? null,
      registration_expiry: raw.registration_expiry?.toISOString?.() ?? null,
      purchase_date: raw.purchase_date?.toISOString?.() ?? null,
    };
    delete (val as unknown as Record<string, unknown>)['odometer_km'];
    if (raw.odometer_km != null && raw.odometer_km !== '') {
      val.odometer_m = Math.round(Number(raw.odometer_km) * 1000);
    }
    const op = this.editingVehicle()
      ? this.vehicleService.update(this.editingVehicle()!.id, val)
      : this.vehicleService.create(val);

    op.subscribe({
      next: () => {
        this.message.success(`Vehicle ${this.editingVehicle() ? 'updated' : 'created'} successfully`);
        this.saving.set(false);
        this.modalVisible.set(false);
        this.load();
      },
      error: err => {
        this.message.error(err?.error?.message || 'An error occurred');
        this.saving.set(false);
      }
    });
  }

  delete(id: number): void {
    this.vehicleService.delete(id).subscribe({
      next: () => { this.message.success('Vehicle deleted'); this.load(); },
      error: err => this.message.error(err?.error?.message || 'Delete failed')
    });
  }

  viewDetails(id: number): void { this.router.navigate(['/vehicles', id, 'details']); }

  onSearch(v: string): void { this.searchText.set(v); this.pageIndex.set(1); this.load(); }
  onStatus(v: string | null): void { this.statusFilter.set(v); this.pageIndex.set(1); this.load(); }
  onType(v: string | null): void { this.typeFilter.set(v); this.pageIndex.set(1); this.load(); }
  onPageChange(p: number): void { this.pageIndex.set(p); this.load(); }
}
