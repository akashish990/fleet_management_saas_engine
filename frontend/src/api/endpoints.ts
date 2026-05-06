import client from './client'

// Auth
export const authAPI = {
  login: (data: { email: string; password: string }) =>
    client.post('/auth/login', data).then((r: any) => r.data),
  me: () => client.get('/auth/me').then((r: any) => r.data),
  updateProfile: (data: any) => client.put('/auth/profile', data).then((r: any) => r.data),
  changePassword: (data: any) => client.put('/auth/password', data).then((r: any) => r.data),
  refreshToken: (refresh_token: string) =>
    client.post('/auth/refresh', { refresh_token }).then((r: any) => r.data),
}

// Dashboard
export const dashboardAPI = {
  getStats: () => client.get('/dashboard/stats').then((r: any) => r.data),
  getFleetStatus: () => client.get('/dashboard/fleet-status').then((r: any) => r.data),
  getAnalytics: (period?: string, date_from?: string, date_to?: string, filter_user_id?: string) =>
    client.get('/dashboard/analytics', { params: { period, date_from, date_to, filter_user_id } }).then((r: any) => r.data),
}

// Vehicles
export const vehiclesAPI = {
  list: (params?: any) => client.get('/vehicles', { params }).then((r: any) => r.data),
  get: (id: number) => client.get(`/vehicles/${id}`).then((r: any) => r.data),
  create: (data: any) => client.post('/vehicles', data).then((r: any) => r.data),
  update: (id: number, data: any) => client.put(`/vehicles/${id}`, data).then((r: any) => r.data),
  delete: (id: number) => client.delete(`/vehicles/${id}`).then((r: any) => r.data),
  getStats: (id: number, params?: any) =>
    client.get(`/vehicles/${id}/stats`, { params }).then((r: any) => r.data),
  getHistory: (id: number, params?: any) =>
    client.get(`/vehicles/${id}/history`, { params }).then((r: any) => r.data),
  assignDevice: (id: number, deviceID: number | null) =>
    client.put(`/vehicles/${id}/device`, { device_id: deviceID }).then((r: any) => r.data),
  getDriverInfo: (id: number) =>
    client.get(`/vehicles/${id}/driver-info`).then((r: any) => r.data),
}

// Vehicle Groups
export const vehicleGroupsAPI = {
  list: (params?: any) => client.get('/vehicle-groups', { params }).then((r: any) => r.data),
  get: (id: number) => client.get(`/vehicle-groups/${id}`).then((r: any) => r.data),
  create: (data: any) => client.post('/vehicle-groups', data).then((r: any) => r.data),
  update: (id: number, data: any) => client.put(`/vehicle-groups/${id}`, data).then((r: any) => r.data),
  delete: (id: number) => client.delete(`/vehicle-groups/${id}`).then((r: any) => r.data),
}

// Telemetry
export const telemetryAPI = {
  getLatest: (vehicleId: number) =>
    client.get(`/telemetry/latest/${vehicleId}`).then((r: any) => r.data),
  getAllLatest: () => client.get('/telemetry/all-latest').then((r: any) => r.data),
}

// Drivers
export const driversAPI = {
  list: (params?: any) => client.get('/drivers', { params }).then((r: any) => r.data),
  get: (id: number) => client.get(`/drivers/${id}`).then((r: any) => r.data),
  create: (data: any) => client.post('/drivers', data).then((r: any) => r.data),
  update: (id: number, data: any) => client.put(`/drivers/${id}`, data).then((r: any) => r.data),
  delete: (id: number) => client.delete(`/drivers/${id}`).then((r: any) => r.data),
  assignVehicle: (id: number, vehicleID: number) =>
    client.post(`/drivers/${id}/assign-vehicle`, { vehicle_id: vehicleID }).then((r: any) => r.data),
  getPerformance: (id: number) =>
    client.get(`/drivers/${id}/performance`).then((r: any) => r.data),
  identify: (ibuttonId: string) =>
    client.post('/drivers/identify', { ibutton_id: ibuttonId }).then((r: any) => r.data),
}

// Trips
export const tripsAPI = {
  list: (params?: any) => client.get('/trips', { params }).then((r: any) => r.data),
  get: (id: number) => client.get(`/trips/${id}`).then((r: any) => r.data),
  create: (data: any) => client.post('/trips', data).then((r: any) => r.data),
  update: (id: number, data: any) => client.put(`/trips/${id}`, data).then((r: any) => r.data),
  delete: (id: number) => client.delete(`/trips/${id}`).then((r: any) => r.data),
  getRoute: (id: number) => client.get(`/trips/${id}/route`).then((r: any) => r.data),
  getSummary: (params?: any) => client.get('/trips/summary', { params }).then((r: any) => r.data),
}

