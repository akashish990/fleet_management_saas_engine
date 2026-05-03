# FleetIQ — Database Setup
#this is hello
Database name: **fleet_management**
Engine: PostgreSQL 16+ (tested on 18)
All timestamps stored as plain UTC (`timestamp without time zone`).

---

## Folder Contents

| File | Purpose |
|---|---|
| `schema.sql` | Full schema — tables, types, indexes, triggers, functions |
| `data_dump.sql` | Current data snapshot (telemetry, vehicles, users, etc.) |
| `seed_admin.sql` | Minimal seed — admin user only (for fresh installs) |
| `trigger_sync_last_position.sql` | Trigger that auto-updates `vehicle_last_positions` on every telemetry INSERT |
| `backfill_last_positions.sql` | One-time backfill — populates `vehicle_last_positions` from existing `telemetry_data` |

---

## Option A — Fresh Installation (schema + admin only)

Use this for a clean deployment with no historical data.

```bash
# 1. Create the database
psql -U postgres -c "CREATE DATABASE fleet_management OWNER postgres;"

# 2. Apply schema (tables, indexes, triggers, functions)
psql -U postgres -d fleet_management -f schema.sql

# 3. Create admin user
psql -U postgres -d fleet_management -f seed_admin.sql
```

**Admin login:**
- Email: `admin@fleetiq.com`
- Password: `Admin@1234`

---

## Option B — Restore Full Data Snapshot

Use this to restore the complete database including all historical telemetry and records.

```bash
# 1. Create the database
psql -U postgres -c "CREATE DATABASE fleet_management OWNER postgres;"

# 2. Apply schema
psql -U postgres -d fleet_management -f schema.sql

# 3. Restore data
psql -U postgres -d fleet_management -f data_dump.sql

# 4. Backfill live map positions (if not included in data_dump)
psql -U postgres -d fleet_management -f backfill_last_positions.sql
```

---

## Trigger: Auto-sync Live Map

The file `trigger_sync_last_position.sql` installs a PostgreSQL trigger that fires after every INSERT into `telemetry_data`. It:

1. Resolves the vehicle by matching `telemetry_data.imei` → `vehicles.imei`
2. Upserts into `vehicle_last_positions` with the latest coordinates, speed, ignition, and movement

This means the live map updates automatically whenever new telemetry arrives — whether inserted via the API or directly into the database.

The trigger is already included in `schema.sql`. Run `trigger_sync_last_position.sql` only if you need to reinstall it separately.

---

## IMEI → Vehicle Mapping

```
telemetry_data.imei
    └── vehicles.imei          (direct join — no intermediate table needed)
            └── vehicles.id    (used as FK in vehicle_last_positions)
```

When a new device is added:
1. Create a row in `devices` with the IMEI
2. Create a row in `vehicles` with `device_id` pointing to the device and set `vehicles.imei` to the same IMEI value
3. The trigger and all queries resolve automatically from that point

---

## Timezone

All timestamp columns use `timestamp without time zone` storing **UTC values**.
The database default timezone is set to UTC.
The backend connection string also enforces `TimeZone=UTC`.