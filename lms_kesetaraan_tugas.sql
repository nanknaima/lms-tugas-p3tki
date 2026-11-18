-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Waktu pembuatan: 22 Okt 2026 pada 15.47
-- Versi server: 10.4.32-MariaDB
-- Versi PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `lms_kesetaraan` data ini bukan data asli, hanya data dummy untuk testing
--
-- Struktur dari tabel `absensi`
--

CREATE TABLE `absensi` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `mapel_id` bigint(20) UNSIGNED NOT NULL,
  `murid_id` bigint(20) UNSIGNED NOT NULL,
  `tanggal` date NOT NULL,
  `status` enum('hadir','izin','sakit','alpa') NOT NULL,
  `keterangan` text DEFAULT NULL,
  `otomatis` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `absensi_mapel_id_murid_id_tanggal_unique` (`mapel_id`,`murid_id`,`tanggal`),
  KEY `absensi_murid_id_tanggal_index` (`murid_id`,`tanggal`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dumping data untuk tabel `absensi`
INSERT INTO `absensi` (`id`, `mapel_id`, `murid_id`, `tanggal`, `status`, `keterangan`, `otomatis`, `created_at`, `updated_at`) VALUES
(1, 2, 3, '2026-08-26', 'hadir', NULL, 0, '2026-09-16 14:43:29', '2026-09-16 14:43:29'),
(2, 2, 3, '2026-09-02', 'hadir', NULL, 0, '2026-09-16 14:43:29', '2026-09-16 14:43:29'),
(3, 2, 3, '2026-09-09', 'hadir', NULL, 0, '2026-09-16 14:43:29', '2026-09-16 14:43:29'),
(4, 2, 3, '2026-09-13', 'izin', 'Sakit ringan.', 0, '2026-09-16 14:43:29', '2026-09-16 14:43:29'),
(7, 2, 3, '2026-09-23', 'hadir', 'Otomatis: berkomentar di diskusi', 0, '2026-09-23 03:07:46', '2026-09-23 03:07:46'),
(9, 2, 3, '2026-09-25', 'hadir', 'Otomatis: membuka materi mapel', 1, '2026-09-25 00:45:29', '2026-09-25 00:45:29'),
(11, 14, 3, '2026-09-26', 'hadir', 'Otomatis: join pertemuan online \"coba\"', 1, '2026-09-26 01:55:52', '2026-09-26 01:55:52'),
(19, 2, 3, '2026-09-26', 'hadir', 'Otomatis: membuka materi mapel', 1, '2026-09-26 03:17:52', '2026-09-26 03:17:52'),
(20, 2, 3, '2026-09-30', 'hadir', 'Otomatis: membuka materi mapel', 1, '2026-09-30 13:13:16', '2026-09-30 13:13:16'),
(21, 16, 3, '2026-09-30', 'hadir', 'Otomatis: membuka materi mapel', 1, '2026-09-30 13:26:30', '2026-09-30 13:26:30');

-- --------------------------------------------------------

--
-- Struktur dari tabel `audit_log`
--

CREATE TABLE `audit_log` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` bigint(20) UNSIGNED DEFAULT NULL,
  `aksi` varchar(255) NOT NULL,
  `model` varchar(255) NOT NULL,
  `model_id` bigint(20) UNSIGNED DEFAULT NULL,
  `data_before` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`data_before`)),
  `data_after` longtext CHARACTER SET utf8mb4 COLLATE utf8mb4_bin DEFAULT NULL CHECK (json_valid(`data_after`)),
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  KEY `audit_log_user_id_foreign` (`user_id`),
  KEY `audit_log_model_model_id_index` (`model`,`model_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `bobot_nilai_config`
--

CREATE TABLE `bobot_nilai_config` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `mapel_id` bigint(20) UNSIGNED DEFAULT NULL,
  `bobot_tugas` decimal(5,2) NOT NULL DEFAULT 30.00,
  `bobot_kuis` decimal(5,2) NOT NULL DEFAULT 30.00,
  `bobot_absensi` decimal(5,2) NOT NULL DEFAULT 10.00,
  `bobot_ujian` decimal(5,2) NOT NULL DEFAULT 30.00,
  `passing_grade` decimal(5,2) NOT NULL DEFAULT 75.00,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `bobot_nilai_config_mapel_id_unique` (`mapel_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dumping data untuk tabel `bobot_nilai_config`
INSERT INTO `bobot_nilai_config` (`id`, `mapel_id`, `bobot_tugas`, `bobot_kuis`, `bobot_absensi`, `bobot_ujian`, `passing_grade`, `created_at`, `updated_at`) VALUES
(1, NULL, 30.00, 30.00, 10.00, 30.00, 75.00, '2026-09-17 11:54:03', '2026-09-17 11:54:03');

-- --------------------------------------------------------

--
-- Struktur dari tabel `chat_pesan`
--

CREATE TABLE `chat_pesan` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `pengguna_a_id` bigint(20) UNSIGNED NOT NULL,
  `pengguna_b_id` bigint(20) UNSIGNED NOT NULL,
  `pengirim_id` bigint(20) UNSIGNED NOT NULL,
  `pesan` text NOT NULL,
  `pinned` tinyint(1) NOT NULL DEFAULT 0,
  `dibaca_at` timestamp NULL DEFAULT NULL,
  `dihapus_untuk_a_at` timestamp NULL DEFAULT NULL,
  `dihapus_untuk_b_at` timestamp NULL DEFAULT NULL,
  `dihapus_untuk_semua_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `chat_pesan_pengirim_id_foreign` (`pengirim_id`),
  KEY `chat_pesan_pengguna_b_id_foreign` (`pengguna_b_id`),
  KEY `chat_pesan_pengguna_a_id_pengguna_b_id_index` (`pengguna_a_id`,`pengguna_b_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dumping data untuk tabel `chat_pesan`
INSERT INTO `chat_pesan` (`id`, `pengguna_a_id`, `pengguna_b_id`, `pengirim_id`, `pesan`, `pinned`, `dibaca_at`, `dihapus_untuk_a_at`, `dihapus_untuk_b_at`, `dihapus_untuk_semua_at`, `created_at`, `updated_at`) VALUES
(1, 3, 4, 3, 'hallo', 0, NULL, NULL, NULL, '2026-09-25 10:56:30', '2026-09-24 13:44:27', '2026-09-25 10:56:30'),
(2, 3, 4, 3, '🤣', 0, NULL, NULL, NULL, '2026-09-25 10:56:47', '2026-09-25 01:14:17', '2026-09-25 10:56:47');

-- --------------------------------------------------------

--
-- Struktur dari tabel `diskusi`
--

CREATE TABLE `diskusi` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `mapel_id` bigint(20) UNSIGNED NOT NULL,
  `materi_id` bigint(20) UNSIGNED DEFAULT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `pesan` text NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `diskusi_user_id_foreign` (`user_id`),
  KEY `diskusi_mapel_id_index` (`mapel_id`),
  KEY `diskusi_materi_id_index` (`materi_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dumping data untuk tabel `diskusi`
INSERT INTO `diskusi` (`id`, `mapel_id`, `materi_id`, `user_id`, `pesan`, `created_at`, `updated_at`) VALUES
(1, 2, NULL, 2, 'Menambahkan tugas \"Tugas Akhir Semester - Aljabar Linear\". Batas pengumpulan 26 Sep 2026 22:43. Jangan lupa dikerjakan ya!', '2026-09-16 14:43:29', '2026-09-16 14:43:29'),
(3, 2, NULL, 5, 'Siap Pak, dikerjakan sekarang.', '2026-09-16 14:43:29', '2026-09-16 14:43:29'),
(8, 2, 9, 3, 'terima kasih pak', '2026-09-23 03:19:01', '2026-09-23 03:19:01');

-- --------------------------------------------------------

--
-- Struktur dari tabel `diskusi_reaksi`
--

CREATE TABLE `diskusi_reaksi` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `diskusi_id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `emoji` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `diskusi_reaksi_diskusi_id_user_id_unique` (`diskusi_id`,`user_id`),
  KEY `diskusi_reaksi_user_id_foreign` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dumping data untuk tabel `diskusi_reaksi`
INSERT INTO `diskusi_reaksi` (`id`, `diskusi_id`, `user_id`, `emoji`, `created_at`, `updated_at`) VALUES
(2, 1, 4, '❤️', '2026-09-16 14:43:29', '2026-09-16 14:43:29'),
(3, 1, 5, '👍', '2026-09-16 14:43:29', '2026-09-16 14:43:29'),
(5, 1, 3, '🙏', '2026-09-22 13:13:49', '2026-09-22 13:14:17');

-- --------------------------------------------------------

--
-- Struktur dari tabel `guru_profile`
--

CREATE TABLE `guru_profile` (
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `mapel_id` bigint(20) UNSIGNED NOT NULL,
  `no_hp` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`user_id`),
  KEY `guru_profile_mapel_id_foreign` (`mapel_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dumping data untuk tabel `guru_profile`
INSERT INTO `guru_profile` (`user_id`, `mapel_id`, `no_hp`, `created_at`, `updated_at`) VALUES
(2, 2, NULL, '2026-09-16 14:43:28', '2026-09-16 14:43:28');

-- --------------------------------------------------------

--
-- Struktur dari tabel `jawaban_kuis`
--

CREATE TABLE `jawaban_kuis` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `kuis_id` bigint(20) UNSIGNED NOT NULL,
  `murid_id` bigint(20) UNSIGNED NOT NULL,
  `soal_id` bigint(20) UNSIGNED NOT NULL,
  `jawaban` text DEFAULT NULL,
  `skor` decimal(5,2) DEFAULT NULL,
  `auto_graded` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `jawaban_kuis_kuis_id_murid_id_soal_id_unique` (`kuis_id`,`murid_id`,`soal_id`),
  KEY `jawaban_kuis_murid_id_foreign` (`murid_id`),
  KEY `jawaban_kuis_soal_id_foreign` (`soal_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dumping data untuk tabel `jawaban_kuis`
INSERT INTO `jawaban_kuis` (`id`, `kuis_id`, `murid_id`, `soal_id`, `jawaban`, `skor`, `auto_graded`, `created_at`, `updated_at`) VALUES
(3, 24, 3, 16, 'y', 50.00, 1, '2026-09-30 13:32:33', '2026-09-30 13:32:37');

-- --------------------------------------------------------

--
-- Struktur dari tabel `kelas`
--

CREATE TABLE `kelas` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `nama_kelas` varchar(255) NOT NULL,
  `paket` enum('A','B','C') NOT NULL,
  `tingkat` varchar(255) NOT NULL,
  `wali_kelas_id` bigint(20) UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `kelas_wali_kelas_id_foreign` (`wali_kelas_id`),
  KEY `kelas_paket_tingkat_index` (`paket`,`tingkat`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dumping data untuk tabel `kelas`
INSERT INTO `kelas` (`id`, `nama_kelas`, `paket`, `tingkat`, `wali_kelas_id`, `created_at`, `updated_at`) VALUES
(1, 'Paket B - Kelas 1', 'B', '1', 2, '2026-09-16 14:43:28', '2026-09-16 14:43:28'),
(9, 'Kelas 1', 'A', '1', NULL, '2026-09-22 03:28:00', '2026-09-22 03:28:00'),
(10, 'Kelas 2', 'A', '2', NULL, '2026-09-22 03:28:00', '2026-09-22 03:28:00'),
(11, 'Kelas 3', 'A', '3', NULL, '2026-09-22 03:28:00', '2026-09-22 03:28:00'),
(12, 'Kelas 4', 'A', '4', NULL, '2026-09-22 03:28:00', '2026-09-22 03:28:00'),
(13, 'Kelas 5', 'A', '5', NULL, '2026-09-22 03:28:00', '2026-09-22 03:28:00'),
(15, 'Kelas 2', 'B', '2', NULL, '2026-09-22 03:28:00', '2026-09-22 03:28:00'),
(16, 'Kelas 3', 'B', '3', NULL, '2026-09-22 03:28:00', '2026-09-22 03:28:00'),
(17, 'Kelas 1', 'C', '1', NULL, '2026-09-22 03:28:00', '2026-09-22 03:28:00'),
(18, 'Kelas 2', 'C', '2', NULL, '2026-09-22 03:28:00', '2026-09-22 03:28:00'),
(19, 'Kelas 3', 'C', '3', NULL, '2026-09-22 03:28:00', '2026-09-22 03:28:00'),
(20, 'Kelas 6', 'A', '6', NULL, '2026-09-22 07:57:20', '2026-09-22 07:57:20');

-- --------------------------------------------------------

--
-- Struktur dari tabel `komponen_nilai`
--

CREATE TABLE `komponen_nilai` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `mapel_id` bigint(20) UNSIGNED NOT NULL,
  `nama` varchar(255) NOT NULL,
  `tipe` enum('manual','auto_tugas','auto_absensi') NOT NULL,
  `bobot_persen` decimal(5,2) NOT NULL,
  `urutan` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `komponen_nilai_mapel_id_foreign` (`mapel_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dumping data untuk tabel `komponen_nilai`
INSERT INTO `komponen_nilai` (`id`, `mapel_id`, `nama`, `tipe`, `bobot_persen`, `urutan`, `created_at`, `updated_at`) VALUES
(5, 2, 'tugas', 'auto_tugas', 20.00, 0, '2026-09-23 13:35:08', '2026-09-24 14:00:53'),
(6, 2, 'uts', 'auto_absensi', 30.00, 1, '2026-09-23 13:35:45', '2026-09-23 13:48:48'),
(7, 2, 'uas', 'manual', 30.00, 2, '2026-09-23 13:36:04', '2026-09-23 13:47:32'),
(8, 2, 'absensi', 'auto_absensi', 20.00, 3, '2026-09-23 14:08:53', '2026-09-23 14:08:53'),
(9, 14, 'tugas', 'auto_tugas', 30.00, 0, '2026-09-26 02:01:42', '2026-09-26 02:01:42'),
(10, 14, 'uts', 'auto_tugas', 20.00, 1, '2026-09-26 02:02:32', '2026-09-26 02:02:32'),
(11, 14, 'uas', 'auto_tugas', 30.00, 2, '2026-09-26 02:03:03', '2026-09-26 02:03:03'),
(12, 14, 'absensi', 'auto_absensi', 20.00, 3, '2026-09-26 02:03:31', '2026-09-26 02:03:31'),
(13, 1, 'tugas', 'auto_tugas', 30.00, 0, '2026-09-30 13:41:31', '2026-09-30 13:41:31'),
(14, 1, 'uts', 'auto_tugas', 50.00, 1, '2026-09-30 13:42:01', '2026-09-30 13:42:01'),
(15, 1, 'absensi', 'auto_absensi', 10.00, 2, '2026-09-30 13:42:53', '2026-09-30 13:42:53'),
(16, 1, 'uas', 'auto_tugas', 10.00, 3, '2026-09-30 13:43:13', '2026-09-30 13:43:13');

-- --------------------------------------------------------

--
-- Struktur dari tabel `kuis`
--

CREATE TABLE `kuis` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `mapel_id` bigint(20) UNSIGNED NOT NULL,
  `guru_id` bigint(20) UNSIGNED NOT NULL,
  `kelas_id` bigint(20) UNSIGNED NOT NULL,
  `judul` varchar(255) NOT NULL,
  `durasi_menit` int(10) UNSIGNED NOT NULL DEFAULT 30,
  `total_soal` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `random_soal` tinyint(1) NOT NULL DEFAULT 0,
  `mulai` datetime DEFAULT NULL,
  `selesai` datetime DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `kuis_mapel_id_foreign` (`mapel_id`),
  KEY `kuis_guru_id_foreign` (`guru_id`),
  KEY `kuis_kelas_id_foreign` (`kelas_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dumping data untuk tabel `kuis`
INSERT INTO `kuis` (`id`, `mapel_id`, `guru_id`, `kelas_id`, `judul`, `durasi_menit`, `total_soal`, `random_soal`, `mulai`, `selesai`, `created_at`, `updated_at`) VALUES
(22, 2, 2, 1, 'dasar demo', 30, 2, 0, '2026-09-26 12:03:00', '2026-09-26 12:20:00', '2026-09-26 04:04:16', '2026-09-26 04:05:30'),
(24, 2, 2, 1, 'percobaan', 30, 1, 1, '2026-09-30 21:30:00', '2026-09-30 21:37:00', '2026-09-30 13:31:00', '2026-09-30 13:32:05');

-- --------------------------------------------------------

--
-- Struktur dari tabel `mapel`
--

CREATE TABLE `mapel` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `nama_mapel` varchar(255) NOT NULL,
  `kode` varchar(255) NOT NULL,
  `paket` enum('A','B','C') NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `mapel_kode_unique` (`kode`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dumping data untuk tabel `mapel`
INSERT INTO `mapel` (`id`, `nama_mapel`, `kode`, `paket`, `created_at`, `updated_at`) VALUES
(1, 'Bahasa Indonesia', 'BINA-A', 'A', '2026-09-16 14:43:28', '2026-09-16 14:43:28'),
(2, 'Matematika', 'MTK-B', 'B', '2026-09-16 14:43:28', '2026-09-16 14:43:28'),
(3, 'Bahasa Inggris', 'BING-C', 'C', '2026-09-16 14:43:28', '2026-09-16 14:43:28'),
(7, 'Pendidikan Agama', 'AGM-A', 'A', '2026-09-22 03:28:00', '2026-09-22 03:28:00'),
(8, 'PPKn', 'PPKN-A', 'A', '2026-09-22 03:28:00', '2026-09-22 03:28:00'),
(9, 'Matematika', 'MTK-A', 'A', '2026-09-22 03:28:00', '2026-09-22 03:28:00'),
(10, 'IPA', 'IPA-A', 'A', '2026-09-22 03:28:00', '2026-09-22 03:28:00'),
(11, 'IPS', 'IPS-A', 'A', '2026-09-22 03:28:00', '2026-09-22 03:28:00'),
(12, 'Seni Budaya', 'SBD-A', 'A', '2026-09-22 03:28:00', '2026-09-22 03:28:00'),
(13, 'PJOK', 'PJOK-A', 'A', '2026-09-22 03:28:00', '2026-09-22 03:28:00'),
(14, 'Pendidikan Agama', 'AGM-B', 'B', '2026-09-22 03:28:00', '2026-09-22 03:28:00'),
(15, 'PPKn', 'PPKN-B', 'B', '2026-09-22 03:28:00', '2026-09-22 03:28:00'),
(16, 'Bahasa Indonesia', 'BINA-B', 'B', '2026-09-22 03:28:00', '2026-09-22 03:28:00'),
(17, 'IPA', 'IPA-B', 'B', '2026-09-22 03:28:00', '2026-09-22 03:28:00'),
(18, 'IPS', 'IPS-B', 'B', '2026-09-22 03:28:00', '2026-09-22 03:28:00'),
(19, 'Bahasa Inggris', 'BING-B', 'B', '2026-09-22 03:28:00', '2026-09-22 03:28:00'),
(20, 'Seni Budaya', 'SBD-B', 'B', '2026-09-22 03:28:00', '2026-09-22 03:28:00'),
(21, 'PJOK', 'PJOK-B', 'B', '2026-09-22 03:28:00', '2026-09-22 03:28:00'),
(23, 'Pendidikan Agama', 'AGM-C', 'C', '2026-09-22 03:28:00', '2026-09-22 03:28:00'),
(24, 'PPKn', 'PPKN-C', 'C', '2026-09-22 03:28:00', '2026-09-22 03:28:00'),
(25, 'Bahasa Indonesia', 'BINA-C', 'C', '2026-09-22 03:28:00', '2026-09-22 03:28:00'),
(26, 'Matematika', 'MTK-C', 'C', '2026-09-22 03:28:00', '2026-09-22 03:28:00'),
(27, 'Sejarah', 'SJR-C', 'C', '2026-09-22 03:28:00', '2026-09-22 03:28:00'),
(28, 'Prakarya', 'PKY-B', 'B', '2026-09-22 07:57:20', '2026-09-22 07:57:20');

-- --------------------------------------------------------

--
-- Struktur dari tabel `materi`
--

CREATE TABLE `materi` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `mapel_id` bigint(20) UNSIGNED NOT NULL,
  `kelas_id` bigint(20) UNSIGNED DEFAULT NULL,
  `guru_id` bigint(20) UNSIGNED NOT NULL,
  `judul` varchar(255) NOT NULL,
  `tipe` enum('pdf','video','link','teks','ppt','docx','gambar') NOT NULL,
  `file_url` varchar(255) DEFAULT NULL,
  `deskripsi` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `materi_guru_id_foreign` (`guru_id`),
  KEY `materi_mapel_id_index` (`mapel_id`),
  KEY `materi_kelas_id_foreign` (`kelas_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Dumping data untuk tabel `materi`
INSERT INTO `materi` (`id`, `mapel_id`, `kelas_id`, `guru_id`, `judul`, `tipe`, `file_url`, `deskripsi`, `created_at`, `updated_at`) VALUES
(1, 2, NULL, 2, 'Pengantar Aljabar Linear', 'pdf', NULL, 'Ringkasan materi pertemuan pertama: konsep dasar aljabar linear.', '2026-09-16 14:43:29', '2026-09-16 14:43:29'),
(9, 2, 1, 2, 'materi demo', 'pdf', 'materi/VZMfWdYJpgolztZXRntbAWIpGk4XTexBCrpMPVhP.pdf', 'hallo ini materi demo', '2026-09-22 14:52:27', '2026-09-22 14:52:27'),
(10, 2, 1, 2, 'coba', 'pdf', 'materi/w0VcfQfgqb8kavIxnmf7tTTahs6FFLWvgQ5ivFlW.pdf', 'dikerjakan ya', '2026-09-23 08:30:28', '2026-09-23 08:30:28'),
(11, 2, 1, 2, 'test materi', 'pdf', 'materi/wUFMxqIOgBeMHGE7zBa3f75czNKRX68Ry41EhSz1.pdf', 'mohon dikerjakan', '2026-09-30 13:25:28', '2026-09-30 13:25:28');

-- --------------------------------------------------------

--
-- Struktur dari tabel `materi_reaksi`


CREATE TABLE `materi_reaksi` (
  `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT,
  `materi_id` bigint(20) UNSIGNED NOT NULL,
  `user_id` bigint(20) UNSIGNED NOT NULL,
  `emoji` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `materi_reaksi_materi_id_user_id_unique` (`materi_id`,`user_id`),
  KEY `materi_reaksi_user_id_foreign` (`user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;