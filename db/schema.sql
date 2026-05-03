--
-- PostgreSQL database dump
--

\restrict VcdDH7FDR2ZR4J8u40HVfEhEn5UX3sO0PDImNy357GTEhemdY5oMEEP5Vm9klIC

-- Dumped from database version 18.3
-- Dumped by pg_dump version 18.3

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: pgcrypto; Type: EXTENSION; Schema: -; Owner: -
--

CREATE EXTENSION IF NOT EXISTS pgcrypto WITH SCHEMA public;


--
-- Name: EXTENSION pgcrypto; Type: COMMENT; Schema: -; Owner: 
--

COMMENT ON EXTENSION pgcrypto IS 'cryptographic functions';


--
-- Name: ai_insights_severity_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.ai_insights_severity_enum AS ENUM (
    'info',
    'warning',
    'critical'
);


ALTER TYPE public.ai_insights_severity_enum OWNER TO postgres;

--
-- Name: alert_notifications_severity_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.alert_notifications_severity_enum AS ENUM (
    'info',
    'warning',
    'critical'
);


ALTER TYPE public.alert_notifications_severity_enum OWNER TO postgres;

--
-- Name: alert_rules_alert_type_enum; Type: TYPE; Schema: public; Owner: postgres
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


ALTER TYPE public.alert_rules_alert_type_enum OWNER TO postgres;

--
-- Name: documents_entity_type_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.documents_entity_type_enum AS ENUM (
    'vehicle',
    'driver',
    'vendor',
    'company'
);


ALTER TYPE public.documents_entity_type_enum OWNER TO postgres;

--
-- Name: driver_performance_scores_period_type_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.driver_performance_scores_period_type_enum AS ENUM (
    'daily',
    'weekly',
    'monthly'
);


ALTER TYPE public.driver_performance_scores_period_type_enum OWNER TO postgres;

--
-- Name: drivers_status_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.drivers_status_enum AS ENUM (
    'active',
    'inactive',
    'on_leave',
    'terminated'
);


ALTER TYPE public.drivers_status_enum OWNER TO postgres;

--
-- Name: expenses_payment_method_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.expenses_payment_method_enum AS ENUM (
    'cash',
    'card',
    'bank_transfer',
    'other'
);


ALTER TYPE public.expenses_payment_method_enum OWNER TO postgres;

--
-- Name: geofence_events_event_type_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.geofence_events_event_type_enum AS ENUM (
    'enter',
    'exit'
);


ALTER TYPE public.geofence_events_event_type_enum OWNER TO postgres;

--
-- Name: geofences_shape_type_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.geofences_shape_type_enum AS ENUM (
    'circle',
    'polygon',
    'rectangle'
);


ALTER TYPE public.geofences_shape_type_enum OWNER TO postgres;

--
-- Name: maintenance_records_status_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.maintenance_records_status_enum AS ENUM (
    'scheduled',
    'in_progress',
    'completed',
    'cancelled'
);


ALTER TYPE public.maintenance_records_status_enum OWNER TO postgres;

--
-- Name: saved_reports_report_type_enum; Type: TYPE; Schema: public; Owner: postgres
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


ALTER TYPE public.saved_reports_report_type_enum OWNER TO postgres;

--
-- Name: support_tickets_category_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.support_tickets_category_enum AS ENUM (
    'technical',
    'billing',
    'account',
    'feature_request',
    'bug',
    'other'
);


ALTER TYPE public.support_tickets_category_enum OWNER TO postgres;

--
-- Name: support_tickets_priority_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.support_tickets_priority_enum AS ENUM (
    'low',
    'medium',
    'high',
    'urgent'
);


ALTER TYPE public.support_tickets_priority_enum OWNER TO postgres;

--
-- Name: support_tickets_status_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.support_tickets_status_enum AS ENUM (
    'open',
    'in_progress',
    'waiting',
    'resolved',
    'closed'
);


ALTER TYPE public.support_tickets_status_enum OWNER TO postgres;

--
-- Name: trips_status_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.trips_status_enum AS ENUM (
    'ongoing',
    'completed',
    'cancelled'
);


ALTER TYPE public.trips_status_enum OWNER TO postgres;

--
-- Name: trips_trip_type_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.trips_trip_type_enum AS ENUM (
    'automatic',
    'manual'
);


ALTER TYPE public.trips_trip_type_enum OWNER TO postgres;

--
-- Name: user_subscriptions_billing_cycle_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.user_subscriptions_billing_cycle_enum AS ENUM (
    'monthly',
    'yearly'
);


ALTER TYPE public.user_subscriptions_billing_cycle_enum OWNER TO postgres;

--
-- Name: user_subscriptions_status_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.user_subscriptions_status_enum AS ENUM (
    'active',
    'cancelled',
    'expired',
    'trial',
    'pending_payment'
);


ALTER TYPE public.user_subscriptions_status_enum OWNER TO postgres;

--
-- Name: vehicles_fuel_type_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.vehicles_fuel_type_enum AS ENUM (
    'petrol',
    'diesel',
    'electric',
    'hybrid',
    'cng',
    'lpg'
);


ALTER TYPE public.vehicles_fuel_type_enum OWNER TO postgres;

--
-- Name: vehicles_status_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.vehicles_status_enum AS ENUM (
    'active',
    'inactive',
    'maintenance',
    'decommissioned'
);


ALTER TYPE public.vehicles_status_enum OWNER TO postgres;

--
-- Name: vehicles_vehicle_type_enum; Type: TYPE; Schema: public; Owner: postgres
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


ALTER TYPE public.vehicles_vehicle_type_enum OWNER TO postgres;

