# RBAC Module API Contract

Only APIs required by `frontend-angular/src/app/features/admin/rbac`.

Base URL used below: `/api/v1/admin/rbac`

Response envelope:

```json
{
  "success": true,
  "message": "optional message",
  "data": {}
}
```

## Permission Object

```json
{
  "read": true,
  "write": false,
  "update": false,
  "delete": false
}
```

`read` controls menu visibility and route access. If `read` is `false` for a submodule, the frontend hides that menu item and blocks direct navigation to that route.

## 1. Modules

Important ID rule:

- `id` is provided by frontend when creating a module.
- Backend must not generate `id`.
- Backend must reject duplicate `id`.
- Backend must not allow changing `id` after creation.
- `id` is used for route/menu permission checks, so it must stay stable.

### GET `/modules`

Response:

```json
{
  "success": true,
  "data": [
    {
      "id": "mod-dashboard",
      "name": "Dashboard",
      "description": "Fleet command center",
      "icon": "dashboard",
      "order": 0,
      "expanded": true,
      "submodules": [
        {
          "id": "sub-dashboard",
          "module_id": "mod-dashboard",
          "name": "Dashboard",
          "description": "Fleet KPIs and command center",
          "icon": "dashboard",
          "order": 0
        }
      ]
    }
  ]
}
```

### POST `/modules`

Request:

```json
{
  "id": "mod-tyre",
  "name": "Tyre Management",
  "description": "Tyre lifecycle and replacements",
  "icon": "tool"
}
```

Response:

```json
{
  "success": true,
  "data": {
    "id": "mod-tyre",
    "name": "Tyre Management",
    "description": "Tyre lifecycle and replacements",
    "icon": "tool",
    "order": 22,
    "expanded": true,
    "submodules": []
  }
}
```

### PUT `/modules/{moduleId}`

Request:

```json
{
  "name": "Tyre Management",
  "description": "Tyre lifecycle and reports",
  "icon": "tool"
}
```

Do not accept `id` in update payload. If `id` is sent, backend should ignore it or return validation error.

Response:

```json
{
  "success": true,
  "data": {
    "id": "mod-tyre",
    "name": "Tyre Management",
    "description": "Tyre lifecycle and reports",
    "icon": "tool",
    "order": 22,
    "expanded": true,
    "submodules": []
  }
}
```

### DELETE `/modules/{moduleId}`

Response:

```json
{
  "success": true,
  "message": "Module deleted"
}
```

### POST `/modules/reorder`

Request:

```json
{
  "order": [
    "mod-dashboard",
    "mod-live-map",
    "mod-analytics"
  ]
}
```

Response:

```json
{
  "success": true,
  "message": "Module order updated"
}
```

## 2. Submodules

Important ID rule:

- `id` is provided by frontend when creating a submodule.
- `module_id` is also provided by frontend and must match `{moduleId}` in URL.
- Backend must not generate `id` or `module_id`.
- Backend must reject duplicate `id`.
- Backend must not allow changing `id` or `module_id` after creation.

### POST `/modules/{moduleId}/submodules`

Request:

```json
{
  "id": "sub-tyre-wear-report",
  "module_id": "mod-tyre",
  "name": "Wear Report",
  "description": "Tyre wear report",
  "icon": "file-text"
}
```

Response:

```json
{
  "success": true,
  "data": {
    "id": "sub-tyre-wear-report",
    "module_id": "mod-tyre",
    "name": "Wear Report",
    "description": "Tyre wear report",
    "icon": "file-text",
    "order": 0
  }
}
```

### PUT `/modules/{moduleId}/submodules/{submoduleId}`

Request:

```json
{
  "name": "Wear Dashboard",
  "description": "Tyre wear dashboard",
  "icon": "dashboard"
}
```

Do not accept `id` or `module_id` in update payload. If either is sent, backend should ignore it or return validation error.

Response:

```json
{
  "success": true,
  "data": {
    "id": "sub-tyre-wear-report",
    "module_id": "mod-tyre",
    "name": "Wear Dashboard",
    "description": "Tyre wear dashboard",
    "icon": "dashboard",
    "order": 0
  }
}
```

### DELETE `/modules/{moduleId}/submodules/{submoduleId}`

Response:

```json
{
  "success": true,
  "message": "Submodule deleted"
}
```

### POST `/modules/{moduleId}/submodules/reorder`

Request:

```json
{
  "order": [
    "sub-trips",
    "sub-route-replay"
  ]
}
```

Response:

```json
{
  "success": true,
  "message": "Submodule order updated"
}
```

## 3. Roles

### GET `/roles`

Response:

```json
{
  "success": true,
  "data": [
    {
      "id": "role-super",
      "name": "Super Admin",
      "description": "Full access with configurable menu visibility",
      "is_active": true,
      "is_system": true,
      "permissions": {
        "mod-dashboard": {
          "sub-dashboard": {
            "read": true,
            "write": true,
            "update": true,
            "delete": true
          }
        }
      },
      "user_count": 1,
      "created_at": "2026-05-04T08:30:00Z",
      "updated_at": "2026-05-04T08:30:00Z"
    }
  ]
}
```

### POST `/roles`

Request:

```json
{
  "name": "Operations Viewer",
  "description": "Read-only access for operations menus"
}
```

Response:

```json
{
  "success": true,
  "data": {
    "id": "role-ops-viewer",
    "name": "Operations Viewer",
    "description": "Read-only access for operations menus",
    "is_active": true,
    "is_system": false,
    "permissions": {},
    "user_count": 0,
    "created_at": "2026-05-04T08:30:00Z",
    "updated_at": "2026-05-04T08:30:00Z"
  }
}
```

