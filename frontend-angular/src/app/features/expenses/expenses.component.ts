import {
  AfterViewInit, Component, ChangeDetectionStrategy, inject,
  signal, computed, OnDestroy, OnInit, TemplateRef, ViewChild
} from '@angular/core';
import { CommonModule } from '@angular/common';
import { ReactiveFormsModule, FormsModule, FormBuilder, FormGroup, Validators } from '@angular/forms';
import { HttpClient, HttpParams } from '@angular/common/http';
import { Store } from '@ngrx/store';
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
import { NzDividerModule } from 'ng-zorro-antd/divider';
import { NzSpinModule } from 'ng-zorro-antd/spin';
import { NzToolTipModule } from 'ng-zorro-antd/tooltip';
import { NzGridModule } from 'ng-zorro-antd/grid';
import { NzBadgeModule } from 'ng-zorro-antd/badge';
import { NzStatisticModule } from 'ng-zorro-antd/statistic';
import { NgxEchartsDirective } from 'ngx-echarts';
import type { EChartsOption } from 'echarts';
import { ThemeService } from '@core/services/theme.service';
import { environment } from '@env/environment';
import { VehicleService } from '@core/services/vehicle.service';
import { Vehicle } from '@core/models/vehicle.model';
import { Expense, ExpenseCategory, ExpenseDocument } from '@core/models/expense.model';
import { PageHeaderService } from '../../layout/page-header/page-header.service';
import { selectCurrentUser } from '@core/store/auth/auth.selectors';
import { TokenService } from '@core/services/token.service';

const COUNTRY_CURRENCY: Record<string, string> = {
  'India': '₹', 'IN': '₹', 'india': '₹',
  'United States': '$', 'US': '$', 'USA': '$',
  'United Kingdom': '£', 'GB': '£', 'UK': '£',
  'Germany': '€', 'DE': '€', 'France': '€', 'FR': '€',
  'Italy': '€', 'IT': '€', 'Spain': '€', 'ES': '€',
  'Japan': '¥', 'JP': '¥',
  'Australia': 'A$', 'AU': 'A$',
  'Canada': 'C$', 'CA': 'C$',
  'China': '¥', 'CN': '¥',
  'Brazil': 'R$', 'BR': 'R$',
  'South Africa': 'R', 'ZA': 'R',
  'UAE': 'AED', 'AE': 'AED',
  'Singapore': 'S$', 'SG': 'S$',
};

const EXPENSE_TYPE_COLORS: Record<string, string> = {
  'Repair': 'red', 'Service': 'blue', 'Oiling': 'orange',
  'Toll Tax': 'purple', 'Fueling': 'green', 'Others': 'default',
};

interface VehicleDriverInfo {
  registration_number: string;
  driver_name: string;
  driver_id: number | null;
}

interface ExpenseSummary {
  total_amount: number;
  count: number;
  series: { period: string; label: string; total: number }[];
  by_type: { expense_type: string; total: number }[];
  range: string;
}

