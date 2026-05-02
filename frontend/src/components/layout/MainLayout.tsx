import { useState } from 'react'
import { Outlet, useNavigate, useLocation } from 'react-router-dom'
import {
  Layout, Menu, Avatar, Dropdown, Badge, Typography, Space,
  Button, Drawer,
} from 'antd'
import {
  DashboardOutlined, CarOutlined, TeamOutlined,
  AlertOutlined, ToolOutlined, DollarOutlined, FileTextOutlined,
  BarChartOutlined, GlobalOutlined, ShoppingOutlined, CustomerServiceOutlined,
  SettingOutlined, UserOutlined, LogoutOutlined, BellOutlined,
  RobotOutlined, SafetyOutlined, TrophyOutlined, FundOutlined,
  MenuFoldOutlined, MenuUnfoldOutlined, ThunderboltOutlined,
  ClockCircleOutlined, RadarChartOutlined, GroupOutlined, BulbOutlined,
  FireOutlined, RiseOutlined, DashboardFilled,
} from '@ant-design/icons'
import { useAuthStore } from '../../store/authStore'
import { alertsAPI } from '../../api/endpoints'
import { useQuery } from '@tanstack/react-query'

const { Header, Sider, Content } = Layout
const { Text } = Typography

const menuItems = [
  { key: '/dashboard', icon: <DashboardOutlined />, label: 'Dashboard' },
  { key: '/live-map', icon: <RadarChartOutlined />, label: 'Live Map' },
  {
    key: 'fleet',
    icon: <CarOutlined />,
    label: 'Fleet',
    children: [
      { key: '/vehicles', icon: <CarOutlined />, label: 'Vehicles' },
      { key: '/vehicle-groups', icon: <GroupOutlined />, label: 'Vehicle Groups' },
      { key: '/trips', icon: <ClockCircleOutlined />, label: 'Trips' },
      { key: '/trips/replay', icon: <RadarChartOutlined />, label: 'Route Replay' },
    ],
  },
  {
    key: 'drivers-group',
    icon: <TeamOutlined />,
    label: 'Drivers',
    children: [
      { key: '/drivers', icon: <UserOutlined />, label: 'My Drivers' },
      { key: '/drivers/performance', icon: <TrophyOutlined />, label: 'Performance' },
    ],
  },
  { key: '/alerts', icon: <AlertOutlined />, label: 'Alerts' },
  { key: '/geofence', icon: <GlobalOutlined />, label: 'Geofence' },
  {
    key: 'analytics-group',
    icon: <BarChartOutlined />,
    label: 'Analytics',
    children: [
      { key: '/analytics', icon: <FundOutlined />, label: 'Analytics' },
      { key: '/scorecard', icon: <SafetyOutlined />, label: 'Scorecard' },
      { key: '/reports', icon: <FileTextOutlined />, label: 'Reports' },
      { key: '/ai-insights', icon: <RobotOutlined />, label: 'AI Insights' },
    ],
  },
  {
    key: 'ai-intelligence-group',
    icon: <BulbOutlined />,
    label: 'AI Intelligence',
    children: [
      { key: '/ai-intelligence/driver-intelligence', icon: <TrophyOutlined />, label: 'Driver Intelligence' },
      { key: '/ai-intelligence/risk-anomalies', icon: <FireOutlined />, label: 'Risk & Anomalies' },
      { key: '/ai-intelligence/fuel-efficiency', icon: <ThunderboltOutlined />, label: 'Fuel & Efficiency' },
      { key: '/ai-intelligence/fleet-utilization', icon: <DashboardFilled />, label: 'Fleet Utilization' },
      { key: '/ai-intelligence/smart-insights', icon: <RiseOutlined />, label: 'Smart Insights' },
    ],
  },
  {
    key: 'ops-group',
    icon: <ToolOutlined />,
    label: 'Operations',
    children: [
      { key: '/maintenance', icon: <ToolOutlined />, label: 'Maintenance' },
      { key: '/fuel', icon: <ThunderboltOutlined />, label: 'Fuel Management' },
      { key: '/expenses', icon: <DollarOutlined />, label: 'My Expenses' },
      { key: '/documents', icon: <FileTextOutlined />, label: 'Documents' },
      { key: '/vendors', icon: <ShoppingOutlined />, label: 'Vendors' },
    ],
  },
  { key: '/subscription', icon: <ThunderboltOutlined />, label: 'Subscription' },
  { key: '/support', icon: <CustomerServiceOutlined />, label: 'Support' },
]

