import { useState } from 'react'
import {
  Card, Table, Button, Space, Tag, Typography, Tabs, Badge,
  Modal, Form, Input, Select, InputNumber, Switch, Row, Col, Popconfirm
} from 'antd'
import { PlusOutlined, BellOutlined, CheckOutlined, DeleteOutlined, EditOutlined } from '@ant-design/icons'
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { alertsAPI, vehiclesAPI } from '../../api/endpoints'
import { message } from 'antd'
import { formatTime, fromNowTz } from '../../utils/time'
import { useUserTimezone } from '../../store/authStore'

const { Title, Text } = Typography

const ALERT_TYPES = [
  { value: 'overspeed', label: 'Overspeed' },
  { value: 'ignition_on', label: 'Ignition On' },
  { value: 'ignition_off', label: 'Ignition Off' },
  { value: 'geofence_enter', label: 'Geofence Enter' },
  { value: 'geofence_exit', label: 'Geofence Exit' },
  { value: 'idle', label: 'Idle' },
  { value: 'harsh_brake', label: 'Harsh Braking' },
  { value: 'harsh_accel', label: 'Harsh Acceleration' },
  { value: 'low_battery', label: 'Low Battery' },
  { value: 'maintenance_due', label: 'Maintenance Due' },
  { value: 'no_gps', label: 'No GPS Signal' },
  { value: 'sos', label: 'SOS' },
]

const severityColors: Record<string, string> = {
  info: 'blue', warning: 'orange', critical: 'red',
}

