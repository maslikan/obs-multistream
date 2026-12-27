$ErrorActionPreference = "SilentlyContinue"
$root = (Resolve-Path (Split-Path -Parent $MyInvocation.MyCommand.Path)).Path
$relayPattern = [regex]::Escape((Join-Path $root "relay.ps1"))
$mediaPath = Join-Path $root "mediamtx.exe"

Get-CimInstance Win32_Process | Where-Object {
    ($_.Name -eq "powershell.exe" -and $_.CommandLine -match $relayPattern) -or
    ($_.Name -eq "ffmpeg.exe" -and $_.CommandLine -like "*127.0.0.1:1935/live/stream*") -or
    ($_.Name -eq "mediamtx.exe" -and $_.ExecutablePath -eq $mediaPath)
} | ForEach-Object {
    Stop-Process -Id $_.ProcessId -Force
}
Write-Host "Proses OBS Multistream dihentikan jika sedang berjalan."
