# Setup lokal

1. Pasang PHP 8.2+, Composer, MySQL/MariaDB, lalu jalankan MySQL.
2. Salin `.env.example` menjadi `.env`, isi koneksi database, dan jalankan `php artisan key:generate`.
3. Buat database sesuai `DB_DATABASE` (utf8mb4), lalu jalankan `composer install` dan `php artisan migrate --seed`.
4. Jalankan `php artisan serve --host=0.0.0.0 --port=8000`.
5. Untuk file sampul, Laravel menyimpannya di disk `local` (privat); akses sampul memakai endpoint API.
6. Impor Collection Postman di `postman/` dan atur `base_url`.

Jangan commit `.env`, `vendor/`, atau file upload. Untuk emulator Android, alamat server menjadi `http://10.0.2.2:8000/api`.
