<?php

namespace Database\Seeders;

use App\Models\Book;
use App\Models\Publisher;
use App\Models\User;
use Illuminate\Database\Seeder;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        $user = User::firstOrCreate(['email' => 'demo@ikapijabar.test'], ['name' => 'Demo IKAPI', 'password' => 'praktikum123']);
        $publisher = Publisher::firstOrCreate(['user_id' => $user->id], ['nama' => 'Pustaka Jabar', 'kota' => 'Bandung', 'deskripsi' => 'Katalog contoh penerbit IKAPI Jawa Barat.']);
        foreach ([['Langkah Kecil di Tanah Pasundan', 'Rina Pratiwi', 'Cerita keluarga dan kebudayaan Jawa Barat.', 68000, 12], ['Mengenal Bandung', 'Dedi Kurniawan', 'Catatan sejarah kota Bandung.', 55000, 8], ['Ruang Baca Kita', 'Nadia Salsabila', 'Esai tentang literasi dan komunitas.', 72000, 5]] as [$title,$author,$description,$price,$stock]) {
            Book::firstOrCreate(['publisher_id' => $publisher->id, 'title' => $title], ['author_name' => $author, 'description' => $description, 'price' => $price, 'stock' => $stock]);
        }
    }
}
