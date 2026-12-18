# IKAPI Jawa Barat - Modul 13

Aplikasi Flutter untuk mengonsumsi REST API Laravel. Mode offline-first: **aktif**.

## Menjalankan
1. Jalankan backend Laravel pada port 8000 dan pastikan alamat di `lib/config/api_config.dart` sesuai perangkat.
2. Jalankan `flutter pub get` lalu `flutter run`.
3. Emulator Android memakai `http://10.0.2.2:8000/api`; perangkat fisik memakai IP LAN komputer.

Data buku, penerbit/peminjaman, sesi, dan tema disimpan pada SQLite. Saat tersambung kembali, Cubit memuat data terbaru dari API dan memperbarui cache.

Modul 13 mengacu pada backend Modul 11. Sampul dikirim sebagai `multipart/form-data`, dengan `_method=PATCH` untuk perubahan.
