# Kantin Informatika

Aplikasi Flutter untuk melihat menu kantin dan mengirim pesanan. Aplikasi
terhubung ke backend melalui HTTPS:

`https://lkm-kantin-backend.shinboyman28.workers.dev`

Backend menyediakan `GET /api/menu` dan `POST /api/pesanan`. Tidak perlu
menjalankan backend lokal untuk menggunakan aplikasi.

## Prasyarat

- Flutter SDK
- Google Chrome untuk menjalankan aplikasi versi web

## Jalankan dari terminal di Chrome

Buka terminal pada folder proyek, lalu jalankan:

```powershell
flutter pub get
flutter run -d chrome
```

Perintah tersebut membangun aplikasi web dan membuka Chrome. Tekan `q` di
terminal untuk menghentikan aplikasi.

## Jalankan dari VS Code

Pilih perangkat **Chrome** pada pemilih perangkat Flutter, lalu tekan `F5` atau
pilih **Run > Start Debugging**.

## Build web

Untuk membuat hasil build web yang bisa dihosting:

```powershell
flutter build web
```

Hasil build tersedia di folder `build/web`.

## Menggunakan backend lain

Alamat backend dapat diganti saat menjalankan atau membangun aplikasi:

```powershell
flutter run -d chrome --dart-define=API_BASE_URL=https://alamat-backend-anda
```

Pastikan backend tujuan mengizinkan permintaan browser melalui CORS.
