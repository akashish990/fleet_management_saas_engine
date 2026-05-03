--
-- PostgreSQL database dump
--

\restrict qCsTUQsAbr6KEHx0cEOm60EhbD4ll872lJeNL4dbVoGWEIEla1Wl5dZG0cN0cyp

-- Dumped from database version 18.3
-- Dumped by pg_dump version 18.3

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'WIN1252';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

ALTER TABLE IF EXISTS ONLY public.vendors DROP CONSTRAINT IF EXISTS vendors_ibfk_1;
ALTER TABLE IF EXISTS ONLY public.vehicles DROP CONSTRAINT IF EXISTS vehicles_ibfk_3;
ALTER TABLE IF EXISTS ONLY public.vehicles DROP CONSTRAINT IF EXISTS vehicles_ibfk_2;
ALTER TABLE IF EXISTS ONLY public.vehicles DROP CONSTRAINT IF EXISTS vehicles_ibfk_1;
ALTER TABLE IF EXISTS ONLY public.vehicle_last_positions DROP CONSTRAINT IF EXISTS vehicle_last_positions_ibfk_1;
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS users_ibfk_1;
ALTER TABLE IF EXISTS ONLY public.user_subscriptions DROP CONSTRAINT IF EXISTS user_subscriptions_ibfk_2;
ALTER TABLE IF EXISTS ONLY public.user_subscriptions DROP CONSTRAINT IF EXISTS user_subscriptions_ibfk_1;
ALTER TABLE IF EXISTS ONLY public.user_sessions DROP CONSTRAINT IF EXISTS user_sessions_ibfk_1;
ALTER TABLE IF EXISTS ONLY public.trips DROP CONSTRAINT IF EXISTS trips_ibfk_3;
ALTER TABLE IF EXISTS ONLY public.trips DROP CONSTRAINT IF EXISTS trips_ibfk_2;
ALTER TABLE IF EXISTS ONLY public.trips DROP CONSTRAINT IF EXISTS trips_ibfk_1;
ALTER TABLE IF EXISTS ONLY public.support_tickets DROP CONSTRAINT IF EXISTS support_tickets_ibfk_2;
ALTER TABLE IF EXISTS ONLY public.support_tickets DROP CONSTRAINT IF EXISTS support_tickets_ibfk_1;
ALTER TABLE IF EXISTS ONLY public.support_ticket_replies DROP CONSTRAINT IF EXISTS support_ticket_replies_ibfk_2;
ALTER TABLE IF EXISTS ONLY public.support_ticket_replies DROP CONSTRAINT IF EXISTS support_ticket_replies_ibfk_1;
ALTER TABLE IF EXISTS ONLY public.saved_reports DROP CONSTRAINT IF EXISTS saved_reports_ibfk_1;
ALTER TABLE IF EXISTS ONLY public.role_permissions DROP CONSTRAINT IF EXISTS role_permissions_ibfk_2;
ALTER TABLE IF EXISTS ONLY public.role_permissions DROP CONSTRAINT IF EXISTS role_permissions_ibfk_1;
ALTER TABLE IF EXISTS ONLY public.maintenance_schedules DROP CONSTRAINT IF EXISTS maintenance_schedules_ibfk_2;
ALTER TABLE IF EXISTS ONLY public.maintenance_schedules DROP CONSTRAINT IF EXISTS maintenance_schedules_ibfk_1;
ALTER TABLE IF EXISTS ONLY public.maintenance_records DROP CONSTRAINT IF EXISTS maintenance_records_ibfk_4;
ALTER TABLE IF EXISTS ONLY public.maintenance_records DROP CONSTRAINT IF EXISTS maintenance_records_ibfk_3;
ALTER TABLE IF EXISTS ONLY public.maintenance_records DROP CONSTRAINT IF EXISTS maintenance_records_ibfk_2;
ALTER TABLE IF EXISTS ONLY public.maintenance_records DROP CONSTRAINT IF EXISTS maintenance_records_ibfk_1;
ALTER TABLE IF EXISTS ONLY public.geofences DROP CONSTRAINT IF EXISTS geofences_ibfk_1;
ALTER TABLE IF EXISTS ONLY public.geofence_vehicle_assignments DROP CONSTRAINT IF EXISTS geofence_vehicle_assignments_ibfk_2;
ALTER TABLE IF EXISTS ONLY public.geofence_vehicle_assignments DROP CONSTRAINT IF EXISTS geofence_vehicle_assignments_ibfk_1;
ALTER TABLE IF EXISTS ONLY public.geofence_events DROP CONSTRAINT IF EXISTS geofence_events_ibfk_2;
ALTER TABLE IF EXISTS ONLY public.geofence_events DROP CONSTRAINT IF EXISTS geofence_events_ibfk_1;
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS fk_users_role;
ALTER TABLE IF EXISTS ONLY public.user_subscriptions DROP CONSTRAINT IF EXISTS fk_user_subscriptions_user;
ALTER TABLE IF EXISTS ONLY public.user_subscriptions DROP CONSTRAINT IF EXISTS fk_user_subscriptions_plan;
ALTER TABLE IF EXISTS ONLY public.user_subscriptions DROP CONSTRAINT IF EXISTS fk_user_subscriptions_assigned_by_user;
ALTER TABLE IF EXISTS ONLY public.subscription_payments DROP CONSTRAINT IF EXISTS fk_subscription_payments_user;
ALTER TABLE IF EXISTS ONLY public.subscription_payments DROP CONSTRAINT IF EXISTS fk_subscription_payments_plan;
ALTER TABLE IF EXISTS ONLY public.subscription_payments DROP CONSTRAINT IF EXISTS fk_subscription_payments_confirmed_by_user;
ALTER TABLE IF EXISTS ONLY public.expenses DROP CONSTRAINT IF EXISTS expenses_ibfk_5;
ALTER TABLE IF EXISTS ONLY public.expenses DROP CONSTRAINT IF EXISTS expenses_ibfk_4;
ALTER TABLE IF EXISTS ONLY public.expenses DROP CONSTRAINT IF EXISTS expenses_ibfk_3;
ALTER TABLE IF EXISTS ONLY public.expenses DROP CONSTRAINT IF EXISTS expenses_ibfk_2;
ALTER TABLE IF EXISTS ONLY public.expenses DROP CONSTRAINT IF EXISTS expenses_ibfk_1;
ALTER TABLE IF EXISTS ONLY public.drivers DROP CONSTRAINT IF EXISTS drivers_ibfk_1;
ALTER TABLE IF EXISTS ONLY public.driver_vehicle_assignments DROP CONSTRAINT IF EXISTS driver_vehicle_assignments_ibfk_2;
ALTER TABLE IF EXISTS ONLY public.driver_vehicle_assignments DROP CONSTRAINT IF EXISTS driver_vehicle_assignments_ibfk_1;
ALTER TABLE IF EXISTS ONLY public.driver_performance_scores DROP CONSTRAINT IF EXISTS driver_performance_scores_ibfk_2;
ALTER TABLE IF EXISTS ONLY public.driver_performance_scores DROP CONSTRAINT IF EXISTS driver_performance_scores_ibfk_1;
ALTER TABLE IF EXISTS ONLY public.documents DROP CONSTRAINT IF EXISTS documents_ibfk_1;
ALTER TABLE IF EXISTS ONLY public.devices DROP CONSTRAINT IF EXISTS devices_ibfk_1;
ALTER TABLE IF EXISTS ONLY public.alert_rules DROP CONSTRAINT IF EXISTS alert_rules_ibfk_2;
ALTER TABLE IF EXISTS ONLY public.alert_rules DROP CONSTRAINT IF EXISTS alert_rules_ibfk_1;
ALTER TABLE IF EXISTS ONLY public.alert_notifications DROP CONSTRAINT IF EXISTS alert_notifications_ibfk_2;
ALTER TABLE IF EXISTS ONLY public.alert_notifications DROP CONSTRAINT IF EXISTS alert_notifications_ibfk_1;
ALTER TABLE IF EXISTS ONLY public.ai_insights DROP CONSTRAINT IF EXISTS ai_insights_ibfk_3;
ALTER TABLE IF EXISTS ONLY public.ai_insights DROP CONSTRAINT IF EXISTS ai_insights_ibfk_2;
ALTER TABLE IF EXISTS ONLY public.ai_insights DROP CONSTRAINT IF EXISTS ai_insights_ibfk_1;
DROP TRIGGER IF EXISTS vendors_set_updated_at ON public.vendors;
DROP TRIGGER IF EXISTS vehicles_set_updated_at ON public.vehicles;
DROP TRIGGER IF EXISTS vehicle_last_positions_set_updated_at ON public.vehicle_last_positions;
DROP TRIGGER IF EXISTS trips_set_updated_at ON public.trips;
DROP TRIGGER IF EXISTS trg_sync_last_position ON public.telemetry_data;
DROP TRIGGER IF EXISTS support_tickets_set_updated_at ON public.support_tickets;
DROP TRIGGER IF EXISTS saved_reports_set_updated_at ON public.saved_reports;
DROP TRIGGER IF EXISTS maintenance_schedules_set_updated_at ON public.maintenance_schedules;
DROP TRIGGER IF EXISTS maintenance_records_set_updated_at ON public.maintenance_records;
DROP TRIGGER IF EXISTS geofences_set_updated_at ON public.geofences;
DROP TRIGGER IF EXISTS expenses_set_updated_at ON public.expenses;
DROP TRIGGER IF EXISTS drivers_set_updated_at ON public.drivers;
DROP TRIGGER IF EXISTS documents_set_updated_at ON public.documents;
DROP TRIGGER IF EXISTS devices_set_updated_at ON public.devices;
DROP TRIGGER IF EXISTS alert_rules_set_updated_at ON public.alert_rules;
DROP INDEX IF EXISTS public.vendors_created_by;
DROP INDEX IF EXISTS public.vehicles_vendor_id;
DROP INDEX IF EXISTS public.vehicles_uuid;
DROP INDEX IF EXISTS public.vehicles_idx_user_id;
DROP INDEX IF EXISTS public.vehicles_idx_registration;
DROP INDEX IF EXISTS public.vehicles_idx_device_id;
DROP INDEX IF EXISTS public.vehicles_idx_deleted_at;
DROP INDEX IF EXISTS public.vehicle_groups_idx_vehicle_groups_uuid;
DROP INDEX IF EXISTS public.vehicle_groups_idx_vehicle_groups_deleted_at;
DROP INDEX IF EXISTS public.vehicle_group_assignments_idx_vehicle_group_assignment_d7d692ac;
DROP INDEX IF EXISTS public.vehicle_group_assignments_idx_vehicle_group_assignment_c29b64df;
DROP INDEX IF EXISTS public.users_uuid_2;
DROP INDEX IF EXISTS public.users_uuid;
DROP INDEX IF EXISTS public.users_idx_uuid;
DROP INDEX IF EXISTS public.users_idx_users_uuid;
DROP INDEX IF EXISTS public.users_idx_users_email;
DROP INDEX IF EXISTS public.users_idx_users_deleted_at;
DROP INDEX IF EXISTS public.users_idx_email;
DROP INDEX IF EXISTS public.users_idx_deleted_at;
DROP INDEX IF EXISTS public.users_fk_users_role;
DROP INDEX IF EXISTS public.users_email;
DROP INDEX IF EXISTS public.user_subscriptions_fk_user_subscriptions_user;
DROP INDEX IF EXISTS public.user_subscriptions_fk_user_subscriptions_plan;
DROP INDEX IF EXISTS public.user_subscriptions_fk_user_subscriptions_assigned_by_user;
DROP INDEX IF EXISTS public.user_sessions_idx_user_id;
DROP INDEX IF EXISTS public.user_sessions_idx_token_hash;
DROP INDEX IF EXISTS public.trips_uuid;
DROP INDEX IF EXISTS public.trips_user_id;
DROP INDEX IF EXISTS public.trips_idx_vehicle_ts;
DROP INDEX IF EXISTS public.trips_idx_status;
DROP INDEX IF EXISTS public.trips_idx_driver;
DROP INDEX IF EXISTS public.support_tickets_uuid;
DROP INDEX IF EXISTS public.support_tickets_idx_user;
DROP INDEX IF EXISTS public.support_tickets_idx_status;
DROP INDEX IF EXISTS public.support_tickets_assigned_to;
DROP INDEX IF EXISTS public.support_ticket_replies_user_id;
DROP INDEX IF EXISTS public.support_ticket_replies_ticket_id;
DROP INDEX IF EXISTS public.subscription_payments_idx_subscription_payments_user_id;
DROP INDEX IF EXISTS public.subscription_payments_fk_subscription_payments_plan;
DROP INDEX IF EXISTS public.subscription_payments_fk_subscription_payments_confirm_3298a399;
DROP INDEX IF EXISTS public.saved_reports_user_id;
DROP INDEX IF EXISTS public.roles_name;
DROP INDEX IF EXISTS public.roles_idx_roles_name;
DROP INDEX IF EXISTS public.role_permissions_permission_id;
DROP INDEX IF EXISTS public.report_history_idx_report_history_user_id;
DROP INDEX IF EXISTS public.permissions_uk_module_action;
DROP INDEX IF EXISTS public.maintenance_schedules_vehicle_id;
DROP INDEX IF EXISTS public.maintenance_schedules_maintenance_type_id;
DROP INDEX IF EXISTS public.maintenance_records_vendor_id;
DROP INDEX IF EXISTS public.maintenance_records_maintenance_type_id;
DROP INDEX IF EXISTS public.maintenance_records_idx_vehicle;
DROP INDEX IF EXISTS public.maintenance_records_idx_service_date;
DROP INDEX IF EXISTS public.maintenance_records_created_by;
DROP INDEX IF EXISTS public.idx_vehicles_imei;
DROP INDEX IF EXISTS public.idx_telemetry_data_timestamp;
DROP INDEX IF EXISTS public.idx_telemetry_data_received;
DROP INDEX IF EXISTS public.idx_telemetry_data_imei_timestamp;
DROP INDEX IF EXISTS public.idx_telemetry_data_imei;
DROP INDEX IF EXISTS public.geofences_uuid;
DROP INDEX IF EXISTS public.geofences_idx_user_id;
DROP INDEX IF EXISTS public.geofence_vehicle_assignments_vehicle_id;
DROP INDEX IF EXISTS public.geofence_vehicle_assignments_uk_geofence_vehicle;
DROP INDEX IF EXISTS public.geofence_events_idx_vehicle_ts;
DROP INDEX IF EXISTS public.geofence_events_geofence_id;
DROP INDEX IF EXISTS public.expenses_vendor_id;
DROP INDEX IF EXISTS public.expenses_idx_vehicle;
DROP INDEX IF EXISTS public.expenses_idx_user;
DROP INDEX IF EXISTS public.expenses_idx_date;
DROP INDEX IF EXISTS public.expenses_driver_id;
DROP INDEX IF EXISTS public.expenses_category_id;
DROP INDEX IF EXISTS public.drivers_uuid;
DROP INDEX IF EXISTS public.drivers_idx_user_id;
DROP INDEX IF EXISTS public.drivers_idx_ibutton;
DROP INDEX IF EXISTS public.drivers_idx_deleted_at;
DROP INDEX IF EXISTS public.driver_vehicle_assignments_idx_vehicle;
DROP INDEX IF EXISTS public.driver_vehicle_assignments_idx_driver;
DROP INDEX IF EXISTS public.driver_performance_scores_vehicle_id;
DROP INDEX IF EXISTS public.driver_performance_scores_idx_driver_period;
DROP INDEX IF EXISTS public.documents_user_id;
DROP INDEX IF EXISTS public.documents_idx_expiry;
DROP INDEX IF EXISTS public.documents_idx_entity;
DROP INDEX IF EXISTS public.devices_imei;
DROP INDEX IF EXISTS public.devices_idx_imei;
DROP INDEX IF EXISTS public.devices_assigned_user_id;
DROP INDEX IF EXISTS public.audit_logs_idx_user;
DROP INDEX IF EXISTS public.audit_logs_idx_entity;
DROP INDEX IF EXISTS public.audit_logs_idx_created;
DROP INDEX IF EXISTS public.alert_rules_user_id;
DROP INDEX IF EXISTS public.alert_rules_geofence_id;
DROP INDEX IF EXISTS public.alert_notifications_idx_vehicle;
DROP INDEX IF EXISTS public.alert_notifications_idx_triggered_at;
DROP INDEX IF EXISTS public.alert_notifications_idx_is_read;
DROP INDEX IF EXISTS public.alert_notifications_alert_rule_id;
DROP INDEX IF EXISTS public.ai_insights_vehicle_id;
DROP INDEX IF EXISTS public.ai_insights_idx_user;
DROP INDEX IF EXISTS public.ai_insights_idx_created;
DROP INDEX IF EXISTS public.ai_insights_driver_id;
ALTER TABLE IF EXISTS ONLY public.vendors DROP CONSTRAINT IF EXISTS vendors_pkey;
ALTER TABLE IF EXISTS ONLY public.vehicles DROP CONSTRAINT IF EXISTS vehicles_pkey;
ALTER TABLE IF EXISTS ONLY public.vehicle_last_positions DROP CONSTRAINT IF EXISTS vehicle_last_positions_pkey;
ALTER TABLE IF EXISTS ONLY public.vehicle_groups DROP CONSTRAINT IF EXISTS vehicle_groups_pkey;
ALTER TABLE IF EXISTS ONLY public.vehicle_group_assignments DROP CONSTRAINT IF EXISTS vehicle_group_assignments_pkey;
ALTER TABLE IF EXISTS ONLY public.users DROP CONSTRAINT IF EXISTS users_pkey;
ALTER TABLE IF EXISTS ONLY public.user_subscriptions DROP CONSTRAINT IF EXISTS user_subscriptions_pkey;
ALTER TABLE IF EXISTS ONLY public.user_sessions DROP CONSTRAINT IF EXISTS user_sessions_pkey;
ALTER TABLE IF EXISTS ONLY public.telemetry_data DROP CONSTRAINT IF EXISTS uq_telemetry_data_imei_timestamp;
ALTER TABLE IF EXISTS ONLY public.trips DROP CONSTRAINT IF EXISTS trips_pkey;
ALTER TABLE IF EXISTS ONLY public.telemetry_data DROP CONSTRAINT IF EXISTS telemetry_data_pkey;
ALTER TABLE IF EXISTS ONLY public.support_tickets DROP CONSTRAINT IF EXISTS support_tickets_pkey;
ALTER TABLE IF EXISTS ONLY public.support_ticket_replies DROP CONSTRAINT IF EXISTS support_ticket_replies_pkey;
ALTER TABLE IF EXISTS ONLY public.subscription_plans DROP CONSTRAINT IF EXISTS subscription_plans_pkey;
ALTER TABLE IF EXISTS ONLY public.subscription_payments DROP CONSTRAINT IF EXISTS subscription_payments_pkey;
ALTER TABLE IF EXISTS ONLY public.saved_reports DROP CONSTRAINT IF EXISTS saved_reports_pkey;
ALTER TABLE IF EXISTS ONLY public.roles DROP CONSTRAINT IF EXISTS roles_pkey;
ALTER TABLE IF EXISTS ONLY public.role_permissions DROP CONSTRAINT IF EXISTS role_permissions_pkey;
ALTER TABLE IF EXISTS ONLY public.report_history DROP CONSTRAINT IF EXISTS report_history_pkey;
ALTER TABLE IF EXISTS ONLY public.permissions DROP CONSTRAINT IF EXISTS permissions_pkey;
ALTER TABLE IF EXISTS ONLY public.maintenance_types DROP CONSTRAINT IF EXISTS maintenance_types_pkey;
ALTER TABLE IF EXISTS ONLY public.maintenance_schedules DROP CONSTRAINT IF EXISTS maintenance_schedules_pkey;
ALTER TABLE IF EXISTS ONLY public.maintenance_records DROP CONSTRAINT IF EXISTS maintenance_records_pkey;
ALTER TABLE IF EXISTS ONLY public.geofences DROP CONSTRAINT IF EXISTS geofences_pkey;
ALTER TABLE IF EXISTS ONLY public.geofence_vehicle_assignments DROP CONSTRAINT IF EXISTS geofence_vehicle_assignments_pkey;
ALTER TABLE IF EXISTS ONLY public.geofence_events DROP CONSTRAINT IF EXISTS geofence_events_pkey;
ALTER TABLE IF EXISTS ONLY public.expenses DROP CONSTRAINT IF EXISTS expenses_pkey;
ALTER TABLE IF EXISTS ONLY public.expense_categories DROP CONSTRAINT IF EXISTS expense_categories_pkey;
ALTER TABLE IF EXISTS ONLY public.drivers DROP CONSTRAINT IF EXISTS drivers_pkey;
ALTER TABLE IF EXISTS ONLY public.driver_vehicle_assignments DROP CONSTRAINT IF EXISTS driver_vehicle_assignments_pkey;
ALTER TABLE IF EXISTS ONLY public.driver_performance_scores DROP CONSTRAINT IF EXISTS driver_performance_scores_pkey;
ALTER TABLE IF EXISTS ONLY public.documents DROP CONSTRAINT IF EXISTS documents_pkey;
ALTER TABLE IF EXISTS ONLY public.devices DROP CONSTRAINT IF EXISTS devices_pkey;
ALTER TABLE IF EXISTS ONLY public.audit_logs DROP CONSTRAINT IF EXISTS audit_logs_pkey;
ALTER TABLE IF EXISTS ONLY public.alert_rules DROP CONSTRAINT IF EXISTS alert_rules_pkey;
ALTER TABLE IF EXISTS ONLY public.alert_notifications DROP CONSTRAINT IF EXISTS alert_notifications_pkey;
ALTER TABLE IF EXISTS ONLY public.ai_insights DROP CONSTRAINT IF EXISTS ai_insights_pkey;
ALTER TABLE IF EXISTS public.telemetry_data ALTER COLUMN id DROP DEFAULT;
DROP TABLE IF EXISTS public.vendors;
DROP TABLE IF EXISTS public.vehicles;
DROP TABLE IF EXISTS public.vehicle_last_positions;
DROP TABLE IF EXISTS public.vehicle_groups;
DROP TABLE IF EXISTS public.vehicle_group_assignments;
DROP TABLE IF EXISTS public.users;
DROP TABLE IF EXISTS public.user_subscriptions;
DROP TABLE IF EXISTS public.user_sessions;
DROP TABLE IF EXISTS public.trips;
DROP SEQUENCE IF EXISTS public.telemetry_data_id_seq;
DROP TABLE IF EXISTS public.telemetry_data;
DROP TABLE IF EXISTS public.support_tickets;
DROP TABLE IF EXISTS public.support_ticket_replies;
DROP TABLE IF EXISTS public.subscription_plans;
DROP TABLE IF EXISTS public.subscription_payments;
DROP TABLE IF EXISTS public.saved_reports;
DROP TABLE IF EXISTS public.roles;
DROP TABLE IF EXISTS public.role_permissions;
DROP TABLE IF EXISTS public.report_history;
DROP TABLE IF EXISTS public.permissions;
DROP TABLE IF EXISTS public.maintenance_types;
DROP TABLE IF EXISTS public.maintenance_schedules;
DROP TABLE IF EXISTS public.maintenance_records;
DROP TABLE IF EXISTS public.geofences;
DROP TABLE IF EXISTS public.geofence_vehicle_assignments;
DROP TABLE IF EXISTS public.geofence_events;
DROP TABLE IF EXISTS public.expenses;
DROP TABLE IF EXISTS public.expense_categories;
DROP TABLE IF EXISTS public.drivers;
DROP TABLE IF EXISTS public.driver_vehicle_assignments;
DROP TABLE IF EXISTS public.driver_performance_scores;
DROP TABLE IF EXISTS public.documents;
DROP TABLE IF EXISTS public.devices;
DROP TABLE IF EXISTS public.audit_logs;
DROP TABLE IF EXISTS public.alert_rules;
DROP TABLE IF EXISTS public.alert_notifications;
DROP TABLE IF EXISTS public.ai_insights;
DROP FUNCTION IF EXISTS public.sync_vehicle_last_position();
DROP FUNCTION IF EXISTS public.set_updated_at();
DROP TYPE IF EXISTS public.vendors_vendor_type_enum;
DROP TYPE IF EXISTS public.vehicles_vehicle_type_enum;
DROP TYPE IF EXISTS public.vehicles_status_enum;
DROP TYPE IF EXISTS public.vehicles_fuel_type_enum;
DROP TYPE IF EXISTS public.user_subscriptions_status_enum;
DROP TYPE IF EXISTS public.user_subscriptions_billing_cycle_enum;
DROP TYPE IF EXISTS public.trips_trip_type_enum;
DROP TYPE IF EXISTS public.trips_status_enum;
DROP TYPE IF EXISTS public.support_tickets_status_enum;
DROP TYPE IF EXISTS public.support_tickets_priority_enum;
DROP TYPE IF EXISTS public.support_tickets_category_enum;
DROP TYPE IF EXISTS public.saved_reports_report_type_enum;
DROP TYPE IF EXISTS public.maintenance_records_status_enum;
DROP TYPE IF EXISTS public.geofences_shape_type_enum;
DROP TYPE IF EXISTS public.geofence_events_event_type_enum;
DROP TYPE IF EXISTS public.expenses_payment_method_enum;
DROP TYPE IF EXISTS public.drivers_status_enum;
DROP TYPE IF EXISTS public.driver_performance_scores_period_type_enum;
DROP TYPE IF EXISTS public.documents_entity_type_enum;
DROP TYPE IF EXISTS public.alert_rules_alert_type_enum;
DROP TYPE IF EXISTS public.alert_notifications_severity_enum;
DROP TYPE IF EXISTS public.ai_insights_severity_enum;
DROP EXTENSION IF EXISTS pgcrypto;
--
-- Name: pgcrypto; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA public;


