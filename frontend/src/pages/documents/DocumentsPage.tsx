import { useState } from 'react'
import {
  Card, Table, Button, Typography, Modal, Form, Input, Select,
  DatePicker, Alert, Tag, Space, Row, Col, Popconfirm, Upload, message,
} from 'antd'
import {
  PlusOutlined, DeleteOutlined, WarningOutlined, FileOutlined, UploadOutlined,
} from '@ant-design/icons'
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { documentsAPI, vehiclesAPI, driversAPI, uploadAPI } from '../../api/endpoints'
import dayjs from 'dayjs'

const { Title, Text } = Typography

const DOC_TYPES = [
  'Vehicle Registration', 'Insurance Certificate', 'Road Tax', 'Fitness Certificate',
  "Driver's License", 'Pollution Certificate', 'Permit', 'Invoice', 'Other',
]

export default function DocumentsPage() {
  const [form] = Form.useForm()
  const [modalOpen, setModalOpen] = useState(false)
  const [entityFilter, setEntityFilter] = useState('')
  const [uploading, setUploading] = useState(false)
  const qc = useQueryClient()

  const { data: res, isLoading } = useQuery({
    queryKey: ['documents', entityFilter],
    queryFn: () => documentsAPI.list({ entity_type: entityFilter }),
  })

  const { data: expiringRes } = useQuery({
    queryKey: ['expiring-docs'],
    queryFn: documentsAPI.getExpiring,
  })

  const { data: vehiclesRes } = useQuery({
    queryKey: ['vehicles-select'],
    queryFn: () => vehiclesAPI.list({ page_size: 100 }),
  })

  const { data: driversRes } = useQuery({
    queryKey: ['drivers-select'],
    queryFn: () => driversAPI.list({ page_size: 100 }),
  })

  const documents = res?.data || []
  const expiring = expiringRes?.data || []

  const createMutation = useMutation({
    mutationFn: documentsAPI.create,
    onSuccess: () => {
      message.success('Document added')
      qc.invalidateQueries({ queryKey: ['documents'] })
      setModalOpen(false)
      form.resetFields()
    },
    onError: (err: any) => message.error(err?.response?.data?.error || 'Failed to add document'),
  })

  const deleteMutation = useMutation({
    mutationFn: documentsAPI.delete,
    onSuccess: () => {
      message.success('Document removed')
      qc.invalidateQueries({ queryKey: ['documents'] })
    },
    onError: () => message.error('Failed to remove document'),
  })

  const handleUpload = async (file: File) => {
    setUploading(true)
    try {
      const res = await uploadAPI.upload('document', file)
      const url = res?.data?.url || res?.url || ''
      form.setFieldValue('file_url', url)
      message.success('File uploaded successfully')
    } catch {
      message.error('File upload failed')
    } finally {
      setUploading(false)
    }
    return false // prevent ant design default upload behaviour
  }

  const handleSubmit = (values: any) => {
    createMutation.mutate({
      ...values,
      issue_date: values.issue_date?.toISOString(),
      expiry_date: values.expiry_date?.toISOString(),
    })
  }

  const columns = [
    {
      title: 'Document',
      key: 'doc',
      render: (_: any, r: any) => (
        <Space>
          <FileOutlined style={{ fontSize: 18, color: '#667eea' }} />
          <div>
            <Text strong style={{ fontSize: 13 }}>{r.name}</Text>
            <br />
            <Tag style={{ fontSize: 10 }}>{r.document_type}</Tag>
          </div>
        </Space>
      ),
    },
    {
      title: 'Entity',
      key: 'entity',
      render: (_: any, r: any) => (
        <div>
          <Tag color="blue">{r.entity_type}</Tag>
          <Text style={{ fontSize: 11 }}> #{r.entity_id}</Text>
        </div>
      ),
    },
    {
      title: 'Document #',
      dataIndex: 'document_number',
      key: 'docnum',
      render: (v: string) => v || '-',
    },
    {
      title: 'Expiry',
      dataIndex: 'expiry_date',
      key: 'expiry',
      render: (d: string) => {
        if (!d) return '-'
        const isExpired = dayjs(d).isBefore(dayjs())
        const isSoon = dayjs(d).isBefore(dayjs().add(30, 'day'))
        return (
          <Tag color={isExpired ? 'error' : isSoon ? 'warning' : 'success'}>
            {dayjs(d).format('DD MMM YYYY')}
          </Tag>
        )
      },
    },
    {
      title: 'Actions',
      key: 'actions',
      render: (_: any, r: any) => (
        <Space>
          {r.file_url && (
            <Button size="small" href={r.file_url} target="_blank" rel="noreferrer">
              View
            </Button>
          )}
          <Popconfirm title="Remove document?" onConfirm={() => deleteMutation.mutate(r.id)}>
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
          <Title level={3} style={{ margin: 0 }}>Documents</Title>
          <Text type="secondary">Manage vehicle and driver documents</Text>
        </div>
        <Button
          type="primary"
          icon={<PlusOutlined />}
          onClick={() => setModalOpen(true)}
          style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
        >
          Add Document
        </Button>
      </div>

      {expiring.length > 0 && (
        <Alert
          type="warning"
          icon={<WarningOutlined />}
          message={`${expiring.length} document(s) expiring within 30 days`}
          showIcon
          style={{ marginBottom: 16, borderRadius: 8 }}
        />
      )}

      <Card
        style={{ borderRadius: 12, border: 'none', marginBottom: 16, boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}
        styles={{ body: { paddingBottom: 8 } }}
      >
        <Select
          placeholder="Filter by entity type"
          allowClear
          style={{ width: 200 }}
          onChange={setEntityFilter}
          options={[
            { value: 'vehicle', label: 'Vehicle' },
            { value: 'driver', label: 'Driver' },
            { value: 'vendor', label: 'Vendor' },
          ]}
        />
      </Card>

      <Card style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}>
        <Table
          dataSource={documents}
          columns={columns}
          rowKey="id"
          loading={isLoading}
          pagination={{ pageSize: 20 }}
          size="middle"
        />
      </Card>

      <Modal
        title="Add Document"
        open={modalOpen}
        onCancel={() => { setModalOpen(false); form.resetFields() }}
        footer={null}
        width={620}
        destroyOnClose
      >
        <Form form={form} layout="vertical" onFinish={handleSubmit} style={{ marginTop: 8 }}>
          <Row gutter={16}>
            <Col span={12}>
              <Form.Item name="entity_type" label="Entity Type" rules={[{ required: true }]}>
                <Select options={[
                  { value: 'vehicle', label: 'Vehicle' },
                  { value: 'driver', label: 'Driver' },
                  { value: 'vendor', label: 'Vendor' },
                  { value: 'company', label: 'Company' },
                ]} />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="entity_id" label="Select Entity" rules={[{ required: true }]}>
                <Select
                  showSearch
                  optionFilterProp="label"
                  options={[
                    ...(vehiclesRes?.data?.data || []).map((v: any) => ({
                      value: v.id, label: `Vehicle: ${v.name}`,
                    })),
                    ...(driversRes?.data?.data || []).map((d: any) => ({
                      value: d.id, label: `Driver: ${d.first_name} ${d.last_name}`,
                    })),
                  ]}
                />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="document_type" label="Document Type" rules={[{ required: true }]}>
                <Select options={DOC_TYPES.map(t => ({ value: t, label: t }))} />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="name" label="Document Name" rules={[{ required: true }]}>
                <Input placeholder="e.g. Vehicle Insurance 2026" />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="document_number" label="Document Number">
                <Input placeholder="e.g. INS-2026-00123" />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="issue_date" label="Issue Date">
                <DatePicker style={{ width: '100%' }} />
              </Form.Item>
            </Col>
            <Col span={12}>
              <Form.Item name="expiry_date" label="Expiry Date">
                <DatePicker style={{ width: '100%' }} />
              </Form.Item>
            </Col>

            {/* File upload */}
            <Col span={24}>
              <Form.Item name="file_url" label="Upload File">
                <Input
                  placeholder="File URL (auto-filled after upload)"
                  readOnly
                  addonAfter={
                    <Upload
                      accept=".pdf,.jpg,.jpeg,.png,.doc,.docx"
                      showUploadList={false}
                      beforeUpload={handleUpload}
                    >
                      <Button
                        icon={<UploadOutlined />}
                        loading={uploading}
                        size="small"
                        type="text"
                      >
                        {uploading ? 'Uploading…' : 'Upload'}
                      </Button>
                    </Upload>
                  }
                />
              </Form.Item>
              <Text type="secondary" style={{ fontSize: 11, marginTop: -12, display: 'block' }}>
                Accepted: PDF, JPG, PNG, DOC · Max 10 MB
              </Text>
            </Col>
          </Row>

          <div style={{ display: 'flex', justifyContent: 'flex-end', gap: 8, marginTop: 8 }}>
            <Button onClick={() => { setModalOpen(false); form.resetFields() }}>Cancel</Button>
            <Button
              type="primary"
              htmlType="submit"
              loading={createMutation.isPending}
              style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
            >
              Add Document
            </Button>
          </div>
        </Form>
      </Modal>
    </div>
  )
}
