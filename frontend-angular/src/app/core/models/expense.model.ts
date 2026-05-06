export interface ExpenseCategory {
  id: number;
  name: string;
  description?: string;
}

export interface Expense {
  id: number;
  vehicle_id?: number;
  driver_id?: number;
  category_id?: number;
  amount: number;
  currency?: string;
  description: string;
  date: string;
  receipt_url?: string;
  notes?: string;
  vehicle?: { id: number; name: string; plate_number: string };
  driver?: { id: number; first_name: string; last_name: string };
  category?: ExpenseCategory;
  created_at?: string;
}

export interface ExpenseCreate {
  vehicle_id?: number;
  driver_id?: number;
  category_id?: number;
  amount: number;
  description: string;
  date: string;
  receipt_url?: string;
  notes?: string;
}

export interface ExpenseSummary {
  total: number;
  by_category: { category: string; total: number }[];
  by_vehicle: { vehicle: string; total: number }[];
}
