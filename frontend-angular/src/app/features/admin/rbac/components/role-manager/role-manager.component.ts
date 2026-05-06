import {
  Component, ChangeDetectionStrategy, inject, signal, computed, OnInit
} from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule, ReactiveFormsModule, FormBuilder, FormGroup, Validators } from '@angular/forms';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzTagModule } from 'ng-zorro-antd/tag';
import { NzBadgeModule } from 'ng-zorro-antd/badge';
import { NzModalModule, NzModalService } from 'ng-zorro-antd/modal';
import { NzFormModule } from 'ng-zorro-antd/form';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzSwitchModule } from 'ng-zorro-antd/switch';
import { NzSpaceModule } from 'ng-zorro-antd/space';
import { NzToolTipModule } from 'ng-zorro-antd/tooltip';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzCheckboxModule } from 'ng-zorro-antd/checkbox';
import { NzEmptyModule } from 'ng-zorro-antd/empty';
import { NzDividerModule } from 'ng-zorro-antd/divider';
import { NzPopconfirmModule } from 'ng-zorro-antd/popconfirm';
import { RbacService } from '../../services/rbac.service';
import {
  RbacRole, RbacModule, RolePermissionMap,
  PermissionKey, PERMISSION_KEYS, PERMISSION_LABELS, PERMISSION_COLORS,
  emptyPermissions,
} from '../../models/rbac.model';
import { faIconClass } from '@core/utils/fa-icon.util';

@Component({
  selector: 'app-role-manager',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, FormsModule, ReactiveFormsModule,
    NzButtonModule, NzIconModule, NzTagModule, NzBadgeModule,
    NzModalModule, NzFormModule, NzInputModule,
    NzSwitchModule, NzSpaceModule, NzToolTipModule, NzCheckboxModule,
    NzEmptyModule, NzDividerModule, NzPopconfirmModule,
  ],
  templateUrl: './role-manager.component.html',
  styleUrls: ['./role-manager.component.scss'],
})
export class RoleManagerComponent implements OnInit {
  private readonly rbac = inject(RbacService);
  private readonly message = inject(NzMessageService);
  private readonly modal = inject(NzModalService);
  private readonly fb = inject(FormBuilder);

  readonly permKeys = PERMISSION_KEYS;
  readonly permLabels = PERMISSION_LABELS;
  readonly permColors = PERMISSION_COLORS;

  // State
  saving = signal(false);
  roleSearch = signal('');
  selectedRole = signal<RbacRole | null>(null);
  workingPerms = signal<RolePermissionMap>({});
  isDirty = signal(false);
  expandedMods = signal<Set<string>>(new Set(['mod-dashboard', 'mod-ai-intelligence', 'mod-admin']));

  // Role create/edit modal
  roleModalVisible = signal(false);
  editingRole = signal<RbacRole | null>(null);
  roleForm: FormGroup = this.fb.group({
    name: ['', [Validators.required, Validators.minLength(3)]],
    description: [''],
  });

  readonly modules = computed(() => this.rbac.modules());

  readonly filteredRoles = computed(() => {
    const q = this.roleSearch().toLowerCase();
    return this.rbac.roles().filter(r =>
      r.name.toLowerCase().includes(q) || r.description.toLowerCase().includes(q)
    );
  });

  ngOnInit(): void {
    this.rbac.getRoles().subscribe(() => {
      const first = this.rbac.roles()[0];
      if (first) this.selectRole(first);
    });
  }

  // ── Role selection & navigation ────────────────────────────────────────────

  selectRole(role: RbacRole): void {
    if (this.isDirty()) {
      this.modal.confirm({
        nzTitle: 'Unsaved changes',
        nzContent: 'You have unsaved permission changes. Discard them?',
        nzOkDanger: true,
        nzOkText: 'Discard',
        nzOnOk: () => { this._applyRoleSelection(role); },
      });
      return;
    }
    this._applyRoleSelection(role);
  }