// Alerts
export const alertsAPI = {
  listRules: () => client.get('/alerts/rules').then((r: any) => r.data),
  createRule: (data: any) => client.post('/alerts/rules', data).then((r: any) => r.data),
  updateRule: (id: number, data: any) =>
    client.put(`/alerts/rules/${id}`, data).then((r: any) => r.data),
  deleteRule: (id: number) => client.delete(`/alerts/rules/${id}`).then((r: any) => r.data),
  listNotifications: (params?: any) =>
    client.get('/alerts/notifications', { params }).then((r: any) => r.data),
  getUnreadCount: () => client.get('/alerts/unread-count').then((r: any) => r.data),
  markRead: (id: number) =>
    client.put(`/alerts/notifications/${id}/read`, {}).then((r: any) => r.data),
  markAllRead: () =>
    client.put('/alerts/notifications/read-all', {}).then((r: any) => r.data),
  acknowledge: (id: number) =>
    client.put(`/alerts/notifications/${id}/acknowledge`, {}).then((r: any) => r.data),
}

// Geofences
export const geofencesAPI = {
  list: (params?: any) => client.get('/geofences', { params }).then((r: any) => r.data),
  get: (id: number) => client.get(`/geofences/${id}`).then((r: any) => r.data),
  create: (data: any) => client.post('/geofences', data).then((r: any) => r.data),
  update: (id: number, data: any) =>
    client.put(`/geofences/${id}`, data).then((r: any) => r.data),
  delete: (id: number) => client.delete(`/geofences/${id}`).then((r: any) => r.data),
  assignVehicle: (id: number, data: any) =>
    client.post(`/geofences/${id}/assign-vehicle`, data).then((r: any) => r.data),
  unassignVehicle: (id: number, vehicleId: number) =>
    client.delete(`/geofences/${id}/vehicles/${vehicleId}`).then((r: any) => r.data),
  getEvents: (id: number) =>
    client.get(`/geofences/${id}/events`).then((r: any) => r.data),
  getAssigned: () => client.get('/geofences/assigned').then((r: any) => r.data),
}

// Maintenance
export const maintenanceAPI = {
  listRecords: (params?: any) =>
    client.get('/maintenance/records', { params }).then((r: any) => r.data),
  createRecord: (data: any) =>
    client.post('/maintenance/records', data).then((r: any) => r.data),
  updateRecord: (id: number, data: any) =>
    client.put(`/maintenance/records/${id}`, data).then((r: any) => r.data),
  deleteRecord: (id: number) =>
    client.delete(`/maintenance/records/${id}`).then((r: any) => r.data),
  listSchedules: (params?: any) =>
    client.get('/maintenance/schedules', { params }).then((r: any) => r.data),
  createSchedule: (data: any) =>
    client.post('/maintenance/schedules', data).then((r: any) => r.data),
  getUpcoming: () => client.get('/maintenance/upcoming').then((r: any) => r.data),
  listTypes: () => client.get('/maintenance/types').then((r: any) => r.data),
}

// Expenses
export const expensesAPI = {
  list: (params?: any) => client.get('/expenses', { params }).then((r: any) => r.data),
  create: (data: any) => client.post('/expenses', data).then((r: any) => r.data),
  update: (id: number, data: any) =>
    client.put(`/expenses/${id}`, data).then((r: any) => r.data),
  delete: (id: number) => client.delete(`/expenses/${id}`).then((r: any) => r.data),
  getCategories: () => client.get('/expenses/categories').then((r: any) => r.data),
  getSummary: () => client.get('/expenses/summary').then((r: any) => r.data),
  getDocuments: (id: number) =>
    client.get(`/expenses/${id}/documents`).then((r: any) => r.data),
  uploadDocument: (id: number, file: File) => {
    const fd = new FormData()
    fd.append('file', file)
    return client.post(`/expenses/${id}/documents`, fd, {
      headers: { 'Content-Type': 'multipart/form-data' },
    }).then((r: any) => r.data)
  },
  deleteDocument: (docId: number) =>
    client.delete(`/expenses/documents/${docId}`).then((r: any) => r.data),
}

// Documents
export const documentsAPI = {
  list: (params?: any) => client.get('/documents', { params }).then((r: any) => r.data),
  create: (data: any) => client.post('/documents', data).then((r: any) => r.data),
  delete: (id: number) => client.delete(`/documents/${id}`).then((r: any) => r.data),
  getExpiring: () => client.get('/documents/expiring').then((r: any) => r.data),
}

