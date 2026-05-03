import { useState, useEffect, useRef } from 'react'
import { Card, Select, DatePicker, Button, Slider, Typography, Tag, Row, Col, Statistic } from 'antd'
import { MapContainer, TileLayer, Marker, Polyline, useMap } from 'react-leaflet'
import L from 'leaflet'
import { useQuery } from '@tanstack/react-query'
import { vehiclesAPI, tripsAPI } from '../../api/endpoints'
import { PlayCircleOutlined, PauseCircleOutlined, StepBackwardOutlined, StepForwardOutlined } from '@ant-design/icons'
import { dayjs, formatTime } from '../../utils/time'
import { useUserTimezone } from '../../store/authStore'
import MapOptionsPanel, {
  DEFAULT_MAP_OPTIONS, MapOptions, TILE_URLS, TILE_ATTRIBUTIONS,
} from '../../components/common/MapOptionsPanel'

const { Title, Text } = Typography

const carIcon = (angle: number) => L.divIcon({
  html: `<svg xmlns="http://www.w3.org/2000/svg" width="32" height="32" viewBox="0 0 40 40" style="transform:rotate(${angle}deg);display:block;filter:drop-shadow(0 2px 6px rgba(102,126,234,0.55))">
    <ellipse cx="20" cy="20" rx="10" ry="16" fill="#667eea"/>
    <rect x="13" y="8" width="14" height="10" rx="4" fill="white" opacity="0.55"/>
    <rect x="13" y="24" width="14" height="8" rx="3" fill="white" opacity="0.35"/>
    <circle cx="13" cy="9" r="2.5" fill="white" opacity="0.9"/>
    <circle cx="27" cy="9" r="2.5" fill="white" opacity="0.9"/>
    <rect x="10" y="14" width="3" height="7" rx="1.5" fill="rgba(0,0,0,0.18)"/>
    <rect x="27" y="14" width="3" height="7" rx="1.5" fill="rgba(0,0,0,0.18)"/>
    <polygon points="20,3 23,9 17,9" fill="white" opacity="0.8"/>
  </svg>`,
  className: '',
  iconSize: [32, 32],
  iconAnchor: [16, 16],
})

function ReplayController({ position }: { position?: [number, number] }) {
  const map = useMap()
  useEffect(() => {
    if (position) map.panTo(position, { animate: true })
  }, [position, map])
  return null
}

