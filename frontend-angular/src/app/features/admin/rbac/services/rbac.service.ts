import { Injectable, signal } from '@angular/core';
import { Observable, of, throwError } from 'rxjs';
import { delay } from 'rxjs/operators';
import {
  RbacModule, RbacSubmodule, RbacRole, RolePermissionMap,
  RbacUserRole, AuditEntry, AuditAction, EntityType,
  emptyPermissions, fullPermissions, PERMISSION_KEYS,
} from '../models/rbac.model';

function genId(): string {
  try { return crypto.randomUUID(); } catch { return Date.now().toString(36) + Math.random().toString(36).slice(2, 7); }
}

function nowIso(): string { return new Date().toISOString(); }

// ─── Seed helpers ────────────────────────────────────────────────────────────

function perms(spec: Partial<{ read: boolean; write: boolean; update: boolean; delete: boolean }>) {
  return { ...emptyPermissions(), ...spec };
}

const SEED_MODULES: RbacModule[] = [
  {
    id: 'mod-dashboard', name: 'Dashboard', description: 'Fleet command center', icon: 'dashboard', order: 0, expanded: true,
    submodules: [
      { id: 'sub-dashboard', module_id: 'mod-dashboard', name: 'Dashboard', description: 'Fleet KPIs and command center', icon: 'dashboard', order: 0 },
    ],
  },
  {
    id: 'mod-live-map', name: 'Live Map', description: 'Real-time vehicle map', icon: 'environment', order: 1, expanded: false,
    submodules: [
      { id: 'sub-live-map', module_id: 'mod-live-map', name: 'Live Map', description: 'Real-time GPS position tracking', icon: 'environment', order: 0 },
    ],
  },
  {
    id: 'mod-analytics', name: 'Analytics', description: 'Operational trends and drilldowns', icon: 'line-chart', order: 2, expanded: false,
    submodules: [
      { id: 'sub-analytics', module_id: 'mod-analytics', name: 'Analytics', description: 'Fleet analytics dashboards', icon: 'line-chart', order: 0 },
    ],
  },
  {
    id: 'mod-ai-insights', name: 'AI Insights', description: 'AI generated recommendations', icon: 'bulb', order: 3, expanded: false,
    submodules: [
      { id: 'sub-ai-insights', module_id: 'mod-ai-insights', name: 'AI Insights', description: 'AI generated operational recommendations', icon: 'bulb', order: 0 },
    ],
  },
  {
    id: 'mod-ai-intelligence', name: 'AI Intelligence', description: 'AI intelligence workbench', icon: 'robot', order: 4, expanded: false,
    submodules: [
      { id: 'sub-driver-intelligence', module_id: 'mod-ai-intelligence', name: 'Driver Intel', description: 'Driver behavior intelligence', icon: 'team', order: 0 },
      { id: 'sub-risk-anomalies', module_id: 'mod-ai-intelligence', name: 'Risk & Anomaly', description: 'Risk detection and unusual events', icon: 'warning', order: 1 },
      { id: 'sub-fuel-efficiency', module_id: 'mod-ai-intelligence', name: 'Fuel Efficiency', description: 'AI assisted fuel analysis', icon: 'thunderbolt', order: 2 },
      { id: 'sub-fleet-utilization', module_id: 'mod-ai-intelligence', name: 'Fleet Util.', description: 'Utilization and availability intelligence', icon: 'bar-chart', order: 3 },
      { id: 'sub-smart-insights', module_id: 'mod-ai-intelligence', name: 'Smart Insights', description: 'Cross-domain smart insights', icon: 'fund', order: 4 },
    ],
  },
  {
    id: 'mod-vehicles', name: 'Vehicles', description: 'Vehicle inventory and details', icon: 'car', order: 5, expanded: false,
    submodules: [
      { id: 'sub-vehicles', module_id: 'mod-vehicles', name: 'Vehicles', description: 'Vehicle list, details and status', icon: 'car', order: 0 },
    ],
  },
  {
    id: 'mod-vehicle-groups', name: 'Vehicle Groups', description: 'Logical vehicle groups', icon: 'appstore', order: 6, expanded: false,
    submodules: [
      { id: 'sub-vehicle-groups', module_id: 'mod-vehicle-groups', name: 'Vehicle Groups', description: 'Group vehicles by branch or purpose', icon: 'appstore', order: 0 },
    ],
  },
  {
    id: 'mod-drivers', name: 'Drivers', description: 'Driver management', icon: 'team', order: 7, expanded: false,
    submodules: [
      { id: 'sub-drivers', module_id: 'mod-drivers', name: 'Drivers', description: 'Driver profiles and assignments', icon: 'team', order: 0 },
      { id: 'sub-driver-performance', module_id: 'mod-drivers', name: 'Performance', description: 'Driver performance view', icon: 'trophy', order: 1 },
    ],
  },
  {
    id: 'mod-trips', name: 'Trips', description: 'Trip management', icon: 'swap', order: 8, expanded: false,
    submodules: [
      { id: 'sub-trips', module_id: 'mod-trips', name: 'Trips', description: 'Trip list and management', icon: 'swap', order: 0 },
      { id: 'sub-route-replay', module_id: 'mod-trips', name: 'Route Replay', description: 'Replay completed routes', icon: 'environment', order: 1 },
    ],
  },
  {
    id: 'mod-alerts', name: 'Alerts', description: 'Alert monitoring', icon: 'alert', order: 9, expanded: false,
    submodules: [
      { id: 'sub-alerts', module_id: 'mod-alerts', name: 'Alerts', description: 'Rule-based alert management', icon: 'alert', order: 0 },
    ],
  },
  {
    id: 'mod-geofence', name: 'Geofence', description: 'Geofence zones', icon: 'pushpin', order: 10, expanded: false,
    submodules: [
      { id: 'sub-geofence', module_id: 'mod-geofence', name: 'Geofence', description: 'Zone definitions and entry events', icon: 'pushpin', order: 0 },
    ],
  },
  {
    id: 'mod-reports', name: 'Reports', description: 'Operational reports', icon: 'file-text', order: 11, expanded: false,
    submodules: [
      { id: 'sub-reports', module_id: 'mod-reports', name: 'Reports', description: 'Operational and executive reports', icon: 'file-text', order: 0 },
    ],
  },
  {
    id: 'mod-scorecard', name: 'Scorecard', description: 'Driver and fleet scorecards', icon: 'trophy', order: 12, expanded: false,
    submodules: [
      { id: 'sub-scorecard', module_id: 'mod-scorecard', name: 'Scorecard', description: 'Driver and fleet scorecards', icon: 'trophy', order: 0 },
    ],
  },
  {
    id: 'mod-maintenance', name: 'Maintenance', description: 'Maintenance schedules', icon: 'tool', order: 13, expanded: false,
    submodules: [
      { id: 'sub-maintenance', module_id: 'mod-maintenance', name: 'Maintenance', description: 'Schedules, records and reminders', icon: 'tool', order: 0 },
    ],
  },
  {
    id: 'mod-fuel', name: 'Fuel', description: 'Fuel management', icon: 'thunderbolt', order: 14, expanded: false,
    submodules: [
      { id: 'sub-fuel', module_id: 'mod-fuel', name: 'Fuel', description: 'Fuel logs, fill-ups and efficiency', icon: 'thunderbolt', order: 0 },
    ],
  },
  {
    id: 'mod-expenses', name: 'Expenses', description: 'Expense tracking', icon: 'dollar', order: 15, expanded: false,
    submodules: [
      { id: 'sub-expenses', module_id: 'mod-expenses', name: 'Expenses', description: 'Expense logging and categories', icon: 'dollar', order: 0 },
    ],
  },
  {
    id: 'mod-documents', name: 'Documents', description: 'Fleet documents', icon: 'folder', order: 16, expanded: false,
    submodules: [
      { id: 'sub-documents', module_id: 'mod-documents', name: 'Documents', description: 'Insurance, registration and permits', icon: 'folder', order: 0 },
    ],
  },
  {
    id: 'mod-vendors', name: 'Vendors', description: 'Vendor management', icon: 'shop', order: 17, expanded: false,
    submodules: [
      { id: 'sub-vendors', module_id: 'mod-vendors', name: 'Vendors', description: 'Vendor profiles and contracts', icon: 'shop', order: 0 },
    ],
  },
  {
    id: 'mod-subscription', name: 'Subscription', description: 'Subscription and billing', icon: 'credit-card', order: 18, expanded: false,
    submodules: [
      { id: 'sub-subscription', module_id: 'mod-subscription', name: 'Subscription', description: 'Plans, payments and invoices', icon: 'credit-card', order: 0 },
    ],
  },
  {
    id: 'mod-support', name: 'Support', description: 'Support center', icon: 'customer-service', order: 19, expanded: false,
    submodules: [
      { id: 'sub-support', module_id: 'mod-support', name: 'Support', description: 'Support tickets and help center', icon: 'customer-service', order: 0 },
    ],
  },
  {
    id: 'mod-profile', name: 'Profile', description: 'Personal profile', icon: 'user', order: 20, expanded: false,
    submodules: [
      { id: 'sub-profile', module_id: 'mod-profile', name: 'Profile', description: 'Personal profile and preferences', icon: 'user', order: 0 },
    ],
  },
  {
    id: 'mod-admin', name: 'Admin', description: 'Administration menu controls', icon: 'setting', order: 21, expanded: false,
    submodules: [
      { id: 'sub-admin-users', module_id: 'mod-admin', name: 'Users', description: 'User account management', icon: 'user', order: 0 },
      { id: 'sub-admin-roles', module_id: 'mod-admin', name: 'Roles', description: 'Role management', icon: 'safety', order: 1 },
      { id: 'sub-admin-access-control', module_id: 'mod-admin', name: 'Access Control', description: 'RBAC configuration', icon: 'key', order: 2 },
      { id: 'sub-admin-devices', module_id: 'mod-admin', name: 'Devices', description: 'GPS device registration', icon: 'mobile', order: 3 },
      { id: 'sub-admin-subscriptions', module_id: 'mod-admin', name: 'Subscriptions', description: 'Subscription administration', icon: 'credit-card', order: 4 },
    ],
  },
];

