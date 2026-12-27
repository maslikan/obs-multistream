@echo off
setlocal
cd /d "%~dp0"
echo Menghentikan relay FFmpeg...
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "Get-CimInstance Win32_Process -Filter \"name='ffmpeg.exe'\" | Where-Object { $_.CommandLine -like '*127.0.0.1:1935/live/stream*' -or $_.CommandLine -like '*a.rtmp.youtube.com/live2*' -or $_.CommandLine -like '*live-api-s.facebook.com*' } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }"
echo Tutup jendela MediaMTX dan Relay jika masih terbuka.
echo Selesai.
pause
