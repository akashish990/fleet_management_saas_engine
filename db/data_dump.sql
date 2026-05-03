--
-- PostgreSQL database dump
--

\restrict 5VmWrCZiCsh7jg0zskqKUqlsoAqZtN7zFxsBSqv2Ki7Q4mSlK9Sr17DM1qKTy8x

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
-- Data for Name: roles; Type: TABLE DATA; Schema: public; Owner: -
--

SET SESSION AUTHORIZATION DEFAULT;

ALTER TABLE public.roles DISABLE TRIGGER ALL;

COPY public.roles (id, name, display_name, description, is_system, created_at, updated_at) FROM stdin;
1	fleet_manager	Fleet Manager	Full fleet operations access, no admin panel	f	2026-05-02 23:09:17.475	2026-05-02 23:09:17.475
\.


ALTER TABLE public.roles ENABLE TRIGGER ALL;

--
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: -
--

ALTER TABLE public.users DISABLE TRIGGER ALL;

COPY public.users (id, uuid, email, password_hash, first_name, last_name, phone, avatar_url, role_id, is_admin, is_active, email_verified, last_login_at, password_reset_token, password_reset_expires, timezone, language, notification_prefs, created_by, created_at, updated_at, deleted_at) FROM stdin;
1	6dca142e-cb3a-41bc-935e-f3339948aaba	admin@fleetiq.com	$2a$12$LntYUIWHAGnoIsacUe8Hf.r0zU12UGTqo8JIsBFcZ/f7UEObvICM2	System	Admin	\N	\N	\N	t	t	t	2026-05-02 21:30:08.695	\N	\N	UTC	en	\N	\N	\N	2026-05-02 21:30:08.695	\N
2	291dea30-dae1-443a-9363-ec65e4a0b657	john.smith@fleettest.com	$2a$10$CEil94uVDmvmYkgSRYk/5.COm8W2KAUex0CtbUROsPIJuJo84QDrS	John	Smith	6366782131		1	f	t	f	2026-05-02 23:11:33.429		\N	UTC	en	\N	1	2026-05-02 23:10:07.903	2026-05-02 23:11:33.432	\N
\.


ALTER TABLE public.users ENABLE TRIGGER ALL;

--
-- Data for Name: devices; Type: TABLE DATA; Schema: public; Owner: -
--

ALTER TABLE public.devices DISABLE TRIGGER ALL;

COPY public.devices (id, imei, codec, name, model, firmware_version, sim_number, is_active, last_seen_at, assigned_user_id, created_at, updated_at) FROM stdin;
1	350424067190320	codec8e	Teltonika	fmb003		8285321104	t	\N	\N	2026-05-02 23:08:28.370588	2026-05-02 23:13:51.669963
\.


ALTER TABLE public.devices ENABLE TRIGGER ALL;

--
-- Data for Name: drivers; Type: TABLE DATA; Schema: public; Owner: -
--

ALTER TABLE public.drivers DISABLE TRIGGER ALL;

COPY public.drivers (id, uuid, user_id, first_name, last_name, email, phone, avatar_url, license_number, license_type, license_expiry, date_of_birth, address, city, state, country, ibutton_id, rfid_tag, employee_id, joining_date, status, performance_score, notes, created_at, updated_at, deleted_at) FROM stdin;
1	3206b9b5-adb1-44ed-8904-61209a48a956	2	Loki car	shmarma	AKASHISH990@GMAIL.COM	08285321104		OM-LIC-789456	B	2026-05-29	\N	426 NEAR SARWAT FATAK SUBHASH NAGAR ,SARWAT						1562	\N	active	0.00		2026-05-02 23:15:00.269198	2026-05-02 23:15:00.269198	\N
\.


ALTER TABLE public.drivers ENABLE TRIGGER ALL;

--
-- Data for Name: vendors; Type: TABLE DATA; Schema: public; Owner: -
--

ALTER TABLE public.vendors DISABLE TRIGGER ALL;

COPY public.vendors (id, name, contact_person, email, phone, address, city, state, country, postal_code, vendor_type, notes, is_active, created_by, created_at, updated_at) FROM stdin;
\.


ALTER TABLE public.vendors ENABLE TRIGGER ALL;

