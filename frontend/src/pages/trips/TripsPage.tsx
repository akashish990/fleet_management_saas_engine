import { useState } from 'react'
import { Card, Table, Typography, Tag, Space, Button, Select, Row, Col, Statistic, Drawer, Descriptions } from 'antd'
import { useQuery } from '@tanstack/react-query'
import { tripsAPI, vehiclesAPI, driversAPI } from '../../api/endpoints'
import { dayjs, formatTime } from '../../utils/time'
import duration from 'dayjs/plugin/duration'
import { useUserTimezone } from '../../store/authStore'
import { MapContainer, TileLayer, Polyline } from 'react-leaflet'
import L from 'leaflet'
import TimeRangeSelector from '../../components/common/TimeRangeSelector'
import MapOptionsPanel, {
  DEFAULT_MAP_OPTIONS, MapOptions, TILE_URLS, TILE_ATTRIBUTIONS,
} from '../../components/common/MapOptionsPanel'

dayjs.extend(duration)

const { Title, Text } = Typography

delete (L.Icon.Default.prototype as any)._getIconUrl
L.Icon.Default.mergeOptions({
  iconUrl: 'https://unpkg.com/leaflet@1.9.4/dist/images/marker-icon.png',
  shadowUrl: 'https://unpkg.com/leaflet@1.9.4/dist/images/marker-shadow.png',
})

const statusColors: Record<string, string> = {
  ongoing: 'processing',
  completed: 'success',
  cancelled: 'error',
}

