import { AfterViewInit, Component, ChangeDetectionStrategy, inject, signal, OnDestroy, OnInit, TemplateRef, ViewChild } from '@angular/core';
import { CommonModule } from '@angular/common';
import { HttpClient } from '@angular/common/http';
import { FormBuilder, ReactiveFormsModule, Validators } from '@angular/forms';
import { FormsModule } from '@angular/forms';
import { NzCardModule } from 'ng-zorro-antd/card';
import { NzGridModule } from 'ng-zorro-antd/grid';
import { NzButtonModule } from 'ng-zorro-antd/button';
import { NzIconModule } from 'ng-zorro-antd/icon';
import { NzTagModule } from 'ng-zorro-antd/tag';
import { NzTableModule } from 'ng-zorro-antd/table';
import { NzDescriptionsModule } from 'ng-zorro-antd/descriptions';
import { NzMessageService } from 'ng-zorro-antd/message';
import { NzDividerModule } from 'ng-zorro-antd/divider';
import { NzModalModule } from 'ng-zorro-antd/modal';
import { NzFormModule } from 'ng-zorro-antd/form';
import { NzInputModule } from 'ng-zorro-antd/input';
import { NzSelectModule } from 'ng-zorro-antd/select';
import { NzDatePickerModule } from 'ng-zorro-antd/date-picker';
import { NzAlertModule } from 'ng-zorro-antd/alert';
import { NzStepsModule } from 'ng-zorro-antd/steps';
import { NzSpinModule } from 'ng-zorro-antd/spin';
import { environment } from '@env/environment';
import { Subscription, SubscriptionPlan, Payment } from '@core/models/subscription.model';
import { PageHeaderService } from '../../layout/page-header/page-header.service';

const BANK = {
  company: 'FleetIQ Technologies LLC',
  bank: 'Bank Muscat',
  account: 'FleetIQ Technologies LLC',
  number: '0123456789',
  iban: 'OM810123456789012345678',
  swift: 'BMUSOMRX',
  branch: 'Muscat Main Branch',
  prefix: 'FIQ',
};

@Component({
  selector: 'app-subscription',
  standalone: true,
  changeDetection: ChangeDetectionStrategy.OnPush,
  imports: [
    CommonModule, ReactiveFormsModule, FormsModule, NzCardModule, NzGridModule,
    NzButtonModule, NzIconModule, NzTagModule, NzTableModule, NzDescriptionsModule,
    NzDividerModule, NzModalModule, NzFormModule, NzInputModule, NzSelectModule,
    NzDatePickerModule, NzAlertModule, NzStepsModule, NzSpinModule
  ],
  templateUrl: './subscription.component.html',
  styleUrls: ['./subscription.component.scss']
})
export class SubscriptionComponent implements OnInit, AfterViewInit, OnDestroy {
  private readonly http = inject(HttpClient);
  private readonly message = inject(NzMessageService);
  private readonly fb = inject(FormBuilder);
  private readonly pageHeader = inject(PageHeaderService);
  private readonly base = `${environment.apiUrl}/subscriptions`;

  @ViewChild('pageHeaderActions') private pageHeaderActions?: TemplateRef<unknown>;

  plans = signal<SubscriptionPlan[]>([]);
  current = signal<Subscription | null>(null);
  payments = signal<Payment[]>([]);
  loading = signal(true);
  requesting = signal(false);
  modalOpen = signal(false);
  selectedPlan = signal<SubscriptionPlan | null>(null);
  billingCycle = signal<'monthly' | 'yearly'>('monthly');
  bank = BANK;

  ngAfterViewInit(): void { this.pageHeader.setActions(this.pageHeaderActions ?? null); }
  ngOnDestroy(): void { this.pageHeader.clearActions(this.pageHeaderActions); }

  paymentForm = this.fb.group({
    billing_cycle: ['monthly', Validators.required],
    transaction_id: ['', Validators.required],
    payment_method: ['bank_transfer', Validators.required],
    payment_date: [null],
    receipt_url: [''],
    notes: [''],
  });

