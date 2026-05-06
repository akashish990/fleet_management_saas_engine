export interface ApiResponse<T> {
  data: T;
  message?: string;
  success?: boolean;
}

export interface PaginatedResponse<T> {
  data: T[];
  total: number;
  page: number;
  per_page?: number;
  page_size?: number;
  total_pages?: number;
}

export interface ApiError {
  message: string;
  errors?: Record<string, string[]>;
  status?: number;
}

export interface DateRangeParams {
  date_from?: string;
  date_to?: string;
}

export interface PaginationParams {
  page?: number;
  per_page?: number;
  page_size?: number;
  search?: string;
  status?: string;
  type?: string;
  sort_by?: string;
  sort_order?: 'asc' | 'desc';
}
