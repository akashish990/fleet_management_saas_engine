import { Card, Row, Col, Typography, Progress, Space, Table, Tag, Avatar, Statistic } from 'antd'
import { useQuery } from '@tanstack/react-query'
import { reportsAPI } from '../../api/endpoints'
import { TrophyOutlined, SafetyOutlined, ThunderboltOutlined, WarningOutlined } from '@ant-design/icons'
import { BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer, Cell } from 'recharts'

const { Title, Text } = Typography

const ScoreCircle = ({ score, label }: { score: number; label: string }) => (
  <div style={{ textAlign: 'center' }}>
    <Progress
      type="circle"
      percent={score}
      size={100}
      strokeColor={score >= 80 ? '#52c41a' : score >= 60 ? '#faad14' : '#ff4d4f'}
      format={p => (
        <div>
          <div style={{ fontSize: 22, fontWeight: 700 }}>{p?.toFixed(0)}</div>
          <div style={{ fontSize: 10, color: '#999' }}>/ 100</div>
        </div>
      )}
    />
    <div style={{ marginTop: 8, fontSize: 12, color: '#666' }}>{label}</div>
  </div>
)

export default function PerformanceScorecardPage() {
  const { data: res, isLoading } = useQuery({
    queryKey: ['driver-performance'],
    queryFn: () => reportsAPI.driverPerformance(),
  })

  const { data: utilizationRes } = useQuery({
    queryKey: ['vehicle-utilization'],
    queryFn: () => reportsAPI.vehicleUtilization(),
  })

  const scores = res?.data || []
  const utilization = utilizationRes?.data || []

  const avgSafety = scores.length ? scores.reduce((a: number, s: any) => a + s.safety_score, 0) / scores.length : 0
  const avgEfficiency = scores.length ? scores.reduce((a: number, s: any) => a + s.efficiency_score, 0) / scores.length : 0
  const avgOverall = scores.length ? scores.reduce((a: number, s: any) => a + s.overall_score, 0) / scores.length : 0

  const columns = [
    {
      title: '#',
      key: 'rank',
      width: 50,
      render: (_: any, __: any, idx: number) => (
        <div style={{
          width: 28, height: 28, borderRadius: '50%',
          background: idx === 0 ? '#FFD700' : idx === 1 ? '#C0C0C0' : idx === 2 ? '#CD7F32' : '#f5f5f5',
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
          <Avatar size={32} style={{ background: '#667eea' }}>{r.driver?.first_name?.[0]}</Avatar>
          <Text>{r.driver?.first_name} {r.driver?.last_name}</Text>
        </Space>
      ),
    },
    {
      title: 'Safety',
      dataIndex: 'safety_score',
      key: 'safety',
      render: (v: number) => (
        <div style={{ width: 80 }}>
          <Progress percent={v} size="small" strokeColor={v >= 80 ? '#52c41a' : v >= 60 ? '#faad14' : '#ff4d4f'} />
        </div>
      ),
    },
    {
      title: 'Efficiency',
      dataIndex: 'efficiency_score',
      key: 'efficiency',
      render: (v: number) => (
        <div style={{ width: 80 }}>
          <Progress percent={v} size="small" strokeColor="#667eea" />
        </div>
      ),
    },
    {
      title: 'Overall',
      dataIndex: 'overall_score',
      key: 'overall',
      render: (v: number) => (
        <Tag color={v >= 80 ? 'success' : v >= 60 ? 'warning' : 'error'} style={{ fontWeight: 700 }}>
          {v?.toFixed(1)}
        </Tag>
      ),
    },
    { title: 'Trips', dataIndex: 'total_trips', key: 'trips' },
    {
      title: 'Harsh Events',
      key: 'harsh',
      render: (_: any, r: any) => (
        <Text type={r.harsh_brake_count + r.harsh_accel_count > 0 ? 'danger' : 'secondary'}>
          {r.harsh_brake_count + r.harsh_accel_count}
        </Text>
      ),
    },
  ]

  return (
    <div>
      <div style={{ marginBottom: 24 }}>
        <Title level={3} style={{ margin: 0 }}>Performance Scorecard</Title>
        <Text type="secondary">Fleet-wide performance metrics and KPIs</Text>
      </div>

      {/* Fleet KPIs */}
      <Card style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)', marginBottom: 24 }}>
        <Row gutter={[32, 16]} justify="center">
          <Col>
            <ScoreCircle score={avgOverall} label="Overall Score" />
          </Col>
          <Col>
            <ScoreCircle score={avgSafety} label="Safety Score" />
          </Col>
          <Col>
            <ScoreCircle score={avgEfficiency} label="Efficiency Score" />
          </Col>
          <Col>
            <div style={{ textAlign: 'center' }}>
              <div style={{ fontSize: 36, fontWeight: 700, color: '#667eea' }}>{scores.length}</div>
              <div style={{ fontSize: 12, color: '#666' }}>Drivers Evaluated</div>
            </div>
          </Col>
        </Row>
      </Card>

      <Row gutter={[16, 16]} style={{ marginBottom: 24 }}>
        <Col xs={24} lg={14}>
          <Card title="Driver Scores Comparison" style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}>
            <ResponsiveContainer width="100%" height={250}>
              <BarChart data={scores.slice(0, 10)} margin={{ bottom: 30 }}>
                <CartesianGrid strokeDasharray="3 3" />
                <XAxis
                  dataKey="driver.first_name"
                  tick={{ fontSize: 10 }}
                  angle={-30}
                  textAnchor="end"
                  interval={0}
                />
                <YAxis domain={[0, 100]} />
                <Tooltip />
                <Bar dataKey="overall_score" name="Overall" radius={[4, 4, 0, 0]}>
                  {scores.slice(0, 10).map((_: any, idx: number) => (
                    <Cell
                      key={idx}
                      fill={_.overall_score >= 80 ? '#52c41a' : _.overall_score >= 60 ? '#faad14' : '#ff4d4f'}
                    />
                  ))}
                </Bar>
              </BarChart>
            </ResponsiveContainer>
          </Card>
        </Col>
        <Col xs={24} lg={10}>
          <Card title="Vehicle Utilization" style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}>
            {utilization.slice(0, 5).map((v: any, idx: number) => (
              <div key={idx} style={{ marginBottom: 12 }}>
                <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: 4 }}>
                  <Text style={{ fontSize: 12 }}>{v.vehicle_name}</Text>
                  <Text style={{ fontSize: 12 }}>{v.utilization_pct?.toFixed(1)}%</Text>
                </div>
                <Progress
                  percent={v.utilization_pct || 0}
                  size="small"
                  strokeColor="#667eea"
                  showInfo={false}
                />
              </div>
            ))}
          </Card>
        </Col>
      </Row>

      <Card style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}>
        <Table
          dataSource={scores}
          columns={columns}
          rowKey="id"
          loading={isLoading}
          pagination={{ pageSize: 15 }}
          size="middle"
          title={() => <Text strong>Driver Leaderboard</Text>}
        />
      </Card>
    </div>
  )
}
