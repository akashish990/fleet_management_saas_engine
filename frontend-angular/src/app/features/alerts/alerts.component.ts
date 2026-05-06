import {
  AfterViewInit, Component, ChangeDetectionStrategy, inject, signal, OnInit, OnDestroy, computed, TemplateRef, ViewChild
} from '@angular/core';
import { CommonModule } from '@angular/common';
import { ReactiveFormsModule, FormBuilder, FormGroup, Validators } from '@angular/forms';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzTabsModule } from 'ng-zorro-antd/tabs';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzTagModule } from 'ng-zorro-antd/tag';
import { NzBadgeModule } from 'ng-zorro-antd/badge';
import { NzModalModule } from 'ng-zorro-antd/modal';
import { NzFormModule } from 'ng-zorro-antd/form';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzSwitchModule } from 'ng-zorro-antd/switch';
import { NzPopconfirmModule } from 'ng-zorro-antd/popconfirm';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzSpaceModule } from 'ng-zorro-antd/space';
import { NzToolTipModule } from 'ng-zorro-antd/tooltip';
import { NzEmptyModule } from 'ng-zorro-antd/empty';
import { NzInputNumberModule } from 'ng-zorro-antd/input-number';
import { interval, Subscription, switchMap } from 'rxjs';
import { AlertService } from '@core/services/alert.service';
import { VehicleService } from '@core/services/vehicle.service';
import {
  AlertNotification, AlertRule, AlertRuleCreate, AlertType, AlertSeverity
} from '@core/models/alert.model';
import { Vehicle } from '@core/models/vehicle.model';
import { PageHeaderService } from '../../layout/page-header/page-header.service';

@Component({
  selector: 'app-alerts',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, ReactiveFormsModule, NzCardModule, NzTabsModule, NzTableModule,
    NzButtonModule, NzIconModule, NzTagModule, NzBadgeModule, NzModalModule,
    NzFormModule, NzInputModule, NzSelectModule, NzSwitchModule, NzPopconfirmModule,
    NzSpaceModule, NzToolTipModule, NzEmptyModule, NzInputNumberModule
  ],
  templateUrl: './alerts.component.html',
  styleUrls: ['./alerts.component.scss']
})
export class AlertsComponent implements OnInit, AfterViewInit, OnDestroy {
  private readonly alertService = inject(AlertService);
  private readonly vehicleService = inject(VehicleService);
  private readonly message = inject(NzMessageService);
  private readonly fb = inject(FormBuilder);
  private readonly pageHeader = inject(PageHeaderService);

  @ViewChild('pageHeaderActions') private pageHeaderActions?: TemplateRef<unknown>;

  // Notifications
  notifications = signal<AlertNotification[]>([]);
  notifTotal = signal(0);
  notifPage = signal(1);
  notifPageSize = signal(20);
  notifLoading = signal(true);

  // Rules
  rules = signal<AlertRule[]>([]);
  rulesTotal = signal(0);
  rulesPage = signal(1);
  rulesPageSize = signal(20);
  rulesLoading = signal(true);
  vehicles = signal<Vehicle[]>([]);
  activeView = signal<'notifications' | 'rules'>('notifications');

  // Modal
  ruleModalVisible = signal(false);
  editingRule = signal<AlertRule | null>(null);
  saving = signal(false);

  unreadCount = computed(() =>
    this.notifications().filter(n => !n.is_read).length
  );

  criticalCount = computed(() =>
    this.notifications().filter(n => !n.is_read && n.severity === 'critical').length
  );

  activeRules = computed(() =>
    this.rules().filter(r => r.is_active).length
  );

  private pollSub?: Subscription;

  readonly alertTypes: { value: AlertType; label: string }[] = [
    { value: 'overspeed', label: 'Overspeed' },
    { value: 'ignition_on', label: 'Ignition On' },
    { value: 'ignition_off', label: 'Ignition Off' },
    { value: 'geofence_enter', label: 'Geofence Enter' },
    { value: 'geofence_exit', label: 'Geofence Exit' },
    { value: 'idle', label: 'Idle' },
    { value: 'harsh_brake', label: 'Harsh Braking' },
    { value: 'harsh_accel', label: 'Harsh Acceleration' },
    { value: 'low_battery', label: 'Low Battery' },
    { value: 'maintenance_due', label: 'Maintenance Due' },
    { value: 'no_gps', label: 'No GPS Signal' },
    { value: 'sos', label: 'SOS' },
  ];
  readonly severities: AlertSeverity[] = ['info', 'warning', 'critical'];

  ruleForm: FormGroup = this.fb.group({
    name:          ['', [Validators.required]],
    alert_type:    ['overspeed', [Validators.required]],
    threshold_value: [null],
    threshold_unit:  ['km/h'],
    vehicle_ids:   [[]],
    is_active:     [true],
    notify_email:  [true],
    notify_sms:    [false],
    notify_push:   [true],
    cooldown_minutes: [5],
  });

  get modalTitle(): string {
    return this.editingRule() ? 'Edit Alert Rule' : 'Create Alert Rule';
  }

