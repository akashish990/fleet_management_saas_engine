import { Component, Input, ChangeDetectionStrategy, inject, computed, signal } from '@angular/core';
import { CommonModule } from '@angular/common';
import { RouterLink, RouterLinkActive } from '@angular/router';
import { NzMenuModule } from 'ng-zorro-antd/menu';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzToolTipModule } from 'ng-zorro-antd/tooltip';
import { ThemeService } from '@core/services/theme.service';
import { PermissionMenuItem, PermissionService } from '@core/services/permission.service';
import { faIconClass } from '@core/utils/fa-icon.util';

interface NavItem extends PermissionMenuItem {
  label: string;
  icon: string;
  route?: string;
  adminOnly?: boolean;
  children?: NavItem[];
}

@Component({
  selector: 'app-sidebar',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [CommonModule, RouterLink, RouterLinkActive, NzMenuModule, NzIconModule, NzToolTipModule],
  templateUrl: './sidebar.component.html',
  styleUrls: ['./sidebar.component.scss']
})
export class SidebarComponent {
  @Input() collapsed = false;
  @Input() isAdmin = false;

  private readonly themeService = inject(ThemeService);
  private readonly permissionService = inject(PermissionService);
  readonly menuTheme = computed(() => this.themeService.theme() === 'light' ? 'light' : 'dark');
  readonly hoveredSubmenu = signal<string | null>(null);

  readonly navItems: NavItem[] = [
    { label: 'Dashboard',        icon: 'dashboard',     route: '/dashboard', permission: { moduleId: 'mod-dashboard', submoduleId: 'sub-dashboard' } },
    { label: 'Live Map',         icon: 'environment',   route: '/live-map', permission: { moduleId: 'mod-live-map', submoduleId: 'sub-live-map' } },
    { label: 'Analytics',        icon: 'line-chart',    route: '/analytics', permission: { moduleId: 'mod-analytics', submoduleId: 'sub-analytics' } },
    { label: 'AI Insights',      icon: 'bulb',          route: '/ai-insights', permission: { moduleId: 'mod-ai-insights', submoduleId: 'sub-ai-insights' } },
    { label: 'AI Intelligence',  icon: 'robot',         children: [
      { label: 'Driver Intel',   icon: 'team',          route: '/ai-intelligence/driver-intelligence', permission: { moduleId: 'mod-ai-intelligence', submoduleId: 'sub-driver-intelligence' } },
      { label: 'Risk & Anomaly', icon: 'warning',       route: '/ai-intelligence/risk-anomalies', permission: { moduleId: 'mod-ai-intelligence', submoduleId: 'sub-risk-anomalies' } },
      { label: 'Fuel Efficiency',icon: 'thunderbolt',   route: '/ai-intelligence/fuel-efficiency', permission: { moduleId: 'mod-ai-intelligence', submoduleId: 'sub-fuel-efficiency' } },
      { label: 'Fleet Util.',    icon: 'bar-chart',     route: '/ai-intelligence/fleet-utilization', permission: { moduleId: 'mod-ai-intelligence', submoduleId: 'sub-fleet-utilization' } },
      { label: 'Smart Insights', icon: 'fund',          route: '/ai-intelligence/smart-insights', permission: { moduleId: 'mod-ai-intelligence', submoduleId: 'sub-smart-insights' } },
    ]},
    { label: 'Vehicles',         icon: 'car',           route: '/vehicles', permission: { moduleId: 'mod-vehicles', submoduleId: 'sub-vehicles' } },
    { label: 'Vehicle Groups',   icon: 'appstore',      route: '/vehicle-groups', permission: { moduleId: 'mod-vehicle-groups', submoduleId: 'sub-vehicle-groups' } },
    { label: 'Drivers',          icon: 'team',          route: '/drivers', permission: { moduleId: 'mod-drivers', submoduleId: 'sub-drivers' } },
    { label: 'Trips',            icon: 'swap',          route: '/trips', permission: { moduleId: 'mod-trips', submoduleId: 'sub-trips' } },
    { label: 'Alerts',           icon: 'alert',         route: '/alerts', permission: { moduleId: 'mod-alerts', submoduleId: 'sub-alerts' } },
    { label: 'Geofence',         icon: 'pushpin',       route: '/geofence', permission: { moduleId: 'mod-geofence', submoduleId: 'sub-geofence' } },
    { label: 'Reports',          icon: 'file-text',     route: '/reports', permission: { moduleId: 'mod-reports', submoduleId: 'sub-reports' } },
    { label: 'Scorecard',        icon: 'trophy',        route: '/scorecard', permission: { moduleId: 'mod-scorecard', submoduleId: 'sub-scorecard' } },
    { label: 'Maintenance',      icon: 'tool',          route: '/maintenance', permission: { moduleId: 'mod-maintenance', submoduleId: 'sub-maintenance' } },
    { label: 'Fuel',             icon: 'thunderbolt',   route: '/fuel', permission: { moduleId: 'mod-fuel', submoduleId: 'sub-fuel' } },
    { label: 'Expenses',         icon: 'dollar',        route: '/expenses', permission: { moduleId: 'mod-expenses', submoduleId: 'sub-expenses' } },
    { label: 'Documents',        icon: 'folder',        route: '/documents', permission: { moduleId: 'mod-documents', submoduleId: 'sub-documents' } },
    { label: 'Vendors',          icon: 'shop',          route: '/vendors', permission: { moduleId: 'mod-vendors', submoduleId: 'sub-vendors' } },
    { label: 'Subscription',     icon: 'credit-card',   route: '/subscription', permission: { moduleId: 'mod-subscription', submoduleId: 'sub-subscription' } },
    { label: 'Support',          icon: 'customer-service', route: '/support', permission: { moduleId: 'mod-support', submoduleId: 'sub-support' } },
  ];

  readonly adminItems: NavItem[] = [
    { label: 'Users',            icon: 'user',          route: '/admin/users',           adminOnly: true, permission: { moduleId: 'mod-admin', submoduleId: 'sub-admin-users' } },
    { label: 'Roles',            icon: 'safety',        route: '/admin/roles',           adminOnly: true, permission: { moduleId: 'mod-admin', submoduleId: 'sub-admin-roles' } },
    { label: 'Access Control',   icon: 'key',           route: '/admin/access-control',  adminOnly: true, permission: { moduleId: 'mod-admin', submoduleId: 'sub-admin-access-control' } },
    { label: 'Devices',          icon: 'mobile',        route: '/admin/devices',         adminOnly: true, permission: { moduleId: 'mod-admin', submoduleId: 'sub-admin-devices' } },
    { label: 'Subscriptions',    icon: 'credit-card',   route: '/admin/subscriptions',   adminOnly: true, permission: { moduleId: 'mod-admin', submoduleId: 'sub-admin-subscriptions' } },
  ];

  readonly visibleItems = computed(() => this.permissionService.filterMenuItems(this.navItems));
  readonly visibleAdminItems = computed(() => this.permissionService.filterMenuItems(this.adminItems));

  openSubmenu(label: string): void {
    if (!this.collapsed) {
      this.hoveredSubmenu.set(label);
    }
  }

  closeSubmenu(label: string): void {
    if (this.hoveredSubmenu() === label) {
      this.hoveredSubmenu.set(null);
    }
  }

  faIcon(icon: string): string {
    return faIconClass(icon);
  }
}