const adminMenuItems = [
  {
    key: 'admin-group',
    icon: <SettingOutlined />,
    label: 'Configuration',
    children: [
      { key: '/admin/users',         icon: <UserOutlined />,        label: 'Users' },
      { key: '/admin/roles',         icon: <SafetyOutlined />,      label: 'Roles & Permissions' },
      { key: '/admin/devices',       icon: <CarOutlined />,         label: 'Devices' },
      { key: '/admin/subscriptions', icon: <ThunderboltOutlined />, label: 'Subscription Management' },
    ],
  },
]
// Tiny SVG logo mark
const LogoMark = () => (
  <svg width="32" height="32" viewBox="0 0 32 32" fill="none">
    <rect width="32" height="32" rx="9" fill="url(#lg1)" />
    <path d="M8 20L13 12L18 17L22 11" stroke="white" strokeWidth="2.5" strokeLinecap="round" strokeLinejoin="round"/>
    <circle cx="24" cy="10" r="2.5" fill="#A5F3FC"/>
    <defs>
      <linearGradient id="lg1" x1="0" y1="0" x2="32" y2="32" gradientUnits="userSpaceOnUse">
        <stop stopColor="#4F46E5"/>
        <stop offset="1" stopColor="#7C3AED"/>
      </linearGradient>
    </defs>
  </svg>
)