  ngOnInit(): void {
    this.load();
  }

  load(): void {
    this.loading.set(true);
    this.http.get<unknown>(`${this.base}/plans`).subscribe({ next: r => this.plans.set(this.unwrapArray<SubscriptionPlan>(r)) });
    this.http.get<unknown>(`${this.base}/current`).subscribe({
      next: r => { this.current.set(this.unwrapOne<Subscription>(r)); this.loading.set(false); },
      error: () => { this.current.set(null); this.loading.set(false); }
    });
    this.http.get<unknown>(`${this.base}/payments`).subscribe({ next: r => this.payments.set(this.unwrapArray<Payment>(r)) });
  }

  openPayment(plan: SubscriptionPlan): void {
    this.selectedPlan.set(plan);
    this.paymentForm.reset({
      billing_cycle: this.billingCycle(),
      transaction_id: '',
      payment_method: 'bank_transfer',
      payment_date: null,
      receipt_url: '',
      notes: '',
    });
    this.modalOpen.set(true);
  }

  submitPayment(): void {
    const plan = this.selectedPlan();
    if (!plan) return;
    if (this.paymentForm.invalid) { this.paymentForm.markAllAsTouched(); return; }
    this.requesting.set(true);
    const values = this.paymentForm.value;
    this.http.post(`${this.base}/request-payment`, {
      plan_id: plan.id,
      billing_cycle: values.billing_cycle,
      transaction_id: values.transaction_id,
      payment_method: values.payment_method,
      payment_date: values.payment_date ? this.fmt(values.payment_date as Date) : undefined,
      receipt_url: values.receipt_url,
      notes: values.notes,
    }).subscribe({
      next: () => {
        this.message.success('Payment request submitted. Admin will verify and activate it.');
        this.modalOpen.set(false);
        this.requesting.set(false);
        this.load();
      },
      error: err => { this.message.error(err?.error?.error || err?.error?.message || 'Failed to submit payment request'); this.requesting.set(false); }
    });
  }

  price(plan: SubscriptionPlan): number {
    return Number(this.billingCycle() === 'yearly'
      ? (plan.price_yearly ?? plan.price ?? 0)
      : (plan.price_monthly ?? plan.price ?? 0));
  }

  features(plan: SubscriptionPlan): string[] {
    if (Array.isArray(plan.features)) return plan.features;
    if (typeof plan.features === 'string') {
      try { return JSON.parse(plan.features) as string[]; } catch { return plan.features.split(',').map(f => f.trim()).filter(Boolean); }
    }
    return [];
  }

  pendingPayment(plan?: SubscriptionPlan): Payment | undefined {
    return this.payments().find(p => p.status === 'pending' && (!plan || p.plan_id === plan.id));
  }

  currentStep(): number {
    if (this.current()) return 3;
    if (this.payments().some(p => p.status === 'pending')) return 2;
    if (this.payments().some(p => p.status === 'confirmed')) return 3;
    return 0;
  }

  paymentReference(): string {
    const plan = this.selectedPlan();
    const code = (plan?.name || 'PLAN').toUpperCase().slice(0, 3);
    return `${BANK.prefix}-${code}-${Date.now().toString().slice(-6)}`;
  }

  copy(text: string): void {
    navigator.clipboard?.writeText(text);
    this.message.success('Copied');
  }

  statusColor(s?: string): string {
    return { active: 'green', inactive: 'default', expired: 'red', pending: 'gold' }[s || ''] || 'default';
  }

  paymentStatusColor(s?: string): string {
    return { confirmed: 'green', rejected: 'red', pending: 'gold' }[s || ''] || 'default';
  }

  private unwrapArray<T>(res: unknown): T[] {
    const data = (res as Record<string, unknown>)?.['data'] ?? res;
    return Array.isArray(data) ? data as T[] : [];
  }

  private unwrapOne<T>(res: unknown): T | null {
    return ((res as Record<string, unknown>)?.['data'] ?? res) as T | null;
  }

  private fmt(d: Date): string {
    return d.toISOString().split('T')[0];
  }
}
