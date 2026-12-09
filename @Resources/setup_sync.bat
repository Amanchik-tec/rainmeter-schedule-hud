@echo off
setlocal enabledelayedexpansion
title Schedule HUD - EduPage Sync Setup
echo ============================================
echo   Schedule HUD - EduPage Auto-Sync Setup
echo ============================================
echo.

:: 1. Check Python availability
where python >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Python is not installed or not in PATH.
    echo Please install Python 3.9+ from https://www.python.org/downloads/
    echo Make sure to check "Add Python to PATH" during installation.
    pause
    exit /b 1
)

for /f "delims=" %%i in ('python -c "import sys, os; p = os.path.join(os.path.dirname(sys.executable), 'pythonw.exe'); print(p if os.path.exists(p) else sys.executable)"') do set "PYTHONW_EXE=%%i"
set "SCRIPT_PATH=%~dp0sync_edupage.py"
set "CREDS_PATH=%~dp0credentials.json"

echo [1/3] Installing required Python package (edupage-api)...
python -m pip install --upgrade edupage-api
if errorlevel 1 (
    echo [ERROR] Failed to install edupage-api. Check your internet connection.
    pause
    exit /b 1
)

echo.
echo [2/3] Checking EduPage credentials...
if not exist "%CREDS_PATH%" (
    echo credentials.json not found yet.
    echo You can configure it right now, OR click the EDUPAGE button on the desktop widget later.
    echo.
    set /p "DO_CREDS=Configure EduPage login now? (Y/N): "
    if /i "!DO_CREDS!"=="Y" (
        set /p "EDU_SUB=School subdomain (e.g. myschool from myschool.edupage.org): "
        set /p "EDU_USER=EduPage username: "
        set /p "EDU_PASS=EduPage password: "
        python -c "import json, os; json.dump({'subdomain': os.environ['EDU_SUB'].strip(), 'username': os.environ['EDU_USER'].strip(), 'password': os.environ['EDU_PASS']}, open(os.environ['CREDS_PATH'], 'w', encoding='utf-8'), indent=2, ensure_ascii=False)"
        echo Saved credentials.json locally ^(never commit this file to Git!^).
    )
) else (
    echo Found existing credentials.json.
)

echo.
echo [3/3] Registering hourly background sync in Windows Task Scheduler...
schtasks /create /tn "RainmeterScheduleSyncHourly" /tr "\"%PYTHONW_EXE%\" \"%SCRIPT_PATH%\"" /sc hourly /f >nul 2>&1
if errorlevel 1 (
    echo [WARN] Could not register hourly task automatically. You can still sync anytime by clicking EDUPAGE on the widget.
) else (
    echo Registered hourly sync task: RainmeterScheduleSyncHourly
)

schtasks /create /tn "RainmeterScheduleSync" /tr "\"%PYTHONW_EXE%\" \"%SCRIPT_PATH%\"" /sc onlogon /f >nul 2>&1
if not errorlevel 1 (
    echo Registered logon sync task: RainmeterScheduleSync
)

echo.
if exist "%CREDS_PATH%" (
    echo Running initial EduPage sync...
    python "%SCRIPT_PATH%"
) else (
    echo Skipping initial sync until credentials.json is configured.
)

echo.
echo Setup complete! You can close this window.
pause
