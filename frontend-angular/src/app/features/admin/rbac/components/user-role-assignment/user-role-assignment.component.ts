import {
  Component, ChangeDetectionStrategy, inject, signal, computed, OnInit
} from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule } from '@angular/forms';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzTagModule } from 'ng-zorro-antd/tag';
import { NzBadgeModule } from 'ng-zorro-antd/badge';
import { NzModalModule } from 'ng-zorro-antd/modal';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzAvatarModule } from 'ng-zorro-antd/avatar';
import { NzCheckboxModule } from 'ng-zorro-antd/checkbox';
import { NzSpaceModule } from 'ng-zorro-antd/space';
import { NzToolTipModule } from 'ng-zorro-antd/tooltip';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzEmptyModule } from 'ng-zorro-antd/empty';
import { NzDividerModule } from 'ng-zorro-antd/divider';
import { RbacService } from '../../services/rbac.service';
import { RbacRole, RbacUserRole, PERMISSION_KEYS } from '../../models/rbac.model';
import { faIconClass } from '@core/utils/fa-icon.util';

const ROLE_COLORS = ['#4F46E5', '#10B981', '#F59E0B', '#EF4444', '#0EA5E9', '#8B5CF6', '#EC4899'];

@Component({
  selector: 'app-user-role-assignment',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, FormsModule,
    NzTableModule, NzButtonModule, NzIconModule, NzTagModule,
    NzBadgeModule, NzModalModule, NzInputModule, NzAvatarModule,
    NzCheckboxModule, NzSpaceModule, NzToolTipModule, NzEmptyModule, NzDividerModule,
  ],
  templateUrl: './user-role-assignment.component.html',
  styleUrls: ['./user-role-assignment.component.scss'],
})
export class UserRoleAssignmentComponent implements OnInit {
  private readonly rbac    = inject(RbacService);
  private readonly message = inject(NzMessageService);

  loading      = signal(false);
  saving       = signal(false);
  userSearch   = signal('');
  modalVisible = signal(false);
  editingUser  = signal<RbacUserRole | null>(null);
  selectedIds  = signal<Set<string>>(new Set());

  readonly roles = computed(() => this.rbac.roles());

  readonly filteredUsers = computed(() => {
    const q = this.userSearch().toLowerCase();
    return this.rbac.userRoles().filter(u =>
      u.user_name.toLowerCase().includes(q) ||
      u.user_email.toLowerCase().includes(q)
    );
  });

  ngOnInit(): void {
    this.loading.set(true);
    this.rbac.getUserRoles().subscribe({
      next: () => this.loading.set(false),
      error: () => this.loading.set(false),
    });
  }

  getInitials(name: string): string {
    return name.split(' ').map(n => n[0]).slice(0, 2).join('').toUpperCase();
  }

  getRoleById(id: string): RbacRole | undefined {
    return this.roles().find(r => r.id === id);
  }

  getRoleColor(roleId: string): string {
    const idx = this.roles().findIndex(r => r.id === roleId);
    return ROLE_COLORS[idx % ROLE_COLORS.length] ?? '#4F46E5';
  }

  getAvatarColor(name: string): string {
    const idx = name.charCodeAt(0) % ROLE_COLORS.length;
    return ROLE_COLORS[idx];
  }

  openRoleModal(user: RbacUserRole): void {
    this.editingUser.set(user);
    this.selectedIds.set(new Set(user.role_ids));
    this.modalVisible.set(true);
  }

  closeModal(): void { this.modalVisible.set(false); }

  isSelected(roleId: string): boolean {
    return this.selectedIds().has(roleId);
  }

  toggleRoleSelection(roleId: string, checked: boolean): void {
    this.selectedIds.update(s => {
      const next = new Set(s);
      checked ? next.add(roleId) : next.delete(roleId);
      return next;
    });
  }

  saveAssignment(): void {
    const user = this.editingUser();
    if (!user) return;
    this.saving.set(true);
    const roleIds = Array.from(this.selectedIds());
    this.rbac.assignUserRoles(user.user_id, roleIds).subscribe({
      next: () => {
        this.message.success(`Roles updated for ${user.user_name}`);
        this.saving.set(false);
        this.modalVisible.set(false);
      },
      error: () => { this.message.error('Update failed'); this.saving.set(false); },
    });
  }

  /** Count users assigned to a role */
  userCountForRole(roleId: string): number {
    return this.rbac.userRoles().filter(u => u.role_ids.includes(roleId)).length;
  }

  /** Count total permissions granted in a role */
  permCount(role: RbacRole): number {
    let count = 0;
    for (const mId of Object.keys(role.permissions))
      for (const sId of Object.keys(role.permissions[mId]))
        count += PERMISSION_KEYS.filter(k => role.permissions[mId][sId][k]).length;
    return count;
  }

  faIcon(icon: string): string {
    return faIconClass(icon);
  }
}
