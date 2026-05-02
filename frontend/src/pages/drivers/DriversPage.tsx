import { useState } from 'react'
import {
  Card, Table, Button, Space, Tag, Typography, Modal, Form,
  Input, Select, DatePicker, Avatar, Row, Col, Popconfirm, Badge
} from 'antd'
import { PlusOutlined, EditOutlined, DeleteOutlined, UserOutlined, SearchOutlined } from '@ant-design/icons'
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { driversAPI, vehiclesAPI } from '../../api/endpoints'
import { message } from 'antd'
import dayjs from 'dayjs'

const { Title, Text } = Typography

const statusColors: Record<string, string> = {
  active: 'success', inactive: 'default', on_leave: 'warning', terminated: 'error',
}

export default function DriversPage() {
  const [form] = Form.useForm()
  const [modalOpen, setModalOpen] = useState(false)
  const [editingId, setEditingId] = useState<number | null>(null)
  const [search, setSearch] = useState('')
  const [statusFilter, setStatusFilter] = useState('')
  const [page, setPage] = useState(1)
  const qc = useQueryClient()
  const [selectedVehicleId, setSelectedVehicleId] = useState<number | undefined>(undefined)
  const [currentAssignedVehicleId, setCurrentAssignedVehicleId] = useState<number | undefined>(undefined)

  const { data: res, isLoading } = useQuery({
    queryKey: ['drivers', search, statusFilter, page],
    queryFn: () => driversAPI.list({ search, status: statusFilter, page, page_size: 20 }),
  })

  const drivers = res?.data?.data || []
  const total = res?.data?.total || 0

  const saveMutation = useMutation({
    mutationFn: (data: any) =>
      editingId ? driversAPI.update(editingId, data) : driversAPI.create(data),
    onSuccess: () => {
      message.success(editingId ? 'Driver updated' : 'Driver added')
      qc.invalidateQueries({ queryKey: ['drivers'] })
      setModalOpen(false)
      form.resetFields()
      setEditingId(null)
    },
    onError: (e: any) => message.error(e.response?.data?.error || 'Failed'),
  })

  const deleteMutation = useMutation({
    mutationFn: driversAPI.delete,
    onSuccess: () => {
      message.success('Driver removed')
      qc.invalidateQueries({ queryKey: ['drivers'] })
    },
  })

  const { data: vehiclesRes } = useQuery({
    queryKey: ['vehicles-for-assign'],
    queryFn: () => vehiclesAPI.list({ page_size: 100, status: 'active' }),
  })
  const myVehicles: any[] = vehiclesRes?.data?.data || []

  const assignVehicleMutation = useMutation({
    mutationFn: ({ driverId, vehicleId }: { driverId: number; vehicleId: number }) =>
      driversAPI.assignVehicle(driverId, vehicleId),
    onSuccess: (_, variables) => {
      message.success('Vehicle assigned to driver')
      setCurrentAssignedVehicleId(variables.vehicleId)
      qc.invalidateQueries({ queryKey: ['drivers'] })
    },
    onError: (e: any) => message.error(e.response?.data?.error || 'Failed to assign vehicle'),
  })

  const handleEdit = (r: any) => {
    setEditingId(r.id)
    setSelectedVehicleId(r.current_vehicle_id || undefined)
    setCurrentAssignedVehicleId(r.current_vehicle_id || undefined)
    form.setFieldsValue({
      ...r,
      license_expiry: r.license_expiry ? dayjs(r.license_expiry) : null,
      date_of_birth: r.date_of_birth ? dayjs(r.date_of_birth) : null,
      joining_date: r.joining_date ? dayjs(r.joining_date) : null,
    })
    setModalOpen(true)
  }

  const handleSubmit = (values: any) => {
    const data = {
      ...values,
      license_expiry: values.license_expiry?.toISOString(),
      date_of_birth: values.date_of_birth?.toISOString(),
      joining_date: values.joining_date?.toISOString(),
    }
    saveMutation.mutate(data)
  }

  const columns = [
    {
      title: 'Driver',
      key: 'driver',
      render: (_: any, r: any) => (
        <Space>
          <Avatar style={{ background: '#667eea' }} size={38}>
            {r.first_name?.[0]}
          </Avatar>
          <div>
            <Text strong style={{ fontSize: 13 }}>{r.first_name} {r.last_name}</Text>
            <br />
            <Text type="secondary" style={{ fontSize: 11 }}>{r.employee_id || r.email}</Text>
          </div>
        </Space>
      ),
    },
    {
      title: 'License',
      key: 'license',
      render: (_: any, r: any) => (
        <div>
          <Text style={{ fontSize: 12 }}>{r.license_number || '-'}</Text>
          <br />
          {r.license_expiry && (
            <Text
              type={dayjs(r.license_expiry).isBefore(dayjs().add(30, 'day')) ? 'danger' : 'secondary'}
              style={{ fontSize: 11 }}
            >
              Exp: {dayjs(r.license_expiry).format('DD MMM YYYY')}
            </Text>
          )}
        </div>
      ),
    },
    {
      title: 'Contact',
      key: 'contact',
      render: (_: any, r: any) => (
        <div>
          <Text style={{ fontSize: 12 }}>{r.phone || '-'}</Text>
          <br />
          <Text type="secondary" style={{ fontSize: 11 }}>{r.email || '-'}</Text>
        </div>
      ),
    },
    {
      title: 'Performance',
      dataIndex: 'performance_score',
      key: 'score',
      render: (v: number) => (
        <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
          <div style={{
            width: 40, height: 40, borderRadius: '50%',
            background: v >= 80 ? '#f6ffed' : v >= 60 ? '#fffbe6' : '#fff1f0',
            border: `2px solid ${v >= 80 ? '#52c41a' : v >= 60 ? '#faad14' : '#ff4d4f'}`,
            display: 'flex', alignItems: 'center', justifyContent: 'center',
            fontSize: 12, fontWeight: 600,
            color: v >= 80 ? '#52c41a' : v >= 60 ? '#faad14' : '#ff4d4f',
          }}>
            {v?.toFixed(0)}
          </div>
        </div>
      ),
    },
    {
      title: 'Status',
      dataIndex: 'status',
      key: 'status',
      render: (s: string) => (
        <Badge status={statusColors[s] as any} text={s?.replace('_', ' ')} />
      ),
    },
    {
      title: 'Actions',
      key: 'actions',
      render: (_: any, r: any) => (
        <Space>
          <Button size="small" icon={<EditOutlined />} onClick={() => handleEdit(r)} />
          <Popconfirm title="Remove driver?" onConfirm={() => deleteMutation.mutate(r.id)}>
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
          <Title level={3} style={{ margin: 0 }}>My Drivers</Title>
          <Text type="secondary">Manage drivers and their assignments</Text>
        </div>
        <Button
          type="primary"
          icon={<PlusOutlined />}
          onClick={() => { setEditingId(null); setSelectedVehicleId(undefined); form.resetFields(); setModalOpen(true) }}
          style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
        >
          Add Driver
        </Button>
      </div>

      <Card style={{ borderRadius: 12, border: 'none', marginBottom: 16, boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}>
        <Row gutter={16}>
          <Col xs={24} sm={16}>
            <Input
              placeholder="Search drivers..."
              prefix={<SearchOutlined />}
              value={search}
              onChange={(e) => { setSearch(e.target.value); setPage(1) }}
              allowClear
            />
          </Col>
          <Col xs={24} sm={8}>
            <Select
              placeholder="Status"
              allowClear
              style={{ width: '100%' }}
              onChange={(v) => { setStatusFilter(v || ''); setPage(1) }}
              options={[
                { value: 'active', label: 'Active' },
                { value: 'inactive', label: 'Inactive' },
                { value: 'on_leave', label: 'On Leave' },
                { value: 'terminated', label: 'Terminated' },
              ]}
            />
          </Col>
        </Row>
      </Card>

      <Card style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}>
        <Table
          dataSource={drivers}
          columns={columns}
          rowKey="id"
          loading={isLoading}
          pagination={{ current: page, total, onChange: setPage, showTotal: t => `${t} drivers` }}
          size="middle"
        />
      </Card>

      <Modal
        title={editingId ? 'Edit Driver' : 'Add Driver'}
        open={modalOpen}
        onCancel={() => { setModalOpen(false); form.resetFields(); setSelectedVehicleId(undefined); setCurrentAssignedVehicleId(undefined) }}
        footer={null}
        width={680}
      >
        <Form form={form} layout="vertical" onFinish={handleSubmit}>
          <Row gutter={16}>
            <Col span={12}>
              <Form.Item name="first_name" label="First Name" rules={[{ required: true }]}>
                <Input />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="last_name" label="Last Name" rules={[{ required: true }]}>
                <Input />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="email" label="Email">
                <Input type="email" />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="phone" label="Phone">
                <Input />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="license_number" label="License Number">
                <Input />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="license_expiry" label="License Expiry">
                <DatePicker style={{ width: '100%' }} />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="license_type" label="License Type">
                <Select options={[
                  { value: 'A', label: 'Class A' },
                  { value: 'B', label: 'Class B' },
                  { value: 'C', label: 'Class C' },
                  { value: 'D', label: 'Class D' },
                ]} />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="employee_id" label="Employee ID">
                <Input />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="ibutton_id" label="iButton ID">
                <Input placeholder="For driver identification" />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="status" label="Status">
                <Select options={[
                  { value: 'active', label: 'Active' },
                  { value: 'inactive', label: 'Inactive' },
                  { value: 'on_leave', label: 'On Leave' },
                  { value: 'terminated', label: 'Terminated' },
                ]} />
              </Form.Item>
            </Col>
            <Col span={24}>
              <Form.Item name="address" label="Address">
                <Input.TextArea rows={2} />
              </Form.Item>
            </Col>
          </Row>

          {editingId && (() => {
            const assignedVehicle = myVehicles.find((v: any) => v.id === currentAssignedVehicleId)
            return (
              <div style={{ background: '#f8fff8', borderRadius: 8, padding: '12px 16px', marginBottom: 16, border: '1px solid #d9f7be' }}>
                <Text strong style={{ fontSize: 13 }}>Vehicle Assignment</Text>
                <div style={{ display: 'flex', gap: 8, marginTop: 8 }}>
                  <Select
                    placeholder="Select a vehicle to assign"
                    style={{ flex: 1 }}
                    value={selectedVehicleId}
                    onChange={(v) => setSelectedVehicleId(v)}
                    options={myVehicles.map((v: any) => ({
                      value: v.id,
                      label: `${v.name} — ${v.registration_number}`,
                    }))}
                    showSearch
                    filterOption={(input, opt) =>
                      (opt?.label as string)?.toLowerCase().includes(input.toLowerCase())
                    }
                  />
                  <Button
                    type="primary"
                    disabled={!selectedVehicleId || selectedVehicleId === currentAssignedVehicleId}
                    loading={assignVehicleMutation.isPending}
                    onClick={() => {
                      if (editingId && selectedVehicleId) {
                        assignVehicleMutation.mutate({ driverId: editingId, vehicleId: selectedVehicleId })
                      }
                    }}
                    style={{ background: 'linear-gradient(135deg, #52c41a, #389e0d)', border: 'none' }}
                  >
                    {currentAssignedVehicleId ? 'Reassign' : 'Assign'}
                  </Button>
                </div>
                {assignedVehicle ? (
                  <Text style={{ fontSize: 11, marginTop: 6, display: 'block', color: '#389e0d' }}>
                    ✔ Currently assigned: {assignedVehicle.name} — {assignedVehicle.registration_number}
                  </Text>
                ) : (
                  <Text type="secondary" style={{ fontSize: 11, marginTop: 4, display: 'block' }}>
                    No vehicle assigned yet. Select one above.
                  </Text>
                )}
              </div>
            )
          })()}

          <div style={{ display: 'flex', justifyContent: 'flex-end', gap: 8 }}>
            <Button onClick={() => { setModalOpen(false); form.resetFields(); setSelectedVehicleId(undefined); setCurrentAssignedVehicleId(undefined) }}>Cancel</Button>
            <Button
              type="primary"
              htmlType="submit"
              loading={saveMutation.isPending}
              style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
            >
              {editingId ? 'Update' : 'Add Driver'}
            </Button>
          </div>
        </Form>
      </Modal>
    </div>
  )
}
