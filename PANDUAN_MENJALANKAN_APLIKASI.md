# Panduan Menjalankan Aplikasi Henna Booking

Aplikasi ini terdiri dari dua bagian utama:
1. **Backend (Laravel)**: Menangani database dan logika bisnis (API).
2. **Frontend (Flutter)**: Aplikasi mobile untuk klien (User) dan Mitra Henna.

Berikut adalah langkah-langkah untuk menjalankan aplikasi secara lokal di komputer Anda.

---

## 1. Menyiapkan Backend (Laravel)

### Kebutuhan Sistem:
- PHP versi 8.2 atau lebih baru.
- MySQL Server (XAMPP, Laragon, dll).
- Composer.

### Langkah-langkah:
1. Buka aplikasi database Anda (misalnya XAMPP Control Panel, lalu jalankan **Apache** dan **MySQL**).
2. Buka aplikasi pengelola database (seperti phpMyAdmin atau DBeaver) dan buat database baru bernama `henna_booking`.
3. Buka Terminal atau Command Prompt, lalu arahkan ke folder backend:
   ```bash
   cd d:/BookingHena/backend_laravel
   ```
4. Instal dependensi PHP (jika baru pertama kali):
   ```bash
   composer install
   ```
5. Sesuaikan konfigurasi database di file `.env`:
   - Pastikan `DB_CONNECTION=mysql`
   - Pastikan `DB_DATABASE=henna_booking`
6. Lakukan migrasi database beserta data awal (Seeder):
   ```bash
   php artisan migrate:fresh --seed
   ```
7. Jalankan server backend lokal:
   ```bash
   php artisan serve
   ```
   *Biarkan terminal ini tetap terbuka.* Server akan berjalan di `http://127.0.0.1:8000`.

---

## 2. Menyiapkan Frontend (Flutter)

### Kebutuhan Sistem:
- Flutter SDK (versi terbaru).
- Android Studio (untuk Emulator) atau Handphone fisik dengan Mode Pengembang (Developer Mode) aktif.

### Langkah-langkah:
1. Buka Terminal atau Command Prompt *BARU* (jangan tutup terminal backend), lalu arahkan ke folder Flutter:
   ```bash
   cd d:/BookingHena/henna_booking
   ```
2. Unduh dependensi Flutter:
   ```bash
   flutter pub get
   ```
3. Sambungkan HP Anda melalui kabel USB, atau buka Emulator Android di komputer Anda.
4. Jalankan aplikasi:
   ```bash
   flutter run
   ```

*(Catatan: Jika Anda menjalankan di HP Fisik, pastikan Anda mengubah IP `10.0.2.2` pada file `lib/services/api_service.dart` menjadi alamat IP IPv4 WiFi komputer Anda, contohnya `192.168.1.5`.)*

---

## 3. Akun Percobaan (Testing Accounts)

Database Anda telah diisi dengan akun bawaan untuk mempermudah uji coba. Silakan login ke aplikasi menggunakan salah satu akun di bawah ini:

**Akun Pengguna (Pelanggan Biasa):**
- **Email:** `user@test.com`
- **Password:** `password123`
*(Gunakan ini untuk melihat daftar mitra, melihat detail produk, dan membuat pesanan).*

**Akun Mitra (Pemilik Jasa Henna):**
- **Email:** `mitra@test.com`
- **Password:** `password123`
*(Gunakan ini untuk melihat pesanan yang masuk, menambahkan layanan produk baru, dan mengelola galeri).*

Selamat mencoba!
