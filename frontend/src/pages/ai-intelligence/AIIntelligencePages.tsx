import { useEffect, useMemo, useState } from 'react'
import type { ReactNode } from 'react'
import { Alert, Card, Col, Empty, Progress, Row, Select, Space, Statistic, Table, Tag, Typography } from 'antd'
import { useQuery } from '@tanstack/react-query'
import {
  AlertOutlined, CarOutlined, DashboardOutlined, FireOutlined, ThunderboltOutlined,
  TrophyOutlined, BulbOutlined,
} from '@ant-design/icons'
import {
  Bar, BarChart, CartesianGrid, Cell, Pie, PieChart, ResponsiveContainer, Tooltip, XAxis, YAxis,
} from 'recharts'
import TimeRangeSelector, { TimeRange } from '../../components/common/TimeRangeSelector'
import { aiIntelligenceAPI, driversAPI, vehicleGroupsAPI, vehiclesAPI } from '../../api/endpoints'
import { formatTime, toUTCString, nowTz } from '../../utils/time'
import { useUserTimezone } from '../../store/authStore'

const { Title, Text } = Typography

const cardStyle = { borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }
const severityColors: Record<string, string> = { High: 'red', Critical: 'red', Medium: 'orange', Low: 'blue' }
const categoryColors: Record<string, string> = {
  'Optimally Used': 'green',
  Underutilized: 'orange',
  Overused: 'red',
  'Offline/Inactive': 'default',
}

function scoreColor(score: number) {
  if (score >= 80) return '#10B981'
  if (score >= 60) return '#F59E0B'
  return '#EF4444'
}

function defaultRange(tz = 'UTC'): TimeRange {
  return {
    date_from: toUTCString(nowTz(tz).subtract(6, 'day').startOf('day'), tz),
    date_to: toUTCString(nowTz(tz).endOf('day'), tz),
  }
}

function PageShell({
  title,
  description,
  children,
  extra,
}: {
  title: string
  description: string
  children: ReactNode
  extra?: ReactNode
}) {
  return (
    <div>
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', gap: 16, flexWrap: 'wrap', marginBottom: 24 }}>
        <div>
          <Title level={3} style={{ margin: 0 }}>{title}</Title>
          <Text type="secondary">{description}</Text>
        </div>
        {extra}
      </div>
      {children}
    </div>
  )
}

function useFilterData(includeDrivers = false, includeGroups = false) {
  const { data: vehiclesRes } = useQuery({ queryKey: ['ai-filter-vehicles'], queryFn: () => vehiclesAPI.list({ page_size: 1000 }) })
  const { data: driversRes } = useQuery({ queryKey: ['ai-filter-drivers'], queryFn: () => driversAPI.list({ page_size: 1000 }), enabled: includeDrivers })
  const { data: groupsRes } = useQuery({ queryKey: ['ai-filter-groups'], queryFn: () => vehicleGroupsAPI.list({ page_size: 200 }), enabled: includeGroups })
  return {
    vehicles: vehiclesRes?.data?.data || [],
    drivers: driversRes?.data?.data || [],
    groups: groupsRes?.data?.data || [],
  }
}

