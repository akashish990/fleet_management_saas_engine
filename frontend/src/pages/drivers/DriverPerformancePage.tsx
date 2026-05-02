import { Card, Table, Typography, Progress, Space, Avatar, Tag, Row, Col, Statistic } from 'antd'
import { useQuery } from '@tanstack/react-query'
import { reportsAPI } from '../../api/endpoints'
import { TrophyOutlined, SafetyOutlined, ThunderboltOutlined } from '@ant-design/icons'
import { RadarChart, Radar, PolarGrid, PolarAngleAxis, PolarRadiusAxis, ResponsiveContainer, Tooltip } from 'recharts'

const { Title, Text } = Typography

export default function DriverPerformancePage() {
  const { data: res, isLoading } = useQuery({
    queryKey: ['driver-performance'],
    queryFn: reportsAPI.driverPerformance,
  })

  const scores = res?.data || []

  const topDriver = scores[0]
  const avgScore = scores.length > 0
    ? scores.reduce((a: number, s: any) => a + s.overall_score, 0) / scores.length
    : 0

  const columns = [
    {
      title: 'Rank',
      key: 'rank',
      width: 60,
      render: (_: any, __: any, idx: number) => (
        <div style={{
          width: 28, height: 28, borderRadius: '50%',
          background: idx === 0 ? '#FFD700' : idx === 1 ? '#C0C0C0' : idx === 2 ? '#CD7F32' : '#f0f0f0',
          display: 'flex', alignItems: 'center', justifyContent: 'center',
          fontWeight: 700, fontSize: 12,
        }}>
          {idx + 1}
        </div>
      ),
    },
    {
      title: 'Driver',
      key: 'driver',
      render: (_: any, r: any) => (
        <Space>
          <Avatar style={{ background: '#667eea' }} size={36}>
            {r.driver?.first_name?.[0]}
          </Avatar>
          <div>
            <Text strong style={{ fontSize: 13 }}>
              {r.driver?.first_name} {r.driver?.last_name}
            </Text>
          </div>
        </Space>
      ),
    },
    {
      title: 'Overall Score',
      dataIndex: 'overall_score',
      key: 'score',
      render: (v: number) => (
        <div style={{ width: 120 }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: 4 }}>
            <Text style={{ fontSize: 12, fontWeight: 600 }}>{v?.toFixed(1)}</Text>
            <Tag color={v >= 80 ? 'success' : v >= 60 ? 'warning' : 'error'} style={{ fontSize: 10 }}>
              {v >= 80 ? 'Good' : v >= 60 ? 'Average' : 'Poor'}
            </Tag>
          </div>
          <Progress
            percent={v}
            size="small"
            strokeColor={v >= 80 ? '#52c41a' : v >= 60 ? '#faad14' : '#ff4d4f'}
            showInfo={false}
          />
        </div>
      ),
    },
    {
      title: 'Safety',
      dataIndex: 'safety_score',
      key: 'safety',
      render: (v: number) => (
        <Progress
          type="circle"
          percent={v}
          size={40}
          strokeColor={v >= 80 ? '#52c41a' : v >= 60 ? '#faad14' : '#ff4d4f'}
          format={p => <span style={{ fontSize: 10 }}>{p?.toFixed(0)}</span>}
        />
      ),
    },
    {
      title: 'Efficiency',
      dataIndex: 'efficiency_score',
      key: 'efficiency',
      render: (v: number) => (
        <Progress
          type="circle"
          percent={v}
          size={40}
          strokeColor="#667eea"
          format={p => <span style={{ fontSize: 10 }}>{p?.toFixed(0)}</span>}
        />
      ),
    },
    {
      title: 'Trips',
      dataIndex: 'total_trips',
      key: 'trips',
      render: (v: number) => <Text>{v}</Text>,
    },
    {
      title: 'Distance',
      dataIndex: 'total_distance_m',
      key: 'distance',
      render: (v: number) => <Text>{(v / 1000).toFixed(0)} km</Text>,
    },
    {
      title: 'Overspeed',
      dataIndex: 'overspeed_count',
      key: 'overspeed',
      render: (v: number) => (
        <Text type={v > 0 ? 'danger' : 'secondary'}>{v}</Text>
      ),
    },
    {
      title: 'Harsh Brake',
      dataIndex: 'harsh_brake_count',
      key: 'brake',
      render: (v: number) => (
        <Text type={v > 0 ? 'danger' : 'secondary'}>{v}</Text>
      ),
    },
  ]

  const radarData = topDriver ? [
    { metric: 'Safety', value: topDriver.safety_score },
    { metric: 'Efficiency', value: topDriver.efficiency_score },
    { metric: 'Compliance', value: 100 - topDriver.overspeed_count * 5 },
    { metric: 'Smoothness', value: 100 - topDriver.harsh_brake_count * 5 },
    { metric: 'Activity', value: Math.min(topDriver.total_trips * 5, 100) },
  ] : []

  return (
    <div>
      <div style={{ marginBottom: 24 }}>
        <Title level={3} style={{ margin: 0 }}>Driver Performance</Title>
        <Text type="secondary">Scorecard and performance analytics for all drivers</Text>
      </div>

      <Row gutter={[16, 16]} style={{ marginBottom: 24 }}>
        <Col xs={24} sm={8}>
          <Card style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)', textAlign: 'center' }}>
            <TrophyOutlined style={{ fontSize: 32, color: '#FFD700', marginBottom: 8 }} />
            <Title level={4} style={{ margin: 0 }}>
              {topDriver ? `${topDriver.driver?.first_name} ${topDriver.driver?.last_name}` : '-'}
            </Title>
            <Text type="secondary">Top Performer</Text>
          </Card>
        </Col>
        <Col xs={24} sm={8}>
          <Card style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)', textAlign: 'center' }}>
            <Statistic
              title="Fleet Avg Score"
              value={avgScore.toFixed(1)}
              suffix="/ 100"
              valueStyle={{ color: avgScore >= 80 ? '#52c41a' : avgScore >= 60 ? '#faad14' : '#ff4d4f' }}
            />
          </Card>
        </Col>
        <Col xs={24} sm={8}>
          <Card style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)', textAlign: 'center' }}>
            <Statistic title="Total Drivers" value={scores.length} />
          </Card>
        </Col>
      </Row>

      {topDriver && (
        <Row gutter={[16, 16]} style={{ marginBottom: 24 }}>
          <Col xs={24} lg={12}>
            <Card
              title={`Top Performer: ${topDriver.driver?.first_name}`}
              style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}
            >
              <ResponsiveContainer width="100%" height={250}>
                <RadarChart data={radarData}>
                  <PolarGrid />
                  <PolarAngleAxis dataKey="metric" tick={{ fontSize: 12 }} />
                  <PolarRadiusAxis domain={[0, 100]} tick={{ fontSize: 10 }} />
                  <Radar dataKey="value" stroke="#667eea" fill="#667eea" fillOpacity={0.3} />
                  <Tooltip />
                </RadarChart>
              </ResponsiveContainer>
            </Card>
          </Col>
        </Row>
      )}

      <Card style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}>
        <Table
          dataSource={scores}
          columns={columns}
          rowKey="id"
          loading={isLoading}
          pagination={{ pageSize: 20, showTotal: t => `${t} drivers` }}
          size="middle"
        />
      </Card>
    </div>
  )
}
