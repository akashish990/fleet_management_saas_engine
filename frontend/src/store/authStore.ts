import { create } from 'zustand'
import { persist } from 'zustand/middleware'

interface User {
  id: number
  uuid: string
  email: string
  first_name: string
  last_name: string
  phone: string
  avatar_url: string
  is_admin: boolean
  role_id: number | null
  role?: { name: string; display_name: string }
  country?: string
  timezone?: string
}


interface AuthState {
  user: User | null
  token: string | null
  refreshToken: string | null
  isAuthenticated: boolean
  setAuth: (user: User, token: string, refreshToken: string) => void
  updateUser: (user: Partial<User>) => void
  logout: () => void
}

export const useAuthStore = create<AuthState>()(
  persist(
    (set) => ({
      user: null,
      token: null,
      refreshToken: null,
      isAuthenticated: false,

      setAuth: (user, token, refreshToken) => {
        localStorage.setItem('fleet_token', token)
        localStorage.setItem('fleet_refresh_token', refreshToken)
        set({ user, token, refreshToken, isAuthenticated: true })
      },

      updateUser: (userData) =>
        set((state) => ({
          user: state.user ? { ...state.user, ...userData } : null,
        })),

      logout: () => {
        localStorage.removeItem('fleet_token')
        localStorage.removeItem('fleet_refresh_token')
        set({ user: null, token: null, refreshToken: null, isAuthenticated: false })
      },
    }),
    {
      name: 'fleet_auth',
      partialize: (state) => ({
        user: state.user,
        token: state.token,
        refreshToken: state.refreshToken,
        isAuthenticated: state.isAuthenticated,
      }),
    }
  )
)

export const useUserTimezone = (): string =>
  useAuthStore(s => s.user?.timezone || 'UTC')