function CommonFilters({
  range,
  setRange,
  vehicleId,
  setVehicleId,
  driverId,
  setDriverId,
  severity,
  setSeverity,
  type,
  setType,
  priority,
  setPriority,
  category,
  setCategory,
  includeDrivers,
  includeSeverity,
  includeType,
  includePriority,
  includeCategory,
}: any) {
  const { vehicles, drivers } = useFilterData(includeDrivers)
  return (
    <Space wrap>
      <TimeRangeSelector defaultPreset="last7" onChange={setRange} />
      <Select
        allowClear
        placeholder="Vehicle"
        style={{ width: 190 }}
        value={vehicleId || undefined}
        onChange={(v) => setVehicleId(v || '')}
        options={vehicles.map((v: any) => ({ value: String(v.id), label: v.name || v.registration_number }))}
      />
      {includeDrivers && (
        <Select
          allowClear
          placeholder="Driver"
          style={{ width: 190 }}
          value={driverId || undefined}
          onChange={(v) => setDriverId(v || '')}
          options={drivers.map((d: any) => ({ value: String(d.id), label: `${d.first_name} ${d.last_name}` }))}
        />
      )}
      {includeSeverity && (
        <Select allowClear placeholder="Severity" style={{ width: 150 }} value={severity || undefined} onChange={(v) => setSeverity(v || '')} options={['High', 'Medium', 'Low'].map(v => ({ value: v, label: v }))} />
      )}
      {includeType && (
        <Select allowClear placeholder="Anomaly type" style={{ width: 190 }} value={type || undefined} onChange={(v) => setType(v || '')} options={['Suspicious Stop', 'Route Deviation', 'Device Offline', 'GPS Signal Anomaly', 'Unusual Movement'].map(v => ({ value: v, label: v }))} />
      )}
      {includePriority && (
        <Select allowClear placeholder="Priority" style={{ width: 150 }} value={priority || undefined} onChange={(v) => setPriority(v || '')} options={['Critical', 'High', 'Medium', 'Low'].map(v => ({ value: v, label: v }))} />
      )}
      {includeCategory && (
        <Select allowClear placeholder="Category" style={{ width: 190 }} value={category || undefined} onChange={(v) => setCategory(v || '')} options={['Driver Intelligence', 'Risk & Anomalies', 'Fuel Efficiency', 'Fleet Utilization'].map(v => ({ value: v, label: v }))} />
      )}
    </Space>
  )
}

function SummaryCards({ cards }: { cards: any[] }) {
  return (
    <Row gutter={[16, 16]} style={{ marginBottom: 24 }}>
      {cards.map((card) => (
        <Col xs={12} md={6} key={card.title}>
          <Card style={cardStyle}>
            <Statistic title={card.title} value={card.value} suffix={card.suffix} prefix={card.icon} valueStyle={{ color: card.color }} />
          </Card>
        </Col>
      ))}
    </Row>
  )
}

function ErrorState({ error }: { error: any }) {
  if (!error) return null
  return <Alert type="error" showIcon style={{ marginBottom: 16 }} message="Unable to load AI Intelligence data" description={error?.message || 'Please retry after checking the backend service.'} />
}

function useDebugAIResponse(name: string, payload: any) {
  useEffect(() => {
    if (payload) console.log(`[AI Intelligence] ${name}`, payload)
  }, [name, payload])
}

function emptyText(label: string) {
  return <Empty description={`No ${label} found for selected filters`} />
}

