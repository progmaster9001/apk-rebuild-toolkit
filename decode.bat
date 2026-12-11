
@echo off
setlocal DisableDelayedExpansion
cd /d "%~dp0"
set "APK_REBUILD_DROPPED_FOLDER=%~1"

echo ========================================
echo          APK DECODING AUTOMATION
echo ========================================

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0decode-apks.ps1"

set "result=%errorlevel%"
if not "%result%"=="0" echo One or more APKs failed to decode.
pause
exit /b %result%
