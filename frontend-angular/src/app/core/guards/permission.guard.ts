import { inject } from '@angular/core';
import {
  CanActivateChildFn,
  CanActivateFn,
  CanMatchFn,
  Route,
  Router,
  UrlSegment,
} from '@angular/router';
import { PermissionRequirement, PermissionService } from '@core/services/permission.service';

const READABLE_FALLBACKS: Array<{ route: string; permission: PermissionRequirement }> = [
  { route: '/dashboard', permission: { moduleId: 'mod-dashboard', submoduleId: 'sub-dashboard', action: 'read' } },
  { route: '/live-map', permission: { moduleId: 'mod-live-map', submoduleId: 'sub-live-map', action: 'read' } },
  { route: '/analytics', permission: { moduleId: 'mod-analytics', submoduleId: 'sub-analytics', action: 'read' } },
  { route: '/ai-insights', permission: { moduleId: 'mod-ai-insights', submoduleId: 'sub-ai-insights', action: 'read' } },
  { route: '/ai-intelligence/driver-intelligence', permission: { moduleId: 'mod-ai-intelligence', submoduleId: 'sub-driver-intelligence', action: 'read' } },
  { route: '/ai-intelligence/risk-anomalies', permission: { moduleId: 'mod-ai-intelligence', submoduleId: 'sub-risk-anomalies', action: 'read' } },
  { route: '/ai-intelligence/fuel-efficiency', permission: { moduleId: 'mod-ai-intelligence', submoduleId: 'sub-fuel-efficiency', action: 'read' } },
  { route: '/ai-intelligence/fleet-utilization', permission: { moduleId: 'mod-ai-intelligence', submoduleId: 'sub-fleet-utilization', action: 'read' } },
  { route: '/ai-intelligence/smart-insights', permission: { moduleId: 'mod-ai-intelligence', submoduleId: 'sub-smart-insights', action: 'read' } },
  { route: '/vehicles', permission: { moduleId: 'mod-vehicles', submoduleId: 'sub-vehicles', action: 'read' } },
  { route: '/vehicle-groups', permission: { moduleId: 'mod-vehicle-groups', submoduleId: 'sub-vehicle-groups', action: 'read' } },
  { route: '/drivers', permission: { moduleId: 'mod-drivers', submoduleId: 'sub-drivers', action: 'read' } },
  { route: '/drivers/performance', permission: { moduleId: 'mod-drivers', submoduleId: 'sub-driver-performance', action: 'read' } },
  { route: '/trips', permission: { moduleId: 'mod-trips', submoduleId: 'sub-trips', action: 'read' } },
  { route: '/trips/replay', permission: { moduleId: 'mod-trips', submoduleId: 'sub-route-replay', action: 'read' } },
  { route: '/alerts', permission: { moduleId: 'mod-alerts', submoduleId: 'sub-alerts', action: 'read' } },
  { route: '/geofence', permission: { moduleId: 'mod-geofence', submoduleId: 'sub-geofence', action: 'read' } },
  { route: '/fuel', permission: { moduleId: 'mod-fuel', submoduleId: 'sub-fuel', action: 'read' } },
  { route: '/maintenance', permission: { moduleId: 'mod-maintenance', submoduleId: 'sub-maintenance', action: 'read' } },
  { route: '/expenses', permission: { moduleId: 'mod-expenses', submoduleId: 'sub-expenses', action: 'read' } },
  { route: '/documents', permission: { moduleId: 'mod-documents', submoduleId: 'sub-documents', action: 'read' } },
  { route: '/vendors', permission: { moduleId: 'mod-vendors', submoduleId: 'sub-vendors', action: 'read' } },
  { route: '/reports', permission: { moduleId: 'mod-reports', submoduleId: 'sub-reports', action: 'read' } },
  { route: '/scorecard', permission: { moduleId: 'mod-scorecard', submoduleId: 'sub-scorecard', action: 'read' } },
  { route: '/subscription', permission: { moduleId: 'mod-subscription', submoduleId: 'sub-subscription', action: 'read' } },
  { route: '/support', permission: { moduleId: 'mod-support', submoduleId: 'sub-support', action: 'read' } },
  { route: '/profile', permission: { moduleId: 'mod-profile', submoduleId: 'sub-profile', action: 'read' } },
  { route: '/admin/users', permission: { moduleId: 'mod-admin', submoduleId: 'sub-admin-users', action: 'read' } },
  { route: '/admin/roles', permission: { moduleId: 'mod-admin', submoduleId: 'sub-admin-roles', action: 'read' } },
  { route: '/admin/devices', permission: { moduleId: 'mod-admin', submoduleId: 'sub-admin-devices', action: 'read' } },
  { route: '/admin/subscriptions', permission: { moduleId: 'mod-admin', submoduleId: 'sub-admin-subscriptions', action: 'read' } },
  { route: '/admin/access-control', permission: { moduleId: 'mod-admin', submoduleId: 'sub-admin-access-control', action: 'read' } },
];

function readRequirement(data: Route['data']): PermissionRequirement | null {
  return (data?.['permission'] as PermissionRequirement | undefined) ?? null;
}

function firstReadableRoute(permission: PermissionService): string {
  return READABLE_FALLBACKS.find(item => permission.hasPermission(item.permission))?.route ?? '/login';
}

function checkPermission(requirement: PermissionRequirement | null) {
  if (!requirement) return true;

  const permission = inject(PermissionService);
  const router = inject(Router);

  return permission.hasPermission({ ...requirement, action: requirement.action ?? 'read' })
    ? true
    : router.parseUrl(firstReadableRoute(permission));
}

export const permissionGuard: CanActivateFn = route => checkPermission(readRequirement(route.data));

export const permissionChildGuard: CanActivateChildFn = childRoute =>
  checkPermission(readRequirement(childRoute.data));

export const permissionMatchGuard: CanMatchFn = (route: Route, _segments: UrlSegment[]) =>
  checkPermission(readRequirement(route.data));