export function DriverIntelligencePage() {
  const userTz = useUserTimezone()
  const [range, setRange] = useState<TimeRange>(() => defaultRange(userTz))
  const [vehicleId, setVehicleId] = useState('')
  const [driverId, setDriverId] = useState('')
  const params = { ...range, vehicle_id: vehicleId || undefined, driver_id: driverId || undefined }
  const { data, isLoading, error } = useQuery({ queryKey: ['ai-driver-intelligence', params], queryFn: () => aiIntelligenceAPI.driverIntelligence(params) })
  useDebugAIResponse('Driver Intelligence', data?.data)
  const payload = data?.data || {}
  const summary = payload.summary || {}
  const drivers = payload.drivers || []
  return (
    <PageShell
      title="Driver Intelligence"
      description="Behavior scoring from trips, telemetry, overspeed, idling, and harsh events."
      extra={<CommonFilters range={range} setRange={setRange} vehicleId={vehicleId} setVehicleId={setVehicleId} driverId={driverId} setDriverId={setDriverId} includeDrivers />}
    >
      <ErrorState error={error} />
      <SummaryCards cards={[
        { title: 'Average Driver Score', value: summary.averageDriverScore || 0, icon: <TrophyOutlined />, color: '#10B981' },
        { title: 'High Risk Drivers', value: summary.highRiskDrivers || 0, icon: <AlertOutlined />, color: '#EF4444' },
        { title: 'Overspeed Events', value: summary.totalOverspeedEvents || 0, icon: <FireOutlined />, color: '#F59E0B' },
        { title: 'Harsh Events', value: summary.totalHarshEvents || 0, icon: <DashboardOutlined />, color: '#7C3AED' },
      ]} />
      <Card title="Driver Leaderboard" style={cardStyle}>
        <Table
          rowKey={(r: any) => `${r.driverId}-${r.vehicleId}`}
          loading={isLoading}
          dataSource={drivers}
          locale={{ emptyText: emptyText('driver intelligence records') }}
          scroll={{ x: 1000 }}
          columns={[
            { title: 'Driver', dataIndex: 'driverName', fixed: 'left', width: 170 },
            { title: 'Vehicle', dataIndex: 'vehicleName', width: 170 },
            { title: 'Trips', dataIndex: 'totalTrips', width: 90 },
            { title: 'Distance', dataIndex: 'totalDistance', width: 110, render: (v: number) => `${v} km` },
            { title: 'Avg Speed', dataIndex: 'averageSpeed', width: 110, render: (v: number) => `${v} km/h` },
            { title: 'Max Speed', dataIndex: 'maxSpeed', width: 110, render: (v: number) => `${v} km/h` },
            { title: 'Overspeed', dataIndex: 'overspeedEvents', width: 110 },
            { title: 'Harsh Brake', dataIndex: 'harshBraking', width: 120 },
            { title: 'Harsh Accel', dataIndex: 'harshAcceleration', width: 120 },
            { title: 'Idle', dataIndex: 'idleDurationMinutes', width: 100, render: (v: number) => `${v} min` },
            { title: 'Score', dataIndex: 'score', width: 120, render: (v: number) => <Progress percent={v} size="small" strokeColor={scoreColor(v)} /> },
            { title: 'Grade', dataIndex: 'grade', width: 110, render: (v: string, r: any) => <Tag color={scoreColor(r.score)}>{v}</Tag> },
          ]}
        />
      </Card>
    </PageShell>
  )
}

export function RiskAnomaliesPage() {
  const userTz = useUserTimezone()
  const [range, setRange] = useState<TimeRange>(() => defaultRange(userTz))
  const [vehicleId, setVehicleId] = useState('')
  const [severity, setSeverity] = useState('')
  const [type, setType] = useState('')
  const params = { ...range, vehicle_id: vehicleId || undefined, severity: severity || undefined, type: type || undefined }
  const { data, isLoading, error } = useQuery({ queryKey: ['ai-risk-anomalies', params], queryFn: () => aiIntelligenceAPI.riskAnomalies(params) })
  useDebugAIResponse('Risk & Anomalies', data?.data)
  const payload = data?.data || {}
  const summary = payload.summary || {}
  const anomalies = payload.anomalies || []
  return (
    <PageShell
      title="Risk & Anomalies"
      description="Suspicious stops, route deviations, offline devices, GPS issues, and unusual movement."
      extra={<CommonFilters range={range} setRange={setRange} vehicleId={vehicleId} setVehicleId={setVehicleId} severity={severity} setSeverity={setSeverity} type={type} setType={setType} includeSeverity includeType />}
    >
      <ErrorState error={error} />
      <SummaryCards cards={[
        { title: 'High Risk Anomalies', value: summary.highRiskAnomalies || 0, icon: <FireOutlined />, color: '#EF4444' },
        { title: 'Suspicious Stops', value: summary.suspiciousStops || 0, icon: <AlertOutlined />, color: '#F59E0B' },
        { title: 'Route Deviations', value: summary.routeDeviations || 0, icon: <CarOutlined />, color: '#7C3AED' },
        { title: 'Offline Devices', value: summary.offlineDevices || 0, icon: <DashboardOutlined />, color: '#64748B' },
      ]} />
      <Card title="Anomaly Timeline" style={cardStyle}>
        <Table
          rowKey="id"
          loading={isLoading}
          dataSource={anomalies}
          locale={{ emptyText: emptyText('anomalies') }}
          scroll={{ x: 1050 }}
          columns={[
            { title: 'Severity', dataIndex: 'severity', width: 100, render: (v: string) => <Tag color={severityColors[v] || 'default'}>{v}</Tag> },
            { title: 'Vehicle', dataIndex: 'vehicleName', width: 170 },
            { title: 'Driver', dataIndex: 'driverName', width: 150 },
            { title: 'Type', dataIndex: 'type', width: 170 },
            { title: 'Location', dataIndex: 'location', width: 170 },
            { title: 'Time', dataIndex: 'startTime', width: 150, render: (v: string) => v ? formatTime(v, 'DD MMM HH:mm', userTz) : 'N/A' },
            { title: 'Description', dataIndex: 'description', width: 280 },
            { title: 'Recommendation', dataIndex: 'recommendation', width: 280 },
          ]}
        />
      </Card>
    </PageShell>
  )
}