function buildSuperAdminPerms(): RolePermissionMap {
  const map: RolePermissionMap = {};
  for (const mod of SEED_MODULES) {
    map[mod.id] = {};
    for (const sub of mod.submodules) map[mod.id][sub.id] = fullPermissions();
  }
  return map;
}

function buildPerms(entries: Array<[string, string, ReturnType<typeof perms>]>): RolePermissionMap {
  const map: RolePermissionMap = {};
  for (const [modId, subId, p] of entries) {
    if (!map[modId]) map[modId] = {};
    map[modId][subId] = p;
  }
  return map;
}

const SEED_ROLES: RbacRole[] = [
  {
    id: 'role-super', name: 'Super Admin', description: 'Full access with configurable menu visibility',
    is_active: true, is_system: true, user_count: 1,
    permissions: buildSuperAdminPerms(),
    created_at: '2024-01-01T00:00:00Z', updated_at: '2024-01-01T00:00:00Z',
  },
  {
    id: 'role-fleet-mgr', name: 'Fleet Manager', description: 'Full access to fleet, operations and drivers',
    is_active: true, is_system: false, user_count: 3,
    permissions: buildPerms([
      ['mod-dashboard',       'sub-dashboard',          perms({ read: true })],
      ['mod-live-map',        'sub-live-map',           perms({ read: true })],
      ['mod-analytics',       'sub-analytics',          perms({ read: true })],
      ['mod-vehicles',        'sub-vehicles',           perms({ read: true, write: true, update: true, delete: true })],
      ['mod-vehicle-groups',  'sub-vehicle-groups',     perms({ read: true, write: true, update: true, delete: true })],
      ['mod-drivers',         'sub-drivers',            perms({ read: true, write: true, update: true })],
      ['mod-drivers',         'sub-driver-performance', perms({ read: true })],
      ['mod-trips',           'sub-trips',              perms({ read: true, write: true, update: true })],
      ['mod-trips',           'sub-route-replay',       perms({ read: true })],
      ['mod-alerts',          'sub-alerts',             perms({ read: true, write: true, update: true, delete: true })],
      ['mod-geofence',        'sub-geofence',           perms({ read: true, write: true, update: true })],
      ['mod-maintenance',     'sub-maintenance',        perms({ read: true, write: true, update: true, delete: true })],
      ['mod-fuel',            'sub-fuel',               perms({ read: true, write: true, update: true })],
      ['mod-reports',         'sub-reports',            perms({ read: true })],
      ['mod-profile',         'sub-profile',            perms({ read: true, update: true })],
      ['mod-support',         'sub-support',            perms({ read: true, write: true })],
    ]),
    created_at: '2024-01-15T00:00:00Z', updated_at: '2024-03-01T00:00:00Z',
  },
  {
    id: 'role-driver', name: 'Driver', description: 'Access to assigned vehicle, own trips and fuel logs',
    is_active: true, is_system: false, user_count: 12,
    permissions: buildPerms([
      ['mod-dashboard',  'sub-dashboard', perms({ read: true })],
      ['mod-live-map',   'sub-live-map',  perms({ read: true })],
      ['mod-vehicles',   'sub-vehicles',  perms({ read: true })],
      ['mod-trips',      'sub-trips',     perms({ read: true, write: true })],
      ['mod-fuel',       'sub-fuel',      perms({ read: true, write: true })],
      ['mod-alerts',     'sub-alerts',    perms({ read: true })],
      ['mod-profile',    'sub-profile',   perms({ read: true, update: true })],
      ['mod-support',    'sub-support',   perms({ read: true })],
    ]),
    created_at: '2024-01-15T00:00:00Z', updated_at: '2024-02-01T00:00:00Z',
  },
  {
    id: 'role-finance', name: 'Finance Officer', description: 'Full access to financial and billing modules',
    is_active: true, is_system: false, user_count: 2,
    permissions: buildPerms([
      ['mod-dashboard',    'sub-dashboard',    perms({ read: true })],
      ['mod-analytics',    'sub-analytics',    perms({ read: true })],
      ['mod-reports',      'sub-reports',      perms({ read: true })],
      ['mod-vehicles',     'sub-vehicles',     perms({ read: true })],
      ['mod-expenses',     'sub-expenses',     perms({ read: true, write: true, update: true, delete: true })],
      ['mod-vendors',      'sub-vendors',      perms({ read: true, write: true, update: true })],
      ['mod-subscription', 'sub-subscription', perms({ read: true, write: true, update: true })],
      ['mod-documents',    'sub-documents',    perms({ read: true })],
      ['mod-profile',      'sub-profile',      perms({ read: true, update: true })],
      ['mod-support',      'sub-support',      perms({ read: true })],
    ]),
    created_at: '2024-02-01T00:00:00Z', updated_at: '2024-02-20T00:00:00Z',
  },
  {
    id: 'role-viewer', name: 'Read-Only Viewer', description: 'View-only access to all non-admin modules',
    is_active: true, is_system: false, user_count: 5,
    permissions: buildPerms(
      SEED_MODULES
        .filter(m => m.id !== 'mod-admin')
        .flatMap(m => m.submodules.map(s => [m.id, s.id, perms({ read: true })] as [string, string, ReturnType<typeof perms>]))
    ),
    created_at: '2024-03-01T00:00:00Z', updated_at: '2024-03-01T00:00:00Z',
  },
];