--
-- Data for Name: vehicles; Type: TABLE DATA; Schema: public; Owner: -
--

ALTER TABLE public.vehicles DISABLE TRIGGER ALL;

COPY public.vehicles (id, uuid, user_id, device_id, vendor_id, name, registration_number, vin, make, model, year, color, fuel_type, vehicle_type, capacity_kg, seating_capacity, purchase_date, purchase_price, insurance_number, insurance_expiry, registration_expiry, odometer_m, status, avatar_url, notes, created_at, updated_at, deleted_at, imei) FROM stdin;
1	40b1789c-5dc9-4969-8ce5-6e3f4dc1d3cd	2	1	\N	Loki car	OM-ABC-1234	LS5A3AKR0SA963276	mg	hector	2020	white	petrol	car	0.00	0	2025-03-28	0.00	4567899	2026-05-29	2026-05-29	15700000	active			2026-05-02 23:13:20.523056	2026-05-02 23:40:06.112074	\N	350424067190320
\.


ALTER TABLE public.vehicles ENABLE TRIGGER ALL;

--
-- Data for Name: ai_insights; Type: TABLE DATA; Schema: public; Owner: -
--

ALTER TABLE public.ai_insights DISABLE TRIGGER ALL;

COPY public.ai_insights (id, user_id, vehicle_id, driver_id, insight_type, title, description, severity, recommendation, is_dismissed, expires_at, metadata, created_at) FROM stdin;
\.


ALTER TABLE public.ai_insights ENABLE TRIGGER ALL;

--
-- Data for Name: geofences; Type: TABLE DATA; Schema: public; Owner: -
--

ALTER TABLE public.geofences DISABLE TRIGGER ALL;

COPY public.geofences (id, uuid, user_id, name, description, shape_type, center_lat, center_lng, radius_m, coordinates, color, is_active, created_at, updated_at, deleted_at) FROM stdin;
\.


ALTER TABLE public.geofences ENABLE TRIGGER ALL;

--
-- Data for Name: alert_rules; Type: TABLE DATA; Schema: public; Owner: -
--

ALTER TABLE public.alert_rules DISABLE TRIGGER ALL;

COPY public.alert_rules (id, user_id, name, alert_type, threshold_value, threshold_unit, vehicle_ids, geofence_id, notify_email, notify_sms, notify_push, notification_emails, cooldown_minutes, is_active, created_at, updated_at) FROM stdin;
\.


ALTER TABLE public.alert_rules ENABLE TRIGGER ALL;

--
-- Data for Name: alert_notifications; Type: TABLE DATA; Schema: public; Owner: -
--

ALTER TABLE public.alert_notifications DISABLE TRIGGER ALL;

COPY public.alert_notifications (id, alert_rule_id, vehicle_id, driver_id, alert_type, severity, title, message, latitude, longitude, value, unit, is_read, acknowledged_at, acknowledged_by, triggered_at, created_at) FROM stdin;
\.


ALTER TABLE public.alert_notifications ENABLE TRIGGER ALL;

--
-- Data for Name: audit_logs; Type: TABLE DATA; Schema: public; Owner: -
--

ALTER TABLE public.audit_logs DISABLE TRIGGER ALL;

COPY public.audit_logs (id, user_id, action, entity_type, entity_id, old_values, new_values, ip_address, user_agent, created_at) FROM stdin;
\.


ALTER TABLE public.audit_logs ENABLE TRIGGER ALL;

--
-- Data for Name: documents; Type: TABLE DATA; Schema: public; Owner: -
--

ALTER TABLE public.documents DISABLE TRIGGER ALL;

COPY public.documents (id, user_id, entity_type, entity_id, document_type, name, file_url, file_size_bytes, mime_type, issue_date, expiry_date, document_number, notes, is_active, created_at, updated_at) FROM stdin;
\.


ALTER TABLE public.documents ENABLE TRIGGER ALL;

--
-- Data for Name: driver_performance_scores; Type: TABLE DATA; Schema: public; Owner: -
--

ALTER TABLE public.driver_performance_scores DISABLE TRIGGER ALL;

COPY public.driver_performance_scores (id, driver_id, vehicle_id, period_start, period_end, period_type, total_trips, total_distance_m, total_duration_s, overspeed_count, harsh_brake_count, harsh_accel_count, idle_time_s, fuel_consumed_l, safety_score, efficiency_score, overall_score, rank, created_at) FROM stdin;
\.