export function FuelEfficiencyPage() {
  const userTz = useUserTimezone()
  const [range, setRange] = useState<TimeRange>(() => defaultRange(userTz))
  const [vehicleId, setVehicleId] = useState('')
  const params = { ...range, vehicle_id: vehicleId || undefined }
  const { data, isLoading, error } = useQuery({ queryKey: ['ai-fuel-efficiency', params], queryFn: () => aiIntelligenceAPI.fuelEfficiency(params) })
  useDebugAIResponse('Fuel & Efficiency', data?.data)
  const payload = data?.data || {}
  const summary = payload.summary || {}
  const vehicles = payload.vehicles || []
  return (
    <PageShell title="Fuel & Efficiency" description="Estimated fuel wastage and efficiency from distance, movement, idle, and trip fuel data." extra={<CommonFilters range={range} setRange={setRange} vehicleId={vehicleId} setVehicleId={setVehicleId} />}>
      <ErrorState error={error} />
      <Alert type="info" showIcon style={{ marginBottom: 16 }} message="Fuel values are estimated when no direct fuel sensor column exists in telemetry." />
      <SummaryCards cards={[
        { title: 'Estimated Fuel Wasted', value: summary.estimatedFuelWasted || 0, suffix: 'L', icon: <ThunderboltOutlined />, color: '#F59E0B' },
        { title: 'Potential Savings', value: summary.potentialSavings || 0, prefix: '₹', icon: <BulbOutlined />, color: '#10B981' },
        { title: 'Worst Efficiency Vehicle', value: summary.worstEfficiencyVehicle || 'N/A', icon: <CarOutlined />, color: '#EF4444' },
        { title: 'Total Idle Time', value: summary.totalIdleTimeMinutes || 0, suffix: 'min', icon: <DashboardOutlined />, color: '#7C3AED' },
      ]} />
      <Row gutter={[16, 16]} style={{ marginBottom: 16 }}>
        <Col xs={24} lg={12}>
          <Card title="Idle Time by Vehicle" style={cardStyle}>
            <ResponsiveContainer width="100%" height={260}>
              <BarChart data={vehicles.slice(0, 12)}>
                <CartesianGrid strokeDasharray="3 3" />
                <XAxis dataKey="vehicleName" tick={{ fontSize: 10 }} />
                <YAxis />
                <Tooltip />
                <Bar dataKey="idleTimeMinutes" fill="#F59E0B" radius={[4, 4, 0, 0]} />
              </BarChart>
            </ResponsiveContainer>
          </Card>
        </Col>
        <Col xs={24} lg={12}>
          <Card title="Efficiency Score" style={cardStyle}>
            <ResponsiveContainer width="100%" height={260}>
              <BarChart data={vehicles.slice(0, 12)}>
                <CartesianGrid strokeDasharray="3 3" />
                <XAxis dataKey="vehicleName" tick={{ fontSize: 10 }} />
                <YAxis domain={[0, 100]} />
                <Tooltip />
                <Bar dataKey="efficiencyScore" fill="#10B981" radius={[4, 4, 0, 0]} />
              </BarChart>
            </ResponsiveContainer>
          </Card>
        </Col>
      </Row>
      <Card title="Vehicle Efficiency" style={cardStyle}>
        <Table
          rowKey="vehicleId"
          loading={isLoading}
          dataSource={vehicles}
          locale={{ emptyText: emptyText('fuel efficiency records') }}
          scroll={{ x: 1000 }}
          columns={[
            { title: 'Vehicle', dataIndex: 'vehicleName', fixed: 'left', width: 170 },
            { title: 'Distance', dataIndex: 'distance', render: (v: number) => `${v} km` },
            { title: 'Idle Time', dataIndex: 'idleTimeMinutes', render: (v: number) => `${v} min` },
            { title: 'Est. Fuel Used', dataIndex: 'estimatedFuelUsed', render: (v: number) => `${v} L` },
            { title: 'Fuel Wasted', dataIndex: 'estimatedFuelWasted', render: (v: number) => `${v} L` },
            { title: 'Score', dataIndex: 'efficiencyScore', render: (v: number) => <Progress percent={v} size="small" strokeColor={scoreColor(v)} /> },
            { title: 'Reason', dataIndex: 'topWastageReason' },
            { title: 'Recommendation', dataIndex: 'recommendation', width: 260 },
          ]}
        />
      </Card>
    </PageShell>
  )
}