const SEED_USER_ROLES: RbacUserRole[] = [
  { user_id: 1, user_name: 'Admin User',     user_email: 'admin@fleetiq.com',         is_active: true,  role_ids: ['role-super']                      },
  { user_id: 2, user_name: 'John Fletcher',  user_email: 'john.fletcher@fleetiq.com', is_active: true,  role_ids: ['role-fleet-mgr']                  },
  { user_id: 3, user_name: 'Alice Morales',  user_email: 'alice.morales@fleetiq.com', is_active: true,  role_ids: ['role-driver']                     },
  { user_id: 4, user_name: 'Bob Nguyen',     user_email: 'bob.nguyen@fleetiq.com',    is_active: true,  role_ids: ['role-finance']                    },
  { user_id: 5, user_name: 'Charlie Stone',  user_email: 'charlie@fleetiq.com',       is_active: false, role_ids: ['role-driver']                     },
  { user_id: 6, user_name: 'Diana Chen',     user_email: 'diana@fleetiq.com',         is_active: true,  role_ids: ['role-viewer', 'role-driver']       },
  { user_id: 7, user_name: 'Eve Kowalski',   user_email: 'eve@fleetiq.com',           is_active: true,  role_ids: ['role-fleet-mgr', 'role-finance']   },
  { user_id: 8, user_name: 'Frank Osei',     user_email: 'frank@fleetiq.com',         is_active: true,  role_ids: []                                  },
];

