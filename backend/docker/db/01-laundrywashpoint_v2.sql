-- =========================================================
-- DATABASE LAUNDRYWASHPOINT - V2 (disesuaikan dengan app mobile Fudtry Laundry)
-- MySQL / MariaDB (XAMPP)
-- Jalankan di phpMyAdmin (tab Import) atau MySQL client.
-- PERHATIAN: script ini DROP tabel lama. Backup dulu jika sudah ada data.
-- Password akun contoh (admin, kasir, pelanggan1): password
--
-- Ringkasan perubahan dari versi revisi sebelumnya:
--  users           : + email, + foto, no_hp dibuat UNIQUE (login via email / no HP)
--  layanan         : harga dan estimasi dipisah per kecepatan (reguler / express),
--                    satuan_hitung + 'pasang', data layanan mengikuti desain
--  status_pesanan  : disamakan dengan 9 tahap di app + Dibatalkan, + kolom deskripsi
--  pesanan         : + kecepatan, + pemisahan, + jadwal_jemput, + id_metode (metode dipilih)
--  detail_pesanan  : + jumlah_estimasi (jumlah = hasil timbang / dasar tagihan)
--  notifikasi      : TABEL BARU (status dibaca + bisa dihapus dari app)
--  views           : pesanan batal tidak dihitung di rekap; belum selesai = status bukan 9/10
--  Data transaksi contoh DIHAPUS supaya app mulai kosong.
-- =========================================================

CREATE DATABASE IF NOT EXISTS laundrywashpoint
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE laundrywashpoint;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS notifikasi;
DROP TABLE IF EXISTS pembayaran;
DROP TABLE IF EXISTS riwayat_status;
DROP TABLE IF EXISTS detail_pesanan;
DROP TABLE IF EXISTS pesanan;
DROP TABLE IF EXISTS metode_pembayaran;
DROP TABLE IF EXISTS status_pesanan;
DROP TABLE IF EXISTS layanan;
DROP TABLE IF EXISTS kategori_layanan;
DROP TABLE IF EXISTS pelanggan;
DROP TABLE IF EXISTS users;
SET FOREIGN_KEY_CHECKS = 1;

