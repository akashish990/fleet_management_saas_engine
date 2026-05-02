import { useState } from 'react'
import {
  Card, Table, Button, Typography, Modal, Form, Input,
  InputNumber, Select, DatePicker, Row, Col, Statistic, Tag, message
} from 'antd'
import { PlusOutlined, ThunderboltOutlined } from '@ant-design/icons'
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { vehiclesAPI, expensesAPI } from '../../api/endpoints'
import { BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer, LineChart, Line } from 'recharts'
import dayjs from 'dayjs'

const { Title, Text } = Typography

export default function FuelPage() {
  const [form] = Form.useForm()
  const [modalOpen, setModalOpen] = useState(false)
  const qc = useQueryClient()

  const { data: vehiclesRes } = useQuery({
    queryKey: ['vehicles-list'],
    queryFn: () => vehiclesAPI.list({ page_size: 100 }),
  })
  const vehicles = vehiclesRes?.data?.data || vehiclesRes?.data || []

  const { data: categoriesRes } = useQuery({
    queryKey: ['expense-categories'],
    queryFn: expensesAPI.getCategories,
  })
  const fuelCategory = (categoriesRes?.data || []).find((c: any) =>
    c.name?.toLowerCase() === 'fuel'
  )

  const { data: expensesRes, isLoading } = useQuery({
    queryKey: ['fuel-expenses', fuelCategory?.id],
    queryFn: () => expensesAPI.list({
      category_id: fuelCategory?.id,
      page_size: 100,
    }),
    enabled: !!fuelCategory?.id,
  })
  const fuelLogs = expensesRes?.data?.data || expensesRes?.data || []

  const { data: summaryRes } = useQuery({
    queryKey: ['expenses-summary'],
    queryFn: expensesAPI.getSummary,
  })
  const monthly = summaryRes?.data?.monthly || []

  const addMutation = useMutation({
    mutationFn: (data: any) => expensesAPI.create({
      ...data,
      title: `Fuel Fill-up - ${data.liters}L`,
      expense_date: data.date?.toISOString(),
      category_id: fuelCategory?.id,
    }),
    onSuccess: () => {
      message.success('Fuel log added')
      qc.invalidateQueries({ queryKey: ['fuel-expenses'] })
      qc.invalidateQueries({ queryKey: ['expenses-summary'] })
      setModalOpen(false)
      form.resetFields()
    },
    onError: (err: any) => message.error(err?.response?.data?.error || 'Failed to add fuel log'),
  })

  const totalLiters = fuelLogs.reduce((sum: number, e: any) => sum + (e.liters || 0), 0)
  const totalCost = fuelLogs.reduce((sum: number, e: any) => sum + (e.amount || 0), 0)
  const avgCostPerLiter = totalLiters > 0 ? totalCost / totalLiters : 0

  const columns = [
    {
      title: 'Date',
      dataIndex: 'expense_date',
      key: 'date',
      render: (d: string) => dayjs(d).format('DD MMM YYYY'),
    },
    {
      title: 'Vehicle',
      key: 'vehicle',
      render: (_: any, r: any) => r.vehicle?.name || '-',
    },
    {
      title: 'Liters',
      dataIndex: 'liters',
      key: 'liters',
      render: (v: number) => v ? `${v} L` : '-',
    },
    {
      title: 'Amount',
      dataIndex: 'amount',
      key: 'amount',
      render: (v: number) => `$${v?.toFixed(2)}`,
    },
    {
      title: 'Cost/L',
      key: 'rate',
      render: (_: any, r: any) => r.liters ? `$${(r.amount / r.liters).toFixed(2)}` : '-',
    },
    {
      title: 'Station',
      dataIndex: 'notes',
      key: 'notes',
      render: (v: string) => v || '-',
    },
    {
      title: 'Odometer',
      dataIndex: 'description',
      key: 'odometer',
      render: (v: string) => v ? `${v} km` : '-',
    },
  ]

  return (
    <div>
      <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: 24 }}>
        <div>
          <Title level={3} style={{ margin: 0 }}>Fuel Management</Title>
          <Text type="secondary">Track fuel consumption and costs</Text>
        </div>
        <Button
          type="primary"
          icon={<PlusOutlined />}
          onClick={() => setModalOpen(true)}
          style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
        >
          Add Fuel Log
        </Button>
      </div>

      {/* Stats */}
      <Row gutter={[16, 16]} style={{ marginBottom: 24 }}>
        {[
          { title: 'Total Fuel (This Month)', value: `${totalLiters.toFixed(0)} L`, color: '#667eea' },
          { title: 'Total Cost (This Month)', value: `$${totalCost.toFixed(2)}`, color: '#52c41a' },
          { title: 'Avg Cost / Liter', value: `$${avgCostPerLiter.toFixed(2)}`, color: '#faad14' },
          { title: 'Fill-ups', value: fuelLogs.length, color: '#ff4d4f' },
        ].map(stat => (
          <Col xs={12} lg={6} key={stat.title}>
            <Card style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}>
              <Statistic title={stat.title} value={stat.value} valueStyle={{ color: stat.color, fontSize: 22 }} />
            </Card>
          </Col>
        ))}
      </Row>

      {/* Monthly Chart */}
      {monthly.length > 0 && (
        <Card
          title="Monthly Fuel Cost"
          style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)', marginBottom: 16 }}
        >
          <ResponsiveContainer width="100%" height={200}>
            <BarChart data={monthly}>
              <CartesianGrid strokeDasharray="3 3" stroke="#f0f0f0" />
              <XAxis dataKey="month" tick={{ fontSize: 12 }} />
              <YAxis tick={{ fontSize: 12 }} />
              <Tooltip formatter={(v: any) => [`$${Number(v).toFixed(2)}`, 'Cost']} />
              <Bar dataKey="total" fill="#667eea" radius={[4, 4, 0, 0]} />
            </BarChart>
          </ResponsiveContainer>
        </Card>
      )}

      {/* Fuel Log Table */}
      <Card style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}>
        <Table
          dataSource={fuelLogs}
          columns={columns}
          rowKey="id"
          loading={isLoading}
          pagination={{ pageSize: 20 }}
          size="middle"
        />
      </Card>

      {/* Add Fuel Modal */}
      <Modal
        title={<><ThunderboltOutlined style={{ color: '#faad14', marginRight: 8 }} />Add Fuel Log</>}
        open={modalOpen}
        onCancel={() => { setModalOpen(false); form.resetFields() }}
        footer={null}
        width={480}
      >
        <Form form={form} layout="vertical" onFinish={(v: any) => addMutation.mutate(v)}>
          <Row gutter={16}>
            <Col span={12}>
              <Form.Item name="vehicle_id" label="Vehicle" rules={[{ required: true }]}>
                <Select placeholder="Select vehicle" options={vehicles.map((v: any) => ({ value: v.id, label: v.name }))} />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="date" label="Date" rules={[{ required: true }]}>
                <DatePicker style={{ width: '100%' }} defaultValue={dayjs()} />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="liters" label="Liters Filled" rules={[{ required: true }]}>
                <InputNumber min={0} style={{ width: '100%' }} placeholder="e.g. 45.5" precision={2} />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="amount" label="Total Cost ($)" rules={[{ required: true }]}>
                <InputNumber min={0} style={{ width: '100%' }} placeholder="e.g. 68.00" precision={2} />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="description" label="Odometer (km)">
                <Input placeholder="e.g. 45230" />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="notes" label="Station Name">
                <Input placeholder="e.g. BPCL Station" />
              </Form.Item>
            </Col>
          </Row>
          <div style={{ display: 'flex', justifyContent: 'flex-end', gap: 8 }}>
            <Button onClick={() => setModalOpen(false)}>Cancel</Button>
            <Button
              type="primary"
              htmlType="submit"
              loading={addMutation.isPending}
              style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
            >
              Save Fuel Log
            </Button>
          </div>
        </Form>
      </Modal>
    </div>
  )
}
