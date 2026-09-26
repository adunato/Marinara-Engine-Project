@echo off
setlocal

set "STORAGE_DIR=%~dp0Marinara-Engine\packages\server\data\storage"
set "LEASE_DIR=%STORAGE_DIR%\.writer-lease"

if not exist "%STORAGE_DIR%\NUL" (
    echo ERROR: Storage directory was not found:
    echo   "%STORAGE_DIR%"
    exit /b 1
)

if not exist "%LEASE_DIR%" (
    echo ERROR: Writer lease was not found:
    echo   "%LEASE_DIR%"
    exit /b 1
)

if not exist "%LEASE_DIR%\NUL" (
    echo ERROR: Writer lease exists but is not a directory:
    echo   "%LEASE_DIR%"
    exit /b 1
)

echo WARNING: Make sure every Marinara Engine process using this storage is stopped.
echo This will permanently remove only the writer lease directory:
echo   "%LEASE_DIR%"
set "CONFIRM="
set /p "CONFIRM=Type Y to continue: "
if /I not "%CONFIRM%"=="Y" (
    echo Cancelled. No files were removed.
    exit /b 1
)

rmdir /s /q "%LEASE_DIR%"
if errorlevel 1 (
    echo ERROR: Could not remove the writer lease directory.
    exit /b 1
)

if exist "%LEASE_DIR%" (
    echo ERROR: Writer lease still exists after cleanup:
    echo   "%LEASE_DIR%"
    exit /b 1
)

echo Writer lease removed successfully.
exit /b 0
