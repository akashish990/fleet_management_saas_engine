import { Card, Table, Button, Typography, Modal, Form, Input, Tag } from 'antd'
import { PlusOutlined, EditOutlined } from '@ant-design/icons'
import { useState } from 'react'
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { adminAPI } from '../../api/endpoints'
import { message } from 'antd'

const { Title, Text } = Typography

export default function RolesPage() {
  const [form] = Form.useForm()
  const [modalOpen, setModalOpen] = useState(false)
  const [editingId, setEditingId] = useState<number | null>(null)
  const qc = useQueryClient()

  const { data: res, isLoading } = useQuery({
    queryKey: ['admin-roles'],
    queryFn: adminAPI.listRoles,
  })

  const roles = res?.data || []

  const saveMutation = useMutation({
    mutationFn: (data: any) =>
      editingId ? adminAPI.updateRole(editingId, data) : adminAPI.createRole(data),
    onSuccess: () => {
      message.success('Role saved')
      qc.invalidateQueries({ queryKey: ['admin-roles'] })
      setModalOpen(false)
      form.resetFields()
    },
    onError: (err: any) => message.error(err?.response?.data?.error || 'Failed to save role'),
  })

  const columns = [
    {
      title: 'Role',
      key: 'role',
      render: (_: any, r: any) => (
        <div>
          <Text strong>{r.display_name}</Text>
          <br />
          <Tag style={{ fontSize: 10 }}>{r.name}</Tag>
        </div>
      ),
    },
    { title: 'Description', dataIndex: 'description', key: 'desc' },
    {
      title: 'System',
      dataIndex: 'is_system',
      key: 'sys',
      render: (v: boolean) => v ? <Tag color="orange">System</Tag> : null,
    },
    {
      title: 'Actions',
      key: 'actions',
      render: (_: any, r: any) => (
        !r.is_system && (
          <Button
            size="small"
            icon={<EditOutlined />}
            onClick={() => { setEditingId(r.id); form.setFieldsValue(r); setModalOpen(true) }}
          />
        )
      ),
    },
  ]

  return (
    <div>
      <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: 24 }}>
        <div>
          <Title level={3} style={{ margin: 0 }}>Roles & Permissions</Title>
          <Text type="secondary">Configure user roles and access levels</Text>
        </div>
        <Button
          type="primary"
          icon={<PlusOutlined />}
          onClick={() => { setEditingId(null); form.resetFields(); setModalOpen(true) }}
          style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
        >
          Create Role
        </Button>
      </div>

      <Card style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}>
        <Table dataSource={roles} columns={columns} rowKey="id" loading={isLoading} pagination={false} />
      </Card>

      <Modal
        title={editingId ? 'Edit Role' : 'Create Role'}
        open={modalOpen}
        onCancel={() => { setModalOpen(false); form.resetFields() }}
        footer={null}
      >
        <Form form={form} layout="vertical" onFinish={(v: any) => saveMutation.mutate(v)}>
          <Form.Item name="name" label="Role Identifier" rules={[{ required: true }]}>
            <Input placeholder="e.g. fleet_manager" />
          </Form.Item>
          <Form.Item name="display_name" label="Display Name" rules={[{ required: true }]}>
            <Input placeholder="e.g. Fleet Manager" />
          </Form.Item>
          <Form.Item name="description" label="Description">
            <Input.TextArea rows={2} />
          </Form.Item>
          <div style={{ display: 'flex', justifyContent: 'flex-end', gap: 8 }}>
            <Button onClick={() => setModalOpen(false)}>Cancel</Button>
            <Button
              type="primary"
              htmlType="submit"
              loading={saveMutation.isPending}
              style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
            >
              Save Role
            </Button>
          </div>
        </Form>
      </Modal>
    </div>
  )
}
