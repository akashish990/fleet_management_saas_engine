export type PermissionKey = 'read' | 'write' | 'update' | 'delete';

export const PERMISSION_KEYS: PermissionKey[] = ['read', 'write', 'update', 'delete'];

export const PERMISSION_LABELS: Record<PermissionKey, string> = {
  read: 'Read',
  write: 'Write',
  update: 'Update',
  delete: 'Delete',
};

export const PERMISSION_COLORS: Record<PermissionKey, string> = {
  read: '#0EA5E9',
  write: '#10B981',
  update: '#F59E0B',
  delete: '#EF4444',
};

export interface RbacPermissions {
  read: boolean;
  write: boolean;
  update: boolean;
  delete: boolean;
}

export function emptyPermissions(): RbacPermissions {
  return { read: false, write: false, update: false, delete: false };
}

export function fullPermissions(): RbacPermissions {
  return { read: true, write: true, update: true, delete: true };
}

export interface RbacSubmodule {
  id: string;
  module_id: string;
  name: string;
  description: string;
  icon: string;
  order: number;
}

export interface RbacModule {
  id: string;
  name: string;
  description: string;
  icon: string;
  order: number;
  submodules: RbacSubmodule[];
  expanded: boolean;
}

/** Nested: moduleId → submoduleId → permissions */
export type RolePermissionMap = Record<string, Record<string, RbacPermissions>>;

export interface RbacRole {
  id: string;
  name: string;
  description: string;
  is_active: boolean;
  is_system: boolean;
  permissions: RolePermissionMap;
  user_count: number;
  created_at: string;
  updated_at: string;
}

export interface RbacUserRole {
  user_id: number;
  user_name: string;
  user_email: string;
  is_active: boolean;
  role_ids: string[];
}

export type AuditAction = 'create' | 'update' | 'delete' | 'assign' | 'revoke';
export type EntityType = 'module' | 'submodule' | 'role' | 'user_role';

export interface AuditEntry {
  id: string;
  action: AuditAction;
  entity_type: EntityType;
  entity_id: string;
  entity_name: string;
  changed_by: string;
  detail: string;
  timestamp: string;
}

export const AUDIT_ACTION_COLORS: Record<AuditAction, string> = {
  create: 'green',
  update: 'blue',
  delete: 'red',
  assign: 'purple',
  revoke: 'orange',
};
