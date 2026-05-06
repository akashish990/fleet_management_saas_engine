# Dashboard API Development Plan

This dashboard now consumes every available Angular/React-compatible API endpoint. The remaining gaps are not UI gaps; they need backend contracts so filters and widgets can be accurate without deriving from generic reports.

## Global Filters

All dashboard APIs should accept the same filter contract:

```http
GET /api/v1/<endpoint>?period=7d&date_from=2026-04-28&date_to=2026-05-04&filter_user_id=12&vehicle_id=3&driver_id=8&group_id=2
```

Supported filters:

| Filter | Type | Required | Notes |
|---|---:|---:|---|
| `period` | `today | 7d | 30d | custom` | No | Used when explicit dates are not sent. |
| `date_from` | `YYYY-MM-DD` | No | Inclusive local-date start. |
| `date_to` | `YYYY-MM-DD` | No | Inclusive local-date end. |
| `filter_user_id` | number | No | Admin-only user scope. |
| `vehicle_id` | number | No | Vehicle drilldown. |
| `driver_id` | number | No | Driver drilldown. |
| `group_id` | number | No | Vehicle group drilldown. |

## 1. Dashboard Summary

```http
GET /api/v1/dashboard/summary
```

Response:

```json
{
  "data": {
    "stats": {
      "total_vehicles": 120,
      "online_vehicles": 86,
      "active_drivers": 64,
      "unread_alerts": 9,
      "trips_today": 42,
      "distance_today": 1840.5,
      "fuel_consumed": 312.8,
      "maintenance_due": 6
    },
    "trends": {
      "total_vehicles_trend": 2.1,
      "online_vehicles_trend": 5.4,
      "active_drivers_trend": -1.2,
      "unread_alerts_trend": 12.0,
      "distance_trend": 8.5,
      "fuel_trend": 3.4,
      "maintenance_trend": -4.2
    }
  }
}
```

## 2. Dashboard Analytics

Existing endpoint: `GET /dashboard/analytics`

Needed response shape:

```json
{
  "data": {
    "daily_stats": [
      {
        "date": "2026-05-04",
        "trips": 18,
        "distance": 420.4,
        "idle_time": 96,
        "fuel_consumed": 72.5,
        "expense_amount": 15400
      }
    ],
    "fleet_status": {
      "running": 40,
      "idle": 12,
      "stopped": 25,
      "offline": 8
    },
    "mini_stats": {
      "trips_today": 18,
      "distance_today": 420.4,
      "maintenance_due": 6
    }
  }
}
```

## 3. Top Vehicles

```http
GET /api/v1/dashboard/top-vehicles
```

Response:

```json
{
  "data": [
    {
      "vehicle_id": 3,
      "vehicle_name": "AI-Test-Car-03",
      "registration_number": "KA01AB1234",
      "distance_km": 840.5,
      "fuel_consumed_l": 68.2,
      "mileage_kmpl": 12.32,
      "trips": 22,
      "utilization_pct": 78.4
    }
  ]
}
```

Currently the UI derives this from `/reports/vehicle-summary`.

## 4. Driver Leaderboard

```http
GET /api/v1/dashboard/driver-leaderboard
```

Response:

```json
{
  "data": [
    {
      "driver_id": 8,
      "driver_name": "Ananya Gupta",
      "overall_score": 92,
      "safety_score": 95,
      "efficiency_score": 88,
      "total_trips": 21,
      "harsh_events": 0,
      "overspeed_count": 1
    }
  ]
}
```

Currently the UI uses `/reports/driver-performance`.

## 5. Active Trips

Existing endpoint used:

```http
GET /api/v1/trips?status=ongoing&page_size=8
```

Needed normalized response:

```json
{
  "data": [
    {
      "id": 101,
      "status": "ongoing",
      "vehicle": { "id": 3, "name": "Truck 03", "registration_number": "KA01AB1234" },
      "driver": { "id": 8, "first_name": "Ananya", "last_name": "Gupta" },
      "start_location": "Bengaluru",
      "end_location": "Mysore",
      "start_timestamp": "2026-05-04T10:30:00Z",
      "distance_m": 52000,
      "avg_speed_kmh": 48
    }
  ],
  "total": 1
}
```

## 6. Maintenance Dashboard

Existing endpoint used:

```http
GET /api/v1/maintenance/upcoming?days=30
```

Preferred dashboard endpoint:

```http
GET /api/v1/dashboard/maintenance-summary
```

Response:

```json
{
  "data": {
    "completed": 18,
    "in_progress": 6,
    "due_soon": 7,
    "overdue": 3,
    "upcoming": [
      {
        "id": 77,
        "vehicle_id": 3,
        "vehicle_name": "Truck 03",
        "service_type": "Oil Change",
        "due_date": "2026-05-10",
        "status": "scheduled"
      }
    ]
  }
}
```

## 7. Expense / Cost Dashboard

Existing endpoint used:

```http
GET /api/v1/expenses/summary
```

Needed response:

```json
{
  "data": {
    "total": 245600,
    "trend": 6.4,
    "currency": "INR",
    "by_category": {
      "fuel": 145600,
      "maintenance": 45200,
      "other": 54800
    },
    "series": [
      { "date": "2026-05-01", "amount": 38000 },
      { "date": "2026-05-15", "amount": 46000 },
      { "date": "2026-05-29", "amount": 55000 }
    ]
  }
}
```

## 8. Live Fleet Status

Existing endpoint used:

```http
GET /api/v1/dashboard/fleet-status
```

Needed filters:

```http
GET /api/v1/dashboard/fleet-status?filter_user_id=12&status=running&search=KA01
```

Response:

```json
{
  "data": [
    {
      "id": 3,
      "name": "Truck 03",
      "registration_number": "KA01AB1234",
      "vehicle_type": "truck",
      "status": "running",
      "latitude": 12.9716,
      "longitude": 77.5946,
      "angle_deg": 82,
      "speed_kmh": 48,
      "ignition": true,
      "movement": true,
      "gsm_signal": 80,
      "external_voltage_mv": 12000,
      "battery_voltage_mv": 4100,
      "odometer_m": 1024300,
      "satellites": 12,
      "address": "MG Road, Bengaluru",
      "last_seen": "2026-05-04T10:35:00Z",
      "driver_name": "Ananya Gupta",
      "distance_today_km": 84.2
    }
  ]
}
```
