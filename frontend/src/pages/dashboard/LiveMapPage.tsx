import { useState, useEffect, useRef } from 'react'
import { useNavigate } from 'react-router-dom'
import { Typography, Tag, Input, Modal } from 'antd'
import { MapContainer, TileLayer, Marker, Popup, useMap, Polyline } from 'react-leaflet'
import L from 'leaflet'
import { useQuery } from '@tanstack/react-query'
import { dashboardAPI, tripsAPI } from '../../api/endpoints'
import { ReloadOutlined, SearchOutlined, EnvironmentOutlined, CarOutlined, CloseCircleFilled, RightOutlined } from '@ant-design/icons'
import { dayjs, formatTime } from '../../utils/time'
import { useUserTimezone } from '../../store/authStore'
import MapOptionsPanel, {
  DEFAULT_MAP_OPTIONS, MapOptions, TILE_URLS, TILE_ATTRIBUTIONS,
} from '../../components/common/MapOptionsPanel'

const { Title, Text } = Typography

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

const VEHICLE_ICON_STATES = {
  moving: 'Moving',
  idle: 'Idle',
  stopped: 'Stopped',
  immobilize: 'Immobilize',
  lowgps: 'LowGPS',
  offline: 'Offline',
} as const

delete (L.Icon.Default.prototype as any)._getIconUrl
L.Icon.Default.mergeOptions({
  iconRetinaUrl: 'https://unpkg.com/leaflet@1.9.4/dist/images/marker-icon-2x.png',
  iconUrl: 'https://unpkg.com/leaflet@1.9.4/dist/images/marker-icon.png',
  shadowUrl: 'https://unpkg.com/leaflet@1.9.4/dist/images/marker-shadow.png',
})

const createVehicleIcon = (
  vehicleType: string | undefined, state: string,
  angle: number = 0, size: number = 30, label?: string,
) => {
  const labelHtml = label
    ? `<div class="fleet-marker-label">${label}</div>`
    : ''
  const type = (vehicleType || 'car').toLowerCase()
  const folder = VEHICLE_ICON_DIRS[type] || VEHICLE_ICON_DIRS.car
  const stateFile = `${state}.png`
  const iconUrl = `/VehicleIcons/${folder}/${stateFile}`
  const imageSize = Math.max(18, size)
  return L.divIcon({
    html: `<div class="fleet-marker"><img class="fleet-marker-img" src="${iconUrl}" style="width:${imageSize}px;height:auto;transform:rotate(${angle}deg);" />${labelHtml}</div>`,
    className: 'fleet-marker-shell',
    iconSize: [Math.max(imageSize + 42, 92), imageSize + (label ? 22 : 0)],
    iconAnchor: [Math.max(imageSize + 42, 92) / 2, imageSize / 2],
    popupAnchor: [0, -(imageSize / 2 + 6)],
  })
}

function MapController({ center }: { center?: [number, number] }) {
  const map = useMap()
  useEffect(() => {
    if (center) map.flyTo(center, 16, { animate: true, duration: 1 })
  }, [center, map])
  return null
}

function FleetBounds({ positions, disabled }: { positions: [number, number][], disabled: boolean }) {
  const map = useMap()
  const lastFitKey = useRef('')
  useEffect(() => {
    if (disabled || positions.length === 0) return
    const fitKey = positions.map(([lat, lng]) => `${lat.toFixed(1)},${lng.toFixed(1)}`).join('|')
    if (fitKey === lastFitKey.current) return
    lastFitKey.current = fitKey
    if (positions.length === 1) {
      map.setView(positions[0], 13)
      return
    }
    map.fitBounds(L.latLngBounds(positions), {
      paddingTopLeft: [28, 28],
      paddingBottomRight: [28, 28],
      maxZoom: 12,
      animate: true,
      duration: 0.6,
    })
  }, [positions, disabled, map])
  return null
}

const STATUS_CONFIG = {
  running: { label: 'Running', fill: '#10B981', bg: '#D1FAE5', text: '#065F46', tagColor: 'success' as const },
  idle:    { label: 'Idle',    fill: '#F59E0B', bg: '#FEF3C7', text: '#92400E', tagColor: 'warning' as const },
  stopped: { label: 'Stopped', fill: '#EF4444', bg: '#FEE2E2', text: '#991B1B', tagColor: 'error' as const },
}

