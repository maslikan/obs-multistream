# OBS Multistream — YouTube + Facebook

Satu output OBS dikirim ke RTMP lokal MediaMTX, lalu dua proses FFmpeg meneruskannya secara terpisah ke YouTube Live dan Facebook Live. Komputer hanya perlu hidup selama siaran.

## Arsitektur

OBS Studio → MediaMTX (localhost RTMP) → FFmpeg YouTube  
　　　　　　　　　　　　　　　　　　　└→ FFmpeg Facebook

GitHub menyimpan kode; GitHub Pages/Actions tidak dipakai sebagai server streaming.

## Kebutuhan

- Windows 10/11 64-bit
- OBS Studio
- FFmpeg tersedia di PATH
- MediaMTX (diunduh oleh setup.bat)
- Koneksi internet upload stabil

## Instalasi

1. Unduh atau clone repositori ini ke komputer Windows.
2. Jalankan `setup.bat` untuk mengunduh MediaMTX resmi.
3. Instal FFmpeg dari https://www.gyan.dev/ffmpeg/builds/ dan tambahkan folder `bin` ke PATH.
4. Salin `.env.example` menjadi `.env`.
5. Isi `YOUTUBE_KEY` dan `FACEBOOK_KEY` dengan stream key masing-masing. Jangan bagikan file `.env`.
6. Jalankan `start.bat`.
7. Di OBS → Settings → Stream:
   - Service: Custom
   - Server: `rtmp://127.0.0.1:1935/live`
   - Stream Key: `stream`
8. Mulai streaming dari OBS.

## Mengambil stream key

- YouTube: YouTube Studio → Create → Go live → Stream settings.
- Facebook: Facebook Live Producer → Streaming software → Server URL dan Stream key.

Masukkan URL server dan key persis seperti yang diberikan platform. Jangan mengirim stream key ke chat atau commit ke GitHub.

## Menghentikan

Tekan Ctrl+C pada jendela relay, lalu tutup jendela MediaMTX. `stop.bat` dapat membantu menghentikan proses FFmpeg terkait.

## Catatan penting

- Uji pertama sebagai siaran privat/tidak publik sebelum siaran sungguhan.
- Dua output memakai stream copy (`-c copy`), sehingga komputer tidak perlu encode video dua kali. Format/codec OBS harus diterima kedua platform.
- Bila salah satu platform gagal, proses relay platform itu akan mencoba tersambung kembali setiap 5 detik. Periksa file log di folder `logs`.
- Jangan membuka port RTMP ke internet. Server ini sengaja bind ke 127.0.0.1.
- Jangan commit `.env`; file tersebut masuk .gitignore.
- Stream key diperlakukan seperti kata sandi. Jika bocor, reset dari dashboard platform.
- Tidak ada jaminan siaran akan berjalan jika koneksi internet, kebijakan platform, atau codec tidak sesuai.

## Troubleshooting

- OBS gagal terhubung: pastikan MediaMTX berjalan dan alamat OBS tepat.
- FFmpeg tidak ditemukan: instal FFmpeg dan buka ulang terminal/Windows.
- Platform tidak menerima stream: periksa URL server, key, status live, dan log masing-masing.
- Video tanpa audio: pastikan OBS mengirim audio pada track yang dipilih.
