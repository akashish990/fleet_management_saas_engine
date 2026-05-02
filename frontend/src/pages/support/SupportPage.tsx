import { useState } from 'react'
import { Card, Table, Button, Typography, Modal, Form, Input, Select, Tag, Space, Tabs, List, Avatar, Divider } from 'antd'
import { PlusOutlined, CustomerServiceOutlined, SendOutlined, UserOutlined } from '@ant-design/icons'
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { supportAPI } from '../../api/endpoints'
import { useAuthStore } from '../../store/authStore'
import { message } from 'antd'
import dayjs from 'dayjs'
import relativeTime from 'dayjs/plugin/relativeTime'

dayjs.extend(relativeTime)

const { Title, Text } = Typography
const { TextArea } = Input

const statusColors: Record<string, string> = {
  open: 'blue', in_progress: 'processing', waiting: 'warning', resolved: 'success', closed: 'default',
}

const priorityColors: Record<string, string> = {
  low: 'default', medium: 'blue', high: 'orange', urgent: 'red',
}

export default function SupportPage() {
  const [form] = Form.useForm()
  const [replyText, setReplyText] = useState('')
  const [createModal, setCreateModal] = useState(false)
  const [selectedTicket, setSelectedTicket] = useState<any>(null)
  const [ticketDetail, setTicketDetail] = useState<any>(null)
  const { user } = useAuthStore()
  const qc = useQueryClient()

  const { data: res, isLoading } = useQuery({
    queryKey: ['support-tickets'],
    queryFn: () => supportAPI.listTickets(),
  })

  const tickets = res?.data || []

  const createMutation = useMutation({
    mutationFn: supportAPI.createTicket,
    onSuccess: () => {
      message.success('Ticket created')
      qc.invalidateQueries({ queryKey: ['support-tickets'] })
      setCreateModal(false)
      form.resetFields()
    },
  })

  const replyMutation = useMutation({
    mutationFn: ({ id, msg }: { id: number; msg: string }) => supportAPI.addReply(id, msg),
    onSuccess: () => {
      setReplyText('')
      if (selectedTicket) {
        loadTicketDetail(selectedTicket.id)
      }
    },
  })

  const loadTicketDetail = async (id: number) => {
    try {
      const res = await supportAPI.getTicket(id)
      setTicketDetail(res.data)
    } catch {}
  }

  const handleTicketClick = (ticket: any) => {
    setSelectedTicket(ticket)
    loadTicketDetail(ticket.id)
  }

  const columns = [
    {
      title: 'Ticket',
      key: 'ticket',
      render: (_: any, r: any) => (
        <div style={{ cursor: 'pointer' }} onClick={() => handleTicketClick(r)}>
          <Text strong style={{ fontSize: 13, color: '#667eea' }}>#{r.id} {r.subject}</Text>
          <br />
          <Text type="secondary" style={{ fontSize: 11 }}>{dayjs(r.created_at).fromNow()}</Text>
        </div>
      ),
    },
    {
      title: 'Category',
      dataIndex: 'category',
      key: 'category',
      render: (c: string) => <Tag style={{ fontSize: 10 }}>{c}</Tag>,
    },
    {
      title: 'Priority',
      dataIndex: 'priority',
      key: 'priority',
      render: (p: string) => <Tag color={priorityColors[p]}>{p.toUpperCase()}</Tag>,
    },
    {
      title: 'Status',
      dataIndex: 'status',
      key: 'status',
      render: (s: string) => <Tag color={statusColors[s]}>{s.replace('_', ' ')}</Tag>,
    },
    {
      title: '',
      key: 'actions',
      render: (_: any, r: any) => (
        <Button size="small" onClick={() => handleTicketClick(r)}>View</Button>
      ),
    },
  ]

  return (
    <div>
      <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: 24 }}>
        <div>
          <Title level={3} style={{ margin: 0 }}>
            <CustomerServiceOutlined style={{ marginRight: 8 }} />
            Support
          </Title>
          <Text type="secondary">Get help with fleet management issues</Text>
        </div>
        <Button
          type="primary"
          icon={<PlusOutlined />}
          onClick={() => setCreateModal(true)}
          style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
        >
          New Ticket
        </Button>
      </div>

      <div style={{ display: 'flex', gap: 16, height: 'calc(100vh - 200px)' }}>
        {/* Tickets List */}
        <Card
          style={{ flex: 1, borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)', overflow: 'auto' }}
        >
          <Table
            dataSource={tickets}
            columns={columns}
            rowKey="id"
            loading={isLoading}
            rowClassName={(r) => r.id === selectedTicket?.id ? 'ant-table-row-selected' : ''}
            pagination={{ pageSize: 15 }}
            size="small"
          />
        </Card>

        {/* Ticket Detail */}
        {ticketDetail && (
          <Card
            style={{ width: 420, borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)', overflow: 'auto', flexShrink: 0 }}
            title={
              <div>
                <Text strong>#{ticketDetail.id} {ticketDetail.subject}</Text>
                <div style={{ marginTop: 4 }}>
                  <Space>
                    <Tag color={priorityColors[ticketDetail.priority]}>{ticketDetail.priority}</Tag>
                    <Tag color={statusColors[ticketDetail.status]}>{ticketDetail.status}</Tag>
                  </Space>
                </div>
              </div>
            }
          >
            <div style={{
              background: '#f8f9ff',
              borderRadius: 8,
              padding: 12,
              marginBottom: 16,
              borderLeft: '3px solid #667eea',
            }}>
              <Text style={{ fontSize: 13 }}>{ticketDetail.description}</Text>
              <div style={{ marginTop: 8 }}>
                <Text type="secondary" style={{ fontSize: 11 }}>
                  Opened by {ticketDetail.user?.first_name} • {dayjs(ticketDetail.created_at).fromNow()}
                </Text>
              </div>
            </div>

            <Divider style={{ margin: '12px 0' }}>Replies</Divider>

            <List
              dataSource={ticketDetail.replies || []}
              renderItem={(reply: any) => (
                <List.Item style={{ padding: '8px 0', border: 'none' }}>
                  <div style={{
                    width: '100%',
                    background: reply.user_id === user?.id ? '#f0f4ff' : '#f9f9f9',
                    borderRadius: 8,
                    padding: 12,
                  }}>
                    <Space style={{ marginBottom: 4 }}>
                      <Avatar size={24} style={{ background: '#667eea', fontSize: 10 }}>
                        {reply.user?.first_name?.[0]}
                      </Avatar>
                      <Text strong style={{ fontSize: 12 }}>
                        {reply.user?.first_name} {reply.user?.last_name}
                      </Text>
                      <Text type="secondary" style={{ fontSize: 10 }}>
                        {dayjs(reply.created_at).fromNow()}
                      </Text>
                    </Space>
                    <Text style={{ display: 'block', fontSize: 13 }}>{reply.message}</Text>
                  </div>
                </List.Item>
              )}
              locale={{ emptyText: 'No replies yet' }}
            />

            {ticketDetail.status !== 'closed' && (
              <div style={{ marginTop: 16 }}>
                <Input.TextArea
                  value={replyText}
                  onChange={(e) => setReplyText(e.target.value)}
                  placeholder="Type your reply..."
                  rows={3}
                  style={{ marginBottom: 8 }}
                />
                <Button
                  type="primary"
                  icon={<SendOutlined />}
                  onClick={() => {
                    if (replyText.trim()) {
                      replyMutation.mutate({ id: ticketDetail.id, msg: replyText })
                    }
                  }}
                  loading={replyMutation.isPending}
                  style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
                >
                  Send Reply
                </Button>
              </div>
            )}
          </Card>
        )}
      </div>

      {/* Create Ticket Modal */}
      <Modal
        title="Create Support Ticket"
        open={createModal}
        onCancel={() => { setCreateModal(false); form.resetFields() }}
        footer={null}
        width={580}
      >
        <Form form={form} layout="vertical" onFinish={(v: any) => createMutation.mutate(v)}>
          <Form.Item name="subject" label="Subject" rules={[{ required: true }]}>
            <Input placeholder="Brief description of your issue" />
          </Form.Item>
          <Form.Item name="description" label="Description" rules={[{ required: true }]}>
            <Input.TextArea rows={4} placeholder="Detailed description of the issue..." />
          </Form.Item>
          <Form.Item name="category" label="Category" initialValue="technical">
            <Select options={[
              { value: 'technical', label: 'Technical Issue' },
              { value: 'billing', label: 'Billing' },
              { value: 'account', label: 'Account' },
              { value: 'feature_request', label: 'Feature Request' },
              { value: 'bug', label: 'Bug Report' },
              { value: 'other', label: 'Other' },
            ]} />
          </Form.Item>
          <Form.Item name="priority" label="Priority" initialValue="medium">
            <Select options={[
              { value: 'low', label: 'Low' },
              { value: 'medium', label: 'Medium' },
              { value: 'high', label: 'High' },
              { value: 'urgent', label: 'Urgent' },
            ]} />
          </Form.Item>
          <div style={{ display: 'flex', justifyContent: 'flex-end', gap: 8 }}>
            <Button onClick={() => setCreateModal(false)}>Cancel</Button>
            <Button
              type="primary"
              htmlType="submit"
              loading={createMutation.isPending}
              style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
            >
              Submit Ticket
            </Button>
          </div>
        </Form>
      </Modal>
    </div>
  )
}
