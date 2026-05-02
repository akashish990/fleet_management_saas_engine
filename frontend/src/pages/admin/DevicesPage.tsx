import { Card, Table, Button, Typography, Modal, Form, Input, Tag, Space, Badge } from 'antd'
import { PlusOutlined, EditOutlined } from '@ant-design/icons'
import { useState } from 'react'
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { adminAPI } from '../../api/endpoints'
import { message } from 'antd'
import dayjs from 'dayjs'
import relativeTime from 'dayjs/plugin/relativeTime'

dayjs.extend(relativeTime)

const { Title, Text } = Typography

export default function DevicesPage() {
  const [form] = Form.useForm()
  const [modalOpen, setModalOpen] = useState(false)
  const [editingId, setEditingId] = useState<number | null>(null)
  const qc = useQueryClient()

  const { data: res, isLoading } = useQuery({
    queryKey: ['admin-devices'],
    queryFn: adminAPI.listDevices,
  })

  const devices = res?.data || []

  const saveMutation = useMutation({
    mutationFn: (data: any) =>
      editingId ? adminAPI.updateDevice(editingId, data) : adminAPI.createDevice(data),
    onSuccess: () => {
      message.success(editingId ? 'Device updated' : 'Device registered')
      qc.invalidateQueries({ queryKey: ['admin-devices'] })
      setModalOpen(false)
      form.resetFields()
    },
    onError: (err: any) => message.error(err?.response?.data?.error || 'Failed to save device'),
  })

  const columns = [
    {
      title: 'IMEI',
      dataIndex: 'imei',
      key: 'imei',
      render: (v: string) => <Text code>{v}</Text>,
    },
    { title: 'Name', dataIndex: 'name', key: 'name' },
    { title: 'Model', dataIndex: 'model', key: 'model', render: (v: string) => v || '-' },
    { title: 'SIM', dataIndex: 'sim_number', key: 'sim', render: (v: string) => v || '-' },
    {
      title: 'Codec',
      dataIndex: 'codec',
      key: 'codec',
      render: (v: string) => <Tag>{v}</Tag>,
    },
    {
      title: 'Last Seen',
      dataIndex: 'last_seen_at',
      key: 'seen',
      render: (d: string) => {
        if (!d) return <Text type="secondary">Never</Text>
        const isRecent = dayjs(d).isAfter(dayjs().subtract(5, 'minute'))
        return (
          <Space>
            <Badge status={isRecent ? 'success' : 'default'} />
            <Text style={{ fontSize: 12 }}>{dayjs(d).fromNow()}</Text>
          </Space>
        )
      },
    },
    {
      title: 'Assigned To',
      key: 'user',
      render: (_: any, r: any) => r.assigned_user
        ? `${r.assigned_user.first_name} ${r.assigned_user.last_name}`
        : <Text type="secondary">Unassigned</Text>,
    },
    {
      title: '',
      key: 'actions',
      render: (_: any, r: any) => (
        <Button size="small" icon={<EditOutlined />} onClick={() => {
          setEditingId(r.id)
          form.setFieldsValue(r)
          setModalOpen(true)
        }} />
      ),
    },
  ]

  return (
    <div>
      <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: 24 }}>
        <div>
          <Title level={3} style={{ margin: 0 }}>Devices</Title>
          <Text type="secondary">Manage GPS tracking devices</Text>
        </div>
        <Button
          type="primary"
          icon={<PlusOutlined />}
          onClick={() => { setEditingId(null); form.resetFields(); setModalOpen(true) }}
          style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
        >
          Register Device
        </Button>
      </div>

      <Card style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}>
        <Table
          dataSource={devices}
          columns={columns}
          rowKey="id"
          loading={isLoading}
          pagination={{ pageSize: 20 }}
          size="middle"
        />
      </Card>

      <Modal
        title={editingId ? 'Edit Device' : 'Register Device'}
        open={modalOpen}
        onCancel={() => { setModalOpen(false); form.resetFields() }}
        footer={null}
        width={500}
      >
        <Form form={form} layout="vertical" onFinish={(v: any) => saveMutation.mutate(v)}>
          <Form.Item name="imei" label="IMEI" rules={[{ required: true }]}>
            <Input placeholder="15-digit IMEI" maxLength={20} />
          </Form.Item>
          <Form.Item name="name" label="Device Name">
            <Input placeholder="e.g. Tracker-001" />
          </Form.Item>
          <Form.Item name="model" label="Device Model">
            <Input placeholder="e.g. FMB140" />
          </Form.Item>
          <Form.Item name="sim_number" label="SIM Number">
            <Input />
          </Form.Item>
          <Form.Item name="codec" label="Codec" initialValue="codec8e">
            <Input />
          </Form.Item>
          <div style={{ display: 'flex', justifyContent: 'flex-end', gap: 8 }}>
            <Button onClick={() => setModalOpen(false)}>Cancel</Button>
            <Button
              type="primary"
              htmlType="submit"
              loading={saveMutation.isPending}
              style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
            >
              {editingId ? 'Update' : 'Register'}
            </Button>
          </div>
        </Form>
      </Modal>
    </div>
  )
}
