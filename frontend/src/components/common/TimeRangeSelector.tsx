import { useState, useEffect } from 'react'
import { Button, DatePicker, Space } from 'antd'
import dayjs, { Dayjs } from 'dayjs'

const { RangePicker } = DatePicker

export type TimeRange = {
  date_from: string
  date_to: string
}

type Preset = {
  label: string
  key: string
  getRange: () => [Dayjs, Dayjs]
}

const PRESETS: Preset[] = [
  {
    label: 'Today',
    key: 'today',
    getRange: () => [dayjs().startOf('day'), dayjs().endOf('day')],
  },
  {
    label: 'Last 24h',
    key: 'last24h',
    getRange: () => [dayjs().subtract(24, 'hour'), dayjs()],
  },
  {
    label: 'Yesterday',
    key: 'yesterday',
    getRange: () => [dayjs().subtract(1, 'day').startOf('day'), dayjs().subtract(1, 'day').endOf('day')],
  },
  {
    label: 'Last 7 Days',
    key: 'last7',
    getRange: () => [dayjs().subtract(6, 'day').startOf('day'), dayjs().endOf('day')],
  },
  {
    label: 'Last 30 Days',
    key: 'last30',
    getRange: () => [dayjs().subtract(29, 'day').startOf('day'), dayjs().endOf('day')],
  },
]

type Props = {
  onChange: (range: TimeRange) => void
  defaultPreset?: string
}

export default function TimeRangeSelector({ onChange, defaultPreset = 'today' }: Props) {
  const initial = PRESETS.find(p => p.key === defaultPreset) ?? PRESETS[0]
  const [activeKey, setActiveKey] = useState<string>(initial.key)
  const [customRange, setCustomRange] = useState<[Dayjs, Dayjs] | null>(null)

  useEffect(() => {
    const [from, to] = initial.getRange()
    onChange({ date_from: from.format('YYYY-MM-DD HH:mm:ss'), date_to: to.format('YYYY-MM-DD HH:mm:ss') })
  }, []) // eslint-disable-line react-hooks/exhaustive-deps

  function selectPreset(preset: Preset) {
    setActiveKey(preset.key)
    setCustomRange(null)
    const [from, to] = preset.getRange()
    onChange({ date_from: from.format('YYYY-MM-DD HH:mm:ss'), date_to: to.format('YYYY-MM-DD HH:mm:ss') })
  }

  function handleCustomRange(dates: any) {
    if (!dates || !dates[0] || !dates[1]) return
    const [from, to]: [Dayjs, Dayjs] = [dates[0], dates[1].endOf('day')]
    setCustomRange([from, to])
    setActiveKey('custom')
    onChange({ date_from: from.format('YYYY-MM-DD HH:mm:ss'), date_to: to.format('YYYY-MM-DD HH:mm:ss') })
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