const SEED_AUDIT: AuditEntry[] = [
  { id: '1', action: 'create', entity_type: 'role',      entity_id: 'role-fleet-mgr', entity_name: 'Fleet Manager', changed_by: 'Admin User', detail: 'Role created with 12 permissions',        timestamp: '2024-03-01T10:00:00Z' },
  { id: '2', action: 'assign', entity_type: 'user_role', entity_id: '2',              entity_name: 'John Fletcher', changed_by: 'Admin User', detail: 'Assigned role: Fleet Manager',             timestamp: '2024-03-01T10:05:00Z' },
  { id: '3', action: 'update', entity_type: 'role',      entity_id: 'role-fleet-mgr', entity_name: 'Fleet Manager', changed_by: 'Admin User', detail: 'Updated permissions for Operations module', timestamp: '2024-03-01T11:00:00Z' },
  { id: '4', action: 'create', entity_type: 'module',    entity_id: 'mod-compliance', entity_name: 'Compliance',    changed_by: 'Admin User', detail: 'Module created with 3 submodules',         timestamp: '2024-03-02T09:00:00Z' },
  { id: '5', action: 'assign', entity_type: 'user_role', entity_id: '6',              entity_name: 'Diana Chen',    changed_by: 'Admin User', detail: 'Assigned roles: Viewer, Driver',           timestamp: '2024-03-05T14:30:00Z' },
  { id: '6', action: 'delete', entity_type: 'submodule', entity_id: 'old-sub',        entity_name: 'Legacy Reports','changed_by': 'Admin User', detail: 'Submodule removed after deprecation',   timestamp: '2024-03-06T08:00:00Z' },
];

