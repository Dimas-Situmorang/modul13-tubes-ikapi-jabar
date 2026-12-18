# IKAPI Jawa Barat Offline — Modul 13 Tugas Akhir

Satu repo berisi `backend/` (Laravel 12 + Sanctum) dan `mobile/` (Flutter + Cubit + SQLite). Proyek melanjutkan aplikasi Modul 12 dengan cache lokal untuk katalog, profil penerbit, sesi, dan tema.

## Menjalankan backend

```powershell
cd backend
Copy-Item .env.example .env
# Atur DB_DATABASE=db_ikapi_modul13 dan kredensial database
composer install
php artisan key:generate
php artisan migrate --seed
php artisan serve --host=0.0.0.0 --port=8000
```

## Menjalankan aplikasi

```powershell
cd mobile
flutter pub get
flutter run
```

Emulator Android memakai `http://10.0.2.2:8000/api`. Aplikasi menampilkan cache ketika offline dan memperbaruinya kembali setelah terhubung.
