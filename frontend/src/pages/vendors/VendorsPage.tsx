import { useState } from 'react'
import { Card, Table, Button, Typography, Modal, Form, Input, Select, Row, Col, Tag, Space, Popconfirm } from 'antd'
import { PlusOutlined, EditOutlined, DeleteOutlined, SearchOutlined } from '@ant-design/icons'
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { vendorsAPI } from '../../api/endpoints'
import { message } from 'antd'

const { Title, Text } = Typography

export default function VendorsPage() {
  const [form] = Form.useForm()
  const [modalOpen, setModalOpen] = useState(false)
  const [editingId, setEditingId] = useState<number | null>(null)
  const [search, setSearch] = useState('')
  const qc = useQueryClient()

  const { data: res, isLoading } = useQuery({
    queryKey: ['vendors', search],
    queryFn: () => vendorsAPI.list({ search }),
  })

  const vendors = res?.data || []

  const saveMutation = useMutation({
    mutationFn: (data: any) =>
      editingId ? vendorsAPI.update(editingId, data) : vendorsAPI.create(data),
    onSuccess: () => {
      message.success(editingId ? 'Vendor updated' : 'Vendor added')
      qc.invalidateQueries({ queryKey: ['vendors'] })
      setModalOpen(false)
      form.resetFields()
      setEditingId(null)
    },
  })

  const deleteMutation = useMutation({
    mutationFn: vendorsAPI.delete,
    onSuccess: () => {
      message.success('Vendor removed')
      qc.invalidateQueries({ queryKey: ['vendors'] })
    },
  })

  const handleEdit = (r: any) => {
    setEditingId(r.id)
    form.setFieldsValue(r)
    setModalOpen(true)
  }

  const typeColors: Record<string, string> = {
    fuel: 'orange', maintenance: 'blue', insurance: 'green', leasing: 'purple', other: 'default',
  }

  const columns = [
    {
      title: 'Vendor',
      key: 'vendor',
      render: (_: any, r: any) => (
        <div>
          <Text strong style={{ fontSize: 13 }}>{r.name}</Text>
          <br />
          <Text type="secondary" style={{ fontSize: 11 }}>{r.contact_person || '-'}</Text>
        </div>
      ),
    },
    {
      title: 'Type',
      dataIndex: 'vendor_type',
      key: 'type',
      render: (t: string) => <Tag color={typeColors[t] || 'default'}>{t}</Tag>,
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
      title: 'Location',
      key: 'location',
      render: (_: any, r: any) => (
        <Text style={{ fontSize: 12 }}>
          {[r.city, r.state, r.country].filter(Boolean).join(', ') || '-'}
        </Text>
      ),
    },
    {
      title: 'Actions',
      key: 'actions',
      render: (_: any, r: any) => (
        <Space>
          <Button size="small" icon={<EditOutlined />} onClick={() => handleEdit(r)} />
          <Popconfirm title="Remove vendor?" onConfirm={() => deleteMutation.mutate(r.id)}>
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
          <Title level={3} style={{ margin: 0 }}>Vendors</Title>
          <Text type="secondary">Manage service providers and suppliers</Text>
        </div>
        <Button
          type="primary"
          icon={<PlusOutlined />}
          onClick={() => { setEditingId(null); form.resetFields(); setModalOpen(true) }}
          style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
        >
          Add Vendor
        </Button>
      </div>

      <Card style={{ borderRadius: 12, border: 'none', marginBottom: 16, boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}>
        <Input
          placeholder="Search vendors..."
          prefix={<SearchOutlined />}
          value={search}
          onChange={(e) => setSearch(e.target.value)}
          style={{ maxWidth: 320 }}
          allowClear
        />
      </Card>

      <Card style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}>
        <Table
          dataSource={vendors}
          columns={columns}
          rowKey="id"
          loading={isLoading}
          pagination={{ pageSize: 20 }}
          size="middle"
        />
      </Card>

      <Modal
        title={editingId ? 'Edit Vendor' : 'Add Vendor'}
        open={modalOpen}
        onCancel={() => { setModalOpen(false); form.resetFields() }}
        footer={null}
        width={620}
      >
        <Form form={form} layout="vertical" onFinish={(v: any) => saveMutation.mutate(v)}>
          <Row gutter={16}>
            <Col span={16}>
              <Form.Item name="name" label="Vendor Name" rules={[{ required: true }]}>
                <Input />
              </Form.Item>
            </Col>
            <Col span={8}>
              <Form.Item name="vendor_type" label="Type" initialValue="other">
                <Select options={[
                  { value: 'fuel', label: 'Fuel' },
                  { value: 'maintenance', label: 'Maintenance' },
                  { value: 'insurance', label: 'Insurance' },
                  { value: 'leasing', label: 'Leasing' },
                  { value: 'other', label: 'Other' },
                ]} />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="contact_person" label="Contact Person">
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
              <Form.Item name="city" label="City">
                <Input />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="state" label="State">
                <Input />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="country" label="Country">
                <Input />
              </Form.Item>
            </Col>
            <Col span={24}>
              <Form.Item name="address" label="Address">
                <Input.TextArea rows={2} />
              </Form.Item>
            </Col>
          </Row>
          <div style={{ display: 'flex', justifyContent: 'flex-end', gap: 8 }}>
            <Button onClick={() => setModalOpen(false)}>Cancel</Button>
            <Button
              type="primary"
              htmlType="submit"
              loading={saveMutation.isPending}
              style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
            >
              {editingId ? 'Update' : 'Add Vendor'}
            </Button>
          </div>
        </Form>
      </Modal>
    </div>
  )
}
