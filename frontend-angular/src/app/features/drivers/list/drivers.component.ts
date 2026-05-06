import { AfterViewInit, Component, ChangeDetectionStrategy, inject, signal, OnDestroy, OnInit, TemplateRef, ViewChild } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { ReactiveFormsModule, FormBuilder, FormGroup, Validators } from '@angular/forms';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzModalModule } from 'ng-zorro-antd/modal';
import { NzFormModule } from 'ng-zorro-antd/form';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzTagModule } from 'ng-zorro-antd/tag';
import { NzPopconfirmModule } from 'ng-zorro-antd/popconfirm';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzSpaceModule } from 'ng-zorro-antd/space';
import { NzToolTipModule } from 'ng-zorro-antd/tooltip';
import { NzEmptyModule } from 'ng-zorro-antd/empty';
import { NzDatePickerModule } from 'ng-zorro-antd/date-picker';
import { DriverService } from '@core/services/driver.service';
import { VehicleService } from '@core/services/vehicle.service';
import { Driver, DriverCreate } from '@core/models/driver.model';
import { Vehicle } from '@core/models/vehicle.model';
import { StatusBadgeComponent } from '@shared/components/status-badge/status-badge.component';
import { PageHeaderService } from '../../../layout/page-header/page-header.service';

@Component({
  selector: 'app-drivers',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, FormsModule, ReactiveFormsModule, NzCardModule, NzTableModule, NzButtonModule,
    NzIconModule, NzModalModule, NzFormModule, NzInputModule, NzSelectModule,
    NzTagModule, NzPopconfirmModule, NzSpaceModule, NzToolTipModule, NzEmptyModule,
    NzDatePickerModule, StatusBadgeComponent
  ],
  templateUrl: './drivers.component.html',
  styleUrls: ['./drivers.component.scss']
})
export class DriversComponent implements OnInit, AfterViewInit, OnDestroy {
  private readonly driverService = inject(DriverService);
  private readonly vehicleService = inject(VehicleService);
  private readonly message = inject(NzMessageService);
  private readonly fb = inject(FormBuilder);
  private readonly pageHeader = inject(PageHeaderService);

  @ViewChild('pageHeaderActions') private pageHeaderActions?: TemplateRef<unknown>;

  drivers = signal<Driver[]>([]);
  vehicles = signal<Vehicle[]>([]);
  total = signal(0);
  loading = signal(true);
  saving = signal(false);

  modalVisible = signal(false);
  assignModalVisible = signal(false);
  editingDriver = signal<Driver | null>(null);
  assigningDriver = signal<Driver | null>(null);

  pageIndex = signal(1);
  pageSize = signal(20);
  searchText = signal('');
  statusFilter = signal<string | null>(null);

  form: FormGroup = this.fb.group({
    first_name:     ['', [Validators.required]],
    last_name:      ['', [Validators.required]],
    email:          ['', [Validators.email]],
    phone:          [''],
    license_number: [''],
    license_expiry: [null],
    license_type:   [''],
    employee_id:    [''],
    ibutton_key:    [''],
    ibutton_id:     [''],
    status:         ['active'],
    address:        [''],
  });

  assignForm: FormGroup = this.fb.group({
    vehicle_id: [null]
  });

  get modalTitle(): string { return this.editingDriver() ? 'Edit Driver' : 'Add Driver'; }

  ngAfterViewInit(): void {
    this.pageHeader.setActions(this.pageHeaderActions ?? null);
  }

  ngOnDestroy(): void {
    this.pageHeader.clearActions(this.pageHeaderActions);
  }

  ngOnInit(): void {
    this.load();
    this.loadVehicles();
  }

  load(): void {
    this.loading.set(true);
    this.driverService.list({
      page: this.pageIndex(),
      page_size: this.pageSize(),
      search: this.searchText() || undefined,
      status: this.statusFilter() || undefined
    })
      .subscribe({ next: res => { this.drivers.set(res.data); this.total.set(res.total); this.loading.set(false); }, error: () => this.loading.set(false) });
  }

  loadVehicles(): void {
    this.vehicleService.list({ page_size: 200, status: 'active' }).subscribe({ next: res => this.vehicles.set(res.data) });
  }

  openCreate(): void { this.editingDriver.set(null); this.form.reset(); this.modalVisible.set(true); }
  openEdit(d: Driver): void { this.editingDriver.set(d); this.form.patchValue(d); this.modalVisible.set(true); }
  closeModal(): void { this.modalVisible.set(false); }

  openAssign(d: Driver): void {
    this.assigningDriver.set(d);
    this.assignForm.patchValue({ vehicle_id: d.current_vehicle_id || d.vehicle_id });
    this.assignModalVisible.set(true);
  }

  save(): void {
    if (this.form.invalid) { this.form.markAllAsTouched(); return; }
    this.saving.set(true);
    const val = this.form.value as DriverCreate;
    const op = this.editingDriver() ? this.driverService.update(this.editingDriver()!.id, val) : this.driverService.create(val);
    op.subscribe({
      next: () => { this.message.success(`Driver ${this.editingDriver() ? 'updated' : 'created'}`); this.saving.set(false); this.modalVisible.set(false); this.load(); },
      error: err => { this.message.error(err?.error?.message || 'Error'); this.saving.set(false); }
    });
  }

  saveAssign(): void {
    const d = this.assigningDriver();
    if (!d) return;
    this.driverService.assignVehicle(d.id, this.assignForm.value.vehicle_id).subscribe({
      next: () => { this.message.success('Vehicle assigned'); this.assignModalVisible.set(false); this.load(); },
      error: err => this.message.error(err?.error?.message || 'Error')
    });
  }

  delete(id: number): void {
    this.driverService.delete(id).subscribe({ next: () => { this.message.success('Driver deleted'); this.load(); }, error: err => this.message.error(err?.error?.message || 'Error') });
  }

  onSearch(v: string): void { this.searchText.set(v); this.pageIndex.set(1); this.load(); }
  onStatus(v: string | null): void { this.statusFilter.set(v); this.pageIndex.set(1); this.load(); }
  onPageChange(p: number): void { this.pageIndex.set(p); this.load(); }
}
