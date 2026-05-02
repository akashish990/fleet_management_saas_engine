import { useState } from 'react'
import {
  Card, Table, Button, Space, Tag, Typography, Modal, Form,
  Input, Select, InputNumber, DatePicker, Row, Col, Tabs, Alert, Popconfirm
} from 'antd'
import { PlusOutlined, ToolOutlined, WarningOutlined, DeleteOutlined, EditOutlined } from '@ant-design/icons'
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { maintenanceAPI, vehiclesAPI } from '../../api/endpoints'
import { message } from 'antd'
import dayjs from 'dayjs'

const { Title, Text } = Typography

export default function MaintenancePage() {
  const [activeTab, setActiveTab] = useState('records')
  const [recordForm] = Form.useForm()
  const [scheduleForm] = Form.useForm()
  const [recordModal, setRecordModal] = useState(false)
  const [scheduleModal, setScheduleModal] = useState(false)
  const [editingId, setEditingId] = useState<number | null>(null)
  const qc = useQueryClient()

  const { data: recordsRes, isLoading } = useQuery({
    queryKey: ['maintenance-records'],
    queryFn: () => maintenanceAPI.listRecords({ page_size: 50 }),
  })

  const { data: schedulesRes } = useQuery({
    queryKey: ['maintenance-schedules'],
    queryFn: () => maintenanceAPI.listSchedules({}),
  })

  const { data: upcomingRes } = useQuery({
    queryKey: ['maintenance-upcoming'],
    queryFn: maintenanceAPI.getUpcoming,
  })

  const { data: typesRes } = useQuery({
    queryKey: ['maintenance-types'],
    queryFn: maintenanceAPI.listTypes,
  })

  const { data: vehiclesRes } = useQuery({
    queryKey: ['vehicles-select'],
    queryFn: () => vehiclesAPI.list({ page_size: 100 }),
  })

  const records = recordsRes?.data?.data || []
  const schedules = schedulesRes?.data || []
  const upcoming = upcomingRes?.data || []
  const types = typesRes?.data || []
  const vehicles = vehiclesRes?.data?.data || []

  const createRecordMutation = useMutation({
    mutationFn: (data: any) =>
      editingId ? maintenanceAPI.updateRecord(editingId, data) : maintenanceAPI.createRecord(data),
    onSuccess: () => {
      message.success('Record saved')
      qc.invalidateQueries({ queryKey: ['maintenance-records'] })
      setRecordModal(false)
      recordForm.resetFields()
      setEditingId(null)
    },
  })

  const deleteRecordMutation = useMutation({
    mutationFn: maintenanceAPI.deleteRecord,
    onSuccess: () => {
      message.success('Record deleted')
      qc.invalidateQueries({ queryKey: ['maintenance-records'] })
    },
  })

  const createScheduleMutation = useMutation({
    mutationFn: maintenanceAPI.createSchedule,
    onSuccess: () => {
      message.success('Schedule created')
      qc.invalidateQueries({ queryKey: ['maintenance-schedules'] })
      setScheduleModal(false)
      scheduleForm.resetFields()
    },
  })

  const handleRecordSubmit = (values: any) => {
    createRecordMutation.mutate({
      ...values,
      service_date: values.service_date?.toISOString(),
      next_service_date: values.next_service_date?.toISOString(),
    })
  }

  const recordColumns = [
    {
      title: 'Vehicle',
      key: 'vehicle',
      render: (_: any, r: any) => (
        <Text strong style={{ fontSize: 13 }}>{r.vehicle?.name || '-'}</Text>
      ),
    },
    { title: 'Title', dataIndex: 'title', key: 'title' },
    {
      title: 'Type',
      key: 'type',
      render: (_: any, r: any) => (
        <Tag color="blue">{r.maintenance_type?.name || 'General'}</Tag>
      ),
    },
    {
      title: 'Service Date',
      dataIndex: 'service_date',
      key: 'date',
      render: (d: string) => dayjs(d).format('DD MMM YYYY'),
    },
    {
      title: 'Cost',
      dataIndex: 'cost',
      key: 'cost',
      render: (c: number) => c ? `$${c.toFixed(2)}` : '-',
    },
    {
      title: 'Status',
      dataIndex: 'status',
      key: 'status',
      render: (s: string) => (
        <Tag color={s === 'completed' ? 'success' : s === 'scheduled' ? 'processing' : 'warning'}>
          {s}
        </Tag>
      ),
    },
    {
      title: 'Actions',
      key: 'actions',
      render: (_: any, r: any) => (
        <Space>
          <Button size="small" icon={<EditOutlined />} onClick={() => {
            setEditingId(r.id)
            recordForm.setFieldsValue({
              ...r,
              service_date: r.service_date ? dayjs(r.service_date) : null,
              next_service_date: r.next_service_date ? dayjs(r.next_service_date) : null,
            })
            setRecordModal(true)
          }} />
          <Popconfirm title="Delete record?" onConfirm={() => deleteRecordMutation.mutate(r.id)}>
            <Button size="small" danger icon={<DeleteOutlined />} />
          </Popconfirm>
        </Space>
      ),
    },
  ]

  const scheduleColumns = [
    {
      title: 'Vehicle',
      key: 'vehicle',
      render: (_: any, r: any) => <Text strong>{r.vehicle?.name || '-'}</Text>,
    },
    { title: 'Title', dataIndex: 'title', key: 'title' },
    {
      title: 'Next Due',
      dataIndex: 'next_due_date',
      key: 'due',
      render: (d: string) => {
        if (!d) return '-'
        const isOverdue = dayjs(d).isBefore(dayjs())
        const isSoon = dayjs(d).isBefore(dayjs().add(7, 'day'))
        return (
          <Tag color={isOverdue ? 'error' : isSoon ? 'warning' : 'success'}>
            {dayjs(d).format('DD MMM YYYY')}
          </Tag>
        )
      },
    },
    {
      title: 'Interval',
      key: 'interval',
      render: (_: any, r: any) => (
        <Text style={{ fontSize: 12 }}>
          {r.interval_days ? `Every ${r.interval_days} days` : ''}
          {r.interval_km ? ` / ${r.interval_km} km` : ''}
        </Text>
      ),
    },
  ]

  return (
    <div>
      <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: 24 }}>
        <div>
          <Title level={3} style={{ margin: 0 }}>Maintenance</Title>
          <Text type="secondary">Track vehicle service history and schedules</Text>
        </div>
        <Space>
          {activeTab === 'records' && (
            <Button
              type="primary"
              icon={<PlusOutlined />}
              onClick={() => { setEditingId(null); recordForm.resetFields(); setRecordModal(true) }}
              style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
            >
              Log Service
            </Button>
          )}
          {activeTab === 'schedules' && (
            <Button
              type="primary"
              icon={<PlusOutlined />}
              onClick={() => { scheduleForm.resetFields(); setScheduleModal(true) }}
              style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
            >
              Add Schedule
            </Button>
          )}
        </Space>
      </div>

      {upcoming.length > 0 && (
        <Alert
          type="warning"
          icon={<WarningOutlined />}
          message={`${upcoming.length} maintenance task(s) due within 30 days`}
          showIcon
          style={{ marginBottom: 16, borderRadius: 8 }}
        />
      )}

      <Card style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}>
        <Tabs
          activeKey={activeTab}
          onChange={setActiveTab}
          items={[
            {
              key: 'records',
              label: 'Service Records',
              children: (
                <Table
                  dataSource={records}
                  columns={recordColumns}
                  rowKey="id"
                  loading={isLoading}
                  pagination={{ pageSize: 20 }}
                  size="middle"
                />
              ),
            },
            {
              key: 'schedules',
              label: `Schedules ${upcoming.length > 0 ? `(${upcoming.length} due)` : ''}`,
              children: (
                <Table
                  dataSource={schedules}
                  columns={scheduleColumns}
                  rowKey="id"
                  pagination={{ pageSize: 20 }}
                  size="middle"
                />
              ),
            },
          ]}
        />
      </Card>

      {/* Log Record Modal */}
      <Modal
        title={editingId ? 'Edit Service Record' : 'Log Service'}
        open={recordModal}
        onCancel={() => { setRecordModal(false); recordForm.resetFields(); setEditingId(null) }}
        footer={null}
        width={640}
      >
        <Form form={recordForm} layout="vertical" onFinish={handleRecordSubmit}>
          <Row gutter={16}>
            <Col span={12}>
              <Form.Item name="vehicle_id" label="Vehicle" rules={[{ required: true }]}>
                <Select
                  options={vehicles.map((v: any) => ({ value: v.id, label: v.name }))}
                  placeholder="Select vehicle"
                />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="maintenance_type_id" label="Service Type">
                <Select
                  options={types.map((t: any) => ({ value: t.id, label: t.name }))}
                  placeholder="Select type"
                />
              </Form.Item>
            </Col>
            <Col span={24}>
              <Form.Item name="title" label="Title" rules={[{ required: true }]}>
                <Input placeholder="e.g. Oil change and filter replacement" />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="service_date" label="Service Date" rules={[{ required: true }]}>
                <DatePicker style={{ width: '100%' }} />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="status" label="Status" initialValue="completed">
                <Select options={[
                  { value: 'scheduled', label: 'Scheduled' },
                  { value: 'in_progress', label: 'In Progress' },
                  { value: 'completed', label: 'Completed' },
                  { value: 'cancelled', label: 'Cancelled' },
                ]} />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="cost" label="Cost ($)">
                <InputNumber min={0} style={{ width: '100%' }} />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="odometer_at_service" label="Odometer (m)">
                <InputNumber min={0} style={{ width: '100%' }} />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="performed_by" label="Performed By">
                <Input placeholder="Mechanic/Vendor name" />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="invoice_number" label="Invoice #">
                <Input />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="next_service_date" label="Next Service Date">
                <DatePicker style={{ width: '100%' }} />
              </Form.Item>
            </Col>
            <Col span={24}>
              <Form.Item name="notes" label="Notes">
                <Input.TextArea rows={2} />
              </Form.Item>
            </Col>
          </Row>
          <div style={{ display: 'flex', justifyContent: 'flex-end', gap: 8 }}>
            <Button onClick={() => { setRecordModal(false); recordForm.resetFields() }}>Cancel</Button>
            <Button
              type="primary"
              htmlType="submit"
              loading={createRecordMutation.isPending}
              style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
            >
              Save Record
            </Button>
          </div>
        </Form>
      </Modal>

      {/* Schedule Modal */}
      <Modal
        title="Add Maintenance Schedule"
        open={scheduleModal}
        onCancel={() => { setScheduleModal(false); scheduleForm.resetFields() }}
        footer={null}
        width={560}
      >
        <Form form={scheduleForm} layout="vertical" onFinish={(v: any) => createScheduleMutation.mutate(v)}>
          <Row gutter={16}>
            <Col span={12}>
              <Form.Item name="vehicle_id" label="Vehicle" rules={[{ required: true }]}>
                <Select
                  options={vehicles.map((v: any) => ({ value: v.id, label: v.name }))}
                />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="maintenance_type_id" label="Service Type">
                <Select options={types.map((t: any) => ({ value: t.id, label: t.name }))} />
              </Form.Item>
            </Col>
            <Col span={24}>
              <Form.Item name="title" label="Schedule Title" rules={[{ required: true }]}>
                <Input placeholder="e.g. Quarterly oil change" />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="interval_days" label="Every (days)">
                <InputNumber min={1} style={{ width: '100%' }} />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="interval_km" label="Every (km)">
                <InputNumber min={1} style={{ width: '100%' }} />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="alert_days_before" label="Alert (days before)" initialValue={7}>
                <InputNumber min={1} style={{ width: '100%' }} />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="alert_km_before" label="Alert (km before)" initialValue={500}>
                <InputNumber min={1} style={{ width: '100%' }} />
              </Form.Item>
            </Col>
          </Row>
          <div style={{ display: 'flex', justifyContent: 'flex-end', gap: 8 }}>
            <Button onClick={() => setScheduleModal(false)}>Cancel</Button>
            <Button
              type="primary"
              htmlType="submit"
              loading={createScheduleMutation.isPending}
              style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
            >
              Create Schedule
            </Button>
          </div>
        </Form>
      </Modal>
    </div>
  )
}
