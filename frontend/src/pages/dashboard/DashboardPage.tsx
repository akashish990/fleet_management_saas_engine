import { Row, Col, Card, Typography, Space, Table, Tag, Badge, Button } from 'antd'
import {
  CarOutlined, TeamOutlined, AlertOutlined,
  RiseOutlined, EnvironmentOutlined, ToolOutlined,
  ArrowUpOutlined, ArrowDownOutlined, ThunderboltOutlined,
} from '@ant-design/icons'
import { useQuery } from '@tanstack/react-query'
import { dashboardAPI, alertsAPI } from '../../api/endpoints'
import {
  AreaChart, Area, XAxis, YAxis, CartesianGrid, Tooltip,
  ResponsiveContainer, PieChart, Pie, Cell, Legend,
} from 'recharts'
import { useNavigate } from 'react-router-dom'
import dayjs from 'dayjs'

const { Title, Text } = Typography

const PIE_COLORS = ['#4F46E5', '#10B981', '#F59E0B', '#EF4444']

// ── Stat Card ─────────────────────────────────────────────────
type StatCardProps = {
  title: string
  value: any
  suffix?: string
  icon: React.ReactNode
  iconBg: string
  trend?: number
  trendLabel?: string
  accent?: string
}

function StatCard({ title, value, suffix, icon, iconBg, trend, trendLabel, accent = '#4F46E5' }: StatCardProps) {
  return (
    <Card
      style={{
        borderRadius: 16,
        border: '1px solid #E2E8F0',
        boxShadow: '0 1px 4px rgba(15,23,42,0.05)',
        overflow: 'hidden',
        position: 'relative',
      }}
      styles={{ body: { padding: '20px 22px' } }}
    >
      {/* Accent top bar */}
      <div style={{
        position: 'absolute', top: 0, left: 0, right: 0, height: 3,
        background: `linear-gradient(90deg, ${accent}, transparent)`,
        borderRadius: '16px 16px 0 0',
      }} />

      <div style={{ display: 'flex', alignItems: 'flex-start', justifyContent: 'space-between' }}>
        <div style={{ flex: 1 }}>
          <Text style={{ fontSize: 11, fontWeight: 600, color: '#94A3B8', textTransform: 'uppercase', letterSpacing: '0.07em' }}>
            {title}
          </Text>
          <div style={{
            fontSize: 30, fontWeight: 800, color: '#0F172A',
            lineHeight: 1.15, marginTop: 6, letterSpacing: '-0.04em',
          }}>
            {value ?? '—'}
            {suffix && <span style={{ fontSize: 16, fontWeight: 600, color: '#64748B', marginLeft: 4 }}>{suffix}</span>}
          </div>
          {trend !== undefined && (
            <div style={{ display: 'flex', alignItems: 'center', gap: 4, marginTop: 8 }}>
              <span style={{
                display: 'inline-flex', alignItems: 'center', gap: 3,
                padding: '2px 7px', borderRadius: 99,
                background: trend >= 0 ? '#D1FAE5' : '#FEE2E2',
                color: trend >= 0 ? '#065F46' : '#991B1B',
                fontSize: 11, fontWeight: 600,
              }}>
                {trend >= 0 ? <ArrowUpOutlined style={{ fontSize: 9 }} /> : <ArrowDownOutlined style={{ fontSize: 9 }} />}
                {Math.abs(trend)}%
              </span>
              <Text style={{ fontSize: 11, color: '#94A3B8' }}>{trendLabel || 'vs yesterday'}</Text>
            </div>
          )}
        </div>

        <div style={{
          width: 46, height: 46, borderRadius: 12,
          background: iconBg,
          display: 'flex', alignItems: 'center', justifyContent: 'center',
          flexShrink: 0, marginLeft: 12,
        }}>
          {icon}
        </div>
      </div>
    </Card>
  )
}