--
-- Name: EXTENSION pgcrypto; Type: COMMENT; Schema: -; Owner: -
--

COMMENT ON EXTENSION pgcrypto IS 'cryptographic functions';


--
-- Name: ai_insights_severity_enum; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.ai_insights_severity_enum AS ENUM (
    'info',
    'warning',
    'critical'
);


--
-- Name: alert_notifications_severity_enum; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.alert_notifications_severity_enum AS ENUM (
    'info',
    'warning',
    'critical'
);


--
-- Name: alert_rules_alert_type_enum; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.alert_rules_alert_type_enum AS ENUM (
    'overspeed',
    'ignition_on',
    'ignition_off',
    'geofence_enter',
    'geofence_exit',
    'idle',
    'harsh_brake',
    'harsh_accel',
    'low_battery',
    'low_fuel',
    'maintenance_due',
    'insurance_expiry',
    'license_expiry',
    'no_gps',
    'sos',
    'temperature',
    'door_open',
    'custom'
);


--
-- Name: documents_entity_type_enum; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.documents_entity_type_enum AS ENUM (
    'vehicle',
    'driver',
    'vendor',
    'company'
);


--
-- Name: driver_performance_scores_period_type_enum; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.driver_performance_scores_period_type_enum AS ENUM (
    'daily',
    'weekly',
    'monthly'
);


--
-- Name: drivers_status_enum; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.drivers_status_enum AS ENUM (
    'active',
    'inactive',
    'on_leave',
    'terminated'
);


--
-- Name: expenses_payment_method_enum; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.expenses_payment_method_enum AS ENUM (
    'cash',
    'card',
    'bank_transfer',
    'other'
);


--
-- Name: geofence_events_event_type_enum; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.geofence_events_event_type_enum AS ENUM (
    'enter',
    'exit'
);


--
-- Name: geofences_shape_type_enum; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.geofences_shape_type_enum AS ENUM (
    'circle',
    'polygon',
    'rectangle'
);


--
-- Name: maintenance_records_status_enum; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.maintenance_records_status_enum AS ENUM (
    'scheduled',
    'in_progress',
    'completed',
    'cancelled'
);


--
-- Name: saved_reports_report_type_enum; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.saved_reports_report_type_enum AS ENUM (
    'trip',
    'fuel',
    'maintenance',
    'driver_performance',
    'geofence',
    'alert',
    'expense',
    'vehicle_utilization',
    'custom'
);


--
-- Name: support_tickets_category_enum; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.support_tickets_category_enum AS ENUM (
    'technical',
    'billing',
    'account',
    'feature_request',
    'bug',
    'other'
);


--
-- Name: support_tickets_priority_enum; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.support_tickets_priority_enum AS ENUM (
    'low',
    'medium',
    'high',
    'urgent'
);


--
-- Name: support_tickets_status_enum; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.support_tickets_status_enum AS ENUM (
    'open',
    'in_progress',
    'waiting',
    'resolved',
    'closed'
);


--
-- Name: trips_status_enum; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.trips_status_enum AS ENUM (
    'ongoing',
    'completed',
    'cancelled'
);


--
-- Name: trips_trip_type_enum; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.trips_trip_type_enum AS ENUM (
    'automatic',
    'manual'
);


--
-- Name: user_subscriptions_billing_cycle_enum; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.user_subscriptions_billing_cycle_enum AS ENUM (
    'monthly',
    'yearly'
);


--
-- Name: user_subscriptions_status_enum; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.user_subscriptions_status_enum AS ENUM (
    'active',
    'cancelled',
    'expired',
    'trial',
    'pending_payment'
);


--
-- Name: vehicles_fuel_type_enum; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.vehicles_fuel_type_enum AS ENUM (
    'petrol',
    'diesel',
    'electric',
    'hybrid',
    'cng',
    'lpg'
);


--
-- Name: vehicles_status_enum; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.vehicles_status_enum AS ENUM (
    'active',
    'inactive',
    'maintenance',
    'decommissioned'
);


--
-- Name: vehicles_vehicle_type_enum; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.vehicles_vehicle_type_enum AS ENUM (
    'car',
    'truck',
    'bus',
    'motorcycle',
    'van',
    'trailer',
    'other'
);


--
-- Name: vendors_vendor_type_enum; Type: TYPE; Schema: public; Owner: -
--

CREATE TYPE public.vendors_vendor_type_enum AS ENUM (
    'fuel',
    'maintenance',
    'insurance',
    'leasing',
    'other'
);