--
-- Name: vendors_vendor_type_enum; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public.vendors_vendor_type_enum AS ENUM (
    'fuel',
    'maintenance',
    'insurance',
    'leasing',
    'other'
);


ALTER TYPE public.vendors_vendor_type_enum OWNER TO postgres;

--
-- Name: set_updated_at(); Type: FUNCTION; Schema: public; Owner: postgres
--

CREATE FUNCTION public.set_updated_at() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN
  NEW.updated_at = CURRENT_TIMESTAMP;
  RETURN NEW;
END;
$$;


ALTER FUNCTION public.set_updated_at() OWNER TO postgres;

--
-- Name: sync_vehicle_last_position(); Type: FUNCTION; Schema: public; Owner: postgres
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


ALTER FUNCTION public.sync_vehicle_last_position() OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: ai_insights; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.ai_insights OWNER TO postgres;

--
-- Name: ai_insights_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: alert_notifications; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.alert_notifications OWNER TO postgres;

--
-- Name: alert_notifications_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: alert_rules; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.alert_rules OWNER TO postgres;

--
-- Name: alert_rules_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: audit_logs; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.audit_logs OWNER TO postgres;

--
-- Name: audit_logs_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: devices; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.devices OWNER TO postgres;

--
-- Name: devices_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: documents; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.documents OWNER TO postgres;

--
-- Name: documents_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: driver_performance_scores; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.driver_performance_scores OWNER TO postgres;

--
-- Name: driver_performance_scores_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: driver_vehicle_assignments; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.driver_vehicle_assignments OWNER TO postgres;

--
-- Name: driver_vehicle_assignments_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: drivers; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.drivers OWNER TO postgres;

--
-- Name: drivers_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: expense_categories; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.expense_categories (
    id bigint NOT NULL,
    name character varying(100) NOT NULL,
    icon character varying(50),
    color character varying(20),
    is_active boolean DEFAULT true
);


ALTER TABLE public.expense_categories OWNER TO postgres;

--
-- Name: expense_categories_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: expenses; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.expenses OWNER TO postgres;

--
-- Name: expenses_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: geofence_events; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.geofence_events OWNER TO postgres;

--
-- Name: geofence_events_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: geofence_vehicle_assignments; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.geofence_vehicle_assignments (
    id bigint NOT NULL,
    geofence_id bigint NOT NULL,
    vehicle_id bigint NOT NULL,
    alert_on_enter boolean DEFAULT true,
    alert_on_exit boolean DEFAULT true,
    assigned_at timestamp without time zone DEFAULT CURRENT_TIMESTAMP
);


ALTER TABLE public.geofence_vehicle_assignments OWNER TO postgres;

--
-- Name: geofence_vehicle_assignments_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: geofences; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.geofences OWNER TO postgres;

--
-- Name: geofences_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: maintenance_records; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.maintenance_records OWNER TO postgres;

--
-- Name: maintenance_records_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: maintenance_schedules; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.maintenance_schedules OWNER TO postgres;

--
-- Name: maintenance_schedules_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: maintenance_types; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.maintenance_types (
    id bigint NOT NULL,
    name character varying(200) NOT NULL,
    description text,
    is_active boolean DEFAULT true
);


ALTER TABLE public.maintenance_types OWNER TO postgres;

--
-- Name: maintenance_types_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: permissions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.permissions (
    id bigint NOT NULL,
    module character varying(100) NOT NULL,
    action character varying(100) NOT NULL,
    description text
);


ALTER TABLE public.permissions OWNER TO postgres;

--
-- Name: permissions_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: report_history; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.report_history (
    id bigint NOT NULL,
    user_id bigint NOT NULL,
    report_type character varying(100) NOT NULL,
    generated_at timestamp without time zone NOT NULL,
    parameters jsonb,
    row_count bigint DEFAULT 0
);


ALTER TABLE public.report_history OWNER TO postgres;

--
-- Name: report_history_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: role_permissions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.role_permissions (
    role_id bigint NOT NULL,
    permission_id bigint NOT NULL
);


ALTER TABLE public.role_permissions OWNER TO postgres;

--
-- Name: roles; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.roles OWNER TO postgres;

--
-- Name: roles_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: saved_reports; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.saved_reports OWNER TO postgres;

--
-- Name: saved_reports_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: subscription_payments; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.subscription_payments OWNER TO postgres;

--
-- Name: subscription_payments_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: subscription_plans; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.subscription_plans OWNER TO postgres;

--
-- Name: subscription_plans_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: support_ticket_replies; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.support_ticket_replies OWNER TO postgres;

--
-- Name: support_ticket_replies_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: support_tickets; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.support_tickets OWNER TO postgres;

--
-- Name: support_tickets_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: telemetry_data; Type: TABLE; Schema: public; Owner: postgres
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
    altitude_m integer,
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


ALTER TABLE public.telemetry_data OWNER TO postgres;

--
-- Name: telemetry_data_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
--

CREATE SEQUENCE public.telemetry_data_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


ALTER SEQUENCE public.telemetry_data_id_seq OWNER TO postgres;

--
-- Name: telemetry_data_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: postgres
--

ALTER SEQUENCE public.telemetry_data_id_seq OWNED BY public.telemetry_data.id;


--
-- Name: trips; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.trips OWNER TO postgres;

--
-- Name: trips_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: user_sessions; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.user_sessions OWNER TO postgres;

--
-- Name: user_sessions_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: user_subscriptions; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.user_subscriptions OWNER TO postgres;

--
-- Name: user_subscriptions_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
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
    deleted_at timestamp without time zone,
    country character varying(100) DEFAULT ''::character varying
);


