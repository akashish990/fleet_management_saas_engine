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
import { NzSpaceModule } from 'ng-zorro-antd/space';
import { NzToolTipModule } from 'ng-zorro-antd/tooltip';
import { NzEmptyModule } from 'ng-zorro-antd/empty';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzBadgeModule } from 'ng-zorro-antd/badge';
import { AdminService, RolePermission } from '@core/services/admin.service';
import { PageHeaderService } from '../../../layout/page-header/page-header.service';

@Component({
  selector: 'app-admin-roles',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, ReactiveFormsModule, NzCardModule, NzTableModule, NzButtonModule,
    NzIconModule, NzTagModule, NzModalModule, NzFormModule, NzInputModule,
    NzSpaceModule, NzToolTipModule, NzEmptyModule, NzBadgeModule
  ],
  templateUrl: './roles.component.html',
  styleUrls: ['./roles.component.scss']
})
export class AdminRolesComponent implements OnInit, AfterViewInit, OnDestroy {
  private readonly adminService = inject(AdminService);
  private readonly message = inject(NzMessageService);
  private readonly fb = inject(FormBuilder);
  private readonly pageHeader = inject(PageHeaderService);

  @ViewChild('pageHeaderActions') private pageHeaderActions?: TemplateRef<unknown>;

  roles = signal<RolePermission[]>([]);

  ngAfterViewInit(): void { this.pageHeader.setActions(this.pageHeaderActions ?? null); }
  ngOnDestroy(): void { this.pageHeader.clearActions(this.pageHeaderActions); }
  loading = signal(true);
  saving = signal(false);
  modalVisible = signal(false);
  editingRole = signal<RolePermission | null>(null);

  form: FormGroup = this.fb.group({
    name:         ['', [Validators.required, Validators.pattern(/^[a-z_]+$/)]],
    display_name: ['', [Validators.required]],
  });

  get modalTitle(): string {
    return this.editingRole() ? 'Edit Role' : 'Create Role';
  }

  ngOnInit(): void {
    this.load();
  }

  load(): void {
    this.loading.set(true);
    this.adminService.listRoles().subscribe({
      next: roles => { this.roles.set(roles); this.loading.set(false); },
      error: () => this.loading.set(false)
    });
  }

  openCreate(): void {
    this.editingRole.set(null);
    this.form.reset();
    this.form.get('name')?.enable();
    this.modalVisible.set(true);
  }

  openEdit(r: RolePermission): void {
    this.editingRole.set(r);
    this.form.patchValue({ name: r.name, display_name: r.display_name });
    this.form.get('name')?.disable(); // name is the key, don't allow changing
    this.modalVisible.set(true);
  }

  closeModal(): void { this.modalVisible.set(false); }

  save(): void {
    if (this.form.invalid) { this.form.markAllAsTouched(); return; }
    this.saving.set(true);
    const val = { ...this.form.value, name: this.form.get('name')?.value };
    const editing = this.editingRole();

    const op = editing
      ? this.adminService.updateRole(editing.id, { display_name: val.display_name })
      : this.adminService.createRole(val);

    op.subscribe({
      next: () => {
        this.message.success(`Role ${editing ? 'updated' : 'created'} successfully`);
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
}
