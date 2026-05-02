# FleetIQ Final PostgreSQL Package

This is a clean runnable FleetIQ package with application source, runtime assets, PostgreSQL schema/data, and setup scripts only.

## Prerequisites

- PostgreSQL 16+
- Go 1.21+
- Node.js 18+

## Database

- `db/schema.sql`: PostgreSQL schema only
- `db/full_dump.sql.gz`: PostgreSQL schema plus all data, including telemetry, vehicles, drivers, trips, alerts, and AI Intelligence data

Default DB settings:

```env
DB_CLIENT=postgres
DB_HOST=127.0.0.1
DB_PORT=5432
DB_NAME=fleet_management
DB_USER=fleetiq_app
DB_PASSWORD=fleetiq_dev_password
```

## Setup Instructions

1. Restore PostgreSQL database:

   Windows: `scripts\setup_postgres.bat`

   Linux/Mac: `chmod +x scripts/setup_postgres.sh && ./scripts/setup_postgres.sh`

   If your PostgreSQL admin user is not `postgres`, set `PGADMIN_USER` before running the script.

2. Create env file:

   Windows: `copy .env.example .env`

   Linux/Mac: `cp .env.example .env`

3. Install dependencies:

   Windows: `setup.bat`

   Manual backend: `cd backend && go mod download`

   Manual frontend: `cd frontend && npm install`

4. Run app:

   Windows: `scripts\Start-FleetIQ.bat`

   Manual backend: `cd backend && go run cmd/server/main.go`

   Manual frontend: `cd frontend && npm run dev -- --host 0.0.0.0 --port 3000`

Open `http://localhost:3000`.

Login: `admin@fleetiq.com / Admin@1234`

Health check: `http://localhost:8080/api/health/db`

## Stop App

Windows: `scripts\Stop-FleetIQ.bat`

## Included

- `backend/`: Go API source
- `frontend/`: React/Vite UI source
- `VehicleIcons/`: runtime map vehicle icons
- `db/`: PostgreSQL dump files
- `scripts/`: database setup and app start/stop scripts
- `uploads/`: runtime upload folders
- `.env.example`: safe environment template
- `docker-compose.yml`: optional Docker setup

## Excluded

- `.git/`
- `.env` with real local secrets
- `node_modules/`
- frontend `dist/`
- compiled backend executables
- MySQL migrations and dumps
- migration tools
- testing/experimental scripts
- logs and temp files
