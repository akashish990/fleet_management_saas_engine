import { AfterViewInit, Component, ChangeDetectionStrategy, inject, signal, OnDestroy, OnInit, computed, TemplateRef, ViewChild } from '@angular/core';
import { CommonModule } from '@angular/common';
import { FormsModule, ReactiveFormsModule, FormBuilder, Validators } from '@angular/forms';
import { HttpClient, HttpParams } from '@angular/common/http';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzTagModule } from 'ng-zorro-antd/tag';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzModalModule, NzModalService } from 'ng-zorro-antd/modal';
import { NzFormModule } from 'ng-zorro-antd/form';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzTabsModule } from 'ng-zorro-antd/tabs';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzDividerModule } from 'ng-zorro-antd/divider';
import { NzPopconfirmModule } from 'ng-zorro-antd/popconfirm';
import { NzDescriptionsModule } from 'ng-zorro-antd/descriptions';
import { environment } from '@env/environment';
import { PageHeaderService } from '../../../layout/page-header/page-header.service';

interface SubscriptionPlan {
  id: number;
  name: string;
  price?: number;
  price_monthly?: number;
  price_yearly?: number;
  billing_cycle?: string;
  features: string[];
  max_vehicles: number;
  max_users: number;
}

interface UserSubscription {
  id: number;
  user_id: number;
  user_name?: string;
  user_email?: string;
  user?: { first_name?: string; last_name?: string; email?: string };
  plan_id: number;
  plan_name?: string;
  plan?: { name?: string };
  status: 'active' | 'expired' | 'cancelled' | 'pending';
  start_date: string;
  end_date: string;
  amount?: number;
  amount_paid?: number;
  billing_cycle?: string;
  license_key?: string;
  license_expires_at?: string;
}

interface PaymentRequest {
  id: number;
  user_id: number;
  user_name?: string;
  user_email?: string;
  user?: { first_name?: string; last_name?: string; email?: string };
  plan_id: number;
  plan_name?: string;
  plan?: { name?: string };
  amount: number;
  payment_method: string;
  reference?: string;
  transaction_id?: string;
  reference_number?: string;
  status: 'pending' | 'confirmed' | 'rejected';
  created_at: string;
  notes?: string;
}

@Component({
  selector: 'app-subscription-management',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, FormsModule, ReactiveFormsModule,
    NzCardModule, NzTableModule, NzTagModule, NzButtonModule, NzIconModule,
    NzModalModule, NzFormModule, NzSelectModule, NzInputModule,
    NzTabsModule, NzDividerModule, NzPopconfirmModule, NzDescriptionsModule
  ],
  templateUrl: './subscription-management.component.html',
  styleUrls: ['./subscription-management.component.scss']
})
export class SubscriptionManagementComponent implements OnInit, AfterViewInit, OnDestroy {
  private readonly http = inject(HttpClient);
  private readonly modal = inject(NzModalService);
  private readonly msg = inject(NzMessageService);
  private readonly fb = inject(FormBuilder);
  private readonly pageHeader = inject(PageHeaderService);
  private readonly base = environment.apiUrl;

  @ViewChild('pageHeaderActions') private pageHeaderActions?: TemplateRef<unknown>;

  payments = signal<PaymentRequest[]>([]);
  subscriptions = signal<UserSubscription[]>([]);
  plans = signal<SubscriptionPlan[]>([]);
  loadingPayments = signal(false);
  loadingSubscriptions = signal(false);
  assignModalVisible = signal(false);
  saving = signal(false);
  selectedPayment = signal<PaymentRequest | null>(null);

  ngAfterViewInit(): void { this.pageHeader.setActions(this.pageHeaderActions ?? null); }
  ngOnDestroy(): void { this.pageHeader.clearActions(this.pageHeaderActions); }
  rejectModalVisible = signal(false);
  rejectReason = signal('');
  pendingPayments = computed(() => this.payments().filter(p => p.status === 'pending'));
  confirmedPayments = computed(() => this.payments().filter(p => p.status === 'confirmed'));

  assignForm = this.fb.group({
    user_id: [null as number | null, Validators.required],
    plan_id: [null as number | null, Validators.required],
    billing_cycle: ['monthly', Validators.required],
    notes: ['']
  });

  users = signal<{ id: number; name: string; email: string }[]>([]);

  ngOnInit(): void {
    this.loadPayments();
    this.loadSubscriptions();
    this.loadPlans();
    this.loadUsers();
  }

  loadPayments(): void {
    this.loadingPayments.set(true);
    this.http.get<unknown>(`${this.base}/admin/subscriptions/payments`).subscribe({
      next: r => { this.payments.set(this.unwrapArray<PaymentRequest>(r)); this.loadingPayments.set(false); },
      error: () => this.loadingPayments.set(false)
    });
  }

