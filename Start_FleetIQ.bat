@echo off
setlocal
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\Start-FleetIQ.ps1"
if %ERRORLEVEL% neq 0 (
    echo.
    echo [ERROR] FleetIQ failed to start. See error above.
)
pause
endlocal