ALTER TABLE public.users OWNER TO postgres;

--
-- Name: users_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: vehicle_group_assignments; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.vehicle_group_assignments (
    id bigint NOT NULL,
    vehicle_group_id bigint NOT NULL,
    vehicle_id bigint NOT NULL,
    assigned_at timestamp without time zone
);


ALTER TABLE public.vehicle_group_assignments OWNER TO postgres;

--
-- Name: vehicle_group_assignments_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: vehicle_groups; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.vehicle_groups OWNER TO postgres;

--
-- Name: vehicle_groups_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: vehicle_last_positions; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.vehicle_last_positions OWNER TO postgres;

--
-- Name: vehicles; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.vehicles OWNER TO postgres;

--
-- Name: vehicles_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: vendors; Type: TABLE; Schema: public; Owner: postgres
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


ALTER TABLE public.vendors OWNER TO postgres;

--
-- Name: vendors_id_seq; Type: SEQUENCE; Schema: public; Owner: postgres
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
-- Name: telemetry_data id; Type: DEFAULT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.telemetry_data ALTER COLUMN id SET DEFAULT nextval('public.telemetry_data_id_seq'::regclass);


--
-- Name: ai_insights ai_insights_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ai_insights
    ADD CONSTRAINT ai_insights_pkey PRIMARY KEY (id);


--
-- Name: alert_notifications alert_notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.alert_notifications
    ADD CONSTRAINT alert_notifications_pkey PRIMARY KEY (id);


--
-- Name: alert_rules alert_rules_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.alert_rules
    ADD CONSTRAINT alert_rules_pkey PRIMARY KEY (id);


--
-- Name: audit_logs audit_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.audit_logs
    ADD CONSTRAINT audit_logs_pkey PRIMARY KEY (id);


--
-- Name: devices devices_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.devices
    ADD CONSTRAINT devices_pkey PRIMARY KEY (id);


--
-- Name: documents documents_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT documents_pkey PRIMARY KEY (id);


--
-- Name: driver_performance_scores driver_performance_scores_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.driver_performance_scores
    ADD CONSTRAINT driver_performance_scores_pkey PRIMARY KEY (id);


--
-- Name: driver_vehicle_assignments driver_vehicle_assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.driver_vehicle_assignments
    ADD CONSTRAINT driver_vehicle_assignments_pkey PRIMARY KEY (id);


--
-- Name: drivers drivers_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_pkey PRIMARY KEY (id);


--
-- Name: expense_categories expense_categories_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.expense_categories
    ADD CONSTRAINT expense_categories_pkey PRIMARY KEY (id);


--
-- Name: expenses expenses_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_pkey PRIMARY KEY (id);


--
-- Name: geofence_events geofence_events_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.geofence_events
    ADD CONSTRAINT geofence_events_pkey PRIMARY KEY (id);


--
-- Name: geofence_vehicle_assignments geofence_vehicle_assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.geofence_vehicle_assignments
    ADD CONSTRAINT geofence_vehicle_assignments_pkey PRIMARY KEY (id);


--
-- Name: geofences geofences_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.geofences
    ADD CONSTRAINT geofences_pkey PRIMARY KEY (id);


--
-- Name: maintenance_records maintenance_records_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.maintenance_records
    ADD CONSTRAINT maintenance_records_pkey PRIMARY KEY (id);


--
-- Name: maintenance_schedules maintenance_schedules_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.maintenance_schedules
    ADD CONSTRAINT maintenance_schedules_pkey PRIMARY KEY (id);


--
-- Name: maintenance_types maintenance_types_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.maintenance_types
    ADD CONSTRAINT maintenance_types_pkey PRIMARY KEY (id);


--
-- Name: permissions permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.permissions
    ADD CONSTRAINT permissions_pkey PRIMARY KEY (id);


--
-- Name: report_history report_history_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.report_history
    ADD CONSTRAINT report_history_pkey PRIMARY KEY (id);


--
-- Name: role_permissions role_permissions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.role_permissions
    ADD CONSTRAINT role_permissions_pkey PRIMARY KEY (role_id, permission_id);


--
-- Name: roles roles_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.roles
    ADD CONSTRAINT roles_pkey PRIMARY KEY (id);


--
-- Name: saved_reports saved_reports_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.saved_reports
    ADD CONSTRAINT saved_reports_pkey PRIMARY KEY (id);


--
-- Name: subscription_payments subscription_payments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.subscription_payments
    ADD CONSTRAINT subscription_payments_pkey PRIMARY KEY (id);


--
-- Name: subscription_plans subscription_plans_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.subscription_plans
    ADD CONSTRAINT subscription_plans_pkey PRIMARY KEY (id);


--
-- Name: support_ticket_replies support_ticket_replies_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.support_ticket_replies
    ADD CONSTRAINT support_ticket_replies_pkey PRIMARY KEY (id);


--
-- Name: support_tickets support_tickets_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.support_tickets
    ADD CONSTRAINT support_tickets_pkey PRIMARY KEY (id);


--
-- Name: telemetry_data telemetry_data_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.telemetry_data
    ADD CONSTRAINT telemetry_data_pkey PRIMARY KEY (id);


--
-- Name: trips trips_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.trips
    ADD CONSTRAINT trips_pkey PRIMARY KEY (id);


--
-- Name: telemetry_data uq_telemetry_data_imei_timestamp; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.telemetry_data
    ADD CONSTRAINT uq_telemetry_data_imei_timestamp UNIQUE (imei, "timestamp");


--
-- Name: user_sessions user_sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_sessions
    ADD CONSTRAINT user_sessions_pkey PRIMARY KEY (id);


