import {
  Card, Row, Col, Typography, Button, Tag, List, Divider, Space,
  Modal, Form, Input, Select, DatePicker, Table, Alert, Steps, Descriptions
} from 'antd'
import {
  CheckOutlined, ThunderboltOutlined, CrownOutlined, BankOutlined,
  ClockCircleOutlined, CheckCircleOutlined, CloseCircleOutlined, InfoCircleOutlined,
  CopyOutlined, KeyOutlined
} from '@ant-design/icons'
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { subscriptionsAPI } from '../../api/endpoints'
import { message } from 'antd'
import { dayjs, formatTime } from '../../utils/time'
import { useUserTimezone } from '../../store/authStore'
import { useState } from 'react'

const { Title, Text } = Typography
const { Option } = Select

const planGradients: Record<string, string> = {
  Starter:      'linear-gradient(135deg, #74b9ff, #0984e3)',
  Professional: 'linear-gradient(135deg, #667eea, #764ba2)',
  Enterprise:   'linear-gradient(135deg, #fdcb6e, #e17055)',
  Unlimited:    'linear-gradient(135deg, #00b894, #00cec9)',
}

const BANK = {
  company:  import.meta.env.VITE_COMPANY_NAME        || 'FleetIQ Technologies LLC',
  bank:     import.meta.env.VITE_BANK_NAME           || 'Bank Muscat',
  account:  import.meta.env.VITE_BANK_ACCOUNT_NAME   || 'FleetIQ Technologies LLC',
  number:   import.meta.env.VITE_BANK_ACCOUNT_NUMBER || '0123456789',
  iban:     import.meta.env.VITE_BANK_IBAN           || 'OM810123456789012345678',
  swift:    import.meta.env.VITE_BANK_SWIFT          || 'BMUSOMRX',
  branch:   import.meta.env.VITE_BANK_BRANCH         || 'Muscat Main Branch',
  prefix:   import.meta.env.VITE_PAYMENT_REFERENCE_PREFIX || 'FIQ',
}

const statusColor: Record<string, string> = {
  pending:   'orange',
  confirmed: 'green',
  rejected:  'red',
}

const statusIcon: Record<string, React.ReactNode> = {
  pending:   <ClockCircleOutlined />,
  confirmed: <CheckCircleOutlined />,
  rejected:  <CloseCircleOutlined />,
}

function copyToClipboard(text: string) {
  navigator.clipboard.writeText(text)
  message.success('Copied to clipboard')
}

