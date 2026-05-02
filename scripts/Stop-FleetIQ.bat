@echo off
echo Stopping FleetIQ backend/frontend processes on ports 8080 and 3000...
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":8080" ^| findstr LISTENING') do taskkill /PID %%a /F
for /f "tokens=5" %%a in ('netstat -ano ^| findstr ":3000" ^| findstr LISTENING') do taskkill /PID %%a /F
echo Done. PostgreSQL was left running.
