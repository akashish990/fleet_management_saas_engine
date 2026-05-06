import {
  Component, ChangeDetectionStrategy, inject, signal, OnInit
} from '@angular/core';
import { CommonModule } from '@angular/common';
import { ReactiveFormsModule, FormBuilder, FormGroup, Validators } from '@angular/forms';
import { HttpClient, HttpParams } from '@angular/common/http';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzTabsModule } from 'ng-zorro-antd/tabs';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzTagModule } from 'ng-zorro-antd/tag';
import { NzModalModule } from 'ng-zorro-antd/modal';
import { NzFormModule } from 'ng-zorro-antd/form';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzDatePickerModule } from 'ng-zorro-antd/date-picker';
import { NzInputNumberModule } from 'ng-zorro-antd/input-number';
import { NzPopconfirmModule } from 'ng-zorro-antd/popconfirm';
import { NzSpaceModule } from 'ng-zorro-antd/space';
import { NzToolTipModule } from 'ng-zorro-antd/tooltip';
import { NzEmptyModule } from 'ng-zorro-antd/empty';
import { NzMessageService } from 'ng-zorro-antd/message';
import { Observable } from 'rxjs';
import { VehicleService } from '@core/services/vehicle.service';
import { Vehicle } from '@core/models/vehicle.model';
import {
  MaintenanceRecord, MaintenanceRecordCreate, MaintenanceSchedule, MaintenanceStatus
} from '@core/models/maintenance.model';
import { PaginatedResponse } from '@core/models/api-response.model';
import { environment } from '@env/environment';

// Inline maintenance service using HttpClient directly
class MaintenanceService {
  private readonly base = `${environment.apiUrl}/maintenance`;
  constructor(private http: HttpClient) {}

  listRecords(params?: Record<string, unknown>): Observable<PaginatedResponse<MaintenanceRecord>> {
    const p = new HttpParams({ fromObject: { ...(params || {}) } as Record<string, string> });
    return this.http.get<PaginatedResponse<MaintenanceRecord>>(`${this.base}/records`, { params: p });
  }
  createRecord(body: MaintenanceRecordCreate): Observable<MaintenanceRecord> {
    return this.http.post<MaintenanceRecord>(`${this.base}/records`, body);
  }
  updateRecord(id: number, body: Partial<MaintenanceRecordCreate>): Observable<MaintenanceRecord> {
    return this.http.put<MaintenanceRecord>(`${this.base}/records/${id}`, body);
  }
  deleteRecord(id: number): Observable<void> {
    return this.http.delete<void>(`${this.base}/records/${id}`);
  }
  listSchedules(params?: Record<string, unknown>): Observable<PaginatedResponse<MaintenanceSchedule>> {
    const p = new HttpParams({ fromObject: { ...(params || {}) } as Record<string, string> });
    return this.http.get<PaginatedResponse<MaintenanceSchedule>>(`${this.base}/schedules`, { params: p });
  }
  createSchedule(body: Partial<MaintenanceSchedule>): Observable<MaintenanceSchedule> {
    return this.http.post<MaintenanceSchedule>(`${this.base}/schedules`, body);
  }
  updateSchedule(id: number, body: Partial<MaintenanceSchedule>): Observable<MaintenanceSchedule> {
    return this.http.put<MaintenanceSchedule>(`${this.base}/schedules/${id}`, body);
  }
  deleteSchedule(id: number): Observable<void> {
    return this.http.delete<void>(`${this.base}/schedules/${id}`);
  }
}

@Component({
  selector: 'app-maintenance',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, ReactiveFormsModule, NzCardModule, NzTabsModule, NzTableModule,
    NzButtonModule, NzIconModule, NzTagModule, NzModalModule, NzFormModule,
    NzInputModule, NzSelectModule, NzDatePickerModule, NzInputNumberModule,
    NzPopconfirmModule, NzSpaceModule, NzToolTipModule, NzEmptyModule
  ],
  templateUrl: './maintenance.component.html',
  styleUrls: ['./maintenance.component.scss']
})
export class MaintenanceComponent implements OnInit {
  private readonly http = inject(HttpClient);
  private readonly vehicleService = inject(VehicleService);
  private readonly message = inject(NzMessageService);
  private readonly fb = inject(FormBuilder);
  private readonly maintService: MaintenanceService;

  constructor() {
    this.maintService = new MaintenanceService(this.http);
  }

  // Records
  records = signal<MaintenanceRecord[]>([]);
  recordsTotal = signal(0);
  recordsPage = signal(1);
  recordsLoading = signal(true);

  // Schedules
  schedules = signal<MaintenanceSchedule[]>([]);
  schedulesTotal = signal(0);
  schedulesPage = signal(1);
  schedulesLoading = signal(true);

  vehicles = signal<Vehicle[]>([]);
  saving = signal(false);

  recordModalVisible = signal(false);
  scheduleModalVisible = signal(false);
  editingRecord = signal<MaintenanceRecord | null>(null);
  editingSchedule = signal<MaintenanceSchedule | null>(null);

  readonly statuses: MaintenanceStatus[] = ['pending', 'in_progress', 'completed', 'cancelled'];

  recordForm: FormGroup = this.fb.group({
    vehicle_id:   [null, [Validators.required]],
    title:        ['', [Validators.required]],
    description:  [''],
    status:       ['pending', [Validators.required]],
    cost:         [null],
    odometer:     [null],
    performed_at: [null],
    notes:        [''],
  });

