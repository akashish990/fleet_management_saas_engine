-- ============================================================
-- backfill_last_positions.sql
-- Populates vehicle_last_positions from the most recently
-- inserted telemetry row per vehicle (uses id DESC — reliable
-- regardless of device timezone).
-- Run this once after schema setup or after bulk-loading telemetry.
-- ============================================================

INSERT INTO vehicle_last_positions (
    vehicle_id, imei, latitude, longitude, altitude_m, angle_deg, speed_kmh,
    ignition, movement, gsm_signal, external_voltage_mv, battery_voltage_mv,
    odometer_m, satellites, timestamp
)
SELECT DISTINCT ON (v.id)
    v.id,
    t.imei,
    t.latitude,
    t.longitude,
    COALESCE(t.altitude_m, 0),
    COALESCE(t.heading_deg, 0),
    COALESCE(t.speed_kmh, 0),
    (t.ignition = 1),
    (t.movement = 1),
    COALESCE(t.gsm_signal, 0),
    COALESCE((t.external_voltage_v * 1000)::int, 0),
    COALESCE((t.battery_voltage_v * 1000)::int, 0),
    COALESCE(t.total_odometer_m, 0),
    COALESCE(t.satellites, 0),
    t.timestamp
FROM telemetry_data t
JOIN vehicles v ON v.imei = t.imei AND v.deleted_at IS NULL
ORDER BY v.id, t.id DESC
ON CONFLICT (vehicle_id) DO UPDATE SET
    imei                = EXCLUDED.imei,
    latitude            = EXCLUDED.latitude,
    longitude           = EXCLUDED.longitude,
    altitude_m          = EXCLUDED.altitude_m,
    angle_deg           = EXCLUDED.angle_deg,
    speed_kmh           = EXCLUDED.speed_kmh,
    ignition            = EXCLUDED.ignition,
    movement            = EXCLUDED.movement,
    gsm_signal          = EXCLUDED.gsm_signal,
    external_voltage_mv = EXCLUDED.external_voltage_mv,
    battery_voltage_mv  = EXCLUDED.battery_voltage_mv,
    odometer_m          = EXCLUDED.odometer_m,
    satellites          = EXCLUDED.satellites,
    timestamp           = EXCLUDED.timestamp;
