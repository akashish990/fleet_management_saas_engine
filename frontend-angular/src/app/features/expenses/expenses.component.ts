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
import { environment } from '@env/environment';
import { VehicleService } from '@core/services/vehicle.service';
import { Vehicle } from '@core/models/vehicle.model';
import { Expense, ExpenseCategory, ExpenseCreate } from '@core/models/expense.model';
import { PageHeaderService } from '../../layout/page-header/page-header.service';

@Component({
  selector: 'app-expenses',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, ReactiveFormsModule, NzCardModule, NzTableModule, NzButtonModule,
    NzIconModule, NzModalModule, NzFormModule, NzInputModule, NzSelectModule,
    NzDatePickerModule, NzPopconfirmModule, NzSpaceModule
  ],
  templateUrl: './expenses.component.html',
  styleUrls: ['./expenses.component.scss']
})
export class ExpensesComponent implements OnInit, AfterViewInit, OnDestroy {
  private readonly http = inject(HttpClient);
  private readonly vehicleService = inject(VehicleService);
  private readonly message = inject(NzMessageService);
  private readonly fb = inject(FormBuilder);
  private readonly pageHeader = inject(PageHeaderService);
  private readonly base = `${environment.apiUrl}/expenses`;

  @ViewChild('pageHeaderActions') private pageHeaderActions?: TemplateRef<unknown>;

  expenses = signal<Expense[]>([]);
  categories = signal<ExpenseCategory[]>([]);
  vehicles = signal<Vehicle[]>([]);
  total = signal(0);
  loading = signal(true);
  saving = signal(false);
  modalVisible = signal(false);
  editing = signal<Expense | null>(null);
  pageIndex = signal(1);

  form: FormGroup = this.fb.group({
    vehicle_id:  [null],
    category_id: [null],
    amount:      [null, [Validators.required, Validators.min(0.01)]],
    description: ['', [Validators.required]],
    date:        [null, [Validators.required]],
    notes:       ['']
  });

  get modalTitle(): string { return this.editing() ? 'Edit Expense' : 'Add Expense'; }

  ngOnInit(): void {
    this.load();
    this.vehicleService.list({ per_page: 200 }).subscribe({ next: r => this.vehicles.set(r.data) });
    this.http.get<ExpenseCategory[]>(`${this.base}/categories`).subscribe({ next: c => this.categories.set(c) });
  }

  ngAfterViewInit(): void { this.pageHeader.setActions(this.pageHeaderActions ?? null); }
  ngOnDestroy(): void { this.pageHeader.clearActions(this.pageHeaderActions); }

  load(): void {
    this.loading.set(true);
    const p = new HttpParams().set('page', this.pageIndex()).set('per_page', 20);
    this.http.get<{ data: Expense[]; total: number }>(this.base, { params: p }).subscribe({
      next: r => { this.expenses.set(r.data); this.total.set(r.total); this.loading.set(false); },
      error: () => this.loading.set(false)
    });
  }

  openCreate(): void { this.editing.set(null); this.form.reset(); this.modalVisible.set(true); }
  openEdit(e: Expense): void { this.editing.set(e); this.form.patchValue(e); this.modalVisible.set(true); }

  save(): void {
    if (this.form.invalid) { this.form.markAllAsTouched(); return; }
    this.saving.set(true);
    const op = this.editing()
      ? this.http.put(`${this.base}/${this.editing()!.id}`, this.form.value)
      : this.http.post(this.base, this.form.value);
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
