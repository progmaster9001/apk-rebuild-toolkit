
@echo off
cd /d "%~dp0"

echo ========================================
echo          APK DECODING AUTOMATION
echo ========================================

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0decode-apks.ps1"

if errorlevel 1 echo One or more APKs failed to decode.

pause