  private _applyRoleSelection(role: RbacRole): void {
    this.selectedRole.set(role);
    this.workingPerms.set(JSON.parse(JSON.stringify(role.permissions)));
    this.isDirty.set(false);
    this.expandedMods.set(new Set(this.modules().map(m => m.id)));
  }

  // ── Permission matrix helpers ──────────────────────────────────────────────

  getSubPerm(modId: string, subId: string, key: PermissionKey): boolean {
    return this.workingPerms()[modId]?.[subId]?.[key] ?? false;
  }

  toggleSubPerm(modId: string, subId: string, key: PermissionKey, value: boolean): void {
    this.workingPerms.update(p => {
      const copy = { ...p };
      copy[modId] = { ...copy[modId] };
      copy[modId][subId] = { ...(copy[modId][subId] ?? emptyPermissions()), [key]: value };
      return copy;
    });
    this.isDirty.set(true);
  }

  // Sub "All" checkbox (toggles all 4 permissions for one submodule)
  getSubAllChecked(modId: string, subId: string): boolean {
    return PERMISSION_KEYS.every(k => this.getSubPerm(modId, subId, k));
  }

  getSubAllIndeterminate(modId: string, subId: string): boolean {
    const any = PERMISSION_KEYS.some(k => this.getSubPerm(modId, subId, k));
    const all = PERMISSION_KEYS.every(k => this.getSubPerm(modId, subId, k));
    return any && !all;
  }

  toggleSubAll(modId: string, subId: string, value: boolean): void {
    PERMISSION_KEYS.forEach(k => this.toggleSubPerm(modId, subId, k, value));
  }

  // Module per-column checkbox (one permission across all submodules)
  getModPermChecked(mod: RbacModule, key: PermissionKey): boolean {
    return mod.submodules.length > 0 && mod.submodules.every(s => this.getSubPerm(mod.id, s.id, key));
  }

  getModPermIndeterminate(mod: RbacModule, key: PermissionKey): boolean {
    const any = mod.submodules.some(s => this.getSubPerm(mod.id, s.id, key));
    const all = mod.submodules.every(s => this.getSubPerm(mod.id, s.id, key));
    return any && !all;
  }

  toggleModPerm(mod: RbacModule, key: PermissionKey, value: boolean): void {
    mod.submodules.forEach(s => this.toggleSubPerm(mod.id, s.id, key, value));
  }

  // Module "All" checkbox (all permissions × all submodules)
  getModAllChecked(mod: RbacModule): boolean {
    return mod.submodules.length > 0 && mod.submodules.every(s =>
      PERMISSION_KEYS.every(k => this.getSubPerm(mod.id, s.id, k))
    );
  }

  getModAllIndeterminate(mod: RbacModule): boolean {
    const any = mod.submodules.some(s => PERMISSION_KEYS.some(k => this.getSubPerm(mod.id, s.id, k)));
    const all = mod.submodules.every(s => PERMISSION_KEYS.every(k => this.getSubPerm(mod.id, s.id, k)));
    return any && !all;
  }

  toggleModAll(mod: RbacModule, value: boolean): void {
    mod.submodules.forEach(s => PERMISSION_KEYS.forEach(k => this.toggleSubPerm(mod.id, s.id, k, value)));
  }

  // ── Expand/collapse in matrix ──────────────────────────────────────────────

  toggleMatrixMod(modId: string): void {
    this.expandedMods.update(s => {
      const next = new Set(s);
      next.has(modId) ? next.delete(modId) : next.add(modId);
      return next;
    });
  }

  expandAll(): void { this.expandedMods.set(new Set(this.modules().map(m => m.id))); }
  collapseAll(): void { this.expandedMods.set(new Set()); }

  // ── Save / discard ─────────────────────────────────────────────────────────

