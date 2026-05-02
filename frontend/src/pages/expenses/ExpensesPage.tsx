import { useState } from 'react'
import {
  Card, Table, Button, Space, Tag, Typography, Modal, Form, Input,
  Select, InputNumber, DatePicker, Row, Col, Statistic, Popconfirm
} from 'antd'
import { PlusOutlined, DeleteOutlined, EditOutlined, DollarOutlined } from '@ant-design/icons'
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { expensesAPI, vehiclesAPI, driversAPI } from '../../api/endpoints'
import { message } from 'antd'
import dayjs from 'dayjs'
import { PieChart, Pie, Cell, Tooltip, Legend, ResponsiveContainer } from 'recharts'

const { Title, Text } = Typography
const COLORS = ['#667eea', '#52c41a', '#faad14', '#ff4d4f', '#13c2c2', '#722ed1', '#eb2f96', '#fa8c16']

export default function ExpensesPage() {
  const [form] = Form.useForm()
  const [modalOpen, setModalOpen] = useState(false)
  const [editingId, setEditingId] = useState<number | null>(null)
  const [page, setPage] = useState(1)
  const qc = useQueryClient()

  const { data: res, isLoading } = useQuery({
    queryKey: ['expenses', page],
    queryFn: () => expensesAPI.list({ page, page_size: 20 }),
  })

  const { data: catsRes } = useQuery({ queryKey: ['expense-categories'], queryFn: expensesAPI.getCategories })
  const { data: summaryRes } = useQuery({ queryKey: ['expense-summary'], queryFn: expensesAPI.getSummary })
  const { data: vehiclesRes } = useQuery({ queryKey: ['vehicles-select'], queryFn: () => vehiclesAPI.list({ page_size: 100 }) })
  const { data: driversRes } = useQuery({ queryKey: ['drivers-select'], queryFn: () => driversAPI.list({ page_size: 100 }) })

  const expenses = res?.data?.data || []
  const total = res?.data?.total || 0
  const categories = catsRes?.data || []
  const monthly = summaryRes?.data?.monthly || []

  const totalExpenses = expenses.reduce((a: number, e: any) => a + e.amount, 0)

  const saveMutation = useMutation({
    mutationFn: (data: any) =>
      editingId ? expensesAPI.update(editingId, data) : expensesAPI.create(data),
    onSuccess: () => {
      message.success('Expense saved')
      qc.invalidateQueries({ queryKey: ['expenses'] })
      qc.invalidateQueries({ queryKey: ['expense-summary'] })
      setModalOpen(false)
      form.resetFields()
      setEditingId(null)
    },
  })

  const deleteMutation = useMutation({
    mutationFn: expensesAPI.delete,
    onSuccess: () => {
      message.success('Expense deleted')
      qc.invalidateQueries({ queryKey: ['expenses'] })
    },
  })

  const handleEdit = (r: any) => {
    setEditingId(r.id)
    form.setFieldsValue({ ...r, expense_date: r.expense_date ? dayjs(r.expense_date) : null })
    setModalOpen(true)
  }

  const columns = [
    {
      title: 'Title',
      dataIndex: 'title',
      key: 'title',
      render: (t: string, r: any) => (
        <div>
          <Text strong style={{ fontSize: 13 }}>{t}</Text>
          <br />
          <Text type="secondary" style={{ fontSize: 11 }}>{r.vehicle?.name || '-'}</Text>
        </div>
      ),
    },
    {
      title: 'Category',
      key: 'category',
      render: (_: any, r: any) => (
        <Tag color="blue">{r.category?.name || 'Other'}</Tag>
      ),
    },
    {
      title: 'Amount',
      dataIndex: 'amount',
      key: 'amount',
      render: (v: number, r: any) => (
        <Text strong style={{ color: '#667eea' }}>${v.toFixed(2)} {r.currency}</Text>
      ),
    },
    {
      title: 'Date',
      dataIndex: 'expense_date',
      key: 'date',
      render: (d: string) => dayjs(d).format('DD MMM YYYY'),
    },
    {
      title: 'Payment',
      dataIndex: 'payment_method',
      key: 'payment',
      render: (m: string) => <Tag>{m?.replace('_', ' ')}</Tag>,
    },
    {
      title: 'Approved',
      dataIndex: 'is_approved',
      key: 'approved',
      render: (v: boolean) => <Tag color={v ? 'success' : 'default'}>{v ? 'Yes' : 'Pending'}</Tag>,
    },
    {
      title: 'Actions',
      key: 'actions',
      render: (_: any, r: any) => (
        <Space>
          <Button size="small" icon={<EditOutlined />} onClick={() => handleEdit(r)} />
          <Popconfirm title="Delete expense?" onConfirm={() => deleteMutation.mutate(r.id)}>
            <Button size="small" danger icon={<DeleteOutlined />} />
          </Popconfirm>
        </Space>
      ),
    },
  ]

  // Pie chart data by category
  const categoryTotals: Record<string, number> = {}
  expenses.forEach((e: any) => {
    const cat = e.category?.name || 'Other'
    categoryTotals[cat] = (categoryTotals[cat] || 0) + e.amount
  })
  const pieData = Object.entries(categoryTotals).map(([name, value]) => ({ name, value }))

  return (
    <div>
      <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: 24 }}>
        <div>
          <Title level={3} style={{ margin: 0 }}>My Expenses</Title>
          <Text type="secondary">Track and manage fleet expenses</Text>
        </div>
        <Button
          type="primary"
          icon={<PlusOutlined />}
          onClick={() => { setEditingId(null); form.resetFields(); setModalOpen(true) }}
          style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
        >
          Add Expense
        </Button>
      </div>

      <Row gutter={[16, 16]} style={{ marginBottom: 24 }}>
        <Col xs={24} sm={8}>
          <Card style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)', textAlign: 'center' }}>
            <Statistic title="Total Expenses" value={`$${totalExpenses.toFixed(2)}`} prefix={<DollarOutlined />} />
          </Card>
        </Col>
        <Col xs={24} sm={16}>
          {pieData.length > 0 && (
            <Card style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}>
              <ResponsiveContainer width="100%" height={120}>
                <PieChart>
                  <Pie data={pieData} dataKey="value" cx="50%" cy="50%" outerRadius={50}>
                    {pieData.map((_: any, idx: number) => (
                      <Cell key={idx} fill={COLORS[idx % COLORS.length]} />
                    ))}
                  </Pie>
                  <Tooltip formatter={(v: any) => [`$${Number(v).toFixed(2)}`, '']} />
                  <Legend iconSize={10} />
                </PieChart>
              </ResponsiveContainer>
            </Card>
          )}
        </Col>
      </Row>

      <Card style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}>
        <Table
          dataSource={expenses}
          columns={columns}
          rowKey="id"
          loading={isLoading}
          pagination={{ current: page, total, onChange: setPage, showTotal: t => `${t} expenses` }}
          size="middle"
        />
      </Card>

      <Modal
        title={editingId ? 'Edit Expense' : 'Add Expense'}
        open={modalOpen}
        onCancel={() => { setModalOpen(false); form.resetFields() }}
        footer={null}
        width={620}
      >
        <Form form={form} layout="vertical" onFinish={(v: any) => saveMutation.mutate({ ...v, expense_date: v.expense_date?.toISOString() })}>
          <Row gutter={16}>
            <Col span={24}>
              <Form.Item name="title" label="Title" rules={[{ required: true }]}>
                <Input placeholder="e.g. Fuel refill - Toyota Camry" />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="category_id" label="Category">
                <Select options={categories.map((c: any) => ({ value: c.id, label: c.name }))} />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="vehicle_id" label="Vehicle">
                <Select
                  allowClear
                  options={(vehiclesRes?.data?.data || []).map((v: any) => ({ value: v.id, label: v.name }))}
                />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="amount" label="Amount" rules={[{ required: true }]}>
                <InputNumber min={0} style={{ width: '100%' }} prefix="$" />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="currency" label="Currency" initialValue="USD">
                <Select options={[
                  { value: 'USD', label: 'USD' },
                  { value: 'EUR', label: 'EUR' },
                  { value: 'GBP', label: 'GBP' },
                  { value: 'INR', label: 'INR' },
                  { value: 'OMR', label: 'OMR' },
                ]} />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="expense_date" label="Date" rules={[{ required: true }]}>
                <DatePicker style={{ width: '100%' }} />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="payment_method" label="Payment Method" initialValue="cash">
                <Select options={[
                  { value: 'cash', label: 'Cash' },
                  { value: 'card', label: 'Card' },
                  { value: 'bank_transfer', label: 'Bank Transfer' },
                  { value: 'other', label: 'Other' },
                ]} />
              </Form.Item>
            </Col>
            <Col span={24}>
              <Form.Item name="notes" label="Notes">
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
              Save Expense
            </Button>
          </div>
        </Form>
      </Modal>
    </div>
  )
}
