$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$api = "https://api.github.com/repos/bluenviron/mediamtx/releases/latest"
Write-Host "Mengambil rilis MediaMTX resmi..."
$release = Invoke-RestMethod -Uri $api -Headers @{"User-Agent"="obs-multistream-setup"}
$asset = $release.assets | Where-Object { $_.name -match "windows_amd64.*\.zip$" } | Select-Object -First 1
if (!$asset) { throw "Paket MediaMTX Windows x64 tidak ditemukan pada rilis terbaru." }
$zip = Join-Path $env:TEMP "mediamtx-windows.zip"
$extract = Join-Path $env:TEMP "mediamtx-extract"
Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $zip
if (Test-Path $extract) { Remove-Item $extract -Recurse -Force }
Expand-Archive -Path $zip -DestinationPath $extract -Force
$exe = Get-ChildItem $extract -Filter "mediamtx.exe" -Recurse | Select-Object -First 1
if (!$exe) { throw "mediamtx.exe tidak ditemukan dalam paket." }
Copy-Item $exe.FullName (Join-Path $root "mediamtx.exe") -Force
Write-Host "MediaMTX installiert: $($release.tag_name)"
if (!(Get-Command ffmpeg -ErrorAction SilentlyContinue)) {
    Write-Host ""
    Write-Host "FFmpeg belum terdeteksi."
    Write-Host "Instal FFmpeg Windows dari https://www.gyan.dev/ffmpeg/builds/ lalu tambahkan folder bin ke PATH."
} else {
    Write-Host "FFmpeg ditemukan: $((Get-Command ffmpeg).Source)"
}
Write-Host "Setup selesai."
