import { useState, useRef } from 'react'
import {
  Card, Table, Button, Space, Tag, Typography, Modal, Form, Input,
  Select, InputNumber, DatePicker, Row, Col, Statistic, Popconfirm,
  Divider, List, Tooltip, Spin, message,
} from 'antd'
import {
  PlusOutlined, DeleteOutlined, EditOutlined, DollarOutlined,
  UploadOutlined, FileTextOutlined, EyeOutlined, FilePdfOutlined, DownloadOutlined,
} from '@ant-design/icons'
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { expensesAPI, vehiclesAPI, driversAPI } from '../../api/endpoints'
import { useAuthStore } from '../../store/authStore'
import dayjs from 'dayjs'
import { PieChart, Pie, Cell, Tooltip as RechartTooltip, Legend, ResponsiveContainer } from 'recharts'

const { Title, Text } = Typography
const COLORS = ['#667eea', '#52c41a', '#faad14', '#ff4d4f', '#13c2c2', '#722ed1', '#eb2f96', '#fa8c16']

const EXPENSE_TYPES = ['Repair', 'Service', 'Oiling', 'Toll Tax', 'Fueling', 'Others']
const RECIPIENT_TYPES = ['Driver', 'Vendor', 'Consigner']

// Country → currency mapping; extend here for more locales
const COUNTRY_CURRENCY: Record<string, { code: string; symbol: string }> = {
  India:          { code: 'INR', symbol: '₹' },
  IN:             { code: 'INR', symbol: '₹' },
  'United States':{ code: 'USD', symbol: '$' },
  US:             { code: 'USD', symbol: '$' },
  'United Kingdom':{ code: 'GBP', symbol: '£' },
  GB:             { code: 'GBP', symbol: '£' },
  Oman:           { code: 'OMR', symbol: 'OMR' },
  OM:             { code: 'OMR', symbol: 'OMR' },
  Germany:        { code: 'EUR', symbol: '€' },
  DE:             { code: 'EUR', symbol: '€' },
  France:         { code: 'EUR', symbol: '€' },
  FR:             { code: 'EUR', symbol: '€' },
}

function getCurrency(country?: string) {
  if (!country) return { code: 'USD', symbol: '$' }
  return COUNTRY_CURRENCY[country] ?? { code: 'USD', symbol: '$' }
}

