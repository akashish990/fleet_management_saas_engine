import { useState } from 'react'
import { Button, Drawer, Typography, Switch, Slider, Divider } from 'antd'
import { SettingOutlined, CheckOutlined } from '@ant-design/icons'

const { Text } = Typography

export type MapStyle = 'voyager' | 'road' | 'light' | 'satellite' | 'dark'

export type MapOptions = {
  style: MapStyle
  showVehicleNumber: boolean
  showTraffic: boolean
  showGeofence: boolean
  iconSize: number
}

export const DEFAULT_MAP_OPTIONS: MapOptions = {
  style: 'voyager',
  showVehicleNumber: true,
  showTraffic: false,
  showGeofence: false,
  iconSize: 30,
}

// Road = Esri World Street Map (closest free tile to Google Maps — English labels, clear road hierarchy)
// Light = CartoDB Positron (clean minimal, English)
// Dark = CartoDB Dark Matter
// Satellite = Esri World Imagery
export const TILE_URLS: Record<MapStyle, string> = {
  voyager:   'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png',
  road:      'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
  light:     'https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png',
  satellite: 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
  dark:      'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png',
}

export const TILE_ATTRIBUTIONS: Record<MapStyle, string> = {
  voyager:   '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> &copy; <a href="https://carto.com/">CARTO</a>',
  road:      '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>',
  light:     '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> &copy; <a href="https://carto.com/">CARTO</a>',
  satellite: '&copy; <a href="https://www.esri.com/">Esri</a>, Maxar, Earthstar Geographics',
  dark:      '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> &copy; <a href="https://carto.com/">CARTO</a>',
}

const STYLE_OPTIONS: { key: MapStyle; label: string; previewUrl: string; bg: string }[] = [
  {
    key: 'voyager',
    label: 'Fleet',
    previewUrl: 'https://a.basemaps.cartocdn.com/rastertiles/voyager/10/609/391.png',
    bg: '#e7f0ed',
  },
  {
    key: 'road',
    label: 'Road',
    previewUrl: 'https://a.tile.openstreetmap.org/10/609/391.png',
    bg: '#e8efe9',
  },
  {
    key: 'light',
    label: 'Light',
    previewUrl: 'https://a.basemaps.cartocdn.com/light_all/10/609/391.png',
    bg: '#f5f5f0',
  },
  {
    key: 'satellite',
    label: 'Satellite',
    previewUrl: 'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/10/391/609',
    bg: '#2d4a3e',
  },
  {
    key: 'dark',
    label: 'Dark',
    previewUrl: 'https://a.basemaps.cartocdn.com/dark_all/10/609/391.png',
    bg: '#1a1a2e',
  },
]

type Props = {
  value: MapOptions
  onChange: (opts: MapOptions) => void
}

const TOGGLES = [
  { key: 'showVehicleNumber', label: 'Vehicle Numbers', desc: 'Show reg plates on markers' },
  { key: 'showTraffic',       label: 'Traffic Layer',   desc: 'Overlay traffic conditions' },
  { key: 'showGeofence',      label: 'Geofences',       desc: 'Show geofence boundaries' },
]