export function FleetUtilizationPage() {
  const userTz = useUserTimezone()
  const [range, setRange] = useState<TimeRange>(() => defaultRange(userTz))
  const [vehicleId, setVehicleId] = useState('')
  const params = { ...range, vehicle_id: vehicleId || undefined }
  const { data, isLoading, error } = useQuery({ queryKey: ['ai-fleet-utilization', params], queryFn: () => aiIntelligenceAPI.fleetUtilization(params) })
  useDebugAIResponse('Fleet Utilization', data?.data)
  const payload = data?.data || {}
  const summary = payload.summary || {}
  const vehicles = payload.vehicles || []
  const distribution = useMemo(() => Object.entries(vehicles.reduce((acc: any, v: any) => ({ ...acc, [v.category]: (acc[v.category] || 0) + 1 }), {})).map(([name, value]) => ({ name, value })), [vehicles])
  return (
    <PageShell title="Fleet Utilization" description="Active time, idle time, distance, and usage category by vehicle." extra={<CommonFilters range={range} setRange={setRange} vehicleId={vehicleId} setVehicleId={setVehicleId} />}>
      <ErrorState error={error} />
      <SummaryCards cards={[
        { title: 'Average Utilization', value: summary.averageUtilization || 0, suffix: '%', icon: <DashboardOutlined />, color: '#10B981' },
        { title: 'Underutilized', value: summary.underutilizedVehicles || 0, icon: <CarOutlined />, color: '#F59E0B' },
        { title: 'Overused', value: summary.overusedVehicles || 0, icon: <FireOutlined />, color: '#EF4444' },
        { title: 'Total Trips', value: summary.totalTrips || 0, icon: <TrophyOutlined />, color: '#7C3AED' },
      ]} />
      <Row gutter={[16, 16]} style={{ marginBottom: 16 }}>
        <Col xs={24} lg={8}>
          <Card title="Utilization Distribution" style={cardStyle}>
            <ResponsiveContainer width="100%" height={260}>
              <PieChart>
                <Pie data={distribution} dataKey="value" nameKey="name" outerRadius={90}>
                  {distribution.map((_: any, index: number) => <Cell key={index} fill={['#10B981', '#F59E0B', '#EF4444', '#64748B'][index % 4]} />)}
                </Pie>
                <Tooltip />
              </PieChart>
            </ResponsiveContainer>
          </Card>
        </Col>
        <Col xs={24} lg={16}>
          <Card title="Utilization by Vehicle" style={cardStyle}>
            <ResponsiveContainer width="100%" height={260}>
              <BarChart data={vehicles.slice(0, 12)}>
                <CartesianGrid strokeDasharray="3 3" />
                <XAxis dataKey="vehicleName" tick={{ fontSize: 10 }} />
                <YAxis domain={[0, 100]} />
                <Tooltip />
                <Bar dataKey="utilizationPercentage" fill="#4F46E5" radius={[4, 4, 0, 0]} />
              </BarChart>
            </ResponsiveContainer>
          </Card>
        </Col>
      </Row>
      <Card title="Vehicle Utilization" style={cardStyle}>
        <Table
          rowKey="vehicleId"
          loading={isLoading}
          dataSource={vehicles}
          locale={{ emptyText: emptyText('utilization records') }}
          scroll={{ x: 950 }}
          columns={[
            { title: 'Vehicle', dataIndex: 'vehicleName', fixed: 'left', width: 170 },
            { title: 'Group', dataIndex: 'groupName', width: 140 },
            { title: 'Trips', dataIndex: 'trips' },
            { title: 'Distance', dataIndex: 'distance', render: (v: number) => `${v} km` },
            { title: 'Active', dataIndex: 'activeTimeMinutes', render: (v: number) => `${v} min` },
            { title: 'Idle', dataIndex: 'idleTimeMinutes', render: (v: number) => `${v} min` },
            { title: 'Utilization', dataIndex: 'utilizationPercentage', width: 160, render: (v: number) => <Progress percent={v} size="small" /> },
            { title: 'Category', dataIndex: 'category', render: (v: string) => <Tag color={categoryColors[v] || 'default'}>{v}</Tag> },
          ]}
        />
      </Card>
    </PageShell>
  )
}

