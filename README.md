# FleetIQ — Fleet Management System

A full-stack fleet management platform built with:
- **Backend:** Go 1.21+ (Gin, GORM, WebSocket)
- **Frontend:** React + TypeScript (Vite, Ant Design, TanStack Query)
- **Database:** PostgreSQL 16+ (all timestamps stored in UTC)

---

## Prerequisites

| Tool | Minimum Version | Download |
|---|---|---|
| PostgreSQL | 16+ | https://www.postgresql.org/download/ |
| Go | 1.21+ | https://go.dev/dl/ |
| Node.js | 18+ | https://nodejs.org/ |

---

## Project Structure

```
Fleet_Managemnt_Project_02_05_2026/
├── backend/               Go API server
│   ├── cmd/server/        Application entry point
│   ├── cmd/seed/          Admin user seeder
│   ├── internal/          Business logic, handlers, models
│   └── .env               Backend environment config
├── frontend/              React + Vite frontend
├── db/                    Database scripts and dumps
│   ├── schema.sql         Full schema
│   ├── full_dump.sql      Full PostgreSQL dump for restore
│   ├── seed_admin.sql     Admin user creation
│   ├── data_dump.sql      Data-only snapshot
│   ├── backfill_last_positions.sql
│   └── trigger_sync_last_position.sql
├── scripts/
│   └── Start-FleetIQ.bat  One-click launcher
├── uploads/               File upload storage
└── .env                   Root environment config
```

---

## Setup Instructions

### 1. Clone the repo

```bash
git clone https://github.com/mranimesh0312/fleet_management_saas_engine.git
cd fleet_management_saas_engine
```

### 2. Setup PostgreSQL

Create the database:

```bash
createdb -U postgres fleet_management
```

Restore the full database dump:

```bash
psql -U postgres -d fleet_management -f db/full_dump.sql
```

If the dump is compressed in a future package, use:

```bash
gunzip -c db/full_dump.sql.gz | psql -U postgres -d fleet_management
```

### 3. Setup environment

```bash
copy .env.example .env
copy .env.example backend\.env
copy .env.example frontend\.env
```

Update `DB_USER`, `DB_PASSWORD`, and `DB_PORT` in `.env` and `backend\.env` if your local PostgreSQL credentials differ.

### 4. Install and run backend

```bash
cd backend
go mod download
go run ./cmd/server
```

### 5. Install and run frontend

Open a second terminal:

```bash
cd frontend
npm install
npm run dev -- --host 0.0.0.0 --port 3000
```

### 6. Login

Open http://localhost:3000 and login with:

- Email: `admin@fleetiq.com`
- Password: `Admin@1234`

---

## Manual Database Setup

Open **psql** or a terminal with psql in PATH.

### 1.1 Create the database

```sql
CREATE DATABASE fleet_management OWNER postgres;
```

Or via command line:
```bash
psql -U postgres -c "CREATE DATABASE fleet_management OWNER postgres;"
```

### 1.2 Apply the schema

```bash
psql -U postgres -d fleet_management -f db/schema.sql
```

This creates all 37 tables, indexes, ENUMs, functions, and the telemetry trigger.

### 1.3 Seed the admin user

```bash
psql -U postgres -d fleet_management -f db/seed_admin.sql
```

**Admin credentials:**
- Email: `admin@fleetiq.com`
- Password: `Admin@1234`

### 1.4 Restore full data snapshot

Use the complete dump for a one-step schema and data restore:

```bash
psql -U postgres -d fleet_management -f db/full_dump.sql
```

---

## Step 2 — Environment Configuration

The `.env` file at the project root and `backend/.env` are pre-configured.
Update only if your PostgreSQL credentials differ from the defaults below.

**Default database credentials:**
```
DB_HOST=127.0.0.1
DB_PORT=5432
DB_USER=postgres
DB_PASSWORD=Admin@1234
DB_NAME=fleet_management
```

To use different credentials, edit both files:
- `.env` (root)
- `backend/.env`

Change these values:
```
DB_USER=your_user
DB_PASSWORD=your_password
DATABASE_URL=host=127.0.0.1 port=5432 user=your_user password=your_password dbname=fleet_management sslmode=disable TimeZone=UTC
```

---

## Step 3 — Install Dependencies

### Backend (Go)
```bash
cd backend
go mod download
```

### Frontend (Node.js)
```bash
cd frontend
npm install
```

---

## Step 4 — Start the Application

### Option A — One-click (opens two terminal windows)
```bat
scripts\Start-FleetIQ.bat
```

### Option B — Manual (run in separate terminals)

**Terminal 1 — Backend API**
```bash
cd backend
go run ./cmd/server
# OR run the pre-built binary:
server.exe
```

**Terminal 2 — Frontend**
```bash
cd frontend
npm run dev -- --host 0.0.0.0 --port 3000
```

---

## Step 5 — Access the Application

| Service | URL |
|---|---|
| Frontend (UI) | http://localhost:3000 |
| Backend API | http://localhost:8080/api/v1 |

Login with:
- **Email:** `admin@fleetiq.com`
- **Password:** `Admin@1234`

---

## Telemetry Ingestion

The backend exposes two endpoints to receive telemetry from GPS devices:

| Method | Endpoint | Description |
|---|---|---|
| POST | `/api/v1/telemetry/ingest` | Single telemetry packet |
| POST | `/api/v1/telemetry/ingest/batch` | Batch of packets |

**IMEI Resolution:** The backend resolves the vehicle automatically via `vehicles.imei`. No `vehicle_id` or `device_id` is needed in the payload.

**Live Map:** A PostgreSQL trigger fires on every INSERT into `telemetry_data` and automatically updates `vehicle_last_positions`. The live map always shows the latest position for each vehicle.

### Minimum telemetry payload:
```json
{
  "imei": "350424067190320",
  "timestamp": "2026-05-03T12:00:00",
  "latitude": 23.5920,
  "longitude": 58.3477,
  "speed_kmh": 60,
  "ignition": 1,
  "movement": 1
}
```

---

## Re-seeding Admin Password

If you need to reset the admin password, run:
```bash
cd backend
go run ./cmd/seed
```

This resets the password to `Admin@1234`.

---

## Database Notes

- All timestamps are stored as `timestamp without time zone` in **UTC**
- Database timezone is set to UTC
- The `vehicles.imei` column links vehicles directly to telemetry data
- `vehicle_last_positions` is automatically maintained by the DB trigger — no manual updates needed
- To backfill last positions after bulk telemetry import: `psql -U postgres -d fleet_management -f db/backfill_last_positions.sql`

---

## Troubleshooting

### Backend fails to start
- Check `.env` / `backend/.env` database credentials
- Confirm PostgreSQL is running: `pg_isready -h 127.0.0.1 -p 5432`

### Live map not showing vehicles
- Ensure `vehicles.imei` matches `telemetry_data.imei`
- Run the backfill: `psql -U postgres -d fleet_management -f db/backfill_last_positions.sql`

### Frontend cannot reach API
- Confirm backend is running on port 8080
- Check `VITE_API_URL` in `.env` matches the backend address
