import { useState } from 'react'
import { Card, Row, Col, Typography, Statistic, Select, Space } from 'antd'
import { useQuery } from '@tanstack/react-query'
import { dashboardAPI, reportsAPI, adminAPI } from '../../api/endpoints'
import {
  AreaChart, Area, BarChart, Bar, XAxis, YAxis, CartesianGrid,
  Tooltip, ResponsiveContainer, PieChart, Pie, Cell, Legend
} from 'recharts'
import TimeRangeSelector, { TimeRange } from '../../components/common/TimeRangeSelector'
import { toUTCString, nowTz } from '../../utils/time'
import { useAuthStore, useUserTimezone } from '../../store/authStore'

const { Title, Text } = Typography
const COLORS = ['#667eea', '#52c41a', '#faad14', '#ff4d4f', '#13c2c2', '#722ed1']

export default function AnalyticsPage() {
  const { user } = useAuthStore()
  const isAdmin = user?.is_admin
  const userTz = useUserTimezone()

  const [dateRange, setDateRange] = useState<TimeRange>(() => ({
    date_from: toUTCString(nowTz(userTz).startOf('day'), userTz),
    date_to: toUTCString(nowTz(userTz).endOf('day'), userTz),
  }))
  const [filterUserID, setFilterUserID] = useState<string>('')

  // Load users list for admin filter dropdown
  const { data: usersRes } = useQuery({
    queryKey: ['admin-users-list'],
    queryFn: () => adminAPI.listUsers({ page_size: 200 }),
    enabled: isAdmin,
  })
  const usersList: any[] = (usersRes?.data?.data || []).filter((u: any) => !u.is_admin)

  const { data: analyticsRes } = useQuery({
    queryKey: ['analytics', dateRange, filterUserID],
    queryFn: () => dashboardAPI.getAnalytics(
      undefined,
      dateRange.date_from,
      dateRange.date_to,
      filterUserID || undefined
    ),
  })

  const { data: utilizationRes } = useQuery({
    queryKey: ['vehicle-utilization', filterUserID],
    queryFn: () => reportsAPI.vehicleUtilization(filterUserID || undefined),
  })

  const analytics = analyticsRes?.data || {}
  const dailyStats = analytics.daily_stats || []
  const alertBreakdown = analytics.alert_breakdown || []
  const utilization = utilizationRes?.data || []

  const totalDistance = dailyStats.reduce((a: number, d: any) => a + (d.distance_km || 0), 0)
  const totalTrips = dailyStats.reduce((a: number, d: any) => a + (d.trips || 0), 0)
  const totalAlerts = alertBreakdown.reduce((a: number, x: any) => a + (x.count || 0), 0)

  const selectedUserLabel = filterUserID
    ? (() => { const u = usersList.find((u: any) => String(u.id) === filterUserID); return u ? `${u.first_name} ${u.last_name}` : `User #${filterUserID}` })()
    : 'All Users'

  return (
    <div>
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: 24, flexWrap: 'wrap', gap: 12 }}>
        <div>
          <Title level={3} style={{ margin: 0 }}>Analytics</Title>
          <Text type="secondary">Fleet performance and operational insights</Text>
        </div>
        <Space wrap>
          {isAdmin && (
            <Select
              style={{ width: 220 }}
              placeholder="Filter by user"
              allowClear
              value={filterUserID || undefined}
              onChange={(v) => setFilterUserID(v ?? '')}
              options={[
                { value: '', label: 'All Users (Fleet-wide)' },
                ...usersList.map((u: any) => ({
                  value: String(u.id),
                  label: `${u.first_name} ${u.last_name} (${u.email})`,
                })),
              ]}
            />
          )}
          <TimeRangeSelector onChange={setDateRange} defaultPreset="today" />
        </Space>
      </div>

      {isAdmin && (
        <div style={{ marginBottom: 16 }}>
          <Text type="secondary" style={{ fontSize: 12 }}>
            Viewing: <Text strong style={{ fontSize: 12 }}>{selectedUserLabel}</Text>
            {!filterUserID && ' — combined data across all fleet users'}
          </Text>
        </div>
      )}

      {/* Summary */}
      <Row gutter={[16, 16]} style={{ marginBottom: 24 }}>
        <Col xs={12} sm={6}>
          <Card style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)', textAlign: 'center' }}>
            <Statistic title="Total Trips" value={totalTrips} />
          </Card>
        </Col>
        <Col xs={12} sm={6}>
          <Card style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)', textAlign: 'center' }}>
            <Statistic title="Distance" value={totalDistance.toFixed(0)} suffix="km" />
          </Card>
        </Col>
        <Col xs={12} sm={6}>
          <Card style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)', textAlign: 'center' }}>
            <Statistic
              title="Avg/Day"
              value={dailyStats.length ? (totalDistance / dailyStats.length).toFixed(1) : 0}
              suffix="km"
            />
          </Card>
        </Col>
        <Col xs={12} sm={6}>
          <Card style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)', textAlign: 'center' }}>
            <Statistic title="Total Alerts" value={totalAlerts} />
          </Card>
        </Col>
      </Row>

      <Row gutter={[16, 16]} style={{ marginBottom: 24 }}>
        <Col xs={24} lg={16}>
          <Card title="Daily Distance (km)" style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}>
            <ResponsiveContainer width="100%" height={280}>
              <AreaChart data={dailyStats}>
                <defs>
                  <linearGradient id="colorDist2" x1="0" y1="0" x2="0" y2="1">
                    <stop offset="5%" stopColor="#667eea" stopOpacity={0.3} />
                    <stop offset="95%" stopColor="#667eea" stopOpacity={0} />
                  </linearGradient>
                </defs>
                <CartesianGrid strokeDasharray="3 3" stroke="#f0f0f0" />
                <XAxis dataKey="date" tick={{ fontSize: 11 }} />
                <YAxis tick={{ fontSize: 11 }} />
                <Tooltip formatter={(v: any) => [`${Number(v).toFixed(1)} km`, 'Distance']} />
                <Area type="monotone" dataKey="distance_km" stroke="#667eea" strokeWidth={2} fill="url(#colorDist2)" />
              </AreaChart>
            </ResponsiveContainer>
          </Card>
        </Col>

        <Col xs={24} lg={8}>
          <Card title="Alert Types" style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}>
            <ResponsiveContainer width="100%" height={280}>
              <PieChart>
                <Pie data={alertBreakdown} dataKey="count" nameKey="alert_type" cx="50%" cy="50%" outerRadius={80}>
                  {alertBreakdown.map((_: any, idx: number) => (
                    <Cell key={idx} fill={COLORS[idx % COLORS.length]} />
                  ))}
                </Pie>
                <Tooltip />
                <Legend formatter={(v: string) => v.replace(/_/g, ' ')} />
              </PieChart>
            </ResponsiveContainer>
          </Card>
        </Col>
      </Row>

      <Card
        title={`Vehicle Utilization (Last 30 Days)${isAdmin && !filterUserID ? ' — All Users' : ''}`}
        style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}
      >
        <ResponsiveContainer width="100%" height={300}>
          <BarChart data={utilization.slice(0, 15)} margin={{ bottom: 60 }}>
            <CartesianGrid strokeDasharray="3 3" stroke="#f0f0f0" />
            <XAxis
              dataKey={isAdmin && !filterUserID ? 'owner_name' : 'vehicle_name'}
              tick={{ fontSize: 10 }}
              angle={-35}
              textAnchor="end"
              interval={0}
            />
            <YAxis tick={{ fontSize: 11 }} />
            <Tooltip
              content={({ active, payload }: any) => {
                if (!active || !payload?.length) return null
                const d = payload[0]?.payload
                return (
                  <div style={{ background: '#fff', border: '1px solid #f0f0f0', borderRadius: 8, padding: '8px 12px' }}>
                    {isAdmin && d.owner_name && (
                      <div style={{ fontSize: 11, color: '#888', marginBottom: 4 }}>{d.owner_name}</div>
                    )}
                    <div style={{ fontSize: 13, fontWeight: 600, marginBottom: 4 }}>{d.vehicle_name}</div>
                    <div style={{ fontSize: 12 }}>Distance: {Number(d.total_distance_km).toFixed(1)} km</div>
                    <div style={{ fontSize: 12 }}>Trips: {d.total_trips}</div>
                    <div style={{ fontSize: 12 }}>Utilization: {Number(d.utilization_pct).toFixed(1)}%</div>
                  </div>
                )
              }}
            />
            <Bar dataKey="total_distance_km" fill="#667eea" name="Distance (km)" radius={[4, 4, 0, 0]} />
            <Bar dataKey="total_trips" fill="#52c41a" name="Trips" radius={[4, 4, 0, 0]} />
          </BarChart>
        </ResponsiveContainer>
      </Card>
    </div>
  )
}
