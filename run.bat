
@echo off
cd /d "%~dp0"

echo ========================================
echo          APK BUILD AUTOMATION
echo ========================================

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0build-apks.ps1"

if errorlevel 1 goto failed

echo.
echo ========================================
echo         APK SIGNING AUTOMATION
echo ========================================

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0sign-apks.ps1"

pause
exit /b

:failed
echo Build failed. Signing cancelled.
pause
exit /b 1