--
-- Name: set_updated_at(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.set_updated_at() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  NEW.updated_at = CURRENT_TIMESTAMP;
  RETURN NEW;
END;
$$;


--
-- Name: sync_vehicle_last_position(); Type: FUNCTION; Schema: public; Owner: -
--

CREATE FUNCTION public.sync_vehicle_last_position() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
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
$$;


SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: ai_insights; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.ai_insights (
    id bigint NOT NULL,
    user_id bigint,
    vehicle_id bigint,
    driver_id bigint,
    insight_type character varying(100) NOT NULL,
    title character varying(300) NOT NULL,
    description text NOT NULL,
    severity public.ai_insights_severity_enum DEFAULT 'info'::public.ai_insights_severity_enum,
    recommendation text,
    is_dismissed boolean DEFAULT false,
    expires_at timestamp without time zone,
    metadata jsonb,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: ai_insights_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.ai_insights ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.ai_insights_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: alert_notifications; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.alert_notifications (
    id bigint NOT NULL,
    alert_rule_id bigint,
    vehicle_id bigint,
    driver_id bigint,
    alert_type character varying(100) NOT NULL,
    severity public.alert_notifications_severity_enum DEFAULT 'warning'::public.alert_notifications_severity_enum,
    title character varying(300) NOT NULL,
    message text NOT NULL,
    latitude numeric(10,7),
    longitude numeric(11,7),
    value numeric(10,2),
    unit character varying(20),
    is_read boolean DEFAULT false,
    acknowledged_at timestamp without time zone,
    acknowledged_by bigint,
    triggered_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: alert_notifications_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.alert_notifications ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.alert_notifications_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: alert_rules; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.alert_rules (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    name character varying(200) NOT NULL,
    alert_type public.alert_rules_alert_type_enum NOT NULL,
    threshold_value numeric(10,2),
    threshold_unit character varying(20),
    vehicle_ids jsonb,
    geofence_id bigint,
    notify_email boolean DEFAULT true,
    notify_sms boolean DEFAULT false,
    notify_push boolean DEFAULT true,
    notification_emails jsonb,
    cooldown_minutes integer DEFAULT 5,
    is_active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: alert_rules_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.alert_rules ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.alert_rules_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: audit_logs; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.audit_logs (
    id bigint NOT NULL,
    user_id bigint,
    action character varying(200) NOT NULL,
    entity_type character varying(100),
    entity_id bigint,
    old_values jsonb,
    new_values jsonb,
    ip_address character varying(45),
    user_agent character varying(500),
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: audit_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.audit_logs ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.audit_logs_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: devices; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.devices (
    id bigint NOT NULL,
    imei character varying(20) NOT NULL,
    codec character varying(20) DEFAULT 'codec8e'::character varying,
    name character varying(200),
    model character varying(100),
    firmware_version character varying(50),
    sim_number character varying(20),
    is_active boolean DEFAULT true,
    last_seen_at timestamp without time zone,
    assigned_user_id bigint,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: devices_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.devices ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.devices_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: documents; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.documents (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    entity_type public.documents_entity_type_enum NOT NULL,
    entity_id bigint NOT NULL,
    document_type character varying(100) NOT NULL,
    name character varying(300) NOT NULL,
    file_url character varying(500) NOT NULL,
    file_size_bytes bigint,
    mime_type character varying(100),
    issue_date date,
    expiry_date date,
    document_number character varying(100),
    notes text,
    is_active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: documents_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.documents ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.documents_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: driver_performance_scores; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.driver_performance_scores (
    id bigint NOT NULL,
    driver_id bigint NOT NULL,
    vehicle_id bigint,
    period_start date NOT NULL,
    period_end date NOT NULL,
    period_type public.driver_performance_scores_period_type_enum DEFAULT 'monthly'::public.driver_performance_scores_period_type_enum,
    total_trips integer DEFAULT 0,
    total_distance_m bigint DEFAULT 0,
    total_duration_s bigint DEFAULT 0,
    overspeed_count integer DEFAULT 0,
    harsh_brake_count integer DEFAULT 0,
    harsh_accel_count integer DEFAULT 0,
    idle_time_s integer DEFAULT 0,
    fuel_consumed_l numeric(10,2),
    safety_score numeric(5,2) DEFAULT 100.00,
    efficiency_score numeric(5,2) DEFAULT 100.00,
    overall_score numeric(5,2) DEFAULT 100.00,
    rank integer,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: driver_performance_scores_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.driver_performance_scores ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.driver_performance_scores_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: driver_vehicle_assignments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.driver_vehicle_assignments (
    id bigint NOT NULL,
    driver_id bigint NOT NULL,
    vehicle_id bigint NOT NULL,
    assigned_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    unassigned_at timestamp without time zone,
    is_active boolean DEFAULT true,
    created_by bigint
);


--
-- Name: driver_vehicle_assignments_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.driver_vehicle_assignments ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.driver_vehicle_assignments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: drivers; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.drivers (
    id bigint NOT NULL,
    uuid character varying(36) DEFAULT (gen_random_uuid())::text NOT NULL,
    user_id bigint NOT NULL,
    first_name character varying(100) NOT NULL,
    last_name character varying(100) NOT NULL,
    email character varying(255),
    phone character varying(20),
    avatar_url character varying(500),
    license_number character varying(100),
    license_type character varying(50),
    license_expiry date,
    date_of_birth date,
    address text,
    city character varying(100),
    state character varying(100),
    country character varying(100),
    ibutton_id character varying(50),
    rfid_tag character varying(50),
    employee_id character varying(50),
    joining_date date,
    status public.drivers_status_enum DEFAULT 'active'::public.drivers_status_enum,
    performance_score numeric(5,2) DEFAULT 0.00,
    notes text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    deleted_at timestamp without time zone
);


--
-- Name: drivers_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.drivers ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.drivers_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: expense_categories; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.expense_categories (
    id bigint NOT NULL,
    name character varying(100) NOT NULL,
    icon character varying(50),
    color character varying(20),
    is_active boolean DEFAULT true
);


--
-- Name: expense_categories_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.expense_categories ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.expense_categories_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: expenses; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.expenses (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    vehicle_id bigint,
    driver_id bigint,
    vendor_id bigint,
    category_id bigint,
    title character varying(300) NOT NULL,
    description text,
    amount numeric(12,2) NOT NULL,
    currency character varying(3) DEFAULT 'USD'::character varying,
    expense_date date NOT NULL,
    payment_method public.expenses_payment_method_enum DEFAULT 'cash'::public.expenses_payment_method_enum,
    receipt_url character varying(500),
    attachment_urls jsonb,
    is_approved boolean DEFAULT false,
    approved_by bigint,
    approved_at timestamp without time zone,
    notes text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: expenses_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.expenses ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.expenses_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: geofence_events; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.geofence_events (
    id bigint NOT NULL,
    geofence_id bigint NOT NULL,
    vehicle_id bigint NOT NULL,
    event_type public.geofence_events_event_type_enum NOT NULL,
    latitude double precision,
    longitude double precision,
    "timestamp" timestamp without time zone NOT NULL,
    created_at timestamp without time zone
);


--
-- Name: geofence_events_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.geofence_events ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.geofence_events_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: geofence_vehicle_assignments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.geofence_vehicle_assignments (
    id bigint NOT NULL,
    geofence_id bigint NOT NULL,
    vehicle_id bigint NOT NULL,
    alert_on_enter boolean DEFAULT true,
    alert_on_exit boolean DEFAULT true,
    assigned_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: geofence_vehicle_assignments_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.geofence_vehicle_assignments ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.geofence_vehicle_assignments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: geofences; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.geofences (
    id bigint NOT NULL,
    uuid character varying(36) DEFAULT (gen_random_uuid())::text NOT NULL,
    user_id bigint NOT NULL,
    name character varying(200) NOT NULL,
    description text,
    shape_type public.geofences_shape_type_enum NOT NULL,
    center_lat numeric(10,7),
    center_lng numeric(11,7),
    radius_m numeric(10,2),
    coordinates jsonb,
    color character varying(20) DEFAULT '#FF5733'::character varying,
    is_active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    deleted_at timestamp without time zone
);


--
-- Name: geofences_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.geofences ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.geofences_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: maintenance_records; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.maintenance_records (
    id bigint NOT NULL,
    vehicle_id bigint NOT NULL,
    maintenance_type_id bigint,
    vendor_id bigint,
    title character varying(300) NOT NULL,
    description text,
    service_date date NOT NULL,
    next_service_date date,
    next_service_odometer_m bigint,
    odometer_at_service bigint,
    cost numeric(12,2),
    currency character varying(3) DEFAULT 'USD'::character varying,
    invoice_number character varying(100),
    performed_by character varying(200),
    status public.maintenance_records_status_enum DEFAULT 'completed'::public.maintenance_records_status_enum,
    notes text,
    attachment_urls jsonb,
    created_by bigint,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: maintenance_records_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.maintenance_records ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.maintenance_records_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: maintenance_schedules; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.maintenance_schedules (
    id bigint NOT NULL,
    vehicle_id bigint NOT NULL,
    maintenance_type_id bigint,
    title character varying(300) NOT NULL,
    interval_days integer,
    interval_km integer,
    last_service_date date,
    last_service_odometer_m bigint,
    next_due_date date,
    next_due_odometer_m bigint,
    alert_days_before integer DEFAULT 7,
    alert_km_before integer DEFAULT 500,
    is_active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: maintenance_schedules_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.maintenance_schedules ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.maintenance_schedules_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: maintenance_types; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.maintenance_types (
    id bigint NOT NULL,
    name character varying(200) NOT NULL,
    description text,
    is_active boolean DEFAULT true
);


--
-- Name: maintenance_types_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.maintenance_types ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.maintenance_types_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: permissions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.permissions (
    id bigint NOT NULL,
    module character varying(100) NOT NULL,
    action character varying(100) NOT NULL,
    description text
);


--
-- Name: permissions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.permissions ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.permissions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: report_history; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.report_history (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    report_type character varying(100) NOT NULL,
    generated_at timestamp without time zone NOT NULL,
    parameters jsonb,
    row_count bigint DEFAULT 0
);


--
-- Name: report_history_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.report_history ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.report_history_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: role_permissions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.role_permissions (
    role_id bigint NOT NULL,
    permission_id bigint NOT NULL
);


--
-- Name: roles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.roles (
    id bigint NOT NULL,
    name character varying(100) NOT NULL,
    display_name character varying(150) NOT NULL,
    description text,
    is_system boolean DEFAULT false,
    created_at timestamp without time zone,
    updated_at timestamp without time zone
);


--
-- Name: roles_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.roles ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.roles_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: saved_reports; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.saved_reports (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    name character varying(200) NOT NULL,
    report_type public.saved_reports_report_type_enum NOT NULL,
    parameters jsonb,
    schedule_cron character varying(100),
    delivery_emails jsonb,
    last_run_at timestamp without time zone,
    is_active boolean DEFAULT true,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: saved_reports_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.saved_reports ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.saved_reports_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: subscription_payments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.subscription_payments (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    plan_id bigint NOT NULL,
    subscription_id bigint,
    amount numeric(10,2) NOT NULL,
    currency character varying(10) DEFAULT 'USD'::character varying,
    billing_cycle character varying(20) DEFAULT 'monthly'::character varying,
    payment_method character varying(50) DEFAULT 'bank_transfer'::character varying,
    transaction_id character varying(200),
    reference_number character varying(200),
    receipt_url character varying(500),
    payment_date timestamp without time zone,
    notes text,
    status character varying(20),
    confirmed_by bigint,
    confirmed_at timestamp without time zone,
    rejection_reason text,
    created_at timestamp without time zone,
    updated_at timestamp without time zone
);


--
-- Name: subscription_payments_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.subscription_payments ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.subscription_payments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: subscription_plans; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.subscription_plans (
    id bigint NOT NULL,
    name character varying(100) NOT NULL,
    description text,
    price_monthly numeric(10,2),
    price_yearly numeric(10,2),
    currency character varying(3) DEFAULT 'USD'::character varying,
    max_vehicles bigint,
    max_users bigint,
    max_drivers bigint,
    features jsonb,
    is_active boolean DEFAULT true,
    created_at timestamp without time zone,
    updated_at timestamp without time zone
);


--
-- Name: subscription_plans_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.subscription_plans ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.subscription_plans_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: support_ticket_replies; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.support_ticket_replies (
    id bigint NOT NULL,
    ticket_id bigint NOT NULL,
    user_id bigint NOT NULL,
    message text NOT NULL,
    is_internal boolean DEFAULT false,
    attachments jsonb,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: support_ticket_replies_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.support_ticket_replies ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.support_ticket_replies_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: support_tickets; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.support_tickets (
    id bigint NOT NULL,
    uuid character varying(36) DEFAULT (gen_random_uuid())::text NOT NULL,
    user_id bigint NOT NULL,
    assigned_to bigint,
    subject character varying(500) NOT NULL,
    description text NOT NULL,
    category public.support_tickets_category_enum DEFAULT 'technical'::public.support_tickets_category_enum,
    priority public.support_tickets_priority_enum DEFAULT 'medium'::public.support_tickets_priority_enum,
    status public.support_tickets_status_enum DEFAULT 'open'::public.support_tickets_status_enum,
    resolution text,
    resolved_at timestamp without time zone,
    attachment_urls jsonb,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: support_tickets_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.support_tickets ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.support_tickets_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: telemetry_data; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.telemetry_data (
    id bigint NOT NULL,
    created_at timestamp without time zone DEFAULT now() NOT NULL,
    device_type character varying(50),
    imei character varying(20) NOT NULL,
    codec character varying(20),
    "timestamp" timestamp without time zone NOT NULL,
    server_received_at timestamp without time zone,
    latitude double precision,
    longitude double precision,
    altitude_m smallint,
    heading_deg smallint,
    speed_kmh smallint,
    satellites smallint,
    gps_priority smallint,
    iso6709_coordinates text,
    gsm_signal smallint,
    gsm_cell_id integer,
    gsm_area_code integer,
    active_gsm_operator integer,
    network_type smallint,
    connectivity_quality smallint,
    umts_lte_cell_id bigint,
    external_voltage_v real,
    battery_voltage_v real,
    battery_current_a real,
    battery_level_pct smallint,
    ignition smallint,
    movement smallint,
    instant_movement smallint,
    axis_x_mg integer,
    axis_y_mg integer,
    axis_z_mg integer,
    eco_score real,
    axl_calibration_status smallint,
    gnss_status smallint,
    gnss_pdop real,
    gnss_hdop real,
    gnss_speed_kmh smallint,
    data_mode smallint,
    sleep_mode smallint,
    total_odometer_m bigint,
    trip_odometer_m integer,
    fuel_used_gps_l real,
    fuel_rate_gps_l_per_100km real,
    digital_input_1 smallint,
    digital_input_2 smallint,
    digital_input_3 smallint,
    digital_output_1 smallint,
    digital_output_2 smallint,
    digital_output_3 smallint,
    ground_sense smallint,
    pulse_counter_din1 bigint,
    pulse_counter_din2 bigint,
    analog_input_1_v real,
    analog_input_2_v real,
    ain_speed real,
    frequency_din1_hz real,
    frequency_din2_hz real,
    dallas_temperature_1_c real,
    dallas_temperature_2_c real,
    dallas_temperature_3_c real,
    dallas_temperature_4_c real,
    dallas_temp_id_1 character varying(30),
    dallas_temp_id_2 character varying(30),
    dallas_temp_id_3 character varying(30),
    dallas_temp_id_4 character varying(30),
    pcb_temperature_c real,
    lls1_fuel_level real,
    lls1_temperature_c real,
    lls2_fuel_level real,
    lls2_temperature_c real,
    lls3_fuel_level real,
    lls3_temperature_c real,
    lls4_fuel_level real,
    lls4_temperature_c real,
    lls5_fuel_level real,
    lls5_temperature_c real,
    ul202_fuel_level_mm integer,
    ul202_sensor_status smallint,
    obd_connection_status smallint,
    obd_vin character varying(20),
    obd_engine_rpm integer,
    obd_vehicle_speed_kmh smallint,
    obd_engine_load_pct smallint,
    obd_coolant_temp_c smallint,
    obd_intake_air_temp_c smallint,
    obd_ambient_air_temp_c smallint,
    obd_engine_oil_temp_c smallint,
    obd_fuel_level_pct smallint,
    obd_fuel_rate_l_per_h real,
    obd_fuel_pressure_kpa smallint,
    obd_fuel_type character varying(20),
    obd_throttle_pct smallint,
    obd_throttle_position_group_pct smallint,
    obd_maf_g_per_sec real,
    obd_intake_map_kpa smallint,
    obd_intake_map2_kpa smallint,
    obd_timing_advance_deg smallint,
    obd_short_fuel_trim_pct smallint,
    obd_commanded_egr_pct smallint,
    obd_egr_error_pct smallint,
    obd_barometric_pressure_kpa smallint,
    obd_control_module_voltage_v real,
    obd_absolute_load_pct smallint,
    obd_commanded_equiv_ratio real,
    obd_fuel_injection_timing_deg real,
    obd_runtime_since_start_s integer,
    obd_dist_traveled_mil_on_km integer,
    obd_time_run_mil_on_min integer,
    obd_time_since_codes_cleared_min integer,
    obd_dist_since_codes_clear_km integer,
    obd_dtc_count smallint,
    obd_fault_codes text,
    obd_relative_fuel_rail_pressure_kpa real,
    obd_direct_fuel_rail_pressure_kpa real,
    obd_abs_fuel_rail_pressure_kpa real,
    obd_hybrid_battery_life_pct smallint,
    obd_hybrid_system_voltage_v real,
    obd_hybrid_system_current_a real,
    obd_oem_total_mileage_km integer,
    obd_oem_fuel_level_l real,
    obd_oem_distance_until_service_km integer,
    obd_oem_battery_charge_pct smallint,
    obd_oem_remaining_distance_km integer,
    obd_oem_battery_soh_pct smallint,
    obd_oem_battery_temp_c smallint,
    driver_name character varying(100),
    driver_gender character varying(10),
    driver_card_id character varying(50),
    driver_card_license_type character varying(20),
    driver_card_expiry date,
    driver_card_place_of_issue character varying(100),
    driver_status_event smallint,
    rfid character varying(50),
    ibutton_id character varying(50),
    user_id integer,
    barcode_id character varying(100),
    bt_status smallint,
    ble_rfid_1 character varying(50),
    ble_rfid_2 character varying(50),
    ble_rfid_3 character varying(50),
    ble_rfid_4 character varying(50),
    ble_button_1_state_1 smallint,
    ble_button_1_state_2 smallint,
    ble_button_1_state_3 smallint,
    ble_button_1_state_4 smallint,
    ble_button_2_state_1 smallint,
    ble_button_2_state_2 smallint,
    ble_button_2_state_3 smallint,
    ble_button_2_state_4 smallint,
    eye_temperature_1_c real,
    eye_temperature_2_c real,
    eye_temperature_3_c real,
    eye_temperature_4_c real,
    eye_humidity_1_pct real,
    eye_humidity_2_pct real,
    eye_humidity_3_pct real,
    eye_humidity_4_pct real,
    eye_magnet_1 smallint,
    eye_magnet_2 smallint,
    eye_magnet_3 smallint,
    eye_magnet_4 smallint,
    eye_movement_1 smallint,
    eye_movement_2 smallint,
    eye_movement_3 smallint,
    eye_movement_4 smallint,
    eye_low_battery_1 smallint,
    eye_low_battery_2 smallint,
    eye_low_battery_3 smallint,
    eye_low_battery_4 smallint,
    eye_battery_voltage_1 real,
    eye_battery_voltage_2 real,
    eye_battery_voltage_3 real,
    eye_battery_voltage_4 real,
    eye_pitch_1_deg real,
    eye_pitch_2_deg real,
    eye_pitch_3_deg real,
    eye_pitch_4_deg real,
    eye_roll_1_deg real,
    eye_roll_2_deg real,
    eye_roll_3_deg real,
    eye_roll_4_deg real,
    eye_movement_count_1 integer,
    eye_movement_count_2 integer,
    eye_movement_count_3 integer,
    eye_movement_count_4 integer,
    eye_magnet_count_1 integer,
    eye_magnet_count_2 integer,
    eye_magnet_count_3 integer,
    eye_magnet_count_4 integer,
    iccid1 bigint,
    sd_status smallint,
    wake_reason_rtc smallint,
    msp500_vendor_name character varying(100),
    msp500_vehicle_number character varying(50),
    msp500_speed_sensor real,
    event_io_id integer,
    io_raw_14 bigint,
    extra_fields jsonb
);


--
-- Name: telemetry_data_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.telemetry_data_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: telemetry_data_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.telemetry_data_id_seq OWNED BY public.telemetry_data.id;


--
-- Name: trips; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.trips (
    id bigint NOT NULL,
    uuid character varying(36) DEFAULT (gen_random_uuid())::text NOT NULL,
    vehicle_id bigint NOT NULL,
    driver_id bigint,
    user_id bigint NOT NULL,
    start_timestamp timestamp without time zone NOT NULL,
    end_timestamp timestamp without time zone,
    start_latitude numeric(10,7),
    start_longitude numeric(11,7),
    end_latitude numeric(10,7),
    end_longitude numeric(11,7),
    start_address character varying(500),
    end_address character varying(500),
    distance_m bigint DEFAULT 0,
    duration_seconds integer DEFAULT 0,
    max_speed_kmh smallint DEFAULT 0,
    avg_speed_kmh numeric(6,2) DEFAULT 0.00,
    idle_time_seconds integer DEFAULT 0,
    overspeed_count integer DEFAULT 0,
    harsh_brake_count integer DEFAULT 0,
    harsh_accel_count integer DEFAULT 0,
    fuel_consumed_l numeric(8,2),
    start_odometer_m bigint,
    end_odometer_m bigint,
    trip_type public.trips_trip_type_enum DEFAULT 'automatic'::public.trips_trip_type_enum,
    status public.trips_status_enum DEFAULT 'ongoing'::public.trips_status_enum,
    notes text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: trips_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.trips ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.trips_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: user_sessions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_sessions (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    token_hash character varying(255) NOT NULL,
    refresh_token character varying(255),
    ip_address character varying(45),
    user_agent character varying(500),
    expires_at timestamp without time zone NOT NULL,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: user_sessions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.user_sessions ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.user_sessions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: user_subscriptions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.user_subscriptions (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    plan_id bigint NOT NULL,
    billing_cycle public.user_subscriptions_billing_cycle_enum DEFAULT 'monthly'::public.user_subscriptions_billing_cycle_enum,
    start_date date NOT NULL,
    end_date date,
    status public.user_subscriptions_status_enum DEFAULT 'pending_payment'::public.user_subscriptions_status_enum NOT NULL,
    payment_method character varying(100),
    last_billed_at timestamp without time zone,
    next_billing_at timestamp without time zone,
    amount_paid numeric(10,2),
    notes text,
    created_at timestamp without time zone,
    updated_at timestamp without time zone,
    license_key character varying(200),
    license_expires_at timestamp without time zone,
    renewed_at timestamp without time zone,
    renewal_count bigint DEFAULT 0,
    payment_id bigint,
    assigned_by bigint,
    is_test_mode boolean DEFAULT false
);


--
-- Name: user_subscriptions_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.user_subscriptions ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.user_subscriptions_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: users; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.users (
    id bigint NOT NULL,
    uuid character varying(36),
    email character varying(255) NOT NULL,
    password_hash character varying(255) NOT NULL,
    first_name character varying(100) NOT NULL,
    last_name character varying(100) NOT NULL,
    phone character varying(20),
    avatar_url character varying(500),
    role_id bigint,
    is_admin boolean DEFAULT false,
    is_active boolean DEFAULT true,
    email_verified boolean DEFAULT false,
    last_login_at timestamp without time zone,
    password_reset_token character varying(255),
    password_reset_expires timestamp without time zone,
    timezone character varying(50) DEFAULT 'UTC'::character varying,
    language character varying(10) DEFAULT 'en'::character varying,
    notification_prefs jsonb,
    created_by bigint,
    created_at timestamp without time zone,
    updated_at timestamp without time zone,
    deleted_at timestamp without time zone
);


--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.users ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.users_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: vehicle_group_assignments; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.vehicle_group_assignments (
    id bigint NOT NULL,
    vehicle_group_id bigint NOT NULL,
    vehicle_id bigint NOT NULL,
    assigned_at timestamp without time zone
);


--
-- Name: vehicle_group_assignments_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.vehicle_group_assignments ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.vehicle_group_assignments_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: vehicle_groups; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.vehicle_groups (
    id bigint NOT NULL,
    uuid character varying(36),
    user_id bigint NOT NULL,
    name character varying(200) NOT NULL,
    description text,
    is_system boolean DEFAULT false,
    created_at timestamp without time zone,
    updated_at timestamp without time zone,
    deleted_at timestamp without time zone
);


--
-- Name: vehicle_groups_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.vehicle_groups ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.vehicle_groups_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: vehicle_last_positions; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.vehicle_last_positions (
    vehicle_id bigint NOT NULL,
    imei character varying(20),
    latitude numeric(10,7),
    longitude numeric(11,7),
    altitude_m smallint,
    angle_deg smallint,
    speed_kmh smallint,
    ignition boolean,
    movement boolean,
    gsm_signal smallint,
    external_voltage_mv integer,
    battery_voltage_mv integer,
    odometer_m bigint,
    satellites smallint,
    address character varying(500),
    "timestamp" timestamp without time zone,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: vehicles; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.vehicles (
    id bigint NOT NULL,
    uuid character varying(36) DEFAULT (gen_random_uuid())::text NOT NULL,
    user_id bigint NOT NULL,
    device_id bigint,
    vendor_id bigint,
    name character varying(200) NOT NULL,
    registration_number character varying(50) NOT NULL,
    vin character varying(50),
    make character varying(100),
    model character varying(100),
    year integer,
    color character varying(50),
    fuel_type public.vehicles_fuel_type_enum DEFAULT 'petrol'::public.vehicles_fuel_type_enum,
    vehicle_type public.vehicles_vehicle_type_enum DEFAULT 'car'::public.vehicles_vehicle_type_enum,
    capacity_kg numeric(10,2),
    seating_capacity integer,
    purchase_date date,
    purchase_price numeric(12,2),
    insurance_number character varying(100),
    insurance_expiry date,
    registration_expiry date,
    odometer_m bigint DEFAULT 0,
    status public.vehicles_status_enum DEFAULT 'active'::public.vehicles_status_enum,
    avatar_url character varying(500),
    notes text,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    deleted_at timestamp without time zone,
    imei character varying(20)
);


--
-- Name: vehicles_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.vehicles ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.vehicles_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: vendors; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.vendors (
    id bigint NOT NULL,
    name character varying(200) NOT NULL,
    contact_person character varying(150),
    email character varying(255),
    phone character varying(20),
    address text,
    city character varying(100),
    state character varying(100),
    country character varying(100),
    postal_code character varying(20),
    vendor_type public.vendors_vendor_type_enum DEFAULT 'other'::public.vendors_vendor_type_enum,
    notes text,
    is_active boolean DEFAULT true,
    created_by bigint,
    created_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP,
    updated_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


--
-- Name: vendors_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

ALTER TABLE public.vendors ALTER COLUMN id ADD GENERATED BY DEFAULT AS IDENTITY (
    SEQUENCE NAME public.vendors_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);


--
-- Name: telemetry_data id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.telemetry_data ALTER COLUMN id SET DEFAULT nextval('public.telemetry_data_id_seq'::regclass);


--
-- Data for Name: ai_insights; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.ai_insights (id, user_id, vehicle_id, driver_id, insight_type, title, description, severity, recommendation, is_dismissed, expires_at, metadata, created_at) FROM stdin;
\.


--
-- Data for Name: alert_notifications; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.alert_notifications (id, alert_rule_id, vehicle_id, driver_id, alert_type, severity, title, message, latitude, longitude, value, unit, is_read, acknowledged_at, acknowledged_by, triggered_at, created_at) FROM stdin;
\.


--
-- Data for Name: alert_rules; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.alert_rules (id, user_id, name, alert_type, threshold_value, threshold_unit, vehicle_ids, geofence_id, notify_email, notify_sms, notify_push, notification_emails, cooldown_minutes, is_active, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: audit_logs; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.audit_logs (id, user_id, action, entity_type, entity_id, old_values, new_values, ip_address, user_agent, created_at) FROM stdin;
\.


--
-- Data for Name: devices; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.devices (id, imei, codec, name, model, firmware_version, sim_number, is_active, last_seen_at, assigned_user_id, created_at, updated_at) FROM stdin;
1	350424067190320	codec8e	Teltonika	fmb003		8285321104	t	\N	\N	2026-05-02 23:08:28.370588	2026-05-02 23:13:51.669963
\.


--
-- Data for Name: documents; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.documents (id, user_id, entity_type, entity_id, document_type, name, file_url, file_size_bytes, mime_type, issue_date, expiry_date, document_number, notes, is_active, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: driver_performance_scores; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.driver_performance_scores (id, driver_id, vehicle_id, period_start, period_end, period_type, total_trips, total_distance_m, total_duration_s, overspeed_count, harsh_brake_count, harsh_accel_count, idle_time_s, fuel_consumed_l, safety_score, efficiency_score, overall_score, rank, created_at) FROM stdin;
\.


--
-- Data for Name: driver_vehicle_assignments; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.driver_vehicle_assignments (id, driver_id, vehicle_id, assigned_at, unassigned_at, is_active, created_by) FROM stdin;
\.


--
-- Data for Name: drivers; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.drivers (id, uuid, user_id, first_name, last_name, email, phone, avatar_url, license_number, license_type, license_expiry, date_of_birth, address, city, state, country, ibutton_id, rfid_tag, employee_id, joining_date, status, performance_score, notes, created_at, updated_at, deleted_at) FROM stdin;
1	3206b9b5-adb1-44ed-8904-61209a48a956	2	Loki car	shmarma	AKASHISH990@GMAIL.COM	08285321104		OM-LIC-789456	B	2026-05-29	\N	426 NEAR SARWAT FATAK SUBHASH NAGAR ,SARWAT						1562	\N	active	0.00		2026-05-02 23:15:00.269198	2026-05-02 23:15:00.269198	\N
\.


--
-- Data for Name: expense_categories; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.expense_categories (id, name, icon, color, is_active) FROM stdin;
\.


--
-- Data for Name: expenses; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.expenses (id, user_id, vehicle_id, driver_id, vendor_id, category_id, title, description, amount, currency, expense_date, payment_method, receipt_url, attachment_urls, is_approved, approved_by, approved_at, notes, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: geofence_events; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.geofence_events (id, geofence_id, vehicle_id, event_type, latitude, longitude, "timestamp", created_at) FROM stdin;
\.


--
-- Data for Name: geofence_vehicle_assignments; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.geofence_vehicle_assignments (id, geofence_id, vehicle_id, alert_on_enter, alert_on_exit, assigned_at) FROM stdin;
\.


--
-- Data for Name: geofences; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.geofences (id, uuid, user_id, name, description, shape_type, center_lat, center_lng, radius_m, coordinates, color, is_active, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: maintenance_records; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.maintenance_records (id, vehicle_id, maintenance_type_id, vendor_id, title, description, service_date, next_service_date, next_service_odometer_m, odometer_at_service, cost, currency, invoice_number, performed_by, status, notes, attachment_urls, created_by, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: maintenance_schedules; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.maintenance_schedules (id, vehicle_id, maintenance_type_id, title, interval_days, interval_km, last_service_date, last_service_odometer_m, next_due_date, next_due_odometer_m, alert_days_before, alert_km_before, is_active, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: maintenance_types; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.maintenance_types (id, name, description, is_active) FROM stdin;
\.


--
-- Data for Name: permissions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.permissions (id, module, action, description) FROM stdin;
\.


--
-- Data for Name: report_history; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.report_history (id, user_id, report_type, generated_at, parameters, row_count) FROM stdin;
\.


--
-- Data for Name: role_permissions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.role_permissions (role_id, permission_id) FROM stdin;
\.


--
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.roles (id, name, display_name, description, is_system, created_at, updated_at) FROM stdin;
1	fleet_manager	Fleet Manager	Full fleet operations access, no admin panel	f	2026-05-02 23:09:17.475	2026-05-02 23:09:17.475
\.


--
-- Data for Name: saved_reports; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.saved_reports (id, user_id, name, report_type, parameters, schedule_cron, delivery_emails, last_run_at, is_active, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: subscription_payments; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.subscription_payments (id, user_id, plan_id, subscription_id, amount, currency, billing_cycle, payment_method, transaction_id, reference_number, receipt_url, payment_date, notes, status, confirmed_by, confirmed_at, rejection_reason, created_at, updated_at) FROM stdin;
1	2	4	\N	599.99	USD	monthly	bank_transfer	Txvvbn567888	\N		2026-05-02 00:00:00	payment done	confirmed	1	2026-05-02 23:12:02.683	\N	2026-05-02 23:11:51.374	2026-05-02 23:12:02.683
\.


--
-- Data for Name: subscription_plans; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.subscription_plans (id, name, description, price_monthly, price_yearly, currency, max_vehicles, max_users, max_drivers, features, is_active, created_at, updated_at) FROM stdin;
1	Starter	Perfect for small fleets	29.99	299.99	USD	5	2	10	["live_tracking", "basic_reports", "alerts", "geofence"]	t	2026-05-02 23:11:35.46	2026-05-02 23:11:35.46
2	Professional	For growing businesses	99.99	999.99	USD	25	10	50	["live_tracking", "advanced_reports", "alerts", "geofence", "ai_insights", "maintenance", "expenses"]	t	2026-05-02 23:11:35.46	2026-05-02 23:11:35.46
3	Enterprise	Full-featured fleet management	299.99	2999.99	USD	100	50	200	["live_tracking", "advanced_reports", "alerts", "geofence", "ai_insights", "maintenance", "expenses", "api_access", "white_label", "dedicated_support"]	t	2026-05-02 23:11:35.46	2026-05-02 23:11:35.46
4	Unlimited	No limits	599.99	5999.99	USD	-1	-1	-1	["everything"]	t	2026-05-02 23:11:35.46	2026-05-02 23:11:35.46
\.


--
-- Data for Name: support_ticket_replies; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.support_ticket_replies (id, ticket_id, user_id, message, is_internal, attachments, created_at) FROM stdin;
\.


--
-- Data for Name: support_tickets; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.support_tickets (id, uuid, user_id, assigned_to, subject, description, category, priority, status, resolution, resolved_at, attachment_urls, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: telemetry_data; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.telemetry_data (id, created_at, device_type, imei, codec, "timestamp", server_received_at, latitude, longitude, altitude_m, heading_deg, speed_kmh, satellites, gps_priority, iso6709_coordinates, gsm_signal, gsm_cell_id, gsm_area_code, active_gsm_operator, network_type, connectivity_quality, umts_lte_cell_id, external_voltage_v, battery_voltage_v, battery_current_a, battery_level_pct, ignition, movement, instant_movement, axis_x_mg, axis_y_mg, axis_z_mg, eco_score, axl_calibration_status, gnss_status, gnss_pdop, gnss_hdop, gnss_speed_kmh, data_mode, sleep_mode, total_odometer_m, trip_odometer_m, fuel_used_gps_l, fuel_rate_gps_l_per_100km, digital_input_1, digital_input_2, digital_input_3, digital_output_1, digital_output_2, digital_output_3, ground_sense, pulse_counter_din1, pulse_counter_din2, analog_input_1_v, analog_input_2_v, ain_speed, frequency_din1_hz, frequency_din2_hz, dallas_temperature_1_c, dallas_temperature_2_c, dallas_temperature_3_c, dallas_temperature_4_c, dallas_temp_id_1, dallas_temp_id_2, dallas_temp_id_3, dallas_temp_id_4, pcb_temperature_c, lls1_fuel_level, lls1_temperature_c, lls2_fuel_level, lls2_temperature_c, lls3_fuel_level, lls3_temperature_c, lls4_fuel_level, lls4_temperature_c, lls5_fuel_level, lls5_temperature_c, ul202_fuel_level_mm, ul202_sensor_status, obd_connection_status, obd_vin, obd_engine_rpm, obd_vehicle_speed_kmh, obd_engine_load_pct, obd_coolant_temp_c, obd_intake_air_temp_c, obd_ambient_air_temp_c, obd_engine_oil_temp_c, obd_fuel_level_pct, obd_fuel_rate_l_per_h, obd_fuel_pressure_kpa, obd_fuel_type, obd_throttle_pct, obd_throttle_position_group_pct, obd_maf_g_per_sec, obd_intake_map_kpa, obd_intake_map2_kpa, obd_timing_advance_deg, obd_short_fuel_trim_pct, obd_commanded_egr_pct, obd_egr_error_pct, obd_barometric_pressure_kpa, obd_control_module_voltage_v, obd_absolute_load_pct, obd_commanded_equiv_ratio, obd_fuel_injection_timing_deg, obd_runtime_since_start_s, obd_dist_traveled_mil_on_km, obd_time_run_mil_on_min, obd_time_since_codes_cleared_min, obd_dist_since_codes_clear_km, obd_dtc_count, obd_fault_codes, obd_relative_fuel_rail_pressure_kpa, obd_direct_fuel_rail_pressure_kpa, obd_abs_fuel_rail_pressure_kpa, obd_hybrid_battery_life_pct, obd_hybrid_system_voltage_v, obd_hybrid_system_current_a, obd_oem_total_mileage_km, obd_oem_fuel_level_l, obd_oem_distance_until_service_km, obd_oem_battery_charge_pct, obd_oem_remaining_distance_km, obd_oem_battery_soh_pct, obd_oem_battery_temp_c, driver_name, driver_gender, driver_card_id, driver_card_license_type, driver_card_expiry, driver_card_place_of_issue, driver_status_event, rfid, ibutton_id, user_id, barcode_id, bt_status, ble_rfid_1, ble_rfid_2, ble_rfid_3, ble_rfid_4, ble_button_1_state_1, ble_button_1_state_2, ble_button_1_state_3, ble_button_1_state_4, ble_button_2_state_1, ble_button_2_state_2, ble_button_2_state_3, ble_button_2_state_4, eye_temperature_1_c, eye_temperature_2_c, eye_temperature_3_c, eye_temperature_4_c, eye_humidity_1_pct, eye_humidity_2_pct, eye_humidity_3_pct, eye_humidity_4_pct, eye_magnet_1, eye_magnet_2, eye_magnet_3, eye_magnet_4, eye_movement_1, eye_movement_2, eye_movement_3, eye_movement_4, eye_low_battery_1, eye_low_battery_2, eye_low_battery_3, eye_low_battery_4, eye_battery_voltage_1, eye_battery_voltage_2, eye_battery_voltage_3, eye_battery_voltage_4, eye_pitch_1_deg, eye_pitch_2_deg, eye_pitch_3_deg, eye_pitch_4_deg, eye_roll_1_deg, eye_roll_2_deg, eye_roll_3_deg, eye_roll_4_deg, eye_movement_count_1, eye_movement_count_2, eye_movement_count_3, eye_movement_count_4, eye_magnet_count_1, eye_magnet_count_2, eye_magnet_count_3, eye_magnet_count_4, iccid1, sd_status, wake_reason_rtc, msp500_vendor_name, msp500_vehicle_number, msp500_speed_sensor, event_io_id, io_raw_14, extra_fields) FROM stdin;
2	2026-05-02 17:31:01.074499	teltonika_fmb003	350424067190320	codec8e	2026-05-02 17:22:35	2026-05-02 17:22:44.011	23.6059216	58.5355766	0	0	0	0	0	\N	3	2212	10162	42203	\N	\N	\N	13.025	0	0	\N	0	0	\N	-43	-27	-10	\N	\N	3	0	0	0	0	1	\N	\N	5.346	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
3	2026-05-02 17:31:01.074499	teltonika_fmb003	350424067190320	codec8e	2026-05-02 17:27:41	2026-05-02 17:27:50.046	23.6059216	58.5355766	0	0	0	0	0	\N	3	2212	10162	42203	\N	\N	\N	13.01	0	0	\N	0	0	\N	-43	-27	-14	\N	\N	3	0	0	0	0	1	\N	\N	5.346	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
4	2026-05-02 17:36:01.885501	teltonika_fmb003	350424067190320	codec8e	2026-05-02 17:32:49	2026-05-02 17:32:54.144	23.6059216	58.5355766	0	0	0	0	0	\N	3	2212	10162	42203	\N	\N	\N	13.009	0	0	\N	0	0	\N	-43	-31	-14	\N	\N	3	0	0	0	0	1	\N	\N	5.346	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
5	2026-05-02 17:38:01.157938	teltonika_fmb003	350424067190320	codec8e	2026-05-02 17:37:56	2026-05-02 17:38:01.086	23.6059216	58.5355766	0	0	0	0	0	\N	4	2212	10162	42203	\N	\N	\N	13.01	0	0	\N	0	0	\N	-47	-31	-9	\N	\N	3	0	0	0	0	1	\N	\N	5.346	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
6	2026-05-02 17:43:11.884537	teltonika_fmb003	350424067190320	codec8e	2026-05-02 17:43:02	2026-05-02 17:43:11.78	23.6059216	58.5355766	0	0	0	0	0	\N	4	2212	10162	42203	\N	\N	\N	12.999	0	0	\N	0	0	\N	-43	-23	-14	\N	\N	3	0	0	0	0	1	\N	\N	5.346	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
7	2026-05-02 17:48:13.305099	teltonika_fmb003	350424067190320	codec8e	2026-05-02 17:48:08	2026-05-02 17:48:13.098	23.6059216	58.5355766	0	0	0	0	0	\N	3	2212	10162	42203	\N	\N	\N	13.001	0	0	\N	0	0	\N	-51	-24	-13	\N	\N	3	0	0	0	0	1	\N	\N	5.346	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
8	2026-05-02 17:53:23.239944	teltonika_fmb003	350424067190320	codec8e	2026-05-02 17:53:15	2026-05-02 17:53:23.208	23.6059216	58.5355766	0	0	0	0	0	\N	3	2212	10162	42203	\N	\N	\N	12.986	0	0	\N	0	0	\N	-47	-28	-13	\N	\N	3	0	0	0	0	1	\N	\N	5.346	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
9	2026-05-02 17:54:39.488165	teltonika_fmb003	350424067190320	codec8e	2026-05-02 17:54:34	2026-05-02 17:54:39.243	23.6059216	58.5355766	0	0	0	0	0	\N	3	2213	10162	42203	\N	\N	\N	13.39	0	0	\N	1	0	\N	-47	-35	-13	\N	\N	0	0	0	0	0	1	\N	\N	5.346	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	239	56876787	\N
10	2026-05-02 17:59:43.55841	teltonika_fmb003	350424067190320	codec8e	2026-05-02 17:59:35	2026-05-02 17:59:43.386	23.6059216	58.5355766	49	0	0	17	0	\N	3	2212	10162	42203	\N	\N	\N	14.433	0	0	\N	1	0	\N	-46	-35	-9	\N	\N	1	1.4	0.6	0	0	0	\N	\N	5.43	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	695	0	13	88	66	41	\N	50	\N	\N	\N	13	\N	\N	39	\N	-1	-4	\N	\N	100	14.12	19	1	\N	321	0	\N	\N	8814	0		\N	8250	\N	\N	\N	\N	16140	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
11	2026-05-02 18:00:51.082775	teltonika_fmb003	350424067190320	codec8e	2026-05-02 18:00:48	2026-05-02 18:00:50.904	23.6059199	58.5355583	49	205	0	15	0	\N	3	2213	10162	42203	\N	\N	\N	13.399	0	0	\N	1	1	\N	-38	-27	-2	\N	\N	1	1.8	0.8	0	1	0	\N	\N	5.45	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	240	56876787	\N
12	2026-05-02 18:00:51.082775	teltonika_fmb003	350424067190320	codec8e	2026-05-02 18:00:46	2026-05-02 18:00:50.904	23.6059199	58.5355583	49	205	0	15	0	\N	3	2213	10162	42203	\N	\N	\N	13.442	0	0	\N	1	0	\N	-39	-27	-14	\N	\N	1	1.8	0.8	0	1	0	\N	\N	5.45	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
13	2026-05-02 18:00:56.534081	teltonika_fmb003	350424067190320	codec8e	2026-05-02 18:00:51	2026-05-02 18:00:56.382	23.6059199	58.5355583	49	205	0	15	0	\N	3	2213	10162	42203	\N	\N	\N	13.125	0	0	\N	0	1	\N	-43	-24	-18	\N	\N	1	1.8	0.8	0	1	0	\N	\N	5.45	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	239	56876787	\N
14	2026-05-02 18:01:02.358923	teltonika_fmb003	350424067190320	codec8e	2026-05-02 18:01:00	2026-05-02 18:01:02.26	23.6059199	58.5355583	49	205	0	17	0	\N	3	2213	10162	42203	\N	\N	\N	13.053	0	0	\N	0	1	\N	-43	-27	-17	\N	\N	1	1.4	0.7	0	1	0	\N	\N	5.45	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
15	2026-05-02 18:01:12.230318	teltonika_fmb003	350424067190320	codec8e	2026-05-02 18:01:10	2026-05-02 18:01:12.161	23.6059199	58.5355583	49	205	0	17	0	\N	3	2213	10162	42203	\N	\N	\N	12.977	0	0	\N	0	1	\N	-43	-23	-14	\N	\N	1	1.4	0.7	0	1	0	\N	\N	5.45	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
16	2026-05-02 18:01:22.286642	teltonika_fmb003	350424067190320	codec8e	2026-05-02 18:01:20	2026-05-02 18:01:22.182	23.6059199	58.5355583	49	205	0	17	0	\N	3	2213	10162	42203	\N	\N	\N	12.959	0	0	\N	0	1	\N	-43	-27	-14	\N	\N	1	1.4	0.7	0	1	0	\N	\N	5.45	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
17	2026-05-02 18:01:32.900337	teltonika_fmb003	350424067190320	codec8e	2026-05-02 18:01:30	2026-05-02 18:01:32.823	23.6059199	58.5355583	49	205	0	17	0	\N	3	2213	10162	42203	\N	\N	\N	12.966	0	0	\N	0	1	\N	-43	-23	-10	\N	\N	1	1.4	0.7	0	1	0	\N	\N	5.45	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
18	2026-05-02 18:01:42.199232	teltonika_fmb003	350424067190320	codec8e	2026-05-02 18:01:40	2026-05-02 18:01:42.044	23.6059199	58.5355583	49	205	0	16	0	\N	3	2213	10162	42203	\N	\N	\N	12.964	0	0	\N	0	1	\N	-43	-27	-14	\N	\N	1	1.5	0.7	0	1	0	\N	\N	5.45	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
19	2026-05-02 18:01:52.605318	teltonika_fmb003	350424067190320	codec8e	2026-05-02 18:01:51	2026-05-02 18:01:52.503	23.6059199	58.5355583	49	205	0	16	0	\N	3	2213	10162	42203	\N	\N	\N	13.012	0	0	\N	0	0	\N	-39	-23	-14	\N	\N	1	1.5	0.7	0	0	0	\N	\N	5.45	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	240	56876787	\N
20	2026-05-02 18:06:57.885277	teltonika_fmb003	350424067190320	codec8e	2026-05-02 18:06:51	2026-05-02 18:06:57.718	23.6059199	58.5355583	49	205	0	17	0	\N	3	2212	10162	42203	\N	\N	\N	13.049	0	0	\N	0	0	\N	-39	-11	-2	\N	\N	1	1	0.6	0	0	0	\N	\N	5.45	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
21	2026-05-02 18:12:07.809733	teltonika_fmb003	350424067190320	codec8e	2026-05-02 18:11:51	2026-05-02 18:12:07.773	23.6059199	58.5355583	0	0	0	0	0	\N	3	2212	10162	42203	\N	\N	\N	13.025	0	0	\N	0	0	\N	-39	-27	-6	\N	\N	3	0.1	0	0	0	1	\N	\N	5.45	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
22	2026-05-02 18:17:06.607273	teltonika_fmb003	350424067190320	codec8e	2026-05-02 18:16:58	2026-05-02 18:17:06.509	23.6059199	58.5355583	0	0	0	0	0	\N	3	2212	10162	42203	\N	\N	\N	13.023	0	0	\N	0	0	\N	-38	-35	-6	\N	\N	3	0	0	0	0	1	\N	\N	5.45	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
23	2026-05-02 18:22:14.704269	teltonika_fmb003	350424067190320	codec8e	2026-05-02 18:22:04	2026-05-02 18:22:14.483	23.6059199	58.5355583	0	0	0	0	0	\N	4	2212	10162	42203	\N	\N	\N	13.015	0	0	\N	0	0	\N	-39	-27	-10	\N	\N	3	0	0	0	0	1	\N	\N	5.45	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
24	2026-05-02 18:27:18.794531	teltonika_fmb003	350424067190320	codec8e	2026-05-02 18:27:12	2026-05-02 18:27:18.679	23.6059199	58.5355583	0	0	0	0	0	\N	4	2212	10162	42203	\N	\N	\N	13.011	0	0	\N	0	0	\N	-47	-31	-13	\N	\N	3	0	0	0	0	1	\N	\N	5.45	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
25	2026-05-02 18:32:28.262198	teltonika_fmb003	350424067190320	codec8e	2026-05-02 18:32:20	2026-05-02 18:32:28.198	23.6059199	58.5355583	0	0	0	0	0	\N	3	2212	10162	42203	\N	\N	\N	13.011	0	0	\N	0	0	\N	-42	-27	-2	\N	\N	3	0	0	0	0	1	\N	\N	5.45	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
26	2026-05-02 18:37:37.464488	teltonika_fmb003	350424067190320	codec8e	2026-05-02 18:37:26	2026-05-02 18:37:37.194	23.6059199	58.5355583	0	0	0	0	0	\N	3	2212	10162	42203	\N	\N	\N	12.989	0	0	\N	0	0	\N	-43	-31	-17	\N	\N	3	0	0	0	0	1	\N	\N	5.45	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
27	2026-05-03 00:12:39.841486	teltonika_fmb003	350424067190320	codec8e	2026-05-03 00:12:32	2026-05-03 00:12:39.754	23.6059199	58.5355583	0	0	0	0	0	\N	3	2212	10162	42203	\N	\N	\N	12.982	0	0	\N	0	0	\N	-51	-28	-13	\N	\N	3	0	0	0	0	1	\N	\N	5.45	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
28	2026-05-03 00:17:43.975348	teltonika_fmb003	350424067190320	codec8e	2026-05-03 00:17:39	2026-05-03 00:17:43.091	23.6059199	58.5355583	0	0	0	0	0	\N	3	2213	10162	42203	\N	\N	\N	12.986	0	0	\N	0	0	\N	-38	-27	-2	\N	\N	3	0	0	0	0	1	\N	\N	5.45	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
29	2026-05-02 18:50:01.462419	\N	350424067190320	\N	2026-05-02 18:50:01.462419	2026-05-02 18:50:01.462419	23.6061	58.536	26	0	0	15	\N	\N	2	\N	\N	\N	\N	\N	\N	12.5	0	\N	\N	0	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	155230	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
30	2026-05-02 18:52:37.096292	\N	350424067190320	\N	2026-05-02 18:52:37.096292	2026-05-02 18:52:37.096292	23.71	58.62	30	90	0	12	\N	\N	1	\N	\N	\N	\N	\N	\N	12	0	\N	\N	0	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	160000	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N
31	2026-05-03 00:22:52.766752	teltonika_fmb003	350424067190320	codec8e	2026-05-03 00:22:46	2026-05-03 00:22:52.566	23.6059199	58.5355583	0	0	0	0	0	\N	3	2212	10162	42203	\N	\N	\N	12.975	0	0	\N	0	0	\N	-43	-27	-14	\N	\N	3	0	0	0	0	1	\N	\N	5.45	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
32	2026-05-03 00:27:56.419957	teltonika_fmb003	350424067190320	codec8e	2026-05-03 00:27:52	2026-05-03 00:27:56.184	23.6059199	58.5355583	0	0	0	0	0	\N	3	2213	10162	42203	\N	\N	\N	12.977	0	0	\N	0	0	\N	-47	-28	-17	\N	\N	3	0	0	0	0	1	\N	\N	5.45	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
33	2026-05-03 00:33:02.605381	teltonika_fmb003	350424067190320	codec8e	2026-05-03 00:32:58	2026-05-03 00:33:02.514	23.6059199	58.5355583	0	0	0	0	0	\N	3	2212	10162	42203	\N	\N	\N	12.951	0	0	\N	0	0	\N	-43	-15	-2	\N	\N	3	0	0	0	0	1	\N	\N	5.45	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
34	2026-05-03 00:38:09.477553	teltonika_fmb003	350424067190320	codec8e	2026-05-03 00:38:05	2026-05-03 00:38:08.811	23.6059199	58.5355583	0	0	0	0	0	\N	3	2212	10162	42203	\N	\N	\N	12.97	0	0	\N	0	0	\N	-47	-28	-13	\N	\N	3	0	0	0	0	1	\N	\N	5.45	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
\.


--
-- Data for Name: trips; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.trips (id, uuid, vehicle_id, driver_id, user_id, start_timestamp, end_timestamp, start_latitude, start_longitude, end_latitude, end_longitude, start_address, end_address, distance_m, duration_seconds, max_speed_kmh, avg_speed_kmh, idle_time_seconds, overspeed_count, harsh_brake_count, harsh_accel_count, fuel_consumed_l, start_odometer_m, end_odometer_m, trip_type, status, notes, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: user_sessions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.user_sessions (id, user_id, token_hash, refresh_token, ip_address, user_agent, expires_at, created_at) FROM stdin;
\.


--
-- Data for Name: user_subscriptions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.user_subscriptions (id, user_id, plan_id, billing_cycle, start_date, end_date, status, payment_method, last_billed_at, next_billing_at, amount_paid, notes, created_at, updated_at, license_key, license_expires_at, renewed_at, renewal_count, payment_id, assigned_by, is_test_mode) FROM stdin;
1	2	4	monthly	2026-05-02	2026-06-02	active	bank_transfer	2026-05-02 23:12:02.683	2026-06-02 23:12:02.683	599.99	done	2026-05-02 23:12:02.689	2026-05-02 23:12:02.689	FIQ-5902C715-24	2026-06-02 23:12:02.683	\N	0	1	\N	f
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.users (id, uuid, email, password_hash, first_name, last_name, phone, avatar_url, role_id, is_admin, is_active, email_verified, last_login_at, password_reset_token, password_reset_expires, timezone, language, notification_prefs, created_by, created_at, updated_at, deleted_at) FROM stdin;
2	291dea30-dae1-443a-9363-ec65e4a0b657	john.smith@fleettest.com	$2a$10$CEil94uVDmvmYkgSRYk/5.COm8W2KAUex0CtbUROsPIJuJo84QDrS	John	Smith	6366782131		1	f	t	f	2026-05-02 23:11:33.429		\N	UTC	en	\N	1	2026-05-02 23:10:07.903	2026-05-02 23:11:33.432	\N
1	6dca142e-cb3a-41bc-935e-f3339948aaba	admin@fleetiq.com	$2a$12$LntYUIWHAGnoIsacUe8Hf.r0zU12UGTqo8JIsBFcZ/f7UEObvICM2	System	Admin	\N	\N	\N	t	t	t	2026-05-03 16:16:07.694919	\N	\N	UTC	en	\N	\N	\N	2026-05-03 16:16:07.694919	\N
\.


--
-- Data for Name: vehicle_group_assignments; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.vehicle_group_assignments (id, vehicle_group_id, vehicle_id, assigned_at) FROM stdin;
\.


--
-- Data for Name: vehicle_groups; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.vehicle_groups (id, uuid, user_id, name, description, is_system, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: vehicle_last_positions; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.vehicle_last_positions (vehicle_id, imei, latitude, longitude, altitude_m, angle_deg, speed_kmh, ignition, movement, gsm_signal, external_voltage_mv, battery_voltage_mv, odometer_m, satellites, address, "timestamp", updated_at) FROM stdin;
1	350424067190320	23.6059199	58.5355583	0	0	0	f	f	3	12970	0	0	0	\N	2026-05-03 00:38:05	2026-05-03 16:05:55.88857
\.


--
-- Data for Name: vehicles; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.vehicles (id, uuid, user_id, device_id, vendor_id, name, registration_number, vin, make, model, year, color, fuel_type, vehicle_type, capacity_kg, seating_capacity, purchase_date, purchase_price, insurance_number, insurance_expiry, registration_expiry, odometer_m, status, avatar_url, notes, created_at, updated_at, deleted_at, imei) FROM stdin;
1	40b1789c-5dc9-4969-8ce5-6e3f4dc1d3cd	2	1	\N	Loki car	OM-ABC-1234	LS5A3AKR0SA963276	mg	hector	2020	white	petrol	car	0.00	0	2025-03-28	0.00	4567899	2026-05-29	2026-05-29	15700000	active			2026-05-02 23:13:20.523056	2026-05-02 23:40:06.112074	\N	350424067190320
\.


--
-- Data for Name: vendors; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.vendors (id, name, contact_person, email, phone, address, city, state, country, postal_code, vendor_type, notes, is_active, created_by, created_at, updated_at) FROM stdin;
\.


--
-- Name: ai_insights_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.ai_insights_id_seq', 1, false);


--
-- Name: alert_notifications_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.alert_notifications_id_seq', 1, false);


--
-- Name: alert_rules_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.alert_rules_id_seq', 1, false);


--
-- Name: audit_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.audit_logs_id_seq', 1, false);


--
-- Name: devices_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.devices_id_seq', 1, true);


--
-- Name: documents_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.documents_id_seq', 1, false);


--
-- Name: driver_performance_scores_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.driver_performance_scores_id_seq', 1, false);


--
-- Name: driver_vehicle_assignments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.driver_vehicle_assignments_id_seq', 1, false);


--
-- Name: drivers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.drivers_id_seq', 1, true);


--
-- Name: expense_categories_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.expense_categories_id_seq', 1, false);


--
-- Name: expenses_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.expenses_id_seq', 1, false);


--
-- Name: geofence_events_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.geofence_events_id_seq', 1, false);


--
-- Name: geofence_vehicle_assignments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.geofence_vehicle_assignments_id_seq', 1, false);


--
-- Name: geofences_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.geofences_id_seq', 1, false);


--
-- Name: maintenance_records_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.maintenance_records_id_seq', 1, false);


--
-- Name: maintenance_schedules_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.maintenance_schedules_id_seq', 1, false);


--
-- Name: maintenance_types_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.maintenance_types_id_seq', 1, false);


--
-- Name: permissions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.permissions_id_seq', 1, false);


--
-- Name: report_history_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.report_history_id_seq', 1, false);


--
-- Name: roles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.roles_id_seq', 1, true);


--
-- Name: saved_reports_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.saved_reports_id_seq', 1, false);


--
-- Name: subscription_payments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.subscription_payments_id_seq', 1, true);


--
-- Name: subscription_plans_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.subscription_plans_id_seq', 4, true);


--
-- Name: support_ticket_replies_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.support_ticket_replies_id_seq', 1, false);


--
-- Name: support_tickets_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.support_tickets_id_seq', 1, false);


--
-- Name: telemetry_data_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.telemetry_data_id_seq', 34, true);


--
-- Name: trips_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.trips_id_seq', 1, false);


--
-- Name: user_sessions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.user_sessions_id_seq', 1, false);


--
-- Name: user_subscriptions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.user_subscriptions_id_seq', 1, true);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.users_id_seq', 2, true);


--
-- Name: vehicle_group_assignments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.vehicle_group_assignments_id_seq', 1, false);


--
-- Name: vehicle_groups_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.vehicle_groups_id_seq', 1, false);


--
-- Name: vehicles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.vehicles_id_seq', 1, true);


--
-- Name: vendors_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.vendors_id_seq', 1, false);


--
-- Name: ai_insights ai_insights_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ai_insights
    ADD CONSTRAINT ai_insights_pkey PRIMARY KEY (id);


--
-- Name: alert_notifications alert_notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alert_notifications
    ADD CONSTRAINT alert_notifications_pkey PRIMARY KEY (id);


--
-- Name: alert_rules alert_rules_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alert_rules
    ADD CONSTRAINT alert_rules_pkey PRIMARY KEY (id);


--
-- Name: audit_logs audit_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.audit_logs
    ADD CONSTRAINT audit_logs_pkey PRIMARY KEY (id);


--
-- Name: devices devices_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.devices
    ADD CONSTRAINT devices_pkey PRIMARY KEY (id);


--
-- Name: documents documents_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT documents_pkey PRIMARY KEY (id);


--
-- Name: driver_performance_scores driver_performance_scores_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.driver_performance_scores
    ADD CONSTRAINT driver_performance_scores_pkey PRIMARY KEY (id);


--
-- Name: driver_vehicle_assignments driver_vehicle_assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.driver_vehicle_assignments
    ADD CONSTRAINT driver_vehicle_assignments_pkey PRIMARY KEY (id);


--
-- Name: drivers drivers_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_pkey PRIMARY KEY (id);


--
-- Name: expense_categories expense_categories_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expense_categories
    ADD CONSTRAINT expense_categories_pkey PRIMARY KEY (id);


--
-- Name: expenses expenses_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_pkey PRIMARY KEY (id);


--
-- Name: geofence_events geofence_events_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.geofence_events
    ADD CONSTRAINT geofence_events_pkey PRIMARY KEY (id);


--
-- Name: geofence_vehicle_assignments geofence_vehicle_assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.geofence_vehicle_assignments
    ADD CONSTRAINT geofence_vehicle_assignments_pkey PRIMARY KEY (id);


--
-- Name: geofences geofences_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.geofences
    ADD CONSTRAINT geofences_pkey PRIMARY KEY (id);


--
-- Name: maintenance_records maintenance_records_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.maintenance_records
    ADD CONSTRAINT maintenance_records_pkey PRIMARY KEY (id);


--
-- Name: maintenance_schedules maintenance_schedules_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.maintenance_schedules
    ADD CONSTRAINT maintenance_schedules_pkey PRIMARY KEY (id);


--
-- Name: maintenance_types maintenance_types_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.maintenance_types
    ADD CONSTRAINT maintenance_types_pkey PRIMARY KEY (id);


--
-- Name: permissions permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.permissions
    ADD CONSTRAINT permissions_pkey PRIMARY KEY (id);


--
-- Name: report_history report_history_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.report_history
    ADD CONSTRAINT report_history_pkey PRIMARY KEY (id);


--
-- Name: role_permissions role_permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role_permissions
    ADD CONSTRAINT role_permissions_pkey PRIMARY KEY (role_id, permission_id);


--
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- Name: saved_reports saved_reports_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.saved_reports
    ADD CONSTRAINT saved_reports_pkey PRIMARY KEY (id);


--
-- Name: subscription_payments subscription_payments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscription_payments
    ADD CONSTRAINT subscription_payments_pkey PRIMARY KEY (id);


--
-- Name: subscription_plans subscription_plans_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscription_plans
    ADD CONSTRAINT subscription_plans_pkey PRIMARY KEY (id);


--
-- Name: support_ticket_replies support_ticket_replies_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.support_ticket_replies
    ADD CONSTRAINT support_ticket_replies_pkey PRIMARY KEY (id);


--
-- Name: support_tickets support_tickets_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.support_tickets
    ADD CONSTRAINT support_tickets_pkey PRIMARY KEY (id);


--
-- Name: telemetry_data telemetry_data_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.telemetry_data
    ADD CONSTRAINT telemetry_data_pkey PRIMARY KEY (id);


--
-- Name: trips trips_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trips
    ADD CONSTRAINT trips_pkey PRIMARY KEY (id);


--
-- Name: telemetry_data uq_telemetry_data_imei_timestamp; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.telemetry_data
    ADD CONSTRAINT uq_telemetry_data_imei_timestamp UNIQUE (imei, "timestamp");


--
-- Name: user_sessions user_sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_sessions
    ADD CONSTRAINT user_sessions_pkey PRIMARY KEY (id);


--
-- Name: user_subscriptions user_subscriptions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_subscriptions
    ADD CONSTRAINT user_subscriptions_pkey PRIMARY KEY (id);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: vehicle_group_assignments vehicle_group_assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vehicle_group_assignments
    ADD CONSTRAINT vehicle_group_assignments_pkey PRIMARY KEY (id);


--
-- Name: vehicle_groups vehicle_groups_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vehicle_groups
    ADD CONSTRAINT vehicle_groups_pkey PRIMARY KEY (id);


--
-- Name: vehicle_last_positions vehicle_last_positions_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vehicle_last_positions
    ADD CONSTRAINT vehicle_last_positions_pkey PRIMARY KEY (vehicle_id);


--
-- Name: vehicles vehicles_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vehicles
    ADD CONSTRAINT vehicles_pkey PRIMARY KEY (id);


--
-- Name: vendors vendors_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vendors
    ADD CONSTRAINT vendors_pkey PRIMARY KEY (id);


--
-- Name: ai_insights_driver_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ai_insights_driver_id ON public.ai_insights USING btree (driver_id);


--
-- Name: ai_insights_idx_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ai_insights_idx_created ON public.ai_insights USING btree (created_at);


--
-- Name: ai_insights_idx_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ai_insights_idx_user ON public.ai_insights USING btree (user_id);


--
-- Name: ai_insights_vehicle_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ai_insights_vehicle_id ON public.ai_insights USING btree (vehicle_id);


--
-- Name: alert_notifications_alert_rule_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX alert_notifications_alert_rule_id ON public.alert_notifications USING btree (alert_rule_id);


--
-- Name: alert_notifications_idx_is_read; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX alert_notifications_idx_is_read ON public.alert_notifications USING btree (is_read);


--
-- Name: alert_notifications_idx_triggered_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX alert_notifications_idx_triggered_at ON public.alert_notifications USING btree (triggered_at);


--
-- Name: alert_notifications_idx_vehicle; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX alert_notifications_idx_vehicle ON public.alert_notifications USING btree (vehicle_id);


--
-- Name: alert_rules_geofence_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX alert_rules_geofence_id ON public.alert_rules USING btree (geofence_id);


--
-- Name: alert_rules_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX alert_rules_user_id ON public.alert_rules USING btree (user_id);


--
-- Name: audit_logs_idx_created; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX audit_logs_idx_created ON public.audit_logs USING btree (created_at);


--
-- Name: audit_logs_idx_entity; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX audit_logs_idx_entity ON public.audit_logs USING btree (entity_type, entity_id);


--
-- Name: audit_logs_idx_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX audit_logs_idx_user ON public.audit_logs USING btree (user_id);


--
-- Name: devices_assigned_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX devices_assigned_user_id ON public.devices USING btree (assigned_user_id);


--
-- Name: devices_idx_imei; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX devices_idx_imei ON public.devices USING btree (imei);


--
-- Name: devices_imei; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX devices_imei ON public.devices USING btree (imei);


--
-- Name: documents_idx_entity; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX documents_idx_entity ON public.documents USING btree (entity_type, entity_id);


--
-- Name: documents_idx_expiry; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX documents_idx_expiry ON public.documents USING btree (expiry_date);


--
-- Name: documents_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX documents_user_id ON public.documents USING btree (user_id);


--
-- Name: driver_performance_scores_idx_driver_period; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX driver_performance_scores_idx_driver_period ON public.driver_performance_scores USING btree (driver_id, period_start);


--
-- Name: driver_performance_scores_vehicle_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX driver_performance_scores_vehicle_id ON public.driver_performance_scores USING btree (vehicle_id);


--
-- Name: driver_vehicle_assignments_idx_driver; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX driver_vehicle_assignments_idx_driver ON public.driver_vehicle_assignments USING btree (driver_id);


--
-- Name: driver_vehicle_assignments_idx_vehicle; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX driver_vehicle_assignments_idx_vehicle ON public.driver_vehicle_assignments USING btree (vehicle_id);


--
-- Name: drivers_idx_deleted_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX drivers_idx_deleted_at ON public.drivers USING btree (deleted_at);


--
-- Name: drivers_idx_ibutton; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX drivers_idx_ibutton ON public.drivers USING btree (ibutton_id);


--
-- Name: drivers_idx_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX drivers_idx_user_id ON public.drivers USING btree (user_id);


--
-- Name: drivers_uuid; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX drivers_uuid ON public.drivers USING btree (uuid);


--
-- Name: expenses_category_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX expenses_category_id ON public.expenses USING btree (category_id);


--
-- Name: expenses_driver_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX expenses_driver_id ON public.expenses USING btree (driver_id);


--
-- Name: expenses_idx_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX expenses_idx_date ON public.expenses USING btree (expense_date);


--
-- Name: expenses_idx_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX expenses_idx_user ON public.expenses USING btree (user_id);


--
-- Name: expenses_idx_vehicle; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX expenses_idx_vehicle ON public.expenses USING btree (vehicle_id);


--
-- Name: expenses_vendor_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX expenses_vendor_id ON public.expenses USING btree (vendor_id);


--
-- Name: geofence_events_geofence_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX geofence_events_geofence_id ON public.geofence_events USING btree (geofence_id);


--
-- Name: geofence_events_idx_vehicle_ts; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX geofence_events_idx_vehicle_ts ON public.geofence_events USING btree (vehicle_id, "timestamp");


--
-- Name: geofence_vehicle_assignments_uk_geofence_vehicle; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX geofence_vehicle_assignments_uk_geofence_vehicle ON public.geofence_vehicle_assignments USING btree (geofence_id, vehicle_id);


--
-- Name: geofence_vehicle_assignments_vehicle_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX geofence_vehicle_assignments_vehicle_id ON public.geofence_vehicle_assignments USING btree (vehicle_id);


--
-- Name: geofences_idx_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX geofences_idx_user_id ON public.geofences USING btree (user_id);


--
-- Name: geofences_uuid; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX geofences_uuid ON public.geofences USING btree (uuid);


--
-- Name: idx_telemetry_data_imei; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_telemetry_data_imei ON public.telemetry_data USING btree (imei);


--
-- Name: idx_telemetry_data_imei_timestamp; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_telemetry_data_imei_timestamp ON public.telemetry_data USING btree (imei, "timestamp" DESC);


--
-- Name: idx_telemetry_data_received; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_telemetry_data_received ON public.telemetry_data USING btree (server_received_at DESC);


--
-- Name: idx_telemetry_data_timestamp; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_telemetry_data_timestamp ON public.telemetry_data USING btree ("timestamp" DESC);


--
-- Name: idx_vehicles_imei; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_vehicles_imei ON public.vehicles USING btree (imei);


--
-- Name: maintenance_records_created_by; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX maintenance_records_created_by ON public.maintenance_records USING btree (created_by);


--
-- Name: maintenance_records_idx_service_date; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX maintenance_records_idx_service_date ON public.maintenance_records USING btree (service_date);


--
-- Name: maintenance_records_idx_vehicle; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX maintenance_records_idx_vehicle ON public.maintenance_records USING btree (vehicle_id);


--
-- Name: maintenance_records_maintenance_type_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX maintenance_records_maintenance_type_id ON public.maintenance_records USING btree (maintenance_type_id);


--
-- Name: maintenance_records_vendor_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX maintenance_records_vendor_id ON public.maintenance_records USING btree (vendor_id);


--
-- Name: maintenance_schedules_maintenance_type_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX maintenance_schedules_maintenance_type_id ON public.maintenance_schedules USING btree (maintenance_type_id);


--
-- Name: maintenance_schedules_vehicle_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX maintenance_schedules_vehicle_id ON public.maintenance_schedules USING btree (vehicle_id);


--
-- Name: permissions_uk_module_action; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX permissions_uk_module_action ON public.permissions USING btree (module, action);


--
-- Name: report_history_idx_report_history_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX report_history_idx_report_history_user_id ON public.report_history USING btree (user_id);


--
-- Name: role_permissions_permission_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX role_permissions_permission_id ON public.role_permissions USING btree (permission_id);


--
-- Name: roles_idx_roles_name; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX roles_idx_roles_name ON public.roles USING btree (name);


--
-- Name: roles_name; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX roles_name ON public.roles USING btree (name);


--
-- Name: saved_reports_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX saved_reports_user_id ON public.saved_reports USING btree (user_id);


--
-- Name: subscription_payments_fk_subscription_payments_confirm_3298a399; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX subscription_payments_fk_subscription_payments_confirm_3298a399 ON public.subscription_payments USING btree (confirmed_by);


--
-- Name: subscription_payments_fk_subscription_payments_plan; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX subscription_payments_fk_subscription_payments_plan ON public.subscription_payments USING btree (plan_id);


--
-- Name: subscription_payments_idx_subscription_payments_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX subscription_payments_idx_subscription_payments_user_id ON public.subscription_payments USING btree (user_id);


--
-- Name: support_ticket_replies_ticket_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX support_ticket_replies_ticket_id ON public.support_ticket_replies USING btree (ticket_id);


--
-- Name: support_ticket_replies_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX support_ticket_replies_user_id ON public.support_ticket_replies USING btree (user_id);


--
-- Name: support_tickets_assigned_to; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX support_tickets_assigned_to ON public.support_tickets USING btree (assigned_to);


--
-- Name: support_tickets_idx_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX support_tickets_idx_status ON public.support_tickets USING btree (status);


--
-- Name: support_tickets_idx_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX support_tickets_idx_user ON public.support_tickets USING btree (user_id);


--
-- Name: support_tickets_uuid; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX support_tickets_uuid ON public.support_tickets USING btree (uuid);


--
-- Name: trips_idx_driver; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX trips_idx_driver ON public.trips USING btree (driver_id);


--
-- Name: trips_idx_status; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX trips_idx_status ON public.trips USING btree (status);


--
-- Name: trips_idx_vehicle_ts; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX trips_idx_vehicle_ts ON public.trips USING btree (vehicle_id, start_timestamp);


--
-- Name: trips_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX trips_user_id ON public.trips USING btree (user_id);


--
-- Name: trips_uuid; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX trips_uuid ON public.trips USING btree (uuid);


--
-- Name: user_sessions_idx_token_hash; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX user_sessions_idx_token_hash ON public.user_sessions USING btree (token_hash);


--
-- Name: user_sessions_idx_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX user_sessions_idx_user_id ON public.user_sessions USING btree (user_id);


--
-- Name: user_subscriptions_fk_user_subscriptions_assigned_by_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX user_subscriptions_fk_user_subscriptions_assigned_by_user ON public.user_subscriptions USING btree (assigned_by);


--
-- Name: user_subscriptions_fk_user_subscriptions_plan; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX user_subscriptions_fk_user_subscriptions_plan ON public.user_subscriptions USING btree (plan_id);


--
-- Name: user_subscriptions_fk_user_subscriptions_user; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX user_subscriptions_fk_user_subscriptions_user ON public.user_subscriptions USING btree (user_id);


--
-- Name: users_email; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX users_email ON public.users USING btree (email);


--
-- Name: users_fk_users_role; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX users_fk_users_role ON public.users USING btree (role_id);


--
-- Name: users_idx_deleted_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX users_idx_deleted_at ON public.users USING btree (deleted_at);


--
-- Name: users_idx_email; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX users_idx_email ON public.users USING btree (email);


--
-- Name: users_idx_users_deleted_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX users_idx_users_deleted_at ON public.users USING btree (deleted_at);


--
-- Name: users_idx_users_email; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX users_idx_users_email ON public.users USING btree (email);


--
-- Name: users_idx_users_uuid; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX users_idx_users_uuid ON public.users USING btree (uuid);


--
-- Name: users_idx_uuid; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX users_idx_uuid ON public.users USING btree (uuid);


--
-- Name: users_uuid; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX users_uuid ON public.users USING btree (uuid);


--
-- Name: users_uuid_2; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX users_uuid_2 ON public.users USING btree (uuid);


--
-- Name: vehicle_group_assignments_idx_vehicle_group_assignment_c29b64df; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX vehicle_group_assignments_idx_vehicle_group_assignment_c29b64df ON public.vehicle_group_assignments USING btree (vehicle_group_id);


--
-- Name: vehicle_group_assignments_idx_vehicle_group_assignment_d7d692ac; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX vehicle_group_assignments_idx_vehicle_group_assignment_d7d692ac ON public.vehicle_group_assignments USING btree (vehicle_id);


--
-- Name: vehicle_groups_idx_vehicle_groups_deleted_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX vehicle_groups_idx_vehicle_groups_deleted_at ON public.vehicle_groups USING btree (deleted_at);


--
-- Name: vehicle_groups_idx_vehicle_groups_uuid; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX vehicle_groups_idx_vehicle_groups_uuid ON public.vehicle_groups USING btree (uuid);


--
-- Name: vehicles_idx_deleted_at; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX vehicles_idx_deleted_at ON public.vehicles USING btree (deleted_at);


--
-- Name: vehicles_idx_device_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX vehicles_idx_device_id ON public.vehicles USING btree (device_id);


--
-- Name: vehicles_idx_registration; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX vehicles_idx_registration ON public.vehicles USING btree (registration_number);


--
-- Name: vehicles_idx_user_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX vehicles_idx_user_id ON public.vehicles USING btree (user_id);


--
-- Name: vehicles_uuid; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX vehicles_uuid ON public.vehicles USING btree (uuid);


--
-- Name: vehicles_vendor_id; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX vehicles_vendor_id ON public.vehicles USING btree (vendor_id);


--
-- Name: vendors_created_by; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX vendors_created_by ON public.vendors USING btree (created_by);


--
-- Name: alert_rules alert_rules_set_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER alert_rules_set_updated_at BEFORE UPDATE ON public.alert_rules FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: devices devices_set_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER devices_set_updated_at BEFORE UPDATE ON public.devices FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: documents documents_set_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER documents_set_updated_at BEFORE UPDATE ON public.documents FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: drivers drivers_set_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER drivers_set_updated_at BEFORE UPDATE ON public.drivers FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: expenses expenses_set_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER expenses_set_updated_at BEFORE UPDATE ON public.expenses FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: geofences geofences_set_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER geofences_set_updated_at BEFORE UPDATE ON public.geofences FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: maintenance_records maintenance_records_set_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER maintenance_records_set_updated_at BEFORE UPDATE ON public.maintenance_records FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: maintenance_schedules maintenance_schedules_set_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER maintenance_schedules_set_updated_at BEFORE UPDATE ON public.maintenance_schedules FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: saved_reports saved_reports_set_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER saved_reports_set_updated_at BEFORE UPDATE ON public.saved_reports FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: support_tickets support_tickets_set_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER support_tickets_set_updated_at BEFORE UPDATE ON public.support_tickets FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: telemetry_data trg_sync_last_position; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trg_sync_last_position AFTER INSERT ON public.telemetry_data FOR EACH ROW EXECUTE FUNCTION public.sync_vehicle_last_position();


--
-- Name: trips trips_set_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER trips_set_updated_at BEFORE UPDATE ON public.trips FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: vehicle_last_positions vehicle_last_positions_set_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER vehicle_last_positions_set_updated_at BEFORE UPDATE ON public.vehicle_last_positions FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: vehicles vehicles_set_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER vehicles_set_updated_at BEFORE UPDATE ON public.vehicles FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: vendors vendors_set_updated_at; Type: TRIGGER; Schema: public; Owner: -
--

CREATE TRIGGER vendors_set_updated_at BEFORE UPDATE ON public.vendors FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: ai_insights ai_insights_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ai_insights
    ADD CONSTRAINT ai_insights_ibfk_1 FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: ai_insights ai_insights_ibfk_2; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ai_insights
    ADD CONSTRAINT ai_insights_ibfk_2 FOREIGN KEY (vehicle_id) REFERENCES public.vehicles(id) ON DELETE CASCADE;


--
-- Name: ai_insights ai_insights_ibfk_3; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.ai_insights
    ADD CONSTRAINT ai_insights_ibfk_3 FOREIGN KEY (driver_id) REFERENCES public.drivers(id) ON DELETE CASCADE;


--
-- Name: alert_notifications alert_notifications_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alert_notifications
    ADD CONSTRAINT alert_notifications_ibfk_1 FOREIGN KEY (alert_rule_id) REFERENCES public.alert_rules(id) ON DELETE SET NULL;


--
-- Name: alert_notifications alert_notifications_ibfk_2; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alert_notifications
    ADD CONSTRAINT alert_notifications_ibfk_2 FOREIGN KEY (vehicle_id) REFERENCES public.vehicles(id) ON DELETE SET NULL;


--
-- Name: alert_rules alert_rules_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alert_rules
    ADD CONSTRAINT alert_rules_ibfk_1 FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: alert_rules alert_rules_ibfk_2; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.alert_rules
    ADD CONSTRAINT alert_rules_ibfk_2 FOREIGN KEY (geofence_id) REFERENCES public.geofences(id) ON DELETE SET NULL;


--
-- Name: devices devices_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.devices
    ADD CONSTRAINT devices_ibfk_1 FOREIGN KEY (assigned_user_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: documents documents_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT documents_ibfk_1 FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: driver_performance_scores driver_performance_scores_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.driver_performance_scores
    ADD CONSTRAINT driver_performance_scores_ibfk_1 FOREIGN KEY (driver_id) REFERENCES public.drivers(id) ON DELETE CASCADE;


--
-- Name: driver_performance_scores driver_performance_scores_ibfk_2; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.driver_performance_scores
    ADD CONSTRAINT driver_performance_scores_ibfk_2 FOREIGN KEY (vehicle_id) REFERENCES public.vehicles(id) ON DELETE SET NULL;


--
-- Name: driver_vehicle_assignments driver_vehicle_assignments_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.driver_vehicle_assignments
    ADD CONSTRAINT driver_vehicle_assignments_ibfk_1 FOREIGN KEY (driver_id) REFERENCES public.drivers(id) ON DELETE CASCADE;


--
-- Name: driver_vehicle_assignments driver_vehicle_assignments_ibfk_2; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.driver_vehicle_assignments
    ADD CONSTRAINT driver_vehicle_assignments_ibfk_2 FOREIGN KEY (vehicle_id) REFERENCES public.vehicles(id) ON DELETE CASCADE;


--
-- Name: drivers drivers_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_ibfk_1 FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: expenses expenses_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_ibfk_1 FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: expenses expenses_ibfk_2; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_ibfk_2 FOREIGN KEY (vehicle_id) REFERENCES public.vehicles(id) ON DELETE SET NULL;


--
-- Name: expenses expenses_ibfk_3; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_ibfk_3 FOREIGN KEY (driver_id) REFERENCES public.drivers(id) ON DELETE SET NULL;


--
-- Name: expenses expenses_ibfk_4; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_ibfk_4 FOREIGN KEY (vendor_id) REFERENCES public.vendors(id) ON DELETE SET NULL;


--
-- Name: expenses expenses_ibfk_5; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_ibfk_5 FOREIGN KEY (category_id) REFERENCES public.expense_categories(id) ON DELETE SET NULL;


--
-- Name: subscription_payments fk_subscription_payments_confirmed_by_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscription_payments
    ADD CONSTRAINT fk_subscription_payments_confirmed_by_user FOREIGN KEY (confirmed_by) REFERENCES public.users(id);


--
-- Name: subscription_payments fk_subscription_payments_plan; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscription_payments
    ADD CONSTRAINT fk_subscription_payments_plan FOREIGN KEY (plan_id) REFERENCES public.subscription_plans(id);


--
-- Name: subscription_payments fk_subscription_payments_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.subscription_payments
    ADD CONSTRAINT fk_subscription_payments_user FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: user_subscriptions fk_user_subscriptions_assigned_by_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_subscriptions
    ADD CONSTRAINT fk_user_subscriptions_assigned_by_user FOREIGN KEY (assigned_by) REFERENCES public.users(id);


--
-- Name: user_subscriptions fk_user_subscriptions_plan; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_subscriptions
    ADD CONSTRAINT fk_user_subscriptions_plan FOREIGN KEY (plan_id) REFERENCES public.subscription_plans(id);


--
-- Name: user_subscriptions fk_user_subscriptions_user; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_subscriptions
    ADD CONSTRAINT fk_user_subscriptions_user FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: users fk_users_role; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT fk_users_role FOREIGN KEY (role_id) REFERENCES public.roles(id);


--
-- Name: geofence_events geofence_events_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.geofence_events
    ADD CONSTRAINT geofence_events_ibfk_1 FOREIGN KEY (geofence_id) REFERENCES public.geofences(id) ON DELETE CASCADE;


--
-- Name: geofence_events geofence_events_ibfk_2; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.geofence_events
    ADD CONSTRAINT geofence_events_ibfk_2 FOREIGN KEY (vehicle_id) REFERENCES public.vehicles(id) ON DELETE CASCADE;


--
-- Name: geofence_vehicle_assignments geofence_vehicle_assignments_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.geofence_vehicle_assignments
    ADD CONSTRAINT geofence_vehicle_assignments_ibfk_1 FOREIGN KEY (geofence_id) REFERENCES public.geofences(id) ON DELETE CASCADE;


--
-- Name: geofence_vehicle_assignments geofence_vehicle_assignments_ibfk_2; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.geofence_vehicle_assignments
    ADD CONSTRAINT geofence_vehicle_assignments_ibfk_2 FOREIGN KEY (vehicle_id) REFERENCES public.vehicles(id) ON DELETE CASCADE;


--
-- Name: geofences geofences_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.geofences
    ADD CONSTRAINT geofences_ibfk_1 FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: maintenance_records maintenance_records_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.maintenance_records
    ADD CONSTRAINT maintenance_records_ibfk_1 FOREIGN KEY (vehicle_id) REFERENCES public.vehicles(id) ON DELETE CASCADE;


--
-- Name: maintenance_records maintenance_records_ibfk_2; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.maintenance_records
    ADD CONSTRAINT maintenance_records_ibfk_2 FOREIGN KEY (maintenance_type_id) REFERENCES public.maintenance_types(id) ON DELETE SET NULL;


--
-- Name: maintenance_records maintenance_records_ibfk_3; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.maintenance_records
    ADD CONSTRAINT maintenance_records_ibfk_3 FOREIGN KEY (vendor_id) REFERENCES public.vendors(id) ON DELETE SET NULL;


--
-- Name: maintenance_records maintenance_records_ibfk_4; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.maintenance_records
    ADD CONSTRAINT maintenance_records_ibfk_4 FOREIGN KEY (created_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: maintenance_schedules maintenance_schedules_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.maintenance_schedules
    ADD CONSTRAINT maintenance_schedules_ibfk_1 FOREIGN KEY (vehicle_id) REFERENCES public.vehicles(id) ON DELETE CASCADE;


--
-- Name: maintenance_schedules maintenance_schedules_ibfk_2; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.maintenance_schedules
    ADD CONSTRAINT maintenance_schedules_ibfk_2 FOREIGN KEY (maintenance_type_id) REFERENCES public.maintenance_types(id) ON DELETE SET NULL;


--
-- Name: role_permissions role_permissions_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role_permissions
    ADD CONSTRAINT role_permissions_ibfk_1 FOREIGN KEY (role_id) REFERENCES public.roles(id) ON DELETE CASCADE;


--
-- Name: role_permissions role_permissions_ibfk_2; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.role_permissions
    ADD CONSTRAINT role_permissions_ibfk_2 FOREIGN KEY (permission_id) REFERENCES public.permissions(id) ON DELETE CASCADE;


--
-- Name: saved_reports saved_reports_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.saved_reports
    ADD CONSTRAINT saved_reports_ibfk_1 FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: support_ticket_replies support_ticket_replies_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.support_ticket_replies
    ADD CONSTRAINT support_ticket_replies_ibfk_1 FOREIGN KEY (ticket_id) REFERENCES public.support_tickets(id) ON DELETE CASCADE;


--
-- Name: support_ticket_replies support_ticket_replies_ibfk_2; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.support_ticket_replies
    ADD CONSTRAINT support_ticket_replies_ibfk_2 FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: support_tickets support_tickets_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.support_tickets
    ADD CONSTRAINT support_tickets_ibfk_1 FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: support_tickets support_tickets_ibfk_2; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.support_tickets
    ADD CONSTRAINT support_tickets_ibfk_2 FOREIGN KEY (assigned_to) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: trips trips_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trips
    ADD CONSTRAINT trips_ibfk_1 FOREIGN KEY (vehicle_id) REFERENCES public.vehicles(id) ON DELETE CASCADE;


--
-- Name: trips trips_ibfk_2; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trips
    ADD CONSTRAINT trips_ibfk_2 FOREIGN KEY (driver_id) REFERENCES public.drivers(id) ON DELETE SET NULL;


--
-- Name: trips trips_ibfk_3; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.trips
    ADD CONSTRAINT trips_ibfk_3 FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: user_sessions user_sessions_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_sessions
    ADD CONSTRAINT user_sessions_ibfk_1 FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: user_subscriptions user_subscriptions_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_subscriptions
    ADD CONSTRAINT user_subscriptions_ibfk_1 FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: user_subscriptions user_subscriptions_ibfk_2; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.user_subscriptions
    ADD CONSTRAINT user_subscriptions_ibfk_2 FOREIGN KEY (plan_id) REFERENCES public.subscription_plans(id) ON DELETE RESTRICT;


--
-- Name: users users_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_ibfk_1 FOREIGN KEY (role_id) REFERENCES public.roles(id) ON DELETE SET NULL;


--
-- Name: vehicle_last_positions vehicle_last_positions_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vehicle_last_positions
    ADD CONSTRAINT vehicle_last_positions_ibfk_1 FOREIGN KEY (vehicle_id) REFERENCES public.vehicles(id) ON DELETE CASCADE;


--
-- Name: vehicles vehicles_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vehicles
    ADD CONSTRAINT vehicles_ibfk_1 FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: vehicles vehicles_ibfk_2; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vehicles
    ADD CONSTRAINT vehicles_ibfk_2 FOREIGN KEY (device_id) REFERENCES public.devices(id) ON DELETE SET NULL;


--
-- Name: vehicles vehicles_ibfk_3; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vehicles
    ADD CONSTRAINT vehicles_ibfk_3 FOREIGN KEY (vendor_id) REFERENCES public.vendors(id) ON DELETE SET NULL;


--
-- Name: vendors vendors_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.vendors
    ADD CONSTRAINT vendors_ibfk_1 FOREIGN KEY (created_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- PostgreSQL database dump complete
--

\unrestrict qCsTUQsAbr6KEHx0cEOm60EhbD4ll872lJeNL4dbVoGWEIEla1Wl5dZG0cN0cyp