export default function MainLayout() {
  const [collapsed, setCollapsed] = useState(false)
  const [mobileDrawer, setMobileDrawer] = useState(false)
  const navigate = useNavigate()
  const location = useLocation()
  const { user, logout } = useAuthStore()

  const { data: unreadCount } = useQuery({
    queryKey: ['alerts-unread'],
    queryFn: () => alertsAPI.getUnreadCount().then((r: any) => r.data?.count || 0),
    refetchInterval: 30000,
  })

  const selectedKeys = [location.pathname]

  const handleMenuClick = ({ key }: { key: string }) => {
    navigate(key)
    setMobileDrawer(false)
  }

  const userMenuItems = [
    {
      key: 'profile',
      icon: <UserOutlined />,
      label: 'My Profile',
      onClick: () => navigate('/profile'),
    },
    { type: 'divider' as const },
    {
      key: 'logout',
      icon: <LogoutOutlined />,
      label: 'Sign Out',
      danger: true,
      onClick: () => { logout(); navigate('/login') },
    },
  ]

  const allMenuItems = user?.is_admin ? [...menuItems, ...adminMenuItems] : menuItems

  const initials = [user?.first_name?.[0], user?.last_name?.[0]]
    .filter(Boolean).join('').toUpperCase()

  const siderContent = (
    <div style={{ display: 'flex', flexDirection: 'column', height: '100%' }}>
      {/* Logo */}
      <div style={{
        padding: collapsed ? '20px 16px' : '20px 18px',
        display: 'flex',
        alignItems: 'center',
        gap: 10,
        borderBottom: '1px solid rgba(255,255,255,0.07)',
        marginBottom: 6,
        flexShrink: 0,
      }}>
        <LogoMark />
        {!collapsed && (
          <div>
            <div style={{
              color: 'white',
              fontWeight: 800,
              fontSize: 17,
              lineHeight: 1.15,
              letterSpacing: '-0.03em',
            }}>
              FleetIQ
            </div>
            <div style={{ color: 'rgba(255,255,255,0.38)', fontSize: 10.5, fontWeight: 500, letterSpacing: '0.06em' }}>
              FLEET INTELLIGENCE
            </div>
          </div>
        )}
      </div>

      {/* Navigation */}
      <div style={{ flex: 1, overflow: 'auto', paddingBottom: 12 }}>
        <Menu
          theme="dark"
          mode="inline"
          selectedKeys={selectedKeys}
          items={allMenuItems}
          onClick={handleMenuClick}
          style={{ border: 'none', background: 'transparent', padding: '4px 0' }}
          inlineIndent={14}
        />
      </div>

      {/* Bottom user strip */}
      {!collapsed && (
        <div style={{
          padding: '12px 16px',
          borderTop: '1px solid rgba(255,255,255,0.07)',
          display: 'flex',
          alignItems: 'center',
          gap: 10,
          background: 'rgba(0,0,0,0.15)',
          flexShrink: 0,
        }}>
          <Avatar size={32} style={{
            background: 'linear-gradient(135deg, #4F46E5, #7C3AED)',
            fontSize: 12,
            fontWeight: 700,
            flexShrink: 0,
          }}>
            {initials}
          </Avatar>
          <div style={{ flex: 1, minWidth: 0 }}>
            <div style={{ color: 'white', fontSize: 12, fontWeight: 600, lineHeight: 1.3, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
              {user?.first_name} {user?.last_name}
            </div>
            <div style={{ color: 'rgba(255,255,255,0.38)', fontSize: 10.5, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
              {user?.is_admin ? 'Administrator' : user?.role?.display_name || 'User'}
            </div>
          </div>
        </div>
      )}
    </div>
  )

  return (
    <Layout style={{ minHeight: '100vh' }}>
      {/* Desktop Sidebar */}
      <Sider
        trigger={null}
        collapsible
        collapsed={collapsed}
        width={240}
        collapsedWidth={64}
        style={{
          background: '#0F172A',
          position: 'fixed',
          left: 0,
          top: 0,
          bottom: 0,
          zIndex: 100,
          overflow: 'hidden',
        }}
        breakpoint="lg"
        onBreakpoint={(broken: boolean) => { if (broken) setCollapsed(true) }}
      >
        {siderContent}
      </Sider>

      {/* Mobile Drawer */}
      <Drawer
        placement="left"
        open={mobileDrawer}
        onClose={() => setMobileDrawer(false)}
        width={240}
        styles={{ body: { padding: 0, background: '#0F172A' }, header: { display: 'none' } }}
      >
        {siderContent}
      </Drawer>

      <Layout style={{ marginLeft: collapsed ? 64 : 240, transition: 'margin 0.2s ease' }}>
        {/* Header */}
        <Header style={{
          background: 'rgba(255,255,255,0.92)',
          backdropFilter: 'blur(12px)',
          WebkitBackdropFilter: 'blur(12px)',
          padding: '0 24px',
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'space-between',
          borderBottom: '1px solid #E2E8F0',
          position: 'sticky',
          top: 0,
          zIndex: 99,
          height: 64,
        }}>
          <Button
            type="text"
            icon={collapsed ? <MenuUnfoldOutlined /> : <MenuFoldOutlined />}
            onClick={() => setCollapsed(!collapsed)}
            style={{ fontSize: 16, color: '#64748B', width: 40, height: 40 }}
          />

          <Space size={8}>
            <Badge count={unreadCount || 0} size="small" offset={[-2, 2]}>
              <Button
                type="text"
                icon={<BellOutlined style={{ fontSize: 18 }} />}
                onClick={() => navigate('/alerts')}
                style={{
                  width: 40, height: 40, borderRadius: 10,
                  color: '#64748B',
                  background: 'transparent',
                }}
              />
            </Badge>

            <Dropdown menu={{ items: userMenuItems }} placement="bottomRight" trigger={['click']}>
              <div style={{
                display: 'flex',
                alignItems: 'center',
                gap: 10,
                cursor: 'pointer',
                padding: '6px 10px',
                borderRadius: 10,
                transition: 'background 0.15s',
              }}
                onMouseEnter={e => (e.currentTarget.style.background = '#F1F5F9')}
                onMouseLeave={e => (e.currentTarget.style.background = 'transparent')}
              >
                <Avatar size={34} style={{
                  background: 'linear-gradient(135deg, #4F46E5, #7C3AED)',
                  fontSize: 12,
                  fontWeight: 700,
                }}>
                  {initials}
                </Avatar>
                <div style={{ display: 'none' }}>
                  <Text strong style={{ fontSize: 13, display: 'block', lineHeight: 1.3, color: '#0F172A' }}>
                    {user?.first_name} {user?.last_name}
                  </Text>
                  <Text style={{ fontSize: 11, color: '#94A3B8' }}>
                    {user?.is_admin ? 'Administrator' : user?.role?.display_name || 'User'}
                  </Text>
                </div>
              </div>
            </Dropdown>
          </Space>
        </Header>

        {/* Main Content */}
        <Content style={{ margin: '24px', minHeight: 'calc(100vh - 112px)' }}>
          <Outlet />
        </Content>
      </Layout>
    </Layout>
  )
}