--
-- Name: user_subscriptions user_subscriptions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_subscriptions
    ADD CONSTRAINT user_subscriptions_pkey PRIMARY KEY (id);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: vehicle_group_assignments vehicle_group_assignments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vehicle_group_assignments
    ADD CONSTRAINT vehicle_group_assignments_pkey PRIMARY KEY (id);


--
-- Name: vehicle_groups vehicle_groups_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vehicle_groups
    ADD CONSTRAINT vehicle_groups_pkey PRIMARY KEY (id);


--
-- Name: vehicle_last_positions vehicle_last_positions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vehicle_last_positions
    ADD CONSTRAINT vehicle_last_positions_pkey PRIMARY KEY (vehicle_id);


--
-- Name: vehicles vehicles_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vehicles
    ADD CONSTRAINT vehicles_pkey PRIMARY KEY (id);


--
-- Name: vendors vendors_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vendors
    ADD CONSTRAINT vendors_pkey PRIMARY KEY (id);


--
-- Name: ai_insights_driver_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ai_insights_driver_id ON public.ai_insights USING btree (driver_id);


--
-- Name: ai_insights_idx_created; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ai_insights_idx_created ON public.ai_insights USING btree (created_at);


--
-- Name: ai_insights_idx_user; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ai_insights_idx_user ON public.ai_insights USING btree (user_id);


--
-- Name: ai_insights_vehicle_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX ai_insights_vehicle_id ON public.ai_insights USING btree (vehicle_id);


--
-- Name: alert_notifications_alert_rule_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX alert_notifications_alert_rule_id ON public.alert_notifications USING btree (alert_rule_id);


--
-- Name: alert_notifications_idx_is_read; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX alert_notifications_idx_is_read ON public.alert_notifications USING btree (is_read);


--
-- Name: alert_notifications_idx_triggered_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX alert_notifications_idx_triggered_at ON public.alert_notifications USING btree (triggered_at);


--
-- Name: alert_notifications_idx_vehicle; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX alert_notifications_idx_vehicle ON public.alert_notifications USING btree (vehicle_id);


--
-- Name: alert_rules_geofence_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX alert_rules_geofence_id ON public.alert_rules USING btree (geofence_id);


--
-- Name: alert_rules_user_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX alert_rules_user_id ON public.alert_rules USING btree (user_id);


--
-- Name: audit_logs_idx_created; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX audit_logs_idx_created ON public.audit_logs USING btree (created_at);


--
-- Name: audit_logs_idx_entity; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX audit_logs_idx_entity ON public.audit_logs USING btree (entity_type, entity_id);


--
-- Name: audit_logs_idx_user; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX audit_logs_idx_user ON public.audit_logs USING btree (user_id);


--
-- Name: devices_assigned_user_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX devices_assigned_user_id ON public.devices USING btree (assigned_user_id);


--
-- Name: devices_idx_imei; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX devices_idx_imei ON public.devices USING btree (imei);


--
-- Name: devices_imei; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX devices_imei ON public.devices USING btree (imei);


--
-- Name: documents_idx_entity; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX documents_idx_entity ON public.documents USING btree (entity_type, entity_id);


--
-- Name: documents_idx_expiry; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX documents_idx_expiry ON public.documents USING btree (expiry_date);


--
-- Name: documents_user_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX documents_user_id ON public.documents USING btree (user_id);


--
-- Name: driver_performance_scores_idx_driver_period; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX driver_performance_scores_idx_driver_period ON public.driver_performance_scores USING btree (driver_id, period_start);


--
-- Name: driver_performance_scores_vehicle_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX driver_performance_scores_vehicle_id ON public.driver_performance_scores USING btree (vehicle_id);


--
-- Name: driver_vehicle_assignments_idx_driver; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX driver_vehicle_assignments_idx_driver ON public.driver_vehicle_assignments USING btree (driver_id);


--
-- Name: driver_vehicle_assignments_idx_vehicle; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX driver_vehicle_assignments_idx_vehicle ON public.driver_vehicle_assignments USING btree (vehicle_id);


--
-- Name: drivers_idx_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX drivers_idx_deleted_at ON public.drivers USING btree (deleted_at);


--
-- Name: drivers_idx_ibutton; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX drivers_idx_ibutton ON public.drivers USING btree (ibutton_id);


--
-- Name: drivers_idx_user_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX drivers_idx_user_id ON public.drivers USING btree (user_id);


--
-- Name: drivers_uuid; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX drivers_uuid ON public.drivers USING btree (uuid);


--
-- Name: expenses_category_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX expenses_category_id ON public.expenses USING btree (category_id);


--
-- Name: expenses_driver_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX expenses_driver_id ON public.expenses USING btree (driver_id);


--
-- Name: expenses_idx_date; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX expenses_idx_date ON public.expenses USING btree (expense_date);


--
-- Name: expenses_idx_user; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX expenses_idx_user ON public.expenses USING btree (user_id);


--
-- Name: expenses_idx_vehicle; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX expenses_idx_vehicle ON public.expenses USING btree (vehicle_id);


--
-- Name: expenses_vendor_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX expenses_vendor_id ON public.expenses USING btree (vendor_id);


--
-- Name: geofence_events_geofence_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX geofence_events_geofence_id ON public.geofence_events USING btree (geofence_id);


--
-- Name: geofence_events_idx_vehicle_ts; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX geofence_events_idx_vehicle_ts ON public.geofence_events USING btree (vehicle_id, "timestamp");


--
-- Name: geofence_vehicle_assignments_uk_geofence_vehicle; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX geofence_vehicle_assignments_uk_geofence_vehicle ON public.geofence_vehicle_assignments USING btree (geofence_id, vehicle_id);


