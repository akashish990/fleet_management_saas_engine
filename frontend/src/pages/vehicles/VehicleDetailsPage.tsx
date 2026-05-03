import { useEffect, useMemo, useRef, useState } from 'react'
import { useNavigate, useParams } from 'react-router-dom'
import { useQuery } from '@tanstack/react-query'
import { Button, Checkbox, DatePicker, Empty, Segmented, Slider, Spin, Typography } from 'antd'
import { ArrowLeftOutlined, BellOutlined, EnvironmentOutlined, FileTextOutlined, PauseCircleFilled, PlayCircleFilled, ShareAltOutlined, UpOutlined } from '@ant-design/icons'
import { MapContainer, Marker, Polyline, Popup, TileLayer, useMap } from 'react-leaflet'
import L from 'leaflet'
import { Dayjs } from 'dayjs'
import { dayjs, formatTime } from '../../utils/time'
import { useUserTimezone } from '../../store/authStore'
import { vehiclesAPI } from '../../api/endpoints'
import MapOptionsPanel, {
  DEFAULT_MAP_OPTIONS, MapOptions, TILE_ATTRIBUTIONS, TILE_URLS,
} from '../../components/common/MapOptionsPanel'

const { Text, Title } = Typography
const { RangePicker } = DatePicker

const VEHICLE_ICON_DIRS: Record<string, string> = {
  car: 'Cars',
  cars: 'Cars',
  truck: 'Truck',
  bus: 'Bus',
  van: 'Van',
  motorcycle: 'MoterCycle',
  motercycle: 'MoterCycle',
  trailer: 'Trailer',
}

const createVehicleIcon = (vehicleType = 'car', state = 'Moving', angle = 0, size = 34, label?: string) => {
  const folder = VEHICLE_ICON_DIRS[vehicleType.toLowerCase()] || VEHICLE_ICON_DIRS.car
  return L.divIcon({
    className: 'vehicle-detail-marker-shell',
    html: `
      <div class="vehicle-detail-marker">
        <img src="/VehicleIcons/${folder}/${state}.png" style="width:${size}px;height:auto;transform:rotate(${angle}deg)" />
        ${label ? `<span>${label}</span>` : ''}
      </div>
    `,
    iconSize: [92, size + 24],
    iconAnchor: [46, size / 2],
    popupAnchor: [0, -(size / 2 + 8)],
  })
}

const alertIcon = L.divIcon({
  className: 'vehicle-alert-marker',
  html: '<div>!</div>',
  iconSize: [24, 24],
  iconAnchor: [12, 12],
})

function FitBounds({ positions }: { positions: [number, number][] }) {
  const map = useMap()
  useEffect(() => {
    if (!positions.length) return
    setTimeout(() => {
      if (positions.length === 1) {
        map.setView(positions[0], 14)
      } else {
        map.fitBounds(L.latLngBounds(positions), { padding: [70, 70], maxZoom: 14 })
      }
    }, 0)
  }, [map, positions])
  return null
}

function FollowPlayback({ point, enabled }: { point?: any; enabled: boolean }) {
  const map = useMap()
  useEffect(() => {
    if (!enabled || !point?.latitude || !point?.longitude) return
    map.panTo([Number(point.latitude), Number(point.longitude)], { animate: true, duration: 0.25 })
  }, [enabled, map, point])
  return null
}

function formatDuration(seconds?: number) {
  const total = Math.max(0, Math.floor(seconds || 0))
  const days = Math.floor(total / 86400)
  const hours = Math.floor((total % 86400) / 3600)
  const mins = Math.floor((total % 3600) / 60)
  if (days) return `${days}d : ${hours}h : ${mins}m`
  if (hours) return `${hours}h : ${mins}m`
  return `${mins}m`
}

function getLiveStatus(vehicle: any) {
  const pos = vehicle?.last_position
  if (!pos?.timestamp || dayjs().diff(dayjs(pos.timestamp), 'minute') > 5) return { label: 'Device Offline', color: '#FF2D4D', iconState: 'Offline' }
  if (pos.ignition && pos.movement) return { label: 'Running', color: '#16A34A', iconState: 'Moving' }
  if (pos.ignition) return { label: 'Idle', color: '#F59E0B', iconState: 'Idel' }
  return { label: 'Stopped', color: '#EF4444', iconState: 'Stopped' }
}

