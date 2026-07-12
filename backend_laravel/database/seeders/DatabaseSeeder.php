<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;
use App\Models\User;
use App\Models\Mitra;
use App\Models\Kategori;

class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        // Seed Kategoris
        $kategoris = [
            'Jasa Henna',
            'Bridal Henna',
            'Arabic Henna',
            'White Henna',
            'Kids Henna'
        ];

        foreach ($kategoris as $kategori) {
            Kategori::create(['nama_kategori' => $kategori]);
        }

        // Seed Mitra User
        $mitraUser = User::create([
            'name' => 'Mitra Test',
            'email' => 'mitra@test.com',
            'password' => Hash::make('password123'),
            'no_hp' => '08123456789',
            'role' => 'mitra',
        ]);

        Mitra::create([
            'user_id' => $mitraUser->id,
            'nama_usaha' => 'Henna Cantik',
            'alamat' => 'Jl. Sudirman No 1',
            'kota' => 'Jakarta',
            'deskripsi' => 'Melayani jasa henna terbaik',
            'jam_operasional' => '09:00 - 17:00'
        ]);

        // Seed Normal User
        User::create([
            'name' => 'User Test',
            'email' => 'user@test.com',
            'password' => Hash::make('password123'),
            'no_hp' => '08987654321',
            'role' => 'user',
        ]);
    }
}