export default function RouteReplayPage() {
  const userTz = useUserTimezone()
  const [vehicleId, setVehicleId] = useState<number | null>(null)
  const [tripId, setTripId] = useState<number | null>(null)
  const [date, setDate] = useState(dayjs())
  const [points, setPoints] = useState<any[]>([])
  const [currentIdx, setCurrentIdx] = useState(0)
  const [playing, setPlaying] = useState(false)
  const [speed, setSpeed] = useState(5)
  const [mapOptions, setMapOptions] = useState<MapOptions>(DEFAULT_MAP_OPTIONS)
  const intervalRef = useRef<any>(null)

  const { data: vehiclesRes } = useQuery({
    queryKey: ['vehicles-list'],
    queryFn: () => vehiclesAPI.list({ page_size: 100 }),
  })
  const vehicles = vehiclesRes?.data?.data || vehiclesRes?.data || []

  const { data: tripsRes } = useQuery({
    queryKey: ['trips-for-replay', vehicleId, date.format('YYYY-MM-DD')],
    queryFn: () => tripsAPI.list({
      vehicle_id: vehicleId,
      date_from: date.startOf('day').format('YYYY-MM-DD HH:mm:ss'),
      date_to: date.endOf('day').format('YYYY-MM-DD HH:mm:ss'),
      page_size: 50,
    }),
    enabled: !!vehicleId,
  })
  const trips = tripsRes?.data?.data || tripsRes?.data || []

  const loadRoute = async (id: number) => {
    setTripId(id)
    setPlaying(false)
    setCurrentIdx(0)
    try {
      const res = await tripsAPI.getRoute(id)
      const pts = (res?.data || []).filter((p: any) => p.latitude && p.longitude)
      setPoints(pts)
    } catch {
      setPoints([])
    }
  }

  useEffect(() => {
    if (playing && points.length > 0) {
      intervalRef.current = setInterval(() => {
        setCurrentIdx(prev => {
          if (prev >= points.length - 1) {
            setPlaying(false)
            return prev
          }
          return prev + 1
        })
      }, Math.max(50, 500 / speed))
    } else {
      clearInterval(intervalRef.current)
    }
    return () => clearInterval(intervalRef.current)
  }, [playing, speed, points.length])

  const current = points[currentIdx]
  const traveled = points.slice(0, currentIdx + 1)
  const remaining = points.slice(currentIdx)

  const defaultCenter: [number, number] = current
    ? [current.latitude, current.longitude]
    : [20.5937, 78.9629]

  const selectedTrip = trips.find((t: any) => t.id === tripId)

  return (
    <div>
      <div style={{ marginBottom: 24 }}>
        <Title level={3} style={{ margin: 0 }}>Route Replay</Title>
        <Text type="secondary">Replay historical trip routes with full telemetry data</Text>
      </div>

      {/* Controls */}
      <Card style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)', marginBottom: 16 }}>
        <Row gutter={16} align="middle">
          <Col xs={24} sm={6}>
            <Select
              placeholder="Select Vehicle"
              style={{ width: '100%' }}
              options={vehicles.map((v: any) => ({ value: v.id, label: v.name }))}
              onChange={v => { setVehicleId(v); setTripId(null); setPoints([]) }}
            />
          </Col>
          <Col xs={24} sm={5}>
            <DatePicker
              style={{ width: '100%' }}
              value={date}
              onChange={d => d && setDate(d)}
            />
          </Col>
          <Col xs={24} sm={7}>
            <Select
              placeholder="Select Trip"
              style={{ width: '100%' }}
              disabled={!vehicleId || trips.length === 0}
              options={trips.map((t: any) => ({
                value: t.id,
                label: `${formatTime(t.start_timestamp, 'HH:mm', userTz)} - ${t.status === 'ongoing' ? 'Ongoing' : formatTime(t.end_timestamp, 'HH:mm', userTz)} (${(t.distance_m / 1000).toFixed(1)} km)`,
              }))}
              onChange={loadRoute}
            />
          </Col>
          <Col xs={24} sm={6}>
            <Text type="secondary" style={{ fontSize: 12 }}>
              {trips.length === 0 && vehicleId ? 'No trips on this date' : `${trips.length} trip(s) found`}
            </Text>
          </Col>
        </Row>
      </Card>

      {/* Trip stats */}
      {selectedTrip && points.length > 0 && (
        <Row gutter={[12, 12]} style={{ marginBottom: 12 }}>
          {[
            { title: 'Distance', value: `${(selectedTrip.distance_m / 1000).toFixed(1)} km` },
            { title: 'Duration', value: `${Math.floor(selectedTrip.duration_seconds / 60)} min` },
            { title: 'Max Speed', value: `${selectedTrip.max_speed_kmh} km/h` },
            { title: 'Avg Speed', value: `${Number(selectedTrip.avg_speed_kmh).toFixed(1)} km/h` },
            { title: 'Progress', value: `${currentIdx + 1}/${points.length}` },
            { title: 'Current Speed', value: current ? `${current.speed_kmh} km/h` : '-' },
          ].map(s => (
            <Col xs={12} sm={4} key={s.title}>
              <Card size="small" style={{ borderRadius: 8, border: 'none', boxShadow: '0 1px 4px rgba(0,0,0,0.06)', textAlign: 'center' }}>
                <Statistic title={s.title} value={s.value} valueStyle={{ fontSize: 16, color: '#667eea' }} />
              </Card>
            </Col>
          ))}
        </Row>
      )}

      {/* Map */}
      <Card
        style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)', overflow: 'hidden' }}
        styles={{ body: { padding: 0 } }}
      >
        <div style={{ height: 480, position: 'relative' }}>
          <MapOptionsPanel value={mapOptions} onChange={setMapOptions} />
          <MapContainer center={defaultCenter} zoom={13} style={{ height: '100%', width: '100%' }}>
            <TileLayer
              key={mapOptions.style}
              attribution={TILE_ATTRIBUTIONS[mapOptions.style]}
              url={TILE_URLS[mapOptions.style]}
            />
            <ReplayController position={current ? [current.latitude, current.longitude] : undefined} />

            {traveled.length > 1 && (
              <Polyline positions={traveled.map((p: any) => [p.latitude, p.longitude])} color="#52c41a" weight={4} />
            )}
            {remaining.length > 1 && (
              <Polyline positions={remaining.map((p: any) => [p.latitude, p.longitude])} color="#d9d9d9" weight={3} dashArray="6,4" />
            )}
            {current && (
              <Marker position={[current.latitude, current.longitude]} icon={carIcon(current.angle_deg || 0)} />
            )}
          </MapContainer>
        </div>

        {/* Playback controls */}
        {points.length > 0 && (
          <div style={{ padding: '16px 20px', borderTop: '1px solid #f0f0f0', background: '#fafafa' }}>
            <Slider
              value={currentIdx}
              min={0}
              max={points.length - 1}
              onChange={setCurrentIdx}
              tooltip={{ formatter: (v: any) => points[v] ? formatTime(points[v].timestamp, 'HH:mm:ss', userTz) : v }}
              style={{ marginBottom: 12 }}
            />
            <div style={{ display: 'flex', justifyContent: 'center', alignItems: 'center', gap: 16 }}>
              <Button icon={<StepBackwardOutlined />} onClick={() => { setCurrentIdx(0); setPlaying(false) }} />
              <Button
                type="primary"
                size="large"
                icon={playing ? <PauseCircleOutlined /> : <PlayCircleOutlined />}
                onClick={() => setPlaying(!playing)}
                style={{ background: '#667eea', border: 'none', minWidth: 100 }}
              >
                {playing ? 'Pause' : 'Play'}
              </Button>
              <Button icon={<StepForwardOutlined />} onClick={() => { setCurrentIdx(points.length - 1); setPlaying(false) }} />
              <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
                <Text style={{ fontSize: 12, color: '#666' }}>Speed:</Text>
                <Select
                  size="small"
                  value={speed}
                  onChange={setSpeed}
                  style={{ width: 70 }}
                  options={[
                    { value: 1, label: '1x' },
                    { value: 5, label: '5x' },
                    { value: 10, label: '10x' },
                    { value: 20, label: '20x' },
                    { value: 50, label: '50x' },
                  ]}
                />
              </div>
              {current && (
                <Tag color="blue">
                  {formatTime(current.timestamp, 'HH:mm:ss', userTz)} — {current.speed_kmh} km/h
                </Tag>
              )}
            </div>
          </div>
        )}

        {points.length === 0 && tripId && (
          <div style={{ padding: 32, textAlign: 'center' }}>
            <Text type="secondary">No telemetry data for this trip</Text>
          </div>
        )}
        {!tripId && (
          <div style={{ padding: 32, textAlign: 'center' }}>
            <Text type="secondary">Select a vehicle and trip to start replay</Text>
          </div>
        )}
      </Card>
    </div>
  )
}