function formatCoords(point: any) {
  if (!point?.latitude || !point?.longitude) return 'Coordinates unavailable'
  return `${Number(point.latitude).toFixed(6)}, ${Number(point.longitude).toFixed(6)}`
}

function vehicleTitle(vehicle: any) {
  return vehicle?.registration_number || vehicle?.name || 'Vehicle'
}

function haversineKm(a: any, b: any) {
  if (!a || !b) return 0
  const toRad = (value: number) => (value * Math.PI) / 180
  const lat1 = Number(a.latitude)
  const lon1 = Number(a.longitude)
  const lat2 = Number(b.latitude)
  const lon2 = Number(b.longitude)
  const dLat = toRad(lat2 - lat1)
  const dLon = toRad(lon2 - lon1)
  const rLat1 = toRad(lat1)
  const rLat2 = toRad(lat2)
  const h = Math.sin(dLat / 2) ** 2 + Math.cos(rLat1) * Math.cos(rLat2) * Math.sin(dLon / 2) ** 2
  return 6371 * 2 * Math.atan2(Math.sqrt(h), Math.sqrt(1 - h))
}

function pointState(point: any) {
  if ((point?.speed_kmh || 0) > 2 || point?.movement) return 'moving'
  if (point?.ignition) return 'idle'
  return 'stopped'
}