@Component({
  selector: 'app-expenses',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, ReactiveFormsModule, FormsModule,
    NzCardModule, NzTableModule, NzButtonModule, NzIconModule,
    NzModalModule, NzFormModule, NzInputModule, NzSelectModule,
    NzDatePickerModule, NzPopconfirmModule, NzSpaceModule,
    NzTagModule, NzDividerModule, NzSpinModule, NzToolTipModule,
    NzGridModule, NzBadgeModule, NzStatisticModule, NgxEchartsDirective,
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
  private readonly store = inject(Store);
  private readonly tokenService = inject(TokenService);
  private readonly themeService = inject(ThemeService);
  private readonly base = `${environment.apiUrl}/expenses`;

  @ViewChild('pageHeaderActions') private pageHeaderActions?: TemplateRef<unknown>;

  expenses = signal<Expense[]>([]);
  categories = signal<ExpenseCategory[]>([]);
  vehicles = signal<Vehicle[]>([]);
  total = signal(0);
  loading = signal(true);
  saving = signal(false);
  modalVisible = signal(false);
  docsModalVisible = signal(false);
  editing = signal<Expense | null>(null);
  pageIndex = signal(1);
  selectedVehicleId: number | null = null;
  vehicleInfo = signal<VehicleDriverInfo | null>(null);
  stagedFiles = signal<File[]>([]);
  expenseDocs = signal<ExpenseDocument[]>([]);
  docsLoading = signal(false);
  currencySymbol = signal('$');
  editingDocs = signal<ExpenseDocument[]>([]);
  editingDocsLoading = signal(false);

  // Summary / chart
  summaryRange = signal<string>('30d');
  summary = signal<ExpenseSummary | null>(null);
  summaryLoading = signal(false);

  readonly timeRanges = [
    { label: 'Last 7 Days', value: '7d' },
    { label: 'Last 30 Days', value: '30d' },
    { label: 'Last 3 Months', value: '3m' },
    { label: 'Last 6 Months', value: '6m' },
    { label: 'Last Year', value: '1y' },
  ];

  readonly expenseTypes = ['Repair', 'Service', 'Oiling', 'Toll Tax', 'Fueling', 'Others'];
  readonly recipientTypes = ['Driver', 'Vendor', 'Consigner'];
  readonly acceptedFiles = '.pdf,.jpg,.jpeg,.png,.gif,.webp,.heic,.heif,.bmp,.tiff';

  form: FormGroup = this.fb.group({
    expense_type:   [null, Validators.required],
    expense_date:   [null, Validators.required],
    amount:         [null, [Validators.required, Validators.min(0.01)]],
    location:       [''],
    recipient_type: [null],
    invoice_number: [''],
    notes:          [''],
    category_id:    [null],
  });

  chartOptions = computed<EChartsOption>(() => {
    const cc = this.themeService.chartColors();
    const s = this.summary();
    const sym = this.currencySymbol();
    const series = s?.series ?? [];
    return {
      backgroundColor: 'transparent',
      grid: { left: 55, right: 16, top: 16, bottom: 32 },
      tooltip: {
        trigger: 'axis',
        backgroundColor: cc.tooltipBg,
        borderColor: cc.tooltipBorder,
        textStyle: { color: cc.tooltipText, fontSize: 12 },
        formatter: (p: any) => `${p[0].name}<br/><b>${sym}${Number(p[0].value).toLocaleString(undefined, { minimumFractionDigits: 2, maximumFractionDigits: 2 })}</b>`
      },
      xAxis: {
        type: 'category',
        data: series.map(i => i.label),
        axisLine: { lineStyle: { color: cc.axisColor } },
        axisTick: { show: false },
        axisLabel: { color: cc.axisLabel, fontSize: 11, rotate: series.length > 15 ? 30 : 0 }
      },
      yAxis: {
        type: 'value',
        axisLine: { show: false },
        axisTick: { show: false },
        splitLine: { lineStyle: { color: cc.splitLine } },
        axisLabel: {
          color: cc.axisLabel, fontSize: 10,
          formatter: (v: number) => v >= 1000 ? `${sym}${(v / 1000).toFixed(0)}K` : `${sym}${v}`
        }
      },
      series: [{
        type: 'bar',
        data: series.map(i => i.total),
        barMaxWidth: 40,
        itemStyle: {
          color: { type: 'linear', x: 0, y: 0, x2: 0, y2: 1,
            colorStops: [{ offset: 0, color: '#4F46E5' }, { offset: 1, color: '#818CF8' }] }
        },
        emphasis: { itemStyle: { color: '#6366F1' } }
      }]
    };
  });

  private readonly PIE_COLORS = [
    '#4F46E5', '#10B981', '#F59E0B', '#EF4444', '#8B5CF6', '#06B6D4', '#F97316',
  ];

  pieChartOptions = computed<EChartsOption>(() => {
    const cc = this.themeService.chartColors();
    const sym = this.currencySymbol();
    const byType = this.summary()?.by_type ?? [];
    return {
      backgroundColor: 'transparent',
      tooltip: {
        trigger: 'item',
        backgroundColor: cc.tooltipBg,
        borderColor: cc.tooltipBorder,
        textStyle: { color: cc.tooltipText, fontSize: 12 },
        formatter: (p: any) =>
          `${p.name}<br/><b>${sym}${Number(p.value).toLocaleString(undefined, { minimumFractionDigits: 2, maximumFractionDigits: 2 })}</b> (${p.percent}%)`
      },
      legend: {
        orient: 'vertical',
        right: 8,
        top: 'middle',
        textStyle: { color: cc.axisLabel, fontSize: 12 },
      },
      series: [{
        type: 'pie',
        radius: ['38%', '68%'],
        center: ['38%', '50%'],
        data: byType.map((item, i) => ({
          name: item.expense_type || 'Others',
          value: item.total,
          itemStyle: { color: this.PIE_COLORS[i % this.PIE_COLORS.length] },
        })),
        label: { show: false },
        emphasis: {
          label: { show: true, fontSize: 13, fontWeight: 'bold', color: cc.axisLabel },
        },
      }],
    };
  });

  get modalTitle(): string { return this.editing() ? 'Edit Expense' : 'Add Expense'; }

  driverFullName(e: Expense): string {
    if (!e.driver) return '—';
    return [e.driver.first_name, e.driver.last_name].filter(Boolean).join(' ') || '—';
  }

  ngOnInit(): void {
    this.load();
    this.loadSummary();
    this.vehicleService.list({ per_page: 200 }).subscribe({ next: r => this.vehicles.set(r.data) });
    this.http.get<ExpenseCategory[]>(`${this.base}/categories`).subscribe({ next: c => this.categories.set(c) });
    this.store.select(selectCurrentUser).subscribe(user => {
      if (user?.country) this.currencySymbol.set(COUNTRY_CURRENCY[user.country] ?? '$');
    });
  }

  ngAfterViewInit(): void { this.pageHeader.setActions(this.pageHeaderActions ?? null); }
  ngOnDestroy(): void { this.pageHeader.clearActions(this.pageHeaderActions); }

  load(): void {
    this.loading.set(true);
    const p = new HttpParams().set('page', this.pageIndex()).set('per_page', 20);
    this.http.get<{ data: Expense[]; total: number }>(this.base, { params: p }).subscribe({
      next: r => { this.expenses.set(r.data ?? []); this.total.set(r.total); this.loading.set(false); },
      error: () => this.loading.set(false)
    });
  }

  loadSummary(): void {
    this.summaryLoading.set(true);
    const p = new HttpParams().set('range', this.summaryRange());
    this.http.get<ExpenseSummary>(`${this.base}/summary`, { params: p }).subscribe({
      next: s => { this.summary.set(s); this.summaryLoading.set(false); },
      error: () => this.summaryLoading.set(false)
    });
  }

  onRangeChange(range: string): void {
    this.summaryRange.set(range);
    this.loadSummary();
  }

  openCreate(): void {
    this.editing.set(null);
    this.form.reset();
    this.selectedVehicleId = null;
    this.vehicleInfo.set(null);
    this.stagedFiles.set([]);
    this.editingDocs.set([]);
    this.modalVisible.set(true);
  }

  openEdit(e: Expense): void {
    this.editing.set(e);
    this.stagedFiles.set([]);
    this.selectedVehicleId = e.vehicle_id ?? null;
    this.form.patchValue({
      expense_type:   e.expense_type ?? null,
      expense_date:   e.expense_date ? new Date(e.expense_date) : null,
      amount:         e.amount,
      location:       e.location ?? '',
      recipient_type: e.recipient_type ?? null,
      invoice_number: e.invoice_number ?? '',
      notes:          e.notes ?? '',
      category_id:    e.category_id ?? null,
    });
    this.vehicleInfo.set(e.vehicle_id ? this.vehicleLookup(e.vehicle_id) : null);
    this.loadEditingDocs(e.id);
    this.modalVisible.set(true);
  }

  private loadEditingDocs(expenseId: number): void {
    this.editingDocsLoading.set(true);
    this.editingDocs.set([]);
    this.http.get<ExpenseDocument[]>(`${this.base}/${expenseId}/documents`).subscribe({
      next: docs => { this.editingDocs.set(docs ?? []); this.editingDocsLoading.set(false); },
      error: () => this.editingDocsLoading.set(false)
    });
  }

  deleteEditingDoc(docId: number): void {
    this.http.delete(`${this.base}/documents/${docId}`).subscribe({
      next: () => {
        this.message.success('Document deleted');
        this.editingDocs.update(docs => docs.filter(d => d.id !== docId));
      },
      error: err => this.message.error(err?.error?.message || 'Error')
    });
  }

  onVehicleChange(vehicleId: number | null | undefined): void {
    this.selectedVehicleId = vehicleId ?? null;
    this.vehicleInfo.set(vehicleId ? this.vehicleLookup(vehicleId) : null);
  }

  private vehicleLookup(vehicleId: number): VehicleDriverInfo | null {
    const v = this.vehicles().find(x => x.id === vehicleId);
    if (!v) return null;
    return {
      registration_number: v.registration_number ?? '',
      driver_name: v.driver_name ?? '',
      driver_id: v.assigned_driver_id ?? null,
    };
  }

  onFilesSelected(event: Event): void {
    const input = event.target as HTMLInputElement;
    if (input.files?.length) {
      this.stagedFiles.update(prev => [...prev, ...Array.from(input.files!)]);
    }
    input.value = '';
  }

  removeFile(index: number): void {
    this.stagedFiles.update(files => files.filter((_, i) => i !== index));
  }

  formatBytes(bytes: number): string {
    if (bytes < 1024) return bytes + ' B';
    if (bytes < 1_048_576) return (bytes / 1024).toFixed(1) + ' KB';
    return (bytes / 1_048_576).toFixed(1) + ' MB';
  }

  getExpenseTypeColor(type?: string): string {
    return EXPENSE_TYPE_COLORS[type ?? ''] ?? 'default';
  }

  getFileIcon(fileName: string): string {
    const ext = (fileName.split('.').pop() ?? '').toLowerCase();
    if (ext === 'pdf') return 'file-pdf';
    if (['jpg', 'jpeg', 'png', 'gif', 'webp', 'heic', 'bmp', 'tiff'].includes(ext)) return 'file-image';
    return 'file';
  }

  save(): void {
    if (this.form.invalid) { this.form.markAllAsTouched(); return; }
    this.saving.set(true);
    const raw = this.form.value;
    const expenseDateRFC3339 = this.toRFC3339(raw.expense_date);
    if (!expenseDateRFC3339) {
      this.message.error('Please select a valid expense date');
      this.saving.set(false);
      return;
    }
    const payload: Record<string, unknown> = {
      expense_type:   raw.expense_type,
      expense_date:   expenseDateRFC3339,
      amount:         Number(raw.amount),
      location:       raw.location || '',
      recipient_type: raw.recipient_type || '',
      invoice_number: raw.invoice_number || '',
      notes:          raw.notes || '',
      title:          raw.expense_type || 'Expense',
      description:    raw.expense_type || '',
    };
    const vid = this.selectedVehicleId;
    if (vid) payload['vehicle_id'] = vid;
    const did = this.vehicleInfo()?.driver_id;
    if (did) payload['driver_id'] = did;
    if (raw.category_id) payload['category_id'] = raw.category_id;

    const op = this.editing()
      ? this.http.put<Expense>(`${this.base}/${this.editing()!.id}`, payload)
      : this.http.post<Expense>(this.base, payload);

    op.subscribe({
      next: res => {
        const expenseId = this.editing()
          ? this.editing()!.id
          : ((res as any).id ?? (res as any).data?.id);
        const files = this.stagedFiles();
        if (files.length && expenseId) {
          this.uploadFiles(expenseId, files, () => {
            this.saving.set(false);
            this.modalVisible.set(false);
            this.load();
            this.loadSummary();
            this.message.success(`Saved with ${files.length} document(s)`);
          });
        } else {
          this.saving.set(false);
          this.modalVisible.set(false);
          this.load();
          this.loadSummary();
          this.message.success('Saved');
        }
      },
      error: err => {
        const msg = err?.error?.error || err?.error?.message || err?.message || 'Error saving expense';
        this.message.error(msg);
        this.saving.set(false);
      }
    });
  }

  private toRFC3339(val: Date | string | null): string | null {
    if (!val) return null;
    const d = val instanceof Date ? val : new Date(val);
    if (isNaN(d.getTime())) return null;
    const y  = d.getFullYear();
    const mo = String(d.getMonth() + 1).padStart(2, '0');
    const dd = String(d.getDate()).padStart(2, '0');
    return `${y}-${mo}-${dd}T00:00:00Z`;
  }

  private uploadFiles(expenseId: number, files: File[], done: () => void): void {
    let remaining = files.length;
    let errors = 0;
    files.forEach(file => {
      const fd = new FormData();
      fd.append('file', file, file.name);
      this.http.post(`${this.base}/${expenseId}/documents`, fd).subscribe({
        next: () => { if (--remaining === 0) done(); },
        error: () => { errors++; if (--remaining === 0) { if (errors) this.message.warning('Some files failed to upload'); done(); } }
      });
    });
  }

  delete(id: number): void {
    this.http.delete(`${this.base}/${id}`).subscribe({
      next: () => { this.message.success('Deleted'); this.load(); this.loadSummary(); },
      error: err => this.message.error(err?.error?.message || 'Error')
    });
  }

  viewDocuments(expense: Expense): void {
    this.docsLoading.set(true);
    this.docsModalVisible.set(true);
    this.expenseDocs.set([]);
    this.http.get<ExpenseDocument[]>(`${this.base}/${expense.id}/documents`).subscribe({
      next: docs => { this.expenseDocs.set(docs ?? []); this.docsLoading.set(false); },
      error: () => this.docsLoading.set(false)
    });
  }

  openDoc(docId: number): void {
    const token = this.tokenService.getToken();
    const url = `${environment.apiUrl}/expense-docs/${docId}/view?token=${token}`;
    this.http.get(url, { responseType: 'blob' }).subscribe({
      next: blob => {
        const objectUrl = URL.createObjectURL(blob);
        const win = window.open(objectUrl, '_blank');
        setTimeout(() => URL.revokeObjectURL(objectUrl), 30000);
        if (!win) this.message.warning('Pop-up blocked — please allow pop-ups for this site');
      },
      error: () => this.message.error('Could not load document')
    });
  }

  downloadDoc(docId: number, fileName: string): void {
    const token = this.tokenService.getToken();
    const url = `${environment.apiUrl}/expense-docs/${docId}/view?download=1&token=${token}`;
    this.http.get(url, { responseType: 'blob' }).subscribe({
      next: blob => {
        const objectUrl = URL.createObjectURL(blob);
        const a = document.createElement('a');
        a.href = objectUrl;
        a.download = fileName;
        document.body.appendChild(a);
        a.click();
        document.body.removeChild(a);
        URL.revokeObjectURL(objectUrl);
      },
      error: () => this.message.error('Could not download document')
    });
  }

  deleteDoc(docId: number): void {
    this.http.delete(`${this.base}/documents/${docId}`).subscribe({
      next: () => {
        this.message.success('Document deleted');
        this.expenseDocs.update(docs => docs.filter(d => d.id !== docId));
      },
      error: err => this.message.error(err?.error?.message || 'Error')
    });
  }
}