ALTER TABLE public.driver_performance_scores ENABLE TRIGGER ALL;

--
-- Data for Name: driver_vehicle_assignments; Type: TABLE DATA; Schema: public; Owner: -
--

ALTER TABLE public.driver_vehicle_assignments DISABLE TRIGGER ALL;

COPY public.driver_vehicle_assignments (id, driver_id, vehicle_id, assigned_at, unassigned_at, is_active, created_by) FROM stdin;
\.


ALTER TABLE public.driver_vehicle_assignments ENABLE TRIGGER ALL;

--
-- Data for Name: expense_categories; Type: TABLE DATA; Schema: public; Owner: -
--

ALTER TABLE public.expense_categories DISABLE TRIGGER ALL;

COPY public.expense_categories (id, name, icon, color, is_active) FROM stdin;
\.


ALTER TABLE public.expense_categories ENABLE TRIGGER ALL;

--
-- Data for Name: expenses; Type: TABLE DATA; Schema: public; Owner: -
--

ALTER TABLE public.expenses DISABLE TRIGGER ALL;

COPY public.expenses (id, user_id, vehicle_id, driver_id, vendor_id, category_id, title, description, amount, currency, expense_date, payment_method, receipt_url, attachment_urls, is_approved, approved_by, approved_at, notes, created_at, updated_at) FROM stdin;
\.


ALTER TABLE public.expenses ENABLE TRIGGER ALL;

--
-- Data for Name: geofence_events; Type: TABLE DATA; Schema: public; Owner: -
--

ALTER TABLE public.geofence_events DISABLE TRIGGER ALL;

COPY public.geofence_events (id, geofence_id, vehicle_id, event_type, latitude, longitude, "timestamp", created_at) FROM stdin;
\.


ALTER TABLE public.geofence_events ENABLE TRIGGER ALL;

--
-- Data for Name: geofence_vehicle_assignments; Type: TABLE DATA; Schema: public; Owner: -
--

ALTER TABLE public.geofence_vehicle_assignments DISABLE TRIGGER ALL;

COPY public.geofence_vehicle_assignments (id, geofence_id, vehicle_id, alert_on_enter, alert_on_exit, assigned_at) FROM stdin;
\.


ALTER TABLE public.geofence_vehicle_assignments ENABLE TRIGGER ALL;

--
-- Data for Name: maintenance_types; Type: TABLE DATA; Schema: public; Owner: -
--

ALTER TABLE public.maintenance_types DISABLE TRIGGER ALL;

COPY public.maintenance_types (id, name, description, is_active) FROM stdin;
\.


ALTER TABLE public.maintenance_types ENABLE TRIGGER ALL;

--
-- Data for Name: maintenance_records; Type: TABLE DATA; Schema: public; Owner: -
--

ALTER TABLE public.maintenance_records DISABLE TRIGGER ALL;

COPY public.maintenance_records (id, vehicle_id, maintenance_type_id, vendor_id, title, description, service_date, next_service_date, next_service_odometer_m, odometer_at_service, cost, currency, invoice_number, performed_by, status, notes, attachment_urls, created_by, created_at, updated_at) FROM stdin;
\.


ALTER TABLE public.maintenance_records ENABLE TRIGGER ALL;

--
-- Data for Name: maintenance_schedules; Type: TABLE DATA; Schema: public; Owner: -
--

ALTER TABLE public.maintenance_schedules DISABLE TRIGGER ALL;

COPY public.maintenance_schedules (id, vehicle_id, maintenance_type_id, title, interval_days, interval_km, last_service_date, last_service_odometer_m, next_due_date, next_due_odometer_m, alert_days_before, alert_km_before, is_active, created_at, updated_at) FROM stdin;
\.


ALTER TABLE public.maintenance_schedules ENABLE TRIGGER ALL;

--
-- Data for Name: permissions; Type: TABLE DATA; Schema: public; Owner: -
--

ALTER TABLE public.permissions DISABLE TRIGGER ALL;

COPY public.permissions (id, module, action, description) FROM stdin;
\.


ALTER TABLE public.permissions ENABLE TRIGGER ALL;