// ─── Service ─────────────────────────────────────────────────────────────────

@Injectable({ providedIn: 'root' })
export class RbacService {
  private readonly _modules   = signal<RbacModule[]>(SEED_MODULES);
  private readonly _roles     = signal<RbacRole[]>(SEED_ROLES);
  private readonly _userRoles = signal<RbacUserRole[]>(SEED_USER_ROLES);
  private readonly _auditLog  = signal<AuditEntry[]>(SEED_AUDIT);

  readonly modules   = this._modules.asReadonly();
  readonly roles     = this._roles.asReadonly();
  readonly userRoles = this._userRoles.asReadonly();
  readonly auditLog  = this._auditLog.asReadonly();

  // ── Modules ────────────────────────────────────────────────────────────────

  getModules(): Observable<RbacModule[]> {
    // TODO: return this.http.get<{ success: boolean; data: RbacModule[] }>('/api/v1/admin/modules').pipe(map(r => r.data));
    return of(this._modules()).pipe(delay(300));
  }

  createModule(data: Pick<RbacModule, 'id' | 'name' | 'description' | 'icon'>): Observable<RbacModule> {
    const id = data.id.trim();
    if (this._modules().some(m => m.id === id)) {
      return throwError(() => new Error(`Module id "${id}" already exists`));
    }

    const mod: RbacModule = {
      id,
      name: data.name,
      description: data.description,
      icon: data.icon,
      order: this._modules().length,
      expanded: true,
      submodules: [],
    };
    this._modules.update(m => [...m, mod]);
    this._addAudit('create', 'module', mod.id, mod.name, `Module "${mod.name}" created`);
    return of(mod).pipe(delay(200));
  }

