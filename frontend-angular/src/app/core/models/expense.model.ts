export interface ExpenseCategory {
  id: number;
  name: string;
  icon?: string;
  color?: string;
}

export interface ExpenseDocument {
  id: number;
  expense_id: number;
  file_name: string;
  file_path: string;
  file_size: number;
  uploaded_at: string;
}

export interface Expense {
  id: number;
  user_id?: number;
  vehicle_id?: number;
  driver_id?: number;
  vendor_id?: number;
  category_id?: number;
  title?: string;
  description?: string;
  amount: number;
  currency?: string;
  expense_date: string;
  expense_type?: string;
  location?: string;
  recipient_type?: string;
  invoice_number?: string;
  payment_method?: string;
  receipt_url?: string;
  notes?: string;
  is_approved?: boolean;
  vehicle?: { id: number; name: string; registration_number: string };
  driver?: { id: number; first_name: string; last_name: string };
  category?: ExpenseCategory;
  documents?: ExpenseDocument[];
  doc_count?: number;
  created_at?: string;
  updated_at?: string;
}

export interface ExpenseCreate {
  vehicle_id?: number;
  driver_id?: number;
  category_id?: number;
  title?: string;
  amount: number;
  currency?: string;
  expense_date: string;
  expense_type?: string;
  location?: string;
  recipient_type?: string;
  invoice_number?: string;
  notes?: string;
}

export interface ExpenseSummary {
  total: number;
  by_category: { category: string; total: number }[];
  by_vehicle: { vehicle: string; total: number }[];
}