  savePermissions(): void {
    const role = this.selectedRole();
    if (!role) return;
    this.saving.set(true);
    this.rbac.updateRole(role.id, { permissions: this.workingPerms() }).subscribe({
      next: updated => {
        this.selectedRole.set(updated);
        this.isDirty.set(false);
        this.saving.set(false);
        this.message.success('Permissions saved successfully');
      },
      error: () => { this.message.error('Failed to save permissions'); this.saving.set(false); },
    });
  }

  discardChanges(): void {
    const role = this.selectedRole();
    if (!role) return;
    this.workingPerms.set(JSON.parse(JSON.stringify(role.permissions)));
    this.isDirty.set(false);
    this.message.info('Changes discarded');
  }

  // ── Toggle role active ─────────────────────────────────────────────────────

  toggleActive(role: RbacRole): void {
    this.rbac.updateRole(role.id, { is_active: !role.is_active }).subscribe({
      next: updated => {
        if (this.selectedRole()?.id === role.id) this.selectedRole.set(updated);
        this.message.success(`Role ${updated.is_active ? 'activated' : 'deactivated'}`);
      },
      error: () => this.message.error('Update failed'),
    });
  }

  // ── Role CRUD ─────────────────────────────────────────────────────────────

  openCreateRole(): void {
    this.editingRole.set(null);
    this.roleForm.reset();
    this.roleModalVisible.set(true);
  }

  openEditRoleInfo(role: RbacRole): void {
    this.editingRole.set(role);
    this.roleForm.patchValue({ name: role.name, description: role.description });
    this.roleModalVisible.set(true);
  }

  saveRole(): void {
    if (this.roleForm.invalid) { this.roleForm.markAllAsTouched(); return; }
    this.saving.set(true);
    const val = this.roleForm.value;
    const editing = this.editingRole();
    const op = editing
      ? this.rbac.updateRole(editing.id, { name: val.name, description: val.description })
      : this.rbac.createRole(val);
    op.subscribe({
      next: (role) => {
        this.message.success(editing ? 'Role updated' : 'Role created');
        this.saving.set(false);
        this.roleModalVisible.set(false);
        if (!editing) this._applyRoleSelection(role as RbacRole);
      },
      error: () => { this.message.error('Operation failed'); this.saving.set(false); },
    });
  }

  confirmDeleteRole(role: RbacRole): void {
    if (role.is_system) { this.message.warning('System roles cannot be deleted'); return; }
    this.modal.confirm({
      nzTitle: `Delete role "${role.name}"?`,
      nzContent: `This role is assigned to <strong>${role.user_count}</strong> user(s). All assignments will be revoked.`,
      nzOkDanger: true,
      nzOkText: 'Delete',
      nzOnOk: () => new Promise(resolve => {
        this.rbac.deleteRole(role.id).subscribe({
          next: () => {
            this.message.success('Role deleted');
            if (this.selectedRole()?.id === role.id) {
              const next = this.rbac.roles()[0] ?? null;
              if (next) this._applyRoleSelection(next); else this.selectedRole.set(null);
            }
            resolve(true);
          },
          error: () => { this.message.error('Delete failed'); resolve(false); },
        });
      }),
    });
  }

  // ── Computed stats ─────────────────────────────────────────────────────────

  permCount(role: RbacRole): number {
    let count = 0;
    for (const mId of Object.keys(role.permissions)) {
      for (const sId of Object.keys(role.permissions[mId])) {
        const p = role.permissions[mId][sId];
        count += [p.read, p.write, p.update, p.delete].filter(Boolean).length;
      }
    }
    return count;
  }

  workingPermCount = computed(() => {
    const p = this.workingPerms();
    let count = 0;
    for (const mId of Object.keys(p))
      for (const sId of Object.keys(p[mId]))
        count += [p[mId][sId].read, p[mId][sId].write, p[mId][sId].update, p[mId][sId].delete].filter(Boolean).length;
    return count;
  });

  get roleModalTitle(): string { return this.editingRole() ? 'Edit Role Info' : 'Create Role'; }

  faIcon(icon: string): string {
    return faIconClass(icon);
  }
}