--
-- Name: geofence_vehicle_assignments_vehicle_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX geofence_vehicle_assignments_vehicle_id ON public.geofence_vehicle_assignments USING btree (vehicle_id);


--
-- Name: geofences_idx_user_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX geofences_idx_user_id ON public.geofences USING btree (user_id);


--
-- Name: geofences_uuid; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX geofences_uuid ON public.geofences USING btree (uuid);


--
-- Name: idx_telemetry_data_imei; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_telemetry_data_imei ON public.telemetry_data USING btree (imei);


--
-- Name: idx_telemetry_data_imei_timestamp; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_telemetry_data_imei_timestamp ON public.telemetry_data USING btree (imei, "timestamp" DESC);


--
-- Name: idx_telemetry_data_received; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_telemetry_data_received ON public.telemetry_data USING btree (server_received_at DESC);


--
-- Name: idx_telemetry_data_timestamp; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_telemetry_data_timestamp ON public.telemetry_data USING btree ("timestamp" DESC);


--
-- Name: idx_vehicles_imei; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX idx_vehicles_imei ON public.vehicles USING btree (imei);


--
-- Name: maintenance_records_created_by; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX maintenance_records_created_by ON public.maintenance_records USING btree (created_by);


--
-- Name: maintenance_records_idx_service_date; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX maintenance_records_idx_service_date ON public.maintenance_records USING btree (service_date);


--
-- Name: maintenance_records_idx_vehicle; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX maintenance_records_idx_vehicle ON public.maintenance_records USING btree (vehicle_id);


--
-- Name: maintenance_records_maintenance_type_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX maintenance_records_maintenance_type_id ON public.maintenance_records USING btree (maintenance_type_id);


--
-- Name: maintenance_records_vendor_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX maintenance_records_vendor_id ON public.maintenance_records USING btree (vendor_id);


--
-- Name: maintenance_schedules_maintenance_type_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX maintenance_schedules_maintenance_type_id ON public.maintenance_schedules USING btree (maintenance_type_id);


--
-- Name: maintenance_schedules_vehicle_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX maintenance_schedules_vehicle_id ON public.maintenance_schedules USING btree (vehicle_id);


--
-- Name: permissions_uk_module_action; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX permissions_uk_module_action ON public.permissions USING btree (module, action);


--
-- Name: report_history_idx_report_history_user_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX report_history_idx_report_history_user_id ON public.report_history USING btree (user_id);


--
-- Name: role_permissions_permission_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX role_permissions_permission_id ON public.role_permissions USING btree (permission_id);


--
-- Name: roles_idx_roles_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX roles_idx_roles_name ON public.roles USING btree (name);


--
-- Name: roles_name; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX roles_name ON public.roles USING btree (name);


--
-- Name: saved_reports_user_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX saved_reports_user_id ON public.saved_reports USING btree (user_id);


--
-- Name: subscription_payments_fk_subscription_payments_confirm_3298a399; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX subscription_payments_fk_subscription_payments_confirm_3298a399 ON public.subscription_payments USING btree (confirmed_by);


--
-- Name: subscription_payments_fk_subscription_payments_plan; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX subscription_payments_fk_subscription_payments_plan ON public.subscription_payments USING btree (plan_id);


--
-- Name: subscription_payments_idx_subscription_payments_user_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX subscription_payments_idx_subscription_payments_user_id ON public.subscription_payments USING btree (user_id);


--
-- Name: support_ticket_replies_ticket_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX support_ticket_replies_ticket_id ON public.support_ticket_replies USING btree (ticket_id);


--
-- Name: support_ticket_replies_user_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX support_ticket_replies_user_id ON public.support_ticket_replies USING btree (user_id);


--
-- Name: support_tickets_assigned_to; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX support_tickets_assigned_to ON public.support_tickets USING btree (assigned_to);


--
-- Name: support_tickets_idx_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX support_tickets_idx_status ON public.support_tickets USING btree (status);


--
-- Name: support_tickets_idx_user; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX support_tickets_idx_user ON public.support_tickets USING btree (user_id);


--
-- Name: support_tickets_uuid; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX support_tickets_uuid ON public.support_tickets USING btree (uuid);


--
-- Name: trips_idx_driver; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX trips_idx_driver ON public.trips USING btree (driver_id);


--
-- Name: trips_idx_status; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX trips_idx_status ON public.trips USING btree (status);


--
-- Name: trips_idx_vehicle_ts; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX trips_idx_vehicle_ts ON public.trips USING btree (vehicle_id, start_timestamp);


--
-- Name: trips_user_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX trips_user_id ON public.trips USING btree (user_id);


--
-- Name: trips_uuid; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX trips_uuid ON public.trips USING btree (uuid);


--
-- Name: user_sessions_idx_token_hash; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX user_sessions_idx_token_hash ON public.user_sessions USING btree (token_hash);


--
-- Name: user_sessions_idx_user_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX user_sessions_idx_user_id ON public.user_sessions USING btree (user_id);


--
-- Name: user_subscriptions_fk_user_subscriptions_assigned_by_user; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX user_subscriptions_fk_user_subscriptions_assigned_by_user ON public.user_subscriptions USING btree (assigned_by);


--
-- Name: user_subscriptions_fk_user_subscriptions_plan; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX user_subscriptions_fk_user_subscriptions_plan ON public.user_subscriptions USING btree (plan_id);


--
-- Name: user_subscriptions_fk_user_subscriptions_user; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX user_subscriptions_fk_user_subscriptions_user ON public.user_subscriptions USING btree (user_id);