export default function TripsPage() {
  const userTz = useUserTimezone()
  const [filters, setFilters] = useState({
    page: 1, page_size: 20,
    vehicle_id: '', driver_id: '', status: '',
    date_from: '', date_to: '',
  })
  const [selectedTrip, setSelectedTrip] = useState<any>(null)
  const [routePoints, setRoutePoints] = useState<any[]>([])
  const [drawerOpen, setDrawerOpen] = useState(false)
  const [mapOptions, setMapOptions] = useState<MapOptions>(DEFAULT_MAP_OPTIONS)

  const { data: res, isLoading } = useQuery({
    queryKey: ['trips', filters],
    queryFn: () => tripsAPI.list(filters),
  })

  const { data: vehiclesRes } = useQuery({
    queryKey: ['vehicles-select'],
    queryFn: () => vehiclesAPI.list({ page_size: 100 }),
  })

  const { data: driversRes } = useQuery({
    queryKey: ['drivers-select'],
    queryFn: () => driversAPI.list({ page_size: 100 }),
  })

  const { data: summaryRes } = useQuery({
    queryKey: ['trips-summary'],
    queryFn: () => tripsAPI.getSummary({ period: 'month' }),
  })

  const trips = res?.data?.data || []
  const total = res?.data?.total || 0
  const summary = summaryRes?.data

  const handleViewTrip = async (trip: any) => {
    setSelectedTrip(trip)
    setDrawerOpen(true)
    setRoutePoints([])
    try {
      const routeRes = await tripsAPI.getRoute(trip.id)
      const points = (routeRes?.data || []).filter(
        (p: any) => p.latitude && p.longitude && (p.latitude !== 0 || p.longitude !== 0)
      )
      setRoutePoints(points)
    } catch {
      setRoutePoints([])
    }
  }

  const formatDuration = (seconds: number) => {
    if (!seconds) return '-'
    const h = Math.floor(seconds / 3600)
    const m = Math.floor((seconds % 3600) / 60)
    return h > 0 ? `${h}h ${m}m` : `${m}m`
  }

  const columns = [
    {
      title: 'Vehicle',
      key: 'vehicle',
      render: (_: any, r: any) => (
        <Space direction="vertical" size={0}>
          <Text strong style={{ fontSize: 13 }}>{r.vehicle?.name || '-'}</Text>
          <Text type="secondary" style={{ fontSize: 11 }}>{r.vehicle?.registration_number}</Text>
        </Space>
      ),
    },
    {
      title: 'Driver',
      key: 'driver',
      render: (_: any, r: any) => (
        <Text style={{ fontSize: 12 }}>
          {r.driver ? `${r.driver.first_name} ${r.driver.last_name}` : '-'}
        </Text>
      ),
    },
    {
      title: 'Start',
      dataIndex: 'start_timestamp',
      key: 'start',
      render: (t: string) => (
        <Space direction="vertical" size={0}>
          <Text style={{ fontSize: 12 }}>{formatTime(t, 'DD MMM YYYY', userTz)}</Text>
          <Text type="secondary" style={{ fontSize: 11 }}>{formatTime(t, 'HH:mm', userTz)}</Text>
        </Space>
      ),
    },
    {
      title: 'Distance',
      dataIndex: 'distance_m',
      key: 'distance',
      render: (v: number) => <Text>{(v / 1000).toFixed(1)} km</Text>,
    },
    {
      title: 'Duration',
      dataIndex: 'duration_seconds',
      key: 'duration',
      render: (v: number) => <Text>{formatDuration(v)}</Text>,
    },
    {
      title: 'Max Speed',
      dataIndex: 'max_speed_kmh',
      key: 'speed',
      render: (v: number) => (
        <Text style={{ color: v > 120 ? '#ff4d4f' : 'inherit' }}>{v} km/h</Text>
      ),
    },
    {
      title: 'Status',
      dataIndex: 'status',
      key: 'status',
      render: (s: string) => <Tag color={statusColors[s]}>{s}</Tag>,
    },
    {
      title: '',
      key: 'actions',
      render: (_: any, r: any) => (
        <Button size="small" onClick={() => handleViewTrip(r)}>View</Button>
      ),
    },
  ]

  return (
    <div>
      <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: 24 }}>
        <div>
          <Title level={3} style={{ margin: 0 }}>Trips</Title>
          <Text type="secondary">Track and analyze vehicle trips</Text>
        </div>
      </div>

      {/* Summary Stats */}
      <Row gutter={[16, 16]} style={{ marginBottom: 20 }}>
        {[
          { title: 'Total Trips', value: summary?.total_trips || 0 },
          { title: 'Total Distance', value: `${(summary?.total_distance_km || 0).toFixed(0)} km` },
          { title: 'Avg Speed', value: `${(summary?.avg_speed_kmh || 0).toFixed(1)} km/h` },
          { title: 'Max Speed', value: `${summary?.max_speed_kmh || 0} km/h` },
        ].map((stat, i) => (
          <Col xs={12} sm={6} key={i}>
            <Card
              style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)', textAlign: 'center' }}
            >
              <Statistic title={stat.title} value={stat.value} />
            </Card>
          </Col>
        ))}
      </Row>

      {/* Filters */}
      <Card style={{ borderRadius: 12, border: 'none', marginBottom: 16, boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}>
        <Row gutter={[16, 12]}>
          <Col xs={24} sm={8}>
            <Select
              placeholder="Filter by Vehicle"
              allowClear
              style={{ width: '100%' }}
              options={(vehiclesRes?.data?.data || []).map((v: any) => ({
                value: String(v.id), label: v.name,
              }))}
              onChange={(v) => setFilters(f => ({ ...f, vehicle_id: v || '', page: 1 }))}
            />
          </Col>
          <Col xs={24} sm={8}>
            <Select
              placeholder="Filter by Driver"
              allowClear
              style={{ width: '100%' }}
              options={(driversRes?.data?.data || []).map((d: any) => ({
                value: String(d.id), label: `${d.first_name} ${d.last_name}`,
              }))}
              onChange={(v) => setFilters(f => ({ ...f, driver_id: v || '', page: 1 }))}
            />
          </Col>
          <Col xs={24} sm={4}>
            <Select
              placeholder="Status"
              allowClear
              style={{ width: '100%' }}
              options={[
                { value: 'ongoing', label: 'Ongoing' },
                { value: 'completed', label: 'Completed' },
                { value: 'cancelled', label: 'Cancelled' },
              ]}
              onChange={(v) => setFilters(f => ({ ...f, status: v || '', page: 1 }))}
            />
          </Col>
          <Col xs={24}>
            <TimeRangeSelector
              onChange={({ date_from, date_to }) =>
                setFilters(f => ({ ...f, date_from, date_to, page: 1 }))
              }
              defaultPreset="today"
            />
          </Col>
        </Row>
      </Card>

      <Card style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}>
        <Table
          dataSource={trips}
          columns={columns}
          rowKey="id"
          loading={isLoading}
          pagination={{
            current: filters.page,
            pageSize: filters.page_size,
            total,
            onChange: (page) => setFilters(f => ({ ...f, page })),
            showTotal: (t) => `${t} trips`,
          }}
          size="middle"
        />
      </Card>

      {/* Trip Detail Drawer */}
      <Drawer
        title="Trip Details"
        open={drawerOpen}
        onClose={() => { setDrawerOpen(false); setRoutePoints([]) }}
        width={500}
      >
        {selectedTrip && (
          <div>
            <Descriptions column={2} size="small" bordered style={{ marginBottom: 16 }}>
              <Descriptions.Item label="Vehicle" span={2}>
                {selectedTrip.vehicle?.name}
              </Descriptions.Item>
              <Descriptions.Item label="Driver">
                {selectedTrip.driver
                  ? `${selectedTrip.driver.first_name} ${selectedTrip.driver.last_name}`
                  : '-'}
              </Descriptions.Item>
              <Descriptions.Item label="Status">
                <Tag color={statusColors[selectedTrip.status]}>{selectedTrip.status}</Tag>
              </Descriptions.Item>
              <Descriptions.Item label="Distance">
                {(selectedTrip.distance_m / 1000).toFixed(1)} km
              </Descriptions.Item>
              <Descriptions.Item label="Duration">
                {formatDuration(selectedTrip.duration_seconds)}
              </Descriptions.Item>
              <Descriptions.Item label="Avg Speed">
                {selectedTrip.avg_speed_kmh?.toFixed(1)} km/h
              </Descriptions.Item>
              <Descriptions.Item label="Max Speed">
                {selectedTrip.max_speed_kmh} km/h
              </Descriptions.Item>
              <Descriptions.Item label="Overspeed Events">
                <Text type={selectedTrip.overspeed_count > 0 ? 'danger' : 'secondary'}>
                  {selectedTrip.overspeed_count}
                </Text>
              </Descriptions.Item>
              <Descriptions.Item label="Harsh Braking">
                <Text type={selectedTrip.harsh_brake_count > 0 ? 'danger' : 'secondary'}>
                  {selectedTrip.harsh_brake_count}
                </Text>
              </Descriptions.Item>
              <Descriptions.Item label="Idle Time">
                {formatDuration(selectedTrip.idle_time_seconds)}
              </Descriptions.Item>
              <Descriptions.Item label="Start" span={2}>
                {formatTime(selectedTrip.start_timestamp, 'DD MMM YYYY HH:mm', userTz)}
              </Descriptions.Item>
              {selectedTrip.end_timestamp && (
                <Descriptions.Item label="End" span={2}>
                  {formatTime(selectedTrip.end_timestamp, 'DD MMM YYYY HH:mm', userTz)}
                </Descriptions.Item>
              )}
            </Descriptions>

            {/* Route Map */}
            {routePoints.length > 0 && (
              <div>
                <Text strong style={{ display: 'block', marginBottom: 8 }}>Route</Text>
                <div style={{ position: 'relative', borderRadius: 8, overflow: 'hidden' }}>
                  <MapOptionsPanel value={mapOptions} onChange={setMapOptions} />
                  <MapContainer
                    center={[routePoints[0].latitude, routePoints[0].longitude]}
                    zoom={13}
                    style={{ height: 250 }}
                  >
                    <TileLayer
                      key={mapOptions.style}
                      attribution={TILE_ATTRIBUTIONS[mapOptions.style]}
                      url={TILE_URLS[mapOptions.style]}
                    />
                    <Polyline
                      positions={routePoints.map((p: any) => [p.latitude, p.longitude])}
                      color="#667eea"
                      weight={3}
                    />
                  </MapContainer>
                </div>
              </div>
            )}
          </div>
        )}
      </Drawer>
    </div>
  )
}