  loadSubscriptions(): void {
    this.loadingSubscriptions.set(true);
    this.http.get<unknown>(`${this.base}/admin/subscriptions`).subscribe({
      next: r => { this.subscriptions.set(this.unwrapArray<UserSubscription>(r)); this.loadingSubscriptions.set(false); },
      error: () => this.loadingSubscriptions.set(false)
    });
  }

  loadPlans(): void {
    this.http.get<unknown>(`${this.base}/subscriptions/plans`).subscribe({
      next: r => this.plans.set(this.unwrapArray<SubscriptionPlan>(r))
    });
  }

  loadUsers(): void {
    this.http.get<{ data: { id: number; first_name: string; last_name: string; email: string }[] }>(
      `${this.base}/admin/users`, { params: new HttpParams().set('page_size', '500') }
    ).subscribe({
      next: r => this.users.set((r.data || []).map(u => ({ id: u.id, name: `${u.first_name} ${u.last_name}`, email: u.email })))
    });
  }

  confirmPayment(p: PaymentRequest): void {
    this.modal.confirm({
      nzTitle: 'Confirm Payment',
      nzContent: `Confirm payment of $${p.amount} from ${this.userName(p)} for ${this.planName(p)}?`,
      nzOkText: 'Confirm',
      nzOnOk: () => {
        this.http.put(`${this.base}/admin/subscriptions/payments/${p.id}/confirm`, {}).subscribe({
          next: () => {
            this.msg.success('Payment confirmed and subscription activated');
            this.loadPayments();
            this.loadSubscriptions();
          },
          error: () => this.msg.error('Failed to confirm payment')
        });
      }
    });
  }

  openReject(p: PaymentRequest): void {
    this.selectedPayment.set(p);
    this.rejectReason.set('');
    this.rejectModalVisible.set(true);
  }

  rejectPayment(): void {
    const p = this.selectedPayment();
    if (!p) return;
    this.saving.set(true);
    this.http.put(`${this.base}/admin/subscriptions/payments/${p.id}/reject`, { reason: this.rejectReason() }).subscribe({
      next: () => {
        this.msg.success('Payment rejected');
        this.rejectModalVisible.set(false);
        this.saving.set(false);
        this.loadPayments();
      },
      error: () => { this.msg.error('Failed to reject payment'); this.saving.set(false); }
    });
  }

  cancelSubscription(sub: UserSubscription): void {
    this.modal.confirm({
      nzTitle: 'Cancel Subscription',
      nzContent: `Cancel ${this.userName(sub)}'s ${this.planName(sub)} subscription?`,
      nzOkDanger: true,
      nzOkText: 'Cancel Subscription',
      nzOnOk: () => {
        this.http.delete(`${this.base}/admin/subscriptions/${sub.id}`).subscribe({
          next: () => {
            this.msg.success('Subscription cancelled');
            this.loadSubscriptions();
          },
          error: () => this.msg.error('Failed to cancel subscription')
        });
      }
    });
  }

  openAssign(): void {
    this.assignForm.reset({ billing_cycle: 'monthly', notes: '' });
    this.assignModalVisible.set(true);
  }

  assign(): void {
    if (this.assignForm.invalid) {
      Object.values(this.assignForm.controls).forEach(c => { c.markAsDirty(); c.updateValueAndValidity(); });
      return;
    }
    this.saving.set(true);
    this.http.post(`${this.base}/admin/subscriptions/assign`, this.assignForm.value).subscribe({
      next: () => {
        this.msg.success('Subscription assigned successfully');
        this.assignModalVisible.set(false);
        this.saving.set(false);
        this.loadSubscriptions();
      },
      error: () => { this.msg.error('Failed to assign subscription'); this.saving.set(false); }
    });
  }

  paymentStatusColor(status: string): string {
    return { pending: 'gold', confirmed: 'green', rejected: 'red' }[status] ?? 'default';
  }

  subscriptionStatusColor(status: string): string {
    return { active: 'green', expired: 'default', cancelled: 'red', pending: 'gold' }[status] ?? 'default';
  }

  userName(row: PaymentRequest | UserSubscription): string {
    return row.user_name || `${row.user?.first_name || ''} ${row.user?.last_name || ''}`.trim() || '-';
  }

  userEmail(row: PaymentRequest | UserSubscription): string {
    return row.user_email || row.user?.email || '';
  }

  planName(row: PaymentRequest | UserSubscription): string {
    return row.plan_name || row.plan?.name || '-';
  }

  amount(row: PaymentRequest | UserSubscription): number {
    return row.amount ?? ('amount_paid' in row ? row.amount_paid ?? 0 : 0);
  }

  reference(row: PaymentRequest): string {
    return row.reference || row.transaction_id || row.reference_number || '-';
  }

  planPrice(p: SubscriptionPlan): string {
    return `$${p.price ?? p.price_monthly ?? 0}/${p.billing_cycle || 'monthly'}`;
  }

  private unwrapArray<T>(res: unknown): T[] {
    const data = (res as Record<string, unknown>)?.['data'] ?? res;
    return Array.isArray(data) ? data as T[] : [];
  }
}
