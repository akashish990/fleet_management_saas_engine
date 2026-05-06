param(
    [switch]$StartSimulator
)

$ErrorActionPreference = "Stop"

$Root = Split-Path -Parent $PSScriptRoot
$BackendDir = Join-Path $Root "backend"
$FrontendDir = Join-Path $Root "frontend"
$LocalDir = Join-Path $Root ".local"
$MysqlDataDir = Join-Path $LocalDir "mysql-data"
$LogDir = Join-Path $LocalDir "logs"
$PidDir = Join-Path $LocalDir "pids"
$MysqlPort = 3306
$MysqlBin = "C:\Program Files\MySQL\MySQL Server 8.0\bin"
$MysqlExe = Join-Path $MysqlBin "mysql.exe"
$MysqlAdminExe = Join-Path $MysqlBin "mysqladmin.exe"
$MysqldExe = Join-Path $MysqlBin "mysqld.exe"
$GoExe = "C:\Program Files\Go\bin\go.exe"
$NpmCmd = "C:\Softwares\node-v20.17.0-win-x64\npm.cmd"
$PythonExe = "C:\Program Files\Python312\python.exe"
$SimulatorDir = "D:\FleetIQ_Testing_Scripts"
$SchemaFile = Join-Path $BackendDir "migrations\001_schema.sql"

New-Item -ItemType Directory -Force $LocalDir, $LogDir, $PidDir | Out-Null

function Write-Step($Message) {
    Write-Host ""
    Write-Host "==> $Message" -ForegroundColor Cyan
}

function Test-Port($Port) {
    return [bool](Get-NetTCPConnection -LocalPort $Port -State Listen -ErrorAction SilentlyContinue)
}

function Wait-Port($Port, $Name, $Seconds = 60) {
    $deadline = (Get-Date).AddSeconds($Seconds)
    while ((Get-Date) -lt $deadline) {
        if (Test-Port $Port) {
            Write-Host "$Name is listening on port $Port" -ForegroundColor Green
            return
        }
        Start-Sleep -Seconds 1
    }
    throw "$Name did not start on port $Port within $Seconds seconds."
}

function Test-SimulatorRunning {
    return [bool](Get-CimInstance Win32_Process -Filter "name='python.exe'" -ErrorAction SilentlyContinue | Where-Object {
        $_.CommandLine -like "*run_live_simulator.py*"
    })
}

function Start-IfMissing($Name, $Port, $FilePath, $ArgumentList, $WorkingDirectory, $OutLog, $ErrLog, $PidFile) {
    if (Test-Port $Port) {
        Write-Host "$Name already appears to be running on port $Port" -ForegroundColor Yellow
        return
    }

    $startArgs = @{
        FilePath = $FilePath
        WorkingDirectory = $WorkingDirectory
        RedirectStandardOutput = $OutLog
        RedirectStandardError = $ErrLog
        PassThru = $true
    }
    if ($ArgumentList -and $ArgumentList.Count -gt 0) {
        $startArgs.ArgumentList = $ArgumentList
    }
    $process = Start-Process @startArgs

    Set-Content -Path $PidFile -Value $process.Id
    Wait-Port $Port $Name
}

if (!(Test-Path $MysqldExe)) {
    throw "MySQL Server 8.4 was not found at $MysqldExe"
}
if (!(Test-Path $GoExe)) {
    throw "Go was not found at $GoExe"
}
if (!(Test-Path $NpmCmd)) {
    throw "Node/npm was not found at $NpmCmd"
}

$MysqlPassword = "Shreyas1998"

Write-Step "Starting MySQL (port $MysqlPort)"
$freshInstall = $false
if (!(Test-Path $MysqlDataDir)) {
    New-Item -ItemType Directory -Force $MysqlDataDir | Out-Null
    & $MysqldExe --initialize-insecure "--datadir=$MysqlDataDir" --console 2>&1 | Out-Null
    $freshInstall = $true
}

Start-IfMissing `
    -Name "MySQL" `
    -Port $MysqlPort `
    -FilePath $MysqldExe `
    -ArgumentList @("--datadir=$MysqlDataDir", "--port=$MysqlPort", "--bind-address=127.0.0.1") `
    -WorkingDirectory $Root `
    -OutLog (Join-Path $LogDir "mysql.out.log") `
    -ErrLog (Join-Path $LogDir "mysql.err.log") `
    -PidFile (Join-Path $PidDir "mysql.pid")

# Set password only on fresh install (empty password after --initialize-insecure)
if ($freshInstall) {
    try {
        & $MysqlExe --host=127.0.0.1 --port=$MysqlPort --user=root --execute="ALTER USER 'root'@'localhost' IDENTIFIED WITH mysql_native_password BY '$MysqlPassword'; FLUSH PRIVILEGES;" 2>$null
    } catch { }
}

& $MysqlExe --host=127.0.0.1 --port=$MysqlPort --user=root --password=$MysqlPassword --execute="CREATE DATABASE IF NOT EXISTS fleet_management CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;" 2>$null | Out-Null

