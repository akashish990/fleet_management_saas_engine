import { Card, Form, Input, Button, Typography, Avatar, Row, Col, Divider, message } from 'antd'
import { UserOutlined, LockOutlined } from '@ant-design/icons'
import { useAuthStore } from '../store/authStore'
import { authAPI } from '../api/endpoints'
import { useState } from 'react'

const { Title, Text } = Typography

export default function ProfilePage() {
  const { user, updateUser } = useAuthStore()
  const [profileForm] = Form.useForm()
  const [pwForm] = Form.useForm()
  const [profileLoading, setProfileLoading] = useState(false)
  const [pwLoading, setPwLoading] = useState(false)

  profileForm.setFieldsValue({
    first_name: user?.first_name,
    last_name: user?.last_name,
    phone: user?.phone,
  })

  const handleUpdateProfile = async (values: any) => {
    setProfileLoading(true)
    try {
      await authAPI.updateProfile(values)
      updateUser(values)
      message.success('Profile updated successfully')
    } catch {
      message.error('Failed to update profile')
    } finally {
      setProfileLoading(false)
    }
  }

  const handleChangePassword = async (values: any) => {
    setPwLoading(true)
    try {
      await authAPI.changePassword(values)
      message.success('Password changed successfully')
      pwForm.resetFields()
    } catch (e: any) {
      message.error(e.response?.data?.error || 'Failed to change password')
    } finally {
      setPwLoading(false)
    }
  }

  return (
    <div>
      <div style={{ marginBottom: 24 }}>
        <Title level={3} style={{ margin: 0 }}>My Profile</Title>
        <Text type="secondary">Manage your account settings</Text>
      </div>

      <Row gutter={[24, 24]}>
        {/* Profile Info */}
        <Col xs={24} lg={14}>
          <Card
            style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}
            title="Personal Information"
          >
            <div style={{ textAlign: 'center', marginBottom: 24 }}>
              <Avatar
                size={80}
                style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', fontSize: 32 }}
              >
                {user?.first_name?.[0]?.toUpperCase()}
              </Avatar>
              <div style={{ marginTop: 12 }}>
                <Title level={4} style={{ margin: 0 }}>
                  {user?.first_name} {user?.last_name}
                </Title>
                <Text type="secondary">{user?.email}</Text>
                <br />
                <Text type="secondary" style={{ fontSize: 12 }}>
                  {user?.is_admin ? '🔴 Administrator' : user?.role?.display_name || 'User'}
                </Text>
              </div>
            </div>

            <Divider />

            <Form form={profileForm} layout="vertical" onFinish={handleUpdateProfile}>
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
                  <Form.Item name="phone" label="Phone Number">
                    <Input />
                  </Form.Item>
                </Col>
                <Col span={12}>
                  <Form.Item name="timezone" label="Timezone">
                    <Input placeholder="UTC" />
                  </Form.Item>
                </Col>
              </Row>
              <Button
                type="primary"
                htmlType="submit"
                loading={profileLoading}
                style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
              >
                Update Profile
              </Button>
            </Form>
          </Card>
        </Col>

        {/* Change Password */}
        <Col xs={24} lg={10}>
          <Card
            style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}
            title={<><LockOutlined /> Change Password</>}
          >
            <Form form={pwForm} layout="vertical" onFinish={handleChangePassword}>
              <Form.Item name="old_password" label="Current Password" rules={[{ required: true }]}>
                <Input.Password />
              </Form.Item>
              <Form.Item name="new_password" label="New Password" rules={[{ required: true, min: 8 }]}>
                <Input.Password />
              </Form.Item>
              <Form.Item
                name="confirm"
                label="Confirm Password"
                rules={[
                  { required: true },
                  ({ getFieldValue }) => ({
                    validator(_, value) {
                      if (!value || getFieldValue('new_password') === value) return Promise.resolve()
                      return Promise.reject('Passwords do not match')
                    },
                  }),
                ]}
              >
                <Input.Password />
              </Form.Item>
              <Button
                type="primary"
                htmlType="submit"
                loading={pwLoading}
                block
                style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
              >
                Change Password
              </Button>
            </Form>
          </Card>
        </Col>
      </Row>
    </div>
  )
}