--
-- Name: users_email; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX users_email ON public.users USING btree (email);


--
-- Name: users_fk_users_role; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX users_fk_users_role ON public.users USING btree (role_id);


--
-- Name: users_idx_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX users_idx_deleted_at ON public.users USING btree (deleted_at);


--
-- Name: users_idx_email; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX users_idx_email ON public.users USING btree (email);


--
-- Name: users_idx_users_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX users_idx_users_deleted_at ON public.users USING btree (deleted_at);


--
-- Name: users_idx_users_email; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX users_idx_users_email ON public.users USING btree (email);


--
-- Name: users_idx_users_uuid; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX users_idx_users_uuid ON public.users USING btree (uuid);


--
-- Name: users_idx_uuid; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX users_idx_uuid ON public.users USING btree (uuid);


--
-- Name: users_uuid; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX users_uuid ON public.users USING btree (uuid);


--
-- Name: users_uuid_2; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX users_uuid_2 ON public.users USING btree (uuid);


--
-- Name: vehicle_group_assignments_idx_vehicle_group_assignment_c29b64df; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX vehicle_group_assignments_idx_vehicle_group_assignment_c29b64df ON public.vehicle_group_assignments USING btree (vehicle_group_id);


--
-- Name: vehicle_group_assignments_idx_vehicle_group_assignment_d7d692ac; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX vehicle_group_assignments_idx_vehicle_group_assignment_d7d692ac ON public.vehicle_group_assignments USING btree (vehicle_id);


--
-- Name: vehicle_groups_idx_vehicle_groups_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX vehicle_groups_idx_vehicle_groups_deleted_at ON public.vehicle_groups USING btree (deleted_at);


--
-- Name: vehicle_groups_idx_vehicle_groups_uuid; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX vehicle_groups_idx_vehicle_groups_uuid ON public.vehicle_groups USING btree (uuid);


--
-- Name: vehicles_idx_deleted_at; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX vehicles_idx_deleted_at ON public.vehicles USING btree (deleted_at);


--
-- Name: vehicles_idx_device_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX vehicles_idx_device_id ON public.vehicles USING btree (device_id);


--
-- Name: vehicles_idx_registration; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX vehicles_idx_registration ON public.vehicles USING btree (registration_number);


--
-- Name: vehicles_idx_user_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX vehicles_idx_user_id ON public.vehicles USING btree (user_id);


--
-- Name: vehicles_uuid; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX vehicles_uuid ON public.vehicles USING btree (uuid);


--
-- Name: vehicles_vendor_id; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX vehicles_vendor_id ON public.vehicles USING btree (vendor_id);


--
-- Name: vendors_created_by; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX vendors_created_by ON public.vendors USING btree (created_by);


--
-- Name: alert_rules alert_rules_set_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER alert_rules_set_updated_at BEFORE UPDATE ON public.alert_rules FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: devices devices_set_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER devices_set_updated_at BEFORE UPDATE ON public.devices FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: documents documents_set_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER documents_set_updated_at BEFORE UPDATE ON public.documents FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: drivers drivers_set_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER drivers_set_updated_at BEFORE UPDATE ON public.drivers FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: expenses expenses_set_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER expenses_set_updated_at BEFORE UPDATE ON public.expenses FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: geofences geofences_set_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER geofences_set_updated_at BEFORE UPDATE ON public.geofences FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: maintenance_records maintenance_records_set_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER maintenance_records_set_updated_at BEFORE UPDATE ON public.maintenance_records FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: maintenance_schedules maintenance_schedules_set_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER maintenance_schedules_set_updated_at BEFORE UPDATE ON public.maintenance_schedules FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: saved_reports saved_reports_set_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER saved_reports_set_updated_at BEFORE UPDATE ON public.saved_reports FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: support_tickets support_tickets_set_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER support_tickets_set_updated_at BEFORE UPDATE ON public.support_tickets FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: telemetry_data trg_sync_last_position; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trg_sync_last_position AFTER INSERT ON public.telemetry_data FOR EACH ROW EXECUTE FUNCTION public.sync_vehicle_last_position();


--
-- Name: trips trips_set_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER trips_set_updated_at BEFORE UPDATE ON public.trips FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: vehicle_last_positions vehicle_last_positions_set_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER vehicle_last_positions_set_updated_at BEFORE UPDATE ON public.vehicle_last_positions FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: vehicles vehicles_set_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER vehicles_set_updated_at BEFORE UPDATE ON public.vehicles FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: vendors vendors_set_updated_at; Type: TRIGGER; Schema: public; Owner: postgres
--

CREATE TRIGGER vendors_set_updated_at BEFORE UPDATE ON public.vendors FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();


--
-- Name: ai_insights ai_insights_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ai_insights
    ADD CONSTRAINT ai_insights_ibfk_1 FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: ai_insights ai_insights_ibfk_2; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ai_insights
    ADD CONSTRAINT ai_insights_ibfk_2 FOREIGN KEY (vehicle_id) REFERENCES public.vehicles(id) ON DELETE CASCADE;


--
-- Name: ai_insights ai_insights_ibfk_3; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.ai_insights
    ADD CONSTRAINT ai_insights_ibfk_3 FOREIGN KEY (driver_id) REFERENCES public.drivers(id) ON DELETE CASCADE;


--
-- Name: alert_notifications alert_notifications_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.alert_notifications
    ADD CONSTRAINT alert_notifications_ibfk_1 FOREIGN KEY (alert_rule_id) REFERENCES public.alert_rules(id) ON DELETE SET NULL;


