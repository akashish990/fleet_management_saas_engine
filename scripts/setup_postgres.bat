@echo off
setlocal enabledelayedexpansion
set "ROOT=%~dp0.."
set "DB_NAME=%DB_NAME%"
if "%DB_NAME%"=="" set "DB_NAME=fleet_management"
set "DB_USER=%DB_USER%"
if "%DB_USER%"=="" set "DB_USER=fleetiq_app"
set "DB_PASSWORD=%DB_PASSWORD%"
if "%DB_PASSWORD%"=="" set "DB_PASSWORD=fleetiq_dev_password"
set "DB_HOST=%DB_HOST%"
if "%DB_HOST%"=="" set "DB_HOST=127.0.0.1"
set "DB_PORT=%DB_PORT%"
if "%DB_PORT%"=="" set "DB_PORT=5432"
set "PGADMIN_USER=%PGADMIN_USER%"
if "%PGADMIN_USER%"=="" set "PGADMIN_USER=postgres"
set "PSQL=psql.exe"
set "CREATEDB=createdb.exe"
where psql.exe >nul 2>&1
if errorlevel 1 if exist "C:\Program Files\PostgreSQL\16\bin\psql.exe" set "PSQL=C:\Program Files\PostgreSQL\16\bin\psql.exe"& set "CREATEDB=C:\Program Files\PostgreSQL\16\bin\createdb.exe"
set "DUMP_GZ=%ROOT%\db\full_dump.sql.gz"
set "DUMP_SQL=%TEMP%\fleetiq_full_dump.sql"
if not exist "%DUMP_GZ%" echo ERROR: Dump file not found: %DUMP_GZ%& exit /b 1
echo Creating role/database if needed...
"%PSQL%" -h "%DB_HOST%" -p "%DB_PORT%" -U "%PGADMIN_USER%" -d postgres -v ON_ERROR_STOP=1 -c "DO $$ BEGIN IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = '%DB_USER%') THEN CREATE ROLE %DB_USER% LOGIN PASSWORD '%DB_PASSWORD%'; ELSE ALTER ROLE %DB_USER% WITH LOGIN PASSWORD '%DB_PASSWORD%'; END IF; END $$;"
if errorlevel 1 exit /b 1
"%PSQL%" -h "%DB_HOST%" -p "%DB_PORT%" -U "%PGADMIN_USER%" -d postgres -tAc "SELECT 1 FROM pg_database WHERE datname = '%DB_NAME%'" > "%TEMP%\fleetiq_db_exists.txt"
findstr /C:"1" "%TEMP%\fleetiq_db_exists.txt" >nul 2>&1
if errorlevel 1 "%CREATEDB%" -h "%DB_HOST%" -p "%DB_PORT%" -U "%PGADMIN_USER%" -O "%DB_USER%" "%DB_NAME%"
del "%TEMP%\fleetiq_db_exists.txt" >nul 2>&1
echo Decompressing dump...
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "$in=[IO.File]::OpenRead('%DUMP_GZ%'); $out=[IO.File]::Create('%DUMP_SQL%'); $gz=New-Object IO.Compression.GzipStream($in,[IO.Compression.CompressionMode]::Decompress); $gz.CopyTo($out); $gz.Close(); $out.Close(); $in.Close()"
if errorlevel 1 exit /b 1
echo Restoring FleetIQ database...
set "PGPASSWORD=%DB_PASSWORD%"
"%PSQL%" -h "%DB_HOST%" -p "%DB_PORT%" -U "%DB_USER%" -d "%DB_NAME%" -v ON_ERROR_STOP=1 -f "%DUMP_SQL%"
if errorlevel 1 exit /b 1
del "%DUMP_SQL%" >nul 2>&1
echo Done. Database restored.
