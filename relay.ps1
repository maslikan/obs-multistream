$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$envFile = Join-Path $root ".env"
$logDir = Join-Path $root "logs"
New-Item -ItemType Directory -Force -Path $logDir | Out-Null

if (!(Test-Path $envFile)) { throw "File .env tidak ditemukan. Salin .env.example menjadi .env." }

# Baca file .env sederhana tanpa menampilkan stream key ke layar.
$config = @{}
Get-Content $envFile | ForEach-Object {
    $line = $_.Trim()
    if ($line -and !$line.StartsWith("#") -and $line.Contains("=")) {
        $pair = $line.Split("=", 2)
        $config[$pair[0].Trim()] = $pair[1].Trim()
    }
}
foreach ($name in @("YOUTUBE_URL","YOUTUBE_KEY","FACEBOOK_URL","FACEBOOK_KEY")) {
    if (!$config[$name] -or $config[$name] -like "ISI_STREAM_KEY*") {
        throw "Konfigurasi $name belum diisi dengan benar di file .env."
    }
}

$ffmpeg = (Get-Command ffmpeg -ErrorAction Stop).Source
$inputUrl = "rtmp://127.0.0.1:1935/live/stream"

function Start-Relay([string]$name, [string]$destination, [string]$logPath) {
    $args = @(
        "-hide_banner", "-loglevel", "warning",
        "-rw_timeout", "15000000",
        "-i", $inputUrl,
        "-map", "0:v?", "-map", "0:a?",
        "-c", "copy",
        "-flvflags", "no_duration_filesize",
        "-f", "flv", $destination
    )
    Write-Host "Menyiapkan relay $name. Stream akan diteruskan saat OBS mulai mengirim."
    return Start-Process -FilePath $ffmpeg -ArgumentList $args -PassThru -WindowStyle Hidden -RedirectStandardError $logPath
}

$youtubeDestination = $config["YOUTUBE_URL"].TrimEnd("/") + "/" + $config["YOUTUBE_KEY"]
$facebookDestination = $config["FACEBOOK_URL"].TrimEnd("/") + "/" + $config["FACEBOOK_KEY"]

$ytLog = Join-Path $logDir "youtube-ffmpeg.log"
$fbLog = Join-Path $logDir "facebook-ffmpeg.log"

$yt = $null
$fb = $null
Write-Host "Relay aktif. Tekan Ctrl+C untuk menghentikan."
try {
    while ($true) {
        if (!$yt -or $yt.HasExited) {
            $yt = Start-Relay "YouTube" $youtubeDestination $ytLog
        }
        if (!$fb -or $fb.HasExited) {
            $fb = Start-Relay "Facebook" $facebookDestination $fbLog
        }
        Start-Sleep -Seconds 5
    }
}
finally {
    if ($yt -and !$yt.HasExited) { Stop-Process -Id $yt.Id -Force -ErrorAction SilentlyContinue }
    if ($fb -and !$fb.HasExited) { Stop-Process -Id $fb.Id -Force -ErrorAction SilentlyContinue }
    Write-Host "Relay dihentikan."
}
