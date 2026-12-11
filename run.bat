
@echo off
setlocal DisableDelayedExpansion
cd /d "%~dp0"
set "APK_REBUILD_DROPPED_FOLDER=%~1"

echo ========================================
echo          APK BUILD AUTOMATION
echo ========================================

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0build-apks.ps1" -Sign

set "result=%errorlevel%"
if not "%result%"=="0" echo Build or signing failed.
pause
exit /b %result%