// Vendors
export const vendorsAPI = {
  list: (params?: any) => client.get('/vendors', { params }).then((r: any) => r.data),
  create: (data: any) => client.post('/vendors', data).then((r: any) => r.data),
  update: (id: number, data: any) =>
    client.put(`/vendors/${id}`, data).then((r: any) => r.data),
  delete: (id: number) => client.delete(`/vendors/${id}`).then((r: any) => r.data),
}

// Reports
export const reportsAPI = {
  trips: (params?: any) => client.get('/reports/trips', { params }).then((r: any) => r.data),
  expenses: (params?: any) =>
    client.get('/reports/expenses', { params }).then((r: any) => r.data),
  maintenance: () => client.get('/reports/maintenance').then((r: any) => r.data),
  driverPerformance: () =>
    client.get('/reports/driver-performance').then((r: any) => r.data),
  vehicleUtilization: (filter_user_id?: string) =>
    client.get('/reports/vehicle-utilization', { params: { filter_user_id } }).then((r: any) => r.data),
  listSaved: () => client.get('/reports/saved').then((r: any) => r.data),
  save: (data: any) => client.post('/reports/saved', data).then((r: any) => r.data),
  deleteSaved: (id: number) =>
    client.delete(`/reports/saved/${id}`).then((r: any) => r.data),
  // Advanced reports
  getHistory: () => client.get('/reports/history').then((r: any) => r.data),
  recordHistory: (data: any) => client.post('/reports/history', data).then((r: any) => r.data),
  vehicleSummary: (params?: any) => client.get('/reports/vehicle-summary', { params }).then((r: any) => r.data),
  vehicleMovement: (params?: any) => client.get('/reports/vehicle-movement', { params }).then((r: any) => r.data),
  vehicleMovementSummary: (params?: any) => client.get('/reports/vehicle-movement-summary', { params }).then((r: any) => r.data),
  ignitionInstances: (params?: any) => client.get('/reports/ignition-instances', { params }).then((r: any) => r.data),
  idling: (params?: any) => client.get('/reports/idling', { params }).then((r: any) => r.data),
  idlingInstances: (params?: any) => client.get('/reports/idling-instances', { params }).then((r: any) => r.data),
  idlingOnTrips: (params?: any) => client.get('/reports/idling-on-trips', { params }).then((r: any) => r.data),
  stoppageInstances: (params?: any) => client.get('/reports/stoppage-instances', { params }).then((r: any) => r.data),
  alertLog: (params?: any) => client.get('/reports/alert-log', { params }).then((r: any) => r.data),
  documentDetail: (params?: any) => client.get('/reports/document-detail', { params }).then((r: any) => r.data),
  driverActivity: (params?: any) => client.get('/reports/driver-activity', { params }).then((r: any) => r.data),
  currentStatus: (params?: any) => client.get('/reports/current-status', { params }).then((r: any) => r.data),
  dailyDistance: (params?: any) => client.get('/reports/daily-distance', { params }).then((r: any) => r.data),
  movementByGeofence: (params?: any) => client.get('/reports/movement-by-geofence', { params }).then((r: any) => r.data),
  geofenceTripCount: (params?: any) => client.get('/reports/geofence-trip-count', { params }).then((r: any) => r.data),
  maintenanceCompleted: (params?: any) => client.get('/reports/maintenance-completed', { params }).then((r: any) => r.data),
  tripPerformance: (params?: any) => client.get('/reports/trip-performance', { params }).then((r: any) => r.data),
  completedTrips: (params?: any) => client.get('/reports/completed-trips', { params }).then((r: any) => r.data),
  ongoingTrips: (params?: any) => client.get('/reports/ongoing-trips', { params }).then((r: any) => r.data),
  driverScorecard: (params?: any) => client.get('/reports/driver-scorecard', { params }).then((r: any) => r.data),
  expenseReport: (params?: any) => client.get('/reports/expense-report', { params }).then((r: any) => r.data),
  immobilizationLog: (params?: any) => client.get('/reports/immobilization-log', { params }).then((r: any) => r.data),
  rotationInstances: (params?: any) => client.get('/reports/rotation-instances', { params }).then((r: any) => r.data),
  timeIntervalDistance: (params?: any) => client.get('/reports/time-interval-distance', { params }).then((r: any) => r.data),
  speedRangeDistance: (params?: any) => client.get('/reports/speed-range-distance', { params }).then((r: any) => r.data),
}