// ── Mini stat ─────────────────────────────────────────────────
function MiniStat({ label, value, suffix, icon, color }: any) {
  return (
    <Card
      styles={{ body: { padding: '18px 20px' } }}
      style={{ borderRadius: 14, border: '1px solid #E2E8F0', boxShadow: '0 1px 4px rgba(15,23,42,0.05)' }}
    >
      <div style={{ display: 'flex', alignItems: 'center', gap: 14 }}>
        <div style={{
          width: 40, height: 40, borderRadius: 10,
          background: `${color}18`,
          display: 'flex', alignItems: 'center', justifyContent: 'center',
          flexShrink: 0,
        }}>
          {icon}
        </div>
        <div>
          <div style={{ fontSize: 11, fontWeight: 600, color: '#94A3B8', textTransform: 'uppercase', letterSpacing: '0.06em', marginBottom: 2 }}>
            {label}
          </div>
          <div style={{ fontSize: 22, fontWeight: 800, color: '#0F172A', letterSpacing: '-0.03em', lineHeight: 1 }}>
            {value ?? '—'}{suffix && <span style={{ fontSize: 13, color: '#64748B', marginLeft: 3 }}>{suffix}</span>}
          </div>
        </div>
      </div>
    </Card>
  )
}

// ── Custom Tooltip ─────────────────────────────────────────────
function ChartTooltip({ active, payload, label }: any) {
  if (!active || !payload?.length) return null
  return (
    <div style={{
      background: '#0F172A', borderRadius: 10, padding: '8px 14px',
      boxShadow: '0 8px 24px rgba(0,0,0,0.25)', border: 'none',
    }}>
      <div style={{ fontSize: 11, color: 'rgba(255,255,255,0.5)', marginBottom: 4 }}>{label}</div>
      <div style={{ fontSize: 15, fontWeight: 700, color: 'white' }}>
        {Number(payload[0].value).toFixed(1)} km
      </div>
    </div>
  )
}

