export interface Role {
  name: string;
  display_name: string;
  permissions?: Record<string, boolean>;
}

export interface User {
  id: number;
  uuid: string;
  email: string;
  first_name: string;
  last_name: string;
  phone: string;
  avatar_url: string;
  is_admin: boolean;
  role_id: number | null;
  role?: Role;
  permissions?: Record<string, boolean>;
  country?: string;
  timezone?: string;
  language?: string;
  created_at?: string;
  updated_at?: string;
  is_active?: boolean;
}

export interface UserCreate {
  email: string;
  first_name: string;
  last_name: string;
  phone?: string;
  password: string;
  role_id?: number | null;
  is_admin?: boolean;
}

export interface UserUpdate {
  first_name?: string;
  last_name?: string;
  phone?: string;
  avatar_url?: string;
  role_id?: number | null;
}

export interface ChangePasswordRequest {
  current_password: string;
  new_password: string;
}

export interface AuthResponse {
  token: string;
  refresh_token: string;
  expires_in?: number;
  user: User;
}

export interface LoginRequest {
  email: string;
  password: string;
}