export default function MapOptionsPanel({ value, onChange }: Props) {
  const [open, setOpen] = useState(false)
  const [draft, setDraft] = useState<MapOptions>(value)

  function openPanel() {
    setDraft(value)
    setOpen(true)
  }

  function apply() {
    onChange(draft)
    setOpen(false)
  }

  return (
    <>
      {/* Trigger button */}
      <button
        onClick={openPanel}
        style={{
          position: 'absolute',
          top: 12,
          right: 12,
          zIndex: 1000,
          display: 'flex',
          alignItems: 'center',
          gap: 6,
          padding: '7px 13px',
          background: 'rgba(255,255,255,0.96)',
          backdropFilter: 'blur(10px)',
          WebkitBackdropFilter: 'blur(10px)',
          border: '1px solid rgba(255,255,255,0.8)',
          borderRadius: 10,
          boxShadow: '0 2px 12px rgba(15,23,42,0.14)',
          cursor: 'pointer',
          fontFamily: "'Inter', sans-serif",
          fontSize: 12,
          fontWeight: 600,
          color: '#0F172A',
          letterSpacing: '-0.01em',
          transition: 'box-shadow 0.2s',
        }}
        onMouseEnter={e => ((e.currentTarget as HTMLButtonElement).style.boxShadow = '0 4px 18px rgba(15,23,42,0.2)')}
        onMouseLeave={e => ((e.currentTarget as HTMLButtonElement).style.boxShadow = '0 2px 12px rgba(15,23,42,0.14)')}
      >
        <SettingOutlined style={{ fontSize: 13 }} />
        Map Options
      </button>

      <Drawer
        title={
          <div style={{ display: 'flex', alignItems: 'center', gap: 10 }}>
            <div style={{
              width: 32, height: 32, borderRadius: 8,
              background: 'linear-gradient(135deg, #4F46E5, #7C3AED)',
              display: 'flex', alignItems: 'center', justifyContent: 'center',
            }}>
              <SettingOutlined style={{ color: 'white', fontSize: 14 }} />
            </div>
            <div>
              <div style={{ fontWeight: 700, fontSize: 15, color: '#0F172A', lineHeight: 1.2 }}>Map Options</div>
              <div style={{ fontSize: 11, color: '#94A3B8', fontWeight: 400 }}>Customize your map view</div>
            </div>
          </div>
        }
        placement="right"
        width={340}
        open={open}
        onClose={() => setOpen(false)}
        styles={{
          header: { borderBottom: '1px solid #F1F5F9', padding: '16px 20px' },
          body: { padding: '20px', background: '#FAFAFA' },
          footer: { padding: '14px 20px', borderTop: '1px solid #F1F5F9', background: 'white' },
        }}
        footer={
          <Button
            type="primary"
            block
            size="large"
            onClick={apply}
            style={{
              background: 'linear-gradient(135deg, #4F46E5, #7C3AED)',
              border: 'none',
              borderRadius: 10,
              fontWeight: 700,
              height: 44,
              fontSize: 14,
              letterSpacing: '-0.01em',
              boxShadow: '0 4px 14px rgba(79,70,229,0.4)',
            }}
          >
            Apply Changes
          </Button>
        }
      >
        {/* Map Style */}
        <section style={{ marginBottom: 24 }}>
          <Text style={{
            fontSize: 10, fontWeight: 700, color: '#94A3B8',
            textTransform: 'uppercase', letterSpacing: '0.08em', display: 'block', marginBottom: 12,
          }}>
            Map Style
          </Text>
          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr 1fr', gap: 8 }}>
            {STYLE_OPTIONS.map(s => {
              const selected = draft.style === s.key
              return (
                <div
                  key={s.key}
                  onClick={() => setDraft(d => ({ ...d, style: s.key }))}
                  style={{ cursor: 'pointer', textAlign: 'center' }}
                >
                  <div style={{
                    height: 60,
                    borderRadius: 10,
                    border: selected ? '2.5px solid #4F46E5' : '2.5px solid #E2E8F0',
                    overflow: 'hidden',
                    boxShadow: selected
                      ? '0 0 0 3px rgba(79,70,229,0.18), 0 2px 8px rgba(0,0,0,0.1)'
                      : '0 1px 4px rgba(0,0,0,0.08)',
                    transition: 'all 0.18s',
                    background: s.bg,
                    position: 'relative',
                  }}>
                    <img
                      src={s.previewUrl}
                      alt={s.label}
                      style={{ width: '100%', height: '100%', objectFit: 'cover', display: 'block' }}
                      onError={(e: any) => {
                        e.target.style.display = 'none'
                        e.target.parentElement.style.background = s.bg
                      }}
                    />
                    {selected && (
                      <div style={{
                        position: 'absolute', inset: 0,
                        background: 'rgba(79,70,229,0.15)',
                        display: 'flex', alignItems: 'center', justifyContent: 'center',
                      }}>
                        <div style={{
                          width: 18, height: 18, borderRadius: '50%',
                          background: '#4F46E5',
                          display: 'flex', alignItems: 'center', justifyContent: 'center',
                        }}>
                          <CheckOutlined style={{ color: 'white', fontSize: 10 }} />
                        </div>
                      </div>
                    )}
                  </div>
                  <Text style={{
                    fontSize: 10, marginTop: 5, display: 'block',
                    color: selected ? '#4F46E5' : '#64748B',
                    fontWeight: selected ? 700 : 500,
                    letterSpacing: '-0.01em',
                  }}>
                    {s.label}
                  </Text>
                </div>
              )
            })}
          </div>
        </section>

        <Divider style={{ margin: '0 0 20px', borderColor: '#F1F5F9' }} />

        {/* Map View Toggles */}
        <section style={{ marginBottom: 24 }}>
          <Text style={{
            fontSize: 10, fontWeight: 700, color: '#94A3B8',
            textTransform: 'uppercase', letterSpacing: '0.08em', display: 'block', marginBottom: 12,
          }}>
            Layers & Overlays
          </Text>
          <div style={{ background: 'white', borderRadius: 12, border: '1px solid #E2E8F0', overflow: 'hidden' }}>
            {TOGGLES.map((item, idx) => (
              <div
                key={item.key}
                style={{
                  display: 'flex',
                  justifyContent: 'space-between',
                  alignItems: 'center',
                  padding: '13px 16px',
                  borderBottom: idx < TOGGLES.length - 1 ? '1px solid #F8FAFC' : 'none',
                }}
              >
                <div>
                  <Text style={{ fontSize: 13, fontWeight: 600, color: '#0F172A', display: 'block', lineHeight: 1.3 }}>
                    {item.label}
                  </Text>
                  <Text style={{ fontSize: 11, color: '#94A3B8' }}>{item.desc}</Text>
                </div>
                <Switch
                  checked={draft[item.key as keyof MapOptions] as boolean}
                  onChange={v => setDraft(d => ({ ...d, [item.key]: v }))}
                  style={{
                    background: (draft[item.key as keyof MapOptions] as boolean) ? '#4F46E5' : undefined,
                    flexShrink: 0,
                  }}
                />
              </div>
            ))}
          </div>
        </section>

        <Divider style={{ margin: '0 0 20px', borderColor: '#F1F5F9' }} />

        {/* Icon Size */}
        <section>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 14 }}>
            <Text style={{
              fontSize: 10, fontWeight: 700, color: '#94A3B8',
              textTransform: 'uppercase', letterSpacing: '0.08em',
            }}>
              Vehicle Icon Size
            </Text>
            <span style={{
              fontSize: 11, fontWeight: 700, color: '#4F46E5',
              background: '#EEF2FF', padding: '2px 8px', borderRadius: 6,
            }}>
              {draft.iconSize}px
            </span>
          </div>
          <div style={{ background: 'white', borderRadius: 12, padding: '14px 16px', border: '1px solid #E2E8F0' }}>
            <Slider
              min={22}
              max={44}
              value={draft.iconSize}
              onChange={v => setDraft(d => ({ ...d, iconSize: v }))}
              styles={{
                track: { background: '#4F46E5' },
                handle: { borderColor: '#4F46E5', boxShadow: '0 0 0 3px rgba(79,70,229,0.2)' },
              }}
              tooltip={{ formatter: null }}
            />
            <div style={{ display: 'flex', justifyContent: 'space-between', marginTop: -6 }}>
              <Text style={{ fontSize: 10, color: '#94A3B8', fontWeight: 500 }}>Small</Text>
              <Text style={{ fontSize: 10, color: '#94A3B8', fontWeight: 500 }}>Large</Text>
            </div>
          </div>
        </section>
      </Drawer>
    </>
  )
}
