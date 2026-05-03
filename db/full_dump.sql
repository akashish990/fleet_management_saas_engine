--
-- PostgreSQL database dump
--

\restrict fPMKd3Xjlan27iEhkW8eeP30BeXhJrqJ2cfTSlb9LTsCv4Qh6hBquOc2kg3qbcw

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
-- Data for Name: ai_insights; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.ai_insights (id, user_id, vehicle_id, driver_id, insight_type, title, description, severity, recommendation, is_dismissed, expires_at, metadata, created_at) FROM stdin;
\.


--
-- Data for Name: alert_notifications; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.alert_notifications (id, alert_rule_id, vehicle_id, driver_id, alert_type, severity, title, message, latitude, longitude, value, unit, is_read, acknowledged_at, acknowledged_by, triggered_at, created_at) FROM stdin;
\.


--
-- Data for Name: alert_rules; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.alert_rules (id, user_id, name, alert_type, threshold_value, threshold_unit, vehicle_ids, geofence_id, notify_email, notify_sms, notify_push, notification_emails, cooldown_minutes, is_active, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: audit_logs; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.audit_logs (id, user_id, action, entity_type, entity_id, old_values, new_values, ip_address, user_agent, created_at) FROM stdin;
\.


--
-- Data for Name: devices; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.devices (id, imei, codec, name, model, firmware_version, sim_number, is_active, last_seen_at, assigned_user_id, created_at, updated_at) FROM stdin;
1	350424067190320	codec8e	Teltonika	fmb003		8285321104	t	\N	\N	2026-05-03 22:35:56.469421	2026-05-03 22:35:56.469421
\.


--
-- Data for Name: documents; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.documents (id, user_id, entity_type, entity_id, document_type, name, file_url, file_size_bytes, mime_type, issue_date, expiry_date, document_number, notes, is_active, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: driver_performance_scores; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.driver_performance_scores (id, driver_id, vehicle_id, period_start, period_end, period_type, total_trips, total_distance_m, total_duration_s, overspeed_count, harsh_brake_count, harsh_accel_count, idle_time_s, fuel_consumed_l, safety_score, efficiency_score, overall_score, rank, created_at) FROM stdin;
\.


--
-- Data for Name: driver_vehicle_assignments; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.driver_vehicle_assignments (id, driver_id, vehicle_id, assigned_at, unassigned_at, is_active, created_by) FROM stdin;
1	1	1	2026-05-03 17:13:17.195724	\N	t	\N
\.


--
-- Data for Name: drivers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.drivers (id, uuid, user_id, first_name, last_name, email, phone, avatar_url, license_number, license_type, license_expiry, date_of_birth, address, city, state, country, ibutton_id, rfid_tag, employee_id, joining_date, status, performance_score, notes, created_at, updated_at, deleted_at) FROM stdin;
1	7d1bda6b-d1c7-42fb-b6fd-6ae25f45ea37	1	ashish	kumar	AKASHISH990@GMAIL.COM	08285321104		765544	A	2027-05-28	\N	426 NEAR SARWAT FATAK SUBHASH NAGAR ,SARWAT						1562	\N	active	0.00		2026-05-03 22:42:59.841974	2026-05-03 17:13:19.029154	\N
\.


--
-- Data for Name: expense_categories; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.expense_categories (id, name, icon, color, is_active) FROM stdin;
\.


--
-- Data for Name: expenses; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.expenses (id, user_id, vehicle_id, driver_id, vendor_id, category_id, title, description, amount, currency, expense_date, payment_method, receipt_url, attachment_urls, is_approved, approved_by, approved_at, notes, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: geofence_events; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.geofence_events (id, geofence_id, vehicle_id, event_type, latitude, longitude, "timestamp", created_at) FROM stdin;
\.


--
-- Data for Name: geofence_vehicle_assignments; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.geofence_vehicle_assignments (id, geofence_id, vehicle_id, alert_on_enter, alert_on_exit, assigned_at) FROM stdin;
\.


--
-- Data for Name: geofences; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.geofences (id, uuid, user_id, name, description, shape_type, center_lat, center_lng, radius_m, coordinates, color, is_active, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: maintenance_records; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.maintenance_records (id, vehicle_id, maintenance_type_id, vendor_id, title, description, service_date, next_service_date, next_service_odometer_m, odometer_at_service, cost, currency, invoice_number, performed_by, status, notes, attachment_urls, created_by, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: maintenance_schedules; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.maintenance_schedules (id, vehicle_id, maintenance_type_id, title, interval_days, interval_km, last_service_date, last_service_odometer_m, next_due_date, next_due_odometer_m, alert_days_before, alert_km_before, is_active, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: maintenance_types; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.maintenance_types (id, name, description, is_active) FROM stdin;
\.


--
-- Data for Name: permissions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.permissions (id, module, action, description) FROM stdin;
\.


--
-- Data for Name: report_history; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.report_history (id, user_id, report_type, generated_at, parameters, row_count) FROM stdin;
\.


--
-- Data for Name: role_permissions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.role_permissions (role_id, permission_id) FROM stdin;
\.


--
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.roles (id, name, display_name, description, is_system, created_at, updated_at) FROM stdin;
1	super_admin	Super Admin	Full system access	t	2026-04-24 23:05:12	2026-04-24 23:05:12
2	admin	Administrator	Organization administrator	t	2026-04-24 23:05:12	2026-04-24 23:05:12
3	manager	Fleet Manager	Manage fleet operations	t	2026-04-24 23:05:12	2026-04-24 23:05:12
4	driver	Driver	Driver access	t	2026-04-24 23:05:12	2026-04-24 23:05:12
5	viewer	Viewer	Read-only access	t	2026-04-24 23:05:12	2026-04-24 23:05:12
6	fleet_manager	Display Name\tFleet Manager		f	2026-05-03 22:36:36.134358	2026-05-03 22:36:36.134358
\.


--
-- Data for Name: saved_reports; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.saved_reports (id, user_id, name, report_type, parameters, schedule_cron, delivery_emails, last_run_at, is_active, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: subscription_payments; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.subscription_payments (id, user_id, plan_id, subscription_id, amount, currency, billing_cycle, payment_method, transaction_id, reference_number, receipt_url, payment_date, notes, status, confirmed_by, confirmed_at, rejection_reason, created_at, updated_at) FROM stdin;
1	1	4	\N	599.99	USD	monthly	bank_transfer	TCBB66788	\N		2026-05-02 00:00:00	payment done	confirmed	1	2026-05-03 17:09:35.236163	\N	2026-05-03 17:09:12.868331	2026-05-03 17:09:35.236163
\.


--
-- Data for Name: subscription_plans; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.subscription_plans (id, name, description, price_monthly, price_yearly, currency, max_vehicles, max_users, max_drivers, features, is_active, created_at, updated_at) FROM stdin;
1	Starter	Perfect for small fleets	29.99	299.99	USD	5	2	10	["live_tracking", "basic_reports", "alerts", "geofence"]	t	2026-04-24 23:05:13	2026-04-24 23:05:13
2	Professional	For growing businesses	99.99	999.99	USD	25	10	50	["live_tracking", "advanced_reports", "alerts", "geofence", "ai_insights", "maintenance", "expenses"]	t	2026-04-24 23:05:13	2026-04-24 23:05:13
3	Enterprise	Full-featured fleet management	299.99	2999.99	USD	100	50	200	["live_tracking", "advanced_reports", "alerts", "geofence", "ai_insights", "maintenance", "expenses", "api_access", "white_label", "dedicated_support"]	t	2026-04-24 23:05:13	2026-04-24 23:05:13
4	Unlimited	No limits	599.99	5999.99	USD	-1	-1	-1	["everything"]	t	2026-04-24 23:05:13	2026-04-24 23:05:13
\.


--
-- Data for Name: support_ticket_replies; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.support_ticket_replies (id, ticket_id, user_id, message, is_internal, attachments, created_at) FROM stdin;
\.


--
-- Data for Name: support_tickets; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.support_tickets (id, uuid, user_id, assigned_to, subject, description, category, priority, status, resolution, resolved_at, attachment_urls, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: telemetry_data; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.telemetry_data (id, created_at, device_type, imei, codec, "timestamp", server_received_at, latitude, longitude, altitude_m, heading_deg, speed_kmh, satellites, gps_priority, iso6709_coordinates, gsm_signal, gsm_cell_id, gsm_area_code, active_gsm_operator, network_type, connectivity_quality, umts_lte_cell_id, external_voltage_v, battery_voltage_v, battery_current_a, battery_level_pct, ignition, movement, instant_movement, axis_x_mg, axis_y_mg, axis_z_mg, eco_score, axl_calibration_status, gnss_status, gnss_pdop, gnss_hdop, gnss_speed_kmh, data_mode, sleep_mode, total_odometer_m, trip_odometer_m, fuel_used_gps_l, fuel_rate_gps_l_per_100km, digital_input_1, digital_input_2, digital_input_3, digital_output_1, digital_output_2, digital_output_3, ground_sense, pulse_counter_din1, pulse_counter_din2, analog_input_1_v, analog_input_2_v, ain_speed, frequency_din1_hz, frequency_din2_hz, dallas_temperature_1_c, dallas_temperature_2_c, dallas_temperature_3_c, dallas_temperature_4_c, dallas_temp_id_1, dallas_temp_id_2, dallas_temp_id_3, dallas_temp_id_4, pcb_temperature_c, lls1_fuel_level, lls1_temperature_c, lls2_fuel_level, lls2_temperature_c, lls3_fuel_level, lls3_temperature_c, lls4_fuel_level, lls4_temperature_c, lls5_fuel_level, lls5_temperature_c, ul202_fuel_level_mm, ul202_sensor_status, obd_connection_status, obd_vin, obd_engine_rpm, obd_vehicle_speed_kmh, obd_engine_load_pct, obd_coolant_temp_c, obd_intake_air_temp_c, obd_ambient_air_temp_c, obd_engine_oil_temp_c, obd_fuel_level_pct, obd_fuel_rate_l_per_h, obd_fuel_pressure_kpa, obd_fuel_type, obd_throttle_pct, obd_throttle_position_group_pct, obd_maf_g_per_sec, obd_intake_map_kpa, obd_intake_map2_kpa, obd_timing_advance_deg, obd_short_fuel_trim_pct, obd_commanded_egr_pct, obd_egr_error_pct, obd_barometric_pressure_kpa, obd_control_module_voltage_v, obd_absolute_load_pct, obd_commanded_equiv_ratio, obd_fuel_injection_timing_deg, obd_runtime_since_start_s, obd_dist_traveled_mil_on_km, obd_time_run_mil_on_min, obd_time_since_codes_cleared_min, obd_dist_since_codes_clear_km, obd_dtc_count, obd_fault_codes, obd_relative_fuel_rail_pressure_kpa, obd_direct_fuel_rail_pressure_kpa, obd_abs_fuel_rail_pressure_kpa, obd_hybrid_battery_life_pct, obd_hybrid_system_voltage_v, obd_hybrid_system_current_a, obd_oem_total_mileage_km, obd_oem_fuel_level_l, obd_oem_distance_until_service_km, obd_oem_battery_charge_pct, obd_oem_remaining_distance_km, obd_oem_battery_soh_pct, obd_oem_battery_temp_c, driver_name, driver_gender, driver_card_id, driver_card_license_type, driver_card_expiry, driver_card_place_of_issue, driver_status_event, rfid, ibutton_id, user_id, barcode_id, bt_status, ble_rfid_1, ble_rfid_2, ble_rfid_3, ble_rfid_4, ble_button_1_state_1, ble_button_1_state_2, ble_button_1_state_3, ble_button_1_state_4, ble_button_2_state_1, ble_button_2_state_2, ble_button_2_state_3, ble_button_2_state_4, eye_temperature_1_c, eye_temperature_2_c, eye_temperature_3_c, eye_temperature_4_c, eye_humidity_1_pct, eye_humidity_2_pct, eye_humidity_3_pct, eye_humidity_4_pct, eye_magnet_1, eye_magnet_2, eye_magnet_3, eye_magnet_4, eye_movement_1, eye_movement_2, eye_movement_3, eye_movement_4, eye_low_battery_1, eye_low_battery_2, eye_low_battery_3, eye_low_battery_4, eye_battery_voltage_1, eye_battery_voltage_2, eye_battery_voltage_3, eye_battery_voltage_4, eye_pitch_1_deg, eye_pitch_2_deg, eye_pitch_3_deg, eye_pitch_4_deg, eye_roll_1_deg, eye_roll_2_deg, eye_roll_3_deg, eye_roll_4_deg, eye_movement_count_1, eye_movement_count_2, eye_movement_count_3, eye_movement_count_4, eye_magnet_count_1, eye_magnet_count_2, eye_magnet_count_3, eye_magnet_count_4, iccid1, sd_status, wake_reason_rtc, msp500_vendor_name, msp500_vehicle_number, msp500_speed_sensor, event_io_id, io_raw_14, extra_fields) FROM stdin;
1	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 12:51:36	2026-05-03 12:51:47.376	23.6069499	58.4918883	0	0	0	0	0	\N	5	7031	10163	42203	\N	\N	\N	12.98	0	0	\N	0	0	\N	9	9	-14	\N	\N	3	0	0	0	0	1	\N	\N	6.566	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
2	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 12:56:41	2026-05-03 12:56:53.474	23.6069499	58.4918883	0	0	0	0	0	\N	5	7031	10163	42203	\N	\N	\N	12.974	0	0	\N	0	0	\N	5	9	-14	\N	\N	3	0	0	0	0	1	\N	\N	6.566	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
3	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:01:47	2026-05-03 13:01:59.146	23.6069499	58.4918883	0	0	0	0	0	\N	5	7031	10163	42203	\N	\N	\N	12.983	0	0	\N	0	0	\N	9	17	-14	\N	\N	3	0	0	0	0	1	\N	\N	6.566	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
4	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:06:53	2026-05-03 13:07:05.007	23.6069499	58.4918883	0	0	0	0	0	\N	5	7031	10163	42203	\N	\N	\N	12.984	0	0	\N	0	0	\N	9	13	-10	\N	\N	3	0	0	0	0	1	\N	\N	6.566	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
5	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:11:59	2026-05-03 13:12:10.278	23.6069499	58.4918883	0	0	0	0	0	\N	5	7031	10163	42203	\N	\N	\N	12.98	0	0	\N	0	0	\N	7	17	9	\N	\N	3	0	0	0	0	1	\N	\N	6.566	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
6	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:17:04	2026-05-03 13:17:16.62	23.6069499	58.4918883	0	0	0	0	0	\N	5	7031	10163	42203	\N	\N	\N	12.98	0	0	\N	0	0	\N	2	13	-10	\N	\N	3	0	0	0	0	1	\N	\N	6.566	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
7	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:22:10	2026-05-03 13:22:21.593	23.6069499	58.4918883	0	0	0	0	0	\N	5	7031	10163	42203	\N	\N	\N	12.973	0	0	\N	0	0	\N	10	9	-10	\N	\N	3	0	0	0	0	1	\N	\N	6.566	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
8	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:27:16	2026-05-03 13:27:27.669	23.6069499	58.4918883	0	0	0	0	0	\N	5	7031	10163	42203	\N	\N	\N	12.977	0	0	\N	0	0	\N	5	13	-10	\N	\N	3	0	0	0	0	1	\N	\N	6.566	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
9	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:32:21	2026-05-03 13:32:32.961	23.6069499	58.4918883	0	0	0	0	0	\N	5	7031	10163	42203	\N	\N	\N	12.975	0	0	\N	0	0	\N	2	13	-10	\N	\N	3	0	0	0	0	1	\N	\N	6.566	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
10	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:37:27	2026-05-03 13:37:38.819	23.6069499	58.4918883	0	0	0	0	0	\N	5	7031	10163	42203	\N	\N	\N	12.965	0	0	\N	0	0	\N	5	13	-14	\N	\N	3	0	0	0	0	1	\N	\N	6.566	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
11	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:43:37	2026-05-03 13:43:49.497	23.6069499	58.4918883	11	0	0	16	0	\N	5	7031	10163	42203	\N	\N	\N	12.971	0	0	\N	0	0	\N	13	9	-10	\N	\N	1	1.2	0.6	0	0	0	\N	\N	6.566	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
12	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:48:38	2026-05-03 13:48:50.931	23.6069499	58.4918883	11	0	0	18	0	\N	5	7031	10163	42203	\N	\N	\N	12.966	0	0	\N	0	0	\N	9	13	-14	\N	\N	1	1.1	0.6	0	0	0	\N	\N	6.566	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
13	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:51:34	2026-05-03 13:51:37.912	23.6069499	58.4918883	0	0	0	0	0	\N	5	7031	10163	42203	\N	\N	\N	12.213	0	0	\N	0	1	\N	11	17	12	\N	\N	0	0	0	0	1	0	\N	\N	6.566	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	240	56876787	\N
14	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:51:54	2026-05-03 13:51:56.319	23.6070266	58.4917633	12	299	0	16	0	\N	4	7031	10163	42203	\N	\N	\N	13.114	0	0	\N	0	1	\N	-13	20	2	\N	\N	1	1	0.7	0	1	0	\N	\N	6.566	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	920	0	30	61	57	42	\N	40	\N	\N	\N	13	\N	\N	68	\N	9	0	\N	\N	100	13.06	44	1	\N	20	0	\N	\N	8867	0		\N	29270	\N	\N	\N	\N	16193	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
15	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:51:44	2026-05-03 13:51:56.319	23.60702	58.4917616	12	299	0	12	0	\N	4	7031	10163	42203	\N	\N	\N	12.261	0	0	\N	0	1	\N	-4	13	17	\N	\N	1	1.1	0.8	0	1	0	\N	\N	6.566	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	966	0	29	60	57	42	\N	40	\N	\N	\N	13	\N	\N	63	\N	0	0	\N	\N	100	12.26	40	1	\N	10	0	\N	\N	8867	0		\N	30600	\N	\N	\N	\N	16193	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
16	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:52:06	2026-05-03 13:52:07.534	23.60703	58.4917633	12	299	0	15	0	\N	4	7031	10163	42203	\N	\N	\N	14.151	0	0	\N	1	1	\N	-8	9	2	\N	\N	1	1	0.7	0	1	0	\N	\N	6.569	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	954	0	31	64	56	42	\N	40	\N	\N	\N	13	\N	\N	68	\N	6	0	\N	\N	100	13.9	44	1	\N	32	0	\N	\N	8867	0		\N	31480	\N	\N	\N	\N	16193	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
17	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:51:56	2026-05-03 13:52:07.534	23.6070283	58.4917633	12	299	0	16	0	\N	4	7031	10163	42203	\N	\N	\N	13.436	0	0	\N	1	1	\N	-10	9	30	\N	\N	1	1	0.7	0	1	0	\N	\N	6.566	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	934	0	32	61	57	42	\N	40	\N	\N	\N	13	\N	\N	70	\N	9	0	\N	\N	100	13.32	45	1	\N	22	0	\N	\N	8867	0		\N	29990	\N	\N	\N	\N	16193	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	239	56876787	\N
18	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:52:16	2026-05-03 13:52:17.535	23.60703	58.4917616	12	299	0	14	0	\N	5	7031	10163	42203	\N	\N	\N	14.165	0	0	\N	1	1	\N	2	13	1	\N	\N	1	1.1	0.7	0	1	0	\N	\N	6.572	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	948	0	30	66	56	42	\N	40	\N	\N	\N	13	\N	\N	68	\N	5	-7	\N	\N	100	13.88	43	1	\N	42	0	\N	\N	8867	0		\N	30230	\N	\N	\N	\N	16193	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
19	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:52:26	2026-05-03 13:52:27.654	23.60703	58.4917616	12	299	0	15	0	\N	5	7031	10163	42203	\N	\N	\N	14.091	0	0	\N	1	1	\N	2	13	-6	\N	\N	1	1	0.7	0	1	0	\N	\N	6.574	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	854	0	24	67	55	42	\N	40	\N	\N	\N	13	\N	\N	58	\N	6	-4	\N	\N	100	13.7	35	1	\N	52	0	\N	\N	8867	0		\N	22530	\N	\N	\N	\N	16193	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
20	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:52:36	2026-05-03 13:52:37.454	23.60703	58.4917616	12	299	0	15	0	\N	5	7031	10163	42203	\N	\N	\N	14.14	0	0	\N	1	1	\N	26	6	4	\N	\N	1	1	0.7	0	1	0	\N	\N	6.577	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	807	0	26	69	55	42	\N	40	\N	\N	\N	13	\N	\N	62	\N	1	-2	\N	\N	100	13.8	37	1	\N	62	0	\N	\N	8867	0		\N	17390	\N	\N	\N	\N	16193	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
21	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:52:42	2026-05-03 13:52:43.314	23.60703	58.4917616	12	299	0	15	0	\N	5	7031	10163	42203	\N	\N	\N	14.182	0	0	\N	1	1	\N	-1	17	1	\N	\N	1	1	0.7	0	1	0	\N	\N	6.578	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	813	0	25	70	55	42	\N	40	\N	\N	\N	13	\N	\N	61	\N	0	0	\N	\N	100	13.82	37	1	\N	68	0	\N	\N	8867	0		\N	17920	\N	\N	\N	\N	16193	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	250	56876787	{"io_raw_250": 1}
22	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:52:41	2026-05-03 13:52:43.314	23.60703	58.4917616	12	138	7	15	0	\N	5	7031	10163	42203	\N	\N	\N	14.163	0	0	\N	1	1	\N	6	21	1	\N	\N	1	1	0.7	7	1	0	\N	\N	6.578	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	817	0	26	69	55	42	\N	40	\N	\N	\N	13	\N	\N	62	\N	0	0	\N	\N	100	13.9	37	1	\N	67	0	\N	\N	8867	0		\N	17450	\N	\N	\N	\N	16193	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
23	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:52:52	2026-05-03 13:52:53.451	23.60703	58.4917616	12	299	0	15	0	\N	5	7031	10163	42203	\N	\N	\N	14.182	0	0	\N	1	1	\N	-1	21	-2	\N	\N	1	1	0.7	0	1	0	\N	\N	6.581	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	795	0	25	71	55	42	\N	40	\N	\N	\N	13	\N	\N	62	\N	1	0	\N	\N	100	13.88	37	1	\N	78	0	\N	\N	8867	0		\N	17060	\N	\N	\N	\N	16193	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
24	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:53:03	2026-05-03 13:53:04.614	23.60703	58.4917616	12	299	0	16	0	\N	5	7031	10163	42203	\N	\N	\N	14.179	0	0	\N	1	1	\N	2	17	1	\N	\N	1	0.9	0.6	0	1	0	\N	\N	6.584	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	804	0	25	72	55	42	\N	40	\N	\N	\N	13	\N	\N	61	\N	0	0	\N	\N	100	13.86	36	1	\N	89	0	\N	\N	8867	0		\N	16490	\N	\N	\N	\N	16193	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
25	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:53:13	2026-05-03 13:53:14.452	23.60703	58.4917616	12	299	0	16	0	\N	4	7031	10163	42203	\N	\N	\N	14.179	0	0	\N	1	1	\N	3	9	5	\N	\N	1	0.9	0.6	0	1	0	\N	\N	6.587	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	794	0	25	73	55	42	\N	40	\N	\N	\N	13	\N	\N	62	\N	0	-1	\N	\N	100	13.84	37	1	\N	99	0	\N	\N	8867	0		\N	16710	\N	\N	\N	\N	16193	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
26	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:53:21	2026-05-03 13:53:24.172	23.60703	58.4917616	12	299	0	15	0	\N	4	7031	10163	42203	\N	\N	\N	14.216	0	0	\N	1	0	\N	14	13	-2	\N	\N	1	1	0.7	0	0	0	\N	\N	6.589	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	805	0	25	74	54	42	\N	40	\N	\N	\N	13	\N	\N	61	\N	0	0	\N	\N	100	13.82	36	1	\N	107	0	\N	\N	8867	0		\N	16460	\N	\N	\N	\N	16193	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	240	56876787	\N
242	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:11:19	2026-05-03 14:11:21.959	23.5946633	58.54279	41	123	0	14	0	\N	5	2363	10162	42203	\N	\N	\N	12.84	0	0	\N	0	1	\N	40	14	-16	\N	\N	1	1.1	0.7	0	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
27	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:54:06	2026-05-03 13:54:08.914	23.60677	58.4915933	14	259	9	16	0	\N	5	7031	10163	42203	\N	\N	\N	14.254	0	0	\N	1	1	\N	-64	63	82	\N	\N	1	1.2	0.6	9	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1407	10	23	79	53	42	\N	40	\N	\N	\N	21	\N	\N	76	\N	19	6	\N	\N	100	13.92	47	1	\N	152	0	\N	\N	8867	0		\N	35350	\N	\N	\N	\N	16193	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	240	56876787	\N
28	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:54:05.01	2026-05-03 13:54:08.914	23.606775	58.4916183	14	253	8	16	0	\N	5	7031	10163	42203	\N	\N	\N	14.248	0	0	\N	1	0	\N	-79	-57	-38	\N	\N	1	1.1	0.7	9	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1407	10	23	79	53	42	\N	40	\N	\N	\N	21	\N	\N	76	\N	19	6	\N	\N	100	13.92	47	1	\N	152	0	\N	\N	8867	0		\N	35350	\N	\N	\N	\N	16193	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
29	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:54:05	2026-05-03 13:54:08.914	23.606785	58.4916416	14	219	6	15	0	\N	5	7031	10163	42203	\N	\N	\N	14.245	0	0	\N	1	0	\N	18	151	20	\N	\N	1	1	0.7	6	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1615	9	20	79	53	42	\N	40	\N	\N	\N	19	\N	\N	74	\N	21	0	\N	\N	100	13.92	42	1	\N	150	0	\N	\N	8867	0		\N	34840	\N	\N	\N	\N	16193	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
30	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:54:04	2026-05-03 13:54:08.914	23.60703	58.4917616	14	299	0	15	0	\N	5	7031	10163	42203	\N	\N	\N	14.191	0	0	\N	1	0	\N	-177	194	51	\N	\N	1	1	0.7	0	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1502	7	30	78	53	42	\N	40	\N	\N	\N	21	\N	\N	86	\N	10	-2	\N	\N	100	13.92	56	1	\N	149	0	\N	\N	8867	0		\N	35220	\N	\N	\N	\N	16193	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
31	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:54:11	2026-05-03 13:54:13.553	23.606775	58.49145	15	291	11	16	0	\N	5	7031	10163	42203	\N	\N	\N	14.232	0	0	\N	1	1	\N	-41	50	3	\N	\N	1	1.3	0.6	11	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	950	7	29	79	52	42	\N	40	\N	\N	\N	14	\N	\N	72	\N	9	8	\N	\N	100	13.86	45	1	\N	157	0	\N	\N	8867	0		\N	23400	\N	\N	\N	\N	16194	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
32	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:54:15	2026-05-03 13:54:17.432	23.6068233	58.4913883	16	334	6	17	0	\N	5	7031	10163	42203	\N	\N	\N	14.247	0	0	\N	1	1	\N	-85	92	16	\N	\N	1	0.9	0.6	6	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1582	8	22	80	52	42	\N	40	\N	\N	\N	21	\N	\N	78	\N	18	-1	\N	\N	100	13.96	46	1	\N	161	0	\N	\N	8867	0		\N	35040	\N	\N	\N	\N	16194	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
33	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:54:16	2026-05-03 13:54:18.409	23.6068433	58.491385	16	348	9	17	0	\N	5	7031	10163	42203	\N	\N	\N	14.275	0	0	\N	1	1	\N	-89	80	9	\N	\N	1	0.9	0.6	9	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1675	12	24	80	52	42	\N	40	\N	\N	\N	22	\N	\N	82	\N	12	3	\N	\N	100	13.92	53	1	\N	162	0	\N	\N	8867	0		\N	34940	\N	\N	\N	\N	16194	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
34	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:54:21	2026-05-03 13:54:23.212	23.6070833	58.491405	17	5	26	17	0	\N	5	7031	10163	42203	\N	\N	\N	14.28	0	0	\N	1	1	\N	0	-36	42	\N	\N	1	1.1	0.6	26	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	2133	27	24	80	51	42	\N	40	\N	\N	\N	21	\N	\N	80	\N	14	2	\N	\N	100	13.9	57	1	\N	167	0	\N	\N	8867	0		\N	34840	\N	\N	\N	\N	16194	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
35	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:54:18	2026-05-03 13:54:23.212	23.606915	58.4913833	17	1	16	16	0	\N	5	7031	10163	42203	\N	\N	\N	14.236	0	0	\N	1	1	\N	-89	57	57	\N	\N	1	1.3	0.6	16	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1496	19	35	80	52	42	\N	40	\N	\N	\N	22	\N	\N	94	\N	0	7	\N	\N	100	13.96	74	1	\N	164	0	\N	\N	8867	0		\N	35480	\N	\N	\N	\N	16194	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
36	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:54:28	2026-05-03 13:54:30.67	23.6076199	58.4914833	17	16	34	17	0	\N	5	7031	10163	42203	\N	\N	\N	14.273	0	0	\N	1	1	\N	-46	86	14	\N	\N	1	1.1	0.6	34	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1360	33	40	82	51	42	\N	40	\N	\N	\N	22	\N	\N	95	\N	6	3	\N	\N	100	13.9	74	0.99	\N	174	0	\N	\N	8867	0		\N	35030	\N	\N	\N	\N	16194	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
37	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:54:34	2026-05-03 13:54:36.129	23.6081083	58.4917333	21	28	38	16	0	\N	5	7031	10163	42203	\N	\N	\N	14.277	0	0	\N	1	1	\N	-132	-27	3	\N	\N	1	1.2	0.6	38	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1365	33	25	83	51	42	\N	40	\N	\N	\N	23	\N	\N	78	\N	3	14	\N	\N	100	13.94	61	1	\N	180	0	\N	\N	8867	0		\N	35350	\N	\N	\N	\N	16194	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
38	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:54:41	2026-05-03 13:54:43.07	23.6087599	58.4918816	25	21	44	14	0	\N	5	7031	10163	42203	\N	\N	\N	14.287	0	0	\N	1	1	\N	-108	-12	79	\N	\N	1	1.5	0.8	44	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1830	45	39	84	49	42	\N	40	\N	\N	\N	22	\N	\N	104	\N	-3	-1	\N	\N	100	14	84	1	\N	187	0	\N	\N	8868	0		\N	34990	\N	\N	\N	\N	16194	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
39	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:54:36	2026-05-03 13:54:43.07	23.6082783	58.4917816	22	15	34	13	0	\N	5	7031	10163	42203	\N	\N	\N	14.262	0	0	\N	1	1	\N	-50	105	26	\N	\N	1	1.1	0.8	34	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1516	37	42	84	51	42	\N	40	\N	\N	\N	22	\N	\N	105	\N	-3	-2	\N	\N	100	13.92	85	1	\N	182	0	\N	\N	8868	0		\N	34710	\N	\N	\N	\N	16194	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
40	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:54:49	2026-05-03 13:54:51.231	23.6095983	58.4922883	29	27	43	15	0	\N	5	7031	10163	42203	\N	\N	\N	14.278	0	0	\N	1	1	\N	42	11	11	\N	\N	1	1.4	0.7	43	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1329	42	7	86	50	42	\N	40	\N	\N	\N	13	\N	\N	28	\N	-8	0	\N	\N	100	13.96	14	1.06	\N	195	0	\N	\N	8868	0		\N	25400	\N	\N	\N	\N	16194	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
41	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:54:55	2026-05-03 13:54:56.991	23.6101283	58.49264	27	38	39	17	0	\N	5	7031	10163	42203	\N	\N	\N	14.3	0	0	\N	1	1	\N	6	272	30	\N	\N	1	0.9	0.6	39	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1328	40	30	86	51	41	\N	40	\N	\N	\N	22	\N	\N	81	\N	15	-2	\N	\N	100	13.94	58	1	\N	201	0	\N	\N	8868	0		\N	34850	\N	\N	\N	\N	16194	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
42	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:54:56	2026-05-03 13:54:58.192	23.6101816	58.4927366	26	50	38	17	0	\N	5	7031	10163	42203	\N	\N	\N	14.276	0	0	\N	1	1	\N	-50	238	38	\N	\N	1	0.9	0.6	38	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1327	40	37	86	51	41	\N	40	\N	\N	\N	22	\N	\N	90	\N	6	3	\N	\N	100	13.94	64	1	\N	202	0	\N	\N	8868	0		\N	35060	\N	\N	\N	\N	16194	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
43	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:54:58	2026-05-03 13:55:01.051	23.6102166	58.492955	27	78	37	19	0	\N	5	7031	10163	42203	\N	\N	\N	14.288	0	0	\N	1	1	\N	-58	35	44	\N	\N	1	1.1	0.6	37	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1352	42	33	86	50	41	\N	40	\N	\N	\N	22	\N	\N	87	\N	9	0	\N	\N	100	13.96	60	1	\N	204	0	\N	\N	8868	0		\N	34920	\N	\N	\N	\N	16194	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
44	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:54:57	2026-05-03 13:55:01.051	23.6102049	58.4928466	26	66	36	19	0	\N	5	7031	10163	42203	\N	\N	\N	14.262	0	0	\N	1	1	\N	-19	271	55	\N	\N	1	0.8	0.5	36	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1325	41	35	86	51	41	\N	40	\N	\N	\N	22	\N	\N	89	\N	7	1	\N	\N	100	13.94	63	1	\N	203	0	\N	\N	8868	0		\N	34740	\N	\N	\N	\N	16194	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
45	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:55:00	2026-05-03 13:55:02.031	23.6101749	58.4931883	27	98	41	18	0	\N	5	7031	10163	42203	\N	\N	\N	14.296	0	0	\N	1	1	\N	-118	36	12	\N	\N	1	0.9	0.6	41	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1427	44	51	86	50	41	\N	40	\N	\N	\N	23	\N	\N	118	\N	-1	0	\N	\N	100	13.92	103	1	\N	206	0	\N	\N	8868	0		\N	34850	\N	\N	\N	\N	16194	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
46	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:55:05	2026-05-03 13:55:07.373	23.609935	58.49385	31	107	51	19	0	\N	5	1932	10163	42203	\N	\N	\N	14.299	0	0	\N	1	1	\N	-67	12	72	\N	\N	1	0.8	0.5	51	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1347	50	39	87	48	41	\N	40	\N	\N	\N	23	\N	\N	95	\N	7	2	\N	\N	100	13.9	73	1	\N	212	0	\N	\N	8868	0		\N	34900	\N	\N	\N	\N	16194	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
47	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:55:12	2026-05-03 13:55:14.454	23.6096533	58.4948133	33	107	50	19	0	\N	4	1932	10163	42203	\N	\N	\N	14.267	0	0	\N	1	1	\N	-60	-3	45	\N	\N	1	0.8	0.5	50	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1324	50	50	89	49	41	\N	40	\N	\N	\N	25	\N	\N	104	\N	0	0	\N	\N	100	13.88	91	0.99	\N	219	0	\N	\N	8868	0		\N	35080	\N	\N	\N	\N	16194	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
48	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:55:19	2026-05-03 13:55:21.033	23.6093849	58.4957533	34	109	51	19	0	\N	4	1932	10163	42203	\N	\N	\N	14.275	0	0	\N	1	1	\N	163	153	35	\N	\N	1	0.8	0.5	51	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1054	41	10	89	49	41	\N	39	\N	\N	\N	14	\N	\N	30	\N	4	-1	\N	\N	100	13.94	16	1	\N	226	0	\N	\N	8868	0		\N	17180	\N	\N	\N	\N	16194	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
49	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:55:21	2026-05-03 13:55:23.709	23.6092866	58.4959483	34	119	39	20	0	\N	4	1932	10163	42203	\N	\N	\N	14.251	0	0	\N	1	1	\N	39	226	33	\N	\N	1	0.8	0.5	39	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1039	33	14	89	49	41	\N	39	\N	\N	\N	13	\N	\N	36	\N	-2	-3	\N	\N	100	13.88	19	1	\N	228	0	\N	\N	8868	0		\N	22070	\N	\N	\N	\N	16194	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
50	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:55:23	2026-05-03 13:55:24.611	23.6091716	58.49609	34	134	35	19	0	\N	4	1932	10163	42203	\N	\N	\N	14.272	0	0	\N	1	1	\N	24	116	40	\N	\N	1	0.9	0.5	35	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1064	29	10	89	50	41	\N	40	\N	\N	\N	15	\N	\N	28	\N	1	-1	\N	\N	100	13.9	15	1	\N	230	0	\N	\N	8868	0		\N	21350	\N	\N	\N	\N	16194	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
51	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:55:25	2026-05-03 13:55:27.412	23.6090366	58.4961783	34	146	31	20	0	\N	4	1932	10163	42203	\N	\N	\N	14.277	0	0	\N	1	1	\N	5	-47	65	\N	\N	1	1	0.5	31	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1118	27	11	89	50	41	\N	40	\N	\N	\N	19	\N	\N	38	\N	10	1	\N	\N	100	13.94	23	1	\N	232	0	\N	\N	8868	0		\N	21840	\N	\N	\N	\N	16194	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
52	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:55:29	2026-05-03 13:55:31.49	23.6088316	58.4963266	32	122	25	20	0	\N	4	1932	10163	42203	\N	\N	\N	14.286	0	0	\N	1	1	\N	29	-207	32	\N	\N	1	1	0.5	25	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1061	26	23	88	51	41	\N	39	\N	\N	\N	20	\N	\N	61	\N	24	3	\N	\N	100	13.96	35	1	\N	236	0	\N	\N	8868	0		\N	30180	\N	\N	\N	\N	16194	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
53	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:55:31	2026-05-03 13:55:32.853	23.6088083	58.4964666	33	88	25	21	0	\N	4	1932	10163	42203	\N	\N	\N	14.27	0	0	\N	1	1	\N	16	-183	91	\N	\N	1	1	0.5	25	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1051	26	25	88	51	40	\N	39	\N	\N	\N	20	\N	\N	62	\N	23	2	\N	\N	100	13.9	36	1	\N	238	0	\N	\N	8868	0		\N	30500	\N	\N	\N	\N	16194	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
54	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:55:30	2026-05-03 13:55:32.853	23.6088116	58.4963933	33	105	25	20	0	\N	4	1932	10163	42203	\N	\N	\N	14.305	0	0	\N	1	1	\N	35	-195	20	\N	\N	1	0.8	0.5	25	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1051	26	25	88	51	41	\N	39	\N	\N	\N	20	\N	\N	63	\N	23	2	\N	\N	100	13.98	36	1	\N	237	0	\N	\N	8868	0		\N	30660	\N	\N	\N	\N	16194	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
55	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:55:32	2026-05-03 13:55:34.051	23.6088166	58.4965333	32	74	25	20	0	\N	4	1932	10163	42203	\N	\N	\N	14.258	0	0	\N	1	1	\N	3	-259	19	\N	\N	1	1	0.5	25	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1055	26	25	88	51	40	\N	39	\N	\N	\N	21	\N	\N	64	\N	23	2	\N	\N	100	13.94	37	1	\N	239	0	\N	\N	8868	0		\N	31000	\N	\N	\N	\N	16194	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
56	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:55:34	2026-05-03 13:55:35.734	23.6088966	58.4966416	33	41	26	21	0	\N	4	471	10163	42203	\N	\N	\N	14.244	0	0	\N	1	1	\N	-53	-8	21	\N	\N	1	0.9	0.5	26	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1162	28	56	88	51	40	\N	39	\N	\N	\N	22	\N	\N	106	\N	-1	-1	\N	\N	100	13.96	85	1	\N	241	0	\N	\N	8868	0		\N	35150	\N	\N	\N	\N	16194	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
57	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:55:33	2026-05-03 13:55:35.734	23.60885	58.4965966	33	61	25	20	0	\N	4	471	10163	42203	\N	\N	\N	14.24	0	0	\N	1	1	\N	-85	-227	59	\N	\N	1	0.8	0.5	25	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1080	26	49	88	51	40	\N	39	\N	\N	\N	22	\N	\N	100	\N	3	0	\N	\N	100	13.92	76	1	\N	240	0	\N	\N	8868	0		\N	35340	\N	\N	\N	\N	16194	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
58	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:55:35	2026-05-03 13:55:36.813	23.6089649	58.4966683	32	26	27	21	0	\N	4	471	10163	42203	\N	\N	\N	14.274	0	0	\N	1	1	\N	-80	45	-1	\N	\N	1	1	0.5	27	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1317	30	55	88	50	40	\N	39	\N	\N	\N	21	\N	\N	105	\N	1	1	\N	\N	100	13.92	82	1	\N	242	0	\N	\N	8868	0		\N	35240	\N	\N	\N	\N	16194	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
59	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:55:41	2026-05-03 13:55:43.111	23.6093883	58.4968783	31	44	26	21	0	\N	4	471	10163	42203	\N	\N	\N	14.303	0	0	\N	1	1	\N	9	96	42	\N	\N	1	0.8	0.5	26	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1388	24	33	88	50	40	\N	39	\N	\N	\N	14	\N	\N	73	\N	16	0	\N	\N	100	13.96	45	1	\N	248	0	\N	\N	8868	0		\N	25290	\N	\N	\N	\N	16194	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
60	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:55:45	2026-05-03 13:55:46.929	23.6095016	58.49709	26	73	19	21	0	\N	4	471	10163	42203	\N	\N	\N	14.29	0	0	\N	1	1	\N	51	43	48	\N	\N	1	1	0.5	19	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1078	17	14	88	50	40	\N	39	\N	\N	\N	13	\N	\N	40	\N	6	5	\N	\N	100	13.92	23	1	\N	252	0	\N	\N	8868	0		\N	24070	\N	\N	\N	\N	16194	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
61	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:55:43	2026-05-03 13:55:46.929	23.6094583	58.4969866	28	60	23	21	0	\N	4	471	10163	42203	\N	\N	\N	14.279	0	0	\N	1	1	\N	34	78	45	\N	\N	1	1	0.5	23	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1301	20	5	88	50	40	\N	39	\N	\N	\N	16	\N	\N	24	\N	28	3	\N	\N	100	13.98	16	1	\N	250	0	\N	\N	8868	0		\N	33350	\N	\N	\N	\N	16194	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
62	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:55:47	2026-05-03 13:55:49.491	23.609515	58.4971883	26	84	16	20	0	\N	4	471	10163	42203	\N	\N	\N	14.273	0	0	\N	1	1	\N	122	-16	22	\N	\N	1	1	0.5	16	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	858	9	20	88	50	40	\N	39	\N	\N	\N	16	\N	\N	50	\N	16	0	\N	\N	100	13.98	32	1	\N	254	0	\N	\N	8868	0		\N	21760	\N	\N	\N	\N	16194	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
63	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:55:49	2026-05-03 13:55:52.07	23.6095183	58.497245	25	89	6	20	0	\N	4	471	10163	42203	\N	\N	\N	14.273	0	0	\N	1	1	\N	-13	-25	31	\N	\N	1	1	0.5	6	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	847	2	25	88	51	40	\N	39	\N	\N	\N	17	\N	\N	63	\N	17	-3	\N	\N	100	14.02	41	1	\N	256	0	\N	\N	8868	0		\N	25250	\N	\N	\N	\N	16194	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
64	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:55:52	2026-05-03 13:55:54.651	23.6095199	58.4972833	25	103	9	20	0	\N	4	471	10163	42203	\N	\N	\N	14.282	0	0	\N	1	1	\N	-214	60	56	\N	\N	1	0.8	0.5	9	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	2583	19	43	87	50	40	\N	39	\N	\N	\N	26	\N	\N	107	\N	6	0	\N	\N	100	13.94	85	1	\N	259	0	\N	\N	8868	0		\N	33780	\N	\N	\N	\N	16194	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
65	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:55:54	2026-05-03 13:55:55.534	23.6094933	58.4973666	25	112	22	20	0	\N	4	471	10163	42203	\N	\N	\N	14.32	0	0	\N	1	1	\N	51	19	29	\N	\N	1	0.8	0.5	22	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	2278	29	42	88	48	40	\N	39	\N	\N	\N	20	\N	\N	99	\N	-7	0	\N	\N	100	13.94	54	0.98	\N	261	0	\N	\N	8868	0		\N	35050	\N	\N	\N	\N	16194	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
66	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:56:04	2026-05-03 13:56:06.155	23.609225	58.4979666	27	117	20	20	0	\N	4	471	10163	42203	\N	\N	\N	14.285	0	0	\N	1	1	\N	-44	-11	36	\N	\N	1	1	0.5	20	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1520	19	17	88	50	40	\N	39	\N	\N	\N	20	\N	\N	63	\N	25	3	\N	\N	100	13.96	34	1	\N	271	0	\N	\N	8868	0		\N	35080	\N	\N	\N	\N	16195	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
67	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:56:14	2026-05-03 13:56:15.829	23.60897	58.4985783	28	122	30	19	0	\N	5	471	10163	42203	\N	\N	\N	14.276	0	0	\N	1	1	\N	-89	0	78	\N	\N	1	1.1	0.5	30	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1627	29	23	88	50	40	\N	39	\N	\N	\N	22	\N	\N	79	\N	17	-1	\N	\N	100	13.94	48	0.97	\N	281	0	\N	\N	8868	0		\N	34910	\N	\N	\N	\N	16195	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
68	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:56:25	2026-05-03 13:56:27.07	23.6086	58.4994116	28	115	26	19	0	\N	5	471	10163	42203	\N	\N	\N	14.277	0	0	\N	1	1	\N	-27	-21	59	\N	\N	1	1	0.5	26	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1091	27	34	88	50	40	\N	39	\N	\N	\N	21	\N	\N	84	\N	15	-3	\N	\N	100	13.88	50	1	\N	292	0	\N	\N	8869	0		\N	35580	\N	\N	\N	\N	16195	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
69	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:56:30	2026-05-03 13:56:31.971	23.6084633	58.4997583	29	103	27	19	0	\N	5	471	10163	42203	\N	\N	\N	14.305	0	0	\N	1	1	\N	66	12	13	\N	\N	1	1.1	0.5	27	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	970	24	14	87	50	40	\N	39	\N	\N	\N	13	\N	\N	37	\N	5	-2	\N	\N	100	13.94	21	1	\N	297	0	\N	\N	8869	0		\N	17800	\N	\N	\N	\N	16195	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
70	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:56:35	2026-05-03 13:56:36.789	23.6083533	58.5000533	31	113	19	18	0	\N	5	471	10163	42203	\N	\N	\N	14.29	0	0	\N	1	1	\N	-9	28	5	\N	\N	1	1.1	0.6	19	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1045	19	17	88	51	40	\N	39	\N	\N	\N	13	\N	\N	42	\N	3	3	\N	\N	100	13.96	23	1	\N	302	0	\N	\N	8869	0		\N	26860	\N	\N	\N	\N	16195	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
71	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:56:55	2026-05-03 13:56:56.795	23.60804	58.5007916	33	113	12	20	0	\N	4	471	10163	42203	\N	\N	\N	14.287	0	0	\N	1	1	\N	18	10	0	\N	\N	1	1	0.5	12	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	954	12	21	87	51	40	\N	39	\N	\N	\N	13	\N	\N	52	\N	4	0	\N	\N	100	13.92	30	1	\N	321	0	\N	\N	8869	0		\N	24010	\N	\N	\N	\N	16195	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
72	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:56:45	2026-05-03 13:56:56.795	23.6081783	58.5004666	32	111	13	19	0	\N	4	471	10163	42203	\N	\N	\N	14.285	0	0	\N	1	1	\N	0	29	17	\N	\N	1	1	0.5	13	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	927	12	16	87	51	40	\N	39	\N	\N	\N	17	\N	\N	39	\N	21	0	\N	\N	100	13.9	21	1	\N	311	0	\N	\N	8869	0		\N	21850	\N	\N	\N	\N	16195	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
73	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:57:05	2026-05-03 13:57:08.853	23.6078816	58.5011733	31	109	15	22	0	\N	4	471	10163	42203	\N	\N	\N	14.313	0	0	\N	1	1	\N	62	24	21	\N	\N	1	0.9	0.5	15	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1659	19	39	88	50	40	\N	39	\N	\N	\N	20	\N	\N	100	\N	3	-2	\N	\N	100	13.98	79	1	\N	331	0	\N	\N	8869	0		\N	35060	\N	\N	\N	\N	16195	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
74	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:57:11	2026-05-03 13:57:12.869	23.6077533	58.5015033	30	114	26	21	0	\N	4	2733	10163	42203	\N	\N	\N	14.308	0	0	\N	1	1	\N	-22	5	38	\N	\N	1	1	0.5	26	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	2197	28	32	88	49	40	\N	39	\N	\N	\N	23	\N	\N	89	\N	9	0	\N	\N	100	13.98	71	1	\N	337	0	\N	\N	8869	0		\N	34410	\N	\N	\N	\N	16195	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
75	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:57:21	2026-05-03 13:57:22.771	23.6074416	58.5022183	32	112	25	19	0	\N	4	2733	10163	42203	\N	\N	\N	14.294	0	0	\N	1	1	\N	-82	45	29	\N	\N	1	1	0.5	25	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	2074	22	25	88	50	40	\N	39	\N	\N	\N	25	\N	\N	91	\N	3	-2	\N	\N	100	13.9	77	1	\N	347	0	\N	\N	8869	0		\N	34460	\N	\N	\N	\N	16195	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
76	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:57:25	2026-05-03 13:57:26.81	23.6073216	58.5024683	31	128	26	18	0	\N	4	2733	10163	42203	\N	\N	\N	14.289	0	0	\N	1	1	\N	81	28	12	\N	\N	1	1.1	0.6	26	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1289	23	10	88	49	40	\N	39	\N	\N	\N	13	\N	\N	36	\N	6	9	\N	\N	100	13.92	19	1	\N	351	0	\N	\N	8869	0		\N	28010	\N	\N	\N	\N	16195	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
77	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:57:29	2026-05-03 13:57:30.731	23.607225	58.5026599	32	117	16	18	0	\N	4	2733	10163	42203	\N	\N	\N	14.268	0	0	\N	1	1	\N	19	34	31	\N	\N	1	1.1	0.6	16	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1202	15	19	88	50	40	\N	39	\N	\N	\N	13	\N	\N	52	\N	6	2	\N	\N	100	13.94	31	1	\N	355	0	\N	\N	8869	0		\N	30360	\N	\N	\N	\N	16195	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
78	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:57:39	2026-05-03 13:57:40.488	23.6071283	58.502925	30	111	5	20	0	\N	4	2733	10163	42203	\N	\N	\N	14.275	0	0	\N	1	1	\N	-6	68	16	\N	\N	1	1.1	0.5	5	1	0	\N	\N	6.601	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	956	5	28	88	50	40	\N	39	\N	\N	\N	13	\N	\N	65	\N	2	-3	\N	\N	100	13.98	40	1	\N	365	0	\N	\N	8869	0		\N	29280	\N	\N	\N	\N	16195	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
79	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:57:45	2026-05-03 13:57:46.53	23.6070983	58.5029883	29	125	7	17	0	\N	4	2733	10163	42203	\N	\N	\N	14.297	0	0	\N	1	1	\N	-198	37	56	\N	\N	1	0.9	0.6	7	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1725	18	47	89	50	40	\N	39	\N	\N	\N	23	\N	\N	126	\N	1	0	\N	\N	100	13.92	98	1	\N	371	0	\N	\N	8869	0		\N	34820	\N	\N	\N	\N	16195	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
80	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:57:48	2026-05-03 13:57:50.112	23.6070366	58.5032083	28	108	29	16	0	\N	4	2733	10163	42203	\N	\N	\N	14.286	0	0	\N	1	1	\N	-63	47	91	\N	\N	1	1.1	0.6	29	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1838	30	34	89	49	40	\N	39	\N	\N	\N	22	\N	\N	91	\N	10	3	\N	\N	100	13.96	68	1	\N	374	0	\N	\N	8869	0		\N	34540	\N	\N	\N	\N	16195	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
81	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:57:46	2026-05-03 13:57:50.112	23.6070799	58.5030566	29	110	18	17	0	\N	4	2733	10163	42203	\N	\N	\N	14.295	0	0	\N	1	1	\N	-134	48	79	\N	\N	1	1	0.6	18	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1825	23	39	89	50	40	\N	39	\N	\N	\N	23	\N	\N	103	\N	6	1	\N	\N	100	14.02	81	1	\N	372	0	\N	\N	8869	0		\N	34660	\N	\N	\N	\N	16195	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
82	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:57:53	2026-05-03 13:57:54.634	23.6069	58.5036933	27	102	43	16	0	\N	4	2733	10163	42203	\N	\N	\N	14.303	0	0	\N	1	1	\N	-90	0	70	\N	\N	1	1.1	0.6	43	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	2425	44	50	89	48	40	\N	39	\N	\N	\N	23	\N	\N	119	\N	-3	0	\N	\N	100	13.96	93	1	\N	379	0	\N	\N	8869	0		\N	34530	\N	\N	\N	\N	16195	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
83	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:58:00	2026-05-03 13:58:01.709	23.606825	58.50453	29	92	35	16	0	\N	4	2731	10163	42203	\N	\N	\N	14.269	0	0	\N	1	1	\N	-7	33	44	\N	\N	1	1.1	0.6	35	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1178	35	11	90	49	40	\N	39	\N	\N	\N	13	\N	\N	33	\N	-1	-1	\N	\N	100	13.96	17	1	\N	386	0	\N	\N	8869	0		\N	18000	\N	\N	\N	\N	16195	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
84	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:58:07	2026-05-03 13:58:09.19	23.6068316	58.5050983	28	84	25	19	0	\N	4	2731	10163	42203	\N	\N	\N	14.294	0	0	\N	1	1	\N	56	-3	37	\N	\N	1	1	0.5	25	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1018	25	16	90	50	40	\N	39	\N	\N	\N	13	\N	\N	40	\N	4	4	\N	\N	100	13.96	23	1	\N	393	0	\N	\N	8869	0		\N	23190	\N	\N	\N	\N	16195	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
85	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:58:17	2026-05-03 13:58:18.871	23.606865	58.50573	27	86	20	20	0	\N	5	2731	10163	42203	\N	\N	\N	14.284	0	0	\N	1	1	\N	7	-24	57	\N	\N	1	1	0.5	20	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1101	20	9	89	50	40	\N	39	\N	\N	\N	15	\N	\N	29	\N	6	2	\N	\N	100	13.92	15	1	\N	403	0	\N	\N	8869	0		\N	19190	\N	\N	\N	\N	16195	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
86	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:58:25	2026-05-03 13:58:26.446	23.6068983	58.5061916	29	87	33	21	0	\N	5	2731	10163	42203	\N	\N	\N	14.297	0	0	\N	1	1	\N	-85	3	89	\N	\N	1	1	0.5	33	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1853	34	9	89	49	40	\N	39	\N	\N	\N	23	\N	\N	34	\N	36	-5	\N	\N	100	13.94	49	1	\N	411	0	\N	\N	8869	0		\N	33580	\N	\N	\N	\N	16195	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
87	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:58:30	2026-05-03 13:58:31.529	23.606945	58.50673	30	84	44	21	0	\N	5	2731	10163	42203	\N	\N	\N	14.277	0	0	\N	1	1	\N	31	-20	0	\N	\N	1	0.8	0.5	44	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	3448	49	98	89	48	40	\N	39	\N	\N	\N	13	\N	\N	219	\N	-2	-1	\N	\N	100	13.9	200	1	\N	416	0	\N	\N	8869	0		\N	34950	\N	\N	\N	\N	16195	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
88	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:58:35	2026-05-03 13:58:36.492	23.6069816	58.5074333	33	85	54	21	0	\N	5	2731	10163	42203	\N	\N	\N	14.286	0	0	\N	1	1	\N	-221	-16	149	\N	\N	1	0.8	0.5	54	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1761	55	38	90	48	40	\N	39	\N	\N	\N	23	\N	\N	107	\N	6	-2	\N	\N	100	13.94	85	1	\N	421	0	\N	\N	8869	0		\N	34860	\N	\N	\N	\N	16196	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
89	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:58:42	2026-05-03 13:58:43.409	23.6070616	58.5085366	33	89	61	20	0	\N	4	2731	10163	42203	\N	\N	\N	14.282	0	0	\N	1	1	\N	-120	46	121	\N	\N	1	1	0.5	61	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1621	61	36	91	47	40	\N	39	\N	\N	\N	24	\N	\N	98	\N	9	-2	\N	\N	100	13.92	82	1	\N	428	0	\N	\N	8869	0		\N	34760	\N	\N	\N	\N	16196	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
90	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:58:47	2026-05-03 13:58:49.091	23.60696	58.5094249	29	99	64	20	0	\N	4	2731	10163	42203	\N	\N	\N	14.297	0	0	\N	1	1	\N	-46	-14	71	\N	\N	1	0.8	0.5	64	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1637	61	8	92	46	41	\N	39	\N	\N	\N	24	\N	\N	33	\N	36	-1	\N	\N	100	13.92	22	1	\N	433	0	\N	\N	8870	0		\N	29900	\N	\N	\N	\N	16196	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
91	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:58:51	2026-05-03 13:58:52.59	23.6068333	58.5100433	35	109	62	20	0	\N	4	2731	10163	42203	\N	\N	\N	14.268	0	0	\N	1	1	\N	-113	72	58	\N	\N	1	0.8	0.5	62	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1683	63	70	93	48	42	\N	39	\N	\N	\N	26	\N	\N	163	\N	-4	-2	\N	\N	100	13.86	142	1	\N	437	0	\N	\N	8870	0		\N	35090	\N	\N	\N	\N	16196	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
92	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:58:56	2026-05-03 13:58:57.408	23.606485	58.510805	38	120	63	16	0	\N	4	2731	10163	42203	\N	\N	\N	14.305	0	0	\N	1	1	\N	12	105	96	\N	\N	1	0.9	0.6	63	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1712	65	49	93	48	42	\N	39	\N	\N	\N	20	\N	\N	112	\N	-8	0	\N	\N	100	13.92	81	1	\N	442	0	\N	\N	8870	0		\N	34910	\N	\N	\N	\N	16196	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
93	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:59:01	2026-05-03 13:59:02.268	23.605955	58.5115866	46	131	68	17	0	\N	4	4792	10163	42203	\N	\N	\N	14.301	0	0	\N	1	1	\N	47	56	123	\N	\N	1	0.9	0.6	68	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1516	68	7	93	47	42	\N	39	\N	\N	\N	13	\N	\N	24	\N	29	0	\N	\N	100	13.9	12	1	\N	447	0	\N	\N	8870	0		\N	31650	\N	\N	\N	\N	16196	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
94	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:59:05	2026-05-03 13:59:06.448	23.6054416	58.5121083	46	142	68	17	0	\N	4	4792	10163	42203	\N	\N	\N	14.288	0	0	\N	1	1	\N	-20	32	14	\N	\N	1	1.2	0.6	68	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1555	69	37	93	49	42	\N	39	\N	\N	\N	22	\N	\N	95	\N	6	0	\N	\N	100	13.94	73	1	\N	451	0	\N	\N	8870	0		\N	34970	\N	\N	\N	\N	16196	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
95	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:59:10	2026-05-03 13:59:11.408	23.6046983	58.5125966	43	152	73	18	0	\N	4	4792	10163	42203	\N	\N	\N	14.305	0	0	\N	1	1	\N	53	48	79	\N	\N	1	0.9	0.6	73	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1673	75	42	92	49	41	\N	39	\N	\N	\N	20	\N	\N	101	\N	-9	-1	\N	\N	100	13.96	74	1	\N	456	0	\N	\N	8870	0		\N	34910	\N	\N	\N	\N	16196	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
96	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:59:15	2026-05-03 13:59:16.47	23.6038183	58.5130583	36	152	77	17	0	\N	3	4792	10163	42203	\N	\N	\N	14.302	0	0	\N	1	1	\N	3	21	201	\N	\N	1	0.9	0.6	77	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1736	77	32	92	49	41	\N	39	\N	\N	\N	24	\N	\N	89	\N	11	3	\N	\N	100	13.96	65	1	\N	460	0	\N	\N	8870	0		\N	34770	\N	\N	\N	\N	16196	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
97	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:59:20	2026-05-03 13:59:21.51	23.6029716	58.5135916	36	149	79	16	0	\N	3	4792	10163	42203	\N	\N	\N	14.292	0	0	\N	1	1	\N	14	-35	88	\N	\N	1	1.3	0.6	79	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1746	76	8	91	48	41	\N	39	\N	\N	\N	22	\N	\N	39	\N	34	0	\N	\N	100	13.92	30	1	\N	466	0	\N	\N	8870	0		\N	32140	\N	\N	\N	\N	16196	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
98	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:59:25	2026-05-03 13:59:26.788	23.6022016	58.5142166	36	138	75	16	0	\N	3	4792	10163	42203	\N	\N	\N	14.289	0	0	\N	1	1	\N	-83	-94	64	\N	\N	1	1	0.6	75	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1725	77	63	91	49	41	\N	39	\N	\N	\N	28	\N	\N	149	\N	-1	0	\N	\N	100	13.9	134	1	\N	471	0	\N	\N	8870	0		\N	34960	\N	\N	\N	\N	16196	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
99	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:59:29	2026-05-03 13:59:30.33	23.6016216	58.514855	35	128	80	16	0	\N	3	4792	10163	42203	\N	\N	\N	14.482	0	0	\N	1	1	\N	37	43	81	\N	\N	1	0.9	0.6	80	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1763	78	40	90	48	41	\N	39	\N	\N	\N	24	\N	\N	101	\N	6	0	\N	\N	100	13.96	79	1	\N	474	0	\N	\N	8870	0		\N	34810	\N	\N	\N	\N	16197	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
100	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:59:32	2026-05-03 13:59:38.529	23.6011966	58.51559	37	118	79	16	0	\N	3	4792	10163	42203	\N	\N	\N	14.295	0	0	\N	1	1	\N	-272	-3	104	\N	\N	1	0.9	0.6	79	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1755	78	46	91	48	41	\N	39	\N	\N	\N	25	\N	\N	119	\N	3	-2	\N	\N	100	13.92	96	1	\N	478	0	\N	\N	8870	0		\N	35100	\N	\N	\N	\N	16197	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
101	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:59:37	2026-05-03 13:59:39.546	23.600825	58.5165466	41	112	79	15	0	\N	3	4792	10163	42203	\N	\N	\N	14.282	0	0	\N	1	1	\N	-13	-24	85	\N	\N	1	1	0.6	79	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1755	78	34	91	48	41	\N	39	\N	\N	\N	23	\N	\N	90	\N	9	-1	\N	\N	100	13.98	69	1	\N	483	0	\N	\N	8871	0		\N	34790	\N	\N	\N	\N	16197	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
102	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:59:42	2026-05-03 13:59:44.388	23.6004483	58.51755	38	115	73	15	0	\N	5	2042	10163	42203	\N	\N	\N	14.301	0	0	\N	1	1	\N	-28	51	33	\N	\N	1	1	0.6	73	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1637	73	27	92	49	41	\N	39	\N	\N	\N	23	\N	\N	84	\N	13	3	\N	\N	100	13.94	56	1	\N	488	0	\N	\N	8871	0		\N	35090	\N	\N	\N	\N	16197	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
103	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:59:47	2026-05-03 13:59:49.236	23.5999283	58.5184183	38	128	78	16	0	\N	5	2042	10163	42203	\N	\N	\N	14.293	0	0	\N	1	1	\N	41	97	181	\N	\N	1	0.9	0.6	78	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1742	78	46	91	48	41	\N	39	\N	\N	\N	20	\N	\N	108	\N	-13	1	\N	\N	100	13.96	75	1	\N	493	0	\N	\N	8871	0		\N	34870	\N	\N	\N	\N	16197	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
104	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:59:52	2026-05-03 13:59:54.191	23.5992333	58.5192116	35	140	80	16	0	\N	5	2042	10163	42203	\N	\N	\N	14.298	0	0	\N	1	1	\N	-4	100	62	\N	\N	1	0.9	0.6	80	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1799	80	25	91	48	41	\N	39	\N	\N	\N	23	\N	\N	80	\N	15	1	\N	\N	100	13.92	51	1	\N	498	0	\N	\N	8871	0		\N	34820	\N	\N	\N	\N	16197	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
105	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 13:59:57	2026-05-03 13:59:59.149	23.598375	58.51982	34	151	82	18	0	\N	5	2042	10163	42203	\N	\N	\N	14.303	0	0	\N	1	1	\N	-33	48	73	\N	\N	1	0.9	0.6	82	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1842	82	30	91	49	41	\N	39	\N	\N	\N	23	\N	\N	86	\N	12	4	\N	\N	100	13.92	60	1.08	\N	503	0	\N	\N	8871	0		\N	34870	\N	\N	\N	\N	16197	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
106	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:00:02	2026-05-03 14:00:04.128	23.5973783	58.5203183	30	156	86	16	0	\N	5	2042	10163	42203	\N	\N	\N	14.296	0	0	\N	1	1	\N	111	-15	89	\N	\N	1	0.9	0.6	86	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1904	85	48	91	48	41	\N	39	\N	\N	\N	21	\N	\N	111	\N	-10	-1	\N	\N	100	13.94	90	1	\N	508	0	\N	\N	8871	0		\N	34770	\N	\N	\N	\N	16197	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
107	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:00:07	2026-05-03 14:00:09.127	23.5963733	58.5207533	32	156	85	17	0	\N	5	2042	10163	42203	\N	\N	\N	14.288	0	0	\N	1	1	\N	-106	6	251	\N	\N	1	0.9	0.6	85	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1896	84	42	91	49	41	\N	39	\N	\N	\N	26	\N	\N	113	\N	6	-1	\N	\N	100	13.92	90	1	\N	513	0	\N	\N	8871	0		\N	35000	\N	\N	\N	\N	16197	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
108	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:00:12	2026-05-03 14:00:14.67	23.5954166	58.5213316	32	149	88	18	0	\N	5	2042	10163	42203	\N	\N	\N	14.296	0	0	\N	1	1	\N	-192	27	138	\N	\N	1	0.8	0.5	88	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1986	88	47	91	48	41	\N	39	\N	\N	\N	27	\N	\N	124	\N	5	-2	\N	\N	100	13.88	99	1	\N	518	0	\N	\N	8871	0		\N	35190	\N	\N	\N	\N	16198	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
109	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:00:16	2026-05-03 14:00:18.169	23.5946599	58.5219183	34	143	94	20	0	\N	5	2042	10163	42203	\N	\N	\N	14.276	0	0	\N	1	1	\N	-95	71	158	\N	\N	1	0.8	0.5	94	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	2098	94	63	91	47	41	\N	38	\N	\N	\N	26	\N	\N	156	\N	1	-3	\N	\N	100	13.92	111	1	\N	522	0	\N	\N	8871	0		\N	34960	\N	\N	\N	\N	16198	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
110	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:00:20	2026-05-03 14:00:22.289	23.59392	58.5225483	33	136	99	20	0	\N	5	2042	10163	42203	\N	\N	\N	14.296	0	0	\N	1	1	\N	-15	-21	70	\N	\N	1	0.8	0.5	99	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	2137	96	43	92	46	41	\N	38	\N	\N	\N	13	\N	\N	86	\N	-13	-2	\N	\N	100	13.94	34	1	\N	526	0	\N	\N	8872	0		\N	34750	\N	\N	\N	\N	16198	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
111	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:00:24	2026-05-03 14:00:26.569	23.5932216	58.523335	33	131	95	17	0	\N	5	2042	10163	42203	\N	\N	\N	14.28	0	0	\N	1	1	\N	-85	-119	194	\N	\N	1	0.9	0.6	95	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	2292	94	45	92	48	41	\N	38	\N	\N	\N	72	\N	\N	118	\N	6	0	\N	\N	100	13.96	102	1	\N	530	0	\N	\N	8872	0		\N	35040	\N	\N	\N	\N	16198	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
112	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:00:28	2026-05-03 14:00:31.084	23.59263	58.5241533	34	124	97	18	0	\N	5	2042	10163	42203	\N	\N	\N	14.579	0	0	\N	1	1	\N	-27	29	97	\N	\N	1	0.9	0.5	97	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	3047	95	33	91	49	41	\N	38	\N	\N	\N	27	\N	\N	88	\N	14	7	\N	\N	100	13.88	73	1	\N	534	0	\N	\N	8872	0		\N	35000	\N	\N	\N	\N	16198	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
113	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:00:32	2026-05-03 14:00:42.651	23.5921083	58.5250333	42	118	94	16	0	\N	5	2042	10163	42203	\N	\N	\N	14.296	0	0	\N	1	1	\N	-22	-13	266	\N	\N	1	1.2	0.6	94	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	2021	90	7	90	48	41	\N	38	\N	\N	\N	23	\N	\N	28	\N	39	0	\N	\N	100	13.9	15	0.95	\N	538	0	\N	\N	8872	0		\N	24800	\N	\N	\N	\N	16198	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
114	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:00:42	2026-05-03 14:00:43.863	23.5913266	58.5273033	47	105	86	19	0	\N	5	3703	10162	42203	\N	\N	\N	14.279	0	0	\N	1	1	\N	52	-17	93	\N	\N	1	0.9	0.5	86	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1975	85	19	91	49	41	\N	38	\N	\N	\N	23	\N	\N	63	\N	24	-3	\N	\N	100	13.9	38	1	\N	548	0	\N	\N	8872	0		\N	34850	\N	\N	\N	\N	16198	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
115	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:00:37	2026-05-03 14:00:43.863	23.591655	58.5261633	50	112	88	17	0	\N	5	2042	10163	42203	\N	\N	\N	14.303	0	0	\N	1	1	\N	-117	-34	186	\N	\N	1	0.9	0.6	88	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1934	86	14	90	48	41	\N	38	\N	\N	\N	22	\N	\N	54	\N	31	-4	\N	\N	100	13.98	31	1	\N	543	0	\N	\N	8872	0		\N	34780	\N	\N	\N	\N	16198	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
116	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:00:47	2026-05-03 14:00:48.988	23.591105	58.5284566	51	98	88	18	0	\N	5	3703	10162	42203	\N	\N	\N	14.292	0	0	\N	1	1	\N	-1	-17	41	\N	\N	1	0.9	0.6	88	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1916	86	6	90	50	41	\N	38	\N	\N	\N	18	\N	\N	25	\N	27	0	\N	\N	100	13.96	14	1.42	\N	554	0	\N	\N	8872	0		\N	25180	\N	\N	\N	\N	16198	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
117	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:00:52	2026-05-03 14:00:54.888	23.5909916	58.529635	46	97	85	17	0	\N	5	3703	10162	42203	\N	\N	\N	14.291	0	0	\N	1	1	\N	-18	159	124	\N	\N	1	0.9	0.6	85	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1910	85	39	89	51	41	\N	38	\N	\N	\N	28	\N	\N	102	\N	6	4	\N	\N	100	13.9	86	1	\N	559	0	\N	\N	8872	0		\N	35420	\N	\N	\N	\N	16199	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
118	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:00:55	2026-05-03 14:00:57.484	23.5908183	58.53033	44	108	86	16	0	\N	5	3703	10162	42203	\N	\N	\N	14.267	0	0	\N	1	1	\N	-68	223	63	\N	\N	1	1.2	0.6	86	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1923	86	51	89	50	41	\N	38	\N	\N	\N	41	\N	\N	125	\N	3	-2	\N	\N	100	13.9	110	1	\N	562	0	\N	\N	8872	0		\N	34980	\N	\N	\N	\N	16199	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
119	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:00:59	2026-05-03 14:01:05.112	23.5904699	58.5312183	43	118	90	17	0	\N	5	3703	10162	42203	\N	\N	\N	14.229	0	0	\N	1	1	\N	-18	87	20	\N	\N	1	0.9	0.6	90	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1960	88	6	89	47	41	\N	38	\N	\N	\N	24	\N	\N	23	\N	39	-4	\N	\N	100	13.96	12	1	\N	566	0	\N	\N	8873	0		\N	29710	\N	\N	\N	\N	16199	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
120	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:01:03	2026-05-03 14:01:06.064	23.5899283	58.5320683	45	130	90	15	0	\N	5	3703	10162	42203	\N	\N	\N	14.318	0	0	\N	1	1	\N	-82	11	85	\N	\N	1	1	0.6	90	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	3317	89	50	90	48	41	\N	38	\N	\N	\N	52	\N	\N	127	\N	5	-1	\N	\N	100	13.92	123	1	\N	570	0	\N	\N	8873	0		\N	33630	\N	\N	\N	\N	16199	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
121	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:01:08	2026-05-03 14:01:10.126	23.5891749	58.53298	40	130	88	15	0	\N	5	3702	10162	42203	\N	\N	\N	14.3	0	0	\N	1	1	\N	35	-50	52	\N	\N	1	1.3	0.6	88	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	2126	85	9	89	49	40	\N	38	\N	\N	\N	13	\N	\N	28	\N	21	12	\N	\N	100	13.98	14	0.94	\N	575	0	\N	\N	8873	0		\N	30270	\N	\N	\N	\N	16199	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
122	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:01:13	2026-05-03 14:01:14.968	23.5885399	58.5338316	42	125	78	15	0	\N	3	3702	10162	42203	\N	\N	\N	14.314	0	0	\N	1	1	\N	-32	-30	36	\N	\N	1	1.3	0.6	78	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1703	76	7	89	50	40	\N	38	\N	\N	\N	18	\N	\N	26	\N	9	0	\N	\N	100	13.94	13	1.99	\N	580	0	\N	\N	8873	0		\N	30030	\N	\N	\N	\N	16199	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
123	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:01:18	2026-05-03 14:01:19.966	23.5879983	58.5347183	43	123	76	16	0	\N	3	3702	10162	42203	\N	\N	\N	14.286	0	0	\N	1	1	\N	13	-32	13	\N	\N	1	1	0.6	76	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1633	73	5	88	50	40	\N	38	\N	\N	\N	18	\N	\N	22	\N	3	-4	\N	\N	100	13.96	12	1	\N	585	0	\N	\N	8873	0		\N	28340	\N	\N	\N	\N	16199	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
124	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:01:23	2026-05-03 14:01:24.993	23.587495	58.5355583	43	123	73	17	0	\N	3	3702	10162	42203	\N	\N	\N	14.318	0	0	\N	1	1	\N	46	11	14	\N	\N	1	0.9	0.6	73	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1596	71	5	88	49	40	\N	38	\N	\N	\N	17	\N	\N	21	\N	25	3	\N	\N	100	13.96	11	1	\N	590	0	\N	\N	8873	0		\N	29850	\N	\N	\N	\N	16199	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
125	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:01:29	2026-05-03 14:01:31.227	23.5868833	58.5365316	45	123	75	17	0	\N	3	3702	10162	42203	\N	\N	\N	14.292	0	0	\N	1	1	\N	-30	53	116	\N	\N	1	0.9	0.6	75	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1421	72	7	89	48	40	\N	38	\N	\N	\N	13	\N	\N	28	\N	11	0	\N	\N	100	13.96	14	1.11	\N	596	0	\N	\N	8873	0		\N	30080	\N	\N	\N	\N	16199	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
126	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:01:33	2026-05-03 14:01:35.007	23.5864966	58.53717	47	123	65	18	0	\N	3	2081	10162	42203	\N	\N	\N	14.292	0	0	\N	1	1	\N	29	52	143	\N	\N	1	0.9	0.5	65	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	2807	64	46	90	49	40	\N	38	\N	\N	\N	16	\N	\N	110	\N	6	-2	\N	\N	100	13.98	76	0.99	\N	600	0	\N	\N	8873	0		\N	34150	\N	\N	\N	\N	16199	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
127	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:01:37	2026-05-03 14:01:39.047	23.5861716	58.537775	49	113	63	18	0	\N	3	2081	10162	42203	\N	\N	\N	14.296	0	0	\N	1	1	\N	-58	-198	76	\N	\N	1	0.9	0.5	63	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1963	62	14	89	49	40	\N	38	\N	\N	\N	21	\N	\N	47	\N	33	-1	\N	\N	100	13.96	19	0.99	\N	604	0	\N	\N	8873	0		\N	34880	\N	\N	\N	\N	16200	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
128	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:01:41	2026-05-03 14:01:42.871	23.5860816	58.538475	53	86	61	20	0	\N	3	2081	10162	42203	\N	\N	\N	14.296	0	0	\N	1	1	\N	-84	-241	138	\N	\N	1	0.9	0.5	61	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1629	61	14	89	48	40	\N	38	\N	\N	\N	23	\N	\N	54	\N	30	-3	\N	\N	100	13.92	36	1	\N	608	0	\N	\N	8873	0		\N	34740	\N	\N	\N	\N	16200	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
129	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:01:39	2026-05-03 14:01:42.871	23.5861116	58.5381066	52	100	62	18	0	\N	3	2081	10162	42203	\N	\N	\N	14.286	0	0	\N	1	1	\N	-138	-136	29	\N	\N	1	0.9	0.5	62	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1728	61	47	89	49	40	\N	38	\N	\N	\N	25	\N	\N	119	\N	3	-3	\N	\N	100	13.9	98	1	\N	606	0	\N	\N	8873	0		\N	34950	\N	\N	\N	\N	16200	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
130	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:01:43	2026-05-03 14:01:44.848	23.5861533	58.5387566	53	70	61	18	0	\N	3	2081	10162	42203	\N	\N	\N	14.304	0	0	\N	1	1	\N	-168	-139	113	\N	\N	1	0.9	0.6	61	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1684	63	27	90	49	40	\N	38	\N	\N	\N	23	\N	\N	85	\N	12	2	\N	\N	100	13.92	58	1	\N	610	0	\N	\N	8873	0		\N	34940	\N	\N	\N	\N	16200	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
131	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:01:45	2026-05-03 14:01:49.745	23.5863283	58.5390966	53	59	64	19	0	\N	3	2081	10162	42203	\N	\N	\N	14.292	0	0	\N	1	1	\N	-291	-231	279	\N	\N	1	0.9	0.5	64	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1718	65	37	90	49	40	\N	38	\N	\N	\N	23	\N	\N	95	\N	9	-1	\N	\N	100	13.96	74	1	\N	612	0	\N	\N	8873	0		\N	34830	\N	\N	\N	\N	16200	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
132	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:01:53	2026-05-03 14:01:57.65	23.5873266	58.5401116	50	38	67	17	0	\N	3	2081	10162	42203	\N	\N	\N	14.329	0	0	\N	1	1	\N	45	45	135	\N	\N	1	1	0.6	67	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1467	66	5	90	50	40	\N	38	\N	\N	\N	14	\N	\N	26	\N	-4	-8	\N	\N	100	13.96	12	1	\N	620	0	\N	\N	8874	0		\N	22150	\N	\N	\N	\N	16200	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
133	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:01:47	2026-05-03 14:01:57.65	23.586535	58.5393933	50	43	64	18	0	\N	3	2081	10162	42203	\N	\N	\N	14.305	0	0	\N	1	1	\N	-25	-10	39	\N	\N	1	0.9	0.6	64	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1467	66	5	90	48	40	\N	38	\N	\N	\N	13	\N	\N	24	\N	7	0	\N	\N	100	13.92	11	0.98	\N	614	0	\N	\N	8874	0		\N	31380	\N	\N	\N	\N	16200	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
134	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:02:05	2026-05-03 14:02:07.31	23.5889499	58.541305	52	28	59	14	0	\N	3	2362	10162	42203	\N	\N	\N	14.275	0	0	\N	1	1	\N	29	27	58	\N	\N	1	1.1	0.7	59	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1216	57	9	89	51	40	\N	38	\N	\N	\N	16	\N	\N	30	\N	-9	0	\N	\N	100	13.94	14	1.99	\N	631	0	\N	\N	8874	0		\N	26680	\N	\N	\N	\N	16200	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
135	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:01:59	2026-05-03 14:02:07.31	23.5881266	58.5407283	48	32	65	15	0	\N	3	2362	10162	42203	\N	\N	\N	14.307	0	0	\N	1	1	\N	8	-35	57	\N	\N	1	1	0.7	65	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1450	65	43	89	51	40	\N	38	\N	\N	\N	13	\N	\N	98	\N	-16	0	\N	\N	100	13.96	54	1	\N	626	0	\N	\N	8874	0		\N	34470	\N	\N	\N	\N	16200	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
136	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:02:12	2026-05-03 14:02:13.709	23.5897766	58.5417466	53	24	46	14	0	\N	5	2362	10162	42203	\N	\N	\N	14.305	0	0	\N	1	1	\N	17	3	47	\N	\N	1	1.2	0.7	46	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1228	46	9	88	52	40	\N	38	\N	\N	\N	13	\N	\N	31	\N	-1	-1	\N	\N	100	13.92	15	0.95	\N	638	0	\N	\N	8874	0		\N	19680	\N	\N	\N	\N	16200	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
137	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:02:21	2026-05-03 14:02:22.729	23.5907066	58.5421083	56	20	45	16	0	\N	5	2362	10162	42203	\N	\N	\N	14.29	0	0	\N	1	1	\N	-11	36	33	\N	\N	1	1.2	0.7	45	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1417	44	34	88	51	40	\N	38	\N	\N	\N	21	\N	\N	91	\N	6	5	\N	\N	100	13.92	66	1	\N	647	0	\N	\N	8874	0		\N	35340	\N	\N	\N	\N	16200	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
138	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:02:28	2026-05-03 14:02:29.652	23.5915499	58.5424049	56	15	55	15	0	\N	5	2362	10162	42203	\N	\N	\N	14.276	0	0	\N	1	1	\N	-60	39	75	\N	\N	1	1.2	0.7	55	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1469	55	51	89	49	40	\N	38	\N	\N	\N	23	\N	\N	122	\N	0	0	\N	\N	100	13.92	97	1	\N	654	0	\N	\N	8874	0		\N	34890	\N	\N	\N	\N	16200	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
139	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:02:36	2026-05-03 14:02:37.593	23.592685	58.5427583	58	12	57	13	0	\N	5	2362	10162	42203	\N	\N	\N	14.303	0	0	\N	1	1	\N	50	62	-14	\N	\N	1	1.1	0.7	57	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1526	57	43	91	48	40	\N	38	\N	\N	\N	21	\N	\N	103	\N	-8	0	\N	\N	100	13.92	79	1	\N	662	0	\N	\N	8874	0		\N	34690	\N	\N	\N	\N	16200	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
140	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:02:42	2026-05-03 14:02:43.607	23.5935483	58.542895	55	1	58	18	0	\N	5	2362	10162	42203	\N	\N	\N	14.264	0	0	\N	1	1	\N	-174	-39	72	\N	\N	1	0.9	0.5	58	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	3183	58	99	92	49	40	\N	38	\N	\N	\N	32	\N	\N	219	\N	-1	-3	\N	\N	100	13.86	198	1	\N	668	0	\N	\N	8874	0		\N	34310	\N	\N	\N	\N	16201	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
141	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:02:43	2026-05-03 14:02:44.747	23.593705	58.54286	55	351	63	18	0	\N	5	2362	10162	42203	\N	\N	\N	14.299	0	0	\N	1	1	\N	-64	-39	14	\N	\N	1	0.9	0.5	63	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	3501	64	64	92	48	40	\N	38	\N	\N	\N	30	\N	\N	143	\N	3	0	\N	\N	100	13.92	121	1	\N	669	0	\N	\N	8874	0		\N	34500	\N	\N	\N	\N	16201	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
142	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:02:45	2026-05-03 14:02:47.348	23.594055	58.5427216	55	337	72	18	0	\N	5	2362	10162	42203	\N	\N	\N	14.239	0	0	\N	1	1	\N	-292	-205	212	\N	\N	1	0.9	0.6	72	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	2930	72	68	91	47	40	\N	38	\N	\N	\N	31	\N	\N	155	\N	2	-1	\N	\N	100	13.78	130	1	\N	671	0	\N	\N	8874	0		\N	35040	\N	\N	\N	\N	16201	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
143	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:02:47	2026-05-03 14:02:48.43	23.59438	58.542485	51	323	78	18	0	\N	5	2362	10162	42203	\N	\N	\N	14.29	0	0	\N	1	1	\N	8	-94	82	\N	\N	1	0.9	0.6	78	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	2374	78	6	91	46	40	\N	38	\N	\N	\N	14	\N	\N	32	\N	37	-6	\N	\N	100	13.94	12	0.99	\N	673	0	\N	\N	8874	0		\N	33310	\N	\N	\N	\N	16201	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
144	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:03:06	2026-05-03 14:03:11.73	23.5966916	58.5402433	35	316	42	17	0	\N	5	91	10162	42203	\N	\N	\N	14.277	0	0	\N	1	1	\N	7	19	79	\N	\N	1	0.9	0.6	42	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1037	41	10	89	51	40	\N	38	\N	\N	\N	13	\N	\N	31	\N	-2	-4	\N	\N	100	13.96	16	0.94	\N	692	0	\N	\N	8875	0		\N	17710	\N	\N	\N	\N	16201	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
145	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:03:01	2026-05-03 14:03:11.73	23.5962533	58.540675	40	317	53	16	0	\N	5	2362	10162	42203	\N	\N	\N	14.292	0	0	\N	1	1	\N	-439	99	308	\N	\N	1	0.9	0.6	53	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1285	51	9	90	51	40	\N	38	\N	\N	\N	13	\N	\N	31	\N	-3	0	\N	\N	100	13.92	14	0.95	\N	687	0	\N	\N	8875	0		\N	20610	\N	\N	\N	\N	16201	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
146	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:02:58	2026-05-03 14:03:11.73	23.5959216	58.5409733	44	317	66	18	0	\N	5	2362	10162	42203	\N	\N	\N	14.29	0	0	\N	1	1	\N	74	30	98	\N	\N	1	0.9	0.6	66	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1355	63	8	91	50	40	\N	38	\N	\N	\N	14	\N	\N	31	\N	-8	0	\N	\N	100	13.94	15	1.99	\N	684	0	\N	\N	8875	0		\N	24330	\N	\N	\N	\N	16201	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
147	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:02:53	2026-05-03 14:03:11.73	23.5952433	58.5416533	49	318	77	15	0	\N	5	2362	10162	42203	\N	\N	\N	14.313	0	0	\N	1	1	\N	28	-66	48	\N	\N	1	1	0.7	77	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1357	75	7	92	49	40	\N	38	\N	\N	\N	13	\N	\N	26	\N	-4	0	\N	\N	99	13.94	12	0.95	\N	679	0	\N	\N	8875	0		\N	23420	\N	\N	\N	\N	16201	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
148	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:03:11	2026-05-03 14:03:12.604	23.5970233	58.5399383	34	317	32	14	0	\N	5	91	10162	42203	\N	\N	\N	14.29	0	0	\N	1	1	\N	49	-94	173	\N	\N	1	1	0.6	32	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1120	30	10	89	52	40	\N	38	\N	\N	\N	13	\N	\N	31	\N	-5	-3	\N	\N	100	13.94	16	1	\N	697	0	\N	\N	8875	0		\N	17100	\N	\N	\N	\N	16201	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
149	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:03:14	2026-05-03 14:03:15.707	23.5971583	58.5397766	33	316	21	16	0	\N	4	91	10162	42203	\N	\N	\N	14.289	0	0	\N	1	1	\N	101	13	19	\N	\N	1	1.1	0.6	21	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1360	17	12	89	52	40	\N	38	\N	\N	\N	13	\N	\N	48	\N	10	3	\N	\N	100	13.92	27	1	\N	700	0	\N	\N	8875	0		\N	34610	\N	\N	\N	\N	16201	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
150	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:03:16	2026-05-03 14:03:18.305	23.5972066	58.5397333	33	327	11	16	0	\N	4	91	10162	42203	\N	\N	\N	14.304	0	0	\N	1	1	\N	121	18	17	\N	\N	1	1.4	0.7	11	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1050	9	18	89	52	40	\N	38	\N	\N	\N	16	\N	\N	48	\N	9	7	\N	\N	100	13.94	28	1	\N	702	0	\N	\N	8875	0		\N	25970	\N	\N	\N	\N	16201	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
151	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:03:18	2026-05-03 14:03:19.269	23.5972283	58.539725	34	324	0	16	0	\N	4	91	10162	42203	\N	\N	\N	13.888	0	0	\N	1	1	\N	36	-24	12	\N	\N	1	1.4	0.7	0	1	0	\N	\N	6.602	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	908	3	25	89	52	40	\N	38	\N	\N	\N	13	\N	\N	63	\N	17	0	\N	\N	100	13.52	41	1	\N	704	0	\N	\N	8875	0		\N	26530	\N	\N	\N	\N	16201	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
152	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:03:28	2026-05-03 14:03:29.729	23.5972349	58.539725	33	324	0	17	0	\N	4	91	10162	42203	\N	\N	\N	14.231	0	0	\N	1	1	\N	0	-10	6	\N	\N	1	0.9	0.6	0	1	0	\N	\N	6.604	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1031	0	22	89	52	40	\N	38	\N	\N	\N	13	\N	\N	56	\N	18	0	\N	\N	100	13.9	34	1	\N	714	0	\N	\N	8875	0		\N	30600	\N	\N	\N	\N	16201	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
153	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:03:38	2026-05-03 14:03:39.45	23.5972983	58.5396866	32	323	9	17	0	\N	4	91	10162	42203	\N	\N	\N	14.302	0	0	\N	1	1	\N	-243	-54	22	\N	\N	1	0.9	0.6	9	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	3304	24	49	90	51	40	\N	38	\N	\N	\N	29	\N	\N	120	\N	8	0	\N	\N	100	13.84	105	1	\N	724	0	\N	\N	8875	0		\N	34240	\N	\N	\N	\N	16201	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
154	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:03:39	2026-05-03 14:03:40.265	23.5973333	58.539645	33	313	16	17	0	\N	4	91	10162	42203	\N	\N	\N	14.276	0	0	\N	1	1	\N	-224	-14	51	\N	\N	1	0.9	0.6	16	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	2506	31	63	90	50	40	\N	38	\N	\N	\N	28	\N	\N	167	\N	1	-1	\N	\N	100	13.84	124	1	\N	725	0	\N	\N	8875	0		\N	35130	\N	\N	\N	\N	16201	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
155	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:03:41.01	2026-05-03 14:03:43.008	23.5974716	58.5395083	34	316	36	17	0	\N	4	91	10162	42203	\N	\N	\N	14.269	0	0	\N	1	1	\N	-2	41	63	\N	\N	1	1.1	0.6	36	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	2307	42	46	89	49	40	\N	38	\N	\N	\N	21	\N	\N	100	\N	-16	-1	\N	\N	100	13.92	37	1	\N	727	0	\N	\N	8875	0		\N	35380	\N	\N	\N	\N	16201	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	253	56876787	{"io_raw_253": 1, "io_raw_254": 33}
156	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:03:41	2026-05-03 14:03:43.008	23.5974716	58.5395083	34	316	36	17	0	\N	4	91	10162	42203	\N	\N	\N	14.255	0	0	\N	1	1	\N	32	19	34	\N	\N	1	1.1	0.6	36	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	2307	42	46	89	49	40	\N	38	\N	\N	\N	21	\N	\N	100	\N	-16	-1	\N	\N	100	13.92	37	1	\N	727	0	\N	\N	8875	0		\N	35380	\N	\N	\N	\N	16201	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
157	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:03:50	2026-05-03 14:03:51.365	23.598205	58.5388516	46	320	37	18	0	\N	5	91	10162	42203	\N	\N	\N	14.297	0	0	\N	1	1	\N	-83	-20	35	\N	\N	1	0.9	0.6	37	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1511	36	12	91	50	40	\N	38	\N	\N	\N	23	\N	\N	74	\N	15	2	\N	\N	100	13.92	62	1	\N	736	0	\N	\N	8875	0		\N	35190	\N	\N	\N	\N	16201	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
158	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:04:00	2026-05-03 14:04:01.507	23.5989183	58.5382933	48	323	33	16	0	\N	5	93	10162	42203	\N	\N	\N	14.286	0	0	\N	1	1	\N	-66	22	25	\N	\N	1	0.9	0.6	33	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1389	34	36	91	51	40	\N	38	\N	\N	\N	22	\N	\N	93	\N	6	3	\N	\N	100	13.96	71	1	\N	746	0	\N	\N	8875	0		\N	35450	\N	\N	\N	\N	16201	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
159	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:04:06	2026-05-03 14:04:07.349	23.5994866	58.5379283	55	324	43	13	0	\N	5	93	10162	42203	\N	\N	\N	14.308	0	0	\N	1	1	\N	-27	4	7	\N	\N	1	1.1	0.8	41	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1455	36	27	90	51	41	\N	37	\N	\N	\N	21	\N	\N	84	\N	12	0	\N	\N	100	13.92	54	1	\N	752	0	\N	\N	8875	0		\N	34770	\N	\N	\N	\N	16201	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
160	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:04:07	2026-05-03 14:04:09.986	23.5996383	58.53781	57	334	37	13	0	\N	5	93	10162	42203	\N	\N	\N	14.275	0	0	\N	1	1	\N	-5	56	16	\N	\N	1	1.1	0.8	37	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1618	37	21	90	51	41	\N	37	\N	\N	\N	22	\N	\N	77	\N	18	0	\N	\N	100	13.94	54	1	\N	754	0	\N	\N	8875	0		\N	34630	\N	\N	\N	\N	16201	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
161	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:04:17	2026-05-03 14:04:19.347	23.600485	58.537405	55	344	41	13	0	\N	5	93	10162	42203	\N	\N	\N	14.267	0	0	\N	1	1	\N	-203	55	173	\N	\N	1	1.1	0.8	41	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1225	38	8	90	50	40	\N	37	\N	\N	\N	13	\N	\N	28	\N	-1	1	\N	\N	100	13.96	14	1	\N	764	0	\N	\N	8875	0		\N	22110	\N	\N	\N	\N	16201	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
162	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:04:23	2026-05-03 14:04:25.526	23.6010316	58.53733	46	356	33	18	0	\N	5	93	10162	42203	\N	\N	\N	14.263	0	0	\N	1	1	\N	36	112	-26	\N	\N	1	0.9	0.6	33	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1338	33	14	90	51	40	\N	37	\N	\N	\N	13	\N	\N	47	\N	12	3	\N	\N	100	13.96	25	1	\N	770	0	\N	\N	8875	0		\N	31350	\N	\N	\N	\N	16202	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
163	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:04:27	2026-05-03 14:04:29.784	23.6013399	58.5374533	45	26	32	18	0	\N	5	93	10162	42203	\N	\N	\N	14.29	0	0	\N	1	1	\N	43	195	14	\N	\N	1	1.1	0.6	32	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1193	29	8	90	52	40	\N	38	\N	\N	\N	13	\N	\N	27	\N	-4	-8	\N	\N	100	13.94	12	1	\N	774	0	\N	\N	8875	0		\N	18840	\N	\N	\N	\N	16202	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
164	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:04:25	2026-05-03 14:04:29.784	23.6011916	58.5373783	45	15	33	19	0	\N	5	93	10162	42203	\N	\N	\N	14.284	0	0	\N	1	1	\N	79	165	5	\N	\N	1	0.9	0.5	33	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1251	31	7	90	51	40	\N	38	\N	\N	\N	13	\N	\N	26	\N	0	-1	\N	\N	100	13.94	12	1	\N	772	0	\N	\N	8875	0		\N	24380	\N	\N	\N	\N	16202	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
165	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:04:31	2026-05-03 14:04:33.306	23.60154	58.5377133	46	61	30	17	0	\N	5	73	10162	42203	\N	\N	\N	14.29	0	0	\N	1	1	\N	40	191	34	\N	\N	1	1	0.6	30	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1220	30	14	90	52	40	\N	38	\N	\N	\N	20	\N	\N	41	\N	31	3	\N	\N	100	13.96	21	1	\N	778	0	\N	\N	8875	0		\N	26570	\N	\N	\N	\N	16202	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
166	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:04:29	2026-05-03 14:04:33.306	23.601465	58.5375666	46	42	31	17	0	\N	5	73	10162	42203	\N	\N	\N	14.292	0	0	\N	1	1	\N	31	210	22	\N	\N	1	1	0.6	31	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1186	29	13	90	52	40	\N	38	\N	\N	\N	18	\N	\N	37	\N	16	-6	\N	\N	100	13.92	21	1	\N	776	0	\N	\N	8875	0		\N	24980	\N	\N	\N	\N	16202	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
167	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:04:33	2026-05-03 14:04:35.922	23.6015716	58.5378883	47	82	31	17	0	\N	5	73	10162	42203	\N	\N	\N	14.271	0	0	\N	1	1	\N	89	37	27	\N	\N	1	1	0.6	31	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1271	31	12	90	52	40	\N	38	\N	\N	\N	21	\N	\N	40	\N	31	5	\N	\N	100	13.94	21	1	\N	780	0	\N	\N	8875	0		\N	27920	\N	\N	\N	\N	16202	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
168	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:04:34	2026-05-03 14:04:36.822	23.6015633	58.5379766	47	95	32	17	0	\N	5	73	10162	42203	\N	\N	\N	14.284	0	0	\N	1	1	\N	-34	-53	52	\N	\N	1	1	0.6	32	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1370	33	22	89	53	40	\N	38	\N	\N	\N	21	\N	\N	74	\N	21	5	\N	\N	100	13.98	45	1	\N	781	0	\N	\N	8875	0		\N	35810	\N	\N	\N	\N	16202	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
169	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:04:44	2026-05-03 14:04:47.244	23.6014599	58.5388183	51	103	26	17	0	\N	5	73	10162	42203	\N	\N	\N	14.269	0	0	\N	1	1	\N	158	32	66	\N	\N	1	0.9	0.6	26	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1221	14	12	89	53	39	\N	38	\N	\N	\N	13	\N	\N	43	\N	14	0	\N	\N	100	13.9	25	0.99	\N	791	0	\N	\N	8876	0		\N	30900	\N	\N	\N	\N	16202	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
243	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:11:29	2026-05-03 14:11:30.958	23.5946633	58.54279	41	123	0	14	0	\N	5	2363	10162	42203	\N	\N	\N	12.882	0	0	\N	0	1	\N	49	7	-8	\N	\N	1	1	0.7	0	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
170	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:04:47	2026-05-03 14:04:49.861	23.6014466	58.5389166	51	105	11	16	0	\N	5	73	10162	42203	\N	\N	\N	14.266	0	0	\N	1	1	\N	-14	127	50	\N	\N	1	1.3	0.6	11	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1230	9	30	89	53	39	\N	38	\N	\N	\N	21	\N	\N	78	\N	15	-7	\N	\N	100	13.9	57	1	\N	794	0	\N	\N	8876	0		\N	32250	\N	\N	\N	\N	16202	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
171	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:04:49	2026-05-03 14:04:50.843	23.6014233	58.5389683	51	125	10	15	0	\N	5	73	10162	42203	\N	\N	\N	14.273	0	0	\N	1	1	\N	-51	46	27	\N	\N	1	1	0.6	10	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1607	15	25	89	52	39	\N	38	\N	\N	\N	21	\N	\N	82	\N	14	-2	\N	\N	100	13.96	49	1	\N	796	0	\N	\N	8876	0		\N	34910	\N	\N	\N	\N	16202	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
172	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:04:52	2026-05-03 14:04:54.343	23.60135	58.5390133	51	152	11	16	0	\N	5	73	10162	42203	\N	\N	\N	14.305	0	0	\N	1	1	\N	-1	-17	41	\N	\N	1	0.9	0.6	11	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1952	25	23	89	51	39	\N	38	\N	\N	\N	15	\N	\N	76	\N	6	-1	\N	\N	100	13.96	43	1	\N	799	0	\N	\N	8876	0		\N	34900	\N	\N	\N	\N	16202	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
173	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:04:53	2026-05-03 14:04:55.225	23.6012866	58.53903	52	165	19	17	0	\N	5	73	10162	42203	\N	\N	\N	14.304	0	0	\N	1	1	\N	50	-18	54	\N	\N	1	1.2	0.6	19	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1274	24	5	89	50	39	\N	38	\N	\N	\N	17	\N	\N	24	\N	33	-1	\N	\N	100	13.98	15	1	\N	800	0	\N	\N	8876	0		\N	31560	\N	\N	\N	\N	16202	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
174	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:05:03	2026-05-03 14:05:05.123	23.6006633	58.5391833	49	156	26	15	0	\N	5	73	10162	42203	\N	\N	\N	14.295	0	0	\N	1	1	\N	16	-5	20	\N	\N	1	1	0.6	26	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1420	26	15	89	52	39	\N	38	\N	\N	\N	21	\N	\N	53	\N	29	0	\N	\N	100	13.94	29	1	\N	809	0	\N	\N	8876	0		\N	33310	\N	\N	\N	\N	16202	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
175	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:05:08	2026-05-03 14:05:10.2	23.6003466	58.539275	48	168	28	14	0	\N	5	73	10162	42203	\N	\N	\N	14.293	0	0	\N	1	1	\N	-2	-33	14	\N	\N	1	1.7	0.8	28	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1477	27	12	89	52	39	\N	38	\N	\N	\N	20	\N	\N	48	\N	30	1	\N	\N	100	13.92	27	1	\N	814	0	\N	\N	8876	0		\N	34450	\N	\N	\N	\N	16202	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
176	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:05:13	2026-05-03 14:05:15.225	23.6000249	58.5394033	48	153	26	14	0	\N	3	73	10162	42203	\N	\N	\N	14.296	0	0	\N	1	1	\N	-21	1	38	\N	\N	1	1.7	0.8	26	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1478	26	10	89	52	39	\N	37	\N	\N	\N	20	\N	\N	42	\N	31	2	\N	\N	100	13.94	22	1	\N	819	0	\N	\N	8876	0		\N	34010	\N	\N	\N	\N	16202	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
177	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:05:23	2026-05-03 14:05:25.167	23.5994116	58.5396383	46	154	23	14	0	\N	3	72	10162	42203	\N	\N	\N	14.305	0	0	\N	1	1	\N	33	-23	24	\N	\N	1	1.4	0.7	23	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1385	25	10	88	52	39	\N	37	\N	\N	\N	19	\N	\N	41	\N	32	0	\N	\N	100	13.96	21	1	\N	829	0	\N	\N	8876	0		\N	31200	\N	\N	\N	\N	16202	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
178	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:05:32	2026-05-03 14:05:34.386	23.5989483	58.5399633	43	144	19	18	0	\N	3	72	10162	42203	\N	\N	\N	14.288	0	0	\N	1	1	\N	98	-1	19	\N	\N	1	1.1	0.6	19	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1249	16	11	88	53	39	\N	37	\N	\N	\N	13	\N	\N	40	\N	6	7	\N	\N	100	13.92	21	1	\N	838	0	\N	\N	8876	0		\N	29000	\N	\N	\N	\N	16202	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
179	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:05:36	2026-05-03 14:05:37.923	23.5988616	58.5400783	40	150	9	19	0	\N	3	13713	10162	42203	\N	\N	\N	14.272	0	0	\N	1	1	\N	39	-16	0	\N	\N	1	1.1	0.5	9	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	946	12	25	88	53	39	\N	37	\N	\N	\N	13	\N	\N	61	\N	3	-3	\N	\N	100	13.92	36	1	\N	842	0	\N	\N	8876	0		\N	25550	\N	\N	\N	\N	16202	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
180	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:05:46	2026-05-03 14:05:48.482	23.5985783	58.5402916	42	146	16	19	0	\N	4	13713	10162	42203	\N	\N	\N	14.304	0	0	\N	1	1	\N	21	-4	36	\N	\N	1	1.1	0.6	16	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1355	18	13	89	52	39	\N	37	\N	\N	\N	13	\N	\N	39	\N	15	8	\N	\N	100	13.98	19	1	\N	852	0	\N	\N	8876	0		\N	32200	\N	\N	\N	\N	16202	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
181	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:05:56	2026-05-03 14:05:57.963	23.5982366	58.5405116	46	149	18	19	0	\N	4	13713	10162	42203	\N	\N	\N	14.291	0	0	\N	1	1	\N	-34	-3	27	\N	\N	1	0.9	0.5	18	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1471	18	14	88	53	39	\N	37	\N	\N	\N	21	\N	\N	54	\N	29	7	\N	\N	100	13.94	31	1	\N	862	0	\N	\N	8876	0		\N	34380	\N	\N	\N	\N	16202	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
182	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:06:01	2026-05-03 14:06:03.086	23.5980049	58.5406416	45	136	19	16	0	\N	4	13713	10162	42203	\N	\N	\N	14.287	0	0	\N	1	1	\N	-16	-21	54	\N	\N	1	1.4	0.8	19	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1800	23	10	88	52	39	\N	37	\N	\N	\N	21	\N	\N	44	\N	33	-7	\N	\N	100	13.94	24	1	\N	867	0	\N	\N	8876	0		\N	34940	\N	\N	\N	\N	16202	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
183	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:06:11	2026-05-03 14:06:13.045	23.597525	58.54106	42	144	23	16	0	\N	4	13713	10162	42203	\N	\N	\N	14.286	0	0	\N	1	1	\N	-52	-23	41	\N	\N	1	1.4	0.8	23	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1735	22	12	88	53	39	\N	37	\N	\N	\N	21	\N	\N	48	\N	31	1	\N	\N	100	13.9	27	1	\N	877	0	\N	\N	8876	0		\N	34970	\N	\N	\N	\N	16202	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
184	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:06:14	2026-05-03 14:06:16.201	23.5973983	58.54118	40	133	23	16	0	\N	5	13713	10162	42203	\N	\N	\N	14.257	0	0	\N	1	1	\N	44	-19	19	\N	\N	1	1.2	0.7	23	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1627	20	5	87	53	39	\N	37	\N	\N	\N	18	\N	\N	23	\N	21	-1	\N	\N	100	13.96	12	1	\N	880	0	\N	\N	8876	0		\N	26340	\N	\N	\N	\N	16202	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
185	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:06:16	2026-05-03 14:06:18.885	23.5973183	58.5412716	39	122	24	15	0	\N	5	13713	10162	42203	\N	\N	\N	14.298	0	0	\N	1	1	\N	-58	-11	64	\N	\N	1	1.1	0.8	24	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1607	20	14	87	53	39	\N	37	\N	\N	\N	21	\N	\N	54	\N	29	6	\N	\N	100	13.94	30	1	\N	882	0	\N	\N	8876	0		\N	35120	\N	\N	\N	\N	16202	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
186	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:06:19	2026-05-03 14:06:22.648	23.597185	58.5413733	37	132	23	15	0	\N	5	13713	10162	42203	\N	\N	\N	14.293	0	0	\N	1	1	\N	-57	-19	25	\N	\N	1	1.1	0.8	23	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1857	24	18	87	53	39	\N	37	\N	\N	\N	21	\N	\N	74	\N	19	1	\N	\N	100	13.92	50	1	\N	886	0	\N	\N	8876	0		\N	34850	\N	\N	\N	\N	16202	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
187	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:06:29	2026-05-03 14:06:30.942	23.5967366	58.5418933	41	135	27	17	0	\N	5	13712	10162	42203	\N	\N	\N	14.282	0	0	\N	1	1	\N	-76	19	53	\N	\N	1	1.2	0.6	27	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1477	27	14	88	53	39	\N	37	\N	\N	\N	21	\N	\N	53	\N	30	4	\N	\N	100	13.92	30	1	\N	896	0	\N	\N	8876	0		\N	34580	\N	\N	\N	\N	16202	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
188	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:06:39	2026-05-03 14:06:40.949	23.5963433	58.5423916	45	130	25	15	0	\N	5	13712	10162	42203	\N	\N	\N	14.29	0	0	\N	1	1	\N	72	17	52	\N	\N	1	1.4	0.7	25	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1217	22	7	88	53	39	\N	37	\N	\N	\N	13	\N	\N	27	\N	2	-5	\N	\N	100	13.94	12	1	\N	906	0	\N	\N	8876	0		\N	22940	\N	\N	\N	\N	16202	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
189	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:06:44	2026-05-03 14:06:45.942	23.5961816	58.5427183	45	120	19	16	0	\N	5	13712	10162	42203	\N	\N	\N	14.277	0	0	\N	1	1	\N	56	24	49	\N	\N	1	1	0.6	19	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1299	16	12	88	53	39	\N	37	\N	\N	\N	13	\N	\N	41	\N	6	4	\N	\N	100	13.88	22	1	\N	911	0	\N	\N	8876	0		\N	30040	\N	\N	\N	\N	16202	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
190	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:06:47	2026-05-03 14:06:49.183	23.5961033	58.5428516	47	133	13	17	0	\N	5	13712	10162	42203	\N	\N	\N	14.243	0	0	\N	1	1	\N	54	-15	3	\N	\N	1	1	0.6	13	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	947	9	23	88	53	39	\N	37	\N	\N	\N	13	\N	\N	58	\N	9	-3	\N	\N	100	13.88	36	1	\N	914	0	\N	\N	8876	0		\N	23210	\N	\N	\N	\N	16202	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
191	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:06:59	2026-05-03 14:07:01.5	23.5958633	58.5430183	50	151	5	18	0	\N	5	13712	10162	42203	\N	\N	\N	14.283	0	0	\N	1	1	\N	-9	-16	93	\N	\N	1	0.9	0.6	5	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	935	5	28	89	53	39	\N	37	\N	\N	\N	13	\N	\N	66	\N	2	-5	\N	\N	100	13.98	40	1	\N	926	0	\N	\N	8876	0		\N	29310	\N	\N	\N	\N	16202	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
192	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:06:49	2026-05-03 14:07:01.5	23.5960666	58.5428966	48	143	7	17	0	\N	5	13712	10162	42203	\N	\N	\N	14.254	0	0	\N	1	1	\N	2	2	56	\N	\N	1	1.2	0.6	7	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	986	6	27	88	53	39	\N	37	\N	\N	\N	13	\N	\N	63	\N	0	-5	\N	\N	100	13.98	38	1	\N	916	0	\N	\N	8876	0		\N	31180	\N	\N	\N	\N	16202	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
193	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:07:03	2026-05-03 14:07:04.945	23.5958066	58.5430449	49	133	6	18	0	\N	5	13712	10162	42203	\N	\N	\N	14.301	0	0	\N	1	1	\N	-93	6	27	\N	\N	1	0.9	0.6	6	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1377	9	25	89	52	39	\N	37	\N	\N	\N	19	\N	\N	78	\N	18	0	\N	\N	100	13.98	46	1	\N	930	0	\N	\N	8876	0		\N	35100	\N	\N	\N	\N	16202	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
194	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:07:08	2026-05-03 14:07:09.78	23.59572	58.5431733	51	142	17	18	0	\N	5	2133	10162	42203	\N	\N	\N	14.304	0	0	\N	1	1	\N	-27	4	11	\N	\N	1	1.2	0.6	17	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1350	17	21	89	52	39	\N	37	\N	\N	\N	20	\N	\N	66	\N	24	0	\N	\N	100	13.94	38	1	\N	935	0	\N	\N	8876	0		\N	33940	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
195	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:07:18	2026-05-03 14:07:19.848	23.5954383	58.5434283	48	145	11	17	0	\N	5	2133	10162	42203	\N	\N	\N	14.257	0	0	\N	1	1	\N	38	35	26	\N	\N	1	1.2	0.6	11	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	932	7	27	89	53	39	\N	37	\N	\N	\N	13	\N	\N	65	\N	-1	0	\N	\N	100	13.92	38	1	\N	945	0	\N	\N	8876	0		\N	27130	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
196	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:07:22	2026-05-03 14:07:24.406	23.595365	58.5434683	44	165	6	17	0	\N	5	2133	10162	42203	\N	\N	\N	13.536	0	0	\N	1	1	\N	-2	60	12	\N	\N	1	0.9	0.6	6	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	973	5	35	89	53	39	\N	37	\N	\N	\N	13	\N	\N	79	\N	3	-5	\N	\N	100	13.6	49	1	\N	949	0	\N	\N	8876	0		\N	34280	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
197	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:07:30	2026-05-03 14:07:31.765	23.59528	58.5433833	39	234	7	16	0	\N	5	2133	10162	42203	\N	\N	\N	14.267	0	0	\N	1	1	\N	-92	-1	31	\N	\N	1	0.9	0.6	7	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1089	9	45	90	52	39	\N	37	\N	\N	\N	18	\N	\N	93	\N	4	-2	\N	\N	100	13.92	63	1	\N	957	0	\N	\N	8876	0		\N	34880	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
198	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:07:31	2026-05-03 14:07:32.624	23.5952633	58.5433683	38	218	7	16	0	\N	5	2133	10162	42203	\N	\N	\N	14.25	0	0	\N	1	1	\N	-3	-21	6	\N	\N	1	0.9	0.6	7	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1233	9	32	90	52	39	\N	37	\N	\N	\N	17	\N	\N	59	\N	-8	-3	\N	\N	100	13.92	31	1	\N	958	0	\N	\N	8876	0		\N	34050	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
199	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:07:33	2026-05-03 14:07:35.245	23.5952366	58.543315	38	231	9	15	0	\N	5	2133	10162	42203	\N	\N	\N	14.251	0	0	\N	1	1	\N	-38	0	16	\N	\N	1	1.1	0.6	9	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1121	8	27	90	52	39	\N	37	\N	\N	\N	19	\N	\N	72	\N	21	-1	\N	\N	100	13.94	42	1	\N	960	0	\N	\N	8876	0		\N	34240	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
200	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:07:34	2026-05-03 14:07:36.063	23.5952233	58.5432933	38	247	8	17	0	\N	5	2133	10162	42203	\N	\N	\N	14.291	0	0	\N	1	1	\N	-62	-20	2	\N	\N	1	1.2	0.6	8	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1333	9	27	90	52	39	\N	37	\N	\N	\N	19	\N	\N	78	\N	18	-3	\N	\N	100	13.92	47	1	\N	961	0	\N	\N	8876	0		\N	35100	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
201	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:07:35	2026-05-03 14:07:36.962	23.5952216	58.5432716	37	277	6	17	0	\N	5	2133	10162	42203	\N	\N	\N	14.283	0	0	\N	1	1	\N	-82	-29	-11	\N	\N	1	1.2	0.6	6	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1115	11	35	90	52	39	\N	37	\N	\N	\N	18	\N	\N	84	\N	14	0	\N	\N	100	13.96	52	1	\N	962	0	\N	\N	8876	0		\N	35070	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
202	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:07:36	2026-05-03 14:07:37.828	23.5952266	58.5432483	37	297	7	16	0	\N	5	2133	10162	42203	\N	\N	\N	14.27	0	0	\N	1	1	\N	-13	-29	31	\N	\N	1	1	0.6	7	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1309	11	30	90	52	39	\N	37	\N	\N	\N	16	\N	\N	60	\N	-2	-2	\N	\N	100	13.96	32	1	\N	963	0	\N	\N	8876	0		\N	34380	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
203	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:07:38	2026-05-03 14:07:40.123	23.59522	58.5431916	36	277	9	16	0	\N	5	2133	10162	42203	\N	\N	\N	14.272	0	0	\N	1	1	\N	-1	-36	30	\N	\N	1	1.1	0.6	9	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1035	11	25	90	52	39	\N	37	\N	\N	\N	18	\N	\N	65	\N	22	0	\N	\N	100	13.96	38	1	\N	965	0	\N	\N	8876	0		\N	30650	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
204	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:07:41	2026-05-03 14:07:43.022	23.5951833	58.5431133	36	225	7	12	0	\N	5	2132	10162	42203	\N	\N	\N	14.272	0	0	\N	1	1	\N	-19	-92	13	\N	\N	1	1.2	0.8	7	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1111	10	26	90	52	39	\N	37	\N	\N	\N	14	\N	\N	55	\N	0	-1	\N	\N	100	13.94	32	1	\N	967	0	\N	\N	8876	0		\N	31770	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
205	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:07:40	2026-05-03 14:07:43.022	23.5951999	58.54313	36	253	8	15	0	\N	5	2132	10162	42203	\N	\N	\N	14.312	0	0	\N	1	1	\N	-20	-65	16	\N	\N	1	1.3	0.6	8	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1081	11	24	90	52	39	\N	37	\N	\N	\N	18	\N	\N	63	\N	22	-1	\N	\N	100	13.96	36	1	\N	966	0	\N	\N	8876	0		\N	31010	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
206	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:07:42	2026-05-03 14:07:43.92	23.5951716	58.5431	35	206	6	14	0	\N	5	2132	10162	42203	\N	\N	\N	14.257	0	0	\N	1	1	\N	22	-59	17	\N	\N	1	1.3	0.7	6	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1020	9	28	90	52	39	\N	37	\N	\N	\N	18	\N	\N	64	\N	-1	0	\N	\N	100	13.96	39	1	\N	969	0	\N	\N	8876	0		\N	32190	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
207	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:07:52	2026-05-03 14:07:53.965	23.5948633	58.5432416	34	164	16	17	0	\N	4	2132	10162	42203	\N	\N	\N	14.276	0	0	\N	1	1	\N	-63	14	1	\N	\N	1	1.2	0.6	16	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1130	10	45	90	52	39	\N	37	\N	\N	\N	19	\N	\N	94	\N	3	-1	\N	\N	100	13.92	67	1	\N	978	0	\N	\N	8876	0		\N	34810	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
208	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:07:44	2026-05-03 14:07:53.965	23.59513	58.54311	36	150	9	13	0	\N	4	2132	10162	42203	\N	\N	\N	14.274	0	0	\N	1	1	\N	-4	29	25	\N	\N	1	1.4	0.8	9	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1316	10	18	90	52	39	\N	37	\N	\N	\N	16	\N	\N	55	\N	19	-3	\N	\N	100	13.96	30	1	\N	971	0	\N	\N	8876	0		\N	32510	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
209	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:07:57	2026-05-03 14:07:58.663	23.5947183	58.5431883	32	199	7	16	0	\N	4	2132	10162	42203	\N	\N	\N	14.285	0	0	\N	1	1	\N	-52	4	44	\N	\N	1	1	0.6	7	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	949	9	21	90	52	39	\N	37	\N	\N	\N	18	\N	\N	52	\N	18	2	\N	\N	100	13.92	34	1	\N	983	0	\N	\N	8876	0		\N	28950	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
210	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:07:54	2026-05-03 14:07:58.663	23.5948049	58.543255	32	174	16	15	0	\N	4	2132	10162	42203	\N	\N	\N	14.265	0	0	\N	1	1	\N	-79	45	21	\N	\N	1	1.3	0.7	16	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	889	10	29	90	52	39	\N	37	\N	\N	\N	18	\N	\N	75	\N	15	-3	\N	\N	100	13.86	45	1	\N	980	0	\N	\N	8876	0		\N	29150	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
211	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:08:00	2026-05-03 14:08:01.864	23.5946583	58.5432116	31	138	7	14	0	\N	4	2132	10162	42203	\N	\N	\N	14.262	0	0	\N	1	1	\N	-41	-3	28	\N	\N	1	1.1	0.7	7	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1277	9	27	91	52	39	\N	37	\N	\N	\N	17	\N	\N	72	\N	21	-1	\N	\N	100	13.94	40	1	\N	986	0	\N	\N	8876	0		\N	34320	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
212	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:08:01	2026-05-03 14:08:02.804	23.5946433	58.5432283	31	120	7	14	0	\N	4	2132	10162	42203	\N	\N	\N	14.29	0	0	\N	1	1	\N	-68	-32	14	\N	\N	1	1	0.7	7	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1278	9	12	91	52	39	\N	37	\N	\N	\N	20	\N	\N	51	\N	30	3	\N	\N	100	13.92	28	1	\N	987	0	\N	\N	8876	0		\N	33670	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
213	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:08:04	2026-05-03 14:08:05.863	23.5945966	58.54328	30	125	9	14	0	\N	4	2132	10162	42203	\N	\N	\N	14.26	0	0	\N	1	1	\N	-28	12	-4	\N	\N	1	1	0.7	9	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	933	10	20	90	52	39	\N	37	\N	\N	\N	18	\N	\N	54	\N	24	2	\N	\N	100	13.88	34	1	\N	990	0	\N	\N	8876	0		\N	28120	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
214	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:08:03	2026-05-03 14:08:05.863	23.5946166	58.543265	30	110	7	14	0	\N	4	2132	10162	42203	\N	\N	\N	14.276	0	0	\N	1	1	\N	-22	-10	23	\N	\N	1	1	0.6	7	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1335	10	23	90	52	39	\N	37	\N	\N	\N	18	\N	\N	69	\N	20	2	\N	\N	100	13.94	37	1	\N	989	0	\N	\N	8876	0		\N	34740	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
215	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:08:05	2026-05-03 14:08:06.779	23.5945566	58.543295	29	137	10	14	0	\N	4	2132	10162	42203	\N	\N	\N	14.272	0	0	\N	1	1	\N	21	3	36	\N	\N	1	1	0.7	10	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1097	10	29	90	52	39	\N	37	\N	\N	\N	13	\N	\N	66	\N	0	-2	\N	\N	100	13.92	40	1	\N	991	0	\N	\N	8876	0		\N	32860	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
216	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:08:12	2026-05-03 14:08:14.006	23.594465	58.5434183	31	140	0	14	0	\N	4	2132	10162	42203	\N	\N	\N	13.879	0	0	\N	1	1	\N	-5	40	13	\N	\N	1	1	0.7	0	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	952	5	28	90	53	39	\N	37	\N	\N	\N	16	\N	\N	66	\N	1	-5	\N	\N	100	13.68	40	1	\N	998	0	\N	\N	8877	0		\N	29550	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
217	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:08:18	2026-05-03 14:08:19.524	23.5944033	58.54347	33	201	9	14	0	\N	4	2132	10162	42203	\N	\N	\N	14.286	0	0	\N	1	1	\N	-41	47	11	\N	\N	1	1	0.6	9	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1033	13	49	90	52	39	\N	37	\N	\N	\N	18	\N	\N	97	\N	-4	-2	\N	\N	100	13.94	67	1	\N	1004	0	\N	\N	8877	0		\N	34660	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
218	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:08:15	2026-05-03 14:08:19.524	23.59444	58.5434433	32	176	6	16	0	\N	4	2132	10162	42203	\N	\N	\N	14.261	0	0	\N	1	1	\N	-88	56	14	\N	\N	1	1	0.7	6	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1560	7	30	91	52	39	\N	37	\N	\N	\N	20	\N	\N	90	\N	9	0	\N	\N	100	13.94	64	1	\N	1001	0	\N	\N	8877	0		\N	34790	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
219	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:08:20	2026-05-03 14:08:22.62	23.5943533	58.54345	33	215	11	16	0	\N	4	2132	10162	42203	\N	\N	\N	14.259	0	0	\N	1	1	\N	10	61	31	\N	\N	1	1	0.6	11	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	977	12	21	90	51	39	\N	37	\N	\N	\N	16	\N	\N	49	\N	2	-2	\N	\N	100	13.96	29	1	\N	1006	0	\N	\N	8877	0		\N	29820	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
220	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:08:24	2026-05-03 14:08:25.721	23.5942916	58.5433883	34	248	6	14	0	\N	4	2361	10162	42203	\N	\N	\N	14.277	0	0	\N	1	1	\N	5	9	-17	\N	\N	1	1	0.7	6	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	950	8	25	91	52	39	\N	37	\N	\N	\N	14	\N	\N	60	\N	3	-7	\N	\N	100	13.92	35	1	\N	1010	0	\N	\N	8877	0		\N	27870	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
221	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:08:25	2026-05-03 14:08:26.844	23.5942916	58.5433683	34	268	6	13	0	\N	4	2361	10162	42203	\N	\N	\N	14.3	0	0	\N	1	1	\N	29	58	22	\N	\N	1	1.1	0.7	6	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1002	8	28	91	52	39	\N	37	\N	\N	\N	13	\N	\N	65	\N	1	-3	\N	\N	100	13.96	39	1	\N	1011	0	\N	\N	8877	0		\N	31690	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
222	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:08:26	2026-05-03 14:08:27.803	23.594295	58.5433466	34	284	7	13	0	\N	4	2361	10162	42203	\N	\N	\N	14.26	0	0	\N	1	1	\N	110	-13	15	\N	\N	1	1.1	0.7	7	1	0	\N	\N	6.606	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	981	7	27	91	52	39	\N	37	\N	\N	\N	13	\N	\N	63	\N	1	-5	\N	\N	100	13.9	38	1	\N	1012	0	\N	\N	8877	0		\N	30430	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
223	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:08:36	2026-05-03 14:08:37.481	23.5943066	58.5432816	35	284	3	13	0	\N	4	2361	10162	42203	\N	\N	\N	14.219	0	0	\N	1	1	\N	-40	15	4	\N	\N	1	1.2	0.8	3	1	0	\N	\N	6.609	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	907	0	29	91	53	39	\N	37	\N	\N	\N	13	\N	\N	72	\N	15	-6	\N	\N	100	13.94	54	1	\N	1022	0	\N	\N	8877	0		\N	28450	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
224	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:08:46	2026-05-03 14:08:47.88	23.5943066	58.5432816	35	284	0	11	0	\N	5	2361	10162	42203	\N	\N	\N	14.225	0	0	\N	1	1	\N	-34	-19	4	\N	\N	1	1.1	0.8	0	1	0	\N	\N	6.611	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	842	1	29	91	53	39	\N	37	\N	\N	\N	13	\N	\N	77	\N	15	-2	\N	\N	100	13.92	47	1	\N	1032	0	\N	\N	8877	0		\N	29270	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
225	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:08:56	2026-05-03 14:08:57.463	23.5944133	58.54318	33	319	4	12	0	\N	5	2361	10162	42203	\N	\N	\N	14.214	0	0	\N	1	1	\N	29	-32	16	\N	\N	1	1.1	0.8	4	1	0	\N	\N	6.613	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1034	6	30	91	53	39	\N	37	\N	\N	\N	13	\N	\N	67	\N	-1	0	\N	\N	100	13.88	40	1	\N	1042	0	\N	\N	8877	0		\N	34180	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
226	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:09:00	2026-05-03 14:09:03.342	23.594465	58.543125	33	290	6	12	0	\N	5	2361	10162	42203	\N	\N	\N	14.187	0	0	\N	1	1	\N	1	-21	14	\N	\N	1	1.1	0.8	6	1	0	\N	\N	6.613	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	976	7	27	91	53	39	\N	37	\N	\N	\N	13	\N	\N	62	\N	2	0	\N	\N	100	13.88	37	1	\N	1046	0	\N	\N	8877	0		\N	29370	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
227	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:09:02	2026-05-03 14:09:06.361	23.5944966	58.54309	34	306	8	12	0	\N	5	2361	10162	42203	\N	\N	\N	14.22	0	0	\N	1	1	\N	-23	4	7	\N	\N	1	1.1	0.8	8	1	0	\N	\N	6.613	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	997	7	25	91	53	39	\N	37	\N	\N	\N	13	\N	\N	60	\N	2	-1	\N	\N	100	13.9	36	1	\N	1048	0	\N	\N	8877	0		\N	29460	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
228	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:09:12	2026-05-03 14:09:14.025	23.594585	58.5429083	36	304	5	13	0	\N	5	2361	10162	42203	\N	\N	\N	14.288	0	0	\N	1	1	\N	-61	-37	-55	\N	\N	1	1	0.7	5	1	0	\N	\N	6.613	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	958	6	27	91	53	39	\N	37	\N	\N	\N	16	\N	\N	64	\N	2	-3	\N	\N	100	13.92	39	1	\N	1058	0	\N	\N	8877	0		\N	28540	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
229	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:09:16	2026-05-03 14:09:17.619	23.5946166	58.5428666	36	294	7	13	0	\N	5	2361	10162	42203	\N	\N	\N	14.267	0	0	\N	1	1	\N	2	60	27	\N	\N	1	1.1	0.8	7	1	0	\N	\N	6.614	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1280	9	14	91	53	39	\N	37	\N	\N	\N	13	\N	\N	39	\N	18	4	\N	\N	100	13.92	21	1	\N	1062	0	\N	\N	8877	0		\N	31440	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
230	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:09:26	2026-05-03 14:09:27.774	23.5946483	58.5427833	41	308	0	14	0	\N	5	2363	10162	42203	\N	\N	\N	14.231	0	0	\N	1	1	\N	-42	24	35	\N	\N	1	1.1	0.7	0	1	0	\N	\N	6.615	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1215	0	27	91	53	39	\N	37	\N	\N	\N	13	\N	\N	69	\N	5	-4	\N	\N	100	13.94	39	1	\N	1072	0	\N	\N	8877	0		\N	34620	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
231	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:09:35	2026-05-03 14:09:38.604	23.5946483	58.5427833	41	308	0	14	0	\N	5	2363	10162	42203	\N	\N	\N	14.147	0	0	\N	1	1	\N	179	5	10	\N	\N	1	1	0.7	0	1	0	\N	\N	6.618	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1071	5	29	91	53	39	\N	37	\N	\N	\N	13	\N	\N	68	\N	0	-2	\N	\N	100	14	40	1	\N	1082	0	\N	\N	8877	0		\N	34430	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
232	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:09:46	2026-05-03 14:09:48.403	23.5946766	58.5427766	41	86	4	12	0	\N	5	2363	10162	42203	\N	\N	\N	14.216	0	0	\N	1	1	\N	-7	-2	14	\N	\N	1	1.1	0.8	4	1	0	\N	\N	6.62	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1207	1	26	91	53	39	\N	37	\N	\N	\N	13	\N	\N	64	\N	7	3	\N	\N	100	13.9	38	1	\N	1093	0	\N	\N	8877	0		\N	33150	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
233	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:09:56	2026-05-03 14:09:58.361	23.5946633	58.54279	41	123	0	13	0	\N	5	2363	10162	42203	\N	\N	\N	14.181	0	0	\N	1	1	\N	-51	7	12	\N	\N	1	1.1	0.7	0	1	0	\N	\N	6.622	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1199	0	24	91	54	39	\N	37	\N	\N	\N	13	\N	\N	62	\N	11	1	\N	\N	100	13.96	38	1	\N	1103	0	\N	\N	8877	0		\N	32240	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
234	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:10:06	2026-05-03 14:10:08.382	23.5946633	58.54279	41	123	0	13	0	\N	5	2363	10162	42203	\N	\N	\N	14.233	0	0	\N	1	1	\N	-9	28	-1	\N	\N	1	1	0.7	0	1	0	\N	\N	6.625	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1178	0	24	91	54	39	\N	37	\N	\N	\N	13	\N	\N	61	\N	4	0	\N	\N	100	13.92	36	1	\N	1113	0	\N	\N	8877	0		\N	31890	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
235	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:10:16	2026-05-03 14:10:19.645	23.5946633	58.54279	41	123	0	13	0	\N	5	2363	10162	42203	\N	\N	\N	14.281	0	0	\N	1	1	\N	-37	58	7	\N	\N	1	1	0.7	0	1	0	\N	\N	6.628	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1180	1	38	91	54	39	\N	37	\N	\N	\N	13	\N	\N	86	\N	1	-3	\N	\N	100	13.96	51	1	\N	1123	0	\N	\N	8877	0		\N	35030	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
236	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:10:26	2026-05-03 14:10:28.283	23.5946633	58.54279	41	123	0	13	0	\N	5	2363	10162	42203	\N	\N	\N	14.156	0	0	\N	1	1	\N	96	37	11	\N	\N	1	1.1	0.7	0	1	0	\N	\N	6.631	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1154	0	34	91	54	39	\N	37	\N	\N	\N	13	\N	\N	82	\N	15	2	\N	\N	100	13.9	52	1	\N	1132	0	\N	\N	8877	0		\N	34770	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
237	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:10:36	2026-05-03 14:10:38.244	23.5946633	58.54279	41	123	0	11	0	\N	5	2363	10162	42203	\N	\N	\N	14.227	0	0	\N	1	1	\N	45	26	-1	\N	\N	1	1.2	0.8	0	1	0	\N	\N	6.633	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1081	0	18	91	53	39	\N	37	\N	\N	\N	16	\N	\N	47	\N	4	1	\N	\N	100	13.88	27	1	\N	1142	0	\N	\N	8877	0		\N	26580	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
238	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:10:46	2026-05-03 14:10:49.419	23.5946633	58.54279	41	123	0	11	0	\N	5	2363	10162	42203	\N	\N	\N	13.261	0	0	\N	1	1	\N	49	27	6	\N	\N	1	1.2	0.8	0	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	832	0	23	92	54	39	\N	37	\N	\N	\N	14	\N	\N	60	\N	-2	0	\N	\N	100	13.88	34	1	\N	1151	0	\N	\N	8877	0		\N	17080	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
239	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:10:49	2026-05-03 14:10:50.301	23.5946633	58.54279	41	123	0	11	0	\N	5	2363	10162	42203	\N	\N	\N	12.702	0	0	\N	0	1	\N	53	15	-5	\N	\N	1	1.2	0.8	0	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	239	56876787	\N
240	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:10:59	2026-05-03 14:11:01.138	23.5946633	58.54279	41	123	0	13	0	\N	5	2363	10162	42203	\N	\N	\N	12.756	0	0	\N	0	1	\N	44	14	-16	\N	\N	1	1.1	0.7	0	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
241	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:11:09	2026-05-03 14:11:11.062	23.5946633	58.54279	41	123	0	15	0	\N	5	2363	10162	42203	\N	\N	\N	12.815	0	0	\N	0	1	\N	45	14	-8	\N	\N	1	1	0.6	0	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
244	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:11:39	2026-05-03 14:11:42.52	23.5946633	58.54279	41	123	0	13	0	\N	5	2363	10162	42203	\N	\N	\N	12.892	0	0	\N	0	1	\N	44	18	-12	\N	\N	1	1.1	0.7	0	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
245	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:11:48	2026-05-03 14:11:49.562	23.5946633	58.54279	41	123	0	14	0	\N	5	2363	10162	42203	\N	\N	\N	12.908	0	0	\N	0	1	\N	44	14	-12	\N	\N	1	1	0.7	0	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	250	56876787	{"io_raw_250": 0}
246	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:11:58	2026-05-03 14:12:00.722	23.5946633	58.54279	41	123	0	14	0	\N	5	2363	10162	42203	\N	\N	\N	12.951	0	0	\N	0	1	\N	44	14	-12	\N	\N	1	1	0.6	0	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
247	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:12:08	2026-05-03 14:12:09.717	23.5946633	58.54279	41	123	0	15	0	\N	5	2363	10162	42203	\N	\N	\N	12.962	0	0	\N	0	0	\N	46	15	14	\N	\N	1	1	0.6	0	0	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	240	56876787	\N
248	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:15:42	2026-05-03 14:15:44.538	23.5946633	58.54279	41	123	0	16	0	\N	5	2363	10162	42203	\N	\N	\N	12.425	0	0	\N	0	1	\N	53	11	-1	\N	\N	1	1	0.6	0	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	864	0	11	92	59	41	\N	37	\N	\N	\N	13	\N	\N	33	\N	0	0	\N	\N	100	12.42	17	1	\N	3	0	\N	\N	8877	0		\N	13960	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	240	56876787	\N
249	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:15:40	2026-05-03 14:15:44.538	23.5946633	58.54279	41	123	0	16	0	\N	5	2363	10162	42203	\N	\N	\N	12.437	0	0	\N	0	0	\N	36	26	-12	\N	\N	1	1	0.6	0	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	970	0	11	91	59	41	\N	37	\N	\N	\N	13	\N	\N	32	\N	-1	0	\N	\N	100	12.4	16	1	\N	2	0	\N	\N	8877	0		\N	17040	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
250	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:15:51	2026-05-03 14:15:53.257	23.5946633	58.54279	41	123	0	13	0	\N	5	2363	10162	42203	\N	\N	\N	12.376	0	0	\N	0	1	\N	42	7	3	\N	\N	1	1.2	0.8	0	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	820	0	20	92	59	41	\N	37	\N	\N	\N	13	\N	\N	55	\N	0	0	\N	\N	100	12.32	30	1	\N	12	0	\N	\N	8877	0		\N	14470	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
251	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:16:01	2026-05-03 14:16:03.171	23.5946633	58.54279	41	123	0	13	0	\N	5	2363	10162	42203	\N	\N	\N	13.094	0	0	\N	0	1	\N	31	-8	8	\N	\N	1	1.2	0.8	0	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	814	0	24	93	59	41	\N	37	\N	\N	\N	13	\N	\N	62	\N	3	0	\N	\N	100	12.96	35	1	\N	22	0	\N	\N	8877	0		\N	16870	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
252	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:16:11	2026-05-03 14:16:14.675	23.5946633	58.54279	41	319	3	10	0	\N	5	2363	10162	42203	\N	\N	\N	13.133	0	0	\N	0	1	\N	-6	71	12	\N	\N	1	1.2	0.9	3	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1501	6	40	92	58	41	\N	37	\N	\N	\N	20	\N	\N	95	\N	4	0	\N	\N	100	12.92	65	1	\N	33	0	\N	\N	8877	0		\N	35230	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
253	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:16:13	2026-05-03 14:16:15.797	23.5946383	58.5427616	39	291	7	10	0	\N	5	2363	10162	42203	\N	\N	\N	13.162	0	0	\N	0	1	\N	-8	17	14	\N	\N	1	1.2	0.9	7	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1182	8	25	92	57	41	\N	37	\N	\N	\N	20	\N	\N	70	\N	22	0	\N	\N	100	12.98	38	1	\N	35	0	\N	\N	8877	0		\N	32870	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
254	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:16:15	2026-05-03 14:16:17.096	23.5946633	58.5427433	40	309	8	11	0	\N	5	2363	10162	42203	\N	\N	\N	13.761	0	0	\N	0	1	\N	26	-13	-14	\N	\N	1	1.2	0.8	8	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1072	7	14	92	57	41	\N	37	\N	\N	\N	16	\N	\N	40	\N	24	2	\N	\N	100	13.68	21	1	\N	37	0	\N	\N	8877	0		\N	27280	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	250	56876787	{"io_raw_250": 1}
255	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:16:14	2026-05-03 14:16:17.096	23.5946533	58.542745	39	302	8	12	0	\N	5	2363	10162	42203	\N	\N	\N	13.468	0	0	\N	0	1	\N	33	-4	35	\N	\N	1	1.2	0.8	8	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1253	9	23	92	57	41	\N	37	\N	\N	\N	14	\N	\N	69	\N	23	-1	\N	\N	100	13.36	36	1	\N	36	0	\N	\N	8877	0		\N	33080	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
256	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:16:16	2026-05-03 14:16:17.855	23.5946749	58.5427266	40	305	7	11	0	\N	5	2363	10162	42203	\N	\N	\N	13.858	0	0	\N	1	1	\N	-28	-30	32	\N	\N	1	1.2	0.8	7	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	912	6	25	92	57	41	\N	37	\N	\N	\N	20	\N	\N	58	\N	8	2	\N	\N	100	13.66	32	1	\N	38	0	\N	\N	8877	0		\N	24470	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	239	56876787	\N
257	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:16:25	2026-05-03 14:16:27.198	23.5948	58.54255	44	317	7	14	0	\N	5	2363	10162	42203	\N	\N	\N	14.155	0	0	\N	1	1	\N	-27	-11	8	\N	\N	1	1.1	0.7	7	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1396	10	28	91	58	41	\N	37	\N	\N	\N	20	\N	\N	80	\N	17	-3	\N	\N	100	13.84	47	1	\N	47	0	\N	\N	8877	0		\N	35260	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
258	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:16:30	2026-05-03 14:16:32.196	23.5948983	58.54243	45	305	14	13	0	\N	5	2363	10162	42203	\N	\N	\N	14.149	0	0	\N	1	1	\N	17	-4	36	\N	\N	1	1	0.7	14	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1620	12	13	91	57	41	\N	37	\N	\N	\N	20	\N	\N	53	\N	30	3	\N	\N	100	13.84	29	1	\N	52	0	\N	\N	8877	0		\N	34950	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
259	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:16:34	2026-05-03 14:16:36.292	23.5949966	58.5423149	44	316	15	11	0	\N	5	2363	10162	42203	\N	\N	\N	14.145	0	0	\N	1	1	\N	-22	1	23	\N	\N	1	1.1	0.8	15	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1198	15	22	90	57	41	\N	37	\N	\N	\N	18	\N	\N	61	\N	24	-3	\N	\N	100	13.86	33	1	\N	56	0	\N	\N	8877	0		\N	30400	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
260	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:16:44	2026-05-03 14:16:47.073	23.5952883	58.5421016	42	323	14	13	0	\N	5	2363	10162	42203	\N	\N	\N	14.163	0	0	\N	1	1	\N	-30	-131	65	\N	\N	1	1	0.7	14	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1093	13	25	90	58	41	\N	37	\N	\N	\N	19	\N	\N	73	\N	21	-2	\N	\N	100	13.86	42	1	\N	66	0	\N	\N	8877	0		\N	33560	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
261	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:16:47	2026-05-03 14:16:49.672	23.5953683	58.54198	43	310	13	15	0	\N	5	2363	10162	42203	\N	\N	\N	14.16	0	0	\N	1	1	\N	-50	-175	28	\N	\N	1	1	0.6	13	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1106	13	13	90	57	41	\N	37	\N	\N	\N	18	\N	\N	38	\N	13	0	\N	\N	100	13.88	20	1	\N	69	0	\N	\N	8877	0		\N	25610	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
262	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:16:49	2026-05-03 14:16:50.675	23.5953899	58.541885	43	293	15	14	0	\N	5	2363	10162	42203	\N	\N	\N	14.194	0	0	\N	1	1	\N	26	-40	-25	\N	\N	1	1	0.7	15	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1125	14	37	90	58	41	\N	37	\N	\N	\N	13	\N	\N	78	\N	-3	-3	\N	\N	100	13.86	39	1	\N	71	0	\N	\N	8877	0		\N	34680	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
263	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:16:52	2026-05-03 14:16:54.293	23.5953783	58.5417583	45	276	10	15	0	\N	5	2363	10162	42203	\N	\N	\N	14.17	0	0	\N	1	1	\N	2	108	50	\N	\N	1	1.3	0.6	10	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	951	9	29	90	57	41	\N	37	\N	\N	\N	15	\N	\N	68	\N	1	-3	\N	\N	100	13.82	40	1	\N	74	0	\N	\N	8877	0		\N	28370	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
264	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:16:55	2026-05-03 14:16:57.652	23.5953966	58.5416949	46	300	10	16	0	\N	5	2363	10162	42203	\N	\N	\N	14.179	0	0	\N	1	1	\N	-201	40	1	\N	\N	1	0.9	0.6	10	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1694	16	45	90	57	41	\N	37	\N	\N	\N	25	\N	\N	124	\N	1	0	\N	\N	100	13.76	103	1	\N	77	0	\N	\N	8877	0		\N	35060	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
265	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:16:54	2026-05-03 14:16:57.652	23.595385	58.5417133	46	287	9	15	0	\N	5	2363	10162	42203	\N	\N	\N	14.184	0	0	\N	1	1	\N	-163	93	25	\N	\N	1	1	0.6	9	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1463	11	40	90	57	41	\N	37	\N	\N	\N	24	\N	\N	104	\N	3	-5	\N	\N	100	13.82	85	1	\N	76	0	\N	\N	8877	0		\N	35600	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
266	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:16:57	2026-05-03 14:16:58.637	23.5954483	58.5416316	46	313	20	13	0	\N	5	2363	10162	42203	\N	\N	\N	14.195	0	0	\N	1	1	\N	-155	85	25	\N	\N	1	1.1	0.8	20	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	2296	29	58	90	55	41	\N	37	\N	\N	\N	25	\N	\N	160	\N	1	-1	\N	\N	100	13.82	127	1	\N	79	0	\N	\N	8877	0		\N	34370	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
267	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:16:59	2026-05-03 14:17:03.333	23.5955566	58.54152	47	316	32	15	0	\N	5	2363	10162	42203	\N	\N	\N	14.181	0	0	\N	1	1	\N	-191	9	17	\N	\N	1	1	0.6	32	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	2270	41	68	90	53	41	\N	37	\N	\N	\N	27	\N	\N	186	\N	-1	-3	\N	\N	100	13.8	147	1	\N	81	0	\N	\N	8877	0		\N	34910	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
268	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:17:01	2026-05-03 14:17:04.971	23.5957249	58.5413383	47	318	47	14	0	\N	5	2363	10162	42203	\N	\N	\N	14.181	0	0	\N	1	1	\N	31	3	19	\N	\N	1	1.1	0.7	47	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1939	48	20	91	51	41	\N	37	\N	\N	\N	17	\N	\N	53	\N	3	-8	\N	\N	100	13.84	21	1	\N	83	0	\N	\N	8877	0		\N	34870	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
269	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:17:08	2026-05-03 14:17:13.939	23.5963916	58.5406033	41	316	52	16	0	\N	5	2363	10162	42203	\N	\N	\N	14.22	0	0	\N	1	1	\N	13	-8	40	\N	\N	1	0.9	0.6	52	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1316	49	38	93	52	41	\N	37	\N	\N	\N	22	\N	\N	95	\N	5	-3	\N	\N	100	13.9	72	1	\N	90	0	\N	\N	8877	0		\N	35260	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
270	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:17:16	2026-05-03 14:17:18.213	23.5971283	58.5399116	40	316	45	12	0	\N	4	91	10162	42203	\N	\N	\N	14.202	0	0	\N	1	1	\N	41	15	0	\N	\N	1	1.2	0.9	45	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1139	43	11	94	54	41	\N	36	\N	\N	\N	21	\N	\N	34	\N	33	-11	\N	\N	100	13.9	17	1	\N	98	0	\N	\N	8877	0		\N	21160	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
271	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:17:25	2026-05-03 14:17:27.015	23.5978416	58.5391583	44	318	47	15	0	\N	4	91	10162	42203	\N	\N	\N	14.201	0	0	\N	1	1	\N	-58	58	51	\N	\N	1	1	0.6	47	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1553	49	49	93	52	42	\N	36	\N	\N	\N	24	\N	\N	129	\N	-1	0	\N	\N	100	13.84	106	1	\N	107	0	\N	\N	8877	0		\N	35650	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
272	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:17:30	2026-05-03 14:17:32.093	23.5983416	58.5387	45	323	58	16	0	\N	4	91	10162	42203	\N	\N	\N	14.21	0	0	\N	1	1	\N	-5	2	45	\N	\N	1	1	0.6	58	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1470	55	52	92	51	42	\N	36	\N	\N	\N	24	\N	\N	123	\N	0	-3	\N	\N	100	13.78	102	1	\N	112	0	\N	\N	8877	0		\N	34930	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
273	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:17:36	2026-05-03 14:17:37.952	23.599085	58.5381383	54	327	62	15	0	\N	4	91	10162	42203	\N	\N	\N	14.223	0	0	\N	1	1	\N	-36	79	37	\N	\N	1	1	0.6	62	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1596	60	50	94	50	42	\N	36	\N	\N	\N	24	\N	\N	127	\N	1	-3	\N	\N	100	13.88	101	1	\N	118	0	\N	\N	8877	0		\N	35090	\N	\N	\N	\N	16203	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
274	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:17:43	2026-05-03 14:17:45.291	23.60007	58.53764	63	337	63	13	0	\N	4	91	10162	42203	\N	\N	\N	14.221	0	0	\N	1	1	\N	30	55	92	\N	\N	1	1.1	0.8	63	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1583	60	6	94	50	41	\N	36	\N	\N	\N	20	\N	\N	25	\N	27	0	\N	\N	100	13.88	13	0.99	\N	125	0	\N	\N	8877	0		\N	29150	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
275	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:17:49	2026-05-03 14:17:51.736	23.6009366	58.5372783	67	339	60	16	0	\N	5	91	10162	42203	\N	\N	\N	14.222	0	0	\N	1	1	\N	39	-24	4	\N	\N	1	1	0.6	60	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1479	56	8	94	52	41	\N	36	\N	\N	\N	22	\N	\N	36	\N	35	3	\N	\N	99	13.92	18	1	\N	131	0	\N	\N	8878	0		\N	27410	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
276	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:17:56	2026-05-03 14:17:58.394	23.6018766	58.5368883	74	342	53	16	0	\N	5	91	10162	42203	\N	\N	\N	14.228	0	0	\N	1	1	\N	85	-5	67	\N	\N	1	0.9	0.6	53	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1266	47	10	93	53	41	\N	36	\N	\N	\N	18	\N	\N	33	\N	14	0	\N	\N	99	13.92	18	1.21	\N	138	0	\N	\N	8878	0		\N	25440	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
277	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:17:58.01	2026-05-03 14:18:01.594	23.6021049	58.5367966	75	343	42	15	0	\N	5	91	10162	42203	\N	\N	\N	14.256	0	0	\N	1	1	\N	174	-48	78	\N	\N	1	1	0.6	42	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1153	36	13	92	54	41	\N	36	\N	\N	\N	18	\N	\N	38	\N	30	0	\N	\N	99	13.88	20	1	\N	140	0	\N	\N	8878	0		\N	18920	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	253	56876787	{"io_raw_253": 2, "io_raw_254": 31}
278	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:17:58	2026-05-03 14:18:01.594	23.6021049	58.5367966	75	343	42	15	0	\N	5	91	10162	42203	\N	\N	\N	14.246	0	0	\N	1	1	\N	-81	125	293	\N	\N	1	1	0.6	42	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1153	36	13	92	54	41	\N	36	\N	\N	\N	18	\N	\N	38	\N	30	0	\N	\N	99	13.88	20	1	\N	140	0	\N	\N	8878	0		\N	18920	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
279	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:18:04	2026-05-03 14:18:06.536	23.6023933	58.5367066	68	332	4	16	0	\N	5	73	10162	42203	\N	\N	\N	14.312	0	0	\N	1	1	\N	51	-31	3	\N	\N	1	1	0.6	4	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	770	1	20	92	54	41	\N	36	\N	\N	\N	13	\N	\N	53	\N	18	-4	\N	\N	100	13.76	34	1	\N	146	0	\N	\N	8878	0		\N	27250	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
280	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:18:02	2026-05-03 14:18:06.536	23.6023733	58.5367016	71	334	20	15	0	\N	5	91	10162	42203	\N	\N	\N	14.406	0	0	\N	1	1	\N	143	-23	37	\N	\N	1	1	0.6	20	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1174	8	13	92	54	41	\N	36	\N	\N	\N	14	\N	\N	42	\N	24	-3	\N	\N	100	13.88	28	1	\N	144	0	\N	\N	8878	0		\N	31710	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
281	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:18:00	2026-05-03 14:18:06.536	23.6022633	58.5367416	73	341	30	15	0	\N	5	91	10162	42203	\N	\N	\N	14.203	0	0	\N	1	1	\N	212	-8	20	\N	\N	1	1	0.6	30	1	0	\N	\N	6.636	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	980	23	17	92	54	41	\N	36	\N	\N	\N	18	\N	\N	51	\N	27	-1	\N	\N	99	13.9	28	1	\N	142	0	\N	\N	8878	0		\N	24100	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
282	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:18:14	2026-05-03 14:18:17.377	23.60238	58.53673	66	332	0	16	0	\N	4	73	10162	42203	\N	\N	\N	14.237	0	0	\N	1	1	\N	13	-44	6	\N	\N	1	1	0.6	0	1	0	\N	\N	6.639	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1003	0	27	92	55	41	\N	36	\N	\N	\N	13	\N	\N	65	\N	2	-5	\N	\N	100	13.88	40	1	\N	156	0	\N	\N	8878	0		\N	32050	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
283	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:18:24	2026-05-03 14:18:25.821	23.60238	58.53673	66	332	0	17	0	\N	4	73	10162	42203	\N	\N	\N	14.165	0	0	\N	1	1	\N	11	-9	1	\N	\N	1	0.9	0.6	0	1	0	\N	\N	6.641	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	914	0	29	92	55	41	\N	36	\N	\N	\N	13	\N	\N	68	\N	0	-3	\N	\N	100	13.8	40	1	\N	166	0	\N	\N	8878	0		\N	27350	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
284	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:18:34	2026-05-03 14:18:35.734	23.60238	58.53673	66	332	0	16	0	\N	4	73	10162	42203	\N	\N	\N	14.137	0	0	\N	1	1	\N	4	-17	6	\N	\N	1	1	0.6	0	1	0	\N	\N	6.644	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	908	0	28	92	55	41	\N	36	\N	\N	\N	13	\N	\N	68	\N	0	0	\N	\N	100	13.84	40	1	\N	175	0	\N	\N	8878	0		\N	25700	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
285	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:18:44	2026-05-03 14:18:45.815	23.60238	58.53673	66	332	0	16	0	\N	3	73	10162	42203	\N	\N	\N	14.193	0	0	\N	1	1	\N	5	-21	29	\N	\N	1	1	0.6	0	1	0	\N	\N	6.647	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	973	0	29	92	55	41	\N	36	\N	\N	\N	13	\N	\N	66	\N	1	0	\N	\N	100	13.9	40	1	\N	185	0	\N	\N	8878	0		\N	31590	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
286	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:18:54	2026-05-03 14:18:55.958	23.60238	58.53673	66	332	0	16	0	\N	3	73	10162	42203	\N	\N	\N	14.167	0	0	\N	1	1	\N	3	-25	-5	\N	\N	1	1	0.6	0	1	0	\N	\N	6.65	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	925	0	28	92	56	41	\N	36	\N	\N	\N	13	\N	\N	68	\N	0	0	\N	\N	100	13.86	40	1	\N	195	0	\N	\N	8878	0		\N	26960	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
287	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:19:04	2026-05-03 14:19:06.75	23.60238	58.53673	66	332	0	16	0	\N	3	73	10162	42203	\N	\N	\N	14.135	0	0	\N	1	1	\N	-8	-10	0	\N	\N	1	1	0.6	0	1	0	\N	\N	6.652	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	902	0	28	92	56	41	\N	36	\N	\N	\N	13	\N	\N	67	\N	1	0	\N	\N	100	13.76	40	1	\N	205	0	\N	\N	8878	0		\N	24990	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
288	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:19:15	2026-05-03 14:19:16.698	23.60238	58.53673	66	332	0	15	0	\N	3	73	10162	42203	\N	\N	\N	14.181	0	0	\N	1	0	\N	-13	-17	26	\N	\N	1	1	0.6	0	0	0	\N	\N	6.656	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1252	0	38	92	56	41	\N	36	\N	\N	\N	13	\N	\N	89	\N	0	4	\N	\N	100	13.9	53	1	\N	216	0	\N	\N	8878	0		\N	35260	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	240	56876787	\N
289	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:19:27	2026-05-03 14:19:28.612	23.60238	58.53673	66	332	0	16	0	\N	3	73	10162	42203	\N	\N	\N	14.222	0	0	\N	1	0	\N	-171	2	20	\N	\N	1	1	0.6	0	1	0	\N	\N	6.659	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1779	13	32	92	55	41	\N	36	\N	\N	\N	23	\N	\N	94	\N	-1	7	\N	\N	100	13.88	73	1	\N	228	0	\N	\N	8878	0		\N	34870	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
290	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:19:28.01	2026-05-03 14:19:29.538	23.6024566	58.536735	65	359	9	16	0	\N	3	73	10162	42203	\N	\N	\N	14.218	0	0	\N	1	1	\N	-191	9	29	\N	\N	1	1	0.6	9	1	0	\N	\N	6.659	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	2378	18	32	92	55	41	\N	36	\N	\N	\N	23	\N	\N	91	\N	9	3	\N	\N	100	13.9	66	1	\N	229	0	\N	\N	8878	0		\N	34400	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	240	56876787	\N
339	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:23:06	2026-05-03 14:23:13.453	23.6059316	58.53553	60	206	0	13	0	\N	3	2213	10162	42203	\N	\N	\N	12.752	0	0	\N	0	0	\N	-39	-19	-14	\N	\N	1	1.1	0.8	0	0	0	\N	\N	6.686	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	239	56876787	\N
291	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:19:28	2026-05-03 14:19:29.538	23.6024566	58.536735	65	359	9	16	0	\N	3	73	10162	42203	\N	\N	\N	14.216	0	0	\N	1	0	\N	-152	-4	15	\N	\N	1	1	0.6	9	1	0	\N	\N	6.659	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	2378	18	32	92	55	41	\N	36	\N	\N	\N	23	\N	\N	91	\N	9	3	\N	\N	100	13.9	66	1	\N	229	0	\N	\N	8878	0		\N	34400	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
292	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:19:30	2026-05-03 14:19:32.176	23.6025649	58.5367216	65	356	22	16	0	\N	3	73	10162	42203	\N	\N	\N	14.176	0	0	\N	1	1	\N	-252	63	82	\N	\N	1	1	0.6	22	1	0	\N	\N	6.659	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	2272	28	52	92	54	41	\N	36	\N	\N	\N	25	\N	\N	149	\N	1	-2	\N	\N	100	13.9	113	1	\N	231	0	\N	\N	8878	0		\N	34730	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
293	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:19:33	2026-05-03 14:19:36.117	23.6028416	58.5366966	65	354	32	16	0	\N	3	73	10162	42203	\N	\N	\N	14.213	0	0	\N	1	1	\N	47	15	26	\N	\N	1	1.2	0.6	32	1	0	\N	\N	6.659	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1247	35	5	91	51	41	\N	36	\N	\N	\N	13	\N	\N	25	\N	34	-6	\N	\N	100	13.92	20	1	\N	234	0	\N	\N	8878	0		\N	28100	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
294	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:19:38	2026-05-03 14:19:40.551	23.603375	58.5366716	64	359	43	16	0	\N	3	10361	10162	42203	\N	\N	\N	14.247	0	0	\N	1	1	\N	8	6	28	\N	\N	1	1.2	0.6	43	1	0	\N	\N	6.659	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1703	42	49	92	52	41	\N	36	\N	\N	\N	13	\N	\N	115	\N	-16	-1	\N	\N	100	13.88	79	1	\N	239	0	\N	\N	8878	0		\N	34640	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
295	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:19:43	2026-05-03 14:19:45.537	23.603865	58.5366583	64	353	32	17	0	\N	3	10361	10162	42203	\N	\N	\N	14.23	0	0	\N	1	1	\N	71	-233	11	\N	\N	1	0.9	0.6	32	1	0	\N	\N	6.659	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1273	31	9	92	53	41	\N	36	\N	\N	\N	13	\N	\N	33	\N	2	0	\N	\N	100	13.92	17	1	\N	244	0	\N	\N	8878	0		\N	22480	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
296	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:19:45	2026-05-03 14:19:46.475	23.6040116	58.5366199	62	343	30	19	0	\N	3	10361	10162	42203	\N	\N	\N	14.249	0	0	\N	1	1	\N	54	-269	20	\N	\N	1	0.9	0.6	30	1	0	\N	\N	6.659	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1164	28	10	92	53	41	\N	36	\N	\N	\N	13	\N	\N	31	\N	0	2	\N	\N	100	13.88	16	1	\N	246	0	\N	\N	8878	0		\N	18280	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
297	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:19:46	2026-05-03 14:19:47.853	23.60407	58.5365733	62	332	27	16	0	\N	3	10361	10162	42203	\N	\N	\N	14.263	0	0	\N	1	1	\N	-13	-264	-2	\N	\N	1	0.9	0.5	27	1	0	\N	\N	6.659	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1092	27	10	92	54	41	\N	36	\N	\N	\N	13	\N	\N	31	\N	0	-6	\N	\N	100	13.86	16	1	\N	247	0	\N	\N	8878	0		\N	17420	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
298	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:19:47	2026-05-03 14:19:48.873	23.6041	58.5365033	61	313	25	20	0	\N	3	10361	10162	42203	\N	\N	\N	14.408	0	0	\N	1	1	\N	-5	-150	13	\N	\N	1	1	0.6	27	1	0	\N	\N	6.659	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	972	25	14	92	54	41	\N	36	\N	\N	\N	20	\N	\N	37	\N	18	-10	\N	\N	100	13.92	22	1	\N	248	0	\N	\N	8878	0		\N	20920	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
299	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:19:48	2026-05-03 14:19:50.116	23.6041166	58.53643	61	297	24	20	0	\N	3	10361	10162	42203	\N	\N	\N	14.269	0	0	\N	1	1	\N	-168	53	171	\N	\N	1	1.1	0.5	24	1	0	\N	\N	6.659	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1429	25	33	92	55	41	\N	36	\N	\N	\N	20	\N	\N	87	\N	-7	-2	\N	\N	100	13.92	49	1	\N	249	0	\N	\N	8878	0		\N	35450	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
300	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:19:49	2026-05-03 14:19:51.093	23.6041299	58.5363566	60	281	25	19	0	\N	3	10361	10162	42203	\N	\N	\N	14.251	0	0	\N	1	1	\N	9	-13	21	\N	\N	1	1.1	0.5	25	1	0	\N	\N	6.659	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1424	26	15	92	55	41	\N	36	\N	\N	\N	19	\N	\N	54	\N	29	0	\N	\N	100	13.9	28	1	\N	250	0	\N	\N	8878	0		\N	33850	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
301	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:19:54	2026-05-03 14:19:55.735	23.6041866	58.5360166	54	298	20	20	0	\N	3	10361	10162	42203	\N	\N	\N	14.257	0	0	\N	1	1	\N	62	141	30	\N	\N	1	1.1	0.5	23	1	0	\N	\N	6.659	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	861	18	13	92	55	41	\N	36	\N	\N	\N	13	\N	\N	37	\N	21	-8	\N	\N	100	13.9	25	1	\N	255	0	\N	\N	8878	0		\N	17110	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
302	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:19:55	2026-05-03 14:19:56.69	23.6042133	58.53598	52	313	18	20	0	\N	3	10361	10162	42203	\N	\N	\N	14.239	0	0	\N	1	1	\N	36	137	51	\N	\N	1	1.1	0.5	20	1	0	\N	\N	6.659	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1479	18	24	91	56	41	\N	36	\N	\N	\N	13	\N	\N	66	\N	-1	-5	\N	\N	100	13.92	33	1	\N	256	0	\N	\N	8878	0		\N	32260	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
303	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:19:56	2026-05-03 14:19:57.651	23.6042433	58.5359466	51	324	17	20	0	\N	3	10361	10162	42203	\N	\N	\N	14.25	0	0	\N	1	1	\N	57	153	22	\N	\N	1	0.9	0.5	18	1	0	\N	\N	6.659	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1407	18	12	91	55	41	\N	36	\N	\N	\N	13	\N	\N	46	\N	6	2	\N	\N	100	13.92	25	1	\N	257	0	\N	\N	8878	0		\N	33130	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
304	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:20:00	2026-05-03 14:20:02.117	23.6044099	58.53591	49	6	18	20	0	\N	3	10361	10162	42203	\N	\N	\N	14.273	0	0	\N	1	1	\N	-42	19	27	\N	\N	1	0.9	0.5	17	1	0	\N	\N	6.659	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1356	17	15	91	56	41	\N	36	\N	\N	\N	21	\N	\N	64	\N	25	0	\N	\N	100	13.84	40	1	\N	261	0	\N	\N	8878	0		\N	34200	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
305	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:19:58	2026-05-03 14:20:02.117	23.6043266	58.5359166	49	348	17	20	0	\N	3	10361	10162	42203	\N	\N	\N	14.224	0	0	\N	1	1	\N	34	54	26	\N	\N	1	1.1	0.5	17	1	0	\N	\N	6.659	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1367	17	10	91	55	41	\N	36	\N	\N	\N	16	\N	\N	38	\N	18	5	\N	\N	100	13.92	24	1	\N	259	0	\N	\N	8878	0		\N	30480	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
306	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:20:01	2026-05-03 14:20:03.195	23.6044483	58.5359216	48	16	18	20	0	\N	3	10361	10162	42203	\N	\N	\N	14.27	0	0	\N	1	1	\N	-30	40	46	\N	\N	1	1.1	0.5	18	1	0	\N	\N	6.659	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1430	18	21	91	56	41	\N	36	\N	\N	\N	21	\N	\N	71	\N	24	-2	\N	\N	100	13.88	40	1	\N	262	0	\N	\N	8878	0		\N	34850	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
307	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:20:11	2026-05-03 14:20:12.452	23.6048916	58.5361433	50	23	19	18	0	\N	3	10361	10162	42203	\N	\N	\N	14.234	0	0	\N	1	1	\N	-97	-40	59	\N	\N	1	1.2	0.6	18	1	0	\N	\N	6.659	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1787	25	26	90	55	41	\N	36	\N	\N	\N	21	\N	\N	82	\N	12	-1	\N	\N	100	13.86	56	0.96	\N	272	0	\N	\N	8878	0		\N	35020	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
308	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:20:12	2026-05-03 14:20:13.393	23.6049866	58.5361666	49	9	19	17	0	\N	3	10361	10162	42203	\N	\N	\N	14.221	0	0	\N	1	1	\N	-73	-168	41	\N	\N	1	1.2	0.6	18	1	0	\N	\N	6.659	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1462	26	23	90	55	41	\N	36	\N	\N	\N	21	\N	\N	69	\N	6	0	\N	\N	100	13.94	36	0.96	\N	273	0	\N	\N	8878	0		\N	34900	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
309	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:20:16	2026-05-03 14:20:17.672	23.6052733	58.536195	50	359	27	16	0	\N	2	10361	10162	42203	\N	\N	\N	14.269	0	0	\N	1	1	\N	-69	50	63	\N	\N	1	1.3	0.6	27	1	0	\N	\N	6.659	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1481	26	22	90	55	41	\N	36	\N	\N	\N	21	\N	\N	78	\N	18	1	\N	\N	100	13.9	46	0.92	\N	277	0	\N	\N	8878	0		\N	34980	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
310	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:20:20	2026-05-03 14:20:23.532	23.6054949	58.5361649	51	347	30	17	0	\N	2	10361	10162	42203	\N	\N	\N	14.236	0	0	\N	1	1	\N	-82	-16	54	\N	\N	1	1.2	0.6	30	1	0	\N	\N	6.659	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	2230	31	7	90	53	41	\N	36	\N	\N	\N	23	\N	\N	29	\N	37	0	\N	\N	100	13.86	14	1	\N	281	0	\N	\N	8878	0		\N	30670	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
311	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:20:22	2026-05-03 14:20:26.175	23.6056483	58.5361166	51	336	31	18	0	\N	2	2153	10162	42203	\N	\N	\N	14.251	0	0	\N	1	1	\N	-36	-50	29	\N	\N	1	1.2	0.6	31	1	0	\N	\N	6.659	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1828	33	36	90	53	41	\N	36	\N	\N	\N	22	\N	\N	104	\N	5	0	\N	\N	100	13.9	78	1	\N	283	0	\N	\N	8878	0		\N	35010	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
312	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:20:25	2026-05-03 14:20:27.252	23.6058783	58.53598	53	324	32	20	0	\N	2	2153	10162	42203	\N	\N	\N	14.226	0	0	\N	1	1	\N	-16	24	14	\N	\N	1	1.1	0.5	32	1	0	\N	\N	6.659	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1150	28	13	90	53	41	\N	36	\N	\N	\N	13	\N	\N	39	\N	7	3	\N	\N	100	13.9	22	1	\N	286	0	\N	\N	8878	0		\N	24320	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
313	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:20:29	2026-05-03 14:20:31.73	23.6061366	58.5357516	55	330	22	17	0	\N	2	2153	10162	42203	\N	\N	\N	14.294	0	0	\N	1	1	\N	91	-193	32	\N	\N	1	0.9	0.6	22	1	0	\N	\N	6.659	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1266	17	15	91	54	41	\N	36	\N	\N	\N	13	\N	\N	46	\N	8	5	\N	\N	99	13.88	25	1	\N	291	0	\N	\N	8878	0		\N	29240	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
314	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:20:31	2026-05-03 14:20:33.619	23.6062016	58.535675	55	313	15	18	0	\N	2	2153	10162	42203	\N	\N	\N	14.208	0	0	\N	1	1	\N	27	53	171	\N	\N	1	1.2	0.6	15	1	0	\N	\N	6.659	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1024	7	28	91	54	41	\N	36	\N	\N	\N	13	\N	\N	65	\N	0	0	\N	\N	99	13.88	39	1	\N	293	0	\N	\N	8878	0		\N	31930	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
315	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:20:32	2026-05-03 14:20:34.971	23.6062216	58.5356433	56	292	11	18	0	\N	2	2153	10162	42203	\N	\N	\N	14.22	0	0	\N	1	1	\N	-29	-50	12	\N	\N	1	1.2	0.6	11	1	0	\N	\N	6.659	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	953	5	27	91	55	41	\N	36	\N	\N	\N	19	\N	\N	64	\N	6	-5	\N	\N	99	13.9	39	1	\N	294	0	\N	\N	8878	0		\N	29160	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
316	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:20:33	2026-05-03 14:20:36.033	23.6062199	58.53562	56	263	6	16	0	\N	2	2153	10162	42203	\N	\N	\N	14.243	0	0	\N	1	1	\N	-117	-94	-47	\N	\N	1	1	0.6	6	1	0	\N	\N	6.659	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1429	5	41	91	55	41	\N	36	\N	\N	\N	25	\N	\N	101	\N	1	-3	\N	\N	99	13.8	83	1	\N	295	0	\N	\N	8878	0		\N	35210	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
317	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:20:36	2026-05-03 14:20:51.717	23.6061999	58.5355783	57	230	8	17	0	\N	2	2153	10162	42203	\N	\N	\N	14.251	0	0	\N	1	1	\N	-74	49	-14	\N	\N	1	0.9	0.6	8	1	0	\N	\N	6.659	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1196	5	21	91	53	41	\N	36	\N	\N	\N	19	\N	\N	69	\N	24	2	\N	\N	100	13.9	39	1	\N	298	0	\N	\N	8878	0		\N	33110	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
318	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:20:46	2026-05-03 14:20:52.752	23.6061249	58.5354966	59	235	0	16	0	\N	3	2153	10162	42203	\N	\N	\N	13.874	0	0	\N	1	1	\N	-155	61	10	\N	\N	1	1	0.6	0	1	0	\N	\N	6.66	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1460	1	36	92	54	41	\N	36	\N	\N	\N	20	\N	\N	95	\N	-1	-3	\N	\N	99	13.9	74	1	\N	308	0	\N	\N	8878	0		\N	35000	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
319	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:20:56	2026-05-03 14:20:58.372	23.6060633	58.5353933	61	245	5	18	0	\N	3	2213	10162	42203	\N	\N	\N	13.579	0	0	\N	1	1	\N	-52	-35	25	\N	\N	1	0.9	0.6	5	1	0	\N	\N	6.662	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1116	6	25	92	54	41	\N	36	\N	\N	\N	18	\N	\N	67	\N	22	-4	\N	\N	99	13.42	38	1	\N	318	0	\N	\N	8878	0		\N	32220	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
320	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:20:59	2026-05-03 14:21:01.416	23.6060383	58.5353516	60	206	6	19	0	\N	3	2213	10162	42203	\N	\N	\N	13.431	0	0	\N	1	1	\N	16	6	24	\N	\N	1	0.9	0.6	6	1	0	\N	\N	6.662	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	925	6	23	92	54	41	\N	36	\N	\N	\N	13	\N	\N	58	\N	3	-3	\N	\N	99	13.12	35	1	\N	321	0	\N	\N	8878	0		\N	25580	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
321	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:21:00	2026-05-03 14:21:02.57	23.60602	58.5353516	60	170	6	19	0	\N	3	2213	10162	42203	\N	\N	\N	13.27	0	0	\N	1	1	\N	-23	-41	47	\N	\N	1	0.9	0.6	6	1	0	\N	\N	6.662	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	956	6	25	92	54	41	\N	36	\N	\N	\N	13	\N	\N	61	\N	3	-5	\N	\N	99	13.12	36	1	\N	322	0	\N	\N	8878	0		\N	25820	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
322	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:21:03	2026-05-03 14:21:05.955	23.6059599	58.535375	60	141	6	19	0	\N	3	2213	10162	42203	\N	\N	\N	13.493	0	0	\N	1	1	\N	58	-65	31	\N	\N	1	0.9	0.6	6	1	0	\N	\N	6.662	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	984	6	22	92	55	41	\N	36	\N	\N	\N	13	\N	\N	53	\N	2	-1	\N	\N	99	13.18	31	1	\N	325	0	\N	\N	8878	0		\N	24950	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
323	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:21:06	2026-05-03 14:21:09.433	23.6059199	58.53547	62	111	10	17	0	\N	3	2213	10162	42203	\N	\N	\N	13.262	0	0	\N	1	1	\N	74	-92	11	\N	\N	1	0.9	0.6	10	1	0	\N	\N	6.662	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	894	5	25	92	55	41	\N	36	\N	\N	\N	13	\N	\N	66	\N	3	-1	\N	\N	99	12.98	39	1	\N	328	0	\N	\N	8878	0		\N	21510	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
324	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:21:08	2026-05-03 14:21:10.734	23.605935	58.5355216	63	72	9	16	0	\N	3	2213	10162	42203	\N	\N	\N	13.136	0	0	\N	1	1	\N	64	-76	47	\N	\N	1	1.4	0.7	9	1	0	\N	\N	6.662	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	963	4	29	92	55	41	\N	36	\N	\N	\N	13	\N	\N	68	\N	0	-1	\N	\N	99	12.98	39	1	\N	330	0	\N	\N	8878	0		\N	27590	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
325	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:21:07	2026-05-03 14:21:10.734	23.6059183	58.5355033	63	98	11	16	0	\N	3	2213	10162	42203	\N	\N	\N	13.187	0	0	\N	1	1	\N	31	-106	10	\N	\N	1	1.4	0.7	11	1	0	\N	\N	6.662	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	902	4	25	92	55	41	\N	36	\N	\N	\N	13	\N	\N	60	\N	0	-3	\N	\N	99	12.9	34	1	\N	329	0	\N	\N	8878	0		\N	27200	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
326	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:21:09	2026-05-03 14:21:11.57	23.60595	58.5355483	63	45	6	16	0	\N	3	2213	10162	42203	\N	\N	\N	13.109	0	0	\N	0	1	\N	43	-121	10	\N	\N	1	1.4	0.7	6	1	0	\N	\N	6.662	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	963	4	29	92	55	41	\N	36	\N	\N	\N	13	\N	\N	68	\N	0	-1	\N	\N	99	12.98	39	1	\N	330	0	\N	\N	8878	0		\N	27590	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	239	56876787	\N
327	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:21:13	2026-05-03 14:21:15.213	23.6059783	58.535555	65	315	0	16	0	\N	3	2213	10162	42203	\N	\N	\N	14.123	0	0	\N	1	1	\N	-8	-84	8	\N	\N	1	1	0.7	0	1	0	\N	\N	6.662	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	972	0	40	92	56	41	\N	36	\N	\N	\N	13	\N	\N	98	\N	10	-8	\N	\N	99	13.88	65	1	\N	334	0	\N	\N	8878	0		\N	30790	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	239	56876787	\N
328	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:21:23	2026-05-03 14:21:26.051	23.6059783	58.535555	65	315	0	18	0	\N	3	2213	10162	42203	\N	\N	\N	13.259	0	0	\N	1	1	\N	-56	-43	22	\N	\N	1	0.9	0.6	0	1	0	\N	\N	6.665	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1036	1	26	92	55	41	\N	36	\N	\N	\N	13	\N	\N	63	\N	6	-5	\N	\N	99	13.06	39	1	\N	344	0	\N	\N	8878	0		\N	31260	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
329	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:21:25	2026-05-03 14:21:27.131	23.6059783	58.535555	65	315	0	18	0	\N	3	2213	10162	42203	\N	\N	\N	13.177	0	0	\N	0	1	\N	-36	-46	17	\N	\N	1	0.9	0.6	0	1	0	\N	\N	6.665	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1025	0	27	92	55	41	\N	36	\N	\N	\N	13	\N	\N	64	\N	0	-3	\N	\N	99	13	39	1	\N	346	0	\N	\N	8878	0		\N	31710	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	239	56876787	\N
330	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:21:29	2026-05-03 14:21:31.608	23.6059783	58.535555	65	315	0	17	0	\N	3	2213	10162	42203	\N	\N	\N	13.294	0	0	\N	1	1	\N	-77	-36	-3	\N	\N	1	1	0.6	0	1	0	\N	\N	6.666	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1070	1	25	92	56	41	\N	36	\N	\N	\N	13	\N	\N	62	\N	6	-3	\N	\N	99	13.04	38	1	\N	351	0	\N	\N	8878	0		\N	31550	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	239	56876787	\N
331	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:21:33	2026-05-03 14:21:37.971	23.60598	58.5355649	64	353	0	16	0	\N	3	2213	10162	42203	\N	\N	\N	13.078	0	0	\N	0	1	\N	-11	-14	3	\N	\N	1	1	0.7	0	1	0	\N	\N	6.666	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1007	0	26	92	56	41	\N	36	\N	\N	\N	13	\N	\N	63	\N	0	0	\N	\N	99	12.86	38	1	\N	355	0	\N	\N	8878	0		\N	31200	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	239	56876787	\N
332	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:21:43	2026-05-03 14:21:49.77	23.6059916	58.5355616	64	351	0	14	0	\N	3	2213	10162	42203	\N	\N	\N	13.109	0	0	\N	0	1	\N	-43	-11	1	\N	\N	1	1	0.7	0	1	0	\N	\N	6.666	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1106	0	34	92	56	41	\N	36	\N	\N	\N	13	\N	\N	76	\N	9	0	\N	\N	99	12.94	47	1	\N	365	0	\N	\N	8878	0		\N	35200	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
333	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:21:46	2026-05-03 14:21:50.91	23.6059916	58.5355616	64	351	0	16	0	\N	3	2213	10162	42203	\N	\N	\N	13.44	0	0	\N	1	1	\N	-39	-7	4	\N	\N	1	1	0.7	0	1	0	\N	\N	6.666	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	941	0	30	92	56	41	\N	36	\N	\N	\N	13	\N	\N	70	\N	7	0	\N	\N	99	13.18	42	1	\N	368	0	\N	\N	8878	0		\N	30930	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	239	56876787	\N
334	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:21:56	2026-05-03 14:21:58.128	23.6059916	58.5355616	64	351	0	14	0	\N	3	2213	10162	42203	\N	\N	\N	13.259	0	0	\N	1	1	\N	-69	-40	3	\N	\N	1	1	0.7	0	1	0	\N	\N	6.669	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	1090	0	28	92	56	41	\N	36	\N	\N	\N	13	\N	\N	67	\N	-4	-5	\N	\N	99	13.12	38	1	\N	378	0	\N	\N	8878	0		\N	34310	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
335	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:22:06	2026-05-03 14:22:08.808	23.6059749	58.5355499	62	217	0	15	0	\N	3	2213	10162	42203	\N	\N	\N	14.196	0	0	\N	1	1	\N	-47	-16	-6	\N	\N	1	1	0.7	0	1	0	\N	\N	6.671	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	868	0	24	92	56	41	\N	36	\N	\N	\N	14	\N	\N	61	\N	0	0	\N	\N	99	13.88	35	1	\N	388	0	\N	\N	8878	0		\N	20320	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
336	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:22:16	2026-05-03 14:22:18.352	23.6059749	58.5355499	62	200	5	14	0	\N	3	2213	10162	42203	\N	\N	\N	14.183	0	0	\N	1	1	\N	-50	-23	1	\N	\N	1	1	0.7	5	1	0	\N	\N	6.674	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	841	0	23	93	57	41	\N	36	\N	\N	\N	13	\N	\N	60	\N	1	-3	\N	\N	99	13.84	34	1	\N	398	0	\N	\N	8878	0		\N	18570	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
337	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:22:26	2026-05-03 14:22:28.13	23.6059316	58.53553	60	206	0	16	0	\N	3	2213	10162	42203	\N	\N	\N	14.199	0	0	\N	1	1	\N	-47	-8	5	\N	\N	1	1	0.7	0	1	0	\N	\N	6.676	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	857	0	24	92	57	41	\N	36	\N	\N	\N	13	\N	\N	60	\N	0	3	\N	\N	99	13.86	34	1	\N	408	0	\N	\N	8878	0		\N	18840	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
338	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:22:32	2026-05-03 14:22:33.654	23.6059316	58.53553	60	206	0	16	0	\N	3	2213	10162	42203	\N	\N	\N	14.198	0	0	\N	1	0	\N	-58	-12	2	\N	\N	1	1	0.7	0	0	0	\N	\N	6.677	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	LS5A3AKR0SA963276	845	0	23	92	57	41	\N	36	\N	\N	\N	13	\N	\N	60	\N	0	3	\N	\N	99	13.86	34	1	\N	414	0	\N	\N	8878	0		\N	18950	\N	\N	\N	\N	16204	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	240	56876787	\N
340	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:24:06	2026-05-03 14:24:13.054	23.6059316	58.53553	61	206	0	13	0	\N	3	2213	10162	42203	\N	\N	\N	12.891	0	0	\N	0	0	\N	-43	-27	-10	\N	\N	1	1.1	0.7	0	0	0	\N	\N	6.686	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	250	56876787	{"io_raw_250": 0}
341	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:24:55.01	2026-05-03 14:24:58.348	23.6058966	58.5354516	60	234	0	15	0	\N	3	2213	10162	42203	\N	\N	\N	12.823	0	0	\N	0	1	\N	-35	-23	-14	\N	\N	1	1	0.6	0	1	0	\N	\N	6.686	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	240	56876787	\N
342	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:24:55	2026-05-03 14:24:58.348	23.6058966	58.5354516	60	234	0	15	0	\N	3	2213	10162	42203	\N	\N	\N	12.798	0	0	\N	0	0	\N	-39	-23	-14	\N	\N	1	1	0.6	0	1	0	\N	\N	6.686	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
343	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:25:06	2026-05-03 14:25:07.991	23.6058966	58.5354516	60	234	0	15	0	\N	3	2213	10162	42203	\N	\N	\N	12.909	0	0	\N	0	1	\N	-35	-23	-14	\N	\N	1	0.9	0.6	0	1	0	\N	\N	6.686	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
344	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:25:16	2026-05-03 14:25:17.745	23.6058966	58.5354516	60	234	0	15	0	\N	3	2213	10162	42203	\N	\N	\N	12.949	0	0	\N	0	1	\N	-37	-34	20	\N	\N	1	1	0.6	0	1	0	\N	\N	6.686	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
345	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:25:26	2026-05-03 14:25:27.43	23.6058966	58.5354516	60	234	0	16	0	\N	3	2213	10162	42203	\N	\N	\N	12.969	0	0	\N	0	1	\N	-39	-23	-14	\N	\N	1	1	0.6	0	1	0	\N	\N	6.686	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
346	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:25:36	2026-05-03 14:25:37.326	23.6058966	58.5354516	60	234	0	16	0	\N	3	2213	10162	42203	\N	\N	\N	12.989	0	0	\N	0	1	\N	-35	-27	-10	\N	\N	1	0.9	0.6	0	1	0	\N	\N	6.686	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
347	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:25:46	2026-05-03 14:25:48.507	23.6058966	58.5354516	60	234	0	16	0	\N	3	2213	10162	42203	\N	\N	\N	13.005	0	0	\N	0	1	\N	-39	-19	-14	\N	\N	1	0.9	0.6	0	1	0	\N	\N	6.686	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
348	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:25:55	2026-05-03 14:25:57.406	23.6058966	58.5354516	60	234	0	16	0	\N	3	2213	10162	42203	\N	\N	\N	13.002	0	0	\N	0	1	\N	-35	-23	-14	\N	\N	1	0.9	0.6	0	1	0	\N	\N	6.686	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
349	2026-05-03 14:27:09.035494	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:25:58	2026-05-03 14:26:00.069	23.6058966	58.5354516	60	234	0	16	0	\N	3	2213	10162	42203	\N	\N	\N	12.901	0	0	\N	0	0	\N	-40	-23	-18	\N	\N	1	0.9	0.6	0	0	0	\N	\N	6.686	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	240	56876787	\N
350	2026-05-03 14:31:10.276485	teltonika_fmb003	350424067190320	codec8e	2026-05-03 14:30:59	2026-05-03 14:31:10.218	23.6058966	58.5354516	60	234	0	15	0	\N	3	2213	10162	42203	\N	\N	\N	12.997	0	0	\N	0	0	\N	-43	-23	-14	\N	\N	1	1.4	0.7	0	0	0	\N	\N	6.686	99.99	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	0	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	89968036200	\N	\N	\N	\N	\N	0	56876787	\N
\.


--
-- Data for Name: trips; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.trips (id, uuid, vehicle_id, driver_id, user_id, start_timestamp, end_timestamp, start_latitude, start_longitude, end_latitude, end_longitude, start_address, end_address, distance_m, duration_seconds, max_speed_kmh, avg_speed_kmh, idle_time_seconds, overspeed_count, harsh_brake_count, harsh_accel_count, fuel_consumed_l, start_odometer_m, end_odometer_m, trip_type, status, notes, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: user_sessions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.user_sessions (id, user_id, token_hash, refresh_token, ip_address, user_agent, expires_at, created_at) FROM stdin;
\.


--
-- Data for Name: user_subscriptions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.user_subscriptions (id, user_id, plan_id, billing_cycle, start_date, end_date, status, payment_method, last_billed_at, next_billing_at, amount_paid, notes, created_at, updated_at, license_key, license_expires_at, renewed_at, renewal_count, payment_id, assigned_by, is_test_mode) FROM stdin;
1	1	4	monthly	2026-05-03	2026-06-03	active	bank_transfer	2026-05-03 17:09:35.236163	2026-06-03 17:09:35.236163	599.99	paynet aa gya hai\n	2026-05-03 22:39:35.242855	2026-05-03 22:39:35.242855	FIQ-4C25381B-14	2026-06-03 17:09:35.236163	\N	0	1	\N	f
\.


--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.users (id, uuid, email, password_hash, first_name, last_name, phone, avatar_url, role_id, is_admin, is_active, email_verified, last_login_at, password_reset_token, password_reset_expires, timezone, language, notification_prefs, created_by, created_at, updated_at, deleted_at, country) FROM stdin;
1	2559a544-9ab2-4d21-92e4-eec9bc39aa64	john.smith@fleettest.com	$2a$10$1ODP.XDVw9xNsavHFqJzZO8DYZ4uSdKnnpa8k90WUK7G3sldg/Swy	John	Smith	6366782131		6	f	t	f	2026-05-03 17:08:46.987655		\N	Asia/Kolkata	en	\N	1	2026-05-03 22:38:06.448911	2026-05-03 22:38:46.995634	\N	IN
\.


--
-- Data for Name: vehicle_group_assignments; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.vehicle_group_assignments (id, vehicle_group_id, vehicle_id, assigned_at) FROM stdin;
\.


--
-- Data for Name: vehicle_groups; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.vehicle_groups (id, uuid, user_id, name, description, is_system, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: vehicle_last_positions; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.vehicle_last_positions (vehicle_id, imei, latitude, longitude, altitude_m, angle_deg, speed_kmh, ignition, movement, gsm_signal, external_voltage_mv, battery_voltage_mv, odometer_m, satellites, address, "timestamp", updated_at) FROM stdin;
1	350424067190320	23.6058966	58.5354516	60	234	0	f	f	3	12997	0	0	15		2026-05-03 14:30:59	2026-05-03 17:12:15.790482
\.


--
-- Data for Name: vehicles; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.vehicles (id, uuid, user_id, device_id, vendor_id, name, registration_number, vin, make, model, year, color, fuel_type, vehicle_type, capacity_kg, seating_capacity, purchase_date, purchase_price, insurance_number, insurance_expiry, registration_expiry, odometer_m, status, avatar_url, notes, created_at, updated_at, deleted_at, imei) FROM stdin;
1	d5f74f9f-0b5d-45dd-812d-357b495ef566	1	1	\N	toki bhai car	OM-ABC-1234	LS5A3AKR0SA963276	mg	hector	2020	white	petrol	car	0.00	0	2024-05-30	0.00	4567899	2027-05-21	2026-05-29	15800000	active			2026-05-03 22:41:40.572604	2026-05-03 17:12:16.839023	\N	350424067190320
\.


--
-- Data for Name: vendors; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.vendors (id, name, contact_person, email, phone, address, city, state, country, postal_code, vendor_type, notes, is_active, created_by, created_at, updated_at) FROM stdin;
\.


--
-- Name: ai_insights_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.ai_insights_id_seq', 1, false);


--
-- Name: alert_notifications_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.alert_notifications_id_seq', 1, false);


--
-- Name: alert_rules_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.alert_rules_id_seq', 1, false);


--
-- Name: audit_logs_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.audit_logs_id_seq', 1, false);


--
-- Name: devices_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.devices_id_seq', 1, true);


--
-- Name: documents_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.documents_id_seq', 1, false);


--
-- Name: driver_performance_scores_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.driver_performance_scores_id_seq', 1, false);


--
-- Name: driver_vehicle_assignments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.driver_vehicle_assignments_id_seq', 1, true);


--
-- Name: drivers_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.drivers_id_seq', 1, true);


--
-- Name: expense_categories_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.expense_categories_id_seq', 1, false);


--
-- Name: expenses_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.expenses_id_seq', 1, false);


--
-- Name: geofence_events_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.geofence_events_id_seq', 1, false);


--
-- Name: geofence_vehicle_assignments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.geofence_vehicle_assignments_id_seq', 1, false);


--
-- Name: geofences_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.geofences_id_seq', 1, false);


--
-- Name: maintenance_records_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.maintenance_records_id_seq', 1, false);


--
-- Name: maintenance_schedules_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.maintenance_schedules_id_seq', 1, false);


--
-- Name: maintenance_types_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.maintenance_types_id_seq', 1, false);


--
-- Name: permissions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.permissions_id_seq', 1, false);


--
-- Name: report_history_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.report_history_id_seq', 1, false);


--
-- Name: roles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.roles_id_seq', 6, true);


--
-- Name: saved_reports_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.saved_reports_id_seq', 1, false);


--
-- Name: subscription_payments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.subscription_payments_id_seq', 1, true);


--
-- Name: subscription_plans_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.subscription_plans_id_seq', 4, true);


--
-- Name: support_ticket_replies_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.support_ticket_replies_id_seq', 1, false);


--
-- Name: support_tickets_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.support_tickets_id_seq', 1, false);


--
-- Name: telemetry_data_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.telemetry_data_id_seq', 350, true);


--
-- Name: trips_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.trips_id_seq', 1, false);


--
-- Name: user_sessions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.user_sessions_id_seq', 1, false);


--
-- Name: user_subscriptions_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.user_subscriptions_id_seq', 1, true);


--
-- Name: users_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.users_id_seq', 1, true);


--
-- Name: vehicle_group_assignments_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.vehicle_group_assignments_id_seq', 1, false);


--
-- Name: vehicle_groups_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.vehicle_groups_id_seq', 1, false);


--
-- Name: vehicles_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.vehicles_id_seq', 1, true);


--
-- Name: vendors_id_seq; Type: SEQUENCE SET; Schema: public; Owner: postgres
--

SELECT pg_catalog.setval('public.vendors_id_seq', 1, false);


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

\unrestrict fPMKd3Xjlan27iEhkW8eeP30BeXhJrqJ2cfTSlb9LTsCv4Qh6hBquOc2kg3qbcw

