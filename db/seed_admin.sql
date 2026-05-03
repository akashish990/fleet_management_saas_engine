-- ============================================================
-- seed_admin.sql
-- Creates the default admin user for a fresh installation.
-- Email:    admin@fleetiq.com
-- Password: Admin@1234
-- Run AFTER schema.sql.
-- ============================================================

INSERT INTO users (
    uuid, email, password_hash, first_name, last_name,
    is_admin, is_active, email_verified
)
VALUES (
    gen_random_uuid()::text,
    'admin@fleetiq.com',
    '$2a$12$LntYUIWHAGnoIsacUe8Hf.r0zU12UGTqo8JIsBFcZ/f7UEObvICM2',
    'System',
    'Admin',
    true,
    true,
    true
)
ON CONFLICT (email) DO UPDATE
    SET password_hash = EXCLUDED.password_hash;