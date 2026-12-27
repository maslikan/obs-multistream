@echo off
setlocal
cd /d "%~dp0"
echo Menghentikan proses OBS Multistream...
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0stop.ps1"
pause
