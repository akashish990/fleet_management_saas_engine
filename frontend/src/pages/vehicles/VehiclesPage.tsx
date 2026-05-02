import { useState } from 'react'
import {
  Card, Table, Button, Space, Tag, Typography, Modal, Form,
  Input, Select, InputNumber, DatePicker, Tooltip, Badge, Popconfirm, Row, Col
} from 'antd'
import {
  PlusOutlined, EditOutlined, DeleteOutlined, CarOutlined,
  EyeOutlined, SearchOutlined, FilterOutlined
} from '@ant-design/icons'
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { vehiclesAPI, adminAPI } from '../../api/endpoints'
import { useAuthStore } from '../../store/authStore'
import { message } from 'antd'
import dayjs from 'dayjs'
import relativeTime from 'dayjs/plugin/relativeTime'

dayjs.extend(relativeTime)

const { Title, Text } = Typography

const statusColors: Record<string, string> = {
  active: 'success',
  inactive: 'default',
  maintenance: 'warning',
  decommissioned: 'error',
}

export default function VehiclesPage() {
  const [form] = Form.useForm()
  const [modalOpen, setModalOpen] = useState(false)
  const [editingId, setEditingId] = useState<number | null>(null)
  const [editingRecord, setEditingRecord] = useState<any>(null)
  const [filters, setFilters] = useState({ search: '', status: '', type: '', page: 1 })
  const queryClient = useQueryClient()
  const { user } = useAuthStore()
  const isAdmin = user?.is_admin

  const { data: res, isLoading } = useQuery({
    queryKey: ['vehicles', filters],
    queryFn: () => vehiclesAPI.list(filters),
  })

  const vehicles = res?.data?.data || []
  const total = res?.data?.total || 0

  const createMutation = useMutation({
    mutationFn: (data: any) =>
      editingId ? vehiclesAPI.update(editingId, data) : vehiclesAPI.create(data),
    onSuccess: () => {
      message.success(editingId ? 'Vehicle updated' : 'Vehicle created')
      queryClient.invalidateQueries({ queryKey: ['vehicles'] })
      setModalOpen(false)
      form.resetFields()
      setEditingId(null)
    },
    onError: (err: any) => {
      message.error(err.response?.data?.error || 'Operation failed')
    },
  })

  const deleteMutation = useMutation({
    mutationFn: vehiclesAPI.delete,
    onSuccess: () => {
      message.success('Vehicle deleted')
      queryClient.invalidateQueries({ queryKey: ['vehicles'] })
    },
  })

  const { data: devicesRes } = useQuery({
    queryKey: ['admin-devices'],
    queryFn: adminAPI.listDevices,
    enabled: !!isAdmin,
  })
  const devices: any[] = devicesRes?.data || []

  const assignDeviceMutation = useMutation({
    mutationFn: ({ vehicleId, deviceId }: { vehicleId: number; deviceId: number | null }) =>
      vehiclesAPI.assignDevice(vehicleId, deviceId),
    onSuccess: () => {
      message.success('Device assigned')
      queryClient.invalidateQueries({ queryKey: ['vehicles'] })
    },
    onError: (err: any) => {
      message.error(err.response?.data?.error || 'Failed to assign device')
    },
  })

  const handleEdit = (record: any) => {
    setEditingId(record.id)
    setEditingRecord(record)
    form.setFieldsValue({
      ...record,
      purchase_date:       record.purchase_date       ? dayjs(record.purchase_date)       : null,
      insurance_expiry:    record.insurance_expiry    ? dayjs(record.insurance_expiry)    : null,
      registration_expiry: record.registration_expiry ? dayjs(record.registration_expiry) : null,
      // Convert metres from DB → km for the input field
      odometer_km: record.odometer_m ? record.odometer_m / 1000 : null,
    })
    setModalOpen(true)
  }

  const handleSubmit = (values: any) => {
    const data: any = {
      ...values,
      purchase_date:       values.purchase_date?.toISOString()       ?? null,
      insurance_expiry:    values.insurance_expiry?.toISOString()    ?? null,
      registration_expiry: values.registration_expiry?.toISOString() ?? null,
    }
    delete data.odometer_km
    // Only convert odometer if the user actually entered a value — prevents
    // accidentally resetting it to 0 when the field is left untouched on edit
    if (values.odometer_km != null && values.odometer_km !== '') {
      data.odometer_m = Math.round(values.odometer_km * 1000)
    }
    createMutation.mutate(data)
  }

  const columns = [
    {
      title: 'Vehicle',
      key: 'vehicle',
      render: (_: any, record: any) => (
        <Space>
          <div style={{
            width: 40, height: 40, borderRadius: 8,
            background: 'linear-gradient(135deg, #667eea20, #764ba220)',
            display: 'flex', alignItems: 'center', justifyContent: 'center',
          }}>
            <CarOutlined style={{ fontSize: 18, color: '#667eea' }} />
          </div>
          <div>
            <Text strong style={{ fontSize: 13 }}>{record.name}</Text>
            <br />
            <Text type="secondary" style={{ fontSize: 11 }}>
              {record.make} {record.model} {record.year}
            </Text>
          </div>
        </Space>
      ),
    },
    {
      title: 'Reg. Number',
      dataIndex: 'registration_number',
      key: 'reg',
      render: (t: string) => <Tag color="blue">{t}</Tag>,
    },
    {
      title: 'Type',
      dataIndex: 'vehicle_type',
      key: 'type',
      render: (t: string) => <Tag>{t?.charAt(0).toUpperCase() + t?.slice(1)}</Tag>,
    },
    {
      title: 'Status',
      dataIndex: 'status',
      key: 'status',
      render: (s: string) => (
        <Badge status={statusColors[s] as any} text={s?.charAt(0).toUpperCase() + s?.slice(1)} />
      ),
    },
    {
      title: 'Live Status',
      key: 'live',
      render: (_: any, record: any) => {
        const pos = record.last_position
        if (!pos) return <Text type="secondary" style={{ fontSize: 11 }}>No data</Text>
        return (
          <Space direction="vertical" size={0}>
            <Text style={{ fontSize: 12 }}>
              {pos.ignition ? '🟢' : '🔴'} {pos.speed_kmh} km/h
            </Text>
            <Text type="secondary" style={{ fontSize: 11 }}>
              {dayjs(pos.timestamp).fromNow()}
            </Text>
          </Space>
        )
      },
    },
    {
      title: 'Odometer',
      dataIndex: 'odometer_m',
      key: 'odometer',
      render: (v: number) => (
        <Text style={{ fontSize: 12 }}>{(v / 1000).toFixed(0)} km</Text>
      ),
    },
    {
      title: 'Actions',
      key: 'actions',
      render: (_: any, record: any) => (
        <Space>
          <Tooltip title="Edit">
            <Button
              size="small"
              icon={<EditOutlined />}
              onClick={() => handleEdit(record)}
            />
          </Tooltip>
          <Popconfirm
            title="Delete this vehicle?"
            onConfirm={() => deleteMutation.mutate(record.id)}
          >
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
          <Title level={3} style={{ margin: 0 }}>Vehicles</Title>
          <Text type="secondary">Manage your fleet vehicles</Text>
        </div>
        <Button
          type="primary"
          icon={<PlusOutlined />}
          onClick={() => { setEditingId(null); setEditingRecord(null); form.resetFields(); setModalOpen(true) }}
          style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
        >
          Add Vehicle
        </Button>
      </div>

      {/* Filters */}
      <Card style={{ borderRadius: 12, border: 'none', marginBottom: 16, boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}>
        <Row gutter={16}>
          <Col xs={24} sm={10}>
            <Input
              placeholder="Search vehicles..."
              prefix={<SearchOutlined />}
              value={filters.search}
              onChange={(e) => setFilters(f => ({ ...f, search: e.target.value, page: 1 }))}
              allowClear
            />
          </Col>
          <Col xs={12} sm={7}>
            <Select
              placeholder="Status"
              value={filters.status || undefined}
              onChange={(v) => setFilters(f => ({ ...f, status: v || '', page: 1 }))}
              allowClear
              style={{ width: '100%' }}
              options={[
                { value: 'active', label: 'Active' },
                { value: 'inactive', label: 'Inactive' },
                { value: 'maintenance', label: 'Maintenance' },
                { value: 'decommissioned', label: 'Decommissioned' },
              ]}
            />
          </Col>
          <Col xs={12} sm={7}>
            <Select
              placeholder="Vehicle Type"
              value={filters.type || undefined}
              onChange={(v) => setFilters(f => ({ ...f, type: v || '', page: 1 }))}
              allowClear
              style={{ width: '100%' }}
              options={[
                { value: 'car', label: 'Car' },
                { value: 'truck', label: 'Truck' },
                { value: 'bus', label: 'Bus' },
                { value: 'van', label: 'Van' },
                { value: 'motorcycle', label: 'Motorcycle' },
              ]}
            />
          </Col>
        </Row>
      </Card>

      <Card style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}>
        <Table
          dataSource={vehicles}
          columns={columns}
          rowKey="id"
          loading={isLoading}
          pagination={{
            current: filters.page,
            pageSize: 20,
            total,
            onChange: (page) => setFilters(f => ({ ...f, page })),
            showSizeChanger: false,
            showTotal: (t) => `Total ${t} vehicles`,
          }}
          size="middle"
        />
      </Card>

      {/* Add/Edit Modal */}
      <Modal
        title={editingId ? 'Edit Vehicle' : 'Add New Vehicle'}
        open={modalOpen}
        onCancel={() => { setModalOpen(false); form.resetFields(); setEditingId(null); setEditingRecord(null) }}
        footer={null}
        width={720}
      >
        <Form form={form} layout="vertical" onFinish={handleSubmit}>
          <Row gutter={16}>
            <Col span={12}>
              <Form.Item name="name" label="Vehicle Name" rules={[{ required: true }]}>
                <Input placeholder="e.g. Toyota Camry 001" />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="registration_number" label="Registration Number" rules={[{ required: true }]}>
                <Input placeholder="e.g. ABC-1234" />
              </Form.Item>
            </Col>
            <Col span={8}>
              <Form.Item name="make" label="Make">
                <Input placeholder="Toyota" />
              </Form.Item>
            </Col>
            <Col span={8}>
              <Form.Item name="model" label="Model">
                <Input placeholder="Camry" />
              </Form.Item>
            </Col>
            <Col span={8}>
              <Form.Item name="year" label="Year">
                <InputNumber style={{ width: '100%' }} min={1990} max={2030} />
              </Form.Item>
            </Col>
            <Col span={8}>
              <Form.Item name="vehicle_type" label="Vehicle Type">
                <Select options={[
                  { value: 'car', label: 'Car' },
                  { value: 'truck', label: 'Truck' },
                  { value: 'bus', label: 'Bus' },
                  { value: 'van', label: 'Van' },
                  { value: 'motorcycle', label: 'Motorcycle' },
                  { value: 'trailer', label: 'Trailer' },
                ]} />
              </Form.Item>
            </Col>
            <Col span={8}>
              <Form.Item name="fuel_type" label="Fuel Type">
                <Select options={[
                  { value: 'petrol', label: 'Petrol' },
                  { value: 'diesel', label: 'Diesel' },
                  { value: 'electric', label: 'Electric' },
                  { value: 'hybrid', label: 'Hybrid' },
                  { value: 'cng', label: 'CNG' },
                ]} />
              </Form.Item>
            </Col>
            <Col span={8}>
              <Form.Item name="color" label="Color">
                <Input placeholder="White" />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="vin" label="VIN">
                <Input placeholder="Vehicle identification number" />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="status" label="Status">
                <Select options={[
                  { value: 'active', label: 'Active' },
                  { value: 'inactive', label: 'Inactive' },
                  { value: 'maintenance', label: 'Maintenance' },
                  { value: 'decommissioned', label: 'Decommissioned' },
                ]} />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="insurance_number" label="Insurance Number">
                <Input />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="insurance_expiry" label="Insurance Expiry">
                <DatePicker style={{ width: '100%' }} />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="registration_expiry" label="Registration Expiry">
                <DatePicker style={{ width: '100%' }} />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="purchase_date" label="Purchase Date">
                <DatePicker style={{ width: '100%' }} />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="odometer_km" label="Current Odometer Reading (km)">
                <InputNumber
                  style={{ width: '100%' }}
                  min={0}
                  placeholder="e.g. 16877"
                  addonAfter="km"
                />
              </Form.Item>
            </Col>
            <Col span={24}>
              <Form.Item name="notes" label="Notes">
                <Input.TextArea rows={2} />
              </Form.Item>
            </Col>
          </Row>

          {isAdmin && editingId && (
            <div style={{ background: '#f8f9ff', borderRadius: 8, padding: '12px 16px', marginBottom: 16, border: '1px solid #e8ebff' }}>
              <Text strong style={{ fontSize: 13 }}>Device Assignment</Text>
              <div style={{ display: 'flex', gap: 8, marginTop: 8 }}>
                <Select
                  placeholder="Select GPS device (IMEI)"
                  style={{ flex: 1 }}
                  allowClear
                  defaultValue={editingRecord?.device_id || undefined}
                  onChange={(deviceId) => {
                    assignDeviceMutation.mutate({ vehicleId: editingId, deviceId: deviceId ?? null })
                  }}
                  options={devices.map((d: any) => ({
                    value: d.id,
                    label: `${d.imei}${d.name ? ` — ${d.name}` : ''}${d.vehicle_id && d.vehicle_id !== editingId ? ' (assigned)' : ''}`,
                    disabled: !!(d.vehicle_id && d.vehicle_id !== editingId),
                  }))}
                  loading={assignDeviceMutation.isPending}
                />
              </div>
              {editingRecord?.device && (
                <Text type="secondary" style={{ fontSize: 11, marginTop: 4, display: 'block' }}>
                  Currently assigned: {editingRecord.device.imei}
                </Text>
              )}
            </div>
          )}

          <div style={{ display: 'flex', justifyContent: 'flex-end', gap: 8 }}>
            <Button onClick={() => { setModalOpen(false); form.resetFields(); setEditingRecord(null) }}>Cancel</Button>
            <Button
              type="primary"
              htmlType="submit"
              loading={createMutation.isPending}
              style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
            >
              {editingId ? 'Update' : 'Create Vehicle'}
            </Button>
          </div>
        </Form>
      </Modal>
    </div>
  )
}
