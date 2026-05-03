import { useState, useMemo } from 'react'
import {
  Card, Button, Typography, Row, Col, Space, Tag, Modal,
  Table, Select, Tooltip, message, Spin, Badge, Tabs,
} from 'antd'
import {
  InfoCircleOutlined, PlayCircleOutlined, DownloadOutlined,
  CarOutlined, UserOutlined, AlertOutlined, EnvironmentOutlined,
  DollarOutlined, FileTextOutlined, ThunderboltOutlined,
} from '@ant-design/icons'
import { useQuery, useMutation } from '@tanstack/react-query'
import { reportsAPI, vehiclesAPI, driversAPI, adminAPI } from '../../api/endpoints'
import { useAuthStore, useUserTimezone } from '../../store/authStore'
import { dayjs, formatTime } from '../../utils/time'
import TimeRangeSelector, { TimeRange } from '../../components/common/TimeRangeSelector'

const { Title, Text, Paragraph } = Typography

// ─── Types ──────────────────────────────────────────────────────────────────

type ColDef = { title: string; dataIndex: string; key: string; render?: (v: any, r?: any) => React.ReactNode }
type ParamType = 'vehicle' | 'driver' | 'dateRange' | 'alertType'

type ReportDef = {
  key: string
  title: string
  description: string
  category: string
  params: ParamType[]
  columns: ColDef[]
  apiFn: (p: any) => Promise<any>
}

// ─── Helper: export CSV ───────────────────────────────────────────────────

