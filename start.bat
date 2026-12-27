@echo off
setlocal
cd /d "%~dp0"

if not exist ".env" (
  echo [ERROR] File .env belum ada.
  echo Salin .env.example menjadi .env lalu isi stream key.
  pause
  exit /b 1
)

if not exist "mediamtx.exe" (
  echo [ERROR] mediamtx.exe belum ada. Jalankan setup.bat terlebih dahulu.
  pause
  exit /b 1
)

where ffmpeg >nul 2>nul
if errorlevel 1 (
  echo [ERROR] FFmpeg belum ditemukan di PATH.
  echo Instal FFmpeg lalu buka ulang terminal, atau tambahkan folder bin ke PATH.
  pause
  exit /b 1
)

echo Menjalankan server RTMP lokal...
start "MediaMTX RTMP" /min "%~dp0mediamtx.exe" "%~dp0mediamtx.yml"
timeout /t 2 /nobreak >nul

echo Menjalankan relay YouTube dan Facebook...
start "OBS Multistream Relay" powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0relay.ps1"
echo.
echo Server aktif. Atur OBS ke:
echo Server: rtmp://127.0.0.1:1935/live
echo Stream Key: stream
echo.
echo Biarkan jendela relay tetap berjalan selama siaran.
pause
