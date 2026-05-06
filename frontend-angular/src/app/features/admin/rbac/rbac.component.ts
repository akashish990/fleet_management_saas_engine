import { Component, ChangeDetectionStrategy, inject, signal, OnInit, computed } from '@angular/core';
import { CommonModule } from '@angular/common';
import { NzTabsModule } from 'ng-zorro-antd/tabs';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzTagModule } from 'ng-zorro-antd/tag';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzBadgeModule } from 'ng-zorro-antd/badge';
import { NzToolTipModule } from 'ng-zorro-antd/tooltip';
import { ModuleManagerComponent } from './components/module-manager/module-manager.component';
import { RoleManagerComponent } from './components/role-manager/role-manager.component';
import { UserRoleAssignmentComponent } from './components/user-role-assignment/user-role-assignment.component';
import { RbacService } from './services/rbac.service';
import { AuditEntry, AUDIT_ACTION_COLORS } from './models/rbac.model';
import { faIconClass } from '@core/utils/fa-icon.util';

@Component({
  selector: 'app-admin-rbac',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, NzTabsModule, NzIconModule, NzTagModule,
    NzTableModule, NzBadgeModule, NzToolTipModule,
    ModuleManagerComponent, RoleManagerComponent, UserRoleAssignmentComponent,
  ],
  templateUrl: './rbac.component.html',
  styleUrls: ['./rbac.component.scss'],
})
export class AdminRbacComponent implements OnInit {
  private readonly rbac = inject(RbacService);

  auditLog = signal<AuditEntry[]>([]);
  loadingAudit = signal(false);

  readonly stats = computed(() => ({
    modules:    this.rbac.modules().length,
    submodules: this.rbac.modules().reduce((a, m) => a + m.submodules.length, 0),
    roles:      this.rbac.roles().length,
    users:      this.rbac.userRoles().length,
  }));

  readonly actionColors = AUDIT_ACTION_COLORS;

  ngOnInit(): void {
    this.rbac.getModules().subscribe();
    this.rbac.getRoles().subscribe();
    this.loadAudit();
  }

  loadAudit(): void {
    this.loadingAudit.set(true);
    this.rbac.getAuditLog().subscribe({
      next: log => { this.auditLog.set(log); this.loadingAudit.set(false); },
      error: () => this.loadingAudit.set(false),
    });
  }

  formatDate(iso: string): string {
    return new Date(iso).toLocaleString('en-US', { dateStyle: 'medium', timeStyle: 'short' });
  }

  faIcon(icon: string): string {
    return faIconClass(icon);
  }
}