// Support
export const supportAPI = {
  listTickets: (params?: any) =>
    client.get('/support/tickets', { params }).then((r: any) => r.data),
  createTicket: (data: any) =>
    client.post('/support/tickets', data).then((r: any) => r.data),
  getTicket: (id: number) =>
    client.get(`/support/tickets/${id}`).then((r: any) => r.data),
  updateStatus: (id: number, status: string) =>
    client.put(`/support/tickets/${id}/status`, { status }).then((r: any) => r.data),
  addReply: (id: number, message: string) =>
    client.post(`/support/tickets/${id}/reply`, { message }).then((r: any) => r.data),
}

// Subscriptions — user
export const subscriptionsAPI = {
  listPlans:      () => client.get('/subscriptions/plans').then((r: any) => r.data),
  getCurrent:     () => client.get('/subscriptions/current').then((r: any) => r.data),
  getMyPayments:  () => client.get('/subscriptions/payments').then((r: any) => r.data),
  requestPayment: (data: any) => client.post('/subscriptions/request-payment', data).then((r: any) => r.data),
}

// Subscriptions — admin
export const subscriptionAdminAPI = {
  listPayments:   (status?: string) =>
    client.get('/admin/subscriptions/payments', { params: { status } }).then((r: any) => r.data),
  confirmPayment: (id: number, notes?: string) =>
    client.put(`/admin/subscriptions/payments/${id}/confirm`, { notes }).then((r: any) => r.data),
  rejectPayment:  (id: number, reason: string) =>
    client.put(`/admin/subscriptions/payments/${id}/reject`, { reason }).then((r: any) => r.data),
  directAssign:   (data: any) =>
    client.post('/admin/subscriptions/assign', data).then((r: any) => r.data),
  listSubscriptions: (status?: string) =>
    client.get('/admin/subscriptions', { params: { status } }).then((r: any) => r.data),
}

// AI
export const aiAPI = {
  getInsights: () => client.get('/ai/insights').then((r: any) => r.data),
  generateInsights: () =>
    client.post('/ai/insights/generate', {}).then((r: any) => r.data),
  dismissInsight: (id: number) =>
    client.put(`/ai/insights/${id}/dismiss`, {}).then((r: any) => r.data),
}

// AI Intelligence
export const aiIntelligenceAPI = {
  driverIntelligence: (params?: any) =>
    client.get('/ai/driver-intelligence', { params }).then((r: any) => r.data),
  riskAnomalies: (params?: any) =>
    client.get('/ai/risk-anomalies', { params }).then((r: any) => r.data),
  fuelEfficiency: (params?: any) =>
    client.get('/ai/fuel-efficiency', { params }).then((r: any) => r.data),
  fleetUtilization: (params?: any) =>
    client.get('/ai/fleet-utilization', { params }).then((r: any) => r.data),
  smartInsights: (params?: any) =>
    client.get('/ai/smart-insights', { params }).then((r: any) => r.data),
}

// File upload
export const uploadAPI = {
  upload: (type: 'document' | 'receipt' | 'avatar', file: File) => {
    const fd = new FormData()
    fd.append('file', file)
    return client.post(`/upload/${type}`, fd, {
      headers: { 'Content-Type': 'multipart/form-data' },
    }).then((r: any) => r.data)
  },
}

// Admin
export const adminAPI = {
  listUsers: (params?: any) =>
    client.get('/admin/users', { params }).then((r: any) => r.data),
  getUser: (id: number) => client.get(`/admin/users/${id}`).then((r: any) => r.data),
  createUser: (data: any) => client.post('/admin/users', data).then((r: any) => r.data),
  updateUser: (id: number, data: any) =>
    client.put(`/admin/users/${id}`, data).then((r: any) => r.data),
  deleteUser: (id: number) =>
    client.delete(`/admin/users/${id}`).then((r: any) => r.data),
  resetPassword: (id: number, newPassword: string) =>
    client.put(`/admin/users/${id}/reset-password`, { new_password: newPassword }).then((r: any) => r.data),
  toggleUserStatus: (id: number) =>
    client.put(`/admin/users/${id}/toggle-status`, {}).then((r: any) => r.data),
  listRoles: () => client.get('/admin/roles').then((r: any) => r.data),
  createRole: (data: any) => client.post('/admin/roles', data).then((r: any) => r.data),
  listDevices: () => client.get('/admin/devices').then((r: any) => r.data),
  createDevice: (data: any) =>
    client.post('/admin/devices', data).then((r: any) => r.data),
  updateDevice: (id: number, data: any) =>
    client.put(`/admin/devices/${id}`, data).then((r: any) => r.data),
  updateRole: (id: number, data: any) =>
    client.put(`/admin/roles/${id}`, data).then((r: any) => r.data),
}
