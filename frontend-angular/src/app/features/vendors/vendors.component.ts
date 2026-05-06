import { AfterViewInit, Component, ChangeDetectionStrategy, inject, signal, OnDestroy, OnInit, TemplateRef, ViewChild } from '@angular/core';
import { CommonModule } from '@angular/common';
import { ReactiveFormsModule, FormBuilder, FormGroup, Validators } from '@angular/forms';
import { HttpClient } from '@angular/common/http';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzModalModule } from 'ng-zorro-antd/modal';
import { NzFormModule } from 'ng-zorro-antd/form';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzPopconfirmModule } from 'ng-zorro-antd/popconfirm';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzSpaceModule } from 'ng-zorro-antd/space';
import { environment } from '@env/environment';
import { Vendor, VendorCreate } from '@core/models/vendor.model';
import { PageHeaderService } from '../../layout/page-header/page-header.service';

@Component({
  selector: 'app-vendors',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, ReactiveFormsModule, NzCardModule, NzTableModule, NzButtonModule,
    NzIconModule, NzModalModule, NzFormModule, NzInputModule, NzPopconfirmModule, NzSpaceModule
  ],
  templateUrl: './vendors.component.html',
  styleUrls: ['./vendors.component.scss']
})
export class VendorsComponent implements OnInit, AfterViewInit, OnDestroy {
  private readonly http = inject(HttpClient);
  private readonly message = inject(NzMessageService);
  private readonly fb = inject(FormBuilder);
  private readonly pageHeader = inject(PageHeaderService);
  private readonly base = `${environment.apiUrl}/vendors`;

  @ViewChild('pageHeaderActions') private pageHeaderActions?: TemplateRef<unknown>;

  vendors = signal<Vendor[]>([]);
  loading = signal(true);
  saving = signal(false);
  modalVisible = signal(false);
  editing = signal<Vendor | null>(null);

  form: FormGroup = this.fb.group({
    name:           ['', [Validators.required]],
    contact_person: [''],
    email:          ['', [Validators.email]],
    phone:          [''],
    address:        [''],
    category:       [''],
    notes:          ['']
  });

  get modalTitle(): string { return this.editing() ? 'Edit Vendor' : 'Add Vendor'; }

  ngOnInit(): void { this.load(); }

  ngAfterViewInit(): void { this.pageHeader.setActions(this.pageHeaderActions ?? null); }
  ngOnDestroy(): void { this.pageHeader.clearActions(this.pageHeaderActions); }

  load(): void {
    this.loading.set(true);
    this.http.get<Vendor[]>(this.base).subscribe({
      next: r => { this.vendors.set(r); this.loading.set(false); },
      error: () => this.loading.set(false)
    });
  }

  openCreate(): void { this.editing.set(null); this.form.reset(); this.modalVisible.set(true); }
  openEdit(v: Vendor): void { this.editing.set(v); this.form.patchValue(v); this.modalVisible.set(true); }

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