--
-- Data for Name: report_history; Type: TABLE DATA; Schema: public; Owner: -
--

ALTER TABLE public.report_history DISABLE TRIGGER ALL;

COPY public.report_history (id, user_id, report_type, generated_at, parameters, row_count) FROM stdin;
\.


ALTER TABLE public.report_history ENABLE TRIGGER ALL;

--
-- Data for Name: role_permissions; Type: TABLE DATA; Schema: public; Owner: -
--

ALTER TABLE public.role_permissions DISABLE TRIGGER ALL;

COPY public.role_permissions (role_id, permission_id) FROM stdin;
\.


ALTER TABLE public.role_permissions ENABLE TRIGGER ALL;

--
-- Data for Name: saved_reports; Type: TABLE DATA; Schema: public; Owner: -
--

ALTER TABLE public.saved_reports DISABLE TRIGGER ALL;

COPY public.saved_reports (id, user_id, name, report_type, parameters, schedule_cron, delivery_emails, last_run_at, is_active, created_at, updated_at) FROM stdin;
\.


ALTER TABLE public.saved_reports ENABLE TRIGGER ALL;

--
-- Data for Name: subscription_plans; Type: TABLE DATA; Schema: public; Owner: -
--

ALTER TABLE public.subscription_plans DISABLE TRIGGER ALL;

COPY public.subscription_plans (id, name, description, price_monthly, price_yearly, currency, max_vehicles, max_users, max_drivers, features, is_active, created_at, updated_at) FROM stdin;
1	Starter	Perfect for small fleets	29.99	299.99	USD	5	2	10	["live_tracking", "basic_reports", "alerts", "geofence"]	t	2026-05-02 23:11:35.46	2026-05-02 23:11:35.46
2	Professional	For growing businesses	99.99	999.99	USD	25	10	50	["live_tracking", "advanced_reports", "alerts", "geofence", "ai_insights", "maintenance", "expenses"]	t	2026-05-02 23:11:35.46	2026-05-02 23:11:35.46
3	Enterprise	Full-featured fleet management	299.99	2999.99	USD	100	50	200	["live_tracking", "advanced_reports", "alerts", "geofence", "ai_insights", "maintenance", "expenses", "api_access", "white_label", "dedicated_support"]	t	2026-05-02 23:11:35.46	2026-05-02 23:11:35.46
4	Unlimited	No limits	599.99	5999.99	USD	-1	-1	-1	["everything"]	t	2026-05-02 23:11:35.46	2026-05-02 23:11:35.46
\.


ALTER TABLE public.subscription_plans ENABLE TRIGGER ALL;

--
-- Data for Name: subscription_payments; Type: TABLE DATA; Schema: public; Owner: -
--

ALTER TABLE public.subscription_payments DISABLE TRIGGER ALL;

COPY public.subscription_payments (id, user_id, plan_id, subscription_id, amount, currency, billing_cycle, payment_method, transaction_id, reference_number, receipt_url, payment_date, notes, status, confirmed_by, confirmed_at, rejection_reason, created_at, updated_at) FROM stdin;
1	2	4	\N	599.99	USD	monthly	bank_transfer	Txvvbn567888	\N		2026-05-02 00:00:00	payment done	confirmed	1	2026-05-02 23:12:02.683	\N	2026-05-02 23:11:51.374	2026-05-02 23:12:02.683
\.


ALTER TABLE public.subscription_payments ENABLE TRIGGER ALL;

--
-- Data for Name: support_tickets; Type: TABLE DATA; Schema: public; Owner: -
--

ALTER TABLE public.support_tickets DISABLE TRIGGER ALL;

COPY public.support_tickets (id, uuid, user_id, assigned_to, subject, description, category, priority, status, resolution, resolved_at, attachment_urls, created_at, updated_at) FROM stdin;
\.


ALTER TABLE public.support_tickets ENABLE TRIGGER ALL;

--
-- Data for Name: support_ticket_replies; Type: TABLE DATA; Schema: public; Owner: -
--

ALTER TABLE public.support_ticket_replies DISABLE TRIGGER ALL;

COPY public.support_ticket_replies (id, ticket_id, user_id, message, is_internal, attachments, created_at) FROM stdin;
\.


ALTER TABLE public.support_ticket_replies ENABLE TRIGGER ALL;

