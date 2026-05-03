import { useState, useEffect } from 'react'
import { Button, DatePicker, Space } from 'antd'
import { Dayjs } from 'dayjs'
import { dayjs, nowTz, toUTCString } from '../../utils/time'
import { useUserTimezone } from '../../store/authStore'

const { RangePicker } = DatePicker

export type TimeRange = {
  date_from: string
  date_to: string
}

type Preset = {
  label: string
  key: string
  getRange: (tz: string) => [Dayjs, Dayjs]
}

const PRESETS: Preset[] = [
  {
    label: 'Today',
    key: 'today',
    getRange: (tz) => [nowTz(tz).startOf('day'), nowTz(tz).endOf('day')],
  },
  {
    label: 'Last 24h',
    key: 'last24h',
    getRange: (tz) => [nowTz(tz).subtract(24, 'hour'), nowTz(tz)],
  },
  {
    label: 'Yesterday',
    key: 'yesterday',
    getRange: (tz) => [
      nowTz(tz).subtract(1, 'day').startOf('day'),
      nowTz(tz).subtract(1, 'day').endOf('day'),
    ],
  },
  {
    label: 'Last 7 Days',
    key: 'last7',
    getRange: (tz) => [nowTz(tz).subtract(6, 'day').startOf('day'), nowTz(tz).endOf('day')],
  },
  {
    label: 'Last 30 Days',
    key: 'last30',
    getRange: (tz) => [nowTz(tz).subtract(29, 'day').startOf('day'), nowTz(tz).endOf('day')],
  },
]

type Props = {
  onChange: (range: TimeRange) => void
  defaultPreset?: string
}

export default function TimeRangeSelector({ onChange, defaultPreset = 'today' }: Props) {
  const userTz = useUserTimezone()
  const initial = PRESETS.find(p => p.key === defaultPreset) ?? PRESETS[0]
  const [activeKey, setActiveKey] = useState<string>(initial.key)
  const [customRange, setCustomRange] = useState<[Dayjs, Dayjs] | null>(null)

  useEffect(() => {
    const [from, to] = initial.getRange(userTz)
    onChange({ date_from: toUTCString(from, userTz), date_to: toUTCString(to, userTz) })
  }, []) // eslint-disable-line react-hooks/exhaustive-deps

  function selectPreset(preset: Preset) {
    setActiveKey(preset.key)
    setCustomRange(null)
    const [from, to] = preset.getRange(userTz)
    onChange({ date_from: toUTCString(from, userTz), date_to: toUTCString(to, userTz) })
  }

  function handleCustomRange(dates: any) {
    if (!dates || !dates[0] || !dates[1]) return
    const from: Dayjs = dates[0]
    const to: Dayjs = dates[1].endOf('day')
    setCustomRange([from, to])
    setActiveKey('custom')
    // Treat the picked date/time as being in the user's timezone, convert to UTC for API
    onChange({ date_from: toUTCString(from, userTz), date_to: toUTCString(to, userTz) })
  }

  return (
    <Space wrap size={4}>
      {PRESETS.map(preset => (
        <Button
          key={preset.key}
          size="small"
          type={activeKey === preset.key ? 'primary' : 'default'}
          onClick={() => selectPreset(preset)}
          style={
            activeKey === preset.key
              ? { background: '#0d9b8e', borderColor: '#0d9b8e' }
              : {}
          }
        >
          {preset.label}
        </Button>
      ))}
      <RangePicker
        size="small"
        value={customRange}
        onChange={handleCustomRange}
        disabledDate={d => d && d.isAfter(dayjs())}
        placeholder={['Custom From', 'Custom To']}
        allowClear
        style={{ borderColor: activeKey === 'custom' ? '#0d9b8e' : undefined }}
      />
    </Space>
  )
}