  ngOnInit(): void {
    this.vehicleService.list({ per_page: 200 } as never).subscribe({
      next: res => this.vehicles.set(res.data)
    });
    this.loadNotifications();
    this.loadRules();
    // Auto-refresh notifications every 15s
    this.pollSub = interval(15000).pipe(
      switchMap(() => this.alertService.listNotifications({
        page: this.notifPage(),
        page_size: this.notifPageSize()
      }))
    ).subscribe({
      next: res => {
        this.notifications.set(res.data);
        this.notifTotal.set(res.total);
      }
    });
  }

  ngAfterViewInit(): void { this.pageHeader.setActions(this.pageHeaderActions ?? null); }

  ngOnDestroy(): void {
    this.pollSub?.unsubscribe();
    this.pageHeader.clearActions(this.pageHeaderActions);
  }

  loadNotifications(): void {
    this.notifLoading.set(true);
    this.alertService.listNotifications({
      page: this.notifPage(),
      page_size: this.notifPageSize()
    }).subscribe({
      next: res => {
        const rows = Array.isArray(res) ? res : (res?.data ?? []);
        this.notifications.set(rows);
        this.notifTotal.set(Array.isArray(res) ? rows.length : (res?.total ?? rows.length));
        this.notifLoading.set(false);
      },
      error: err => {
        this.message.error(err?.error?.message || 'Failed to load alerts');
        this.notifLoading.set(false);
      }
    });
  }

  loadRules(): void {
    this.rulesLoading.set(true);
    this.alertService.listRules().subscribe({
      next: res => {
        this.rules.set(res ?? []);
        this.rulesTotal.set((res ?? []).length);
        this.rulesLoading.set(false);
      },
      error: err => {
        this.message.error(err?.error?.message || 'Failed to load alert rules');
        this.rulesLoading.set(false);
      }
    });
  }

  markRead(n: AlertNotification): void {
    if (n.is_read) return;
    this.alertService.markRead(n.id).subscribe({
      next: () => {
        this.notifications.update(list =>
          list.map(item => item.id === n.id ? { ...item, is_read: true } : item)
        );
      },
      error: () => this.message.error('Failed to mark as read')
    });
  }

  markAllRead(): void {
    this.alertService.markAllRead().subscribe({
      next: () => {
        this.notifications.update(list => list.map(n => ({ ...n, is_read: true })));
        this.message.success('All notifications marked as read');
      },
      error: () => this.message.error('Failed to mark all as read')
    });
  }

  onNotifPageChange(page: number): void {
    this.notifPage.set(page);
    this.loadNotifications();
  }

  openCreateRule(): void {
    this.editingRule.set(null);
    this.ruleForm.reset({
      name: '',
      alert_type: 'overspeed',
      threshold_value: null,
      threshold_unit: 'km/h',
      vehicle_ids: [],
      is_active: true,
      notify_email: true,
      notify_sms: false,
      notify_push: true,
      cooldown_minutes: 5
    });
    this.ruleModalVisible.set(true);
  }

  openEditRule(rule: AlertRule): void {
    this.editingRule.set(rule);
    this.ruleForm.patchValue({
      name:             rule.name,
      alert_type:       rule.alert_type,
      threshold_value:  rule.threshold_value || null,
      threshold_unit:   rule.threshold_unit || 'km/h',
      vehicle_ids:      Array.isArray(rule.vehicle_ids) ? rule.vehicle_ids : [],
      is_active:        rule.is_active,
      notify_email:     rule.notify_email ?? true,
      notify_sms:       rule.notify_sms ?? false,
      notify_push:      rule.notify_push ?? true,
      cooldown_minutes: rule.cooldown_minutes || 5,
    });
    this.ruleModalVisible.set(true);
  }

  closeRuleModal(): void {
    this.ruleModalVisible.set(false);
  }

  saveRule(): void {
    if (this.ruleForm.invalid) { this.ruleForm.markAllAsTouched(); return; }
    this.saving.set(true);
    const val = this.ruleForm.value as AlertRuleCreate;
    const editing = this.editingRule();
    const op = editing
      ? this.alertService.updateRule(editing.id, val)
      : this.alertService.createRule(val);

    op.subscribe({
      next: () => {
        this.message.success(`Rule ${editing ? 'updated' : 'created'} successfully`);
        this.saving.set(false);
        this.ruleModalVisible.set(false);
        this.loadRules();
      },
      error: err => {
        this.message.error(err?.error?.message || 'An error occurred');
        this.saving.set(false);
      }
    });
  }

  deleteRule(id: number): void {
    this.alertService.deleteRule(id).subscribe({
      next: () => { this.message.success('Rule deleted'); this.loadRules(); },
      error: err => this.message.error(err?.error?.message || 'Delete failed')
    });
  }

  acknowledge(n: AlertNotification): void {
    this.alertService.acknowledge(n.id).subscribe({
      next: () => {
        this.notifications.update(list =>
          list.map(item => item.id === n.id ? { ...item, is_read: true, acknowledged_at: new Date().toISOString() } : item)
        );
        this.message.success('Alert acknowledged');
      },
      error: () => this.message.error('Failed to acknowledge alert')
    });
  }

  severityColor(s: string): string {
    const map: Record<string, string> = { critical: 'red', high: 'orange', warning: 'orange', medium: 'gold', low: 'blue', info: 'blue' };
    return map[s] || 'default';
  }

  typeLabel(t: string): string {
    return t.replace(/_/g, ' ').replace(/\b\w/g, c => c.toUpperCase());
  }
}