  updateModule(id: string, data: Partial<Pick<RbacModule, 'name' | 'description' | 'icon'>>): Observable<RbacModule> {
    let updated!: RbacModule;
    this._modules.update(mods => mods.map(m => m.id !== id ? m : (updated = { ...m, ...data })));
    this._addAudit('update', 'module', id, updated.name, 'Module details updated');
    return of(updated).pipe(delay(200));
  }

  deleteModule(id: string): Observable<void> {
    const mod = this._modules().find(m => m.id === id);
    this._modules.update(mods => mods.filter(m => m.id !== id).map((m, i) => ({ ...m, order: i })));
    this._roles.update(roles => roles.map(role => {
      const permissions = { ...role.permissions };
      delete permissions[id];
      return { ...role, permissions };
    }));
    if (mod) this._addAudit('delete', 'module', id, mod.name, `Module "${mod.name}" and its ${mod.submodules.length} submodules deleted`);
    return of(void 0).pipe(delay(200));
  }

  reorderModules(previousIndex: number, currentIndex: number): void {
    this._modules.update(mods => {
      const arr = [...mods];
      const [item] = arr.splice(previousIndex, 1);
      arr.splice(currentIndex, 0, item);
      return arr.map((m, i) => ({ ...m, order: i }));
    });
  }

  toggleModuleExpanded(id: string): void {
    this._modules.update(mods => mods.map(m => m.id === id ? { ...m, expanded: !m.expanded } : m));
  }

  // ── Submodules ─────────────────────────────────────────────────────────────

  createSubmodule(moduleId: string, data: Pick<RbacSubmodule, 'id' | 'module_id' | 'name' | 'description' | 'icon'>): Observable<RbacSubmodule> {
    const id = data.id.trim();
    if (data.module_id !== moduleId) {
      return throwError(() => new Error(`Submodule module_id must match ${moduleId}`));
    }
    if (this._modules().some(m => m.submodules.some(s => s.id === id))) {
      return throwError(() => new Error(`Submodule id "${id}" already exists`));
    }

    let sub!: RbacSubmodule;
    this._modules.update(mods => mods.map(m => {
      if (m.id !== moduleId) return m;
      sub = {
        id,
        module_id: moduleId,
        name: data.name,
        description: data.description,
        icon: data.icon,
        order: m.submodules.length,
      };
      return { ...m, submodules: [...m.submodules, sub] };
    }));
    if (!sub) {
      return throwError(() => new Error(`Module "${moduleId}" not found`));
    }
    this._addAudit('create', 'submodule', sub.id, sub.name, `Submodule "${sub.name}" added to module`);
    return of(sub).pipe(delay(200));
  }

  updateSubmodule(moduleId: string, subId: string, data: Partial<Pick<RbacSubmodule, 'name' | 'description' | 'icon'>>): Observable<RbacSubmodule> {
    let updated!: RbacSubmodule;
    this._modules.update(mods => mods.map(m => {
      if (m.id !== moduleId) return m;
      return { ...m, submodules: m.submodules.map(s => s.id !== subId ? s : (updated = { ...s, ...data })) };
    }));
    this._addAudit('update', 'submodule', subId, updated.name, 'Submodule details updated');
    return of(updated).pipe(delay(200));
  }

