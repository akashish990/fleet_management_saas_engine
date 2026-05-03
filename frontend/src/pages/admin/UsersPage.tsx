import { useState } from 'react'
import {
  Card, Table, Button, Typography, Modal, Form, Input, Select, Tag,
  Space, Popconfirm, Avatar, Switch, Row, Col
} from 'antd'
import {
  PlusOutlined, EditOutlined, DeleteOutlined, KeyOutlined,
  SearchOutlined
} from '@ant-design/icons'
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { adminAPI } from '../../api/endpoints'
import { message } from 'antd'
import { formatTime, fromNowTz } from '../../utils/time'
import { useUserTimezone } from '../../store/authStore'
import { COUNTRIES } from '../../data/countries'

const { Title, Text } = Typography

export default function UsersPage() {
  const [form] = Form.useForm()
  const [pwForm] = Form.useForm()
  const [createModal, setCreateModal] = useState(false)
  const [editingId, setEditingId] = useState<number | null>(null)
  const [pwModal, setPwModal] = useState<number | null>(null)
  const [search, setSearch] = useState('')
  const [page, setPage] = useState(1)
  const qc = useQueryClient()
  const userTz = useUserTimezone()

  const { data: usersRes, isLoading } = useQuery({
    queryKey: ['admin-users', search, page],
    queryFn: () => adminAPI.listUsers({ search, page, page_size: 20 }),
  })

  const { data: rolesRes } = useQuery({
    queryKey: ['admin-roles'],
    queryFn: adminAPI.listRoles,
  })

  const users = usersRes?.data?.data || []
  const total = usersRes?.data?.total || 0
  const roles = rolesRes?.data || []

  const createMutation = useMutation({
    mutationFn: adminAPI.createUser,
    onSuccess: () => {
      message.success('User created successfully')
      qc.invalidateQueries({ queryKey: ['admin-users'] })
      setCreateModal(false)
      form.resetFields()
    },
    onError: (e: any) => message.error(e.response?.data?.error || 'Failed to create user'),
  })

  const updateMutation = useMutation({
    mutationFn: ({ id, data }: { id: number; data: any }) => adminAPI.updateUser(id, data),
    onSuccess: () => {
      message.success('User updated')
      qc.invalidateQueries({ queryKey: ['admin-users'] })
      setCreateModal(false)
      form.resetFields()
      setEditingId(null)
    },
  })

  const deleteMutation = useMutation({
    mutationFn: adminAPI.deleteUser,
    onSuccess: () => {
      message.success('User deleted')
      qc.invalidateQueries({ queryKey: ['admin-users'] })
    },
  })

  const toggleStatusMutation = useMutation({
    mutationFn: adminAPI.toggleUserStatus,
    onSuccess: () => qc.invalidateQueries({ queryKey: ['admin-users'] }),
  })

  const resetPwMutation = useMutation({
    mutationFn: ({ id, password }: { id: number; password: string }) =>
      adminAPI.resetPassword(id, password),
    onSuccess: () => {
      message.success('Password reset successfully')
      setPwModal(null)
      pwForm.resetFields()
    },
  })

  const handleEdit = (r: any) => {
    setEditingId(r.id)
    form.setFieldsValue({ ...r })
    setCreateModal(true)
  }

  const handleSubmit = (values: any) => {
    if (editingId) {
      updateMutation.mutate({ id: editingId, data: values })
    } else {
      createMutation.mutate(values)
    }
  }

  const columns = [
    {
      title: 'User',
      key: 'user',
      render: (_: any, r: any) => (
        <Space>
          <Avatar
            style={{ background: r.is_admin ? '#ff4d4f' : '#667eea' }}
            size={36}
          >
            {r.first_name?.[0]?.toUpperCase()}
          </Avatar>
          <div>
            <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
              <Text strong style={{ fontSize: 13 }}>{r.first_name} {r.last_name}</Text>
              {r.is_admin && <Tag color="red" style={{ fontSize: 10 }}>Admin</Tag>}
            </div>
            <Text type="secondary" style={{ fontSize: 11 }}>{r.email}</Text>
          </div>
        </Space>
      ),
    },
    {
      title: 'Role',
      key: 'role',
      render: (_: any, r: any) => (
        <Tag color="blue">{r.role?.display_name || 'No Role'}</Tag>
      ),
    },
    {
      title: 'Status',
      key: 'status',
      render: (_: any, r: any) => (
        <Switch
          checked={r.is_active}
          size="small"
          checkedChildren="Active"
          unCheckedChildren="Inactive"
          onChange={() => toggleStatusMutation.mutate(r.id)}
        />
      ),
    },
    {
      title: 'Last Login',
      dataIndex: 'last_login_at',
      key: 'login',
      render: (d: string) => d ? fromNowTz(d, userTz) : <Text type="secondary">Never</Text>,
    },
    {
      title: 'Created',
      dataIndex: 'created_at',
      key: 'created',
      render: (d: string) => formatTime(d, 'DD MMM YYYY', userTz),
    },
    {
      title: 'Actions',
      key: 'actions',
      render: (_: any, r: any) => (
        <Space>
          <Button size="small" icon={<EditOutlined />} onClick={() => handleEdit(r)} />
          <Button size="small" icon={<KeyOutlined />} onClick={() => setPwModal(r.id)} />
          <Popconfirm title="Delete this user?" onConfirm={() => deleteMutation.mutate(r.id)}>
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
          <Title level={3} style={{ margin: 0 }}>User Management</Title>
          <Text type="secondary">Manage user accounts and access</Text>
        </div>
        <Button
          type="primary"
          icon={<PlusOutlined />}
          onClick={() => { setEditingId(null); form.resetFields(); setCreateModal(true) }}
          style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
        >
          Create Account
        </Button>
      </div>

      <Card style={{ borderRadius: 12, border: 'none', marginBottom: 16, boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}>
        <Input
          placeholder="Search by name or email..."
          prefix={<SearchOutlined />}
          value={search}
          onChange={(e) => { setSearch(e.target.value); setPage(1) }}
          style={{ maxWidth: 320 }}
          allowClear
        />
      </Card>

      <Card style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}>
        <Table
          dataSource={users}
          columns={columns}
          rowKey="id"
          loading={isLoading}
          pagination={{
            current: page,
            total,
            onChange: setPage,
            showTotal: t => `${t} users`,
          }}
          size="middle"
        />
      </Card>

      {/* Create/Edit Modal */}
      <Modal
        title={editingId ? 'Edit User' : 'Create User Account'}
        open={createModal}
        onCancel={() => { setCreateModal(false); form.resetFields(); setEditingId(null) }}
        footer={null}
        width={600}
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
              <Form.Item name="email" label="Email" rules={[{ required: true, type: 'email' }]}>
                <Input />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="phone" label="Phone">
                <Input />
              </Form.Item>
            </Col>
            {!editingId && (
              <Col span={12}>
                <Form.Item name="password" label="Password" rules={[{ required: true, min: 8 }]}>
                  <Input.Password placeholder="Min 8 characters" />
                </Form.Item>
              </Col>
            )}
            <Col span={12}>
              <Form.Item name="role_id" label="Role">
                <Select
                  allowClear
                  placeholder="Select role"
                  options={roles.map((r: any) => ({ value: r.id, label: r.display_name }))}
                />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="country" label="Country">
                <Select
                  showSearch
                  allowClear
                  placeholder="Select country"
                  onChange={(code: string) => {
                    const found = COUNTRIES.find(c => c.code === code)
                    if (found) form.setFieldValue('timezone', found.timezone)
                  }}
                  filterOption={(input, option) =>
                    (option?.label as string ?? '').toLowerCase().includes(input.toLowerCase())
                  }
                  options={COUNTRIES.map(c => ({ value: c.code, label: c.name }))}
                />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="timezone" label="Timezone">
                <Select
                  showSearch
                  placeholder="Auto-filled from country"
                  filterOption={(input, option) =>
                    (option?.value as string ?? '').toLowerCase().includes(input.toLowerCase())
                  }
                  options={Array.from(new Set(COUNTRIES.map(c => c.timezone))).sort().map(tz => ({
                    value: tz, label: tz,
                  }))}
                />
              </Form.Item>
            </Col>
          </Row>
          <div style={{ display: 'flex', justifyContent: 'flex-end', gap: 8 }}>
            <Button onClick={() => { setCreateModal(false); form.resetFields() }}>Cancel</Button>
            <Button
              type="primary"
              htmlType="submit"
              loading={createMutation.isPending || updateMutation.isPending}
              style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
            >
              {editingId ? 'Update User' : 'Create Account'}
            </Button>
          </div>
        </Form>
      </Modal>

      {/* Reset Password Modal */}
      <Modal
        title="Reset Password"
        open={!!pwModal}
        onCancel={() => { setPwModal(null); pwForm.resetFields() }}
        footer={null}
      >
        <Form form={pwForm} layout="vertical" onFinish={(v: any) => resetPwMutation.mutate({ id: pwModal!, password: v.password })}>
          <Form.Item name="password" label="New Password" rules={[{ required: true, min: 8 }]}>
            <Input.Password placeholder="Min 8 characters" />
          </Form.Item>
          <Form.Item
            name="confirm"
            label="Confirm Password"
            rules={[
              { required: true },
              ({ getFieldValue }) => ({
                validator(_, value) {
                  if (!value || getFieldValue('password') === value) return Promise.resolve()
                  return Promise.reject('Passwords do not match')
                },
              }),
            ]}
          >
            <Input.Password />
          </Form.Item>
          <div style={{ display: 'flex', justifyContent: 'flex-end', gap: 8 }}>
            <Button onClick={() => setPwModal(null)}>Cancel</Button>
            <Button
              type="primary"
              htmlType="submit"
              loading={resetPwMutation.isPending}
              style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
            >
              Reset Password
            </Button>
          </div>
        </Form>
      </Modal>
    </div>
  )
}
