@echo off
setlocal

echo ============================================================
echo  FleetIQ Final Package Setup
echo ============================================================
echo.

where go >nul 2>&1
if errorlevel 1 echo ERROR: Go 1.21+ is required. Install it from https://go.dev/dl/& exit /b 1
where node >nul 2>&1
if errorlevel 1 echo ERROR: Node.js 18+ is required. Install it from https://nodejs.org/& exit /b 1

if not exist .env copy .env.example .env >nul
if not exist uploads mkdir uploads
if not exist uploads\documents mkdir uploads\documents
if not exist uploads\receipts mkdir uploads\receipts

echo Installing backend dependencies...
cd backend
go mod download
if errorlevel 1 exit /b 1
cd ..

echo Installing frontend dependencies...
cd frontend
call npm install
if errorlevel 1 exit /b 1
cd ..

echo.
echo Setup complete.
echo 1. Run scripts\setup_postgres.bat to restore the database.
echo 2. Run scripts\Start-FleetIQ.ps1 to launch the app.
