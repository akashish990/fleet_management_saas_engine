import { useState } from 'react'
import {
  Card, Table, Button, Space, Tag, Typography, Modal, Form, Input, InputNumber,
  Select, Row, Col, Popconfirm, Divider, Switch, Empty, Spin
} from 'antd'
import { PlusOutlined, EditOutlined, DeleteOutlined, TeamOutlined, CloseOutlined } from '@ant-design/icons'
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { geofencesAPI, vehiclesAPI } from '../../api/endpoints'
import { message } from 'antd'
import { MapContainer, TileLayer, Circle, useMapEvents } from 'react-leaflet'
import L from 'leaflet'
import MapOptionsPanel, {
  DEFAULT_MAP_OPTIONS, MapOptions, TILE_URLS, TILE_ATTRIBUTIONS,
} from '../../components/common/MapOptionsPanel'

delete (L.Icon.Default.prototype as any)._getIconUrl
L.Icon.Default.mergeOptions({
  iconUrl: 'https://unpkg.com/leaflet@1.9.4/dist/images/marker-icon.png',
  shadowUrl: 'https://unpkg.com/leaflet@1.9.4/dist/images/marker-shadow.png',
})

const { Title, Text } = Typography

function MapClickCapture({ onSelect }: { onSelect: (lat: number, lng: number) => void }) {
  useMapEvents({
    click(e) { onSelect(e.latlng.lat, e.latlng.lng) },
  })
  return null
}