  deleteSubmodule(moduleId: string, subId: string): Observable<void> {
    let name = '';
    this._modules.update(mods => mods.map(m => {
      if (m.id !== moduleId) return m;
      const sub = m.submodules.find(s => s.id === subId);
      name = sub?.name ?? '';
      return { ...m, submodules: m.submodules.filter(s => s.id !== subId).map((s, i) => ({ ...s, order: i })) };
    }));
    this._roles.update(roles => roles.map(role => {
      const modPerms = { ...(role.permissions[moduleId] ?? {}) };
      delete modPerms[subId];
      return { ...role, permissions: { ...role.permissions, [moduleId]: modPerms } };
    }));
    this._addAudit('delete', 'submodule', subId, name, `Submodule "${name}" deleted`);
    return of(void 0).pipe(delay(200));
  }

  reorderSubmodules(moduleId: string, previousIndex: number, currentIndex: number): void {
    this._modules.update(mods => mods.map(m => {
      if (m.id !== moduleId) return m;
      const arr = [...m.submodules];
      const [item] = arr.splice(previousIndex, 1);
      arr.splice(currentIndex, 0, item);
      return { ...m, submodules: arr.map((s, i) => ({ ...s, order: i })) };
    }));
  }

  // ── Roles ──────────────────────────────────────────────────────────────────

  getRoles(): Observable<RbacRole[]> {
    // TODO: return this.http.get<{ data: RbacRole[] }>('/api/v1/admin/rbac/roles').pipe(map(r => r.data));
    return of(this._roles()).pipe(delay(300));
  }

  createRole(data: Pick<RbacRole, 'name' | 'description'>): Observable<RbacRole> {
    const role: RbacRole = {
      id: genId(), is_active: true, is_system: false, permissions: {},
      user_count: 0, created_at: nowIso(), updated_at: nowIso(), ...data,
    };
    this._roles.update(r => [...r, role]);
    this._addAudit('create', 'role', role.id, role.name, `Role "${role.name}" created`);
    return of(role).pipe(delay(200));
  }

  updateRole(id: string, data: Partial<Pick<RbacRole, 'name' | 'description' | 'is_active' | 'permissions'>>): Observable<RbacRole> {
    let updated!: RbacRole;
    this._roles.update(roles => roles.map(r => r.id !== id ? r : (updated = { ...r, ...data, updated_at: nowIso() })));
    this._addAudit('update', 'role', id, updated.name, 'Role permissions updated');
    return of(updated).pipe(delay(200));
  }

  deleteRole(id: string): Observable<void> {
    const role = this._roles().find(r => r.id === id);
    this._roles.update(roles => roles.filter(r => r.id !== id));
    if (role) this._addAudit('delete', 'role', id, role.name, `Role "${role.name}" deleted`);
    return of(void 0).pipe(delay(200));
  }

  // ── User Roles ─────────────────────────────────────────────────────────────

  getUserRoles(): Observable<RbacUserRole[]> {
    // TODO: return this.http.get<{ data: RbacUserRole[] }>('/api/v1/admin/rbac/user-roles').pipe(map(r => r.data));
    return of(this._userRoles()).pipe(delay(300));
  }

  assignUserRoles(userId: number, roleIds: string[]): Observable<RbacUserRole> {
    let updated!: RbacUserRole;
    this._userRoles.update(users => users.map(u => u.user_id !== userId ? u : (updated = { ...u, role_ids: roleIds })));
    const roleNames = roleIds.map(id => this._roles().find(r => r.id === id)?.name ?? id).join(', ') || 'none';
    this._addAudit('assign', 'user_role', String(userId), updated.user_name, `Roles assigned: ${roleNames}`);
    return of(updated).pipe(delay(200));
  }

  // ── Audit ──────────────────────────────────────────────────────────────────

  getAuditLog(): Observable<AuditEntry[]> {
    return of(this._auditLog()).pipe(delay(300));
  }

  private _addAudit(action: AuditAction, type: EntityType, entityId: string, name: string, detail: string): void {
    const entry: AuditEntry = {
      id: genId(), action, entity_type: type,
      entity_id: entityId, entity_name: name,
      changed_by: 'Current User', detail, timestamp: nowIso(),
    };
    this._auditLog.update(log => [entry, ...log].slice(0, 100));
  }
}