--
-- Name: alert_notifications alert_notifications_ibfk_2; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.alert_notifications
    ADD CONSTRAINT alert_notifications_ibfk_2 FOREIGN KEY (vehicle_id) REFERENCES public.vehicles(id) ON DELETE SET NULL;


--
-- Name: alert_rules alert_rules_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.alert_rules
    ADD CONSTRAINT alert_rules_ibfk_1 FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: alert_rules alert_rules_ibfk_2; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.alert_rules
    ADD CONSTRAINT alert_rules_ibfk_2 FOREIGN KEY (geofence_id) REFERENCES public.geofences(id) ON DELETE SET NULL;


--
-- Name: devices devices_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.devices
    ADD CONSTRAINT devices_ibfk_1 FOREIGN KEY (assigned_user_id) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: documents documents_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.documents
    ADD CONSTRAINT documents_ibfk_1 FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: driver_performance_scores driver_performance_scores_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.driver_performance_scores
    ADD CONSTRAINT driver_performance_scores_ibfk_1 FOREIGN KEY (driver_id) REFERENCES public.drivers(id) ON DELETE CASCADE;


--
-- Name: driver_performance_scores driver_performance_scores_ibfk_2; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.driver_performance_scores
    ADD CONSTRAINT driver_performance_scores_ibfk_2 FOREIGN KEY (vehicle_id) REFERENCES public.vehicles(id) ON DELETE SET NULL;


--
-- Name: driver_vehicle_assignments driver_vehicle_assignments_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.driver_vehicle_assignments
    ADD CONSTRAINT driver_vehicle_assignments_ibfk_1 FOREIGN KEY (driver_id) REFERENCES public.drivers(id) ON DELETE CASCADE;


--
-- Name: driver_vehicle_assignments driver_vehicle_assignments_ibfk_2; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.driver_vehicle_assignments
    ADD CONSTRAINT driver_vehicle_assignments_ibfk_2 FOREIGN KEY (vehicle_id) REFERENCES public.vehicles(id) ON DELETE CASCADE;


--
-- Name: drivers drivers_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.drivers
    ADD CONSTRAINT drivers_ibfk_1 FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: expenses expenses_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_ibfk_1 FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: expenses expenses_ibfk_2; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_ibfk_2 FOREIGN KEY (vehicle_id) REFERENCES public.vehicles(id) ON DELETE SET NULL;


--
-- Name: expenses expenses_ibfk_3; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_ibfk_3 FOREIGN KEY (driver_id) REFERENCES public.drivers(id) ON DELETE SET NULL;


--
-- Name: expenses expenses_ibfk_4; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_ibfk_4 FOREIGN KEY (vendor_id) REFERENCES public.vendors(id) ON DELETE SET NULL;


--
-- Name: expenses expenses_ibfk_5; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.expenses
    ADD CONSTRAINT expenses_ibfk_5 FOREIGN KEY (category_id) REFERENCES public.expense_categories(id) ON DELETE SET NULL;


--
-- Name: subscription_payments fk_subscription_payments_confirmed_by_user; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.subscription_payments
    ADD CONSTRAINT fk_subscription_payments_confirmed_by_user FOREIGN KEY (confirmed_by) REFERENCES public.users(id);


--
-- Name: subscription_payments fk_subscription_payments_plan; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.subscription_payments
    ADD CONSTRAINT fk_subscription_payments_plan FOREIGN KEY (plan_id) REFERENCES public.subscription_plans(id);


--
-- Name: subscription_payments fk_subscription_payments_user; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.subscription_payments
    ADD CONSTRAINT fk_subscription_payments_user FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: user_subscriptions fk_user_subscriptions_assigned_by_user; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_subscriptions
    ADD CONSTRAINT fk_user_subscriptions_assigned_by_user FOREIGN KEY (assigned_by) REFERENCES public.users(id);


--
-- Name: user_subscriptions fk_user_subscriptions_plan; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_subscriptions
    ADD CONSTRAINT fk_user_subscriptions_plan FOREIGN KEY (plan_id) REFERENCES public.subscription_plans(id);


--
-- Name: user_subscriptions fk_user_subscriptions_user; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_subscriptions
    ADD CONSTRAINT fk_user_subscriptions_user FOREIGN KEY (user_id) REFERENCES public.users(id);


--
-- Name: users fk_users_role; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT fk_users_role FOREIGN KEY (role_id) REFERENCES public.roles(id);


--
-- Name: geofence_events geofence_events_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.geofence_events
    ADD CONSTRAINT geofence_events_ibfk_1 FOREIGN KEY (geofence_id) REFERENCES public.geofences(id) ON DELETE CASCADE;


--
-- Name: geofence_events geofence_events_ibfk_2; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.geofence_events
    ADD CONSTRAINT geofence_events_ibfk_2 FOREIGN KEY (vehicle_id) REFERENCES public.vehicles(id) ON DELETE CASCADE;


--
-- Name: geofence_vehicle_assignments geofence_vehicle_assignments_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.geofence_vehicle_assignments
    ADD CONSTRAINT geofence_vehicle_assignments_ibfk_1 FOREIGN KEY (geofence_id) REFERENCES public.geofences(id) ON DELETE CASCADE;


--
-- Name: geofence_vehicle_assignments geofence_vehicle_assignments_ibfk_2; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.geofence_vehicle_assignments
    ADD CONSTRAINT geofence_vehicle_assignments_ibfk_2 FOREIGN KEY (vehicle_id) REFERENCES public.vehicles(id) ON DELETE CASCADE;


