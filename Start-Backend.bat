@echo off
echo Starting FleetIQ Backend...
echo.

set SERVER_PORT=8080
set SERVER_HOST=0.0.0.0
set GIN_MODE=debug
set DB_HOST=127.0.0.1
set DB_PORT=3306
set DB_USER=root
set DB_PASSWORD=Shreyas1998
set DB_NAME=fleet_management
set JWT_SECRET=fleet-mgmt-super-secret-key-change-this-in-production-2026
set JWT_EXPIRY_HOURS=24
set JWT_REFRESH_EXPIRY_DAYS=7
set APP_URL=http://localhost:3000
set ADMIN_EMAIL=admin@fleetiq.com
set UPLOAD_PATH=%~dp0uploads

cd /d "%~dp0backend"
echo Backend running on http://localhost:8080
echo Press Ctrl+C to stop.
echo.
server.exe
pause