export default function SubscriptionPage() {
  const userTz = useUserTimezone()
  const qc = useQueryClient()
  const [form] = Form.useForm()
  const [selectedPlan, setSelectedPlan] = useState<any>(null)
  const [billingCycle, setBillingCycle] = useState<'monthly' | 'yearly'>('monthly')
  const [modalOpen, setModalOpen] = useState(false)

  const { data: plansRes } = useQuery({
    queryKey: ['subscription-plans'],
    queryFn: subscriptionsAPI.listPlans,
  })
  const { data: currentRes } = useQuery({
    queryKey: ['current-subscription'],
    queryFn: subscriptionsAPI.getCurrent,
    refetchInterval: 20000,     // poll every 20s so UI updates when admin confirms
    retry: false,               // 404 = no subscription, don't retry
  })
  const { data: paymentsRes } = useQuery({
    queryKey: ['my-payments'],
    queryFn: subscriptionsAPI.getMyPayments,
    refetchInterval: 20000,
  })

  const plans    = plansRes?.data || []
  const current  = currentRes?.data
  const payments = paymentsRes?.data || []

  const pendingPayment  = payments.find((p: any) => p.status === 'pending')
  const confirmedPayment = payments.find((p: any) => p.status === 'confirmed')

  // Determine which step the user is currently at (0-indexed)
  const currentStep = current
    ? 3                          // subscription is active
    : pendingPayment
    ? 2                          // submitted, waiting for admin
    : confirmedPayment
    ? 3                          // confirmed, subscription being set up
    : 0                          // no action taken yet

  const requestMutation = useMutation({
    mutationFn: subscriptionsAPI.requestPayment,
    onSuccess: () => {
      message.success('Payment request submitted! An admin will review and activate your subscription.')
      qc.invalidateQueries({ queryKey: ['my-payments'] })
      setModalOpen(false)
      form.resetFields()
    },
    onError: (err: any) => {
      message.error(err?.response?.data?.error || 'Failed to submit payment request')
    },
  })

  const openModal = (plan: any) => {
    setSelectedPlan(plan)
    form.resetFields()
    form.setFieldValue('billing_cycle', billingCycle)
    setModalOpen(true)
  }

  const handleSubmit = (values: any) => {
    requestMutation.mutate({
      plan_id:        selectedPlan.id,
      billing_cycle:  values.billing_cycle,
      transaction_id: values.transaction_id,
      payment_method: values.payment_method,
      payment_date:   values.payment_date ? values.payment_date.format('YYYY-MM-DD') : undefined,
      notes:          values.notes,
      receipt_url:    values.receipt_url,
    })
  }


  const paymentColumns = [
    {
      title: 'Plan',
      key: 'plan',
      render: (_: any, r: any) => <Text strong>{r.plan?.name}</Text>,
    },
    {
      title: 'Amount',
      key: 'amount',
      render: (_: any, r: any) => <Text>${r.amount} {r.currency}</Text>,
    },
    {
      title: 'Billing',
      dataIndex: 'billing_cycle',
      key: 'billing',
      render: (v: string) => <Tag>{v}</Tag>,
    },
    {
      title: 'Transaction ID',
      dataIndex: 'transaction_id',
      key: 'txn',
      render: (v: string) => <Text code>{v || '—'}</Text>,
    },
    {
      title: 'Payment Date',
      dataIndex: 'payment_date',
      key: 'date',
      render: (v: string) => v ? formatTime(v, 'DD MMM YYYY', userTz) : '—',
    },
    {
      title: 'Status',
      dataIndex: 'status',
      key: 'status',
      render: (v: string) => (
        <Tag icon={statusIcon[v]} color={statusColor[v]}>
          {v?.toUpperCase()}
        </Tag>
      ),
    },
    {
      title: 'Submitted',
      dataIndex: 'created_at',
      key: 'created_at',
      render: (v: string) => formatTime(v, 'DD MMM YYYY HH:mm', userTz),
    },
    {
      title: 'Rejection Reason',
      dataIndex: 'rejection_reason',
      key: 'reason',
      render: (v: string) => v ? <Text type="danger">{v}</Text> : '—',
    },
  ]

  return (
    <div>
      <div style={{ marginBottom: 24 }}>
        <Title level={3} style={{ margin: 0 }}>Subscription</Title>
        <Text type="secondary">Manage your fleet management plan</Text>
      </div>

      {/* ── How it works ─────────────────────────────────────── */}
      <Card style={{ borderRadius: 12, marginBottom: 24, background: '#f0f5ff', border: '1px solid #adc6ff' }}>
        <div style={{ display: 'flex', alignItems: 'flex-start', gap: 12 }}>
          <InfoCircleOutlined style={{ color: '#1890ff', fontSize: 18, marginTop: 2 }} />
          <div>
            <Text strong style={{ color: '#1890ff' }}>How subscriptions work</Text>
            <div style={{ marginTop: 4 }}>
              <Steps size="small" current={currentStep} style={{ marginTop: 8 }}
                items={[
                  { title: 'Choose Plan',      description: 'Select a plan and billing cycle' },
                  { title: 'Transfer Payment', description: 'Transfer to our bank account' },
                  { title: 'Submit Reference', description: 'Enter your transaction ID' },
                  { title: 'Admin Activates',  description: 'We verify and activate within 24h' },
                ]}
              />
            </div>
          </div>
        </div>
      </Card>

      {/* ── Pending payment banner ───────────────────────────── */}
      {pendingPayment && (
        <Alert
          type="warning"
          showIcon
          icon={<ClockCircleOutlined />}
          style={{ marginBottom: 24, borderRadius: 10 }}
          message={
            <Text strong>Payment Under Review — {pendingPayment.plan?.name} Plan</Text>
          }
          description={
            <span>
              Your payment request (Transaction ID: <Text code>{pendingPayment.transaction_id}</Text>) for{' '}
              <Text strong>${pendingPayment.amount}</Text> is pending admin confirmation.
              Submitted {formatTime(pendingPayment.created_at, 'DD MMM YYYY HH:mm', userTz)}.
            </span>
          }
        />
      )}

      {/* ── Active subscription card ─────────────────────────── */}
      {current && (
        <Card
          style={{
            borderRadius: 12, border: 'none', marginBottom: 24,
            background: planGradients[current.plan?.name] || planGradients.Professional,
          }}
        >
          <Row gutter={[24, 16]} align="middle">
            <Col xs={24} md={12}>
              <Text style={{ color: 'rgba(255,255,255,0.8)', fontSize: 12 }}>Active Plan</Text>
              <div style={{ fontSize: 26, fontWeight: 700, color: 'white', marginTop: 2 }}>
                {current.plan?.name}
              </div>
              <Tag color="white" style={{ color: '#764ba2', fontWeight: 700, marginTop: 6 }}>
                {current.status?.toUpperCase()}
                {current.is_test_mode && ' · TEST MODE'}
              </Tag>
            </Col>
            <Col xs={24} md={12}>
              <Descriptions column={1} size="small"
                labelStyle={{ color: 'rgba(255,255,255,0.7)', fontSize: 12 }}
                contentStyle={{ color: 'white', fontSize: 12, fontWeight: 600 }}
              >
                <Descriptions.Item label="License Key">
                  <Space>
                    <Text code style={{ background: 'rgba(255,255,255,0.15)', color: 'white', border: 'none' }}>
                      {current.license_key || '—'}
                    </Text>
                    {current.license_key && (
                      <CopyOutlined
                        style={{ cursor: 'pointer', color: 'white' }}
                        onClick={() => copyToClipboard(current.license_key)}
                      />
                    )}
                  </Space>
                </Descriptions.Item>
                <Descriptions.Item label="License Expires">
                  {current.license_expires_at
                    ? formatTime(current.license_expires_at, 'DD MMM YYYY', userTz)
                    : current.end_date ? formatTime(current.end_date, 'DD MMM YYYY', userTz) : 'Unlimited'}
                </Descriptions.Item>
                <Descriptions.Item label="Next Billing">
                  {current.next_billing_at ? formatTime(current.next_billing_at, 'DD MMM YYYY', userTz) : '—'}
                </Descriptions.Item>
                <Descriptions.Item label="Billing Cycle">
                  {current.billing_cycle}
                </Descriptions.Item>
                {current.amount_paid > 0 && (
                  <Descriptions.Item label="Amount Paid">
                    ${current.amount_paid}
                  </Descriptions.Item>
                )}
                {current.renewal_count > 0 && (
                  <Descriptions.Item label="Renewals">
                    {current.renewal_count}
                  </Descriptions.Item>
                )}
              </Descriptions>
            </Col>
          </Row>
        </Card>
      )}

      {/* ── Billing cycle toggle ─────────────────────────────── */}
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 16 }}>
        <Title level={4} style={{ margin: 0 }}>Available Plans</Title>
        <Space>
          <Text type="secondary">Billing:</Text>
          <Select value={billingCycle} onChange={setBillingCycle} style={{ width: 110 }}>
            <Option value="monthly">Monthly</Option>
            <Option value="yearly">Yearly</Option>
          </Select>
          {billingCycle === 'yearly' && (
            <Tag color="green">Save ~17%</Tag>
          )}
        </Space>
      </div>

      {/* ── Plan cards ───────────────────────────────────────── */}
      <Row gutter={[16, 16]}>
        {plans.map((plan: any) => {
          const isCurrentPlan = current?.plan_id === plan.id && current?.status === 'active'
          const hasPending    = pendingPayment?.plan_id === plan.id
          const gradient      = planGradients[plan.name] || planGradients.Professional
          const features      = typeof plan.features === 'string'
            ? JSON.parse(plan.features) : plan.features || []
          const price         = billingCycle === 'yearly' ? plan.price_yearly : plan.price_monthly

          return (
            <Col xs={24} sm={12} lg={6} key={plan.id}>
              <Card
                style={{
                  borderRadius: 16, border: 'none', overflow: 'hidden',
                  boxShadow: isCurrentPlan
                    ? '0 4px 20px rgba(102,126,234,0.4)'
                    : '0 2px 12px rgba(0,0,0,0.08)',
                  transform: isCurrentPlan ? 'scale(1.02)' : 'scale(1)',
                  transition: 'transform 0.2s',
                }}
                styles={{ body: { padding: 0 } }}
              >
                <div style={{ background: gradient, padding: '24px 20px', color: 'white', textAlign: 'center' }}>
                  {plan.name === 'Unlimited' && (
                    <CrownOutlined style={{ fontSize: 24, marginBottom: 8, display: 'block' }} />
                  )}
                  <div style={{ fontSize: 18, fontWeight: 700 }}>{plan.name}</div>
                  <div style={{ fontSize: 30, fontWeight: 800, margin: '8px 0' }}>
                    ${price}
                    <span style={{ fontSize: 14, fontWeight: 400 }}>
                      /{billingCycle === 'yearly' ? 'yr' : 'mo'}
                    </span>
                  </div>
                  <div style={{ fontSize: 11, opacity: 0.8 }}>{plan.description}</div>
                </div>

                <div style={{ padding: 20 }}>
                  <List size="small" dataSource={features}
                    renderItem={(f: string) => (
                      <List.Item style={{ padding: '3px 0', border: 'none' }}>
                        <Space>
                          <CheckOutlined style={{ color: '#52c41a', fontSize: 11 }} />
                          <Text style={{ fontSize: 11, textTransform: 'capitalize' }}>
                            {f.replace(/_/g, ' ')}
                          </Text>
                        </Space>
                      </List.Item>
                    )}
                  />

                  <Divider style={{ margin: '12px 0' }} />

                  <div style={{ textAlign: 'center', fontSize: 11, color: '#666', marginBottom: 14 }}>
                    {plan.max_vehicles > 0 ? plan.max_vehicles : '∞'} Vehicles ·{' '}
                    {plan.max_users > 0 ? plan.max_users : '∞'} Users ·{' '}
                    {plan.max_drivers > 0 ? plan.max_drivers : '∞'} Drivers
                  </div>

                  {isCurrentPlan ? (
                    <Button block disabled icon={<CheckOutlined />}>Current Plan</Button>
                  ) : hasPending ? (
                    <Button block disabled icon={<ClockCircleOutlined />} style={{ color: '#fa8c16', borderColor: '#fa8c16' }}>
                      Payment Pending
                    </Button>
                  ) : (
                    <Button block type="primary"
                      style={{ background: gradient, border: 'none', color: 'white' }}
                      icon={<ThunderboltOutlined />}
                      onClick={() => openModal(plan)}
                    >
                      Get {plan.name}
                    </Button>
                  )}
                </div>
              </Card>
            </Col>
          )
        })}
      </Row>

      {/* ── Payment history ──────────────────────────────────── */}
      {payments.length > 0 && (
        <Card
          title={<Space><BankOutlined /><span>Payment History</span></Space>}
          style={{ marginTop: 32, borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}
        >
          <Table
            dataSource={payments}
            columns={paymentColumns}
            rowKey="id"
            pagination={{ pageSize: 5 }}
            size="small"
            scroll={{ x: true }}
          />
        </Card>
      )}

      {/* ── Payment request modal ────────────────────────────── */}
      <Modal
        open={modalOpen}
        title={
          <Space>
            <BankOutlined />
            <span>Request Subscription — {selectedPlan?.name}</span>
          </Space>
        }
        onCancel={() => { setModalOpen(false); form.resetFields() }}
        footer={null}
        width={640}
      >
        {selectedPlan && (
          <>
            {/* Bank details */}
            <Card
              size="small"
              style={{ background: '#f6ffed', border: '1px solid #b7eb8f', borderRadius: 10, marginBottom: 20 }}
            >
              <div style={{ display: 'flex', alignItems: 'center', gap: 8, marginBottom: 12 }}>
                <BankOutlined style={{ color: '#52c41a', fontSize: 16 }} />
                <Text strong style={{ color: '#389e0d' }}>Transfer payment to:</Text>
              </div>
              <Descriptions column={1} size="small" bordered>
                <Descriptions.Item label="Company">{BANK.company}</Descriptions.Item>
                <Descriptions.Item label="Bank">{BANK.bank}</Descriptions.Item>
                <Descriptions.Item label="Account Name">{BANK.account}</Descriptions.Item>
                <Descriptions.Item label="Account Number">
                  <Space>
                    <Text code>{BANK.number}</Text>
                    <CopyOutlined style={{ cursor: 'pointer', color: '#1890ff' }} onClick={() => copyToClipboard(BANK.number)} />
                  </Space>
                </Descriptions.Item>
                <Descriptions.Item label="IBAN">
                  <Space>
                    <Text code>{BANK.iban}</Text>
                    <CopyOutlined style={{ cursor: 'pointer', color: '#1890ff' }} onClick={() => copyToClipboard(BANK.iban)} />
                  </Space>
                </Descriptions.Item>
                <Descriptions.Item label="SWIFT/BIC">
                  <Space>
                    <Text code>{BANK.swift}</Text>
                    <CopyOutlined style={{ cursor: 'pointer', color: '#1890ff' }} onClick={() => copyToClipboard(BANK.swift)} />
                  </Space>
                </Descriptions.Item>
                <Descriptions.Item label="Branch">{BANK.branch}</Descriptions.Item>
                <Descriptions.Item label="Amount to Transfer">
                  <Text strong style={{ color: '#389e0d', fontSize: 16 }}>
                    ${billingCycle === 'yearly' ? selectedPlan.price_yearly : selectedPlan.price_monthly}{' '}
                    {selectedPlan.currency || 'USD'}
                  </Text>
                  <Text type="secondary" style={{ marginLeft: 8, fontSize: 11 }}>
                    ({billingCycle})
                  </Text>
                </Descriptions.Item>
                <Descriptions.Item label="Payment Reference">
                  <Space>
                    <Text code style={{ color: '#722ed1' }}>
                      {BANK.prefix}-{selectedPlan.name.toUpperCase().slice(0, 3)}-{Date.now().toString().slice(-6)}
                    </Text>
                    <Text type="secondary" style={{ fontSize: 11 }}>(use this in transfer remarks)</Text>
                  </Space>
                </Descriptions.Item>
              </Descriptions>
            </Card>

            <Divider>After transferring, fill in the details below</Divider>

            {/* Payment reference form */}
            <Form form={form} layout="vertical" onFinish={handleSubmit}>
              <Row gutter={16}>
                <Col span={12}>
                  <Form.Item name="billing_cycle" label="Billing Cycle" initialValue={billingCycle}>
                    <Select onChange={(v: any) => setBillingCycle(v)}>
                      <Option value="monthly">Monthly — ${selectedPlan.price_monthly}</Option>
                      <Option value="yearly">Yearly — ${selectedPlan.price_yearly}</Option>
                    </Select>
                  </Form.Item>
                </Col>
                <Col span={12}>
                  <Form.Item name="payment_method" label="Payment Method" initialValue="bank_transfer">
                    <Select>
                      <Option value="bank_transfer">Bank Transfer</Option>
                      <Option value="wire_transfer">Wire Transfer</Option>
                      <Option value="cash">Cash Deposit</Option>
                      <Option value="cheque">Cheque</Option>
                      <Option value="other">Other</Option>
                    </Select>
                  </Form.Item>
                </Col>
              </Row>

              <Form.Item
                name="transaction_id"
                label="Transaction ID / Bank Reference Number"
                rules={[{ required: true, message: 'Please enter your transaction or bank reference number' }]}
              >
                <Input
                  prefix={<KeyOutlined />}
                  placeholder="e.g. TXN2026041901234 or bank ref number"
                />
              </Form.Item>

              <Row gutter={16}>
                <Col span={12}>
                  <Form.Item name="payment_date" label="Payment Date">
                    <DatePicker style={{ width: '100%' }} disabledDate={d => d && d.isAfter(dayjs())} />
                  </Form.Item>
                </Col>
                <Col span={12}>
                  <Form.Item name="receipt_url" label="Receipt URL (optional)">
                    <Input placeholder="Link to uploaded receipt image" />
                  </Form.Item>
                </Col>
              </Row>

              <Form.Item name="notes" label="Notes (optional)">
                <Input.TextArea rows={2} placeholder="Any additional info for the admin" />
              </Form.Item>

              <Alert
                type="info"
                showIcon
                style={{ marginBottom: 16, borderRadius: 8 }}
                message="Your subscription will be activated within 24 hours after payment is verified by our team."
              />

              <div style={{ display: 'flex', justifyContent: 'flex-end', gap: 8 }}>
                <Button onClick={() => { setModalOpen(false); form.resetFields() }}>Cancel</Button>
                <Button
                  type="primary"
                  htmlType="submit"
                  loading={requestMutation.isPending}
                  icon={<CheckOutlined />}
                  style={{ background: planGradients[selectedPlan?.name] || planGradients.Professional, border: 'none' }}
                >
                  Submit Payment Request
                </Button>
              </div>
            </Form>
          </>
        )}
      </Modal>
    </div>
  )
}
