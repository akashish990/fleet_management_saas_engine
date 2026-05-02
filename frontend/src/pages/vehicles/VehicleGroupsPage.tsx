import { useState } from 'react'
import {
  Table, Button, Input, Space, Typography, Modal, Form,
  message, Popconfirm, Select, Tag, Breadcrumb, Row, Col,
} from 'antd'
import {
  PlusOutlined, EditOutlined, DeleteOutlined, SearchOutlined,
  TeamOutlined, UploadOutlined,
} from '@ant-design/icons'
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { vehicleGroupsAPI, vehiclesAPI } from '../../api/endpoints'

const { Title, Text } = Typography

export default function VehicleGroupsPage() {
  const queryClient = useQueryClient()
  const [form] = Form.useForm()

  const [search, setSearch] = useState('')
  const [page, setPage] = useState(1)
  const [modalOpen, setModalOpen] = useState(false)
  const [editingId, setEditingId] = useState<number | null>(null)

  const { data: res, isLoading } = useQuery({
    queryKey: ['vehicle-groups', search, page],
    queryFn: () => vehicleGroupsAPI.list({ search, page, page_size: 20 }),
  })

  const { data: vehiclesRes } = useQuery({
    queryKey: ['vehicles-all'],
    queryFn: () => vehiclesAPI.list({ page_size: 1000 }),
  })

  const groups: any[] = res?.data?.data ?? []
  const total: number = res?.data?.total ?? 0

  const allVehicles: any[] = vehiclesRes?.data?.data ?? []

  const vehicleOptions = allVehicles.map((v: any) => ({
    value: v.id,
    label: `${v.name} (${v.registration_number})`,
  }))

  const createMutation = useMutation({
    mutationFn: (data: any) =>
      editingId ? vehicleGroupsAPI.update(editingId, data) : vehicleGroupsAPI.create(data),
    onSuccess: () => {
      message.success(editingId ? 'Vehicle group updated' : 'Vehicle group created')
      queryClient.invalidateQueries({ queryKey: ['vehicle-groups'] })
      handleCloseModal()
    },
    onError: (err: any) =>
      message.error(err.response?.data?.error || 'Operation failed'),
  })

  const deleteMutation = useMutation({
    mutationFn: vehicleGroupsAPI.delete,
    onSuccess: () => {
      message.success('Vehicle group deleted')
      queryClient.invalidateQueries({ queryKey: ['vehicle-groups'] })
    },
    onError: (err: any) =>
      message.error(err.response?.data?.error || 'Cannot delete this group'),
  })

  function handleOpenCreate() {
    setEditingId(null)
    form.resetFields()
    setModalOpen(true)
  }

  async function handleOpenEdit(record: any) {
    setEditingId(record.id)
    // Fetch group vehicles
    try {
      const res = await vehicleGroupsAPI.get(record.id)
      const vehicles: any[] = res?.data?.vehicles ?? []
      form.setFieldsValue({
        name: record.name,
        description: record.description,
        vehicle_ids: vehicles.map((v: any) => v.id),
      })
    } catch {
      form.setFieldsValue({ name: record.name, description: record.description, vehicle_ids: [] })
    }
    setModalOpen(true)
  }

  function handleCloseModal() {
    setModalOpen(false)
    setEditingId(null)
    form.resetFields()
  }

  function handleSubmit(values: any) {
    createMutation.mutate(values)
  }

  const columns = [
    {
      title: 'Vehicle Group Name',
      dataIndex: 'name',
      key: 'name',
      render: (name: string, record: any) => (
        <Space>
          <Text strong>{name}</Text>
          {record.is_system && (
            <Tag color="blue" style={{ fontSize: 11 }}>System</Tag>
          )}
        </Space>
      ),
    },
    {
      title: 'Vehicles',
      dataIndex: 'vehicle_count',
      key: 'vehicle_count',
      render: (count: number) => <Text>{count}</Text>,
    },
    {
      title: 'Actions',
      key: 'actions',
      align: 'right' as const,
      render: (_: any, record: any) => (
        <Space>
          <Button
            size="small"
            type="text"
            icon={<EditOutlined style={{ color: record.is_system ? '#ccc' : '#667eea' }} />}
            disabled={record.is_system}
            onClick={() => handleOpenEdit(record)}
          />
          <Popconfirm
            title="Delete this group?"
            description="All vehicle assignments in this group will be removed."
            onConfirm={() => deleteMutation.mutate(record.id)}
            okText="Delete"
            okButtonProps={{ danger: true }}
            disabled={record.is_system}
          >
            <Button
              size="small"
              type="text"
              icon={<DeleteOutlined style={{ color: record.is_system ? '#ccc' : undefined }} />}
              disabled={record.is_system}
              danger={!record.is_system}
            />
          </Popconfirm>
        </Space>
      ),
    },
  ]

  return (
    <div>
      <Breadcrumb
        items={[{ title: 'Vehicles' }, { title: 'My Vehicle Groups' }]}
        style={{ marginBottom: 8 }}
      />
      <Title level={4} style={{ margin: '0 0 24px' }}>My Vehicle Groups</Title>

      <Row justify="space-between" align="middle" style={{ marginBottom: 16 }} gutter={[16, 16]}>
        <Col xs={24} sm={10} md={8}>
          <Input
            placeholder="Search vehicle group or vehicle number"
            prefix={<SearchOutlined style={{ color: '#ccc' }} />}
            value={search}
            onChange={(e) => { setSearch(e.target.value); setPage(1) }}
            allowClear
          />
        </Col>
        <Col>
          <Space>
            <Button icon={<UploadOutlined />}>Bulk Upload</Button>
            <Button
              type="primary"
              icon={<PlusOutlined />}
              onClick={handleOpenCreate}
              style={{ background: '#0d9b8e', borderColor: '#0d9b8e', borderRadius: 20 }}
            >
              Add Vehicle Group
            </Button>
          </Space>
        </Col>
      </Row>

      <Table
        dataSource={groups}
        columns={columns}
        rowKey="id"
        loading={isLoading}
        pagination={{
          current: page,
          pageSize: 20,
          total,
          onChange: (p) => setPage(p),
          showTotal: (t, range) => `Showing ${range[0]} - ${range[1]} of ${t}`,
        }}
        size="middle"
        style={{ background: '#fff', borderRadius: 8 }}
      />

      <Modal
        title={
          <Space>
            <TeamOutlined />
            {editingId ? 'Edit Vehicle Group' : 'Add Vehicle Group'}
          </Space>
        }
        open={modalOpen}
        onCancel={handleCloseModal}
        footer={null}
        width={560}
        destroyOnClose
      >
        <Form
          form={form}
          layout="vertical"
          onFinish={handleSubmit}
          style={{ marginTop: 16 }}
        >
          <Form.Item
            name="name"
            label="Name"
            rules={[{ required: true, message: 'Required' }]}
          >
            <Input placeholder="Enter your name" />
          </Form.Item>

          <Form.Item name="vehicle_ids" label="Assign Vehicles">
            <Select
              mode="multiple"
              placeholder="Select Vehicles"
              options={vehicleOptions}
              filterOption={(input, option) =>
                (option?.label as string)?.toLowerCase().includes(input.toLowerCase())
              }
              allowClear
              style={{ width: '100%' }}
            />
          </Form.Item>

          <Form.Item style={{ marginBottom: 0, textAlign: 'right' }}>
            <Space>
              <Button onClick={handleCloseModal}>Cancel</Button>
              <Button
                type="primary"
                htmlType="submit"
                loading={createMutation.isPending}
                style={{ background: '#0d9b8e', borderColor: '#0d9b8e', borderRadius: 20 }}
              >
                {editingId ? 'Update Vehicle Group' : 'Add Vehicle Group'}
              </Button>
            </Space>
          </Form.Item>
        </Form>
      </Modal>
    </div>
  )
}