export default function ExpensesPage() {
  const [form] = Form.useForm()
  const [modalOpen, setModalOpen] = useState(false)
  const [editingId, setEditingId] = useState<number | null>(null)
  const [page, setPage] = useState(1)
  const [vehicleInfo, setVehicleInfo] = useState<{ registration_number: string; driver_name: string; driver_id?: number } | null>(null)
  const [vehicleInfoLoading, setVehicleInfoLoading] = useState(false)
  const [pendingFiles, setPendingFiles] = useState<File[]>([])
  const [existingDocs, setExistingDocs] = useState<any[]>([])
  const [docsModal, setDocsModal] = useState<{ open: boolean; expenseId: number | null; docs: any[] }>({
    open: false, expenseId: null, docs: [],
  })
  const [saving, setSaving] = useState(false)
  const [pdfPreview, setPdfPreview] = useState<{ open: boolean; docId: number | null; url: string | null; name: string }>({
    open: false, docId: null, url: null, name: '',
  })
  const fileInputRef = useRef<HTMLInputElement>(null)
  const qc = useQueryClient()

  const user = useAuthStore(s => s.user)
  const { code: currencyCode, symbol: currencySymbol } = getCurrency(user?.country)

  // ── View / Download PDF ───────────────────────────────────────────────────

  const docUrl = (docId: number, download = false) => {
    const base = import.meta.env.VITE_API_URL || '/api/v1'
    const token = localStorage.getItem('fleet_token') || ''
    return `${base}/expense-docs/${docId}/view?token=${encodeURIComponent(token)}${download ? '&download=1' : ''}`
  }

  const handleViewDoc = (docId: number, fileName: string) => {
    setPdfPreview({ open: true, docId, name: fileName })
  }

  const closePdfPreview = () => {
    setPdfPreview({ open: false, docId: null, name: '' })
  }

  const handleDownloadDoc = (docId: number, _fileName: string) => {
    const a = document.createElement('a')
    a.href = docUrl(docId, true)
    document.body.appendChild(a)
    a.click()
    document.body.removeChild(a)
  }

  // ── Queries ──────────────────────────────────────────────────────────────

  const { data: res, isLoading } = useQuery({
    queryKey: ['expenses', page],
    queryFn: () => expensesAPI.list({ page, page_size: 20 }),
  })

  const { data: summaryRes } = useQuery({ queryKey: ['expense-summary'], queryFn: expensesAPI.getSummary })
  const { data: vehiclesRes } = useQuery({
    queryKey: ['vehicles-select'],
    queryFn: () => vehiclesAPI.list({ page_size: 200 }),
  })

  const { data: driversRes } = useQuery({
    queryKey: ['drivers-select'],
    queryFn: () => driversAPI.list({ page_size: 200 }),
  })

  const expenses   = res?.data?.data || []
  const total      = res?.data?.total || 0
  const monthly    = summaryRes?.data?.monthly || []

  // ── Mutations ─────────────────────────────────────────────────────────────

  const deleteMutation = useMutation({
    mutationFn: expensesAPI.delete,
    onSuccess: () => {
      message.success('Expense deleted')
      qc.invalidateQueries({ queryKey: ['expenses'] })
    },
  })

  const deleteDocMutation = useMutation({
    mutationFn: expensesAPI.deleteDocument,
    onSuccess: (_, docId) => {
      setExistingDocs(d => d.filter(x => x.id !== docId))
      setDocsModal(m => ({ ...m, docs: m.docs.filter(x => x.id !== docId) }))
      message.success('Document removed')
    },
  })

  // ── Vehicle selection handler ─────────────────────────────────────────────

  const handleVehicleChange = async (vehicleId: number | undefined) => {
    if (!vehicleId) { setVehicleInfo(null); form.setFieldValue('driver_id', undefined); return }
    setVehicleInfoLoading(true)
    try {
      const r = await vehiclesAPI.getDriverInfo(vehicleId)
      setVehicleInfo(r.data)
      // Auto-populate driver from vehicle assignment (user can still override)
      if (r.data?.driver_id) form.setFieldValue('driver_id', r.data.driver_id)
    } catch {
      setVehicleInfo(null)
    } finally {
      setVehicleInfoLoading(false)
    }
  }

  // ── Open edit modal ───────────────────────────────────────────────────────

  const handleEdit = async (r: any) => {
    // Open modal first so the form is guaranteed to be mounted
    setEditingId(r.id)
    setPendingFiles([])
    setExistingDocs([])
    setVehicleInfo(null)
    setModalOpen(true)

    // Small tick to let React commit the open state before setting values
    await new Promise(res => setTimeout(res, 0))

    form.resetFields()
    form.setFieldsValue({
      vehicle_id:     r.vehicle_id  ?? undefined,
      driver_id:      r.driver_id   ?? undefined,
      expense_type:   r.expense_type   || undefined,
      expense_date:   r.expense_date   ? dayjs(r.expense_date) : null,
      amount:         r.amount,
      location:       r.location       || '',
      notes:          r.notes          || '',
      recipient_type: r.recipient_type || undefined,
      invoice_number: r.invoice_number || '',
    })

    if (r.vehicle_id) {
      setVehicleInfoLoading(true)
      try {
        const info = await vehiclesAPI.getDriverInfo(r.vehicle_id)
        setVehicleInfo(info.data)
      } catch { /* ignore */ }
      finally { setVehicleInfoLoading(false) }
    }

    try {
      const docsRes = await expensesAPI.getDocuments(r.id)
      setExistingDocs(docsRes.data || [])
    } catch {
      setExistingDocs([])
    }
  }

  const openAddModal = () => {
    setEditingId(null)
    setPendingFiles([])
    setExistingDocs([])
    setVehicleInfo(null)
    form.resetFields()
    setModalOpen(true)
  }

  // ── Save handler ──────────────────────────────────────────────────────────

  const handleSave = async (values: any) => {
    setSaving(true)
    try {
      const payload = {
        ...values,
        title: values.expense_type ? `${values.expense_type} Expense` : 'Expense',
        payment_method: 'cash',
        expense_date: values.expense_date?.toISOString(),
        currency: currencyCode,
      }

      let savedId = editingId
      if (editingId) {
        await expensesAPI.update(editingId, payload)
      } else {
        const r = await expensesAPI.create(payload)
        savedId = r.data?.id
      }

      if (pendingFiles.length > 0 && savedId) {
        for (const file of pendingFiles) {
          try { await expensesAPI.uploadDocument(savedId, file) }
          catch { message.warning(`Could not upload ${file.name}`) }
        }
      }

      qc.invalidateQueries({ queryKey: ['expenses'] })
      qc.invalidateQueries({ queryKey: ['expense-summary'] })
      message.success('Expense saved')
      setModalOpen(false)
      form.resetFields()
      setPendingFiles([])
      setExistingDocs([])
      setEditingId(null)
      setVehicleInfo(null)
    } catch {
      message.error('Failed to save expense')
    } finally {
      setSaving(false)
    }
  }

  // ── View documents modal ──────────────────────────────────────────────────

  const openDocsModal = async (expense: any) => {
    try {
      const r = await expensesAPI.getDocuments(expense.id)
      setDocsModal({ open: true, expenseId: expense.id, docs: r.data || [] })
    } catch {
      setDocsModal({ open: true, expenseId: expense.id, docs: [] })
    }
  }

  // ── File picker ───────────────────────────────────────────────────────────

  const handleFileSelect = (e: React.ChangeEvent<HTMLInputElement>) => {
    const files = Array.from(e.target.files || [])
    const pdfs = files.filter(f => f.type === 'application/pdf')
    const rejected = files.length - pdfs.length
    if (rejected > 0) message.warning(`${rejected} file(s) skipped — only PDFs allowed`)
    setPendingFiles(prev => [...prev, ...pdfs])
    if (fileInputRef.current) fileInputRef.current.value = ''
  }

  // ── Table columns ─────────────────────────────────────────────────────────

  const columns = [
    {
      title: 'Vehicle',
      key: 'vehicle',
      render: (_: any, r: any) => (
        <div>
          <Text strong style={{ fontSize: 13 }}>{r.vehicle?.name || '—'}</Text>
          <br />
          <Text type="secondary" style={{ fontSize: 11 }}>{r.vehicle?.registration_number || ''}</Text>
        </div>
      ),
    },
    {
      title: 'Expense Type',
      dataIndex: 'expense_type',
      key: 'expense_type',
      render: (t: string) => t ? <Tag color="purple">{t}</Tag> : <Tag>—</Tag>,
    },
    {
      title: 'Amount',
      key: 'amount',
      render: (_: any, r: any) => (
        <Text strong style={{ color: '#667eea' }}>
          {r.currency === 'INR' ? '₹' : r.currency === 'GBP' ? '£' : r.currency === 'EUR' ? '€' : '$'}
          {Number(r.amount).toFixed(2)}
        </Text>
      ),
    },
    {
      title: 'Date',
      dataIndex: 'expense_date',
      key: 'date',
      render: (d: string) => dayjs(d).format('DD MMM YYYY'),
    },
    {
      title: 'Driver',
      key: 'driver',
      render: (_: any, r: any) =>
        r.driver ? `${r.driver.first_name} ${r.driver.last_name}`.trim() : '—',
    },
    {
      title: 'Invoice No.',
      dataIndex: 'invoice_number',
      key: 'invoice_number',
      render: (v: string) => v || '—',
    },
    {
      title: 'Location',
      dataIndex: 'location',
      key: 'location',
      render: (l: string) => l || '—',
    },
    {
      title: 'Recipient',
      key: 'recipient',
      render: (_: any, r: any) => r.recipient_type ? <Tag>{r.recipient_type}</Tag> : '—',
    },
    {
      title: 'Docs',
      key: 'docs',
      render: (_: any, r: any) => (
        <Tooltip title="View Documents">
          <Button
            size="small"
            icon={<EyeOutlined />}
            onClick={() => openDocsModal(r)}
            style={{ borderColor: '#667eea', color: '#667eea' }}
          >
            View
          </Button>
        </Tooltip>
      ),
    },
    {
      title: 'Actions',
      key: 'actions',
      render: (_: any, r: any) => (
        <Space>
          <Button size="small" icon={<EditOutlined />} onClick={() => handleEdit(r)} />
          <Popconfirm title="Delete this expense?" onConfirm={() => deleteMutation.mutate(r.id)}>
            <Button size="small" danger icon={<DeleteOutlined />} />
          </Popconfirm>
        </Space>
      ),
    },
  ]

  // ── Pie chart data ────────────────────────────────────────────────────────

  const typeTotals: Record<string, number> = {}
  expenses.forEach((e: any) => {
    const k = e.expense_type || 'Others'
    typeTotals[k] = (typeTotals[k] || 0) + e.amount
  })
  const pieData = Object.entries(typeTotals).map(([name, value]) => ({ name, value }))
  const totalExpenses = expenses.reduce((a: number, e: any) => a + e.amount, 0)

  const vehicleOptions = (vehiclesRes?.data?.data || []).map((v: any) => ({
    value: v.id,
    label: `${v.name}${v.registration_number ? ' — ' + v.registration_number : ''}`,
  }))

  // ── Render ────────────────────────────────────────────────────────────────

  return (
    <div>
      {/* Header */}
      <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: 24 }}>
        <div>
          <Title level={3} style={{ margin: 0 }}>My Expenses</Title>
          <Text type="secondary">Track and manage fleet expenses</Text>
        </div>
        <Button
          type="primary"
          icon={<PlusOutlined />}
          onClick={openAddModal}
          style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
        >
          Add Expense
        </Button>
      </div>

      {/* Stats row */}
      <Row gutter={[16, 16]} style={{ marginBottom: 24 }}>
        <Col xs={24} sm={8}>
          <Card style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)', textAlign: 'center' }}>
            <Statistic
              title="Total Expenses (this page)"
              value={`${currencySymbol}${totalExpenses.toFixed(2)}`}
              prefix={<DollarOutlined />}
            />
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
                  <RechartTooltip formatter={(v: any) => [`${currencySymbol}${Number(v).toFixed(2)}`, '']} />
                  <Legend iconSize={10} />
                </PieChart>
              </ResponsiveContainer>
            </Card>
          )}
        </Col>
      </Row>

      {/* Table */}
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

      {/* ── Add / Edit Modal ────────────────────────────────────────────── */}
      <Modal
        title={editingId ? 'Edit Expense' : 'Add Expense'}
        open={modalOpen}
        onCancel={() => { setModalOpen(false); form.resetFields(); setPendingFiles([]); setExistingDocs([]); setVehicleInfo(null); setEditingId(null) }}
        footer={null}
        width={700}
        forceRender
        styles={{ body: { maxHeight: '75vh', overflowY: 'auto' } }}
      >
        <Form form={form} layout="vertical" onFinish={handleSave}>

          {/* ── Section 1: Vehicle Details ───────────────────────────── */}
          <Divider orientation="left" style={{ color: '#667eea', borderColor: '#667eea' }}>
            Vehicle Details
          </Divider>
          <Row gutter={16}>
            <Col span={24}>
              <Form.Item name="vehicle_id" label="Select Vehicle">
                <Select
                  allowClear
                  showSearch
                  placeholder="Choose a vehicle…"
                  options={vehicleOptions}
                  filterOption={(input, opt) =>
                    String(opt?.label ?? '').toLowerCase().includes(input.toLowerCase())
                  }
                  onChange={handleVehicleChange}
                />
              </Form.Item>
            </Col>
          </Row>
          {vehicleInfoLoading && <Spin size="small" style={{ marginBottom: 12 }} />}
          {vehicleInfo?.registration_number && (
            <Row gutter={16} style={{ marginBottom: 12 }}>
              <Col span={24}>
                <div style={{ background: '#f5f5f5', borderRadius: 8, padding: '8px 12px' }}>
                  <Text type="secondary" style={{ fontSize: 11 }}>Registration Number</Text>
                  <br />
                  <Text strong>{vehicleInfo.registration_number}</Text>
                </div>
              </Col>
            </Row>
          )}

          <Row gutter={16}>
            <Col span={24}>
              <Form.Item name="driver_id" label="Driver">
                <Select
                  allowClear
                  showSearch
                  placeholder="Select driver (auto-filled from vehicle)"
                  options={(driversRes?.data?.data || []).map((d: any) => ({
                    value: d.id,
                    label: `${d.first_name} ${d.last_name}`.trim(),
                  }))}
                  filterOption={(input, opt) =>
                    String(opt?.label ?? '').toLowerCase().includes(input.toLowerCase())
                  }
                />
              </Form.Item>
            </Col>
          </Row>

          {/* ── Section 2: Expense Details ───────────────────────────── */}
          <Divider orientation="left" style={{ color: '#667eea', borderColor: '#667eea' }}>
            Expense Details
          </Divider>
          <Row gutter={16}>
            <Col span={12}>
              <Form.Item name="expense_type" label="Expense Type" rules={[{ required: true, message: 'Select expense type' }]}>
                <Select
                  placeholder="Select type"
                  options={EXPENSE_TYPES.map(t => ({ value: t, label: t }))}
                />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="expense_date" label="Expense Date" rules={[{ required: true, message: 'Select date' }]}>
                <DatePicker style={{ width: '100%' }} inputReadOnly disabledDate={d => d.isAfter(dayjs())} />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item
                name="amount"
                label={`Amount (${currencyCode})`}
                rules={[{ required: true, message: 'Enter amount' }]}
              >
                <InputNumber
                  min={0}
                  style={{ width: '100%' }}
                  prefix={<Text type="secondary">{currencySymbol}</Text>}
                  precision={2}
                />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="location" label="Expense Location">
                <Input placeholder="e.g. Mumbai Highway, Toll Gate 4" />
              </Form.Item>
            </Col>
            <Col span={24}>
              <Form.Item name="notes" label="Notes">
                <Input.TextArea rows={2} placeholder="Additional details…" />
              </Form.Item>
            </Col>
          </Row>

          {/* ── Section 3: Recipient Details ─────────────────────────── */}
          <Divider orientation="left" style={{ color: '#667eea', borderColor: '#667eea' }}>
            Recipient Details
          </Divider>
          <Row gutter={16}>
            <Col span={12}>
              <Form.Item name="recipient_type" label="Recipient Type">
                <Select
                  allowClear
                  placeholder="Select recipient"
                  options={RECIPIENT_TYPES.map(t => ({ value: t, label: t }))}
                />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="invoice_number" label="Invoice Number">
                <Input placeholder="e.g. INV-2026-00123" />
              </Form.Item>
            </Col>
          </Row>

          {/* ── Section 4: Document Upload ───────────────────────────── */}
          <Divider orientation="left" style={{ color: '#667eea', borderColor: '#667eea' }}>
            Documents (PDF only)
          </Divider>

          {/* Already saved documents (edit mode) */}
          {existingDocs.length > 0 && (
            <div style={{ marginBottom: 12 }}>
              <Text type="secondary" style={{ fontSize: 12 }}>Saved documents:</Text>
              <List
                size="small"
                dataSource={existingDocs}
                renderItem={(doc: any) => (
                  <List.Item
                    actions={[
                      <Button key="view" type="link" size="small" icon={<EyeOutlined />}
                        onClick={() => handleViewDoc(doc.id, doc.file_name)}>View</Button>,
                      <Button key="dl" type="link" size="small" icon={<DownloadOutlined />}
                        onClick={() => handleDownloadDoc(doc.id, doc.file_name)}>Download</Button>,
                      <Popconfirm
                        key="del"
                        title="Remove this document?"
                        onConfirm={() => deleteDocMutation.mutate(doc.id)}
                      >
                        <Button type="link" danger size="small">Remove</Button>
                      </Popconfirm>,
                    ]}
                  >
                    <Space>
                      <FilePdfOutlined style={{ color: '#ff4d4f' }} />
                      <Text style={{ fontSize: 12 }}>{doc.file_name}</Text>
                      <Text type="secondary" style={{ fontSize: 11 }}>
                        ({(doc.file_size / 1024).toFixed(1)} KB)
                      </Text>
                    </Space>
                  </List.Item>
                )}
              />
            </div>
          )}

          {/* Pending files (queued for upload on save) */}
          {pendingFiles.length > 0 && (
            <div style={{ marginBottom: 12 }}>
              <Text type="secondary" style={{ fontSize: 12 }}>Files to upload on save:</Text>
              <List
                size="small"
                dataSource={pendingFiles}
                renderItem={(f, idx) => (
                  <List.Item
                    actions={[
                      <Button
                        key="rm"
                        type="link"
                        danger
                        size="small"
                        onClick={() => setPendingFiles(p => p.filter((_, i) => i !== idx))}
                      >
                        Remove
                      </Button>,
                    ]}
                  >
                    <Space>
                      <FilePdfOutlined style={{ color: '#faad14' }} />
                      <Text style={{ fontSize: 12 }}>{f.name}</Text>
                      <Text type="secondary" style={{ fontSize: 11 }}>
                        ({(f.size / 1024).toFixed(1)} KB)
                      </Text>
                    </Space>
                  </List.Item>
                )}
              />
            </div>
          )}

          <input
            ref={fileInputRef}
            type="file"
            accept="application/pdf"
            multiple
            style={{ display: 'none' }}
            onChange={handleFileSelect}
          />
          <Button
            icon={<UploadOutlined />}
            onClick={() => fileInputRef.current?.click()}
            style={{ marginBottom: 16 }}
          >
            Attach PDF(s)
          </Button>

          {/* Footer buttons */}
          <div style={{ display: 'flex', justifyContent: 'flex-end', gap: 8, marginTop: 8 }}>
            <Button onClick={() => { setModalOpen(false); form.resetFields(); setPendingFiles([]); setExistingDocs([]) }}>
              Cancel
            </Button>
            <Button
              type="primary"
              htmlType="submit"
              loading={saving}
              style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
            >
              Save Expense
            </Button>
          </div>
        </Form>
      </Modal>

      {/* ── View Documents Modal ─────────────────────────────────────────── */}
      <Modal
        title={
          <Space>
            <FileTextOutlined style={{ color: '#667eea' }} />
            <span>Expense Documents</span>
          </Space>
        }
        open={docsModal.open}
        onCancel={() => setDocsModal({ open: false, expenseId: null, docs: [] })}
        footer={<Button onClick={() => setDocsModal({ open: false, expenseId: null, docs: [] })}>Close</Button>}
        width={520}
      >
        {docsModal.docs.length === 0 ? (
          <div style={{ textAlign: 'center', padding: '32px 0', color: '#aaa' }}>
            <FileTextOutlined style={{ fontSize: 40 }} />
            <p style={{ marginTop: 12 }}>No documents attached to this expense.</p>
          </div>
        ) : (
          <List
            dataSource={docsModal.docs}
            renderItem={(doc: any) => (
              <List.Item
                actions={[
                  <Button key="view" size="small" icon={<EyeOutlined />}
                    onClick={() => handleViewDoc(doc.id, doc.file_name)}>View</Button>,
                  <Button key="dl" size="small" icon={<DownloadOutlined />}
                    onClick={() => handleDownloadDoc(doc.id, doc.file_name)}>Download</Button>,
                  <Popconfirm
                    key="del"
                    title="Delete this document?"
                    onConfirm={() => deleteDocMutation.mutate(doc.id)}
                  >
                    <Button size="small" danger icon={<DeleteOutlined />} />
                  </Popconfirm>,
                ]}
              >
                <List.Item.Meta
                  avatar={<FilePdfOutlined style={{ fontSize: 24, color: '#ff4d4f' }} />}
                  title={doc.file_name}
                  description={
                    <Space split="·">
                      <Text type="secondary" style={{ fontSize: 11 }}>
                        {(doc.file_size / 1024).toFixed(1)} KB
                      </Text>
                      <Text type="secondary" style={{ fontSize: 11 }}>
                        {dayjs(doc.uploaded_at).format('DD MMM YYYY, HH:mm')}
                      </Text>
                    </Space>
                  }
                />
              </List.Item>
            )}
          />
        )}
      </Modal>

      {/* ── PDF Preview Modal ──────────────────────────────────────────── */}
      <Modal
        open={pdfPreview.open}
        onCancel={closePdfPreview}
        title={pdfPreview.name}
        width="85%"
        style={{ top: 20 }}
        footer={[
          <Button key="dl" icon={<DownloadOutlined />}
            onClick={() => pdfPreview.docId && handleDownloadDoc(pdfPreview.docId, pdfPreview.name)}>
            Download
          </Button>,
          <Button key="close" onClick={closePdfPreview}>Close</Button>,
        ]}
        destroyOnClose
      >
        {pdfPreview.docId && (
          <iframe
            src={docUrl(pdfPreview.docId)}
            title={pdfPreview.name}
            style={{ width: '100%', height: '80vh', border: 'none', display: 'block' }}
          />
        )}
      </Modal>
    </div>
  )
}