export default function GeofencePage() {
  const [form] = Form.useForm()
  const [assignForm] = Form.useForm()
  const [modalOpen, setModalOpen] = useState(false)
  const [vehicleModalOpen, setVehicleModalOpen] = useState(false)
  const [editingId, setEditingId] = useState<number | null>(null)
  const [managingGeofence, setManagingGeofence] = useState<any>(null)
  const [selectedCenter, setSelectedCenter] = useState<[number, number] | null>(null)
  const [mapOptions, setMapOptions] = useState<MapOptions>(DEFAULT_MAP_OPTIONS)
  const qc = useQueryClient()

  const { data: res, isLoading } = useQuery({
    queryKey: ['geofences'],
    queryFn: geofencesAPI.list,
  })

  const { data: vehiclesRes } = useQuery({
    queryKey: ['vehicles-all'],
    queryFn: () => vehiclesAPI.list({ page_size: 200 }),
  })

  // Fetch detail (assignments) for the geofence being managed
  const { data: gfDetailRes, isLoading: detailLoading } = useQuery({
    queryKey: ['geofence-detail', managingGeofence?.id],
    queryFn: () => geofencesAPI.get(managingGeofence.id),
    enabled: !!managingGeofence?.id,
  })

  const geofences = res?.data || []
  const allVehicles: any[] = vehiclesRes?.data?.data || []
  const assignments: any[] = gfDetailRes?.data?.assignments || []

  const assignedVehicleIds = new Set(assignments.map((a: any) => a.vehicle_id))
  const availableVehicles = allVehicles.filter((v: any) => !assignedVehicleIds.has(v.id))

  const saveMutation = useMutation({
    mutationFn: (data: any) =>
      editingId ? geofencesAPI.update(editingId, data) : geofencesAPI.create(data),
    onSuccess: () => {
      message.success(editingId ? 'Geofence updated' : 'Geofence created')
      qc.invalidateQueries({ queryKey: ['geofences'] })
      setModalOpen(false)
      form.resetFields()
      setEditingId(null)
      setSelectedCenter(null)
    },
    onError: (err: any) => message.error(err?.response?.data?.error || 'Failed to save geofence'),
  })

  const deleteMutation = useMutation({
    mutationFn: geofencesAPI.delete,
    onSuccess: () => {
      message.success('Geofence deleted')
      qc.invalidateQueries({ queryKey: ['geofences'] })
    },
    onError: (err: any) => message.error(err?.response?.data?.error || 'Failed to delete geofence'),
  })

  const assignMutation = useMutation({
    mutationFn: (data: any) => geofencesAPI.assignVehicle(managingGeofence.id, data),
    onSuccess: () => {
      message.success('Vehicle assigned')
      qc.invalidateQueries({ queryKey: ['geofence-detail', managingGeofence?.id] })
      assignForm.resetFields()
    },
    onError: (err: any) => message.error(err?.response?.data?.error || 'Failed to assign vehicle'),
  })

  const unassignMutation = useMutation({
    mutationFn: ({ vehicleId }: { vehicleId: number }) =>
      geofencesAPI.unassignVehicle(managingGeofence.id, vehicleId),
    onSuccess: () => {
      message.success('Vehicle removed')
      qc.invalidateQueries({ queryKey: ['geofence-detail', managingGeofence?.id] })
    },
    onError: (err: any) => message.error(err?.response?.data?.error || 'Failed to remove vehicle'),
  })

  const handleMapClick = (lat: number, lng: number) => {
    setSelectedCenter([lat, lng])
    form.setFieldsValue({ center_lat: lat, center_lng: lng })
  }

  const handleSubmit = (values: any) => {
    const data = {
      ...values,
      center_lat: parseFloat(selectedCenter?.[0] ?? values.center_lat) || 0,
      center_lng: parseFloat(selectedCenter?.[1] ?? values.center_lng) || 0,
      radius_m: parseFloat(values.radius_m) || 500,
      color: typeof values.color === 'string' ? values.color : '#FF5733',
    }
    saveMutation.mutate(data)
  }

  const getVehicleName = (vehicleId: number) => {
    const v = allVehicles.find((v: any) => v.id === vehicleId)
    return v ? v.name : `Vehicle #${vehicleId}`
  }

  const columns = [
    {
      title: 'Name',
      key: 'name',
      render: (_: any, r: any) => (
        <Space>
          <div style={{ width: 16, height: 16, borderRadius: 4, background: r.color || '#FF5733' }} />
          <Text strong style={{ fontSize: 13 }}>{r.name}</Text>
        </Space>
      ),
    },
    {
      title: 'Shape',
      dataIndex: 'shape_type',
      key: 'shape',
      render: (t: string) => <Tag>{t?.charAt(0).toUpperCase() + t?.slice(1)}</Tag>,
    },
    {
      title: 'Description',
      dataIndex: 'description',
      key: 'desc',
      render: (t: string) => <Text type="secondary" style={{ fontSize: 12 }}>{t || '-'}</Text>,
    },
    {
      title: 'Status',
      dataIndex: 'is_active',
      key: 'status',
      render: (v: boolean) => (
        <Tag color={v ? 'success' : 'default'}>{v ? 'Active' : 'Inactive'}</Tag>
      ),
    },
    {
      title: 'Actions',
      key: 'actions',
      render: (_: any, r: any) => (
        <Space>
          <Button
            size="small"
            icon={<TeamOutlined />}
            onClick={() => { setManagingGeofence(r); setVehicleModalOpen(true) }}
          >
            Vehicles
          </Button>
          <Button size="small" icon={<EditOutlined />} onClick={() => {
            setEditingId(r.id)
            form.setFieldsValue(r)
            if (r.center_lat && r.center_lng) setSelectedCenter([r.center_lat, r.center_lng])
            setModalOpen(true)
          }} />
          <Popconfirm title="Delete geofence?" onConfirm={() => deleteMutation.mutate(r.id)}>
            <Button size="small" danger icon={<DeleteOutlined />} />
          </Popconfirm>
        </Space>
      ),
    },
  ]

  return (
    <div>
      <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: 24 }}>
        <div>
          <Title level={3} style={{ margin: 0 }}>Geofences</Title>
          <Text type="secondary">Define and manage geographic boundaries</Text>
        </div>
        <Button
          type="primary"
          icon={<PlusOutlined />}
          onClick={() => { setEditingId(null); form.resetFields(); setSelectedCenter(null); setModalOpen(true) }}
          style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
        >
          Create Geofence
        </Button>
      </div>

      {/* Preview Map */}
      <Card style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)', marginBottom: 16 }}>
        <div style={{ position: 'relative', borderRadius: 8, overflow: 'hidden' }}>
          <MapOptionsPanel value={mapOptions} onChange={setMapOptions} />
          <MapContainer center={[23.61, 58.49]} zoom={10} style={{ height: 300 }}>
            <TileLayer
              key={mapOptions.style}
              attribution={TILE_ATTRIBUTIONS[mapOptions.style]}
              url={TILE_URLS[mapOptions.style]}
            />
            {geofences.filter((g: any) => g.shape_type === 'circle' && g.center_lat).map((g: any) => (
              <Circle
                key={g.id}
                center={[g.center_lat, g.center_lng]}
                radius={g.radius_m || 500}
                pathOptions={{ color: g.color || '#FF5733', fillOpacity: 0.2 }}
              />
            ))}
          </MapContainer>
        </div>
      </Card>

      <Card style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}>
        <Table
          dataSource={geofences}
          columns={columns}
          rowKey="id"
          loading={isLoading}
          pagination={{ pageSize: 20 }}
          size="middle"
        />
      </Card>

      {/* Create/Edit Geofence Modal */}
      <Modal
        title={editingId ? 'Edit Geofence' : 'Create Geofence'}
        open={modalOpen}
        onCancel={() => { setModalOpen(false); form.resetFields(); setSelectedCenter(null) }}
        footer={null}
        width={760}
      >
        <Form form={form} layout="vertical" onFinish={handleSubmit}>
          <Row gutter={16}>
            <Col span={16}>
              <Form.Item name="name" label="Name" rules={[{ required: true }]}>
                <Input placeholder="e.g. Warehouse Zone A" />
              </Form.Item>
            </Col>
            <Col span={8}>
              <Form.Item name="shape_type" label="Shape" rules={[{ required: true }]} initialValue="circle">
                <Select options={[
                  { value: 'circle', label: 'Circle' },
                  { value: 'polygon', label: 'Polygon' },
                  { value: 'rectangle', label: 'Rectangle' },
                ]} />
              </Form.Item>
            </Col>
            <Col span={24}>
              <Form.Item name="description" label="Description">
                <Input.TextArea rows={2} />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="center_lat" label="Center Latitude">
                <InputNumber style={{ width: '100%' }} placeholder="Click map to set" step={0.0001} />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="center_lng" label="Center Longitude">
                <InputNumber style={{ width: '100%' }} placeholder="Click map to set" step={0.0001} />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="radius_m" label="Radius (meters)" initialValue={500}>
                <InputNumber style={{ width: '100%' }} min={100} />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="color" label="Color" initialValue="#FF5733">
                <Input type="color" style={{ width: '100%', height: 32 }} />
              </Form.Item>
            </Col>
          </Row>
          <div style={{ marginBottom: 16 }}>
            <Text style={{ display: 'block', marginBottom: 8 }} type="secondary">
              Click on the map to set the geofence center:
            </Text>
            <MapContainer center={selectedCenter || [23.61, 58.49]} zoom={12} style={{ height: 200, borderRadius: 8 }}>
              <TileLayer url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png" />
              <MapClickCapture onSelect={handleMapClick} />
              {selectedCenter && (
                <Circle
                  center={selectedCenter}
                  radius={form.getFieldValue('radius_m') || 500}
                  pathOptions={{ color: form.getFieldValue('color') || '#FF5733', fillOpacity: 0.3 }}
                />
              )}
            </MapContainer>
          </div>
          <div style={{ display: 'flex', justifyContent: 'flex-end', gap: 8 }}>
            <Button onClick={() => { setModalOpen(false); form.resetFields(); setSelectedCenter(null) }}>Cancel</Button>
            <Button
              type="primary"
              htmlType="submit"
              loading={saveMutation.isPending}
              style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
            >
              {editingId ? 'Update' : 'Create'}
            </Button>
          </div>
        </Form>
      </Modal>

      {/* Vehicle Assignment Modal */}
      <Modal
        title={
          <Space>
            <TeamOutlined />
            Assign Vehicles — {managingGeofence?.name}
          </Space>
        }
        open={vehicleModalOpen}
        onCancel={() => { setVehicleModalOpen(false); setManagingGeofence(null); assignForm.resetFields() }}
        footer={null}
        width={560}
      >
        {detailLoading ? (
          <div style={{ textAlign: 'center', padding: 32 }}><Spin /></div>
        ) : (
          <>
            {/* Currently Assigned Vehicles */}
            <Text strong style={{ fontSize: 13 }}>Assigned Vehicles</Text>
            {assignments.length === 0 ? (
              <Empty description="No vehicles assigned" style={{ margin: '16px 0' }} image={Empty.PRESENTED_IMAGE_SIMPLE} />
            ) : (
              <div style={{ marginTop: 8, marginBottom: 16 }}>
                {assignments.map((a: any) => (
                  <div key={a.id} style={{
                    display: 'flex', alignItems: 'center', justifyContent: 'space-between',
                    padding: '8px 12px', background: '#f8f9fa', borderRadius: 8, marginBottom: 8,
                  }}>
                    <Space>
                      <Text strong style={{ fontSize: 13 }}>{getVehicleName(a.vehicle_id)}</Text>
                      <Tag color={a.alert_on_enter ? 'blue' : 'default'} style={{ fontSize: 10 }}>
                        {a.alert_on_enter ? 'Alert Enter' : 'No Enter Alert'}
                      </Tag>
                      <Tag color={a.alert_on_exit ? 'orange' : 'default'} style={{ fontSize: 10 }}>
                        {a.alert_on_exit ? 'Alert Exit' : 'No Exit Alert'}
                      </Tag>
                    </Space>
                    <Popconfirm
                      title="Remove vehicle from geofence?"
                      onConfirm={() => unassignMutation.mutate({ vehicleId: a.vehicle_id })}
                    >
                      <Button size="small" type="text" danger icon={<CloseOutlined />} />
                    </Popconfirm>
                  </div>
                ))}
              </div>
            )}

            <Divider style={{ margin: '16px 0' }} />

            {/* Assign New Vehicle */}
            <Text strong style={{ fontSize: 13 }}>Assign a Vehicle</Text>
            <Form
              form={assignForm}
              layout="vertical"
              style={{ marginTop: 12 }}
              initialValues={{ alert_on_enter: true, alert_on_exit: true }}
              onFinish={(v) => assignMutation.mutate(v)}
            >
              <Form.Item name="vehicle_id" label="Vehicle" rules={[{ required: true, message: 'Select a vehicle' }]}>
                <Select
                  placeholder="Select vehicle"
                  showSearch
                  optionFilterProp="label"
                  options={availableVehicles.map((v: any) => ({ value: v.id, label: v.name }))}
                  notFoundContent={availableVehicles.length === 0 ? 'All vehicles already assigned' : 'No vehicles found'}
                />
              </Form.Item>
              <Row gutter={16}>
                <Col span={12}>
                  <Form.Item name="alert_on_enter" label="Alert on Enter" valuePropName="checked">
                    <Switch defaultChecked />
                  </Form.Item>
                </Col>
                <Col span={12}>
                  <Form.Item name="alert_on_exit" label="Alert on Exit" valuePropName="checked">
                    <Switch defaultChecked />
                  </Form.Item>
                </Col>
              </Row>
              <div style={{ display: 'flex', justifyContent: 'flex-end' }}>
                <Button
                  type="primary"
                  htmlType="submit"
                  loading={assignMutation.isPending}
                  style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
                >
                  Assign Vehicle
                </Button>
              </div>
            </Form>
          </>
        )}
      </Modal>
    </div>
  )
}
