# Kantin Informatika

Aplikasi Flutter untuk melihat menu kantin dan mengirim pesanan. Aplikasi
terhubung ke backend melalui HTTPS:

`https://lkm-kantin-backend.shinboyman28.workers.dev`

Backend menyediakan `GET /api/menu` dan `POST /api/pesanan`. Tidak perlu
menjalankan backend lokal untuk menggunakan aplikasi.

## Uji backend langsung di terminal

Jalankan permintaan `GET /api/menu` ke backend dan tampilkan status serta
respons JSON langsung di terminal, tanpa membuka Chrome:

```powershell
dart run tool/uji_jaringan.dart
```

Alamat default-nya adalah backend di atas. Perintah ini hanya menguji koneksi
backend; untuk menggunakan aplikasi dengan antarmuka, jalankan aplikasi Flutter
seperti berikut.

## Jalankan aplikasi dari terminal

Buka terminal pada folder proyek, lalu jalankan:

```powershell
flutter pub get
flutter run -d windows
```

Perintah tersebut membuka aplikasi desktop Windows dan mempertahankan output
Flutter di terminal. Untuk target Windows, instal Visual Studio atau Visual
Studio Build Tools dengan workload **Desktop development with C++**. Tekan
`q` di terminal untuk menghentikan aplikasi.

## Flavor Android

Flavor `dev` menggunakan backend lokal pada emulator Android (`10.0.2.2:8000`),
sedangkan `prod` menggunakan backend HTTPS yang dikonfigurasi untuk aplikasi.
Keduanya dapat dipasang bersamaan:

```powershell
flutter run --flavor dev
flutter run --flavor prod
```

Untuk menguji perubahan dan membuat APK debug dev:

```powershell
flutter analyze
flutter test
flutter build apk --flavor dev --debug
```

GitHub Actions menjalankan pemeriksaan tersebut pada push ke `main` dan setiap
pull request. APK dev tersedia sebagai artifact jika build berhasil.

## Jalankan dari VS Code

Pilih perangkat **Windows** pada pemilih perangkat Flutter, lalu tekan `F5`
atau pilih **Run > Start Debugging**. Untuk menjalankan versi web, pilih
perangkat **Chrome**.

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

## Penanganan galat API

`lib/services/api_service.dart` menerjemahkan respons HTTP menjadi galat aplikasi:

- Koneksi gagal dan timeout ditampilkan sebagai galat jaringan.
- Status `422` membawa pesan validasi per kolom; `409` menampilkan konflik.
- Status server seperti `500`, termasuk respons HTML yang bukan JSON, menjadi
  galat server dengan kode status.
- Galat tak terduga tidak disamarkan sebagai galat jaringan.
