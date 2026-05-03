import { Card, Form, Input, Button, Typography, Avatar, Row, Col, Divider, message, Select, Tag } from 'antd'
import { UserOutlined, LockOutlined, GlobalOutlined } from '@ant-design/icons'
import { useAuthStore } from '../store/authStore'
import { authAPI } from '../api/endpoints'
import { useState } from 'react'
import { COUNTRIES } from '../data/countries'

const { Title, Text } = Typography

export default function ProfilePage() {
  const { user, updateUser } = useAuthStore()
  const [profileForm] = Form.useForm()
  const [pwForm] = Form.useForm()
  const [profileLoading, setProfileLoading] = useState(false)
  const [pwLoading, setPwLoading] = useState(false)
  const [selectedTimezone, setSelectedTimezone] = useState<string>(user?.timezone || 'UTC')

  profileForm.setFieldsValue({
    first_name: user?.first_name,
    last_name: user?.last_name,
    phone: user?.phone,
    country: user?.country,
    timezone: user?.timezone || 'UTC',
  })

  function handleCountryChange(countryCode: string) {
    const found = COUNTRIES.find(c => c.code === countryCode)
    if (found) {
      profileForm.setFieldValue('timezone', found.timezone)
      setSelectedTimezone(found.timezone)
    }
  }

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
                {user?.timezone && user.timezone !== 'UTC' && (
                  <div style={{ marginTop: 6 }}>
                    <Tag icon={<GlobalOutlined />} color="blue">{user.timezone}</Tag>
                  </div>
                )}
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
                  <Form.Item name="country" label="Country">
                    <Select
                      showSearch
                      allowClear
                      placeholder="Select your country"
                      onChange={handleCountryChange}
                      filterOption={(input, option) =>
                        (option?.label as string ?? '').toLowerCase().includes(input.toLowerCase())
                      }
                      options={COUNTRIES.map(c => ({ value: c.code, label: c.name }))}
                    />
                  </Form.Item>
                </Col>
                <Col span={24}>
                  <Form.Item
                    name="timezone"
                    label={
                      <span>
                        Timezone
                        <Text type="secondary" style={{ fontSize: 11, marginLeft: 8 }}>
                          (auto-filled from country — all times in the app will display in this timezone)
                        </Text>
                      </span>
                    }
                  >
                    <Select
                      showSearch
                      placeholder="Select timezone"
                      onChange={setSelectedTimezone}
                      filterOption={(input, option) =>
                        (option?.value as string ?? '').toLowerCase().includes(input.toLowerCase())
                      }
                      options={[
                        ...Array.from(new Set(COUNTRIES.map(c => c.timezone))).sort().map(tz => ({
                          value: tz,
                          label: tz,
                        })),
                      ]}
                    />
                  </Form.Item>
                  {selectedTimezone && selectedTimezone !== 'UTC' && (
                    <div style={{ marginBottom: 16, padding: '8px 12px', background: '#f0f9ff', borderRadius: 6, border: '1px solid #bae0ff' }}>
                      <GlobalOutlined style={{ color: '#1677ff', marginRight: 6 }} />
                      <Text style={{ fontSize: 12 }}>
                        All timestamps will display in <strong>{selectedTimezone}</strong> timezone
                      </Text>
                    </div>
                  )}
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

          {/* Timezone info card */}
          <Card
            style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)', marginTop: 24 }}
            title={<><GlobalOutlined /> Timezone Info</>}
          >
            <div style={{ marginBottom: 8 }}>
              <Text type="secondary" style={{ fontSize: 12 }}>Current timezone</Text>
              <br />
              <Text strong>{user?.timezone || 'UTC'}</Text>
            </div>
            <div>
              <Text type="secondary" style={{ fontSize: 12 }}>Country</Text>
              <br />
              <Text strong>
                {user?.country
                  ? COUNTRIES.find(c => c.code === user.country)?.name || user.country
                  : '—'}
              </Text>
            </div>
            <Divider style={{ margin: '12px 0' }} />
            <Text type="secondary" style={{ fontSize: 11 }}>
              All dates and times across the application are stored in UTC and displayed in your selected timezone.
              Changing your timezone takes effect immediately on the next page load.
            </Text>
          </Card>
        </Col>
      </Row>
    </div>
  )
}