export default function AlertsPage() {
  const userTz = useUserTimezone()
  const [activeTab, setActiveTab] = useState('notifications')
  const [ruleModalOpen, setRuleModalOpen] = useState(false)
  const [editingRule, setEditingRule] = useState<any>(null)
  const [form] = Form.useForm()
  const qc = useQueryClient()

  const { data: notifRes, isLoading: notifLoading } = useQuery({
    queryKey: ['alert-notifications'],
    queryFn: () => alertsAPI.listNotifications({ page_size: 50 }),
    refetchInterval: 15000,
  })

  const { data: rulesRes } = useQuery({
    queryKey: ['alert-rules'],
    queryFn: alertsAPI.listRules,
  })

  const { data: vehiclesRes } = useQuery({
    queryKey: ['vehicles-select'],
    queryFn: () => vehiclesAPI.list({ page_size: 100 }),
  })

  const closeModal = () => {
    setRuleModalOpen(false)
    setEditingRule(null)
    form.resetFields()
  }

  const openEdit = (rule: any) => {
    setEditingRule(rule)
    form.setFieldsValue({
      name: rule.name,
      alert_type: rule.alert_type,
      threshold_value: rule.threshold_value || undefined,
      threshold_unit: rule.threshold_unit || undefined,
      vehicle_ids: Array.isArray(rule.vehicle_ids) ? rule.vehicle_ids : [],
      notify_email: rule.notify_email,
      notify_push: rule.notify_push,
      cooldown_minutes: rule.cooldown_minutes || 5,
      is_active: rule.is_active,
    })
    setRuleModalOpen(true)
  }

  const markReadMutation = useMutation({
    mutationFn: alertsAPI.markRead,
    onSuccess: () => qc.invalidateQueries({ queryKey: ['alert-notifications'] }),
  })

  const markAllReadMutation = useMutation({
    mutationFn: alertsAPI.markAllRead,
    onSuccess: () => {
      message.success('All alerts marked as read')
      qc.invalidateQueries({ queryKey: ['alert-notifications'] })
    },
  })

  const createRuleMutation = useMutation({
    mutationFn: alertsAPI.createRule,
    onSuccess: () => {
      message.success('Alert rule created')
      qc.invalidateQueries({ queryKey: ['alert-rules'] })
      closeModal()
    },
    onError: (err: any) => {
      message.error(err?.response?.data?.error || err?.message || 'Failed to create alert rule')
    },
  })

  const updateRuleMutation = useMutation({
    mutationFn: ({ id, data }: { id: number; data: any }) => alertsAPI.updateRule(id, data),
    onSuccess: () => {
      message.success('Alert rule updated')
      qc.invalidateQueries({ queryKey: ['alert-rules'] })
      closeModal()
    },
    onError: (err: any) => {
      message.error(err?.response?.data?.error || err?.message || 'Failed to update alert rule')
    },
  })

  const deleteRuleMutation = useMutation({
    mutationFn: alertsAPI.deleteRule,
    onSuccess: () => {
      message.success('Rule deleted')
      qc.invalidateQueries({ queryKey: ['alert-rules'] })
    },
    onError: (err: any) => {
      message.error(err?.response?.data?.error || 'Failed to delete rule')
    },
  })

  const handleSubmit = (values: any) => {
    if (editingRule) {
      updateRuleMutation.mutate({ id: editingRule.id, data: values })
    } else {
      createRuleMutation.mutate(values)
    }
  }

  const notifications = notifRes?.data?.data || []
  const rules = rulesRes?.data || []

  const notifColumns = [
    {
      title: '',
      width: 8,
      render: (_: any, r: any) => (
        <div style={{
          width: 4, height: 40, borderRadius: 2,
          background: r.severity === 'critical' ? '#ff4d4f' : r.severity === 'warning' ? '#faad14' : '#667eea',
        }} />
      ),
    },
    {
      title: 'Alert',
      key: 'alert',
      render: (_: any, r: any) => (
        <div>
          <Space>
            {!r.is_read && <Badge status="processing" />}
            <Text strong style={{ fontSize: 13 }}>{r.title}</Text>
          </Space>
          <br />
          <Text type="secondary" style={{ fontSize: 11 }}>{r.message}</Text>
        </div>
      ),
    },
    {
      title: 'Vehicle',
      key: 'vehicle',
      render: (_: any, r: any) => (
        <Text style={{ fontSize: 12 }}>{r.vehicle?.name || '-'}</Text>
      ),
    },
    {
      title: 'Type',
      dataIndex: 'alert_type',
      key: 'type',
      render: (t: string) => (
        <Tag style={{ fontSize: 10 }}>{t.replace(/_/g, ' ')}</Tag>
      ),
    },
    {
      title: 'Severity',
      dataIndex: 'severity',
      key: 'severity',
      render: (s: string) => (
        <Tag color={severityColors[s]}>{s.toUpperCase()}</Tag>
      ),
    },
    {
      title: 'Time',
      dataIndex: 'triggered_at',
      key: 'time',
      render: (t: string) => (
        <Text type="secondary" style={{ fontSize: 11 }} title={formatTime(t, 'DD MMM YYYY, HH:mm:ss', userTz)}>
          {fromNowTz(t, userTz)}
        </Text>
      ),
    },
    {
      title: '',
      key: 'actions',
      render: (_: any, r: any) => (
        !r.is_read && (
          <Button
            size="small"
            icon={<CheckOutlined />}
            onClick={() => markReadMutation.mutate(r.id)}
          >
            Mark Read
          </Button>
        )
      ),
    },
  ]

  const ruleColumns = [
    {
      title: 'Rule Name',
      dataIndex: 'name',
      key: 'name',
      render: (t: string) => <Text strong style={{ fontSize: 13 }}>{t}</Text>,
    },
    {
      title: 'Type',
      dataIndex: 'alert_type',
      key: 'type',
      render: (t: string) => <Tag color="blue">{t.replace(/_/g, ' ')}</Tag>,
    },
    {
      title: 'Threshold',
      key: 'threshold',
      render: (_: any, r: any) => (
        r.threshold_value
          ? <Text>{r.threshold_value} {r.threshold_unit}</Text>
          : <Text type="secondary">-</Text>
      ),
    },
    {
      title: 'Notifications',
      key: 'notify',
      render: (_: any, r: any) => (
        <Space>
          {r.notify_email && <Tag color="blue">Email</Tag>}
          {r.notify_push && <Tag color="green">Push</Tag>}
          {r.notify_sms && <Tag color="orange">SMS</Tag>}
        </Space>
      ),
    },
    {
      title: 'Status',
      dataIndex: 'is_active',
      key: 'status',
      render: (v: boolean) => (
        <Badge status={v ? 'success' : 'default'} text={v ? 'Active' : 'Inactive'} />
      ),
    },
    {
      title: 'Actions',
      key: 'actions',
      render: (_: any, r: any) => (
        <Space>
          <Button
            size="small"
            icon={<EditOutlined />}
            onClick={() => openEdit(r)}
          />
          <Popconfirm title="Delete this rule?" onConfirm={() => deleteRuleMutation.mutate(r.id)}>
            <Button size="small" danger icon={<DeleteOutlined />} />
          </Popconfirm>
        </Space>
      ),
    },
  ]

  const isSaving = createRuleMutation.isPending || updateRuleMutation.isPending

  return (
    <div>
      <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: 24 }}>
        <div>
          <Title level={3} style={{ margin: 0 }}>Alerts</Title>
          <Text type="secondary">Monitor and configure fleet alerts</Text>
        </div>
        <Space>
          {activeTab === 'notifications' && notifications.some((n: any) => !n.is_read) && (
            <Button onClick={() => markAllReadMutation.mutate()}>
              Mark All Read
            </Button>
          )}
          {activeTab === 'rules' && (
            <Button
              type="primary"
              icon={<PlusOutlined />}
              onClick={() => { setEditingRule(null); form.resetFields(); setRuleModalOpen(true) }}
              style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
            >
              New Alert Rule
            </Button>
          )}
        </Space>
      </div>

      <Card style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}>
        <Tabs
          activeKey={activeTab}
          onChange={setActiveTab}
          items={[
            {
              key: 'notifications',
              label: (
                <Space>
                  <BellOutlined />
                  Notifications
                  {notifications.filter((n: any) => !n.is_read).length > 0 && (
                    <Badge count={notifications.filter((n: any) => !n.is_read).length} size="small" />
                  )}
                </Space>
              ),
              children: (
                <Table
                  dataSource={notifications}
                  columns={notifColumns}
                  rowKey="id"
                  loading={notifLoading}
                  rowClassName={(r: any) => !r.is_read ? 'ant-table-row-selected' : ''}
                  pagination={{ pageSize: 20 }}
                  size="small"
                />
              ),
            },
            {
              key: 'rules',
              label: 'Alert Rules',
              children: (
                <Table
                  dataSource={rules}
                  columns={ruleColumns}
                  rowKey="id"
                  pagination={{ pageSize: 20 }}
                  size="small"
                />
              ),
            },
          ]}
        />
      </Card>

      <Modal
        title={editingRule ? 'Edit Alert Rule' : 'Create Alert Rule'}
        open={ruleModalOpen}
        onCancel={closeModal}
        footer={null}
        width={600}
      >
        <Form form={form} layout="vertical" onFinish={handleSubmit}>
          <Row gutter={16}>
            <Col span={24}>
              <Form.Item name="name" label="Rule Name" rules={[{ required: true }]}>
                <Input placeholder="e.g. Overspeed Alert" />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="alert_type" label="Alert Type" rules={[{ required: true }]}>
                <Select options={ALERT_TYPES} />
              </Form.Item>
            </Col>
            <Col span={6}>
              <Form.Item name="threshold_value" label="Threshold">
                <InputNumber style={{ width: '100%' }} />
              </Form.Item>
            </Col>
            <Col span={6}>
              <Form.Item name="threshold_unit" label="Unit">
                <Input placeholder="km/h, min..." />
              </Form.Item>
            </Col>
            <Col span={24}>
              <Form.Item name="vehicle_ids" label="Apply to Vehicles">
                <Select
                  mode="multiple"
                  placeholder="Select vehicles (leave empty for all)"
                  options={(vehiclesRes?.data?.data || []).map((v: any) => ({
                    value: v.id, label: v.name,
                  }))}
                />
              </Form.Item>
            </Col>
            <Col span={6}>
              <Form.Item name="notify_email" label="Email" valuePropName="checked">
                <Switch />
              </Form.Item>
            </Col>
            <Col span={6}>
              <Form.Item name="notify_push" label="Push" valuePropName="checked" initialValue={true}>
                <Switch />
              </Form.Item>
            </Col>
            <Col span={6}>
              <Form.Item name="cooldown_minutes" label="Cooldown (min)" initialValue={5}>
                <InputNumber min={1} style={{ width: '100%' }} />
              </Form.Item>
            </Col>
            {editingRule && (
              <Col span={6}>
                <Form.Item name="is_active" label="Active" valuePropName="checked">
                  <Switch />
                </Form.Item>
              </Col>
            )}
          </Row>
          <div style={{ display: 'flex', justifyContent: 'flex-end', gap: 8 }}>
            <Button onClick={closeModal}>Cancel</Button>
            <Button
              type="primary"
              htmlType="submit"
              loading={isSaving}
              style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
            >
              {editingRule ? 'Save Changes' : 'Create Rule'}
            </Button>
          </div>
        </Form>
      </Modal>
    </div>
  )
}
