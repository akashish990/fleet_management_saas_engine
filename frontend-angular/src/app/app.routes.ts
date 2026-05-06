import { Routes } from '@angular/router';
import { authGuard } from '@core/guards/auth.guard';
import { permissionChildGuard } from '@core/guards/permission.guard';

export const APP_ROUTES: Routes = [
  {
    path: 'login',
    loadComponent: () => import('./features/auth/login/login.component').then(m => m.LoginComponent)
  },
  {
    path: '',
    loadComponent: () => import('./layout/shell/shell.component').then(m => m.ShellComponent),
    canActivate: [authGuard],
    canActivateChild: [permissionChildGuard],
    children: [
      { path: '', redirectTo: 'dashboard', pathMatch: 'full' },
      {
        path: 'dashboard',
        loadComponent: () => import('./features/dashboard/dashboard.component').then(m => m.DashboardComponent),
        data: { breadcrumb: 'Dashboard', permission: { moduleId: 'mod-dashboard', submoduleId: 'sub-dashboard', action: 'read' } }
      },
      {
        path: 'live-map',
        loadComponent: () => import('./features/live-map/live-map.component').then(m => m.LiveMapComponent),
        data: { breadcrumb: 'Live Map', permission: { moduleId: 'mod-live-map', submoduleId: 'sub-live-map', action: 'read' } }
      },
      {
        path: 'analytics',
        loadComponent: () => import('./features/dashboard/analytics.component').then(m => m.AnalyticsComponent),
        data: { breadcrumb: 'Analytics', permission: { moduleId: 'mod-analytics', submoduleId: 'sub-analytics', action: 'read' } }
      },
      {
        path: 'ai-insights',
        loadComponent: () => import('./features/ai/insights/ai-insights.component').then(m => m.AiInsightsComponent),
        data: { breadcrumb: 'AI Insights', permission: { moduleId: 'mod-ai-insights', submoduleId: 'sub-ai-insights', action: 'read' } }
      },
      {
        path: 'ai-intelligence',
        data: { breadcrumb: 'AI Intelligence' },
        children: [
          {
            path: 'driver-intelligence',
            loadComponent: () => import('./features/ai/intelligence/driver/driver-intelligence.component').then(m => m.DriverIntelligenceComponent),
            data: { breadcrumb: 'Driver Intelligence', permission: { moduleId: 'mod-ai-intelligence', submoduleId: 'sub-driver-intelligence', action: 'read' } }
          },
          {
            path: 'risk-anomalies',
            loadComponent: () => import('./features/ai/intelligence/risk/risk-anomalies.component').then(m => m.RiskAnomaliesComponent),
            data: { breadcrumb: 'Risk & Anomalies', permission: { moduleId: 'mod-ai-intelligence', submoduleId: 'sub-risk-anomalies', action: 'read' } }
          },
          {
            path: 'fuel-efficiency',
            loadComponent: () => import('./features/ai/intelligence/fuel/fuel-efficiency.component').then(m => m.FuelEfficiencyComponent),
            data: { breadcrumb: 'Fuel Efficiency', permission: { moduleId: 'mod-ai-intelligence', submoduleId: 'sub-fuel-efficiency', action: 'read' } }
          },
          {
            path: 'fleet-utilization',
            loadComponent: () => import('./features/ai/intelligence/fleet/fleet-utilization.component').then(m => m.FleetUtilizationComponent),
            data: { breadcrumb: 'Fleet Utilization', permission: { moduleId: 'mod-ai-intelligence', submoduleId: 'sub-fleet-utilization', action: 'read' } }
          },
          {
            path: 'smart-insights',
            loadComponent: () => import('./features/ai/intelligence/smart/smart-insights.component').then(m => m.SmartInsightsComponent),
            data: { breadcrumb: 'Smart Insights', permission: { moduleId: 'mod-ai-intelligence', submoduleId: 'sub-smart-insights', action: 'read' } }
          }
        ]
      },
      {
        path: 'vehicles',
        data: { breadcrumb: 'Vehicles' },
        children: [
          {
            path: '',
            loadComponent: () => import('./features/vehicles/list/vehicles.component').then(m => m.VehiclesComponent),
            data: { permission: { moduleId: 'mod-vehicles', submoduleId: 'sub-vehicles', action: 'read' } }
          },
          {
            path: ':id/details',
            loadComponent: () => import('./features/vehicles/detail/vehicle-detail.component').then(m => m.VehicleDetailComponent),
            data: { breadcrumb: 'Details', permission: { moduleId: 'mod-vehicles', submoduleId: 'sub-vehicles', action: 'read' } }
          }
        ]
      },
      {
        path: 'vehicle-groups',
        loadComponent: () => import('./features/vehicles/groups/vehicle-groups.component').then(m => m.VehicleGroupsComponent),
        data: { breadcrumb: 'Vehicle Groups', permission: { moduleId: 'mod-vehicle-groups', submoduleId: 'sub-vehicle-groups', action: 'read' } }
      },
      {
        path: 'drivers',
        data: { breadcrumb: 'Drivers' },
        children: [
          {
            path: '',
            loadComponent: () => import('./features/drivers/list/drivers.component').then(m => m.DriversComponent),
            data: { permission: { moduleId: 'mod-drivers', submoduleId: 'sub-drivers', action: 'read' } }
          },
          {
            path: 'performance',
            loadComponent: () => import('./features/drivers/performance/driver-performance.component').then(m => m.DriverPerformanceComponent),
            data: { breadcrumb: 'Performance', permission: { moduleId: 'mod-drivers', submoduleId: 'sub-driver-performance', action: 'read' } }
          }
        ]
      },
      {
        path: 'trips',
        data: { breadcrumb: 'Trips' },
        children: [
          {
            path: '',
            loadComponent: () => import('./features/trips/list/trips.component').then(m => m.TripsComponent),
            data: { permission: { moduleId: 'mod-trips', submoduleId: 'sub-trips', action: 'read' } }
          },
          {
            path: 'replay',
            loadComponent: () => import('./features/trips/replay/route-replay.component').then(m => m.RouteReplayComponent),
            data: { breadcrumb: 'Route Replay', permission: { moduleId: 'mod-trips', submoduleId: 'sub-route-replay', action: 'read' } }
          }
        ]
      },
      {
        path: 'alerts',
        loadComponent: () => import('./features/alerts/alerts.component').then(m => m.AlertsComponent),
        data: { breadcrumb: 'Alerts', permission: { moduleId: 'mod-alerts', submoduleId: 'sub-alerts', action: 'read' } }
      },
      {
        path: 'geofence',
        loadComponent: () => import('./features/geofence/geofence.component').then(m => m.GeofenceComponent),
        data: { breadcrumb: 'Geofence', permission: { moduleId: 'mod-geofence', submoduleId: 'sub-geofence', action: 'read' } }
      },
      {
        path: 'fuel',
        loadComponent: () => import('./features/fuel/fuel.component').then(m => m.FuelComponent),
        data: { breadcrumb: 'Fuel', permission: { moduleId: 'mod-fuel', submoduleId: 'sub-fuel', action: 'read' } }
      },
      {
        path: 'maintenance',
        loadComponent: () => import('./features/maintenance/maintenance.component').then(m => m.MaintenanceComponent),
        data: { breadcrumb: 'Maintenance', permission: { moduleId: 'mod-maintenance', submoduleId: 'sub-maintenance', action: 'read' } }
      },
      {
        path: 'expenses',
        loadComponent: () => import('./features/expenses/expenses.component').then(m => m.ExpensesComponent),
        data: { breadcrumb: 'Expenses', permission: { moduleId: 'mod-expenses', submoduleId: 'sub-expenses', action: 'read' } }
      },
      {
        path: 'documents',
        loadComponent: () => import('./features/documents/documents.component').then(m => m.DocumentsComponent),
        data: { breadcrumb: 'Documents', permission: { moduleId: 'mod-documents', submoduleId: 'sub-documents', action: 'read' } }
      },
      {
        path: 'vendors',
        loadComponent: () => import('./features/vendors/vendors.component').then(m => m.VendorsComponent),
        data: { breadcrumb: 'Vendors', permission: { moduleId: 'mod-vendors', submoduleId: 'sub-vendors', action: 'read' } }
      },
      {
        path: 'reports',
        loadComponent: () => import('./features/reports/reports.component').then(m => m.ReportsComponent),
        data: { breadcrumb: 'Reports', permission: { moduleId: 'mod-reports', submoduleId: 'sub-reports', action: 'read' } }
      },
      {
        path: 'scorecard',
        loadComponent: () => import('./features/reports/scorecard.component').then(m => m.ScorecardComponent),
        data: { breadcrumb: 'Scorecard', permission: { moduleId: 'mod-scorecard', submoduleId: 'sub-scorecard', action: 'read' } }
      },
      {
        path: 'subscription',
        loadComponent: () => import('./features/subscription/subscription.component').then(m => m.SubscriptionComponent),
        data: { breadcrumb: 'Subscription', permission: { moduleId: 'mod-subscription', submoduleId: 'sub-subscription', action: 'read' } }
      },
      {
        path: 'support',
        loadComponent: () => import('./features/support/support.component').then(m => m.SupportComponent),
        data: { breadcrumb: 'Support', permission: { moduleId: 'mod-support', submoduleId: 'sub-support', action: 'read' } }
      },
      {
        path: 'profile',
        loadComponent: () => import('./features/profile/profile.component').then(m => m.ProfileComponent),
        data: { breadcrumb: 'Profile', permission: { moduleId: 'mod-profile', submoduleId: 'sub-profile', action: 'read' } }
      },
      {
        path: 'admin',
        data: { breadcrumb: 'Admin' },
        children: [
          {
            path: 'users',
            loadComponent: () => import('./features/admin/users/users.component').then(m => m.AdminUsersComponent),
            data: { breadcrumb: 'Users', permission: { moduleId: 'mod-admin', submoduleId: 'sub-admin-users', action: 'read' } }
          },
          {
            path: 'roles',
            loadComponent: () => import('./features/admin/roles/roles.component').then(m => m.AdminRolesComponent),
            data: { breadcrumb: 'Roles', permission: { moduleId: 'mod-admin', submoduleId: 'sub-admin-roles', action: 'read' } }
          },
          {
            path: 'devices',
            loadComponent: () => import('./features/admin/devices/devices.component').then(m => m.AdminDevicesComponent),
            data: { breadcrumb: 'Devices', permission: { moduleId: 'mod-admin', submoduleId: 'sub-admin-devices', action: 'read' } }
          },
          {
            path: 'subscriptions',
            loadComponent: () => import('./features/admin/subscription-management/subscription-management.component').then(m => m.SubscriptionManagementComponent),
            data: { breadcrumb: 'Subscriptions', permission: { moduleId: 'mod-admin', submoduleId: 'sub-admin-subscriptions', action: 'read' } }
          },
          {
            path: 'access-control',
            loadComponent: () => import('./features/admin/rbac/rbac.component').then(m => m.AdminRbacComponent),
            data: { breadcrumb: 'Access Control', permission: { moduleId: 'mod-admin', submoduleId: 'sub-admin-access-control', action: 'read' } }
          }
        ]
      },
      { path: '**', redirectTo: 'dashboard' }
    ]
  },
  { path: '**', redirectTo: 'login' }
];