function getStatus(v: any) {
  if (!v?.last_seen || dayjs().diff(dayjs(v.last_seen), 'minute') > 5) {
    return STATUS_CONFIG.stopped
  }
  if (v?.ignition && v?.movement) return STATUS_CONFIG.running
  if (v?.ignition) return STATUS_CONFIG.idle
  return STATUS_CONFIG.stopped
}

function getVehicleIconState(v: any) {
  if (!v?.last_seen || dayjs().diff(dayjs(v.last_seen), 'minute') > 5) return VEHICLE_ICON_STATES.offline
  if (v?.status === 'maintenance' || v?.status === 'decommissioned') return VEHICLE_ICON_STATES.immobilize
  if ((v?.satellites || 0) > 0 && (v?.satellites || 0) < 4) return VEHICLE_ICON_STATES.lowgps
  if (v?.ignition && v?.movement) return VEHICLE_ICON_STATES.moving
  if (v?.ignition && !v?.movement) return VEHICLE_ICON_STATES.idle
  return VEHICLE_ICON_STATES.stopped
}

function formatStatusAge(v: any) {
  const st = getStatus(v)
  if (!v?.last_seen) return `${st.label}: no recent data`
  const minutes = Math.max(0, dayjs().diff(dayjs(v.last_seen), 'minute'))
  if (minutes < 1) return `${st.label}: just now`
  if (minutes < 60) return `${st.label}: ${minutes} min`
  const hours = Math.floor(minutes / 60)
  const mins = minutes % 60
  if (hours < 24) return `${st.label}: ${hours} hr${hours > 1 ? 's' : ''}${mins ? ` ${mins} min` : ''}`
  const days = Math.floor(hours / 24)
  const remHours = hours % 24
  return `${st.label}: ${days} day${days > 1 ? 's' : ''}${remHours ? ` ${remHours} hrs` : ''}`
}

function formatCoordinates(v: any) {
  if (!v?.latitude || !v?.longitude) return 'Coordinates unavailable'
  return `${Number(v.latitude).toFixed(6)}, ${Number(v.longitude).toFixed(6)}`
}

function formatAddress(v: any) {
  return v?.address?.trim() || `Near ${formatCoordinates(v)}`
}

function metricValue(value: any, fallback: any = 'N/A') {
  return value === undefined || value === null || value === '' ? fallback : value
}

function toFiniteNumber(value: any): number | null {
  if (value === undefined || value === null || value === '') return null
  const numeric = Number(value)
  return Number.isFinite(numeric) ? numeric : null
}

function formatFuelLevel(vehicle: any) {
  const fuel = toFiniteNumber(vehicle?.fuelLevelPct ?? vehicle?.fuel_level_pct)
  if (fuel === null || fuel < 0) return 'N/A'
  return `${Math.round(fuel)}%`
}

function formatVehicleBatteryVoltage(vehicle: any) {
  const voltage = toFiniteNumber(vehicle?.vehicleBatteryVoltage ?? vehicle?.vehicle_battery_voltage)
  if (voltage === null) return 'N/A'
  return `${voltage.toFixed(1)} V`
}

function formatLastUpdate(vehicle: any, userTz: string) {
  if (vehicle?.lastUpdateDisplay) {
    return vehicle.timezone ? `${vehicle.lastUpdateDisplay} (${vehicle.timezone})` : vehicle.lastUpdateDisplay
  }
  return vehicle?.last_seen ? formatTime(vehicle.last_seen, 'DD MMM YYYY, HH:mm:ss', userTz) : 'N/A'
}

