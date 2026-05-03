-- ============================================================
-- trigger_sync_last_position.sql
-- Fires AFTER every INSERT on telemetry_data.
-- Resolves vehicle via vehicles.imei and upserts vehicle_last_positions
-- so the live map always shows the latest coordinates.
-- ============================================================

CREATE OR REPLACE FUNCTION sync_vehicle_last_position()
RETURNS TRIGGER AS $$
DECLARE
    v_vehicle_id BIGINT;
BEGIN
    SELECT id INTO v_vehicle_id
    FROM vehicles
    WHERE imei = NEW.imei AND deleted_at IS NULL
    LIMIT 1;

    IF v_vehicle_id IS NULL THEN
        RETURN NEW;
    END IF;

    INSERT INTO vehicle_last_positions (
        vehicle_id, imei, latitude, longitude, altitude_m, angle_deg, speed_kmh,
        ignition, movement, gsm_signal, external_voltage_mv, battery_voltage_mv,
        odometer_m, satellites, timestamp
    ) VALUES (
        v_vehicle_id,
        NEW.imei,
        NEW.latitude,
        NEW.longitude,
        COALESCE(NEW.altitude_m, 0),
        COALESCE(NEW.heading_deg, 0),
        COALESCE(NEW.speed_kmh, 0),
        (NEW.ignition = 1),
        (NEW.movement = 1),
        COALESCE(NEW.gsm_signal, 0),
        COALESCE((NEW.external_voltage_v * 1000)::int, 0),
        COALESCE((NEW.battery_voltage_v * 1000)::int, 0),
        COALESCE(NEW.total_odometer_m, 0),
        COALESCE(NEW.satellites, 0),
        NEW.timestamp
    )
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

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trg_sync_last_position ON telemetry_data;
CREATE TRIGGER trg_sync_last_position
AFTER INSERT ON telemetry_data
FOR EACH ROW EXECUTE FUNCTION sync_vehicle_last_position();