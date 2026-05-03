import {
  Card, Table, Typography, Button, Tag, Space, Tabs, Modal, Form,
  Input, Select, Row, Col, Descriptions, Tooltip, Badge, message, Alert
} from 'antd'
import {
  CheckCircleOutlined, CloseCircleOutlined, ClockCircleOutlined,
  ThunderboltOutlined, UserOutlined, EyeOutlined, ReloadOutlined
} from '@ant-design/icons'
import { useQuery, useMutation, useQueryClient, keepPreviousData } from '@tanstack/react-query'
import { subscriptionAdminAPI } from '../../api/endpoints'
import { adminAPI } from '../../api/endpoints'
import { dayjs, formatTime } from '../../utils/time'
import { useUserTimezone } from '../../store/authStore'
import { useState } from 'react'

const { Title, Text } = Typography
const { Option } = Select
const { TextArea } = Input

const statusBadge: Record<string, React.ReactNode> = {
  pending:   <Badge status="warning" text="Pending" />,
  confirmed: <Badge status="success" text="Confirmed" />,
  rejected:  <Badge status="error"   text="Rejected" />,
}

const subStatusColor: Record<string, string> = {
  active:           'green',
  cancelled:        'default',
  expired:          'red',
  trial:            'blue',
  pending_payment:  'orange',
}

