--
-- PostgreSQL database dump
--

\restrict 6iH5NGZGgY9hflMpJEEsO6CqxCKh7D9GEPbnBOGCnZYYVNGSBmhtaJCFWVFrBdJ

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
-- Data for Name: users; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.users (id, uuid, email, password_hash, first_name, last_name, phone, avatar_url, role_id, is_admin, is_active, email_verified, last_login_at, password_reset_token, password_reset_expires, timezone, language, notification_prefs, created_by, created_at, updated_at, deleted_at, country) FROM stdin;
1	2559a544-9ab2-4d21-92e4-eec9bc39aa64	john.smith@fleettest.com	$2a$10$1ODP.XDVw9xNsavHFqJzZO8DYZ4uSdKnnpa8k90WUK7G3sldg/Swy	John	Smith	6366782131		6	f	t	f	2026-05-03 17:08:46.987655		\N	Asia/Kolkata	en	\N	1	2026-05-03 22:38:06.448911	2026-05-03 22:38:46.995634	\N	IN
\.


--
-- Data for Name: devices; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.devices (id, imei, codec, name, model, firmware_version, sim_number, is_active, last_seen_at, assigned_user_id, created_at, updated_at) FROM stdin;
1	350424067190320	codec8e	Teltonika	fmb003		8285321104	t	\N	\N	2026-05-03 22:35:56.469421	2026-05-03 22:35:56.469421
\.


--
-- Data for Name: drivers; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.drivers (id, uuid, user_id, first_name, last_name, email, phone, avatar_url, license_number, license_type, license_expiry, date_of_birth, address, city, state, country, ibutton_id, rfid_tag, employee_id, joining_date, status, performance_score, notes, created_at, updated_at, deleted_at) FROM stdin;
1	7d1bda6b-d1c7-42fb-b6fd-6ae25f45ea37	1	ashish	kumar	AKASHISH990@GMAIL.COM	08285321104		765544	A	2027-05-28	\N	426 NEAR SARWAT FATAK SUBHASH NAGAR ,SARWAT						1562	\N	active	0.00		2026-05-03 22:42:59.841974	2026-05-03 17:13:19.029154	\N
\.


--
-- Data for Name: vendors; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.vendors (id, name, contact_person, email, phone, address, city, state, country, postal_code, vendor_type, notes, is_active, created_by, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: vehicles; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.vehicles (id, uuid, user_id, device_id, vendor_id, name, registration_number, vin, make, model, year, color, fuel_type, vehicle_type, capacity_kg, seating_capacity, purchase_date, purchase_price, insurance_number, insurance_expiry, registration_expiry, odometer_m, status, avatar_url, notes, created_at, updated_at, deleted_at, imei) FROM stdin;
1	d5f74f9f-0b5d-45dd-812d-357b495ef566	1	1	\N	toki bhai car	OM-ABC-1234	LS5A3AKR0SA963276	mg	hector	2020	white	petrol	car	0.00	0	2024-05-30	0.00	4567899	2027-05-21	2026-05-29	15800000	active			2026-05-03 22:41:40.572604	2026-05-03 17:12:16.839023	\N	350424067190320
\.


--
-- Data for Name: ai_insights; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.ai_insights (id, user_id, vehicle_id, driver_id, insight_type, title, description, severity, recommendation, is_dismissed, expires_at, metadata, created_at) FROM stdin;
\.


--
-- Data for Name: geofences; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.geofences (id, uuid, user_id, name, description, shape_type, center_lat, center_lng, radius_m, coordinates, color, is_active, created_at, updated_at, deleted_at) FROM stdin;
\.


--
-- Data for Name: alert_rules; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.alert_rules (id, user_id, name, alert_type, threshold_value, threshold_unit, vehicle_ids, geofence_id, notify_email, notify_sms, notify_push, notification_emails, cooldown_minutes, is_active, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: alert_notifications; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.alert_notifications (id, alert_rule_id, vehicle_id, driver_id, alert_type, severity, title, message, latitude, longitude, value, unit, is_read, acknowledged_at, acknowledged_by, triggered_at, created_at) FROM stdin;
\.


--
-- Data for Name: audit_logs; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.audit_logs (id, user_id, action, entity_type, entity_id, old_values, new_values, ip_address, user_agent, created_at) FROM stdin;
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
-- Data for Name: maintenance_types; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.maintenance_types (id, name, description, is_active) FROM stdin;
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
-- Data for Name: saved_reports; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.saved_reports (id, user_id, name, report_type, parameters, schedule_cron, delivery_emails, last_run_at, is_active, created_at, updated_at) FROM stdin;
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
-- Data for Name: subscription_payments; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.subscription_payments (id, user_id, plan_id, subscription_id, amount, currency, billing_cycle, payment_method, transaction_id, reference_number, receipt_url, payment_date, notes, status, confirmed_by, confirmed_at, rejection_reason, created_at, updated_at) FROM stdin;
1	1	4	\N	599.99	USD	monthly	bank_transfer	TCBB66788	\N		2026-05-02 00:00:00	payment done	confirmed	1	2026-05-03 17:09:35.236163	\N	2026-05-03 17:09:12.868331	2026-05-03 17:09:35.236163
\.


--
-- Data for Name: support_tickets; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.support_tickets (id, uuid, user_id, assigned_to, subject, description, category, priority, status, resolution, resolved_at, attachment_urls, created_at, updated_at) FROM stdin;
\.


--
-- Data for Name: support_ticket_replies; Type: TABLE DATA; Schema: public; Owner: postgres
--

COPY public.support_ticket_replies (id, ticket_id, user_id, message, is_internal, attachments, created_at) FROM stdin;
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
-- PostgreSQL database dump complete
--

\unrestrict 6iH5NGZGgY9hflMpJEEsO6CqxCKh7D9GEPbnBOGCnZYYVNGSBmhtaJCFWVFrBdJ

