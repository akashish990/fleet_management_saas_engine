import { Injectable, computed, inject } from '@angular/core';
import { Store } from '@ngrx/store';
import { selectCurrentUser } from '@core/store/auth/auth.selectors';
import { PermissionKey, RbacRole, RbacUserRole } from '../../features/admin/rbac/models/rbac.model';
import { RbacService } from '../../features/admin/rbac/services/rbac.service';

export interface PermissionRequirement {
  moduleId: string;
  submoduleId: string;
  action?: PermissionKey;
}

export interface PermissionMenuItem {
  label: string;
  route?: string;
  permission?: PermissionRequirement;
  children?: PermissionMenuItem[];
}

interface PermissionContext {
  explicitPermissions: Record<string, boolean> | null;
  matchedUserRoles: RbacUserRole | null;
  matchedRoles: RbacRole[];
}

@Injectable({ providedIn: 'root' })
export class PermissionService {
  private readonly store = inject(Store);
  private readonly rbac = inject(RbacService);

  readonly currentUser = this.store.selectSignal(selectCurrentUser);

  readonly context = computed<PermissionContext>(() => {
    const user = this.currentUser();
    const roles = this.rbac.roles();
    const userRoles = this.rbac.userRoles();

    if (!user) {
      return { explicitPermissions: null, matchedUserRoles: null, matchedRoles: [] };
    }

    const matchedUserRoles = userRoles.find(u =>
      u.user_id === user.id || u.user_email.toLowerCase() === user.email.toLowerCase()
    ) ?? null;

    const roleName = user.role?.name?.toLowerCase();
    const roleDisplay = user.role?.display_name?.toLowerCase();
    const matchedByResponseRole = roles.filter(role => {
      const name = role.name.toLowerCase();
      return !!roleName && (name === roleName || name === roleDisplay);
    });

    const matchedByAssignment = matchedUserRoles
      ? roles.filter(role => matchedUserRoles.role_ids.includes(role.id))
      : [];
    const adminFallbackRoles = user.is_admin
      ? roles.filter(role => role.id === 'role-super')
      : [];

    return {
      explicitPermissions: user.permissions ?? user.role?.permissions ?? null,
      matchedUserRoles,
      matchedRoles: matchedByAssignment.length
        ? matchedByAssignment
        : matchedByResponseRole.length
          ? matchedByResponseRole
          : adminFallbackRoles,
    };
  });

  canRead(requirement: PermissionRequirement): boolean {
    return this.hasPermission({ ...requirement, action: 'read' });
  }

  hasPermission(requirement: PermissionRequirement): boolean {
    const user = this.currentUser();
    if (!user) return false;

    const action = requirement.action ?? 'read';
    const ctx = this.context();

    if (ctx.matchedRoles.length) {
      return ctx.matchedRoles.some(role =>
        role.is_active && !!role.permissions[requirement.moduleId]?.[requirement.submoduleId]?.[action]
      );
    }

    if (ctx.explicitPermissions) {
      return this.hasFlatPermission(ctx.explicitPermissions, requirement, action);
    }

    return requirement.moduleId === 'mod-dashboard' && requirement.submoduleId === 'sub-dashboard';
  }

  filterMenuItems<T extends PermissionMenuItem>(items: T[]): T[] {
    return items
      .map(item => {
        const children = item.children ? this.filterMenuItems(item.children as T[]) : undefined;
        const canShowSelf = item.permission ? this.canRead(item.permission) : true;

        if (children?.length) {
          return { ...item, children } as T;
        }

        return canShowSelf ? ({ ...item, children } as T) : null;
      })
      .filter((item): item is T => !!item);
  }

  private hasFlatPermission(
    permissions: Record<string, boolean>,
    requirement: PermissionRequirement,
    action: PermissionKey
  ): boolean {
    const keys = [
      `${requirement.moduleId}.${requirement.submoduleId}.${action}`,
      `${requirement.submoduleId}.${action}`,
      `${requirement.moduleId}:${requirement.submoduleId}:${action}`,
      `${requirement.submoduleId}:${action}`,
      `${requirement.submoduleId}_${action}`,
    ];

    return keys.some(key => permissions[key] === true);
  }
}
