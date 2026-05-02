import { useState } from 'react'
import { useNavigate } from 'react-router-dom'
import { Form, Input, Button, Card, Typography, Alert, Space } from 'antd'
import { UserOutlined, LockOutlined, CarOutlined } from '@ant-design/icons'
import { useAuthStore } from '../store/authStore'
import { authAPI } from '../api/endpoints'

const { Title, Text } = Typography

export default function LoginPage() {
  const navigate = useNavigate()
  const { setAuth, isAuthenticated } = useAuthStore()
  const [loading, setLoading] = useState(false)
  const [error, setError] = useState('')

  if (isAuthenticated) {
    navigate('/dashboard', { replace: true })
    return null
  }

  const handleLogin = async (values: { email: string; password: string }) => {
    setLoading(true)
    setError('')
    try {
      const res = await authAPI.login(values)
      const { token, refresh_token, user } = res.data
      setAuth(user, token, refresh_token)
      navigate('/dashboard', { replace: true })
    } catch (err: any) {
      setError(err.response?.data?.error || 'Invalid credentials. Please try again.')
    } finally {
      setLoading(false)
    }
  }

  return (
    <div style={{
      minHeight: '100vh',
      display: 'flex',
      alignItems: 'center',
      justifyContent: 'center',
      background: 'linear-gradient(135deg, #1a1a2e 0%, #16213e 50%, #0f3460 100%)',
      padding: 24,
    }}>
      {/* Background elements */}
      <div style={{
        position: 'absolute', inset: 0, overflow: 'hidden', pointerEvents: 'none',
      }}>
        {[...Array(6)].map((_, i) => (
          <div key={i} style={{
            position: 'absolute',
            borderRadius: '50%',
            background: 'rgba(102, 126, 234, 0.08)',
            width: `${100 + i * 80}px`,
            height: `${100 + i * 80}px`,
            top: `${10 + i * 12}%`,
            left: `${5 + i * 15}%`,
          }} />
        ))}
      </div>

      <div style={{ width: '100%', maxWidth: 440, position: 'relative' }}>
        {/* Logo */}
        <div style={{ textAlign: 'center', marginBottom: 32 }}>
          <div style={{
            width: 72, height: 72,
            background: 'linear-gradient(135deg, #667eea, #764ba2)',
            borderRadius: 20,
            display: 'inline-flex',
            alignItems: 'center',
            justifyContent: 'center',
            marginBottom: 16,
            boxShadow: '0 8px 32px rgba(102,126,234,0.4)',
          }}>
            <CarOutlined style={{ fontSize: 36, color: 'white' }} />
          </div>
          <Title level={2} style={{ color: 'white', margin: 0 }}>
            FleetIQ
          </Title>
          <Text style={{ color: 'rgba(255,255,255,0.6)' }}>
            Fleet Management Platform
          </Text>
        </div>

        <Card
          style={{
            borderRadius: 16,
            border: 'none',
            boxShadow: '0 20px 60px rgba(0,0,0,0.3)',
          }}
          bodyStyle={{ padding: 32 }}
        >
          <Title level={4} style={{ marginBottom: 4 }}>Sign in to your account</Title>
          <Text type="secondary" style={{ display: 'block', marginBottom: 28 }}>
            Enter your credentials to access the dashboard
          </Text>

          {error && (
            <Alert
              message={error}
              type="error"
              showIcon
              style={{ marginBottom: 20 }}
            />
          )}

          <Form
            layout="vertical"
            onFinish={handleLogin}
            autoComplete="off"
            size="large"
          >
            <Form.Item
              name="email"
              label="Email Address"
              rules={[
                { required: true, message: 'Email is required' },
                { type: 'email', message: 'Enter a valid email' },
              ]}
            >
              <Input
                prefix={<UserOutlined style={{ color: '#ccc' }} />}
                placeholder="admin@company.com"
              />
            </Form.Item>

            <Form.Item
              name="password"
              label="Password"
              rules={[{ required: true, message: 'Password is required' }]}
            >
              <Input.Password
                prefix={<LockOutlined style={{ color: '#ccc' }} />}
                placeholder="Enter your password"
              />
            </Form.Item>

            <Form.Item style={{ marginBottom: 0 }}>
              <Button
                type="primary"
                htmlType="submit"
                loading={loading}
                block
                size="large"
                style={{
                  height: 48,
                  background: 'linear-gradient(135deg, #667eea, #764ba2)',
                  border: 'none',
                  fontWeight: 600,
                  fontSize: 15,
                }}
              >
                Sign In
              </Button>
            </Form.Item>
          </Form>

          <div style={{ marginTop: 24, padding: '16px', background: '#f8f9fa', borderRadius: 8 }}>
            <Text type="secondary" style={{ fontSize: 12 }}>
              <strong>Demo:</strong> Contact your administrator for credentials.
              Administrators can create accounts from the Configuration panel.
            </Text>
          </div>
        </Card>

        <div style={{ textAlign: 'center', marginTop: 24 }}>
          <Text style={{ color: 'rgba(255,255,255,0.4)', fontSize: 12 }}>
            © 2026 FleetIQ. All rights reserved.
          </Text>
        </div>
      </div>
    </div>
  )
}