### PUT `/roles/{roleId}`

Request:

```json
{
  "name": "Fleet Manager",
  "description": "Fleet team role",
  "is_active": true,
  "permissions": {
    "mod-vehicles": {
      "sub-vehicles": {
        "read": true,
        "write": true,
        "update": true,
        "delete": false
      }
    },
    "mod-admin": {
      "sub-admin-users": {
        "read": false,
        "write": false,
        "update": false,
        "delete": false
      }
    }
  }
}
```

Response:

```json
{
  "success": true,
  "data": {
    "id": "role-fleet-mgr",
    "name": "Fleet Manager",
    "description": "Fleet team role",
    "is_active": true,
    "is_system": false,
    "permissions": {
      "mod-vehicles": {
        "sub-vehicles": {
          "read": true,
          "write": true,
          "update": true,
          "delete": false
        }
      },
      "mod-admin": {
        "sub-admin-users": {
          "read": false,
          "write": false,
          "update": false,
          "delete": false
        }
      }
    },
    "user_count": 3,
    "created_at": "2026-05-04T08:30:00Z",
    "updated_at": "2026-05-04T09:00:00Z"
  }
}
```

### DELETE `/roles/{roleId}`

Response:

```json
{
  "success": true,
  "message": "Role deleted"
}
```

## 4. User Role Assignments

### GET `/user-roles`

Response:

```json
{
  "success": true,
  "data": [
    {
      "user_id": 2,
      "user_name": "John Fletcher",
      "user_email": "john.fletcher@fleetiq.com",
      "is_active": true,
      "role_ids": [
        "role-fleet-mgr"
      ]
    }
  ]
}
```

### PUT `/user-roles/{userId}`

Request:

```json
{
  "role_ids": [
    "role-fleet-mgr",
    "role-viewer"
  ]
}
```

Response:

```json
{
  "success": true,
  "data": {
    "user_id": 2,
    "user_name": "John Fletcher",
    "user_email": "john.fletcher@fleetiq.com",
    "is_active": true,
    "role_ids": [
      "role-fleet-mgr",
      "role-viewer"
    ]
  }
}
```

## 5. Audit Log

### GET `/audit-log`

Response:

```json
{
  "success": true,
  "data": [
    {
      "id": "a1f3bf73-738a-4a75-9e28-8e6a312f1f08",
      "action": "update",
      "entity_type": "role",
      "entity_id": "role-fleet-mgr",
      "entity_name": "Fleet Manager",
      "changed_by": "Admin User",
      "detail": "Updated permissions for Fleet Manager",
      "timestamp": "2026-05-04T09:10:00Z"
    }
  ]
}
```

Allowed `action` values:

```json
["create", "update", "delete", "assign", "revoke"]
```

Allowed `entity_type` values:

```json
["module", "submodule", "role", "user_role"]
```

## 6. Required Menu IDs

Backend must return these exact module/submodule IDs for current menu permission checks.

```json
[
  { "module_id": "mod-dashboard", "submodule_id": "sub-dashboard" },
  { "module_id": "mod-live-map", "submodule_id": "sub-live-map" },
  { "module_id": "mod-analytics", "submodule_id": "sub-analytics" },
  { "module_id": "mod-ai-insights", "submodule_id": "sub-ai-insights" },
  { "module_id": "mod-ai-intelligence", "submodule_id": "sub-driver-intelligence" },
  { "module_id": "mod-ai-intelligence", "submodule_id": "sub-risk-anomalies" },
  { "module_id": "mod-ai-intelligence", "submodule_id": "sub-fuel-efficiency" },
  { "module_id": "mod-ai-intelligence", "submodule_id": "sub-fleet-utilization" },
  { "module_id": "mod-ai-intelligence", "submodule_id": "sub-smart-insights" },
  { "module_id": "mod-vehicles", "submodule_id": "sub-vehicles" },
  { "module_id": "mod-vehicle-groups", "submodule_id": "sub-vehicle-groups" },
  { "module_id": "mod-drivers", "submodule_id": "sub-drivers" },
  { "module_id": "mod-drivers", "submodule_id": "sub-driver-performance" },
  { "module_id": "mod-trips", "submodule_id": "sub-trips" },
  { "module_id": "mod-trips", "submodule_id": "sub-route-replay" },
  { "module_id": "mod-alerts", "submodule_id": "sub-alerts" },
  { "module_id": "mod-geofence", "submodule_id": "sub-geofence" },
  { "module_id": "mod-reports", "submodule_id": "sub-reports" },
  { "module_id": "mod-scorecard", "submodule_id": "sub-scorecard" },
  { "module_id": "mod-maintenance", "submodule_id": "sub-maintenance" },
  { "module_id": "mod-fuel", "submodule_id": "sub-fuel" },
  { "module_id": "mod-expenses", "submodule_id": "sub-expenses" },
  { "module_id": "mod-documents", "submodule_id": "sub-documents" },
  { "module_id": "mod-vendors", "submodule_id": "sub-vendors" },
  { "module_id": "mod-subscription", "submodule_id": "sub-subscription" },
  { "module_id": "mod-support", "submodule_id": "sub-support" },
  { "module_id": "mod-profile", "submodule_id": "sub-profile" },
  { "module_id": "mod-admin", "submodule_id": "sub-admin-users" },
  { "module_id": "mod-admin", "submodule_id": "sub-admin-roles" },
  { "module_id": "mod-admin", "submodule_id": "sub-admin-access-control" },
  { "module_id": "mod-admin", "submodule_id": "sub-admin-devices" },
  { "module_id": "mod-admin", "submodule_id": "sub-admin-subscriptions" }
]
```