function exportToCSV(rows: any[], columns: ColDef[], filename: string) {
  if (!rows.length) { message.warning('No data to export'); return }
  const cols = columns.filter(c => c.dataIndex)
  const csv = [
    cols.map(c => c.title).join(','),
    ...rows.map(r =>
      cols.map(c => {
        const v = r[c.dataIndex]
        if (v === null || v === undefined) return ''
        const s = String(v).replace(/"/g, '""')
        return s.includes(',') ? `"${s}"` : s
      }).join(',')
    ),
  ].join('\n')
  const blob = new Blob([csv], { type: 'text/csv;charset=utf-8;' })
  const url = URL.createObjectURL(blob)
  const a = document.createElement('a')
  a.href = url; a.download = filename; a.click()
  URL.revokeObjectURL(url)
}

// ─── Report Catalog ───────────────────────────────────────────────────────

function getReports(userTz: string): ReportDef[] {
  return [
  // ── Vehicle ──────────────────────────────────────────────────────────────
  {
    key: 'vehicle-summary',
    title: 'Vehicle Summary',
    description: 'Overall performance summary for each vehicle: distance, running & idle time, fuel, trips, avg/max speed, and overspeed count over the selected period.',
    category: 'Vehicle',
    params: ['vehicle', 'dateRange'],
    columns: [
      { title: 'Vehicle No.', dataIndex: 'vehicle_number', key: 'vn' },
      { title: 'Vehicle Name', dataIndex: 'vehicle_name', key: 'vname' },
      { title: 'Distance (km)', dataIndex: 'distance_km', key: 'dist', render: v => v?.toFixed(1) },
      { title: 'Running (h)', dataIndex: 'running_time_h', key: 'rtime', render: v => v?.toFixed(2) },
      { title: 'Idle (h)', dataIndex: 'idle_time_h', key: 'itime', render: v => v?.toFixed(2) },
      { title: 'Fuel (L)', dataIndex: 'fuel_consumed_l', key: 'fuel', render: v => v?.toFixed(2) },
      { title: 'Trips', dataIndex: 'trips_count', key: 'trips' },
      { title: 'Avg Speed', dataIndex: 'avg_speed_kmh', key: 'avg', render: v => `${v?.toFixed(1)} km/h` },
      { title: 'Max Speed', dataIndex: 'max_speed_kmh', key: 'max', render: (v: number) => <Text type={v > 120 ? 'danger' : undefined}>{v} km/h</Text> },
      { title: 'Overspeed', dataIndex: 'overspeed_count', key: 'os', render: (v: number) => v > 0 ? <Tag color="red">{v}</Tag> : <Tag color="green">0</Tag> },
    ],
    apiFn: reportsAPI.vehicleSummary,
  },
  {
    key: 'vehicle-movement',
    title: 'Vehicle Movement',
    description: 'Detailed log of every trip made by vehicles including start/end times, addresses, distance, duration, average & max speed, and overspeed events.',
    category: 'Vehicle',
    params: ['vehicle', 'dateRange'],
    columns: [
      { title: 'Vehicle No.', dataIndex: 'vehicle_number', key: 'vn' },
      { title: 'Vehicle Name', dataIndex: 'vehicle_name', key: 'vname' },
      { title: 'Driver', dataIndex: 'driver_name', key: 'drv' },
      { title: 'Start Time', dataIndex: 'start_time', key: 'st', render: v => v ? formatTime(v, 'DD MMM YYYY HH:mm', userTz) : '-' },
      { title: 'End Time', dataIndex: 'end_time', key: 'et', render: v => v ? formatTime(v, 'DD MMM YYYY HH:mm', userTz) : '-' },
      { title: 'Start Address', dataIndex: 'start_address', key: 'sa' },
      { title: 'End Address', dataIndex: 'end_address', key: 'ea' },
      { title: 'Distance (km)', dataIndex: 'distance_km', key: 'dist', render: v => v?.toFixed(1) },
      { title: 'Duration (h)', dataIndex: 'duration_h', key: 'dur', render: v => v?.toFixed(2) },
      { title: 'Avg Speed', dataIndex: 'avg_speed_kmh', key: 'avg', render: v => `${v?.toFixed(1)} km/h` },
      { title: 'Max Speed', dataIndex: 'max_speed_kmh', key: 'max', render: (v: number) => <Text type={v > 120 ? 'danger' : undefined}>{v} km/h</Text> },
    ],
    apiFn: reportsAPI.vehicleMovement,
  },
  {
    key: 'vehicle-movement-summary',
    title: 'Vehicle Movement Summary',
    description: 'Aggregated movement stats per vehicle: total trips, total distance, running & idle hours, max & avg speed, and total overspeed incidents.',
    category: 'Vehicle',
    params: ['vehicle', 'dateRange'],
    columns: [
      { title: 'Vehicle No.', dataIndex: 'vehicle_number', key: 'vn' },
      { title: 'Vehicle Name', dataIndex: 'vehicle_name', key: 'vname' },
      { title: 'Total Trips', dataIndex: 'total_trips', key: 'trips' },
      { title: 'Total Distance (km)', dataIndex: 'total_distance_km', key: 'dist', render: v => v?.toFixed(1) },
      { title: 'Running (h)', dataIndex: 'total_running_h', key: 'run', render: v => v?.toFixed(2) },
      { title: 'Idle (h)', dataIndex: 'total_idle_h', key: 'idle', render: v => v?.toFixed(2) },
      { title: 'Max Speed', dataIndex: 'max_speed_kmh', key: 'max', render: v => `${v} km/h` },
      { title: 'Avg Speed', dataIndex: 'avg_speed_kmh', key: 'avg', render: v => `${v?.toFixed(1)} km/h` },
      { title: 'Overspeed', dataIndex: 'overspeed_count', key: 'os', render: (v: number) => v > 0 ? <Tag color="red">{v}</Tag> : <Tag color="green">0</Tag> },
    ],
    apiFn: reportsAPI.vehicleMovementSummary,
  },
  {
    key: 'ignition-instances',
    title: 'Ignition Instances',
    description: 'Records every ignition-on and ignition-off event for each vehicle, showing duration, distance covered, and start location for each ignition cycle.',
    category: 'Vehicle',
    params: ['vehicle', 'dateRange'],
    columns: [
      { title: 'Vehicle No.', dataIndex: 'vehicle_number', key: 'vn' },
      { title: 'Vehicle Name', dataIndex: 'vehicle_name', key: 'vname' },
      { title: 'Ignition ON', dataIndex: 'ignition_on_time', key: 'on', render: v => v ? formatTime(v, 'DD MMM YYYY HH:mm', userTz) : '-' },
      { title: 'Ignition OFF', dataIndex: 'ignition_off_time', key: 'off', render: v => v ? formatTime(v, 'DD MMM YYYY HH:mm', userTz) : '-' },
      { title: 'Duration (h)', dataIndex: 'duration_h', key: 'dur', render: v => v?.toFixed(2) },
      { title: 'Distance (km)', dataIndex: 'distance_km', key: 'dist', render: v => v?.toFixed(1) },
      { title: 'Start Address', dataIndex: 'start_address', key: 'addr' },
    ],
    apiFn: reportsAPI.ignitionInstances,
  },
  {
    key: 'idling',
    title: 'Idling Report',
    description: 'Daily summary of idle time per vehicle. Shows total idle hours and idle event count per day, helping identify vehicles with excessive engine-on while stationary.',
    category: 'Vehicle',
    params: ['vehicle', 'dateRange'],
    columns: [
      { title: 'Date', dataIndex: 'date', key: 'date' },
      { title: 'Vehicle No.', dataIndex: 'vehicle_number', key: 'vn' },
      { title: 'Vehicle Name', dataIndex: 'vehicle_name', key: 'vname' },
      { title: 'Total Idle (h)', dataIndex: 'total_idle_time_h', key: 'idle', render: v => v?.toFixed(2) },
      { title: 'Idle Events', dataIndex: 'idle_trips_count', key: 'cnt' },
    ],
    apiFn: reportsAPI.idling,
  },
  {
    key: 'idling-instances',
    title: 'Idling Instances',
    description: 'Individual idle alert events fired by the system, showing the vehicle, timestamp, duration, location, and severity of each idle occurrence.',
    category: 'Vehicle',
    params: ['vehicle', 'dateRange'],
    columns: [
      { title: 'Vehicle No.', dataIndex: 'vehicle_number', key: 'vn' },
      { title: 'Vehicle Name', dataIndex: 'vehicle_name', key: 'vname' },
      { title: 'Alert Time', dataIndex: 'alert_time', key: 'at', render: v => v ? formatTime(v, 'DD MMM YYYY HH:mm', userTz) : '-' },
      { title: 'Duration (min)', dataIndex: 'duration_min', key: 'dur', render: v => v?.toFixed(1) },
      { title: 'Location', dataIndex: 'location', key: 'loc' },
      { title: 'Severity', dataIndex: 'severity', key: 'sev', render: (v: string) => <Tag color={v === 'high' ? 'red' : v === 'medium' ? 'orange' : 'blue'}>{v}</Tag> },
    ],
    apiFn: reportsAPI.idlingInstances,
  },
  {
    key: 'idling-on-trips',
    title: 'Idling on Trips',
    description: 'Captures idle events that occurred while a trip was active, linking each idle alert to its parent trip with trip start and end context.',
    category: 'Vehicle',
    params: ['vehicle', 'dateRange'],
    columns: [
      { title: 'Vehicle No.', dataIndex: 'vehicle_number', key: 'vn' },
      { title: 'Vehicle Name', dataIndex: 'vehicle_name', key: 'vname' },
      { title: 'Alert Time', dataIndex: 'alert_time', key: 'at', render: v => v ? formatTime(v, 'DD MMM YYYY HH:mm', userTz) : '-' },
      { title: 'Idle (min)', dataIndex: 'idle_time_min', key: 'dur', render: v => v?.toFixed(1) },
      { title: 'Trip Start', dataIndex: 'trip_start', key: 'ts', render: v => v ? formatTime(v, 'HH:mm', userTz) : '-' },
      { title: 'Trip End', dataIndex: 'trip_end', key: 'te', render: v => v ? formatTime(v, 'HH:mm', userTz) : '-' },
    ],
    apiFn: reportsAPI.idlingOnTrips,
  },
  {
    key: 'stoppage-instances',
    title: 'Stoppage Instances',
    description: 'Records each time a vehicle came to a stop, including stop and resume times, duration, and the location where the stoppage occurred.',
    category: 'Vehicle',
    params: ['vehicle', 'dateRange'],
    columns: [
      { title: 'Vehicle No.', dataIndex: 'vehicle_number', key: 'vn' },
      { title: 'Vehicle Name', dataIndex: 'vehicle_name', key: 'vname' },
      { title: 'Stop Time', dataIndex: 'stop_time', key: 'st', render: v => v ? formatTime(v, 'DD MMM YYYY HH:mm', userTz) : '-' },
      { title: 'Resume Time', dataIndex: 'resume_time', key: 'rt', render: v => v ? formatTime(v, 'DD MMM YYYY HH:mm', userTz) : '-' },
      { title: 'Duration (min)', dataIndex: 'duration_min', key: 'dur', render: v => v?.toFixed(1) },
      { title: 'Location', dataIndex: 'location', key: 'loc' },
    ],
    apiFn: reportsAPI.stoppageInstances,
  },
  {
    key: 'current-status',
    title: 'Current Movement Status',
    description: 'Live snapshot of all vehicles showing current status (Moving / Idle / Stopped / Offline), speed, ignition state, GPS coordinates, assigned driver, and last seen time.',
    category: 'Vehicle',
    params: [],
    columns: [
      { title: 'Vehicle No.', dataIndex: 'vehicle_number', key: 'vn' },
      { title: 'Vehicle Name', dataIndex: 'vehicle_name', key: 'vname' },
      { title: 'Type', dataIndex: 'vehicle_type', key: 'type' },
      {
        title: 'Status', dataIndex: 'status', key: 'status',
        render: (v: string) => {
          const color: Record<string, string> = { Moving: 'green', Idle: 'orange', Stopped: 'default', Offline: 'red' }
          return <Tag color={color[v] || 'default'}>{v}</Tag>
        },
      },
      { title: 'Speed (km/h)', dataIndex: 'speed_kmh', key: 'spd' },
      { title: 'Driver', dataIndex: 'driver_name', key: 'drv' },
      { title: 'Last Seen', dataIndex: 'last_seen', key: 'ls', render: v => v ? formatTime(v, 'DD MMM HH:mm', userTz) : '-' },
    ],
    apiFn: reportsAPI.currentStatus,
  },
  // ── Trip ─────────────────────────────────────────────────────────────────
  {
    key: 'completed-trips',
    title: 'Completed Trips',
    description: 'Full list of all trips that have been completed, with vehicle, driver, route details, distance, duration, and performance metrics.',
    category: 'Trip',
    params: ['vehicle', 'dateRange'],
    columns: [
      { title: 'Vehicle', key: 'v', dataIndex: 'vehicle_id', render: (_v: any, r: any) => r.vehicle?.name || r.vehicle?.registration_number || '-' },
      { title: 'Driver', key: 'd', dataIndex: 'driver_id', render: (_v: any, r: any) => r.driver ? `${r.driver.first_name} ${r.driver.last_name}` : '-' },
      { title: 'Start', dataIndex: 'start_timestamp', key: 'st', render: v => v ? formatTime(v, 'DD MMM YYYY HH:mm', userTz) : '-' },
      { title: 'End', dataIndex: 'end_timestamp', key: 'et', render: v => v ? formatTime(v, 'DD MMM YYYY HH:mm', userTz) : '-' },
      { title: 'Distance (km)', dataIndex: 'distance_m', key: 'dist', render: (v: number) => v ? (v / 1000).toFixed(1) : '0' },
      { title: 'Avg Speed', dataIndex: 'avg_speed_kmh', key: 'avg', render: v => `${v?.toFixed(1)} km/h` },
      { title: 'Max Speed', dataIndex: 'max_speed_kmh', key: 'max', render: (v: number) => <Text type={v > 120 ? 'danger' : undefined}>{v} km/h</Text> },
    ],
    apiFn: reportsAPI.completedTrips,
  },
  {
    key: 'ongoing-trips',
    title: 'Ongoing Trips',
    description: 'All trips that are currently in progress, showing the vehicle, assigned driver, start time, and elapsed distance so far.',
    category: 'Trip',
    params: ['vehicle'],
    columns: [
      { title: 'Vehicle', key: 'v', dataIndex: 'vehicle_id', render: (_v: any, r: any) => r.vehicle?.name || '-' },
      { title: 'Driver', key: 'd', dataIndex: 'driver_id', render: (_v: any, r: any) => r.driver ? `${r.driver.first_name} ${r.driver.last_name}` : '-' },
      { title: 'Start', dataIndex: 'start_timestamp', key: 'st', render: v => v ? formatTime(v, 'DD MMM YYYY HH:mm', userTz) : '-' },
      { title: 'Distance (km)', dataIndex: 'distance_m', key: 'dist', render: (v: number) => v ? (v / 1000).toFixed(1) : '0' },
      { title: 'Status', dataIndex: 'status', key: 'status', render: () => <Tag color="processing">Ongoing</Tag> },
    ],
    apiFn: reportsAPI.ongoingTrips,
  },
  {
    key: 'trip-performance',
    title: 'Trip Performance',
    description: 'In-depth performance metrics for every completed trip: speed, overspeed, harsh braking & acceleration counts, idle time, and fuel consumed.',
    category: 'Trip',
    params: ['vehicle', 'driver', 'dateRange'],
    columns: [
      { title: 'Vehicle No.', dataIndex: 'vehicle_number', key: 'vn' },
      { title: 'Driver', dataIndex: 'driver_name', key: 'drv' },
      { title: 'Start', dataIndex: 'start_time', key: 'st', render: v => v ? formatTime(v, 'DD MMM YYYY HH:mm', userTz) : '-' },
      { title: 'Distance (km)', dataIndex: 'distance_km', key: 'dist', render: v => v?.toFixed(1) },
      { title: 'Avg Speed', dataIndex: 'avg_speed_kmh', key: 'avg', render: v => `${v?.toFixed(1)} km/h` },
      { title: 'Max Speed', dataIndex: 'max_speed_kmh', key: 'max', render: (v: number) => <Text type={v > 120 ? 'danger' : undefined}>{v} km/h</Text> },
      { title: 'Overspeed', dataIndex: 'overspeed_count', key: 'os', render: (v: number) => v > 0 ? <Tag color="red">{v}</Tag> : <Tag color="green">0</Tag> },
      { title: 'Harsh Brake', dataIndex: 'harsh_brake_count', key: 'hb', render: (v: number) => v > 0 ? <Tag color="orange">{v}</Tag> : <Tag color="green">0</Tag> },
      { title: 'Harsh Accel', dataIndex: 'harsh_accel_count', key: 'ha', render: (v: number) => v > 0 ? <Tag color="orange">{v}</Tag> : <Tag color="green">0</Tag> },
      { title: 'Idle (h)', dataIndex: 'idle_time_h', key: 'idle', render: v => v?.toFixed(2) },
      { title: 'Fuel (L)', dataIndex: 'fuel_consumed_l', key: 'fuel', render: v => v?.toFixed(2) },
    ],
    apiFn: reportsAPI.tripPerformance,
  },
  {
    key: 'daily-distance',
    title: 'Daily Distance',
    description: 'Distance traveled per vehicle per day, with trip count and total running hours grouped by date — useful for tracking utilization trends over time.',
    category: 'Trip',
    params: ['vehicle', 'dateRange'],
    columns: [
      { title: 'Date', dataIndex: 'date', key: 'date' },
      { title: 'Vehicle No.', dataIndex: 'vehicle_number', key: 'vn' },
      { title: 'Vehicle Name', dataIndex: 'vehicle_name', key: 'vname' },
      { title: 'Distance (km)', dataIndex: 'distance_km', key: 'dist', render: v => v?.toFixed(1) },
      { title: 'Trips', dataIndex: 'trips_count', key: 'trips' },
      { title: 'Running (h)', dataIndex: 'running_time_h', key: 'run', render: v => v?.toFixed(2) },
    ],
    apiFn: reportsAPI.dailyDistance,
  },
  {
    key: 'time-interval-distance',
    title: 'Time Interval Distance',
    description: 'Distance and average speed bucketed into hourly time intervals for each vehicle, enabling you to see at which hours of the day the fleet is most active.',
    category: 'Trip',
    params: ['vehicle', 'dateRange'],
    columns: [
      { title: 'Period Start', dataIndex: 'period_start', key: 'ps' },
      { title: 'Period End', dataIndex: 'period_end', key: 'pe' },
      { title: 'Vehicle No.', dataIndex: 'vehicle_number', key: 'vn' },
      { title: 'Vehicle Name', dataIndex: 'vehicle_name', key: 'vname' },
      { title: 'Distance (km)', dataIndex: 'distance_km', key: 'dist', render: v => v?.toFixed(1) },
      { title: 'Avg Speed (km/h)', dataIndex: 'avg_speed_kmh', key: 'avg', render: v => v?.toFixed(1) },
    ],
    apiFn: reportsAPI.timeIntervalDistance,
  },
  {
    key: 'speed-range-distance',
    title: 'Speed Range Distance',
    description: 'Breaks down total distance traveled per vehicle into four speed bands (0–40, 40–80, 80–120, >120 km/h), helping identify speeding patterns.',
    category: 'Trip',
    params: ['vehicle', 'dateRange'],
    columns: [
      { title: 'Vehicle No.', dataIndex: 'vehicle_number', key: 'vn' },
      { title: 'Vehicle Name', dataIndex: 'vehicle_name', key: 'vname' },
      { title: '0–40 km/h (km)', dataIndex: 'range_0_40_km', key: 'r1', render: v => v?.toFixed(1) },
      { title: '40–80 km/h (km)', dataIndex: 'range_40_80_km', key: 'r2', render: v => v?.toFixed(1) },
      { title: '80–120 km/h (km)', dataIndex: 'range_80_120_km', key: 'r3', render: v => v?.toFixed(1) },
      { title: '>120 km/h (km)', dataIndex: 'range_above_120_km', key: 'r4', render: (v: number) => <Text type={v > 0 ? 'danger' : undefined}>{v?.toFixed(1)}</Text> },
      { title: 'Total (km)', dataIndex: 'total_km', key: 'tot', render: v => <Text strong>{v?.toFixed(1)}</Text> },
    ],
    apiFn: reportsAPI.speedRangeDistance,
  },
  // ── Driver ────────────────────────────────────────────────────────────────
  {
    key: 'driver-activity',
    title: 'Driver Activity Log',
    description: 'Complete history of driver–vehicle assignments showing which driver operated which vehicle, with trip count, total distance, and total driving hours per assignment.',
    category: 'Driver',
    params: ['driver', 'dateRange'],
    columns: [
      { title: 'Driver Name', dataIndex: 'driver_name', key: 'drv' },
      { title: 'Employee ID', dataIndex: 'employee_id', key: 'eid' },
      { title: 'Vehicle No.', dataIndex: 'vehicle_number', key: 'vn' },
      { title: 'Vehicle Name', dataIndex: 'vehicle_name', key: 'vname' },
      { title: 'Assigned From', dataIndex: 'assigned_from', key: 'af', render: v => v ? dayjs(v).format('DD MMM YYYY') : '-' },
      { title: 'Assigned To', dataIndex: 'assigned_to', key: 'at', render: v => v ? dayjs(v).format('DD MMM YYYY') : 'Current' },
      { title: 'Trips', dataIndex: 'trips_count', key: 'trips' },
      { title: 'Distance (km)', dataIndex: 'total_distance_km', key: 'dist', render: v => v?.toFixed(1) },
      { title: 'Duration (h)', dataIndex: 'total_duration_h', key: 'dur', render: v => v?.toFixed(2) },
    ],
    apiFn: reportsAPI.driverActivity,
  },
  {
    key: 'driver-scorecard',
    title: 'Driver Scorecard',
    description: 'Safety and performance scoring for each driver including overall score, speeding, harsh braking, harsh acceleration, and idling sub-scores for the selected period.',
    category: 'Driver',
    params: ['driver', 'dateRange'],
    columns: [
      { title: 'Driver', key: 'drv', dataIndex: 'driver_id', render: (_v: any, r: any) => r.driver ? `${r.driver.first_name} ${r.driver.last_name}` : '-' },
      { title: 'Overall Score', dataIndex: 'overall_score', key: 'score', render: (v: number) => <Text strong style={{ color: v >= 80 ? '#52c41a' : v >= 60 ? '#faad14' : '#ff4d4f' }}>{v}</Text> },
      { title: 'Speed Score', dataIndex: 'speed_score', key: 'ss' },
      { title: 'Brake Score', dataIndex: 'brake_score', key: 'bs' },
      { title: 'Accel Score', dataIndex: 'acceleration_score', key: 'as' },
      { title: 'Idle Score', dataIndex: 'idle_score', key: 'is' },
      { title: 'Period Start', dataIndex: 'period_start', key: 'ps', render: v => v ? dayjs(v).format('DD MMM YYYY') : '-' },
      { title: 'Period End', dataIndex: 'period_end', key: 'pe', render: v => v ? dayjs(v).format('DD MMM YYYY') : '-' },
    ],
    apiFn: reportsAPI.driverScorecard,
  },
  // ── Geofence ──────────────────────────────────────────────────────────────
  {
    key: 'movement-by-geofence',
    title: 'Movement by Geofence',
    description: 'Shows every geofence entry and exit event for each vehicle, with the event timestamp and the assigned driver at the time of the event.',
    category: 'Geofence',
    params: ['vehicle', 'dateRange'],
    columns: [
      { title: 'Geofence', dataIndex: 'geofence_name', key: 'gf' },
      { title: 'Vehicle No.', dataIndex: 'vehicle_number', key: 'vn' },
      { title: 'Vehicle Name', dataIndex: 'vehicle_name', key: 'vname' },
      {
        title: 'Event', dataIndex: 'event_type', key: 'et',
        render: (v: string) => <Tag color={v === 'enter' ? 'green' : 'red'}>{v?.toUpperCase()}</Tag>,
      },
      { title: 'Event Time', dataIndex: 'event_time', key: 'time', render: v => v ? formatTime(v, 'DD MMM YYYY HH:mm', userTz) : '-' },
      { title: 'Driver', dataIndex: 'driver_name', key: 'drv' },
    ],
    apiFn: reportsAPI.movementByGeofence,
  },
  {
    key: 'geofence-trip-count',
    title: 'Geofence Trip Count',
    description: 'Summary of how many times each vehicle entered and exited each geofence in the selected period, useful for site visit tracking and route compliance.',
    category: 'Geofence',
    params: ['dateRange'],
    columns: [
      { title: 'Geofence', dataIndex: 'geofence_name', key: 'gf' },
      { title: 'Vehicle No.', dataIndex: 'vehicle_number', key: 'vn' },
      { title: 'Vehicle Name', dataIndex: 'vehicle_name', key: 'vname' },
      { title: 'Enter Count', dataIndex: 'enter_count', key: 'ec', render: v => <Tag color="green">{v}</Tag> },
      { title: 'Exit Count', dataIndex: 'exit_count', key: 'xc', render: v => <Tag color="red">{v}</Tag> },
    ],
    apiFn: reportsAPI.geofenceTripCount,
  },
  // ── Expense & Maintenance ─────────────────────────────────────────────────
  {
    key: 'expense-report',
    title: 'Expense Report',
    description: 'Full expense log with category, vehicle, amount, vendor, and receipt details. Filter by vehicle and date range to analyze cost breakdown across the fleet.',
    category: 'Expense & Maintenance',
    params: ['vehicle', 'dateRange'],
    columns: [
      { title: 'Title', dataIndex: 'title', key: 'title' },
      { title: 'Category', key: 'cat', dataIndex: 'category_id', render: (_v: any, r: any) => r.category?.name ? <Tag>{r.category.name}</Tag> : '-' },
      { title: 'Vehicle', key: 'v', dataIndex: 'vehicle_id', render: (_v: any, r: any) => r.vehicle?.name || '-' },
      { title: 'Amount', dataIndex: 'amount', key: 'amt', render: (v: number, r: any) => <Text strong>{r.currency || '₹'}{v?.toFixed(2)}</Text> },
      { title: 'Date', dataIndex: 'expense_date', key: 'date', render: v => v ? dayjs(v).format('DD MMM YYYY') : '-' },
      { title: 'Vendor', key: 'vnd', dataIndex: 'vendor_id', render: (_v: any, r: any) => r.vendor?.name || '-' },
    ],
    apiFn: reportsAPI.expenseReport,
  },
  {
    key: 'maintenance-completed',
    title: 'Maintenance Completed',
    description: 'All completed maintenance and service records for the fleet, including service type, cost, vendor used, and service date for each vehicle.',
    category: 'Expense & Maintenance',
    params: ['vehicle', 'dateRange'],
    columns: [
      { title: 'Vehicle', key: 'v', dataIndex: 'vehicle_id', render: (_v: any, r: any) => r.vehicle?.name || r.vehicle?.registration_number || '-' },
      { title: 'Service', dataIndex: 'title', key: 'title' },
      { title: 'Type', key: 'type', dataIndex: 'maintenance_type_id', render: (_v: any, r: any) => r.maintenance_type?.name || '-' },
      { title: 'Date', dataIndex: 'service_date', key: 'date', render: v => v ? dayjs(v).format('DD MMM YYYY') : '-' },
      { title: 'Cost', dataIndex: 'cost', key: 'cost', render: v => v ? <Text strong>₹{Number(v).toFixed(2)}</Text> : '-' },
      { title: 'Vendor', key: 'vnd', dataIndex: 'vendor_id', render: (_v: any, r: any) => r.vendor?.name || '-' },
      { title: 'Status', dataIndex: 'status', key: 'status', render: () => <Tag color="success">Completed</Tag> },
    ],
    apiFn: reportsAPI.maintenanceCompleted,
  },
  // ── Documents & Alerts ─────────────────────────────────────────────────────
  {
    key: 'alert-log',
    title: 'Alert Log',
    description: 'Full log of all alerts triggered across the fleet: overspeed, geofence violation, idle, and more. Filter by vehicle, alert type, or date range.',
    category: 'Documents & Alerts',
    params: ['vehicle', 'alertType', 'dateRange'],
    columns: [
      { title: 'Vehicle No.', dataIndex: 'vehicle_number', key: 'vn' },
      { title: 'Vehicle Name', dataIndex: 'vehicle_name', key: 'vname' },
      { title: 'Alert Type', dataIndex: 'alert_type', key: 'type', render: v => <Tag>{v}</Tag> },
      { title: 'Title', dataIndex: 'title', key: 'title' },
      {
        title: 'Severity', dataIndex: 'severity', key: 'sev',
        render: (v: string) => <Tag color={v === 'high' ? 'red' : v === 'medium' ? 'orange' : 'blue'}>{v}</Tag>,
      },
      { title: 'Triggered At', dataIndex: 'triggered_at', key: 'ta', render: v => v ? formatTime(v, 'DD MMM YYYY HH:mm', userTz) : '-' },
      { title: 'Read', dataIndex: 'is_read', key: 'read', render: (v: boolean) => v ? <Tag color="green">Yes</Tag> : <Tag>No</Tag> },
    ],
    apiFn: reportsAPI.alertLog,
  },
  {
    key: 'document-detail',
    title: 'Document Detail',
    description: 'Detailed view of all fleet documents (insurance, registration, permits) with expiry dates. Optionally filter to show only documents expiring within 30 days.',
    category: 'Documents & Alerts',
    params: [],
    columns: [
      { title: 'Document Name', dataIndex: 'document_name', key: 'name' },
      { title: 'Entity Type', dataIndex: 'entity_type', key: 'et' },
      { title: 'Document Type', dataIndex: 'document_type', key: 'type' },
      {
        title: 'Expiry Date', dataIndex: 'expiry_date', key: 'exp',
        render: (v: string) => {
          if (!v) return '-'
          const days = dayjs.utc(v).diff(dayjs.utc(), 'day')
          return <Text type={days < 0 ? 'danger' : days < 30 ? 'warning' : undefined}>{formatTime(v, 'DD MMM YYYY', userTz)}</Text>
        },
      },
      { title: 'Status', dataIndex: 'is_active', key: 'active', render: (v: boolean) => v ? <Tag color="green">Active</Tag> : <Tag color="red">Inactive</Tag> },
    ],
    apiFn: reportsAPI.documentDetail,
  },
  {
    key: 'immobilization-log',
    title: 'Immobilization Log',
    description: 'Records of remote immobilization (lock/unlock) commands sent to vehicles, including the requester, reason, vehicle location, and command status.',
    category: 'Documents & Alerts',
    params: ['dateRange'],
    columns: [
      { title: 'Date', dataIndex: 'date', key: 'date' },
      { title: 'Vehicle No.', dataIndex: 'vehicle_number', key: 'vn' },
      { title: 'Type', dataIndex: 'type', key: 'type' },
      { title: 'Status', dataIndex: 'status', key: 'status' },
      { title: 'Requested By', dataIndex: 'requested_by', key: 'req' },
      { title: 'Reason', dataIndex: 'reason', key: 'reason' },
      { title: 'Location', dataIndex: 'vehicle_location', key: 'loc' },
    ],
    apiFn: reportsAPI.immobilizationLog,
  },
  {
    key: 'rotation-instances',
    title: 'Rotation Instances',
    description: 'Logs wheel rotation events captured by PTO/rotation sensors, showing rotation count, speed (RPM), direction, and timestamp per vehicle.',
    category: 'Documents & Alerts',
    params: ['vehicle', 'dateRange'],
    columns: [
      { title: 'Date', dataIndex: 'date', key: 'date' },
      { title: 'Vehicle No.', dataIndex: 'vehicle_number', key: 'vn' },
      { title: 'Direction', dataIndex: 'direction', key: 'dir' },
      { title: 'Speed (RPM)', dataIndex: 'speed_rpm', key: 'rpm', render: v => v?.toFixed(1) },
      { title: 'Rotations', dataIndex: 'rotations', key: 'rot' },
      { title: 'Timestamp', dataIndex: 'timestamp', key: 'ts', render: v => v ? formatTime(v, 'DD MMM YYYY HH:mm', userTz) : '-' },
    ],
    apiFn: reportsAPI.rotationInstances,
  },
  ]
}

const CATEGORIES = ['Vehicle', 'Trip', 'Driver', 'Geofence', 'Expense & Maintenance', 'Documents & Alerts']

const CATEGORY_ICON: Record<string, React.ReactNode> = {
  'Vehicle': <CarOutlined />,
  'Trip': <ThunderboltOutlined />,
  'Driver': <UserOutlined />,
  'Geofence': <EnvironmentOutlined />,
  'Expense & Maintenance': <DollarOutlined />,
  'Documents & Alerts': <AlertOutlined />,
}

// ─── Main Component ───────────────────────────────────────────────────────

export default function ReportsPage() {
  const { user } = useAuthStore()
  const isAdmin = user?.is_admin
  const userTz = useUserTimezone()
  const REPORTS = useMemo(() => getReports(userTz), [userTz])

  const [activeCategory, setActiveCategory] = useState('Vehicle')
  const [infoReport, setInfoReport] = useState<ReportDef | null>(null)
  const [generateReport, setGenerateReport] = useState<ReportDef | null>(null)
  const [resultReport, setResultReport] = useState<ReportDef | null>(null)
  const [resultData, setResultData] = useState<any[]>([])

  // admin user filter (applied to all reports)
  const [filterUserID, setFilterUserID] = useState<string>('')

  // generate modal params
  const [dateRange, setDateRange] = useState<TimeRange | null>(null)
  const [vehicleId, setVehicleId] = useState<string>('')
  const [driverId, setDriverId] = useState<string>('')
  const [alertType, setAlertType] = useState<string>('')

  const { data: historyRes } = useQuery({
    queryKey: ['report-history'],
    queryFn: reportsAPI.getHistory,
    staleTime: 60000,
  })
  const history: Record<string, { generated_at: string; row_count: number }> = historyRes?.data || {}

  const { data: usersRes } = useQuery({
    queryKey: ['admin-users-list-reports'],
    queryFn: () => adminAPI.listUsers({ page_size: 200 }),
    enabled: !!isAdmin,
  })
  const usersList: any[] = (usersRes?.data?.data || []).filter((u: any) => !u.is_admin)

  const { data: vehiclesRes } = useQuery({
    queryKey: ['vehicles-list-report', filterUserID],
    queryFn: () => vehiclesAPI.list({ page_size: 200, ...(isAdmin && filterUserID ? { filter_user_id: filterUserID } : {}) }),
  })
  const vehicles = vehiclesRes?.data?.data || []

  const { data: driversRes } = useQuery({
    queryKey: ['drivers-list-report', filterUserID],
    queryFn: () => driversAPI.list({ page_size: 200, ...(isAdmin && filterUserID ? { filter_user_id: filterUserID } : {}) }),
  })
  const drivers = driversRes?.data?.data || []

  const recordMutation = useMutation({
    mutationFn: reportsAPI.recordHistory,
  })

  const generateMutation = useMutation({
    mutationFn: async (report: ReportDef) => {
      const params: Record<string, string> = {}
      if (dateRange?.date_from) params.date_from = dateRange.date_from
      if (dateRange?.date_to) params.date_to = dateRange.date_to
      if (vehicleId) params.vehicle_id = vehicleId
      if (driverId) params.driver_id = driverId
      if (alertType) params.alert_type = alertType
      if (isAdmin && filterUserID) params.filter_user_id = filterUserID
      const res = await report.apiFn(params)
      return { report, data: res?.data || [] }
    },
    onSuccess: ({ report, data }) => {
      const rows = Array.isArray(data) ? data : []
      setResultData(rows)
      setResultReport(report)
      setGenerateReport(null)
      recordMutation.mutate({ report_type: report.key, row_count: rows.length, parameters: {} })
    },
    onError: () => {
      message.error('Failed to generate report')
    },
  })

  const filtered = REPORTS.filter(r => r.category === activeCategory)

  return (
    <div>
      {/* Header */}
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: 24, flexWrap: 'wrap', gap: 12 }}>
        <div>
          <Title level={3} style={{ margin: 0 }}>Reports</Title>
          <Text type="secondary">Generate detailed fleet reports across vehicles, trips, drivers, and more</Text>
        </div>
        {isAdmin && (
          <Select
            style={{ width: 240 }}
            placeholder="Filter by user"
            allowClear
            value={filterUserID || undefined}
            onChange={(v) => { setFilterUserID(v ?? ''); setVehicleId(''); setDriverId('') }}
            options={[
              { value: '', label: 'All Users (Fleet-wide)' },
              ...usersList.map((u: any) => ({
                value: String(u.id),
                label: `${u.first_name} ${u.last_name} (${u.email})`,
              })),
            ]}
          />
        )}
      </div>
      {isAdmin && (
        <div style={{ marginBottom: 16 }}>
          <Text type="secondary" style={{ fontSize: 12 }}>
            Viewing:{' '}
            <Text strong style={{ fontSize: 12 }}>
              {filterUserID
                ? (() => { const u = usersList.find((u: any) => String(u.id) === filterUserID); return u ? `${u.first_name} ${u.last_name}` : `User #${filterUserID}` })()
                : 'All Users'}
            </Text>
            {!filterUserID && ' — combined data across all fleet users'}
          </Text>
        </div>
      )}

      {/* Category Tabs */}
      <Tabs
        activeKey={activeCategory}
        onChange={setActiveCategory}
        style={{ marginBottom: 24 }}
        items={CATEGORIES.map(cat => ({
          key: cat,
          label: (
            <Space>
              {CATEGORY_ICON[cat]}
              {cat}
              <Badge count={REPORTS.filter(r => r.category === cat).length} color="#6366f1" size="small" />
            </Space>
          ),
        }))}
      />

      {/* Report Cards Grid */}
      <Row gutter={[16, 16]}>
        {filtered.map(report => {
          const h = history[report.key]
          return (
            <Col xs={24} sm={12} lg={8} key={report.key}>
              <Card
                style={{
                  borderRadius: 12,
                  border: '1px solid #f0f0f0',
                  boxShadow: '0 2px 8px rgba(0,0,0,0.06)',
                  height: '100%',
                  display: 'flex',
                  flexDirection: 'column',
                }}
                bodyStyle={{ display: 'flex', flexDirection: 'column', height: '100%', padding: '20px' }}
              >
                {/* Card header: title + info icon */}
                <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', marginBottom: 8 }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
                    <div style={{ width: 8, height: 8, borderRadius: '50%', background: '#6366f1', flexShrink: 0 }} />
                    <Text strong style={{ fontSize: 14, lineHeight: '1.3' }}>{report.title}</Text>
                  </div>
                  <Tooltip title="View report details">
                    <Button
                      type="text"
                      size="small"
                      icon={<InfoCircleOutlined style={{ color: '#6366f1' }} />}
                      onClick={() => setInfoReport(report)}
                      style={{ flexShrink: 0 }}
                    />
                  </Tooltip>
                </div>

                {/* Description */}
                <Paragraph
                  ellipsis={{ rows: 3 }}
                  style={{ fontSize: 12, color: '#6b7280', marginBottom: 12, flex: 1 }}
                >
                  {report.description}
                </Paragraph>

                {/* Last generated */}
                <Text style={{ fontSize: 11, color: '#9ca3af', display: 'block', marginBottom: 12 }}>
                  {h
                    ? <>Last Generated: <strong>{formatTime(h.generated_at, 'DD MMM YYYY HH:mm', userTz)}</strong> &middot; {h.row_count} rows</>
                    : 'Not yet generated'
                  }
                </Text>

                {/* Generate button */}
                <Button
                  type="primary"
                  icon={<PlayCircleOutlined />}
                  block
                  style={{ background: '#6366f1', borderColor: '#6366f1', borderRadius: 8 }}
                  onClick={() => {
                    setDateRange(null)
                    setVehicleId('')
                    setDriverId('')
                    setAlertType('')
                    setGenerateReport(report)

                  }}
                >
                  Generate Report
                </Button>
              </Card>
            </Col>
          )
        })}
      </Row>

      {/* Info Modal */}
      <Modal
        title={
          <Space>
            <InfoCircleOutlined style={{ color: '#6366f1' }} />
            {infoReport?.title}
          </Space>
        }
        open={!!infoReport}
        onCancel={() => setInfoReport(null)}
        footer={[
          <Button key="close" onClick={() => setInfoReport(null)}>Close</Button>,
          <Button
            key="generate"
            type="primary"
            icon={<PlayCircleOutlined />}
            style={{ background: '#6366f1', borderColor: '#6366f1' }}
            onClick={() => {
              setGenerateReport(infoReport)
              setInfoReport(null)
              setDateRange(null)

              setVehicleId('')
              setDriverId('')
              setAlertType('')
            }}
          >
            Generate Report
          </Button>,
        ]}
        width={580}
      >
        {infoReport && (
          <>
            <Paragraph style={{ marginBottom: 16 }}>{infoReport.description}</Paragraph>
            <Text strong>Columns in this report:</Text>
            <div style={{ marginTop: 8 }}>
              {infoReport.columns.map(col => (
                <Tag key={col.key} style={{ marginBottom: 6 }}>{col.title}</Tag>
              ))}
            </div>
          </>
        )}
      </Modal>

      {/* Generate Modal */}
      <Modal
        title={
          <Space>
            <PlayCircleOutlined style={{ color: '#6366f1' }} />
            Generate: {generateReport?.title}
          </Space>
        }
        open={!!generateReport}
        onCancel={() => setGenerateReport(null)}
        footer={[
          <Button key="cancel" onClick={() => setGenerateReport(null)}>Cancel</Button>,
          <Button
            key="generate"
            type="primary"
            loading={generateMutation.isPending}
            icon={<PlayCircleOutlined />}
            style={{ background: '#6366f1', borderColor: '#6366f1' }}
            onClick={() => generateReport && generateMutation.mutate(generateReport)}
          >
            Generate
          </Button>,
        ]}
        width={500}
      >
        {generateReport && (
          <div style={{ display: 'flex', flexDirection: 'column', gap: 16 }}>
            {generateReport.params.includes('dateRange') && (
              <div>
                <Text strong style={{ display: 'block', marginBottom: 8 }}>Date Range</Text>
                <TimeRangeSelector
                  onChange={setDateRange}
                  defaultPreset="today"
                />
              </div>
            )}
            {generateReport.params.includes('vehicle') && (
              <div>
                <Text strong style={{ display: 'block', marginBottom: 6 }}>Vehicle <Text type="secondary">(optional)</Text></Text>
                <Select
                  placeholder="All vehicles"
                  allowClear
                  style={{ width: '100%' }}
                  value={vehicleId || undefined}
                  onChange={v => setVehicleId(v || '')}
                  showSearch
                  optionFilterProp="children"
                >
                  {vehicles.map((v: any) => (
                    <Select.Option key={v.id} value={String(v.id)}>
                      {v.registration_number} — {v.name}
                    </Select.Option>
                  ))}
                </Select>
              </div>
            )}
            {generateReport.params.includes('driver') && (
              <div>
                <Text strong style={{ display: 'block', marginBottom: 6 }}>Driver <Text type="secondary">(optional)</Text></Text>
                <Select
                  placeholder="All drivers"
                  allowClear
                  style={{ width: '100%' }}
                  value={driverId || undefined}
                  onChange={v => setDriverId(v || '')}
                  showSearch
                  optionFilterProp="children"
                >
                  {drivers.map((d: any) => (
                    <Select.Option key={d.id} value={String(d.id)}>
                      {d.first_name} {d.last_name} {d.employee_id ? `(${d.employee_id})` : ''}
                    </Select.Option>
                  ))}
                </Select>
              </div>
            )}
            {generateReport.params.includes('alertType') && (
              <div>
                <Text strong style={{ display: 'block', marginBottom: 6 }}>Alert Type <Text type="secondary">(optional)</Text></Text>
                <Select
                  placeholder="All alert types"
                  allowClear
                  style={{ width: '100%' }}
                  value={alertType || undefined}
                  onChange={v => setAlertType(v || '')}
                >
                  {['overspeed', 'idle', 'geofence_enter', 'geofence_exit', 'harsh_brake', 'harsh_accel', 'sos', 'low_battery'].map(t => (
                    <Select.Option key={t} value={t}>{t}</Select.Option>
                  ))}
                </Select>
              </div>
            )}
          </div>
        )}
      </Modal>

      {/* Results Modal */}
      <Modal
        title={
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', paddingRight: 32 }}>
            <Space>
              <FileTextOutlined style={{ color: '#6366f1' }} />
              {resultReport?.title} — {resultData.length} rows
            </Space>
            <Button
              icon={<DownloadOutlined />}
              size="small"
              onClick={() => resultReport && exportToCSV(resultData, resultReport.columns, `${resultReport.key}-${dayjs.utc().format('YYYY-MM-DD')}.csv`)}
            >
              Export CSV
            </Button>
          </div>
        }
        open={!!resultReport}
        onCancel={() => { setResultReport(null); setResultData([]) }}
        footer={null}
        width="90vw"
        style={{ maxWidth: 1200 }}
      >
        {resultData.length === 0 ? (
          <div style={{ textAlign: 'center', padding: '40px 0', color: '#9ca3af' }}>
            <FileTextOutlined style={{ fontSize: 48, marginBottom: 12 }} />
            <div>No data found for the selected filters.</div>
          </div>
        ) : (
          <Table
            dataSource={resultData}
            columns={resultReport?.columns || []}
            rowKey={(r: any, i?: number) => r.id ?? r.trip_id ?? i ?? 0}
            pagination={{ pageSize: 20, showSizeChanger: true }}
            size="small"
            scroll={{ x: 'max-content' }}
          />
        )}
      </Modal>

      {/* Full-screen generating overlay */}
      {generateMutation.isPending && (
        <div style={{
          position: 'fixed', inset: 0, background: 'rgba(255,255,255,0.7)',
          display: 'flex', alignItems: 'center', justifyContent: 'center', zIndex: 9999,
        }}>
          <Spin size="large" tip="Generating report..." />
        </div>
      )}
    </div>
  )
}
