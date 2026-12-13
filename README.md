# AttendaCore Mobile

AttendaCore Mobile adalah aplikasi Android untuk membantu karyawan mencatat
kehadiran, melihat riwayat, dan mengelola informasi akun.

## Fitur

- Masuk dan mendaftar sebagai karyawan.
- Mencatat absen masuk atau pulang dengan satu foto selfie dan lokasi GPS.
- Memeriksa jarak terhadap lokasi kerja sebelum mengirim absensi.
- Melihat ringkasan kehadiran, riwayat per bulan, dan detail catatan.
- Mengajukan serta memantau koreksi kehadiran.
- Melihat informasi akun dan lokasi kerja, menyalin ID karyawan, serta
  memperbarui profil dari server.
- Mengubah PIN, mengganti tema, dan membuka pusat bantuan.

## Teknologi

- Flutter dan Dart untuk aplikasi Android.
- Camera dan Image Picker untuk pengambilan selfie.
- Geolocator untuk membaca koordinat serta akurasi GPS.
- REST API untuk autentikasi dan data kehadiran.
- Flutter Secure Storage untuk menyimpan token sesi pada perangkat.

## Struktur folder

```text
android/  Konfigurasi aplikasi Android
lib/      Kode sumber aplikasi Flutter
test/     Pengujian widget dan fitur
```

## Menjalankan aplikasi

Persyaratan: Flutter SDK, Android SDK, dan emulator atau perangkat Android.

```powershell
flutter pub get
flutter run
```

Aplikasi memakai konfigurasi API yang tersedia saat build. Untuk pengembangan
dengan server lokal, alamat API dapat dioverride melalui
`--dart-define=API_BASE_URL=...`.

## Build APK

```powershell
flutter build apk --release
```

File hasil build berada di `build\app\outputs\flutter-apk\app-release.apk`.

## Pengujian

```powershell
flutter test
flutter analyze
```

## Batasan dan keamanan

- Foto selfie dikirim bersama permintaan absensi; aplikasi tidak melakukan
  pencocokan wajah atau liveness.
- Validasi lokasi dari aplikasi adalah pemeriksaan awal. Keputusan absensi
  harus tetap divalidasi oleh layanan server.
- Keberhasilan absensi bergantung pada konfigurasi dan ketersediaan layanan
  server.
- Notifikasi push dan konfigurasi iOS belum disiapkan.
- Jangan menaruh token, password, kredensial database, atau secret di source
  Flutter maupun `--dart-define`; nilai yang dikompilasi ke APK dapat diekstrak.
- `.gitignore` mengecualikan konfigurasi lokal, kunci signing, database lokal,
  foto absensi, APK/AAB, dan hasil build.
