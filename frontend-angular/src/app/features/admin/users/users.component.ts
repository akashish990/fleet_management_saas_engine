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
import { NzBadgeModule } from 'ng-zorro-antd/badge';
import { NzModalModule, NzModalService } from 'ng-zorro-antd/modal';
import { NzFormModule } from 'ng-zorro-antd/form';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzSwitchModule } from 'ng-zorro-antd/switch';
import { NzPopconfirmModule } from 'ng-zorro-antd/popconfirm';
import { NzSpaceModule } from 'ng-zorro-antd/space';
import { NzToolTipModule } from 'ng-zorro-antd/tooltip';
import { NzEmptyModule } from 'ng-zorro-antd/empty';
import { NzMessageService } from 'ng-zorro-antd/message';
import { AdminService, RolePermission } from '@core/services/admin.service';
import { User, UserCreate } from '@core/models/user.model';
import { PageHeaderService } from '../../../layout/page-header/page-header.service';

@Component({
  selector: 'app-admin-users',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, ReactiveFormsModule, NzCardModule, NzTableModule, NzButtonModule,
    NzIconModule, NzTagModule, NzBadgeModule, NzModalModule, NzFormModule,
    NzInputModule, NzSelectModule, NzSwitchModule, NzPopconfirmModule,
    NzSpaceModule, NzToolTipModule, NzEmptyModule
  ],
  templateUrl: './users.component.html',
  styleUrls: ['./users.component.scss']
})
export class AdminUsersComponent implements OnInit, AfterViewInit, OnDestroy {
  private readonly adminService = inject(AdminService);
  private readonly message = inject(NzMessageService);
  private readonly modal = inject(NzModalService);
  private readonly fb = inject(FormBuilder);
  private readonly pageHeader = inject(PageHeaderService);

  @ViewChild('pageHeaderActions') private pageHeaderActions?: TemplateRef<unknown>;

  users = signal<User[]>([]);
  roles = signal<RolePermission[]>([]);

  ngAfterViewInit(): void { this.pageHeader.setActions(this.pageHeaderActions ?? null); }
  ngOnDestroy(): void { this.pageHeader.clearActions(this.pageHeaderActions); }
  total = signal(0);
  pageIndex = signal(1);
  pageSize = signal(20);
  loading = signal(true);
  saving = signal(false);

  modalVisible = signal(false);
  editingUser = signal<User | null>(null);
  resetPasswordModalVisible = signal(false);
  resetPasswordUserId = signal<number | null>(null);

  userForm: FormGroup = this.fb.group({
    email:      ['', [Validators.required, Validators.email]],
    first_name: ['', [Validators.required]],
    last_name:  ['', [Validators.required]],
    phone:      [''],
    password:   [''],
    role_id:    [null],
    is_admin:   [false],
  });

  resetPasswordForm: FormGroup = this.fb.group({
    new_password: ['', [Validators.required, Validators.minLength(8)]],
  });

  get modalTitle(): string {
    return this.editingUser() ? 'Edit User' : 'Create User';
  }

  ngOnInit(): void {
    this.loadRoles();
    this.load();
  }

  loadRoles(): void {
    this.adminService.listRoles().subscribe({
      next: roles => this.roles.set(roles)
    });
  }

  load(): void {
    this.loading.set(true);
    this.adminService.listUsers({ page: this.pageIndex(), per_page: this.pageSize() }).subscribe({
      next: res => {
        this.users.set(res.data);
        this.total.set(res.total);
        this.loading.set(false);
      },
      error: () => this.loading.set(false)
    });
  }

  openCreate(): void {
    this.editingUser.set(null);
    this.userForm.reset({ is_admin: false, role_id: null });
    this.userForm.get('password')?.setValidators([Validators.required, Validators.minLength(8)]);
    this.userForm.get('password')?.updateValueAndValidity();
    this.modalVisible.set(true);
  }

  openEdit(u: User): void {
    this.editingUser.set(u);
    this.userForm.patchValue({
      email:      u.email,
      first_name: u.first_name,
      last_name:  u.last_name,
      phone:      u.phone,
      role_id:    u.role_id,
      is_admin:   u.is_admin,
      password:   '',
    });
    this.userForm.get('password')?.clearValidators();
    this.userForm.get('password')?.updateValueAndValidity();
    this.modalVisible.set(true);
  }

  closeModal(): void { this.modalVisible.set(false); }

  save(): void {
    if (this.userForm.invalid) { this.userForm.markAllAsTouched(); return; }
    this.saving.set(true);
    const val = this.userForm.value;
    const editing = this.editingUser();

    if (editing) {
      const body: Partial<UserCreate> = {
        first_name: val.first_name,
        last_name:  val.last_name,
        phone:      val.phone,
        role_id:    val.role_id,
        is_admin:   val.is_admin,
      };
      this.adminService.updateUser(editing.id, body).subscribe({
        next: () => { this.message.success('User updated'); this.saving.set(false); this.modalVisible.set(false); this.load(); },
        error: err => { this.message.error(err?.error?.message || 'Update failed'); this.saving.set(false); }
      });
    } else {
      const body: UserCreate = {
        email:      val.email,
        first_name: val.first_name,
        last_name:  val.last_name,
        phone:      val.phone,
        password:   val.password,
        role_id:    val.role_id,
        is_admin:   val.is_admin,
      };
      this.adminService.createUser(body).subscribe({
        next: () => { this.message.success('User created'); this.saving.set(false); this.modalVisible.set(false); this.load(); },
        error: err => { this.message.error(err?.error?.message || 'Create failed'); this.saving.set(false); }
      });
    }
  }

  deleteUser(id: number): void {
    this.adminService.deleteUser(id).subscribe({
      next: () => { this.message.success('User deleted'); this.load(); },
      error: err => this.message.error(err?.error?.message || 'Delete failed')
    });
  }

  toggleStatus(u: User): void {
    this.adminService.toggleUserStatus(u.id).subscribe({
      next: updated => {
        this.users.update(list => list.map(usr => usr.id === u.id ? updated : usr));
        this.message.success(`User ${updated.is_active ? 'activated' : 'deactivated'}`);
      },
      error: err => this.message.error(err?.error?.message || 'Toggle failed')
    });
  }

  openResetPassword(userId: number): void {
    this.resetPasswordUserId.set(userId);
    this.resetPasswordForm.reset();
    this.resetPasswordModalVisible.set(true);
  }

  submitResetPassword(): void {
    if (this.resetPasswordForm.invalid) { this.resetPasswordForm.markAllAsTouched(); return; }
    const uid = this.resetPasswordUserId();
    if (!uid) return;
    this.adminService.resetPassword(uid, this.resetPasswordForm.value.new_password).subscribe({
      next: () => {
        this.message.success('Password reset successfully');
        this.resetPasswordModalVisible.set(false);
      },
      error: err => this.message.error(err?.error?.message || 'Reset failed')
    });
  }

  onPageChange(page: number): void { this.pageIndex.set(page); this.load(); }
}
