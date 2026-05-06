export type SubscriptionStatus = 'active' | 'inactive' | 'expired' | 'pending';
export type PaymentStatus = 'pending' | 'confirmed' | 'rejected';

export interface SubscriptionPlan {
  id: number;
  name: string;
  description?: string;
  price?: number;
  price_monthly?: number;
  price_yearly?: number;
  currency?: string;
  duration_days?: number;
  features?: string[] | string;
  max_vehicles?: number;
  max_users?: number;
  max_drivers?: number;
}

export interface Subscription {
  id: number;
  user_id: number;
  plan_id?: number;
  status: SubscriptionStatus;
  billing_cycle?: 'monthly' | 'yearly' | string;
  start_date?: string;
  end_date?: string;
  license_key?: string;
  license_expires_at?: string;
  next_billing_at?: string;
  amount_paid?: number;
  renewal_count?: number;
  is_test_mode?: boolean;
  plan?: SubscriptionPlan;
  user?: { id: number; first_name: string; last_name: string; email: string };
}

export interface Payment {
  id: number;
  user_id?: number;
  subscription_id?: number;
  plan_id?: number;
  amount: number;
  currency?: string;
  status: PaymentStatus;
  billing_cycle?: string;
  payment_method?: string;
  transaction_id?: string;
  payment_date?: string;
  receipt_url?: string;
  notes?: string;
  reference?: string;
  rejection_reason?: string;
  created_at?: string;
  user?: { id: number; first_name: string; last_name: string; email: string };
  plan?: { id: number; name: string };
}
