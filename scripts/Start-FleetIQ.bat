@echo off
setlocal
set "ROOT=%~dp0.."
set "DB_CLIENT=postgres"
set "DB_DIALECT=postgres"
if "%DB_HOST%"=="" set "DB_HOST=127.0.0.1"
if "%DB_PORT%"=="" set "DB_PORT=5432"
if "%DB_NAME%"=="" set "DB_NAME=fleet_management"
if "%DB_USER%"=="" set "DB_USER=fleetiq_app"
if "%DB_PASSWORD%"=="" set "DB_PASSWORD=fleetiq_dev_password"
set "DB_SSLMODE=disable"
set "SERVER_PORT=8080"
set "SERVER_HOST=0.0.0.0"
set "GIN_MODE=debug"
set "JWT_SECRET=change-this-local-dev-secret"
set "APP_URL=http://localhost:3000"
set "UPLOAD_PATH=%ROOT%\uploads"
set "VITE_API_URL=http://localhost:8080/api/v1"

echo Building backend...
cd /d "%ROOT%\backend"
go build -o server.exe .\cmd\server
if errorlevel 1 exit /b 1

echo Starting backend and frontend...
start "FleetIQ Backend" cmd /k "cd /d %ROOT%\backend && server.exe"
start "FleetIQ Frontend" cmd /k "cd /d %ROOT%\frontend && npm run dev -- --host 0.0.0.0 --port 3000"

echo.
echo FleetIQ starting...
echo App:    http://localhost:3000
echo API:    http://localhost:8080
echo Login:  admin@fleetiq.com / Admin@1234