// ── Main Page ──────────────────────────────────────────────────
export default function DashboardPage() {
  const navigate = useNavigate()

  const { data: statsRes } = useQuery({
    queryKey: ['dashboard-stats'],
    queryFn: dashboardAPI.getStats,
    refetchInterval: 30000,
  })

  const { data: analyticsRes } = useQuery({
    queryKey: ['dashboard-analytics', '7d'],
    queryFn: () => dashboardAPI.getAnalytics('7d'),
  })

  const { data: alertsRes } = useQuery({
    queryKey: ['recent-alerts'],
    queryFn: () => alertsAPI.listNotifications({ page: 1, page_size: 5 }),
    refetchInterval: 30000,
  })

  const stats = statsRes?.data
  const analytics = analyticsRes?.data
  const alerts = alertsRes?.data?.data || []

  const vehicleStatusData = [
    { name: 'Running', value: Math.max(0, Number(stats?.vehicles_online || 0) - Number(stats?.vehicles_idle || 0)) },
    { name: 'Idle', value: Number(stats?.vehicles_idle || 0) },
    { name: 'Stopped', value: Number(stats?.vehicles_stopped || 0) },
  ].filter(d => d.value > 0)

  const alertColumns = [
    {
      title: 'Alert',
      dataIndex: 'title',
      key: 'title',
      render: (text: string, record: any) => (
        <Space>
          <div style={{
            width: 8, height: 8, borderRadius: '50%',
            background: record.severity === 'critical' ? '#EF4444' : record.severity === 'warning' ? '#F59E0B' : '#4F46E5',
            flexShrink: 0,
          }} />
          <Text style={{ fontSize: 13, fontWeight: 500 }}>{text}</Text>
        </Space>
      ),
    },
    {
      title: 'Type',
      dataIndex: 'alert_type',
      key: 'type',
      render: (t: string) => (
        <Tag style={{ fontSize: 10, borderRadius: 6, fontWeight: 600, background: '#EEF2FF', color: '#4F46E5', border: 'none' }}>
          {t.replace(/_/g, ' ').toUpperCase()}
        </Tag>
      ),
    },
    {
      title: 'Time',
      dataIndex: 'triggered_at',
      key: 'time',
      render: (t: string) => (
        <Text style={{ fontSize: 12, color: '#94A3B8' }}>{dayjs(t).fromNow()}</Text>
      ),
    },
    {
      title: '',
      key: 'status',
      render: (_: any, record: any) =>
        !record.is_read
          ? <Badge status="processing" text={<span style={{ fontSize: 11, color: '#4F46E5' }}>New</span>} />
          : null,
    },
  ]

  return (
    <div className="fade-in-up">
      {/* Header */}
      <div style={{ marginBottom: 28 }}>
        <Title level={3} style={{ margin: 0, fontWeight: 800, letterSpacing: '-0.03em', color: '#0F172A' }}>
          Dashboard
        </Title>
        <Text style={{ color: '#64748B', fontSize: 13 }}>Real-time overview of your fleet operations</Text>
      </div>

      {/* Primary Stats */}
      <Row gutter={[16, 16]} style={{ marginBottom: 16 }}>
        <Col xs={24} sm={12} xl={6}>
          <StatCard
            title="Total Vehicles"
            value={stats?.total_vehicles}
            icon={<CarOutlined style={{ fontSize: 20, color: '#4F46E5' }} />}
            iconBg="#EEF2FF"
            accent="#4F46E5"
            trend={5}
          />
        </Col>
        <Col xs={24} sm={12} xl={6}>
          <StatCard
            title="Online Now"
            value={stats?.vehicles_online}
            icon={<ThunderboltOutlined style={{ fontSize: 20, color: '#10B981' }} />}
            iconBg="#D1FAE5"
            accent="#10B981"
          />
        </Col>
        <Col xs={24} sm={12} xl={6}>
          <StatCard
            title="Active Drivers"
            value={stats?.active_drivers}
            icon={<TeamOutlined style={{ fontSize: 20, color: '#0EA5E9' }} />}
            iconBg="#E0F2FE"
            accent="#0EA5E9"
          />
        </Col>
        <Col xs={24} sm={12} xl={6}>
          <StatCard
            title="Unread Alerts"
            value={stats?.alerts_unread}
            icon={<AlertOutlined style={{ fontSize: 20, color: stats?.alerts_unread > 0 ? '#EF4444' : '#94A3B8' }} />}
            iconBg={stats?.alerts_unread > 0 ? '#FEE2E2' : '#F8FAFC'}
            accent={stats?.alerts_unread > 0 ? '#EF4444' : '#94A3B8'}
          />
        </Col>
      </Row>

      {/* Secondary Stats */}
      <Row gutter={[16, 16]} style={{ marginBottom: 20 }}>
        <Col xs={24} sm={8}>
          <MiniStat
            label="Trips Today"
            value={stats?.total_trips_today || 0}
            icon={<RiseOutlined style={{ fontSize: 18, color: '#4F46E5' }} />}
            color="#4F46E5"
          />
        </Col>
        <Col xs={24} sm={8}>
          <MiniStat
            label="Distance Today"
            value={(stats?.distance_today_km || 0).toFixed(1)}
            suffix="km"
            icon={<EnvironmentOutlined style={{ fontSize: 18, color: '#10B981' }} />}
            color="#10B981"
          />
        </Col>
        <Col xs={24} sm={8}>
          <MiniStat
            label="Maintenance Due"
            value={stats?.maintenance_due || 0}
            icon={<ToolOutlined style={{ fontSize: 18, color: stats?.maintenance_due > 0 ? '#EF4444' : '#10B981' }} />}
            color={stats?.maintenance_due > 0 ? '#EF4444' : '#10B981'}
          />
        </Col>
      </Row>

      {/* Charts */}
      <Row gutter={[16, 16]} style={{ marginBottom: 20 }}>
        {/* Distance area chart */}
        <Col xs={24} lg={16}>
          <Card
            style={{ borderRadius: 16, border: '1px solid #E2E8F0', boxShadow: '0 1px 4px rgba(15,23,42,0.05)' }}
            styles={{ body: { padding: '20px 24px 16px' } }}
          >
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 20 }}>
              <div>
                <div style={{ fontWeight: 700, fontSize: 15, color: '#0F172A', letterSpacing: '-0.02em' }}>
                  Trip Distance
                </div>
                <div style={{ fontSize: 12, color: '#94A3B8', marginTop: 1 }}>Last 7 days · km</div>
              </div>
              <Button
                size="small"
                type="text"
                onClick={() => navigate('/analytics')}
                style={{ color: '#4F46E5', fontWeight: 600, fontSize: 12 }}
              >
                View All →
              </Button>
            </div>

            <ResponsiveContainer width="100%" height={220}>
              <AreaChart data={analytics?.daily_stats || []} margin={{ top: 4, right: 4, bottom: 0, left: -10 }}>
                <defs>
                  <linearGradient id="gradDist" x1="0" y1="0" x2="0" y2="1">
                    <stop offset="0%" stopColor="#4F46E5" stopOpacity={0.25} />
                    <stop offset="100%" stopColor="#4F46E5" stopOpacity={0} />
                  </linearGradient>
                </defs>
                <CartesianGrid strokeDasharray="4 4" stroke="#F1F5F9" vertical={false} />
                <XAxis
                  dataKey="date"
                  tick={{ fontSize: 11, fill: '#94A3B8', fontFamily: 'Inter' }}
                  axisLine={false}
                  tickLine={false}
                />
                <YAxis
                  tick={{ fontSize: 11, fill: '#94A3B8', fontFamily: 'Inter' }}
                  axisLine={false}
                  tickLine={false}
                />
                <Tooltip content={<ChartTooltip />} />
                <Area
                  type="monotone"
                  dataKey="distance_km"
                  stroke="#4F46E5"
                  strokeWidth={2.5}
                  fill="url(#gradDist)"
                  dot={false}
                  activeDot={{ r: 5, fill: '#4F46E5', stroke: 'white', strokeWidth: 2 }}
                />
              </AreaChart>
            </ResponsiveContainer>
          </Card>
        </Col>

        {/* Vehicle status donut */}
        <Col xs={24} lg={8}>
          <Card
            style={{ borderRadius: 16, border: '1px solid #E2E8F0', boxShadow: '0 1px 4px rgba(15,23,42,0.05)', height: '100%' }}
            styles={{ body: { padding: '20px 24px 16px' } }}
          >
            <div style={{ fontWeight: 700, fontSize: 15, color: '#0F172A', letterSpacing: '-0.02em', marginBottom: 4 }}>
              Vehicle Status
            </div>
            <div style={{ fontSize: 12, color: '#94A3B8', marginBottom: 12 }}>
              Live breakdown
            </div>

            {vehicleStatusData.length > 0 ? (
              <ResponsiveContainer width="100%" height={220}>
                <PieChart>
                  <Pie
                    data={vehicleStatusData}
                    cx="50%"
                    cy="45%"
                    innerRadius={58}
                    outerRadius={85}
                    paddingAngle={3}
                    dataKey="value"
                  >
                    {vehicleStatusData.map((_, i) => (
                      <Cell key={i} fill={PIE_COLORS[i % PIE_COLORS.length]} />
                    ))}
                  </Pie>
                  <Tooltip
                    contentStyle={{
                      background: '#0F172A', border: 'none', borderRadius: 10,
                      color: 'white', fontSize: 12, fontFamily: 'Inter',
                    }}
                  />
                  <Legend
                    iconType="circle"
                    iconSize={8}
                    wrapperStyle={{ fontSize: 12, color: '#64748B', fontFamily: 'Inter' }}
                  />
                </PieChart>
              </ResponsiveContainer>
            ) : (
              <div style={{ height: 220, display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', gap: 8 }}>
                <CarOutlined style={{ fontSize: 32, color: '#CBD5E1' }} />
                <Text style={{ color: '#94A3B8', fontSize: 13 }}>No vehicle data</Text>
              </div>
            )}
          </Card>
        </Col>
      </Row>

      {/* Recent Alerts */}
      <Card
        style={{ borderRadius: 16, border: '1px solid #E2E8F0', boxShadow: '0 1px 4px rgba(15,23,42,0.05)' }}
        styles={{ body: { padding: 0 } }}
      >
        <div style={{
          display: 'flex', justifyContent: 'space-between', alignItems: 'center',
          padding: '18px 24px', borderBottom: '1px solid #F1F5F9',
        }}>
          <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
            <div style={{
              width: 32, height: 32, borderRadius: 8, background: '#FEE2E2',
              display: 'flex', alignItems: 'center', justifyContent: 'center',
            }}>
              <AlertOutlined style={{ color: '#EF4444', fontSize: 14 }} />
            </div>
            <div>
              <div style={{ fontWeight: 700, fontSize: 14, color: '#0F172A' }}>Recent Alerts</div>
              <div style={{ fontSize: 11, color: '#94A3B8' }}>Last 5 notifications</div>
            </div>
          </div>
          <Button
            type="text"
            size="small"
            onClick={() => navigate('/alerts')}
            style={{ color: '#4F46E5', fontWeight: 600, fontSize: 12 }}
          >
            View All →
          </Button>
        </div>
        <Table
          dataSource={alerts}
          columns={alertColumns}
          rowKey="id"
          pagination={false}
          size="small"
          locale={{ emptyText: <div style={{ padding: '32px 0', color: '#94A3B8', fontSize: 13 }}>No recent alerts</div> }}
          style={{ borderRadius: '0 0 16px 16px', overflow: 'hidden' }}
        />
      </Card>
    </div>
  )
}
