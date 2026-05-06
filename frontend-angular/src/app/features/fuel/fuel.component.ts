import { AfterViewInit, Component, ChangeDetectionStrategy, inject, signal, OnDestroy, OnInit, TemplateRef, ViewChild } from '@angular/core';
import { CommonModule } from '@angular/common';
import { ReactiveFormsModule, FormBuilder, FormGroup, Validators } from '@angular/forms';
import { HttpClient, HttpParams } from '@angular/common/http';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzModalModule } from 'ng-zorro-antd/modal';
import { NzFormModule } from 'ng-zorro-antd/form';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzDatePickerModule } from 'ng-zorro-antd/date-picker';
import { NzPopconfirmModule } from 'ng-zorro-antd/popconfirm';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzSpaceModule } from 'ng-zorro-antd/space';
import { NzTagModule } from 'ng-zorro-antd/tag';
import { environment } from '@env/environment';
import { VehicleService } from '@core/services/vehicle.service';
import { Vehicle } from '@core/models/vehicle.model';
import { PageHeaderService } from '../../layout/page-header/page-header.service';

interface FuelRecord {
  id: number;
  vehicle_id: number;
  date: string;
  liters: number;
  cost_per_liter: number;
  total_cost: number;
  odometer?: number;
  station?: string;
  vehicle?: { name: string; plate_number: string };
}

@Component({
  selector: 'app-fuel',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, ReactiveFormsModule, NzCardModule, NzTableModule, NzButtonModule,
    NzIconModule, NzModalModule, NzFormModule, NzInputModule, NzSelectModule,
    NzDatePickerModule, NzPopconfirmModule, NzSpaceModule, NzTagModule
  ],
  templateUrl: './fuel.component.html',
  styleUrls: ['./fuel.component.scss']
})
export class FuelComponent implements OnInit, AfterViewInit, OnDestroy {
  private readonly http = inject(HttpClient);
  private readonly vehicleService = inject(VehicleService);
  private readonly message = inject(NzMessageService);
  private readonly fb = inject(FormBuilder);
  private readonly pageHeader = inject(PageHeaderService);
  private readonly base = `${environment.apiUrl}/fuel`;

  @ViewChild('pageHeaderActions') private pageHeaderActions?: TemplateRef<unknown>;

  records = signal<FuelRecord[]>([]);
  vehicles = signal<Vehicle[]>([]);
  total = signal(0);
  loading = signal(true);
  saving = signal(false);
  modalVisible = signal(false);
  editing = signal<FuelRecord | null>(null);
  pageIndex = signal(1);

  form: FormGroup = this.fb.group({
    vehicle_id:     [null, [Validators.required]],
    date:           [null, [Validators.required]],
    liters:         [null, [Validators.required, Validators.min(0.1)]],
    cost_per_liter: [null, [Validators.required, Validators.min(0)]],
    total_cost:     [null],
    odometer:       [null],
    station:        ['']
  });

  ngAfterViewInit(): void { this.pageHeader.setActions(this.pageHeaderActions ?? null); }
  ngOnDestroy(): void { this.pageHeader.clearActions(this.pageHeaderActions); }

  get modalTitle(): string { return this.editing() ? 'Edit Fuel Record' : 'Add Fuel Record'; }

  ngOnInit(): void {
    this.load();
    this.vehicleService.list({ per_page: 200 }).subscribe({ next: r => this.vehicles.set(r.data) });
  }

  load(): void {
    this.loading.set(true);
    const p = new HttpParams().set('page', this.pageIndex()).set('per_page', 20);
    this.http.get<{ data: FuelRecord[]; total: number }>(this.base, { params: p }).subscribe({
      next: r => { this.records.set(r.data); this.total.set(r.total); this.loading.set(false); },
      error: () => this.loading.set(false)
    });
  }

  openCreate(): void { this.editing.set(null); this.form.reset(); this.modalVisible.set(true); }
  openEdit(r: FuelRecord): void { this.editing.set(r); this.form.patchValue(r); this.modalVisible.set(true); }

  save(): void {
    if (this.form.invalid) { this.form.markAllAsTouched(); return; }
    this.saving.set(true);
    const val = this.form.value;
    const op = this.editing()
      ? this.http.put(`${this.base}/${this.editing()!.id}`, val)
      : this.http.post(this.base, val);
    op.subscribe({
      next: () => { this.message.success('Saved'); this.saving.set(false); this.modalVisible.set(false); this.load(); },
      error: err => { this.message.error(err?.error?.message || 'Error'); this.saving.set(false); }
    });
  }

  delete(id: number): void {
    this.http.delete(`${this.base}/${id}`).subscribe({
      next: () => { this.message.success('Deleted'); this.load(); },
      error: err => this.message.error(err?.error?.message || 'Error')
    });
  }
}