export default function VehicleDetailsPage() {
  const { id } = useParams()
  const navigate = useNavigate()
  const userTz = useUserTimezone()
  const vehicleId = Number(id)
  const [tab, setTab] = useState<'live' | 'history'>('live')
  const [mapOptions, setMapOptions] = useState<MapOptions>(DEFAULT_MAP_OPTIONS)
  const [range, setRange] = useState<[Dayjs, Dayjs]>([dayjs().subtract(3, 'day'), dayjs()])
  const [showAlerts, setShowAlerts] = useState(true)
  const [showStops, setShowStops] = useState(true)
  const [historyFilter, setHistoryFilter] = useState<'all' | 'movements' | 'stoppages' | 'alerts'>('all')
  const [isPlaying, setIsPlaying] = useState(false)
  const [playbackIndex, setPlaybackIndex] = useState(0)
  const [playbackSpeed, setPlaybackSpeed] = useState(1)
  const detailScrollRef = useRef<HTMLDivElement | null>(null)

  const { data: vehicleRes, isLoading: vehicleLoading } = useQuery({
    queryKey: ['vehicle-detail-live', vehicleId],
    queryFn: () => vehiclesAPI.get(vehicleId),
    enabled: !!vehicleId,
    refetchInterval: tab === 'live' ? 3000 : false,
  })

  const { data: historyRes, isFetching: historyLoading } = useQuery({
    queryKey: ['vehicle-detail-history', vehicleId, range[0].toISOString(), range[1].toISOString()],
    queryFn: () => vehiclesAPI.getHistory(vehicleId, {
      from: range[0].toISOString(),
      to: range[1].toISOString(),
      limit: 10000,
    }),
    enabled: !!vehicleId && tab === 'history',
  })

  const vehicle = historyRes?.data?.vehicle || vehicleRes?.data
  const liveStatus = getLiveStatus(vehicle)
  const livePoint = vehicle?.last_position
  const history = historyRes?.data || {}
  const points = (history.points || []).filter((p: any) => p.latitude && p.longitude)
  const alerts = (history.alerts || []).filter((a: any) => a.latitude && a.longitude)
  const summary = history.summary || {}

  const routePositions: [number, number][] = points.map((p: any) => [Number(p.latitude), Number(p.longitude)])
  const livePosition: [number, number] | undefined = livePoint?.latitude && livePoint?.longitude
    ? [Number(livePoint.latitude), Number(livePoint.longitude)]
    : undefined
  const mapPositions = tab === 'history' ? routePositions : livePosition ? [livePosition] : []
  const mapCenter: [number, number] = mapPositions[0] || [20.5937, 78.9629]
  const latestHistoryPoint = points[points.length - 1]
  const playbackPoint = points[Math.min(playbackIndex, Math.max(points.length - 1, 0))]

  useEffect(() => {
    setPlaybackIndex(0)
    setIsPlaying(false)
  }, [vehicleId, range[0], range[1], points.length])

  useEffect(() => {
    if (!isPlaying || points.length < 2) return undefined
    const interval = window.setInterval(() => {
      setPlaybackIndex((current) => {
        if (current >= points.length - 1) {
          window.clearInterval(interval)
          setIsPlaying(false)
          return points.length - 1
        }
        return current + 1
      })
    }, Math.max(45, 350 / playbackSpeed))
    return () => window.clearInterval(interval)
  }, [isPlaying, playbackSpeed, points.length])

  const derived = useMemo(() => {
    const movementRows: any[] = []
    const stoppageRows: any[] = []
    const alertRows: any[] = []
    let current: any = null

    const closeSegment = (endPoint: any) => {
      if (!current || !endPoint) return
      const durationSeconds = Math.max(0, dayjs(endPoint.timestamp).diff(dayjs(current.start.timestamp), 'second'))
      const distanceKm = current.points.reduce((sum: number, point: any, index: number) => (
        index === 0 ? sum : sum + haversineKm(current.points[index - 1], point)
      ), 0)
      const row = {
        type: current.type,
        title: current.type === 'movement' ? 'Movement' : current.type === 'idle' ? 'Idle stoppage' : 'Stopped',
        point: current.start,
        endPoint,
        time: current.start.timestamp,
        endTime: endPoint.timestamp,
        durationSeconds,
        distanceKm,
        maxSpeed: Math.max(...current.points.map((p: any) => Number(p.speed_kmh || 0))),
        avgSpeed: current.points.reduce((sum: number, p: any) => sum + Number(p.speed_kmh || 0), 0) / Math.max(current.points.length, 1),
      }
      if (current.type === 'movement') {
        movementRows.push(row)
      } else if (durationSeconds >= (showStops ? 600 : 0)) {
        stoppageRows.push(row)
      }
    }

    points.forEach((point: any, index: number) => {
      const speed = Number(point.speed_kmh || 0)
      if (speed >= 140) {
        alertRows.push({
          type: 'alert',
          title: 'High Speed',
          point,
          time: point.timestamp,
          speed,
          message: `Speed ${speed} km/h at ${formatCoords(point)}`,
        })
      }

      const state = pointState(point)
      const type = state === 'moving' ? 'movement' : state === 'idle' ? 'idle' : 'stoppage'
      if (!current) {
        current = { type, start: point, points: [point] }
        return
      }
      if (current.type !== type) {
        closeSegment(points[index - 1])
        current = { type, start: point, points: [point] }
        return
      }
      current.points.push(point)
    })
    if (current && points.length) closeSegment(points[points.length - 1])

    return { movementRows, stoppageRows, alertRows }
  }, [points, showStops])

  const events = useMemo(() => {
    const rows: any[] = []
    if (historyFilter === 'all' && points[0]) rows.push({ type: 'start', title: 'Start location', point: points[0], time: points[0].timestamp })
    if (historyFilter === 'all' || historyFilter === 'movements') rows.push(...derived.movementRows)
    if ((historyFilter === 'all' || historyFilter === 'stoppages') && showStops) rows.push(...derived.stoppageRows)
    if ((historyFilter === 'all' || historyFilter === 'alerts') && showAlerts) rows.push(...derived.alertRows)
    alerts.forEach((alert: any) => {
      if ((historyFilter === 'all' || historyFilter === 'alerts') && showAlerts) {
        rows.push({ type: 'alert', title: alert.title || alert.alert_type, message: alert.message, point: alert, time: alert.triggered_at, speed: alert.value })
      }
    })
    if (historyFilter === 'all' && points.length > 1) rows.push({ type: 'end', title: 'End location', point: points[points.length - 1], time: points[points.length - 1].timestamp })
    return rows.sort((a, b) => dayjs(a.time).valueOf() - dayjs(b.time).valueOf())
  }, [alerts, derived, historyFilter, points, showAlerts, showStops])

  const eventCounts = {
    all: (points.length > 0 ? 1 : 0) + derived.movementRows.length + (showStops ? derived.stoppageRows.length : 0) + (showAlerts ? derived.alertRows.length + alerts.length : 0) + (points.length > 1 ? 1 : 0),
    movements: derived.movementRows.length,
    stoppages: derived.stoppageRows.length,
    alerts: derived.alertRows.length + alerts.length,
  }
  const visibleAlertMarkers = historyFilter === 'alerts' && showAlerts ? derived.alertRows.slice(0, 500) : []

  if (vehicleLoading && !vehicle) {
    return <div style={{ minHeight: '60vh', display: 'grid', placeItems: 'center' }}><Spin size="large" /></div>
  }

  return (
    <div style={{ height: 'calc(100vh - 104px)', display: 'flex', margin: '-12px -12px 0', background: '#F8FBFE', minHeight: 0 }}>
      <aside style={{ width: 470, flexShrink: 0, background: '#fff', borderRight: '1px solid #D9E4EF', display: 'flex', flexDirection: 'column', overflow: 'hidden', minHeight: 0 }}>
        <div style={{ padding: '14px 22px 8px', borderBottom: '1px solid #DDE8F2', background: '#F8FBFE' }}>
          <Text style={{ display: 'block', color: '#365B8A', fontSize: 16 }}>Vehicles</Text>
          <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
            <Title level={3} style={{ margin: 0, color: '#061949', fontSize: 24, fontWeight: 800 }}>Vehicle Details</Title>
            <Button type="text" icon={<ArrowLeftOutlined />} onClick={() => navigate(-1)} />
          </div>
        </div>

        <div style={{ padding: '20px 30px 0' }}>
          <Title level={3} style={{ margin: 0, color: '#1C1F27', fontSize: 24 }}>{vehicleTitle(vehicle)}</Title>
        </div>

        <Segmented
          block
          size="large"
          value={tab}
          onChange={(value) => setTab(value as 'live' | 'history')}
          options={[
            { label: 'Live', value: 'live' },
            { label: 'History', value: 'history' },
          ]}
          style={{ margin: '22px 0 0', borderRadius: 0, background: '#fff', borderBottom: '1px solid #DDE8F2' }}
        />

        <div ref={detailScrollRef} style={{ flex: 1, overflowY: 'auto', minHeight: 0, position: 'relative', overscrollBehavior: 'contain' }}>
          {tab === 'live' ? (
          <div>
            <section style={{ padding: '22px 30px' }}>
              <div style={{ display: 'flex', alignItems: 'center', gap: 9, marginBottom: 14 }}>
                <span style={{ width: 12, height: 12, borderRadius: '50%', border: `2px solid ${liveStatus.color}` }} />
                <Text style={{ color: liveStatus.color, fontSize: 18, fontWeight: 700 }}>
                  {liveStatus.label}{livePoint?.timestamp ? `: ${formatDuration(dayjs().diff(dayjs(livePoint.timestamp), 'second'))}` : ''}
                </Text>
              </div>
              <div style={{ display: 'flex', gap: 10, alignItems: 'flex-start', marginBottom: 10 }}>
                <EnvironmentOutlined style={{ color: '#63748A', fontSize: 18, marginTop: 3 }} />
                <Text strong style={{ fontSize: 15 }}>{livePoint?.address || formatCoords(livePoint)}</Text>
              </div>
              <div style={{ display: 'flex', gap: 10, alignItems: 'center', color: '#344256' }}>
                <ShareAltOutlined />
                <Text>{vehicle?.driver_name || 'Not Assigned'}</Text>
              </div>

              <div style={{ display: 'flex', gap: 10, marginTop: 22 }}>
                {[
                  ['GPS Satellites', livePoint?.satellites ?? 0],
                  ['Ignition', livePoint?.ignition ? 'ON' : 'OFF'],
                  ['Speed', `${livePoint?.speed_kmh || 0} km/h`],
                ].map(([label, value]) => (
                  <div key={label} style={{ flex: 1, minHeight: 74, border: '1px solid #D5E4F3', borderRadius: 8, display: 'grid', placeItems: 'center', textAlign: 'center', padding: 8 }}>
                    <div>
                      <Text strong style={{ display: 'block', color: '#071B4A' }}>{value}</Text>
                      <Text style={{ color: '#071B4A', fontSize: 13 }}>{label}</Text>
                    </div>
                  </div>
                ))}
              </div>
            </section>

            <section style={{ display: 'flex', gap: 20, padding: '16px 30px', background: '#F0F0F0' }}>
              <Button icon={<ShareAltOutlined />} />
              <Button icon={<FileTextOutlined />} />
            </section>

            {[
              ['Last 1 hour Overview', { travel: '0m', distance: '0 km', stopped: livePoint?.movement ? '0m' : formatDuration(3600) }],
              ["Today's Overview", { travel: '0m', distance: `${vehicle?.distance_today_km || 0} km`, stopped: '0m' }],
            ].map(([title, data]: any) => (
              <section key={title} style={{ padding: '22px 30px', borderBottom: '1px solid #E7EEF6' }}>
                <Text strong style={{ display: 'block', marginBottom: 22, fontSize: 15 }}>{title}</Text>
                <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr 1fr', textAlign: 'center' }}>
                  <div><Text>Travel Time</Text><Text strong style={{ display: 'block', fontSize: 18 }}>{data.travel}</Text></div>
                  <div><Text>Distance</Text><Text strong style={{ display: 'block', fontSize: 18 }}>{data.distance}</Text></div>
                  <div><Text>Stopped Time</Text><Text strong style={{ display: 'block', fontSize: 18 }}>{data.stopped}</Text></div>
                </div>
              </section>
            ))}
          </div>
        ) : (
          <div style={{ display: 'flex', flexDirection: 'column', minHeight: 0 }}>
            <div style={{ padding: '16px 20px', display: 'flex', gap: 12, borderBottom: '1px solid #E7EEF6' }}>
              <RangePicker
                showTime
                value={range}
                format="DD-MM-YYYY hh:mm A"
                onChange={(value) => {
                  if (value?.[0] && value?.[1]) setRange([value[0], value[1]])
                }}
                style={{ flex: 1, height: 42 }}
              />
              <Button icon={<EnvironmentOutlined />} style={{ height: 42 }} loading={historyLoading} />
            </div>

            <section style={{ padding: '18px 22px 10px', borderBottom: '1px solid #E7EEF6' }}>
              <div style={{ display: 'grid', gridTemplateColumns: '1fr auto', gap: 12, alignItems: 'center', marginBottom: 14 }}>
                <div style={{ display: 'grid', gap: 18 }}>
                  <div><span className="detail-dot" /> <Text strong>Home</Text></div>
                  <div><span className="detail-pin" /> <Text strong ellipsis>{livePoint?.address || 'Location address unavailable'}</Text></div>
                </div>
                <div style={{ textAlign: 'right', color: '#6B7280', fontSize: 13 }}>
                  <div>{range[0].format('MMM DD, hh:mm A')}</div>
                  <div style={{ marginTop: 28 }}>{range[1].format('MMM DD, hh:mm A')}</div>
                </div>
              </div>
              <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr 1fr', textAlign: 'center', margin: '12px -22px 0', borderTop: '1px solid #EDF2F7' }}>
                <div style={{ padding: 14 }}><Text>Travel Time</Text><Text strong style={{ display: 'block', fontSize: 18 }}>{formatDuration(summary.travel_seconds)}</Text></div>
                <div style={{ padding: 14, borderLeft: '1px solid #EDF2F7', borderRight: '1px solid #EDF2F7' }}><Text>Distance</Text><Text strong style={{ display: 'block', fontSize: 18 }}>{summary.distance_km || 0} km</Text></div>
                <div style={{ padding: 14 }}><Text>Stopped Time</Text><Text strong style={{ display: 'block', fontSize: 18 }}>{formatDuration(summary.stopped_seconds)}</Text><Text style={{ fontSize: 12 }}>Idle: {formatDuration(summary.idle_seconds)}</Text></div>
              </div>
            </section>

            <div style={{ display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', borderBottom: '1px solid #E7EEF6' }}>
              {[
                { key: 'all', label: 'All', count: eventCounts.all },
                { key: 'movements', label: 'Movements', count: eventCounts.movements },
                { key: 'stoppages', label: 'Stoppages', count: eventCounts.stoppages },
                { key: 'alerts', label: 'Alerts', count: eventCounts.alerts },
              ].map((item: any) => (
                <button
                  type="button"
                  key={item.key}
                  onClick={() => setHistoryFilter(item.key)}
                  style={{
                    padding: '12px 0 10px',
                    border: 0,
                    borderBottom: historyFilter === item.key ? '3px solid #32B4C4' : '3px solid transparent',
                    background: '#fff',
                    color: historyFilter === item.key ? '#22A9BA' : '#1F2937',
                    fontSize: 15,
                    cursor: 'pointer',
                    position: 'relative',
                    zIndex: 2,
                  }}
                >
                  <span style={{ display: 'block', fontWeight: 650 }}>{item.label}</span>
                  <span style={{ display: 'block', fontSize: 11, color: '#64748B', marginTop: 2 }}>{item.count}</span>
                </button>
              ))}
            </div>

            <div style={{ padding: '12px 16px', display: 'flex', gap: 28, borderBottom: '1px solid #E7EEF6' }}>
              <Checkbox checked={showStops} onChange={(e) => setShowStops(e.target.checked)}>Stoppages greater than 10 Minute</Checkbox>
              <Checkbox checked={showAlerts} onChange={(e) => setShowAlerts(e.target.checked)}>Show Alerts</Checkbox>
            </div>

            <div>
              {historyLoading && <div style={{ padding: 18 }}><Spin /> <Text style={{ marginLeft: 8 }}>Loading history</Text></div>}
              {!historyLoading && events.length === 0 && <Empty description="No route details found for this filter" style={{ marginTop: 40 }} />}
              {events.map((event, index) => {
                const isAlert = event.type === 'alert'
                const isMove = event.type === 'movement'
                const isStop = event.type === 'stoppage' || event.type === 'idle'
                return (
                  <div key={`${event.type}-${index}-${event.time}`} style={{ padding: '14px 16px', borderBottom: '1px solid #EDF2F7', background: isAlert ? '#FFF7F8' : '#fff' }}>
                    <div style={{ display: 'flex', justifyContent: 'space-between', gap: 12 }}>
                      <Text strong style={{ fontSize: 15, color: isAlert ? '#D72545' : isStop ? '#B45309' : '#1F2937' }}>
                        {isAlert && <BellOutlined style={{ marginRight: 8 }} />}
                        {event.title}
                      </Text>
                      <Text style={{ color: '#475569', fontSize: 13, whiteSpace: 'nowrap' }}>
                        {formatTime(event.time, 'MMM DD, HH:mm', userTz)}
                      </Text>
                    </div>
                    <div style={{ display: 'flex', gap: 10, marginTop: 9 }}>
                      <EnvironmentOutlined style={{ color: isAlert ? '#F43F5E' : isStop ? '#F59E0B' : '#37B4C5', marginTop: 3 }} />
                      <Text style={{ color: '#475569', fontSize: 13, lineHeight: 1.45 }}>
                        {event.message || formatCoords(event.point)}
                      </Text>
                    </div>
                    {(isMove || isStop) && (
                      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr 1fr', gap: 8, marginTop: 10 }}>
                        <div><Text type="secondary" style={{ fontSize: 11 }}>Duration</Text><Text strong style={{ display: 'block' }}>{formatDuration(event.durationSeconds)}</Text></div>
                        <div><Text type="secondary" style={{ fontSize: 11 }}>Distance</Text><Text strong style={{ display: 'block' }}>{(event.distanceKm || 0).toFixed(2)} km</Text></div>
                        <div><Text type="secondary" style={{ fontSize: 11 }}>{isMove ? 'Max speed' : 'Speed'}</Text><Text strong style={{ display: 'block' }}>{Math.round(event.maxSpeed || 0)} km/h</Text></div>
                      </div>
                    )}
                    {isAlert && (
                      <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 8, marginTop: 10 }}>
                        <div><Text type="secondary" style={{ fontSize: 11 }}>Speed</Text><Text strong style={{ display: 'block', color: '#D72545' }}>{Math.round(event.speed || 0)} km/h</Text></div>
                        <div><Text type="secondary" style={{ fontSize: 11 }}>Coordinates</Text><Text strong style={{ display: 'block', fontSize: 12 }}>{formatCoords(event.point)}</Text></div>
                      </div>
                    )}
                    {event.endTime && (
                      <Text type="secondary" style={{ display: 'block', marginTop: 8, fontSize: 12 }}>
                        Until {formatTime(event.endTime, 'MMM DD, HH:mm', userTz)}
                      </Text>
                    )}
                  </div>
                )
              })}
            </div>
          </div>
        )}
          {tab === 'history' && (
            <button
              type="button"
              onClick={() => detailScrollRef.current?.scrollTo({ top: 0, behavior: 'smooth' })}
              title="Back to top"
              aria-label="Back to top"
              style={{
                position: 'sticky',
                bottom: 14,
                marginLeft: 'auto',
                marginRight: 14,
                marginBottom: 14,
                width: 34,
                height: 34,
                border: '1px solid #D5E4F3',
                borderRadius: 8,
                background: '#fff',
                boxShadow: '0 8px 18px rgba(15, 23, 42, 0.14)',
                display: 'grid',
                placeItems: 'center',
                cursor: 'pointer',
                zIndex: 5,
              }}
            >
              <UpOutlined />
            </button>
          )}
        </div>
      </aside>

      <main style={{ flex: 1, position: 'relative', minWidth: 0 }}>
        <MapOptionsPanel value={mapOptions} onChange={setMapOptions} />
        <MapContainer center={mapCenter} zoom={mapPositions.length ? 13 : 5} style={{ width: '100%', height: '100%' }}>
          <TileLayer attribution={TILE_ATTRIBUTIONS[mapOptions.style]} url={TILE_URLS[mapOptions.style]} />
          <FitBounds positions={mapPositions} />
          <FollowPlayback point={playbackPoint} enabled={tab === 'history' && isPlaying} />
          {tab === 'history' && routePositions.length > 1 && (
            <Polyline positions={routePositions} color="#2B8FDB" weight={6} opacity={0.82} />
          )}
          {tab === 'history' && points[0] && (
            <Marker position={[points[0].latitude, points[0].longitude]} icon={createVehicleIcon(vehicle?.vehicle_type, 'Stopped', points[0].angle_deg, mapOptions.iconSize, 'Start')} />
          )}
          {tab === 'history' && playbackPoint && (
            <Marker
              position={[playbackPoint.latitude, playbackPoint.longitude]}
              icon={createVehicleIcon(
                vehicle?.vehicle_type,
                pointState(playbackPoint) === 'moving' ? 'Moving' : pointState(playbackPoint) === 'idle' ? 'Idel' : 'Stopped',
                playbackPoint.angle_deg,
                mapOptions.iconSize,
                vehicleTitle(vehicle),
              )}
            >
              <Popup>
                <strong>{vehicleTitle(vehicle)}</strong><br />
                {formatTime(playbackPoint.timestamp, 'DD MMM YYYY, HH:mm:ss', userTz)}<br />
                Speed: {playbackPoint.speed_kmh || 0} km/h<br />
                {formatCoords(playbackPoint)}
              </Popup>
            </Marker>
          )}
          {tab === 'history' && visibleAlertMarkers.map((alert: any, index: number) => (
            <Marker key={`derived-alert-${index}-${alert.time}`} position={[alert.point.latitude, alert.point.longitude]} icon={alertIcon}>
              <Popup><strong>{alert.title}</strong><br />Speed: {alert.speed} km/h<br />{formatTime(alert.time, 'DD MMM YYYY, HH:mm', userTz)}<br />{formatCoords(alert.point)}</Popup>
            </Marker>
          ))}
          {tab === 'history' && showAlerts && alerts.map((alert: any) => (
            <Marker key={alert.id} position={[alert.latitude, alert.longitude]} icon={alertIcon}>
              <Popup><strong>{alert.title}</strong><br />{alert.message}<br />{formatTime(alert.triggered_at, 'DD MMM YYYY, HH:mm', userTz)}</Popup>
            </Marker>
          ))}
          {tab === 'live' && livePosition && (
            <Marker position={livePosition} icon={createVehicleIcon(vehicle?.vehicle_type, liveStatus.iconState, livePoint?.angle_deg || 0, mapOptions.iconSize, vehicleTitle(vehicle))}>
              <Popup>
                <strong>{vehicleTitle(vehicle)}</strong><br />
                {liveStatus.label}<br />
                {formatCoords(livePoint)}
              </Popup>
            </Marker>
          )}
        </MapContainer>

        {tab === 'history' && (
          <div style={{ position: 'absolute', left: '50%', bottom: 28, transform: 'translateX(-50%)', zIndex: 500, width: 720, maxWidth: '84%', minHeight: 76, borderRadius: 14, background: 'rgba(255,255,255,0.96)', boxShadow: '0 14px 32px rgba(15,23,42,0.18)', display: 'flex', alignItems: 'center', gap: 18, padding: '12px 24px' }}>
            <button
              onClick={() => setIsPlaying((value) => !value)}
              disabled={points.length < 2}
              style={{ border: 0, background: 'transparent', color: '#32B4C4', fontSize: 42, lineHeight: 1, cursor: points.length < 2 ? 'not-allowed' : 'pointer', display: 'grid', placeItems: 'center' }}
              title={isPlaying ? 'Pause replay' : 'Play replay'}
            >
              {isPlaying ? <PauseCircleFilled /> : <PlayCircleFilled />}
            </button>
            <div style={{ flex: 1 }}>
              <Slider
                min={0}
                max={Math.max(points.length - 1, 0)}
                value={playbackIndex}
                onChange={(value) => {
                  setIsPlaying(false)
                  setPlaybackIndex(Number(value))
                }}
                tooltip={{ formatter: (value) => points[value || 0] ? formatTime(points[value || 0].timestamp, 'HH:mm:ss', userTz) : '' }}
              />
              <div style={{ display: 'flex', justifyContent: 'space-between', marginTop: -6 }}>
                <Text style={{ fontSize: 11, color: '#64748B' }}>{playbackPoint ? formatTime(playbackPoint.timestamp, 'DD MMM, HH:mm:ss', userTz) : 'No point'}</Text>
                <Text style={{ fontSize: 11, color: '#64748B' }}>{playbackPoint ? `${playbackPoint.speed_kmh || 0} km/h` : ''}</Text>
              </div>
            </div>
            <Segmented
              size="small"
              options={[
                { label: '1x', value: 1 },
                { label: '2x', value: 2 },
                { label: '5x', value: 5 },
                { label: '10x', value: 10 },
              ]}
              value={playbackSpeed}
              onChange={(value) => setPlaybackSpeed(Number(value))}
            />
          </div>
        )}
      </main>

      <style>{`
        .ant-segmented-item-selected {
          color: #20A9BA !important;
          box-shadow: inset 0 -2px 0 #32B4C4 !important;
        }
        .vehicle-detail-marker { display:flex; flex-direction:column; align-items:center; line-height:0; }
        .vehicle-detail-marker img { display:block; filter: drop-shadow(0 8px 14px rgba(15,23,42,0.25)); transform-origin:center; object-fit:contain; }
        .vehicle-detail-marker span { margin-top:2px; padding:2px 6px; border-radius:6px; background:#fff; color:#0F172A; font-size:10px; font-weight:800; line-height:1; box-shadow:0 6px 14px rgba(15,23,42,0.16); }
        .vehicle-alert-marker div { width:24px; height:24px; display:grid; place-items:center; border-radius:999px; background:#EF4444; color:#fff; font-weight:900; border:2px solid #fff; box-shadow:0 6px 16px rgba(239,68,68,0.35); }
        .detail-dot, .detail-pin { display:inline-block; width:14px; height:14px; border-radius:999px; background:#38B7C4; margin-right:10px; vertical-align:-2px; }
        .detail-pin { background:#38B7C4; position:relative; }
      `}</style>
    </div>
  )
}