export default function LiveMapPage() {
  const navigate = useNavigate()
  const userTz = useUserTimezone()
  const [selectedVehicle, setSelectedVehicle] = useState<any>(null)
  const [drawerOpen, setDrawerOpen] = useState(false)
  const [filterStatus, setFilterStatus] = useState('all')
  const [search, setSearch] = useState('')
  const [flyTo, setFlyTo] = useState<[number, number] | undefined>()
  const [routePoints, setRoutePoints] = useState<[number, number][]>([])
  const [mapOptions, setMapOptions] = useState<MapOptions>(DEFAULT_MAP_OPTIONS)

  const { data: res, refetch, isFetching } = useQuery({
    queryKey: ['fleet-status'],
    queryFn: dashboardAPI.getFleetStatus,
    refetchInterval: 3000,
  })

  const allVehicles = res?.data || []

  const vehicles = allVehicles.filter((v: any) => {
    const st = getStatus(v)
    const matchStatus =
      filterStatus === 'all' ||
      (filterStatus === 'running' && st === STATUS_CONFIG.running) ||
      (filterStatus === 'idle' && st === STATUS_CONFIG.idle) ||
      (filterStatus === 'stopped' && st === STATUS_CONFIG.stopped)
    const matchSearch =
      !search ||
      v.name?.toLowerCase().includes(search.toLowerCase()) ||
      v.registration_number?.toLowerCase().includes(search.toLowerCase())
    return matchStatus && matchSearch
  })

  const validVehicles = vehicles.filter((v: any) => v.latitude && v.longitude && (v.latitude !== 0 || v.longitude !== 0))
  const defaultCenter: [number, number] = validVehicles.length > 0
    ? [validVehicles[0].latitude, validVehicles[0].longitude]
    : [20.5937, 78.9629]
  const fleetPositions = validVehicles.map((v: any) => [v.latitude, v.longitude] as [number, number])

  const handleVehicleClick = async (v: any, openDetails = false) => {
    setSelectedVehicle(v)
    setDrawerOpen(openDetails)
    if (v.latitude && v.longitude) setFlyTo([v.latitude, v.longitude])
    try {
      const today = dayjs().format('YYYY-MM-DD')
      const r = await tripsAPI.list({ vehicle_id: v.id, date_from: today, status: 'ongoing' })
      const trips = r?.data?.data || r?.data || []
      if (trips.length > 0) {
        const routeRes = await tripsAPI.getRoute(trips[0].id)
        setRoutePoints(
          (routeRes?.data || [])
            .filter((p: any) => p.latitude && p.longitude)
            .map((p: any) => [p.latitude, p.longitude] as [number, number])
        )
      } else {
        setRoutePoints([])
      }
    } catch {
      setRoutePoints([])
    }
  }

  const counts = {
    running: allVehicles.filter((v: any) => v.ignition && v.movement).length,
    idle:    allVehicles.filter((v: any) => v.ignition && !v.movement).length,
    stopped: allVehicles.filter((v: any) => !v.ignition).length,
  }

  return (
    <div style={{ height: 'calc(100vh - 104px)', display: 'flex', gap: 0, margin: '-12px -12px 0' }}>
      {/* ── Sidebar ── */}
      <div style={{
        width: 430,
        flexShrink: 0,
        background: 'white',
        borderRadius: 0,
        border: 'none',
        borderRight: '1px solid #D9E4EF',
        boxShadow: '8px 0 28px rgba(15,23,42,0.08)',
        display: 'flex',
        flexDirection: 'column',
        overflow: 'hidden',
      }}>
        {/* Header */}
        <div style={{ padding: '18px 20px 12px', borderBottom: '1px solid #EAF1F8', background: '#F8FBFE' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 12 }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
              <div style={{
                width: 30, height: 30, borderRadius: 8,
                background: 'linear-gradient(135deg, #4F46E5, #7C3AED)',
                display: 'flex', alignItems: 'center', justifyContent: 'center',
              }}>
                <CarOutlined style={{ color: 'white', fontSize: 14 }} />
              </div>
              <div>
                <Text style={{ display: 'block', fontSize: 13, color: '#385783', lineHeight: 1 }}>Live Track</Text>
                <Title level={4} style={{ margin: 0, fontSize: 22, fontWeight: 800, color: '#071B4A', lineHeight: 1.15 }}>
                  All Vehicles
                </Title>
              </div>
            </div>
            <button
              onClick={() => refetch()}
              style={{
                width: 30, height: 30, borderRadius: 8, border: '1px solid #E2E8F0',
                background: isFetching ? '#EEF2FF' : 'white',
                cursor: 'pointer', display: 'flex', alignItems: 'center', justifyContent: 'center',
                transition: 'all 0.15s',
              }}
            >
              <ReloadOutlined style={{
                fontSize: 13, color: '#64748B',
                animation: isFetching ? 'spin 1s linear infinite' : 'none',
              }} />
            </button>
          </div>

          <div style={{
            display: 'flex', alignItems: 'center', gap: 10,
            marginBottom: 14, padding: '12px 14px',
            background: '#FFF6E7', borderRadius: 8,
          }}>
            <div style={{
              width: 28, height: 28, borderRadius: 8, background: '#FFE4AA',
              display: 'flex', alignItems: 'center', justifyContent: 'center',
            }}>
              <CarOutlined style={{ color: '#E89718', fontSize: 15 }} />
            </div>
            <Text style={{ flex: 1, fontSize: 12.5, color: '#071B4A', fontWeight: 700 }}>
              Data on this page is updated up to a few seconds ago
            </Text>
            <CloseCircleFilled style={{ color: '#46628D', fontSize: 16 }} />
          </div>

          <Text style={{ display: 'block', marginBottom: 10, fontSize: 12.5, color: '#45638C' }}>
            All Vehicles : {vehicles.length} Vehicle{vehicles.length === 1 ? '' : 's'}
          </Text>

          {/* Status pills */}
          <div style={{ display: 'flex', gap: 6, marginBottom: 12 }}>
            {([
              { key: 'running', count: counts.running, ...STATUS_CONFIG.running },
              { key: 'idle',    count: counts.idle,    ...STATUS_CONFIG.idle },
              { key: 'stopped', count: counts.stopped, ...STATUS_CONFIG.stopped },
            ] as any[]).map(s => (
              <button
                key={s.key}
                onClick={() => setFilterStatus(filterStatus === s.key ? 'all' : s.key)}
                style={{
                  flex: 1, border: `1px solid ${filterStatus === s.key ? s.fill : '#E2E8F0'}`,
                  borderRadius: 8, padding: '5px 4px', cursor: 'pointer', textAlign: 'center',
                  background: filterStatus === s.key ? s.bg : 'white',
                  transition: 'all 0.15s',
                }}
              >
                <div style={{ fontSize: 16, fontWeight: 800, color: s.fill, lineHeight: 1 }}>{s.count}</div>
                <div style={{ fontSize: 9.5, fontWeight: 600, color: filterStatus === s.key ? s.text : '#94A3B8', marginTop: 2, textTransform: 'uppercase', letterSpacing: '0.04em' }}>
                  {s.label}
                </div>
              </button>
            ))}
          </div>

          <Input
            prefix={<SearchOutlined style={{ color: '#CBD5E1', fontSize: 13 }} />}
            placeholder="Search vehicles…"
            size="small"
            value={search}
            onChange={e => setSearch(e.target.value)}
            style={{ borderRadius: 8, borderColor: '#E2E8F0', fontSize: 12 }}
          />
        </div>

        {/* Vehicle List */}
        <div style={{ flex: 1, overflowY: 'auto', padding: '14px 16px', background: '#EFF5F9' }}>
          {vehicles.length === 0 && (
            <div style={{ textAlign: 'center', padding: '40px 16px' }}>
              <EnvironmentOutlined style={{ fontSize: 30, color: '#CBD5E1', display: 'block', marginBottom: 8 }} />
              <Text style={{ fontSize: 12, color: '#94A3B8' }}>No vehicles found</Text>
            </div>
          )}
          {vehicles.map((v: any) => {
            const st = getStatus(v)
            const selected = selectedVehicle?.id === v.id
            return (
              <div
                key={v.id}
                onClick={() => handleVehicleClick(v, false)}
                style={{
                  padding: '20px 18px',
                  borderRadius: 14,
                  marginBottom: 14,
                  cursor: 'pointer',
                  border: `1px solid ${selected ? '#9CC7EE' : '#E2EDF6'}`,
                  background: 'white',
                  transition: 'all 0.15s',
                  boxShadow: selected ? '0 12px 24px rgba(38,88,143,0.16)' : '0 8px 24px rgba(15,23,42,0.05)',
                }}
              >
                <div style={{ display: 'flex', alignItems: 'flex-start', gap: 12 }}>
                  <div style={{ flex: 1, minWidth: 0 }}>
                    <div style={{
                      fontSize: 22, fontWeight: 800, color: '#071B4A',
                      overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap',
                    }}>
                      {v.registration_number || v.name}
                    </div>
                    <div style={{ display: 'flex', gap: 7, alignItems: 'center', marginTop: 8, flexWrap: 'wrap' }}>
                      <Text style={{ fontSize: 12.5, fontWeight: 800, color: st.fill }}>
                        {formatStatusAge(v)}
                      </Text>
                      <span style={{ color: '#9BAFCB' }}>|</span>
                      <Text style={{ fontSize: 12.5, color: '#45638C', fontWeight: 700 }}>
                        Today: {metricValue(v.distance_today_km, 0)} km
                      </Text>
                    </div>
                  </div>
                  <Tag
                    style={{
                      fontSize: 11, fontWeight: 800, borderRadius: 8,
                      background: st.bg, color: st.text,
                      border: 'none', flexShrink: 0, padding: '3px 8px',
                    }}
                  >
                    {st.label}
                  </Tag>
                </div>

                <div style={{ display: 'flex', alignItems: 'flex-start', gap: 10, marginTop: 16 }}>
                  <EnvironmentOutlined style={{ marginTop: 2, color: '#071B4A', fontSize: 18 }} />
                  <Text style={{
                    fontSize: 14, color: '#071B4A', fontWeight: 600, lineHeight: 1.45,
                    display: '-webkit-box', WebkitLineClamp: 2, WebkitBoxOrient: 'vertical', overflow: 'hidden',
                  }}>
                    {formatAddress(v)}
                  </Text>
                </div>

                <div style={{ display: 'flex', gap: 10, marginTop: 16, alignItems: 'stretch' }}>
                  {[
                    { label: 'Ignition', value: v.ignition ? 'ON' : 'OFF' },
                    { label: 'Speed', value: `${v.speed_kmh || 0} km/h` },
                    { label: 'Vehicle Battery Voltage', value: formatVehicleBatteryVoltage(v) },
                  ].map((item) => (
                    <div key={item.label} style={{
                      flex: 1, minHeight: 74, border: '1px solid #D5E4F3', borderRadius: 8,
                      display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center',
                      padding: '9px 8px', textAlign: 'center',
                    }}>
                      <Text style={{ fontSize: 13, color: '#071B4A', fontWeight: 800 }}>{item.value}</Text>
                      <Text style={{ fontSize: 12, color: '#071B4A', lineHeight: 1.3, marginTop: 6 }}>{item.label}</Text>
                    </div>
                  ))}
                  <button
                    onClick={(e) => { e.stopPropagation(); handleVehicleClick(v, true) }}
                    style={{
                      width: 34, border: 'none', background: 'transparent', color: '#071B4A',
                      cursor: 'pointer', display: 'flex', alignItems: 'center', justifyContent: 'center',
                    }}
                    title="More information"
                  >
                    <RightOutlined style={{ fontSize: 22 }} />
                  </button>
                </div>

                <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 8, marginTop: 14 }}>
                  {[
                    { label: 'Driver', value: v.driver_name?.trim() || 'Unassigned' },
                    { label: 'Coordinates', value: formatCoordinates(v) },
                  ].map((item) => (
                    <div key={item.label} style={{ minWidth: 0 }}>
                      <Text style={{ display: 'block', fontSize: 10.5, color: '#7890AF', fontWeight: 800, textTransform: 'uppercase' }}>
                        {item.label}
                      </Text>
                      <Text style={{
                        display: 'block', fontSize: 12.2, color: '#071B4A', fontWeight: 650,
                        overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap',
                      }}>
                        {item.value}
                      </Text>
                    </div>
                  ))}
                </div>
              </div>
            )
          })}
        </div>

        {/* Footer */}
        <div style={{
          padding: '10px 14px', borderTop: '1px solid #F1F5F9',
          display: 'flex', alignItems: 'center', justifyContent: 'space-between',
        }}>
          <Text style={{ fontSize: 10.5, color: '#94A3B8' }}>
            {allVehicles.length} total · auto-refresh
          </Text>
          <div style={{ width: 6, height: 6, borderRadius: '50%', background: '#10B981' }} />
        </div>
      </div>

      {/* ── Map ── */}
      <div style={{
        flex: 1,
        borderRadius: 0,
        overflow: 'hidden',
        border: 'none',
        boxShadow: 'none',
        position: 'relative',
      }}>
        {validVehicles.length === 0 && (
          <div style={{
            position: 'absolute', top: 16, left: '50%', transform: 'translateX(-50%)',
            background: 'rgba(255,255,255,0.95)', backdropFilter: 'blur(8px)',
            borderRadius: 12, padding: '10px 18px', zIndex: 1000,
            boxShadow: '0 4px 16px rgba(15,23,42,0.12)',
            border: '1px solid #E2E8F0', textAlign: 'center',
            whiteSpace: 'nowrap',
          }}>
            <EnvironmentOutlined style={{ color: '#4F46E5', fontSize: 16, marginRight: 8 }} />
            <Text style={{ fontSize: 12.5, color: '#64748B' }}>
              No active vehicles — assign a GPS device to start tracking
            </Text>
          </div>
        )}

        <MapOptionsPanel value={mapOptions} onChange={setMapOptions} />

        <MapContainer
          center={defaultCenter}
          zoom={validVehicles.length > 0 ? 12 : 5}
          style={{ height: '100%', width: '100%' }}
        >
          <TileLayer
            key={mapOptions.style}
            attribution={TILE_ATTRIBUTIONS[mapOptions.style]}
            url={TILE_URLS[mapOptions.style]}
          />
          <MapController center={flyTo} />
          <FleetBounds positions={fleetPositions} disabled={drawerOpen} />

          {routePoints.length > 1 && (
            <Polyline
              positions={routePoints}
              color="#4F46E5"
              weight={4}
              opacity={0.75}
              dashArray="8,5"
            />
          )}

          {validVehicles.map((v: any) => (
            <Marker
              key={v.id}
              position={[v.latitude, v.longitude]}
              icon={createVehicleIcon(
                v.vehicle_type, getVehicleIconState(v), v.angle_deg || 0,
                mapOptions.iconSize,
                mapOptions.showVehicleNumber ? v.registration_number : undefined,
              )}
              eventHandlers={{ click: () => handleVehicleClick(v) }}
            >
              <Popup>
                <div style={{ minWidth: 200, fontFamily: 'Inter, sans-serif' }}>
                  <div style={{ fontWeight: 800, fontSize: 14, color: '#0F172A', marginBottom: 2 }}>{v.name}</div>
                  <div style={{ color: '#64748B', fontSize: 11.5, marginBottom: 10, fontWeight: 500 }}>{v.registration_number}</div>
                  <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 6, marginBottom: 10 }}>
                    {[
                      { label: 'Status', value: getStatus(v).label },
                      { label: 'Speed', value: `${v.speed_kmh || 0} km/h` },
                      ...(v.driver_name?.trim() ? [{ label: 'Driver', value: v.driver_name.trim() }] : []),
                    ].map(item => (
                      <div key={item.label} style={{ background: '#F8FAFC', borderRadius: 6, padding: '5px 8px' }}>
                        <div style={{ fontSize: 9.5, color: '#94A3B8', fontWeight: 600, textTransform: 'uppercase', letterSpacing: '0.05em' }}>{item.label}</div>
                        <div style={{ fontSize: 12, fontWeight: 700, color: '#0F172A', marginTop: 1 }}>{item.value}</div>
                      </div>
                    ))}
                  </div>
                  <button
                    onClick={() => navigate(`/vehicles/${v.id}/details`)}
                    style={{
                      width: '100%', padding: '7px 0', borderRadius: 8, border: 'none',
                      background: 'linear-gradient(135deg, #4F46E5, #7C3AED)',
                      color: 'white', fontWeight: 700, fontSize: 12, cursor: 'pointer',
                      fontFamily: 'Inter, sans-serif',
                    }}
                  >
                    View Details
                  </button>
                </div>
              </Popup>
            </Marker>
          ))}
        </MapContainer>
      </div>

      {/* ── Detail Drawer ── */}
      <Modal
        open={drawerOpen}
        footer={null}
        width={920}
        centered
        destroyOnClose
        closeIcon={<CloseCircleFilled style={{ color: '#B8B8B8', fontSize: 24 }} />}
        onCancel={() => { setDrawerOpen(false); setRoutePoints([]); setFlyTo(undefined) }}
        title={selectedVehicle ? (
          <div style={{ fontSize: 20, fontWeight: 750, color: '#777' }}>
            More Information - <span style={{ color: '#27AFC8', fontWeight: 850 }}>{selectedVehicle.registration_number || selectedVehicle.name}</span>
          </div>
        ) : null}
        styles={{
          content: { borderRadius: 16, padding: 32 },
          header: { marginBottom: 24 },
          body: { padding: 0 },
        }}
      >
        {selectedVehicle && (
          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: '18px 58px', color: '#2D2D2D' }}>
            {[
              { label: 'Vehicle', value: selectedVehicle.name },
              { label: 'Driver', value: selectedVehicle.driver_name?.trim() || 'Unassigned' },
              { label: 'Fuel', value: formatFuelLevel(selectedVehicle) },
              { label: 'Temperature', value: 'N/A' },
              { label: 'GPS Satellites', value: selectedVehicle.satellites || 'N/A' },
              { label: 'Ignition', value: selectedVehicle.ignition ? 'ON' : 'OFF' },
              { label: 'Speed', value: `${selectedVehicle.speed_kmh || 0} km/h` },
              { label: 'Vehicle Battery Voltage', value: formatVehicleBatteryVoltage(selectedVehicle) },
              { label: 'Device Battery %', value: selectedVehicle.battery_voltage_mv ? `${Math.min(100, Math.round((selectedVehicle.battery_voltage_mv / 4200) * 100))} %` : 'N/A' },
              { label: 'Orientation Value', value: selectedVehicle.angle_deg || 0 },
              { label: 'Device External Power', value: selectedVehicle.external_voltage_mv ? 'ON' : 'N/A' },
              { label: 'GSM Strength', value: `${Math.min(100, (selectedVehicle.gsm_signal || 0) * 20)} %` },
              { label: 'Status Duration', value: formatStatusAge(selectedVehicle) },
              { label: 'Device Odometer Value', value: selectedVehicle.odometer_m ? `${(selectedVehicle.odometer_m / 1000).toFixed(1)} km` : 'N/A' },
              { label: 'Coordinates', value: formatCoordinates(selectedVehicle) },
              { label: 'Last Update', value: formatLastUpdate(selectedVehicle, userTz) },
            ].map(item => (
              <div key={item.label} style={{ fontSize: 18, lineHeight: 1.45 }}>
                <span style={{ color: '#2D2D2D' }}>{item.label}: </span>
                <strong>{item.value}</strong>
              </div>
            ))}
            <div style={{ gridColumn: '1 / span 2', marginTop: 8, fontSize: 18, lineHeight: 1.45 }}>
              <div>Location:</div>
              <strong style={{ display: 'block', maxWidth: 540 }}>{formatAddress(selectedVehicle)}</strong>
            </div>
          </div>
        )}
      </Modal>

      <style>{`
        .leaflet-container {
          background: #E7EEF0;
          font-family: Inter, system-ui, -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
        }
        .leaflet-control-zoom {
          border: 1px solid rgba(148,163,184,0.35) !important;
          border-radius: 10px !important;
          box-shadow: 0 10px 24px rgba(15,23,42,0.12) !important;
          overflow: hidden;
        }
        .leaflet-control-zoom a {
          color: #0F172A !important;
          border-bottom-color: #E2E8F0 !important;
        }
        .leaflet-popup-content-wrapper {
          border-radius: 12px;
          box-shadow: 0 18px 36px rgba(15,23,42,0.18);
        }
        .leaflet-popup-content {
          margin: 13px;
        }
        .fleet-marker {
          display: flex;
          flex-direction: column;
          align-items: center;
          line-height: 0;
          transform: translateZ(0);
        }
        .fleet-marker-img {
          display: block;
          filter: drop-shadow(0 5px 10px rgba(15,23,42,0.22));
          object-fit: contain;
          transform-origin: center center;
          user-select: none;
          pointer-events: none;
        }
        .fleet-marker-label {
          margin-top: 2px;
          max-width: 96px;
          padding: 2px 6px;
          border: 1px solid rgba(148,163,184,0.28);
          border-radius: 6px;
          background: rgba(255,255,255,0.96);
          box-shadow: 0 8px 18px rgba(15,23,42,0.13);
          color: #0F172A;
          font-size: 9.5px;
          font-weight: 800;
          line-height: 1;
          overflow: hidden;
          text-align: center;
          text-overflow: ellipsis;
          white-space: nowrap;
        }
        @keyframes pulse { 0%,100% { opacity:0.6; transform:scale(2); } 50% { opacity:0.1; transform:scale(2.8); } }
        @keyframes spin { from { transform:rotate(0deg); } to { transform:rotate(360deg); } }
      `}</style>
    </div>
  )
}
