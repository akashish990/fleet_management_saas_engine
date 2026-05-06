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
import { NzUploadModule } from 'ng-zorro-antd/upload';
import { environment } from '@env/environment';
import { VehicleService } from '@core/services/vehicle.service';
import { Vehicle } from '@core/models/vehicle.model';
import { Document } from '@core/models/document.model';
import { PageHeaderService } from '../../layout/page-header/page-header.service';

@Component({
  selector: 'app-documents',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, ReactiveFormsModule, NzCardModule, NzTableModule, NzButtonModule,
    NzIconModule, NzModalModule, NzFormModule, NzInputModule, NzSelectModule,
    NzDatePickerModule, NzPopconfirmModule, NzSpaceModule, NzTagModule, NzUploadModule
  ],
  templateUrl: './documents.component.html',
  styleUrls: ['./documents.component.scss']
})
export class DocumentsComponent implements OnInit, AfterViewInit, OnDestroy {
  private readonly http = inject(HttpClient);
  private readonly vehicleService = inject(VehicleService);
  private readonly message = inject(NzMessageService);
  private readonly fb = inject(FormBuilder);
  private readonly pageHeader = inject(PageHeaderService);
  private readonly base = `${environment.apiUrl}/documents`;

  @ViewChild('pageHeaderActions') private pageHeaderActions?: TemplateRef<unknown>;

  documents = signal<Document[]>([]);
  vehicles = signal<Vehicle[]>([]);
  total = signal(0);

  ngAfterViewInit(): void { this.pageHeader.setActions(this.pageHeaderActions ?? null); }
  ngOnDestroy(): void { this.pageHeader.clearActions(this.pageHeaderActions); }
  loading = signal(true);
  saving = signal(false);
  modalVisible = signal(false);
  editing = signal<Document | null>(null);

  form: FormGroup = this.fb.group({
    vehicle_id:  [null],
    title:       ['', [Validators.required]],
    type:        [''],
    file_url:    ['', [Validators.required]],
    expiry_date: [null],
    notes:       ['']
  });

  readonly docTypes = ['Insurance', 'Registration', 'Permit', 'License', 'Inspection', 'Contract', 'Other'];

  get modalTitle(): string { return this.editing() ? 'Edit Document' : 'Add Document'; }

  ngOnInit(): void {
    this.load();
    this.vehicleService.list({ per_page: 200 }).subscribe({ next: r => this.vehicles.set(r.data) });
  }

  load(): void {
    this.loading.set(true);
    this.http.get<{ data: Document[]; total: number }>(this.base).subscribe({
      next: r => { this.documents.set(r.data); this.total.set(r.total); this.loading.set(false); },
      error: () => this.loading.set(false)
    });
  }

  openCreate(): void { this.editing.set(null); this.form.reset(); this.modalVisible.set(true); }
  openEdit(d: Document): void { this.editing.set(d); this.form.patchValue(d); this.modalVisible.set(true); }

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

  isExpiringSoon(expiryDate?: string): boolean {
    if (!expiryDate) return false;
    const days = Math.ceil((new Date(expiryDate).getTime() - Date.now()) / 86400000);
    return days <= 30 && days > 0;
  }

  isExpired(expiryDate?: string): boolean {
    if (!expiryDate) return false;
    return new Date(expiryDate) < new Date();
  }
}