-- 1. USERS
-- Login app: email ATAU no_hp ATAU username. Untuk pelanggan baru, isi username = email.
CREATE TABLE users (
    id_user INT AUTO_INCREMENT PRIMARY KEY,
    nama_user VARCHAR(100) NOT NULL,
    username VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(100) NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('admin','kasir','pelanggan') NOT NULL DEFAULT 'pelanggan',
    no_hp VARCHAR(20) NULL UNIQUE,
    foto VARCHAR(255) NULL,
    aktif BOOLEAN NOT NULL DEFAULT TRUE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- 2. PELANGGAN
CREATE TABLE pelanggan (
    id_pelanggan INT AUTO_INCREMENT PRIMARY KEY,
    id_user INT NULL UNIQUE,
    nama_pelanggan VARCHAR(100) NOT NULL,
    no_hp VARCHAR(20) NOT NULL,
    alamat TEXT NULL,
    catatan TEXT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_pelanggan_user FOREIGN KEY (id_user)
        REFERENCES users(id_user) ON UPDATE CASCADE ON DELETE SET NULL,
    INDEX idx_pelanggan_no_hp (no_hp)
) ENGINE=InnoDB;

-- 3. KATEGORI LAYANAN
CREATE TABLE kategori_layanan (
    id_kategori INT AUTO_INCREMENT PRIMARY KEY,
    nama_kategori VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;

-- 4. LAYANAN (harga dan estimasi per kecepatan)
CREATE TABLE layanan (
    id_layanan INT AUTO_INCREMENT PRIMARY KEY,
    id_kategori INT NOT NULL,
    nama_layanan VARCHAR(100) NOT NULL,
    satuan_hitung ENUM('kg','pcs','pasang') NOT NULL,
    harga_reguler DECIMAL(12,2) NOT NULL,
    harga_express DECIMAL(12,2) NOT NULL,
    estimasi_reguler_jam INT NOT NULL DEFAULT 48,
    estimasi_express_jam INT NOT NULL DEFAULT 24,
    aktif BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT fk_layanan_kategori FOREIGN KEY (id_kategori)
        REFERENCES kategori_layanan(id_kategori) ON UPDATE CASCADE ON DELETE RESTRICT,
    INDEX idx_layanan_kategori (id_kategori)
) ENGINE=InnoDB;

-- 5. STATUS PESANAN (urutan 1-9 = timeline di app, 10 = dibatalkan)
CREATE TABLE status_pesanan (
    id_status INT AUTO_INCREMENT PRIMARY KEY,
    nama_status VARCHAR(50) NOT NULL UNIQUE,
    deskripsi VARCHAR(150) NOT NULL,
    urutan INT NOT NULL,
    kirim_notifikasi BOOLEAN NOT NULL DEFAULT FALSE
) ENGINE=InnoDB;

-- 6. METODE PEMBAYARAN
CREATE TABLE metode_pembayaran (
    id_metode INT AUTO_INCREMENT PRIMARY KEY,
    nama_metode VARCHAR(50) NOT NULL UNIQUE,
    aktif BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;

-- 7. PESANAN
-- jumlah_kantong = "koli" di app. berat = berat aktual hasil timbang (NULL sebelum ditimbang).
-- subtotal dan total_tagihan = 0 sampai pesanan ditimbang. Antar jemput gratis (total = subtotal).
-- id_metode = metode yang dipilih pelanggan; status_bayar berubah 'lunas' saat dibayar/dikonfirmasi.
CREATE TABLE pesanan (
    id_pesanan INT AUTO_INCREMENT PRIMARY KEY,
    no_pesanan VARCHAR(30) NOT NULL UNIQUE,
    id_pelanggan INT NOT NULL,
    id_kasir INT NULL,
    id_status INT NOT NULL,
    sumber_order ENUM('kasir','aplikasi','whatsapp') NOT NULL DEFAULT 'kasir',
    kecepatan ENUM('reguler','express') NOT NULL DEFAULT 'reguler',
    pemisahan ENUM('digabung','pisahkan_warna') NOT NULL DEFAULT 'digabung',
    alamat TEXT NOT NULL,
    jadwal_jemput DATETIME NULL,
    jumlah_kantong INT NOT NULL DEFAULT 1,
    berat DECIMAL(8,2) NULL,
    id_metode INT NULL,
    tgl_masuk DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    tgl_selesai DATETIME NULL,
    tgl_diambil DATETIME NULL,
    subtotal DECIMAL(12,2) NOT NULL DEFAULT 0,
    total_tagihan DECIMAL(12,2) NOT NULL DEFAULT 0,
    status_bayar ENUM('belum','lunas') NOT NULL DEFAULT 'belum',
    catatan TEXT NULL,
    CONSTRAINT fk_pesanan_pelanggan FOREIGN KEY (id_pelanggan)
        REFERENCES pelanggan(id_pelanggan) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_pesanan_kasir FOREIGN KEY (id_kasir)
        REFERENCES users(id_user) ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT fk_pesanan_status FOREIGN KEY (id_status)
        REFERENCES status_pesanan(id_status) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_pesanan_metode FOREIGN KEY (id_metode)
        REFERENCES metode_pembayaran(id_metode) ON UPDATE CASCADE ON DELETE SET NULL,
    INDEX idx_pesanan_pelanggan (id_pelanggan),
    INDEX idx_pesanan_status (id_status),
    INDEX idx_pesanan_tgl_masuk (tgl_masuk)
) ENGINE=InnoDB;

-- 8. DETAIL PESANAN
-- jumlah_estimasi = perkiraan dari pelanggan (tidak berubah).
-- jumlah          = jumlah yang ditagih (awalnya = estimasi, diganti hasil timbang).
CREATE TABLE detail_pesanan (
    id_detail INT AUTO_INCREMENT PRIMARY KEY,
    id_pesanan INT NOT NULL,
    id_layanan INT NOT NULL,
    jumlah_estimasi DECIMAL(8,2) NOT NULL,
    jumlah DECIMAL(8,2) NOT NULL,
    harga_satuan DECIMAL(12,2) NOT NULL,
    subtotal DECIMAL(12,2) NOT NULL DEFAULT 0,
    catatan_item TEXT NULL,
    CONSTRAINT fk_detail_pesanan FOREIGN KEY (id_pesanan)
        REFERENCES pesanan(id_pesanan) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_detail_layanan FOREIGN KEY (id_layanan)
        REFERENCES layanan(id_layanan) ON UPDATE CASCADE ON DELETE RESTRICT,
    INDEX idx_detail_pesanan (id_pesanan)
) ENGINE=InnoDB;

-- 9. RIWAYAT STATUS (sumber timeline "Perjalanan Pesanan" di app)
CREATE TABLE riwayat_status (
    id_riwayat INT AUTO_INCREMENT PRIMARY KEY,
    id_pesanan INT NOT NULL,
    id_status INT NOT NULL,
    id_user INT NOT NULL,
    waktu DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    catatan TEXT NULL,
    CONSTRAINT fk_riwayat_pesanan FOREIGN KEY (id_pesanan)
        REFERENCES pesanan(id_pesanan) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_riwayat_status FOREIGN KEY (id_status)
        REFERENCES status_pesanan(id_status) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_riwayat_user FOREIGN KEY (id_user)
        REFERENCES users(id_user) ON UPDATE CASCADE ON DELETE RESTRICT,
    INDEX idx_riwayat_pesanan_waktu (id_pesanan, waktu)
) ENGINE=InnoDB;

-- 10. PEMBAYARAN (dicatat saat benar-benar dibayar: QRIS langsung, tunai setelah dikonfirmasi)
CREATE TABLE pembayaran (
    id_pembayaran INT AUTO_INCREMENT PRIMARY KEY,
    id_pesanan INT NOT NULL,
    id_metode INT NOT NULL,
    id_user INT NOT NULL,
    jenis ENUM('belum lunas','pelunasan') NOT NULL DEFAULT 'pelunasan',
    jumlah DECIMAL(12,2) NOT NULL,
    tgl_bayar DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_pembayaran_pesanan FOREIGN KEY (id_pesanan)
        REFERENCES pesanan(id_pesanan) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_pembayaran_metode FOREIGN KEY (id_metode)
        REFERENCES metode_pembayaran(id_metode) ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_pembayaran_user FOREIGN KEY (id_user)
        REFERENCES users(id_user) ON UPDATE CASCADE ON DELETE RESTRICT,
    INDEX idx_pembayaran_pesanan (id_pesanan)
) ENGINE=InnoDB;

-- 11. NOTIFIKASI (BARU) - tab Notifikasi di app: dibaca / belum, dan bisa dihapus
CREATE TABLE notifikasi (
    id_notifikasi INT AUTO_INCREMENT PRIMARY KEY,
    id_user INT NOT NULL,
    id_pesanan INT NULL,
    id_status INT NULL,
    judul VARCHAR(100) NOT NULL,
    isi VARCHAR(255) NOT NULL,
    dibaca BOOLEAN NOT NULL DEFAULT FALSE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_notifikasi_user FOREIGN KEY (id_user)
        REFERENCES users(id_user) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_notifikasi_pesanan FOREIGN KEY (id_pesanan)
        REFERENCES pesanan(id_pesanan) ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_notifikasi_status FOREIGN KEY (id_status)
        REFERENCES status_pesanan(id_status) ON UPDATE CASCADE ON DELETE SET NULL,
    INDEX idx_notifikasi_user_waktu (id_user, created_at)
) ENGINE=InnoDB;

-- =========================================================
-- DATA MASTER
-- Password hash bcrypt untuk password contoh "password".
-- Ganti password setelah aplikasi mulai digunakan.
-- =========================================================
INSERT INTO users
(id_user, nama_user, username, email, password_hash, role, no_hp, aktif)
VALUES
(1, 'Administrator Laundry', 'admin', 'admin@fudtry.test', '$2y$10$HlBsXI.Str7pTCOQHDqxje00R4GWBTIx8U3ckMTx69Q/NeKp2Ib0m', 'admin', '081200000001', 1),
(2, 'Kasir Laundry', 'kasir', 'kasir@fudtry.test', '$2y$10$HlBsXI.Str7pTCOQHDqxje00R4GWBTIx8U3ckMTx69Q/NeKp2Ib0m', 'kasir', '081200000002', 1),
(3, 'Jaka Sembung', 'pelanggan1', 'jakasembung123@gmail.com', '$2y$10$HlBsXI.Str7pTCOQHDqxje00R4GWBTIx8U3ckMTx69Q/NeKp2Ib0m', 'pelanggan', '08674563524', 1);

INSERT INTO pelanggan
(id_pelanggan, id_user, nama_pelanggan, no_hp, alamat, catatan)
VALUES
(1, 3, 'Jaka Sembung', '08674563524', 'Kaliabang Tengah, Bekasi Utara, Kota Bekasi, Jawa Barat', 'Akun pelanggan aplikasi'),
(2, NULL, 'Budi Santoso', '081200000004', 'Jl. Mawar No. 5, Takokak', 'Pelanggan walk-in'),
(3, NULL, 'Siti Aminah', '081200000005', 'Jl. Kenanga No. 8, Takokak', NULL),
(4, NULL, 'Dewi Lestari', '081200000006', 'Jl. Anggrek No. 12, Takokak', 'Pisahkan pakaian putih');

INSERT INTO kategori_layanan (id_kategori, nama_kategori) VALUES
(1, 'Kiloan'),
(2, 'Satuan');

-- Layanan mengikuti desain Figma. Layanan lain cukup di-INSERT, app otomatis menampilkannya.
INSERT INTO layanan
(id_layanan, id_kategori, nama_layanan, satuan_hitung,
 harga_reguler, harga_express, estimasi_reguler_jam, estimasi_express_jam, aktif)
VALUES
(1, 1, 'Cuci Saja',     'kg',     5000,  7000,  48, 24, 1),
(2, 1, 'Cuci Setrika',  'kg',     8000,  10000, 48, 24, 1),
(3, 2, 'Cuci Sepatu',   'pasang', 25000, 30000, 48, 24, 1),
(4, 2, 'Cuci Selimut',  'pcs',    20000, 25000, 48, 24, 1);

INSERT INTO status_pesanan
(id_status, nama_status, deskripsi, urutan, kirim_notifikasi)
VALUES
(1,  'Menunggu Dijemput',    'Pesanan diterima, menunggu kurir menjemput',            1,  1),
(2,  'Dijemput',             'Kurir sudah menjemput pakaian kamu',                    2,  1),
(3,  'Diterima di Laundry',  'Pakaian sudah sampai di laundry dan sedang ditimbang',  3,  1),
(4,  'Menunggu Pembayaran',  'Silakan pilih metode pembayaran',                       4,  1),
(5,  'Dicuci',               'Pakaian sedang dicuci',                                 5,  1),
(6,  'Dikeringkan',          'Pakaian sedang dikeringkan',                            6,  1),
(7,  'Siap Dikirim',         'Pakaian siap dikirim',                                  7,  1),
(8,  'Dalam Pengiriman',     'Pakaian dalam perjalanan pengiriman',                   8,  1),
(9,  'Selesai',              'Pesanan selesai, terima kasih',                         9,  1),
(10, 'Dibatalkan',           'Pesanan dibatalkan',                                    10, 1);

INSERT INTO metode_pembayaran (id_metode, nama_metode, aktif) VALUES
(1, 'Tunai', 1),
(2, 'QRIS', 1);

-- (Tidak ada data transaksi contoh: tabel pesanan, detail_pesanan, riwayat_status,
--  pembayaran, notifikasi dibiarkan kosong supaya app mulai dari kosong.)

-- =========================================================
-- VIEW UNTUK LAPORAN
-- =========================================================
CREATE OR REPLACE VIEW v_rekap_harian AS
SELECT DATE(p.tgl_masuk) AS tanggal,
       COUNT(p.id_pesanan) AS jumlah_pesanan,
       SUM(p.total_tagihan) AS total_tagihan
FROM pesanan p
WHERE p.id_status <> 10
GROUP BY DATE(p.tgl_masuk);

CREATE OR REPLACE VIEW v_pesanan_belum_diambil AS
SELECT p.id_pesanan, p.no_pesanan, pl.nama_pelanggan, pl.no_hp,
       p.alamat, sp.nama_status, p.total_tagihan, p.status_bayar
FROM pesanan p
JOIN pelanggan pl ON pl.id_pelanggan = p.id_pelanggan
JOIN status_pesanan sp ON sp.id_status = p.id_status
WHERE p.id_status NOT IN (9, 10);

-- Pemeriksaan isi tabel setelah import
SELECT 'users' AS nama_tabel, COUNT(*) AS jumlah_data FROM users
UNION ALL SELECT 'pelanggan', COUNT(*) FROM pelanggan
UNION ALL SELECT 'kategori_layanan', COUNT(*) FROM kategori_layanan
UNION ALL SELECT 'layanan', COUNT(*) FROM layanan
UNION ALL SELECT 'status_pesanan', COUNT(*) FROM status_pesanan
UNION ALL SELECT 'metode_pembayaran', COUNT(*) FROM metode_pembayaran
UNION ALL SELECT 'pesanan', COUNT(*) FROM pesanan
UNION ALL SELECT 'detail_pesanan', COUNT(*) FROM detail_pesanan
UNION ALL SELECT 'riwayat_status', COUNT(*) FROM riwayat_status
UNION ALL SELECT 'pembayaran', COUNT(*) FROM pembayaran
UNION ALL SELECT 'notifikasi', COUNT(*) FROM notifikasi;