export function SmartInsightsPage() {
  const userTz = useUserTimezone()
  const [range, setRange] = useState<TimeRange>(() => defaultRange(userTz))
  const [vehicleId, setVehicleId] = useState('')
  const [priority, setPriority] = useState('')
  const [category, setCategory] = useState('')
  const params = { ...range, vehicle_id: vehicleId || undefined, priority: priority || undefined, category: category || undefined }
  const { data, isLoading, error } = useQuery({ queryKey: ['ai-smart-insights', params], queryFn: () => aiIntelligenceAPI.smartInsights(params) })
  useDebugAIResponse('Smart Insights', data?.data)
  const payload = data?.data || {}
  const summary = payload.summary || {}
  const insights = payload.insights || []
  return (
    <PageShell
      title="Smart Insights"
      description="Executive recommendations combining safety, anomaly, fuel, and utilization intelligence."
      extra={<CommonFilters range={range} setRange={setRange} vehicleId={vehicleId} setVehicleId={setVehicleId} priority={priority} setPriority={setPriority} category={category} setCategory={setCategory} includePriority includeCategory />}
    >
      <ErrorState error={error} />
      <SummaryCards cards={[
        { title: 'Critical Insights', value: summary.criticalInsights || 0, icon: <FireOutlined />, color: '#EF4444' },
        { title: 'Cost Savings', value: summary.costSavingOpportunities || 0, icon: <ThunderboltOutlined />, color: '#10B981' },
        { title: 'Safety Risks', value: summary.safetyRisks || 0, icon: <AlertOutlined />, color: '#F59E0B' },
        { title: 'Operational Recs', value: summary.operationalRecommendations || 0, icon: <BulbOutlined />, color: '#7C3AED' },
      ]} />
      <Card title="Recommendations" loading={isLoading} style={cardStyle}>
        {!isLoading && insights.length === 0 && <Empty description="No major AI insights found for selected period." />}
        <Row gutter={[16, 16]}>
          {insights.map((item: any) => (
            <Col xs={24} lg={12} key={item.id}>
              <Card size="small" style={{ borderRadius: 10, minHeight: 218 }}>
                <Space direction="vertical" size={8} style={{ width: '100%' }}>
                  <Space wrap>
                    <Tag color={severityColors[item.priority] || 'blue'}>{item.priority}</Tag>
                    <Tag>{item.category}</Tag>
                    {item.relatedVehicleName && <Tag icon={<CarOutlined />}>{item.relatedVehicleName}</Tag>}
                  </Space>
                  <Title level={5} style={{ margin: 0 }}>{item.title}</Title>
                  <Text>{item.insight}</Text>
                  <Text type="secondary">{item.impact}</Text>
                  <Alert type="info" showIcon message={item.recommendation} />
                </Space>
              </Card>
            </Col>
          ))}
        </Row>
      </Card>
    </PageShell>
  )
}