  scheduleForm: FormGroup = this.fb.group({
    vehicle_id:    [null, [Validators.required]],
    title:         ['', [Validators.required]],
    interval_days: [null],
    interval_km:   [null],
    next_due:      [null],
  });

  get recordModalTitle(): string {
    return this.editingRecord() ? 'Edit Record' : 'Add Maintenance Record';
  }
  get scheduleModalTitle(): string {
    return this.editingSchedule() ? 'Edit Schedule' : 'Add Schedule';
  }

  ngOnInit(): void {
    this.loadVehicles();
    this.loadRecords();
    this.loadSchedules();
  }

  loadVehicles(): void {
    this.vehicleService.list({ per_page: 200 }).subscribe({
      next: res => this.vehicles.set(res.data)
    });
  }

  loadRecords(): void {
    this.recordsLoading.set(true);
    this.maintService.listRecords({ page: this.recordsPage(), per_page: 20 }).subscribe({
      next: res => { this.records.set(res.data); this.recordsTotal.set(res.total); this.recordsLoading.set(false); },
      error: () => this.recordsLoading.set(false)
    });
  }

  loadSchedules(): void {
    this.schedulesLoading.set(true);
    this.maintService.listSchedules({ page: this.schedulesPage(), per_page: 20 }).subscribe({
      next: res => { this.schedules.set(res.data); this.schedulesTotal.set(res.total); this.schedulesLoading.set(false); },
      error: () => this.schedulesLoading.set(false)
    });
  }

  openCreateRecord(): void {
    this.editingRecord.set(null);
    this.recordForm.reset({ status: 'pending' });
    this.recordModalVisible.set(true);
  }

  openEditRecord(r: MaintenanceRecord): void {
    this.editingRecord.set(r);
    this.recordForm.patchValue({
      vehicle_id:   r.vehicle_id,
      title:        r.title,
      description:  r.description,
      status:       r.status,
      cost:         r.cost,
      odometer:     r.odometer,
      performed_at: r.performed_at ? new Date(r.performed_at) : null,
      notes:        r.notes,
    });
    this.recordModalVisible.set(true);
  }

  saveRecord(): void {
    if (this.recordForm.invalid) { this.recordForm.markAllAsTouched(); return; }
    this.saving.set(true);
    const val = this.recordForm.value;
    const body: MaintenanceRecordCreate = {
      vehicle_id:   val.vehicle_id,
      title:        val.title,
      description:  val.description,
      status:       val.status,
      cost:         val.cost,
      odometer:     val.odometer,
      performed_at: val.performed_at ? this.formatDate(val.performed_at) : undefined,
      notes:        val.notes,
    };
    const editing = this.editingRecord();
    const op = editing
      ? this.maintService.updateRecord(editing.id, body)
      : this.maintService.createRecord(body);
    op.subscribe({
      next: () => {
        this.message.success(`Record ${editing ? 'updated' : 'created'}`);
        this.saving.set(false);
        this.recordModalVisible.set(false);
        this.loadRecords();
      },
      error: err => { this.message.error(err?.error?.message || 'Error'); this.saving.set(false); }
    });
  }

  deleteRecord(id: number): void {
    this.maintService.deleteRecord(id).subscribe({
      next: () => { this.message.success('Record deleted'); this.loadRecords(); },
      error: err => this.message.error(err?.error?.message || 'Delete failed')
    });
  }

  openCreateSchedule(): void {
    this.editingSchedule.set(null);
    this.scheduleForm.reset();
    this.scheduleModalVisible.set(true);
  }

  openEditSchedule(s: MaintenanceSchedule): void {
    this.editingSchedule.set(s);
    this.scheduleForm.patchValue({
      vehicle_id:    s.vehicle_id,
      title:         s.title,
      interval_days: s.interval_days,
      interval_km:   s.interval_km,
      next_due:      s.next_due ? new Date(s.next_due) : null,
    });
    this.scheduleModalVisible.set(true);
  }

  saveSchedule(): void {
    if (this.scheduleForm.invalid) { this.scheduleForm.markAllAsTouched(); return; }
    this.saving.set(true);
    const val = this.scheduleForm.value;
    const body: Partial<MaintenanceSchedule> = {
      vehicle_id:    val.vehicle_id,
      title:         val.title,
      interval_days: val.interval_days,
      interval_km:   val.interval_km,
      next_due:      val.next_due ? this.formatDate(val.next_due) : undefined,
    };
    const editing = this.editingSchedule();
    const op = editing
      ? this.maintService.updateSchedule(editing.id, body)
      : this.maintService.createSchedule(body);
    op.subscribe({
      next: () => {
        this.message.success(`Schedule ${editing ? 'updated' : 'created'}`);
        this.saving.set(false);
        this.scheduleModalVisible.set(false);
        this.loadSchedules();
      },
      error: err => { this.message.error(err?.error?.message || 'Error'); this.saving.set(false); }
    });
  }

  deleteSchedule(id: number): void {
    this.maintService.deleteSchedule(id).subscribe({
      next: () => { this.message.success('Schedule deleted'); this.loadSchedules(); },
      error: err => this.message.error(err?.error?.message || 'Delete failed')
    });
  }

  formatDate(d: Date): string {
    return d.toISOString().split('T')[0];
  }

  statusColor(status: MaintenanceStatus): string {
    const map: Record<string, string> = {
      pending: 'gold', in_progress: 'processing', completed: 'success', cancelled: 'error'
    };
    return map[status] || 'default';
  }

  isOverdue(dateStr: string): boolean {
    return new Date(dateStr) < new Date();
  }
}