--
-- Data for Name: telemetry_data; Type: TABLE DATA; Schema: public; Owner: -
--

ALTER TABLE public.telemetry_data DISABLE TRIGGER ALL;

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


ALTER TABLE public.telemetry_data ENABLE TRIGGER ALL;

--
-- Data for Name: trips; Type: TABLE DATA; Schema: public; Owner: -
--

ALTER TABLE public.trips DISABLE TRIGGER ALL;

COPY public.trips (id, uuid, vehicle_id, driver_id, user_id, start_timestamp, end_timestamp, start_latitude, start_longitude, end_latitude, end_longitude, start_address, end_address, distance_m, duration_seconds, max_speed_kmh, avg_speed_kmh, idle_time_seconds, overspeed_count, harsh_brake_count, harsh_accel_count, fuel_consumed_l, start_odometer_m, end_odometer_m, trip_type, status, notes, created_at, updated_at) FROM stdin;
\.


ALTER TABLE public.trips ENABLE TRIGGER ALL;

--
-- Data for Name: user_sessions; Type: TABLE DATA; Schema: public; Owner: -
--

ALTER TABLE public.user_sessions DISABLE TRIGGER ALL;

COPY public.user_sessions (id, user_id, token_hash, refresh_token, ip_address, user_agent, expires_at, created_at) FROM stdin;
\.


ALTER TABLE public.user_sessions ENABLE TRIGGER ALL;

--
-- Data for Name: user_subscriptions; Type: TABLE DATA; Schema: public; Owner: -
--

ALTER TABLE public.user_subscriptions DISABLE TRIGGER ALL;

COPY public.user_subscriptions (id, user_id, plan_id, billing_cycle, start_date, end_date, status, payment_method, last_billed_at, next_billing_at, amount_paid, notes, created_at, updated_at, license_key, license_expires_at, renewed_at, renewal_count, payment_id, assigned_by, is_test_mode) FROM stdin;
1	2	4	monthly	2026-05-02	2026-06-02	active	bank_transfer	2026-05-02 23:12:02.683	2026-06-02 23:12:02.683	599.99	done	2026-05-02 23:12:02.689	2026-05-02 23:12:02.689	FIQ-5902C715-24	2026-06-02 23:12:02.683	\N	0	1	\N	f
\.


ALTER TABLE public.user_subscriptions ENABLE TRIGGER ALL;

--
-- Data for Name: vehicle_group_assignments; Type: TABLE DATA; Schema: public; Owner: -
--

ALTER TABLE public.vehicle_group_assignments DISABLE TRIGGER ALL;

COPY public.vehicle_group_assignments (id, vehicle_group_id, vehicle_id, assigned_at) FROM stdin;
\.


ALTER TABLE public.vehicle_group_assignments ENABLE TRIGGER ALL;

--
-- Data for Name: vehicle_groups; Type: TABLE DATA; Schema: public; Owner: -
--

ALTER TABLE public.vehicle_groups DISABLE TRIGGER ALL;

COPY public.vehicle_groups (id, uuid, user_id, name, description, is_system, created_at, updated_at, deleted_at) FROM stdin;
\.


ALTER TABLE public.vehicle_groups ENABLE TRIGGER ALL;

--
-- Data for Name: vehicle_last_positions; Type: TABLE DATA; Schema: public; Owner: -
--

ALTER TABLE public.vehicle_last_positions DISABLE TRIGGER ALL;

COPY public.vehicle_last_positions (vehicle_id, imei, latitude, longitude, altitude_m, angle_deg, speed_kmh, ignition, movement, gsm_signal, external_voltage_mv, battery_voltage_mv, odometer_m, satellites, address, "timestamp", updated_at) FROM stdin;
1	350424067190320	23.6059199	58.5355583	0	0	0	f	f	3	12970	0	0	0	\N	2026-05-03 00:38:05	2026-05-03 00:38:09.477553
\.


ALTER TABLE public.vehicle_last_positions ENABLE TRIGGER ALL;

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
-- PostgreSQL database dump complete
--

\unrestrict 5VmWrCZiCsh7jg0zskqKUqlsoAqZtN7zFxsBSqv2Ki7Q4mSlK9Sr17DM1qKTy8x