export default function SubscriptionManagementPage() {
  const userTz = useUserTimezone()
  const qc = useQueryClient()
  const [confirmModal, setConfirmModal]   = useState<any>(null)
  const [rejectModal, setRejectModal]     = useState<any>(null)
  const [detailModal, setDetailModal]     = useState<any>(null)
  const [assignModal, setAssignModal]     = useState(false)
  const [rejectReason, setRejectReason]   = useState('')
  const [confirmNotes, setConfirmNotes]   = useState('')
  const [assignForm]                      = Form.useForm()

  // Queries
  const { data: pendingRes, isLoading: loadingPending, isFetching: fetchingPending, error: pendingErr } = useQuery({
    queryKey: ['admin-payments', 'pending'],
    queryFn:  () => subscriptionAdminAPI.listPayments('pending'),
    refetchInterval: 30000,
    staleTime: 10000,
    placeholderData: keepPreviousData,
  })
  const { data: confirmedRes, isLoading: loadingConfirmed, isFetching: fetchingConfirmed, error: confirmedErr } = useQuery({
    queryKey: ['admin-payments', 'confirmed'],
    queryFn:  () => subscriptionAdminAPI.listPayments('confirmed'),
    staleTime: 10000,
    placeholderData: keepPreviousData,
  })
  const { data: allPaymentsRes, isLoading: loadingAll, isFetching: fetchingAll, error: allErr } = useQuery({
    queryKey: ['admin-payments', 'all'],
    queryFn:  () => subscriptionAdminAPI.listPayments(),
    staleTime: 10000,
    placeholderData: keepPreviousData,
  })
  const { data: subsRes, isLoading: loadingSubs, isFetching: fetchingSubs, error: subsErr } = useQuery({
    queryKey: ['admin-subscriptions'],
    queryFn:  () => subscriptionAdminAPI.listSubscriptions(),
    staleTime: 10000,
    placeholderData: keepPreviousData,
  })
  const { data: plansRes } = useQuery({
    queryKey: ['subscription-plans'],
    queryFn:  () => import('../../api/endpoints').then(m => m.subscriptionsAPI.listPlans()),
  })
  const { data: usersRes } = useQuery({
    queryKey: ['admin-users'],
    queryFn:  () => adminAPI.listUsers({ page: 1, page_size: 100 }),
  })

  const plans = plansRes?.data || []
  const users = usersRes?.data?.data || usersRes?.data || []

  // Mutations
  const confirmMutation = useMutation({
    mutationFn: ({ id, notes }: { id: number; notes: string }) =>
      subscriptionAdminAPI.confirmPayment(id, notes),
    onSuccess: () => {
      message.success('Payment confirmed — subscription activated!')
      qc.invalidateQueries({ queryKey: ['admin-payments'] })
      qc.invalidateQueries({ queryKey: ['admin-subscriptions'] })
      qc.invalidateQueries({ queryKey: ['current-subscription'] })
      setConfirmModal(null)
      setConfirmNotes('')
    },
    onError: (err: any) => message.error(err?.response?.data?.error || 'Failed to confirm'),
  })

  const rejectMutation = useMutation({
    mutationFn: ({ id, reason }: { id: number; reason: string }) =>
      subscriptionAdminAPI.rejectPayment(id, reason),
    onSuccess: () => {
      message.success('Payment rejected')
      qc.invalidateQueries({ queryKey: ['admin-payments'] })
      setRejectModal(null)
      setRejectReason('')
    },
    onError: (err: any) => message.error(err?.response?.data?.error || 'Failed to reject'),
  })

  const assignMutation = useMutation({
    mutationFn: (data: any) => subscriptionAdminAPI.directAssign(data),
    onSuccess: () => {
      message.success('Subscription assigned directly (test mode)')
      qc.invalidateQueries({ queryKey: ['admin-subscriptions'] })
      setAssignModal(false)
      assignForm.resetFields()
    },
    onError: (err: any) => message.error(err?.response?.data?.error || 'Failed to assign'),
  })

  // ── Payment columns ────────────────────────────────────────────────────────
  const paymentColumns = [
    {
      title: 'User',
      key: 'user',
      render: (_: any, r: any) => (
        <div>
          <Text strong>{r.user?.first_name} {r.user?.last_name}</Text>
          <br />
          <Text type="secondary" style={{ fontSize: 11 }}>{r.user?.email}</Text>
        </div>
      ),
    },
    {
      title: 'Plan',
      key: 'plan',
      render: (_: any, r: any) => <Tag color="purple">{r.plan?.name}</Tag>,
    },
    {
      title: 'Amount',
      key: 'amount',
      render: (_: any, r: any) => (
        <div>
          <Text strong>${r.amount}</Text>
          <br />
          <Text type="secondary" style={{ fontSize: 11 }}>{r.billing_cycle} · {r.currency}</Text>
        </div>
      ),
    },
    {
      title: 'Transaction ID',
      dataIndex: 'transaction_id',
      key: 'txn',
      render: (v: string) => <Text code style={{ fontSize: 11 }}>{v || '—'}</Text>,
    },
    {
      title: 'Method',
      dataIndex: 'payment_method',
      key: 'method',
      render: (v: string) => <Tag>{v?.replace(/_/g, ' ')}</Tag>,
    },
    {
      title: 'Payment Date',
      dataIndex: 'payment_date',
      key: 'date',
      render: (v: string) => v ? formatTime(v, 'DD MMM YYYY', userTz) : '—',
    },
    {
      title: 'Submitted',
      dataIndex: 'created_at',
      key: 'submitted',
      render: (v: string) => (
        <Tooltip title={formatTime(v, 'DD MMM YYYY HH:mm', userTz)}>
          {formatTime(v, 'DD MMM YYYY HH:mm', userTz)}
        </Tooltip>
      ),
    },
    {
      title: 'Status',
      dataIndex: 'status',
      key: 'status',
      render: (v: string) => statusBadge[v] || <Badge status="default" text={v} />,
    },
    {
      title: 'Actions',
      key: 'actions',
      render: (_: any, r: any) => (
        <Space size={4}>
          <Tooltip title="View details">
            <Button size="small" icon={<EyeOutlined />} onClick={() => setDetailModal(r)} />
          </Tooltip>
          {r.status === 'pending' && (
            <>
              <Tooltip title="Confirm payment & activate subscription">
                <Button
                  size="small" type="primary" icon={<CheckCircleOutlined />}
                  style={{ background: '#52c41a', borderColor: '#52c41a' }}
                  onClick={() => { setConfirmModal(r); setConfirmNotes('') }}
                >
                  Confirm
                </Button>
              </Tooltip>
              <Tooltip title="Reject payment">
                <Button
                  size="small" danger icon={<CloseCircleOutlined />}
                  onClick={() => { setRejectModal(r); setRejectReason('') }}
                >
                  Reject
                </Button>
              </Tooltip>
            </>
          )}
        </Space>
      ),
    },
  ]

  // ── Subscription columns ───────────────────────────────────────────────────
  const subColumns = [
    {
      title: 'User',
      key: 'user',
      render: (_: any, r: any) => (
        <div>
          <Text strong>{r.user?.first_name} {r.user?.last_name}</Text>
          <br />
          <Text type="secondary" style={{ fontSize: 11 }}>{r.user?.email}</Text>
        </div>
      ),
    },
    {
      title: 'Plan',
      key: 'plan',
      render: (_: any, r: any) => (
        <Space direction="vertical" size={2}>
          <Tag color="purple">{r.plan?.name}</Tag>
          {r.is_test_mode && <Tag color="orange" style={{ fontSize: 10 }}>Test Mode</Tag>}
        </Space>
      ),
    },
    {
      title: 'Status',
      dataIndex: 'status',
      key: 'status',
      render: (v: string) => <Tag color={subStatusColor[v] || 'default'}>{v?.toUpperCase()}</Tag>,
    },
    {
      title: 'License Key',
      dataIndex: 'license_key',
      key: 'license',
      render: (v: string) => <Text code style={{ fontSize: 10 }}>{v || '—'}</Text>,
    },
    {
      title: 'Start Date',
      dataIndex: 'start_date',
      key: 'start',
      render: (v: string) => formatTime(v, 'DD MMM YYYY', userTz),
    },
    {
      title: 'License Expires',
      key: 'expires',
      render: (_: any, r: any) => {
        const d = r.license_expires_at || r.end_date
        if (!d) return '—'
        const isNear = dayjs.utc(d).diff(dayjs.utc(), 'days') <= 30
        return <Text type={isNear ? 'danger' : undefined}>{formatTime(d, 'DD MMM YYYY', userTz)}</Text>
      },
    },
    {
      title: 'Billing Cycle',
      dataIndex: 'billing_cycle',
      key: 'cycle',
      render: (v: string) => <Tag>{v}</Tag>,
    },
    {
      title: 'Amount Paid',
      dataIndex: 'amount_paid',
      key: 'amount',
      render: (v: number) => v > 0 ? `$${v}` : '—',
    },
    {
      title: 'Assigned By',
      key: 'assigned',
      render: (_: any, r: any) =>
        r.assigned_by_user
          ? <Text type="secondary" style={{ fontSize: 11 }}>{r.assigned_by_user.first_name} (admin)</Text>
          : '—',
    },
  ]

  const pendingPayments   = pendingRes?.data   ?? pendingRes   ?? []
  const confirmedPayments = confirmedRes?.data ?? confirmedRes ?? []
  const allPayments       = allPaymentsRes?.data ?? allPaymentsRes ?? []
  const subscriptions     = subsRes?.data ?? subsRes ?? []

  return (
    <div>
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 24 }}>
        <div>
          <Title level={3} style={{ margin: 0 }}>Subscription Management</Title>
          <Text type="secondary">Review payment requests and manage user subscriptions</Text>
        </div>
        <Space>
          <Button
            icon={<ReloadOutlined spin={fetchingPending || fetchingConfirmed || fetchingAll || fetchingSubs} />}
            onClick={() => {
              qc.invalidateQueries({ queryKey: ['admin-payments'] })
              qc.invalidateQueries({ queryKey: ['admin-subscriptions'] })
            }}
          >
            Refresh
          </Button>
          <Button
            type="primary"
            icon={<ThunderboltOutlined />}
            onClick={() => { setAssignModal(true); assignForm.resetFields() }}
            style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
          >
            Direct Assign (Testing)
          </Button>
        </Space>
      </div>

      {(pendingErr || confirmedErr || allErr || subsErr) && (
        <Alert
          type="error"
          style={{ marginBottom: 16 }}
          message="API Error"
          description={(pendingErr || confirmedErr || allErr || subsErr as any)?.response?.data?.error || 'Failed to load subscription data. Check backend logs.'}
          showIcon
        />
      )}

      <Tabs
        defaultActiveKey="pending"
        items={[
          {
            key: 'pending',
            label: (
              <Space>
                <ClockCircleOutlined />
                Pending Payments
                {pendingPayments.length > 0 && (
                  <Tag color="orange" style={{ marginLeft: 4 }}>{pendingPayments.length}</Tag>
                )}
              </Space>
            ),
            children: (
              <Card style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}>
                <Table
                  dataSource={pendingPayments}
                  columns={paymentColumns}
                  rowKey="id"
                  loading={loadingPending}
                  pagination={{ pageSize: 10 }}
                  scroll={{ x: true }}
                />
              </Card>
            ),
          },
          {
            key: 'confirmed',
            label: (
              <Space>
                <CheckCircleOutlined style={{ color: '#52c41a' }} />
                Confirmed
                {confirmedPayments.length > 0 && (
                  <Tag color="green" style={{ marginLeft: 4 }}>{confirmedPayments.length}</Tag>
                )}
              </Space>
            ),
            children: (
              <Card style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}>
                <Table
                  dataSource={confirmedPayments}
                  columns={paymentColumns}
                  rowKey="id"
                  loading={loadingConfirmed}
                  pagination={{ pageSize: 15 }}
                  scroll={{ x: true }}
                />
              </Card>
            ),
          },
          {
            key: 'all-payments',
            label: (
              <Space>
                <UserOutlined />
                All Payments
              </Space>
            ),
            children: (
              <Card style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}>
                <Table
                  dataSource={allPayments}
                  columns={paymentColumns}
                  rowKey="id"
                  loading={loadingAll}
                  pagination={{ pageSize: 15 }}
                  scroll={{ x: true }}
                />
              </Card>
            ),
          },
          {
            key: 'subscriptions',
            label: (
              <Space>
                <CheckCircleOutlined />
                All Subscriptions
              </Space>
            ),
            children: (
              <Card style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}>
                <Table
                  dataSource={subscriptions}
                  columns={subColumns}
                  rowKey="id"
                  loading={loadingSubs}
                  pagination={{ pageSize: 15 }}
                  scroll={{ x: true }}
                />
              </Card>
            ),
          },
        ]}
      />

      {/* ── Confirm modal ──────────────────────────────────────────────────── */}
      <Modal
        open={!!confirmModal}
        title={<Space><CheckCircleOutlined style={{ color: '#52c41a' }} />Confirm Payment</Space>}
        onCancel={() => { setConfirmModal(null); setConfirmNotes('') }}
        onOk={() => confirmMutation.mutate({ id: confirmModal.id, notes: confirmNotes })}
        okText="Confirm & Activate"
        okButtonProps={{ loading: confirmMutation.isPending, style: { background: '#52c41a', borderColor: '#52c41a' } }}
      >
        {confirmModal && (
          <>
            <Descriptions column={1} size="small" bordered style={{ marginBottom: 16 }}>
              <Descriptions.Item label="User">
                {confirmModal.user?.first_name} {confirmModal.user?.last_name} ({confirmModal.user?.email})
              </Descriptions.Item>
              <Descriptions.Item label="Plan">{confirmModal.plan?.name}</Descriptions.Item>
              <Descriptions.Item label="Amount">${confirmModal.amount} {confirmModal.currency}</Descriptions.Item>
              <Descriptions.Item label="Billing">{confirmModal.billing_cycle}</Descriptions.Item>
              <Descriptions.Item label="Transaction ID">
                <Text code>{confirmModal.transaction_id}</Text>
              </Descriptions.Item>
              <Descriptions.Item label="Payment Method">{confirmModal.payment_method}</Descriptions.Item>
              {confirmModal.payment_date && (
                <Descriptions.Item label="Payment Date">
                  {formatTime(confirmModal.payment_date, 'DD MMM YYYY', userTz)}
                </Descriptions.Item>
              )}
              {confirmModal.notes && (
                <Descriptions.Item label="User Notes">{confirmModal.notes}</Descriptions.Item>
              )}
            </Descriptions>
            <div>
              <Text strong>Admin Notes (optional)</Text>
              <TextArea
                rows={2}
                placeholder="Internal notes about this payment confirmation"
                value={confirmNotes}
                onChange={e => setConfirmNotes(e.target.value)}
                style={{ marginTop: 8 }}
              />
            </div>
          </>
        )}
      </Modal>

      {/* ── Reject modal ───────────────────────────────────────────────────── */}
      <Modal
        open={!!rejectModal}
        title={<Space><CloseCircleOutlined style={{ color: '#ff4d4f' }} />Reject Payment</Space>}
        onCancel={() => { setRejectModal(null); setRejectReason('') }}
        onOk={() => {
          if (!rejectReason.trim()) { message.error('Please enter a rejection reason'); return }
          rejectMutation.mutate({ id: rejectModal.id, reason: rejectReason })
        }}
        okText="Reject"
        okButtonProps={{ loading: rejectMutation.isPending, danger: true }}
      >
        {rejectModal && (
          <>
            <Text>
              Rejecting payment from <Text strong>{rejectModal.user?.email}</Text> for{' '}
              <Text strong>{rejectModal.plan?.name}</Text> plan (${rejectModal.amount}).
            </Text>
            <div style={{ marginTop: 16 }}>
              <Text strong>Rejection Reason <Text type="danger">*</Text></Text>
              <TextArea
                rows={3}
                placeholder="e.g. Transaction ID not found, incorrect amount transferred..."
                value={rejectReason}
                onChange={e => setRejectReason(e.target.value)}
                style={{ marginTop: 8 }}
              />
            </div>
          </>
        )}
      </Modal>

      {/* ── Payment detail modal ───────────────────────────────────────────── */}
      <Modal
        open={!!detailModal}
        title="Payment Request Details"
        onCancel={() => setDetailModal(null)}
        footer={<Button onClick={() => setDetailModal(null)}>Close</Button>}
        width={560}
      >
        {detailModal && (
          <Descriptions column={1} size="small" bordered>
            <Descriptions.Item label="Payment ID">#{detailModal.id}</Descriptions.Item>
            <Descriptions.Item label="User">
              {detailModal.user?.first_name} {detailModal.user?.last_name}
              <br />
              <Text type="secondary">{detailModal.user?.email}</Text>
            </Descriptions.Item>
            <Descriptions.Item label="Plan">{detailModal.plan?.name}</Descriptions.Item>
            <Descriptions.Item label="Amount">${detailModal.amount} {detailModal.currency}</Descriptions.Item>
            <Descriptions.Item label="Billing Cycle">{detailModal.billing_cycle}</Descriptions.Item>
            <Descriptions.Item label="Payment Method">{detailModal.payment_method}</Descriptions.Item>
            <Descriptions.Item label="Transaction ID">
              <Text code>{detailModal.transaction_id || '—'}</Text>
            </Descriptions.Item>
            <Descriptions.Item label="Reference Number">
              <Text code>{detailModal.reference_number || '—'}</Text>
            </Descriptions.Item>
            <Descriptions.Item label="Payment Date">
              {detailModal.payment_date ? formatTime(detailModal.payment_date, 'DD MMM YYYY', userTz) : '—'}
            </Descriptions.Item>
            <Descriptions.Item label="Receipt">
              {detailModal.receipt_url
                ? <a href={detailModal.receipt_url} target="_blank" rel="noreferrer">View Receipt</a>
                : '—'}
            </Descriptions.Item>
            <Descriptions.Item label="User Notes">{detailModal.notes || '—'}</Descriptions.Item>
            <Descriptions.Item label="Status">
              {statusBadge[detailModal.status]}
            </Descriptions.Item>
            {detailModal.confirmed_at && (
              <Descriptions.Item label="Reviewed At">
                {formatTime(detailModal.confirmed_at, 'DD MMM YYYY HH:mm', userTz)}
              </Descriptions.Item>
            )}
            {detailModal.rejection_reason && (
              <Descriptions.Item label="Rejection Reason">
                <Text type="danger">{detailModal.rejection_reason}</Text>
              </Descriptions.Item>
            )}
            <Descriptions.Item label="Submitted">
              {formatTime(detailModal.created_at, 'DD MMM YYYY HH:mm', userTz)}
            </Descriptions.Item>
          </Descriptions>
        )}
      </Modal>

      {/* ── Direct assign modal (testing / bypass) ────────────────────────── */}
      <Modal
        open={assignModal}
        title={
          <Space>
            <ThunderboltOutlined style={{ color: '#fa8c16' }} />
            Direct Assign Subscription
            <Tag color="orange">Testing Mode</Tag>
          </Space>
        }
        onCancel={() => { setAssignModal(false); assignForm.resetFields() }}
        footer={null}
        width={480}
      >
        <Text type="secondary" style={{ display: 'block', marginBottom: 16 }}>
          Bypasses payment verification. The subscription is marked as <Text code>is_test_mode = true</Text> in the database.
          Use this for local testing only.
        </Text>
        <Form form={assignForm} layout="vertical"
          onFinish={(v: any) => assignMutation.mutate(v)}
        >
          <Form.Item name="user_id" label="User" rules={[{ required: true }]}>
            <Select showSearch optionFilterProp="label" placeholder="Select user">
              {users.map((u: any) => (
                <Option key={u.id} value={u.id} label={`${u.first_name} ${u.last_name} (${u.email})`}>
                  <Space>
                    <UserOutlined />
                    {u.first_name} {u.last_name}
                    <Text type="secondary" style={{ fontSize: 11 }}>({u.email})</Text>
                  </Space>
                </Option>
              ))}
            </Select>
          </Form.Item>

          <Row gutter={12}>
            <Col span={14}>
              <Form.Item name="plan_id" label="Plan" rules={[{ required: true }]}>
                <Select placeholder="Select plan">
                  {plans.map((p: any) => (
                    <Option key={p.id} value={p.id}>
                      {p.name} — ${p.price_monthly}/mo
                    </Option>
                  ))}
                </Select>
              </Form.Item>
            </Col>
            <Col span={10}>
              <Form.Item name="billing_cycle" label="Billing" initialValue="monthly">
                <Select>
                  <Option value="monthly">Monthly</Option>
                  <Option value="yearly">Yearly</Option>
                </Select>
              </Form.Item>
            </Col>
          </Row>

          <Form.Item name="notes" label="Notes (optional)">
            <TextArea rows={2} placeholder="e.g. Test account for demo purposes" />
          </Form.Item>

          <div style={{ display: 'flex', justifyContent: 'flex-end', gap: 8 }}>
            <Button onClick={() => { setAssignModal(false); assignForm.resetFields() }}>Cancel</Button>
            <Button
              type="primary" htmlType="submit"
              loading={assignMutation.isPending}
              style={{ background: '#fa8c16', borderColor: '#fa8c16' }}
              icon={<ThunderboltOutlined />}
            >
              Assign Directly
            </Button>
          </div>
        </Form>
      </Modal>
    </div>
  )
}
