@echo off
setlocal

:: Starts the built Marinara Engine the way start.bat does (same server, same .env,
:: same port), without start.bat's update and rebuild steps, and copies everything
:: the server prints to a log file as well as this window.
:: Run start.bat first after an update so the build is current.
::
:: Override before running if needed:
::   set LOG_LEVEL=info
::   set SERVER_LOG_FILE=logs\server-debug.log

if not defined LOG_LEVEL set LOG_LEVEL=debug
if not defined SERVER_LOG_FILE set SERVER_LOG_FILE=logs\server-debug.log
:: Output goes through a pipe, where the server would otherwise print JSON lines.
if not defined LOG_FORMAT set LOG_FORMAT=pretty

:: start.bat's defaults. Values in Marinara-Engine\.env still apply; these only fill gaps.
set NODE_ENV=production
if not defined PORT set PORT=7860
if not defined HOST set HOST=0.0.0.0
if not defined SIDECAR_RUNTIME_INSTALL_ENABLED set SIDECAR_RUNTIME_INSTALL_ENABLED=true

cd /d "%~dp0Marinara-Engine"
if not exist packages\server\dist\index.js (
    echo  [ERROR] No built server found. Run Marinara-Engine\start.bat once first.
    pause
    exit /b 1
)
if not exist logs mkdir logs
for %%F in ("%SERVER_LOG_FILE%") do set "SERVER_LOG_PATH=%%~fF"

echo.
echo  ==========================================
echo    Starting Marinara Engine with logging
echo    LOG_LEVEL=%LOG_LEVEL%
echo    Log file: %SERVER_LOG_PATH%
echo    Press Ctrl+C to stop
echo  ==========================================
echo.

cd packages\server
powershell -NoProfile -ExecutionPolicy Bypass -Command "node ../../scripts/run-server.mjs dist/index.js --open-browser 'http://127.0.0.1:%PORT%' 2>&1 | ForEach-Object { $line = \"$_\"; Add-Content -LiteralPath $env:SERVER_LOG_PATH -Value $line -Encoding UTF8; $line }; exit $LASTEXITCODE"
set EXIT_CODE=%ERRORLEVEL%

echo.
echo  Server exited with code %EXIT_CODE%.
echo  Log file: %SERVER_LOG_PATH%
echo.
pause
exit /b %EXIT_CODE%
