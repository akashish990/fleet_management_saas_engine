import {
  AfterViewInit, Component, ChangeDetectionStrategy, inject, signal, OnDestroy, OnInit, TemplateRef, ViewChild
} from '@angular/core';
import { CommonModule } from '@angular/common';
import { ReactiveFormsModule, FormBuilder, FormGroup, Validators } from '@angular/forms';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzTagModule } from 'ng-zorro-antd/tag';
import { NzModalModule } from 'ng-zorro-antd/modal';
import { NzFormModule } from 'ng-zorro-antd/form';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzSwitchModule } from 'ng-zorro-antd/switch';
import { NzSpaceModule } from 'ng-zorro-antd/space';
import { NzToolTipModule } from 'ng-zorro-antd/tooltip';
import { NzEmptyModule } from 'ng-zorro-antd/empty';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzPopconfirmModule } from 'ng-zorro-antd/popconfirm';
import { AdminService, Device } from '@core/services/admin.service';
import { VehicleService } from '@core/services/vehicle.service';
import { Vehicle } from '@core/models/vehicle.model';
import { PageHeaderService } from '../../../layout/page-header/page-header.service';

@Component({
  selector: 'app-admin-devices',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, ReactiveFormsModule, NzCardModule, NzTableModule, NzButtonModule,
    NzIconModule, NzTagModule, NzModalModule, NzFormModule, NzInputModule,
    NzSelectModule, NzSwitchModule, NzSpaceModule, NzToolTipModule, NzEmptyModule,
    NzPopconfirmModule
  ],
  templateUrl: './devices.component.html',
  styleUrls: ['./devices.component.scss']
})
export class AdminDevicesComponent implements OnInit, AfterViewInit, OnDestroy {
  private readonly adminService = inject(AdminService);
  private readonly vehicleService = inject(VehicleService);
  private readonly message = inject(NzMessageService);
  private readonly fb = inject(FormBuilder);
  private readonly pageHeader = inject(PageHeaderService);

  @ViewChild('pageHeaderActions') private pageHeaderActions?: TemplateRef<unknown>;

  devices = signal<Device[]>([]);
  vehicles = signal<Vehicle[]>([]);

  ngAfterViewInit(): void { this.pageHeader.setActions(this.pageHeaderActions ?? null); }
  ngOnDestroy(): void { this.pageHeader.clearActions(this.pageHeaderActions); }
  total = signal(0);
  pageIndex = signal(1);
  pageSize = signal(20);
  loading = signal(true);
  saving = signal(false);

  modalVisible = signal(false);
  editingDevice = signal<Device | null>(null);

  form: FormGroup = this.fb.group({
    imei:          ['', [Validators.required, Validators.pattern(/^\d{15}$/)]],
    serial_number: [''],
    model:         [''],
    firmware:      [''],
    vehicle_id:    [null],
    is_active:     [true],
  });

  get modalTitle(): string {
    return this.editingDevice() ? 'Edit Device' : 'Add Device';
  }

  ngOnInit(): void {
    this.loadVehicles();
    this.load();
  }

  loadVehicles(): void {
    this.vehicleService.list({ per_page: 200 }).subscribe({
      next: res => this.vehicles.set(res.data)
    });
  }

  load(): void {
    this.loading.set(true);
    this.adminService.listDevices({ page: this.pageIndex(), per_page: this.pageSize() }).subscribe({
      next: res => {
        this.devices.set(res.data);
        this.total.set(res.total);
        this.loading.set(false);
      },
      error: () => this.loading.set(false)
    });
  }

  openCreate(): void {
    this.editingDevice.set(null);
    this.form.reset({ is_active: true });
    this.form.get('imei')?.enable();
    this.modalVisible.set(true);
  }

  openEdit(d: Device): void {
    this.editingDevice.set(d);
    this.form.patchValue({
      imei:          d.imei,
      serial_number: d.serial_number,
      model:         d.model,
      firmware:      d.firmware,
      vehicle_id:    d.vehicle_id,
      is_active:     d.is_active,
    });
    this.form.get('imei')?.disable(); // IMEI is an identifier, shouldn't change
    this.modalVisible.set(true);
  }

  closeModal(): void { this.modalVisible.set(false); }

  save(): void {
    if (this.form.invalid) { this.form.markAllAsTouched(); return; }
    this.saving.set(true);
    const val = { ...this.form.value, imei: this.form.get('imei')?.value };
    const editing = this.editingDevice();

    const op = editing
      ? this.adminService.updateDevice(editing.id, val)
      : this.adminService.createDevice(val);

    op.subscribe({
      next: () => {
        this.message.success(`Device ${editing ? 'updated' : 'created'} successfully`);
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

  onPageChange(page: number): void { this.pageIndex.set(page); this.load(); }

  vehicleName(vehicleId: number | null | undefined): string {
    if (!vehicleId) return '—';
    const v = this.vehicles().find(v => v.id === vehicleId);
    return v ? `${v.name} (${v.plate_number})` : `Vehicle #${vehicleId}`;
  }
}
