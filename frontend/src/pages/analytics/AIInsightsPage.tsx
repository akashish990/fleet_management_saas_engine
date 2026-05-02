import { Card, List, Typography, Tag, Button, Space, Empty, Spin, Alert } from 'antd'
import { RobotOutlined, BulbOutlined, CloseOutlined, SyncOutlined } from '@ant-design/icons'
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query'
import { aiAPI } from '../../api/endpoints'
import { message } from 'antd'
import dayjs from 'dayjs'

const { Title, Text, Paragraph } = Typography

const severityColors: Record<string, string> = {
  info: 'blue', warning: 'orange', critical: 'red',
}

const insightIcons: Record<string, string> = {
  vehicle_inactive: '🚗',
  maintenance_due: '🔧',
  harsh_driving: '⚠️',
  fuel_anomaly: '⛽',
  idle_excess: '⏱️',
  default: '💡',
}

export default function AIInsightsPage() {
  const qc = useQueryClient()

  const { data: res, isLoading } = useQuery({
    queryKey: ['ai-insights'],
    queryFn: aiAPI.getInsights,
  })

  const generateMutation = useMutation({
    mutationFn: aiAPI.generateInsights,
    onSuccess: () => {
      message.success('AI insights generated')
      qc.invalidateQueries({ queryKey: ['ai-insights'] })
    },
    onError: (err: any) => message.error(err?.response?.data?.error || 'Failed to generate insights'),
  })

  const dismissMutation = useMutation({
    mutationFn: aiAPI.dismissInsight,
    onSuccess: () => {
      qc.invalidateQueries({ queryKey: ['ai-insights'] })
    },
    onError: () => message.error('Failed to dismiss insight'),
  })

  const insights = res?.data || []

  return (
    <div>
      <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: 24 }}>
        <div>
          <Space>
            <RobotOutlined style={{ fontSize: 24, color: '#667eea' }} />
            <Title level={3} style={{ margin: 0 }}>AI Insights</Title>
          </Space>
          <Text type="secondary">AI-powered recommendations for your fleet</Text>
        </div>
        <Button
          type="primary"
          icon={<SyncOutlined spin={generateMutation.isPending} />}
          onClick={() => generateMutation.mutate()}
          loading={generateMutation.isPending}
          style={{ background: 'linear-gradient(135deg, #667eea, #764ba2)', border: 'none' }}
        >
          Generate Insights
        </Button>
      </div>

      <Alert
        message="AI-Powered Fleet Intelligence"
        description="Our AI engine analyzes your fleet data to identify patterns, anomalies, and optimization opportunities. Insights are generated based on vehicle activity, driver behavior, maintenance schedules, and historical data."
        type="info"
        showIcon
        icon={<RobotOutlined />}
        style={{ marginBottom: 24, borderRadius: 12 }}
      />

      {isLoading ? (
        <div style={{ textAlign: 'center', padding: 64 }}>
          <Spin size="large" />
        </div>
      ) : insights.length === 0 ? (
        <Card style={{ borderRadius: 12, border: 'none', boxShadow: '0 2px 8px rgba(0,0,0,0.06)' }}>
          <Empty
            image={<RobotOutlined style={{ fontSize: 64, color: '#d9d9d9' }} />}
            description="No insights available. Click 'Generate Insights' to analyze your fleet data."
          />
        </Card>
      ) : (
        <List
          dataSource={insights}
          renderItem={(item: any) => (
            <Card
              style={{
                borderRadius: 12,
                border: `1px solid ${item.severity === 'critical' ? '#ffccc7' : item.severity === 'warning' ? '#ffe7ba' : '#e6f7ff'}`,
                marginBottom: 16,
                boxShadow: '0 2px 8px rgba(0,0,0,0.04)',
              }}
            >
              <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start' }}>
                <Space align="start">
                  <div style={{
                    width: 48, height: 48, borderRadius: 12,
                    background: item.severity === 'critical' ? '#fff1f0' : item.severity === 'warning' ? '#fffbe6' : '#f0f4ff',
                    display: 'flex', alignItems: 'center', justifyContent: 'center',
                    fontSize: 24, flexShrink: 0,
                  }}>
                    {insightIcons[item.insight_type] || insightIcons.default}
                  </div>
                  <div>
                    <Space style={{ marginBottom: 4 }}>
                      <Text strong style={{ fontSize: 15 }}>{item.title}</Text>
                      <Tag color={severityColors[item.severity]}>
                        {item.severity.toUpperCase()}
                      </Tag>
                    </Space>
                    <Paragraph style={{ margin: 0, color: '#555', fontSize: 13 }}>
                      {item.description}
                    </Paragraph>
                    {item.recommendation && (
                      <div style={{
                        marginTop: 10, padding: '8px 12px',
                        background: '#f8f9ff', borderRadius: 8,
                        borderLeft: '3px solid #667eea',
                      }}>
                        <Space>
                          <BulbOutlined style={{ color: '#667eea' }} />
                          <Text style={{ fontSize: 12, color: '#667eea' }}>
                            <strong>Recommendation:</strong> {item.recommendation}
                          </Text>
                        </Space>
                      </div>
                    )}
                    <Text type="secondary" style={{ fontSize: 11, marginTop: 8, display: 'block' }}>
                      {dayjs(item.created_at).fromNow()}
                      {item.vehicle && ` • ${item.vehicle.name}`}
                      {item.driver && ` • ${item.driver.first_name} ${item.driver.last_name}`}
                    </Text>
                  </div>
                </Space>
                <Button
                  size="small"
                  type="text"
                  icon={<CloseOutlined />}
                  onClick={() => dismissMutation.mutate(item.id)}
                />
              </div>
            </Card>
          )}
        />
      )}
    </div>
  )
}