--
-- Name: geofences geofences_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.geofences
    ADD CONSTRAINT geofences_ibfk_1 FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: maintenance_records maintenance_records_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.maintenance_records
    ADD CONSTRAINT maintenance_records_ibfk_1 FOREIGN KEY (vehicle_id) REFERENCES public.vehicles(id) ON DELETE CASCADE;


--
-- Name: maintenance_records maintenance_records_ibfk_2; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.maintenance_records
    ADD CONSTRAINT maintenance_records_ibfk_2 FOREIGN KEY (maintenance_type_id) REFERENCES public.maintenance_types(id) ON DELETE SET NULL;


--
-- Name: maintenance_records maintenance_records_ibfk_3; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.maintenance_records
    ADD CONSTRAINT maintenance_records_ibfk_3 FOREIGN KEY (vendor_id) REFERENCES public.vendors(id) ON DELETE SET NULL;


--
-- Name: maintenance_records maintenance_records_ibfk_4; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.maintenance_records
    ADD CONSTRAINT maintenance_records_ibfk_4 FOREIGN KEY (created_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: maintenance_schedules maintenance_schedules_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.maintenance_schedules
    ADD CONSTRAINT maintenance_schedules_ibfk_1 FOREIGN KEY (vehicle_id) REFERENCES public.vehicles(id) ON DELETE CASCADE;


--
-- Name: maintenance_schedules maintenance_schedules_ibfk_2; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.maintenance_schedules
    ADD CONSTRAINT maintenance_schedules_ibfk_2 FOREIGN KEY (maintenance_type_id) REFERENCES public.maintenance_types(id) ON DELETE SET NULL;


--
-- Name: role_permissions role_permissions_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.role_permissions
    ADD CONSTRAINT role_permissions_ibfk_1 FOREIGN KEY (role_id) REFERENCES public.roles(id) ON DELETE CASCADE;


--
-- Name: role_permissions role_permissions_ibfk_2; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.role_permissions
    ADD CONSTRAINT role_permissions_ibfk_2 FOREIGN KEY (permission_id) REFERENCES public.permissions(id) ON DELETE CASCADE;


--
-- Name: saved_reports saved_reports_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.saved_reports
    ADD CONSTRAINT saved_reports_ibfk_1 FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: support_ticket_replies support_ticket_replies_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.support_ticket_replies
    ADD CONSTRAINT support_ticket_replies_ibfk_1 FOREIGN KEY (ticket_id) REFERENCES public.support_tickets(id) ON DELETE CASCADE;


--
-- Name: support_ticket_replies support_ticket_replies_ibfk_2; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.support_ticket_replies
    ADD CONSTRAINT support_ticket_replies_ibfk_2 FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: support_tickets support_tickets_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.support_tickets
    ADD CONSTRAINT support_tickets_ibfk_1 FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: support_tickets support_tickets_ibfk_2; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.support_tickets
    ADD CONSTRAINT support_tickets_ibfk_2 FOREIGN KEY (assigned_to) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: trips trips_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.trips
    ADD CONSTRAINT trips_ibfk_1 FOREIGN KEY (vehicle_id) REFERENCES public.vehicles(id) ON DELETE CASCADE;


--
-- Name: trips trips_ibfk_2; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.trips
    ADD CONSTRAINT trips_ibfk_2 FOREIGN KEY (driver_id) REFERENCES public.drivers(id) ON DELETE SET NULL;


--
-- Name: trips trips_ibfk_3; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.trips
    ADD CONSTRAINT trips_ibfk_3 FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: user_sessions user_sessions_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_sessions
    ADD CONSTRAINT user_sessions_ibfk_1 FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: user_subscriptions user_subscriptions_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_subscriptions
    ADD CONSTRAINT user_subscriptions_ibfk_1 FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: user_subscriptions user_subscriptions_ibfk_2; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.user_subscriptions
    ADD CONSTRAINT user_subscriptions_ibfk_2 FOREIGN KEY (plan_id) REFERENCES public.subscription_plans(id) ON DELETE RESTRICT;


--
-- Name: users users_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_ibfk_1 FOREIGN KEY (role_id) REFERENCES public.roles(id) ON DELETE SET NULL;


--
-- Name: vehicle_last_positions vehicle_last_positions_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vehicle_last_positions
    ADD CONSTRAINT vehicle_last_positions_ibfk_1 FOREIGN KEY (vehicle_id) REFERENCES public.vehicles(id) ON DELETE CASCADE;


--
-- Name: vehicles vehicles_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vehicles
    ADD CONSTRAINT vehicles_ibfk_1 FOREIGN KEY (user_id) REFERENCES public.users(id) ON DELETE CASCADE;


--
-- Name: vehicles vehicles_ibfk_2; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vehicles
    ADD CONSTRAINT vehicles_ibfk_2 FOREIGN KEY (device_id) REFERENCES public.devices(id) ON DELETE SET NULL;


--
-- Name: vehicles vehicles_ibfk_3; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vehicles
    ADD CONSTRAINT vehicles_ibfk_3 FOREIGN KEY (vendor_id) REFERENCES public.vendors(id) ON DELETE SET NULL;


--
-- Name: vendors vendors_ibfk_1; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.vendors
    ADD CONSTRAINT vendors_ibfk_1 FOREIGN KEY (created_by) REFERENCES public.users(id) ON DELETE SET NULL;


--
-- Name: SCHEMA public; Type: ACL; Schema: -; Owner: pg_database_owner
--

GRANT USAGE ON SCHEMA public TO postgres;


--
-- PostgreSQL database dump complete
--

\unrestrict VcdDH7FDR2ZR4J8u40HVfEhEn5UX3sO0PDImNy357GTEhemdY5oMEEP5Vm9klIC