$vehicleTableExists = & $MysqlExe --host=127.0.0.1 --port=$MysqlPort --user=root --password=$MysqlPassword --database=fleet_management --batch --skip-column-names --execute="SHOW TABLES LIKE 'vehicles';" 2>$null
if (-not $vehicleTableExists) {
    Write-Step "Initializing database schema"
    if (!(Test-Path $SchemaFile)) {
        throw "Schema file was not found at $SchemaFile"
    }
    Get-Content -Raw $SchemaFile | & $MysqlExe --host=127.0.0.1 --port=$MysqlPort --user=root --password=$MysqlPassword --database=fleet_management 2>$null
}

$adminExists = & $MysqlExe --host=127.0.0.1 --port=$MysqlPort --user=root --password=$MysqlPassword --database=fleet_management --batch --skip-column-names --execute="SELECT COUNT(*) FROM users WHERE email = 'admin@fleetiq.com';" 2>$null
if ([int]$adminExists -eq 0) {
    Write-Step "Creating default admin user"
    Push-Location $BackendDir
    try {
        & $GoExe run .\cmd\seed
    } finally {
        Pop-Location
    }
}

Write-Step "Building backend"
if (Test-Port 8080) {
    Write-Host "FleetIQ backend is already running on port 8080. Skipping rebuild." -ForegroundColor Yellow
} else {
    Push-Location $BackendDir
    try {
        & $GoExe build -o "server.exe" ".\cmd\server"
    } finally {
        Pop-Location
    }
}

Write-Step "Starting backend API"
$backendEnv = @{
    SERVER_PORT = "8080"
    SERVER_HOST = "0.0.0.0"
    GIN_MODE = "debug"
    DB_HOST = "127.0.0.1"
    DB_PORT = "$MysqlPort"
    DB_USER = "root"
    DB_PASSWORD = $MysqlPassword
    DB_NAME = "fleet_management"
    JWT_SECRET = "fleet-mgmt-super-secret-key-change-this-in-production-2026"
    JWT_EXPIRY_HOURS = "24"
    JWT_REFRESH_EXPIRY_DAYS = "7"
    APP_URL = "http://localhost:3000"
    ADMIN_EMAIL = "admin@fleetiq.com"
    UPLOAD_PATH = (Join-Path $Root "uploads")
}
foreach ($key in $backendEnv.Keys) {
    [Environment]::SetEnvironmentVariable($key, $backendEnv[$key], "Process")
}

Start-IfMissing `
    -Name "FleetIQ backend" `
    -Port 8080 `
    -FilePath (Join-Path $BackendDir "server.exe") `
    -ArgumentList @() `
    -WorkingDirectory $BackendDir `
    -OutLog (Join-Path $LogDir "backend.out.log") `
    -ErrLog (Join-Path $LogDir "backend.err.log") `
    -PidFile (Join-Path $PidDir "backend.pid")

Write-Step "Starting frontend"
$env:VITE_API_URL = "http://localhost:8080/api/v1"
Start-IfMissing `
    -Name "FleetIQ frontend" `
    -Port 3000 `
    -FilePath $NpmCmd `
    -ArgumentList @("run", "dev", "--", "--host", "0.0.0.0", "--port", "3000") `
    -WorkingDirectory $FrontendDir `
    -OutLog (Join-Path $LogDir "frontend.out.log") `
    -ErrLog (Join-Path $LogDir "frontend.err.log") `
    -PidFile (Join-Path $PidDir "frontend.pid")

if ($StartSimulator) {
    Write-Step "Starting live simulator"
    if (!(Test-Path (Join-Path $SimulatorDir "run_live_simulator.py"))) {
        Write-Warning "Simulator scripts not found at $SimulatorDir. Skipping simulator."
    } elseif (-not (Test-SimulatorRunning)) {
        $sim = Start-Process `
            -FilePath $PythonExe `
            -ArgumentList @("run_live_simulator.py", "--count", "20", "--interval", "2.5", "--mode", "db") `
            -WorkingDirectory $SimulatorDir `
            -RedirectStandardOutput (Join-Path $LogDir "simulator.out.log") `
            -RedirectStandardError (Join-Path $LogDir "simulator.err.log") `
            -PassThru
        Set-Content -Path (Join-Path $PidDir "simulator.pid") -Value $sim.Id
        Write-Host "Simulator started. PID $($sim.Id)" -ForegroundColor Green
    } else {
        Write-Host "Live simulator is already running." -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "FleetIQ is ready." -ForegroundColor Green
Write-Host "App:    http://localhost:3000"
Write-Host "API:    http://localhost:8080"
Write-Host "Health: http://localhost:8080/health"
Write-Host ""
Write-Host "Login: admin@fleetiq.com / Admin@1234"
Write-Host ""
Write-Host "Logs are in: $LogDir"
Read-Host "Press Enter to close this launcher window. Services will keep running"
