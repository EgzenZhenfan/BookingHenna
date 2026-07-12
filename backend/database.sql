CREATE DATABASE IF NOT EXISTS henna_booking;
USE henna_booking;

CREATE TABLE IF NOT EXISTS users (
    id_user INT AUTO_INCREMENT PRIMARY KEY,
    nama VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    no_hp VARCHAR(20) NOT NULL,
    role ENUM('user', 'mitra') DEFAULT 'user',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS mitra (
    id_mitra INT AUTO_INCREMENT PRIMARY KEY,
    id_user INT NOT NULL,
    nama_usaha VARCHAR(100) NOT NULL,
    alamat TEXT,
    kota VARCHAR(100),
    deskripsi TEXT,
    foto_profil VARCHAR(255),
    jam_operasional VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_user) REFERENCES users(id_user) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS kategori (
    id_kategori INT AUTO_INCREMENT PRIMARY KEY,
    nama_kategori VARCHAR(100) NOT NULL
);

-- Insert initial category data
INSERT INTO kategori (nama_kategori) VALUES 
('Jasa Henna'),
('Bridal Henna'),
('Arabic Henna'),
('White Henna'),
('Kids Henna')
ON DUPLICATE KEY UPDATE nama_kategori=VALUES(nama_kategori);

CREATE TABLE IF NOT EXISTS produk (
    id_produk INT AUTO_INCREMENT PRIMARY KEY,
    id_mitra INT NOT NULL,
    id_kategori INT NOT NULL,
    nama_produk VARCHAR(100) NOT NULL,
    harga DECIMAL(10,2) NOT NULL,
    deskripsi TEXT,
    foto VARCHAR(255),
    status ENUM('Aktif', 'Nonaktif') DEFAULT 'Aktif',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_mitra) REFERENCES mitra(id_mitra) ON DELETE CASCADE,
    FOREIGN KEY (id_kategori) REFERENCES kategori(id_kategori) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS booking (
    id_booking INT AUTO_INCREMENT PRIMARY KEY,
    id_produk INT NOT NULL,
    id_user INT NOT NULL,
    tanggal DATE NOT NULL,
    jam TIME NOT NULL,
    alamat TEXT NOT NULL,
    catatan TEXT,
    status ENUM('Pending', 'Diterima', 'Ditolak', 'Selesai') DEFAULT 'Pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_produk) REFERENCES produk(id_produk) ON DELETE CASCADE,
    FOREIGN KEY (id_user) REFERENCES users(id_user) ON DELETE CASCADE
);
