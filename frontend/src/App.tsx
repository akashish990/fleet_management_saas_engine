import { BrowserRouter, Routes, Route, Navigate } from 'react-router-dom'
import { ConfigProvider, theme } from 'antd'
import { useAuthStore } from './store/authStore'
import MainLayout from './components/layout/MainLayout'
import LoginPage from './pages/LoginPage'
import DashboardPage from './pages/dashboard/DashboardPage'
import LiveMapPage from './pages/dashboard/LiveMapPage'
import AnalyticsPage from './pages/analytics/AnalyticsPage'
import AIInsightsPage from './pages/analytics/AIInsightsPage'
import {
  DriverIntelligencePage,
  RiskAnomaliesPage,
  FuelEfficiencyPage,
  FleetUtilizationPage,
  SmartInsightsPage,
} from './pages/ai-intelligence/AIIntelligencePages'
import VehiclesPage from './pages/vehicles/VehiclesPage'
import VehicleDetailsPage from './pages/vehicles/VehicleDetailsPage'
import VehicleGroupsPage from './pages/vehicles/VehicleGroupsPage'
import TripsPage from './pages/trips/TripsPage'
import RouteReplayPage from './pages/trips/RouteReplayPage'
import DriversPage from './pages/drivers/DriversPage'
import DriverPerformancePage from './pages/drivers/DriverPerformancePage'
import AlertsPage from './pages/alerts/AlertsPage'
import GeofencePage from './pages/geofence/GeofencePage'
import ReportsPage from './pages/reports/ReportsPage'
import PerformanceScorecardPage from './pages/reports/PerformanceScorecardPage'
import MaintenancePage from './pages/maintenance/MaintenancePage'
import ExpensesPage from './pages/expenses/ExpensesPage'
import FuelPage from './pages/fuel/FuelPage'
import DocumentsPage from './pages/documents/DocumentsPage'
import VendorsPage from './pages/vendors/VendorsPage'
import SubscriptionPage from './pages/subscription/SubscriptionPage'
import SupportPage from './pages/support/SupportPage'
import UsersPage from './pages/admin/UsersPage'
import RolesPage from './pages/admin/RolesPage'
import DevicesPage from './pages/admin/DevicesPage'
import SubscriptionManagementPage from './pages/admin/SubscriptionManagementPage'
import ProfilePage from './pages/ProfilePage'

function PrivateRoute({ children }: { children: React.ReactNode }) {
  const { isAuthenticated } = useAuthStore()
  return isAuthenticated ? <>{children}</> : <Navigate to="/login" replace />
}

function AdminRoute({ children }: { children: React.ReactNode }) {
  const { user, isAuthenticated } = useAuthStore()
  if (!isAuthenticated) return <Navigate to="/login" replace />
  if (!user?.is_admin) return <Navigate to="/" replace />
  return <>{children}</>
}

const fleetTheme = {
  token: {
    colorPrimary: '#4F46E5',
    colorSuccess: '#10B981',
    colorWarning: '#F59E0B',
    colorError: '#EF4444',
    colorInfo: '#0EA5E9',
    colorBgBase: '#FFFFFF',
    colorBgLayout: '#F1F5F9',
    colorTextBase: '#0F172A',
    borderRadius: 10,
    borderRadiusLG: 14,
    borderRadiusSM: 6,
    fontFamily: "'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif",
    fontSize: 13,
    fontSizeLG: 14,
    fontWeightStrong: 700,
    lineHeight: 1.6,
    colorBorder: '#E2E8F0',
    colorBorderSecondary: '#F1F5F9',
    boxShadow: '0 1px 3px rgba(15,23,42,0.06), 0 1px 2px rgba(15,23,42,0.04)',
    boxShadowSecondary: '0 4px 16px rgba(15,23,42,0.08), 0 2px 6px rgba(15,23,42,0.05)',
  },
  components: {
    Card: {
      headerFontSize: 14,
      headerFontSizeSM: 13,
    },
    Table: {
      borderRadius: 10,
    },
    Button: {
      fontWeight: 600,
      primaryShadow: '0 2px 8px rgba(79,70,229,0.35)',
    },
    Menu: {
      darkItemBg: 'transparent',
      darkItemSelectedBg: 'linear-gradient(135deg, #4F46E5, #7C3AED)',
    },
    Drawer: {
      colorBgElevated: '#FFFFFF',
    },
  },
  algorithm: theme.defaultAlgorithm,
}

export default function App() {
  return (
    <ConfigProvider theme={fleetTheme}>
      <BrowserRouter>
        <Routes>
          <Route path="/login" element={<LoginPage />} />
          <Route
            path="/"
            element={
              <PrivateRoute>
                <MainLayout />
              </PrivateRoute>
            }
          >
            <Route index element={<Navigate to="/dashboard" replace />} />
            <Route path="dashboard" element={<DashboardPage />} />
            <Route path="live-map" element={<LiveMapPage />} />
            <Route path="analytics" element={<AnalyticsPage />} />
            <Route path="ai-insights" element={<AIInsightsPage />} />
            <Route path="ai-intelligence/driver-intelligence" element={<DriverIntelligencePage />} />
            <Route path="ai-intelligence/risk-anomalies" element={<RiskAnomaliesPage />} />
            <Route path="ai-intelligence/fuel-efficiency" element={<FuelEfficiencyPage />} />
            <Route path="ai-intelligence/fleet-utilization" element={<FleetUtilizationPage />} />
            <Route path="ai-intelligence/smart-insights" element={<SmartInsightsPage />} />
            <Route path="vehicles" element={<VehiclesPage />} />
            <Route path="vehicles/:id/details" element={<VehicleDetailsPage />} />
            <Route path="vehicle-groups" element={<VehicleGroupsPage />} />
            <Route path="trips" element={<TripsPage />} />
            <Route path="trips/replay" element={<RouteReplayPage />} />
            <Route path="drivers" element={<DriversPage />} />
            <Route path="drivers/performance" element={<DriverPerformancePage />} />
            <Route path="alerts" element={<AlertsPage />} />
            <Route path="geofence" element={<GeofencePage />} />
            <Route path="fuel" element={<FuelPage />} />
            <Route path="maintenance" element={<MaintenancePage />} />
            <Route path="expenses" element={<ExpensesPage />} />
            <Route path="documents" element={<DocumentsPage />} />
            <Route path="vendors" element={<VendorsPage />} />
            <Route path="reports" element={<ReportsPage />} />
            <Route path="scorecard" element={<PerformanceScorecardPage />} />
            <Route path="subscription" element={<SubscriptionPage />} />
            <Route path="support" element={<SupportPage />} />
            <Route path="profile" element={<ProfilePage />} />

            <Route path="admin/users" element={<AdminRoute><UsersPage /></AdminRoute>} />
            <Route path="admin/roles" element={<AdminRoute><RolesPage /></AdminRoute>} />
            <Route path="admin/devices" element={<AdminRoute><DevicesPage /></AdminRoute>} />
            <Route path="admin/subscriptions" element={<AdminRoute><SubscriptionManagementPage /></AdminRoute>} />
          </Route>

          <Route path="*" element={<Navigate to="/dashboard" replace />} />
        </Routes>
      </BrowserRouter>
    </ConfigProvider>
  )
}
