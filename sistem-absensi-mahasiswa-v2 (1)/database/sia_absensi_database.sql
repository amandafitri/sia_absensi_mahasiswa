-- ============================================================================
-- DATABASE: Sistem Informasi Absensi Mahasiswa (SIA-Absensi Universitas)
-- Engine  : MySQL 8.0+ / MariaDB 10.4+ (Kompatibel dengan XAMPP / phpMyAdmin)
-- Charset : utf8mb4_unicode_ci
-- ============================================================================

CREATE DATABASE IF NOT EXISTS `sia_absensi`
  DEFAULT CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE `sia_absensi`;

SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------------------------------------------------------
-- 1. Tabel: system_settings (Pengaturan Profil Universitas & Akademik)
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS `system_settings`;
CREATE TABLE `system_settings` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `uni_name` VARCHAR(150) NOT NULL,
  `uni_logo_url` VARCHAR(255) DEFAULT NULL,
  `uni_address` TEXT,
  `uni_email` VARCHAR(120) DEFAULT NULL,
  `uni_phone` VARCHAR(30) DEFAULT NULL,
  `academic_year` VARCHAR(20) NOT NULL,
  `semester` ENUM('Ganjil', 'Genap') NOT NULL DEFAULT 'Genap',
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 2. Tabel: users (Akun Pengguna & RBAC)
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `name` VARCHAR(120) NOT NULL,
  `username` VARCHAR(60) NOT NULL,
  `email` VARCHAR(120) NOT NULL,
  `password_hash` VARCHAR(255) NOT NULL,
  `role` ENUM('Admin', 'Dosen', 'Mahasiswa') NOT NULL DEFAULT 'Mahasiswa',
  `status` ENUM('Aktif', 'Tidak aktif') NOT NULL DEFAULT 'Aktif',
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_users_username` (`username`),
  UNIQUE KEY `uq_users_email` (`email`),
  KEY `idx_users_role_status` (`role`, `status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 3. Tabel: lecturers (Data Master Dosen)
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS `lecturers`;
CREATE TABLE `lecturers` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` INT UNSIGNED DEFAULT NULL,
  `nidn` VARCHAR(30) NOT NULL,
  `nama` VARCHAR(120) NOT NULL,
  `fakultas` VARCHAR(120) NOT NULL,
  `prodi` VARCHAR(120) NOT NULL,
  `email` VARCHAR(120) NOT NULL,
  `status` ENUM('Aktif', 'Tidak aktif') NOT NULL DEFAULT 'Aktif',
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_lecturers_nidn` (`nidn`),
  UNIQUE KEY `uq_lecturers_email` (`email`),
  KEY `idx_lecturers_user_id` (`user_id`),
  CONSTRAINT `fk_lecturers_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 4. Tabel: classes (Data Master Kelas)
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS `classes`;
CREATE TABLE `classes` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `kode` VARCHAR(20) NOT NULL,
  `nama` VARCHAR(100) NOT NULL,
  `prodi` VARCHAR(120) NOT NULL,
  `semester` TINYINT UNSIGNED NOT NULL,
  `wali_lecturer_id` INT UNSIGNED DEFAULT NULL,
  `kapasitas` SMALLINT UNSIGNED NOT NULL DEFAULT 40,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_classes_kode` (`kode`),
  KEY `idx_classes_wali` (`wali_lecturer_id`),
  CONSTRAINT `fk_classes_wali` FOREIGN KEY (`wali_lecturer_id`) REFERENCES `lecturers` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 5. Tabel: students (Data Master Mahasiswa)
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS `students`;
CREATE TABLE `students` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` INT UNSIGNED DEFAULT NULL,
  `nim` VARCHAR(30) NOT NULL,
  `nama` VARCHAR(120) NOT NULL,
  `fakultas` VARCHAR(120) NOT NULL,
  `prodi` VARCHAR(120) NOT NULL,
  `class_id` INT UNSIGNED NOT NULL,
  `semester` TINYINT UNSIGNED NOT NULL DEFAULT 1,
  `status` ENUM('Aktif', 'Tidak aktif') NOT NULL DEFAULT 'Aktif',
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_students_nim` (`nim`),
  KEY `idx_students_class_id` (`class_id`),
  KEY `idx_students_user_id` (`user_id`),
  CONSTRAINT `fk_students_class` FOREIGN KEY (`class_id`) REFERENCES `classes` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_students_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 6. Tabel: courses (Data Mata Kuliah)
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS `courses`;
CREATE TABLE `courses` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `kode` VARCHAR(20) NOT NULL,
  `nama` VARCHAR(150) NOT NULL,
  `sks` TINYINT UNSIGNED NOT NULL DEFAULT 3,
  `semester` TINYINT UNSIGNED NOT NULL DEFAULT 1,
  `prodi` VARCHAR(120) NOT NULL,
  `lecturer_id` INT UNSIGNED DEFAULT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_courses_kode` (`kode`),
  KEY `idx_courses_lecturer` (`lecturer_id`),
  CONSTRAINT `fk_courses_lecturer` FOREIGN KEY (`lecturer_id`) REFERENCES `lecturers` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 7. Tabel: schedules (Jadwal Perkuliahan)
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS `schedules`;
CREATE TABLE `schedules` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `hari` ENUM('Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu') NOT NULL,
  `jam_mulai` TIME NOT NULL,
  `jam_selesai` TIME NOT NULL,
  `course_id` INT UNSIGNED NOT NULL,
  `lecturer_id` INT UNSIGNED NOT NULL,
  `class_id` INT UNSIGNED NOT NULL,
  `ruangan` VARCHAR(60) NOT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_schedules_hari` (`hari`),
  KEY `idx_schedules_course` (`course_id`),
  KEY `idx_schedules_lecturer` (`lecturer_id`),
  KEY `idx_schedules_class` (`class_id`),
  CONSTRAINT `fk_schedules_course` FOREIGN KEY (`course_id`) REFERENCES `courses` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_schedules_lecturer` FOREIGN KEY (`lecturer_id`) REFERENCES `lecturers` (`id`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_schedules_class` FOREIGN KEY (`class_id`) REFERENCES `classes` (`id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 8. Tabel: attendance_records (Pencatatan & Riwayat Absensi)
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS `attendance_records`;
CREATE TABLE `attendance_records` (
  `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tanggal` DATE NOT NULL,
  `schedule_id` INT UNSIGNED NOT NULL,
  `student_id` INT UNSIGNED NOT NULL,
  `status` ENUM('Hadir', 'Izin', 'Sakit', 'Alpha') NOT NULL DEFAULT 'Hadir',
  `keterangan` VARCHAR(255) DEFAULT NULL,
  `recorded_by` INT UNSIGNED DEFAULT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_attendance_daily` (`tanggal`, `schedule_id`, `student_id`),
  KEY `idx_attendance_tanggal` (`tanggal`),
  KEY `idx_attendance_schedule` (`schedule_id`),
  KEY `idx_attendance_student` (`student_id`),
  KEY `idx_attendance_status` (`status`),
  CONSTRAINT `fk_attendance_schedule` FOREIGN KEY (`schedule_id`) REFERENCES `schedules` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_attendance_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_attendance_recorder` FOREIGN KEY (`recorded_by`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- 9. Tabel: leave_requests (Pengajuan Izin & Sakit Mahasiswa)
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS `leave_requests`;
CREATE TABLE `leave_requests` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `tanggal` DATE NOT NULL,
  `student_id` INT UNSIGNED NOT NULL,
  `jenis` ENUM('Izin', 'Sakit') NOT NULL,
  `keterangan` TEXT NOT NULL,
  `dokumen_url` VARCHAR(255) DEFAULT NULL,
  `status` ENUM('Menunggu persetujuan', 'Disetujui', 'Ditolak') NOT NULL DEFAULT 'Menunggu persetujuan',
  `verified_by` INT UNSIGNED DEFAULT NULL,
  `verified_at` TIMESTAMP NULL DEFAULT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_leaves_student` (`student_id`),
  KEY `idx_leaves_status` (`status`),
  CONSTRAINT `fk_leaves_student` FOREIGN KEY (`student_id`) REFERENCES `students` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_leaves_verifier` FOREIGN KEY (`verified_by`) REFERENCES `users` (`id`) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================================
-- VIEW: Rekapitulasi & Persentase Kehadiran Mahasiswa
-- ============================================================================
CREATE OR REPLACE VIEW `v_rekap_absensi_mahasiswa` AS
SELECT
  s.id AS student_id,
  s.nim,
  s.nama AS nama_mahasiswa,
  c.kode AS kode_kelas,
  s.prodi,
  SUM(CASE WHEN a.status = 'Hadir' THEN 1 ELSE 0 END) AS total_hadir,
  SUM(CASE WHEN a.status = 'Izin'  THEN 1 ELSE 0 END) AS total_izin,
  SUM(CASE WHEN a.status = 'Sakit' THEN 1 ELSE 0 END) AS total_sakit,
  SUM(CASE WHEN a.status = 'Alpha' THEN 1 ELSE 0 END) AS total_alpha,
  COUNT(a.id) AS total_pertemuan,
  ROUND(
    IF(COUNT(a.id) > 0, (SUM(CASE WHEN a.status = 'Hadir' THEN 1 ELSE 0 END) / COUNT(a.id)) * 100, 0),
    2
  ) AS persentase_kehadiran
FROM `students` s
JOIN `classes` c ON c.id = s.class_id
LEFT JOIN `attendance_records` a ON a.student_id = s.id
GROUP BY s.id, s.nim, s.nama, c.kode, s.prodi;

-- ============================================================================
-- SEED DATA AWAL (Sesuai Prototipe SIA-Absensi Universitas)
-- Catatan: Ganti password_hash dengan hash bcrypt/Argon2 dari backend produksi.
-- Demo credentials: admin/admin123 | dosen/dosen123 | mahasiswa/mhs123
-- ============================================================================

INSERT INTO `system_settings` (`id`, `uni_name`, `uni_logo_url`, `uni_address`, `uni_email`, `uni_phone`, `academic_year`, `semester`) VALUES
(1, 'Universitas Nusantara', NULL, 'Jl. Pendidikan No. 45, Bandung, Jawa Barat', 'info@univ-nusantara.ac.id', '(022) 7654321', '2025/2026', 'Genap');

INSERT INTO `users` (`id`, `name`, `username`, `email`, `password_hash`, `role`, `status`) VALUES
(1, 'Administrator Sistem', 'admin', 'admin@univ.ac.id', '$2y$10$demoHashAdmin123ReplaceInProduction', 'Admin', 'Aktif'),
(2, 'Dr. Hendra Wijaya, M.Kom', 'dosen', 'hendra@univ.ac.id', '$2y$10$demoHashDosen123ReplaceInProduction', 'Dosen', 'Aktif'),
(3, 'Andi Pratama', 'mahasiswa', 'andi@univ.ac.id', '$2y$10$demoHashMhs123ReplaceInProduction', 'Mahasiswa', 'Aktif');

INSERT INTO `lecturers` (`id`, `user_id`, `nidn`, `nama`, `fakultas`, `prodi`, `email`, `status`) VALUES
(1, 2, '0412058501', 'Dr. Hendra Wijaya, M.Kom', 'Fakultas Ilmu Komputer', 'Teknik Informatika', 'hendra@univ.ac.id', 'Aktif'),
(2, NULL, '0423088802', 'Siti Rahmawati, M.T', 'Fakultas Ilmu Komputer', 'Teknik Informatika', 'siti@univ.ac.id', 'Aktif'),
(3, NULL, '0409119003', 'Budi Santoso, M.Cs', 'Fakultas Ilmu Komputer', 'Sistem Informasi', 'budi.dosen@univ.ac.id', 'Aktif');

INSERT INTO `classes` (`id`, `kode`, `nama`, `prodi`, `semester`, `wali_lecturer_id`, `kapasitas`) VALUES
(1, 'TI-4A', 'Teknik Informatika 4A', 'Teknik Informatika', 4, 1, 40),
(2, 'TI-4B', 'Teknik Informatika 4B', 'Teknik Informatika', 4, 2, 40),
(3, 'SI-2A', 'Sistem Informasi 2A', 'Sistem Informasi', 2, 3, 35);

INSERT INTO `students` (`id`, `user_id`, `nim`, `nama`, `fakultas`, `prodi`, `class_id`, `semester`, `status`) VALUES
(1, 3, '2301001', 'Andi Pratama', 'Fakultas Ilmu Komputer', 'Teknik Informatika', 1, 4, 'Aktif'),
(2, NULL, '2301002', 'Budi Setiawan', 'Fakultas Ilmu Komputer', 'Teknik Informatika', 1, 4, 'Aktif'),
(3, NULL, '2301003', 'Citra Lestari', 'Fakultas Ilmu Komputer', 'Teknik Informatika', 1, 4, 'Aktif'),
(4, NULL, '2301004', 'Dinda Permata', 'Fakultas Ilmu Komputer', 'Teknik Informatika', 1, 4, 'Aktif'),
(5, NULL, '2301005', 'Eko Nugroho', 'Fakultas Ilmu Komputer', 'Teknik Informatika', 2, 4, 'Aktif'),
(6, NULL, '2301006', 'Fitri Handayani', 'Fakultas Ilmu Komputer', 'Sistem Informasi', 3, 2, 'Aktif');

INSERT INTO `courses` (`id`, `kode`, `nama`, `sks`, `semester`, `prodi`, `lecturer_id`) VALUES
(1, 'IF401', 'Pemrograman Web Lanjut', 3, 4, 'Teknik Informatika', 1),
(2, 'IF402', 'Basis Data Terdistribusi', 3, 4, 'Teknik Informatika', 2),
(3, 'SI201', 'Analisis Proses Bisnis', 3, 2, 'Sistem Informasi', 3);

INSERT INTO `schedules` (`id`, `hari`, `jam_mulai`, `jam_selesai`, `course_id`, `lecturer_id`, `class_id`, `ruangan`) VALUES
(1, 'Senin', '08:00:00', '10:30:00', 1, 1, 1, 'Lab Komputer 1'),
(2, 'Selasa', '10:30:00', '13:00:00', 2, 2, 1, 'Ruang B-204'),
(3, 'Rabu', '13:00:00', '15:30:00', 1, 1, 2, 'Lab Komputer 2'),
(4, 'Kamis', '08:00:00', '10:30:00', 3, 3, 3, 'Ruang A-102');

INSERT INTO `attendance_records` (`id`, `tanggal`, `schedule_id`, `student_id`, `status`, `recorded_by`) VALUES
(1, '2026-12-01', 1, 1, 'Hadir', 2),
(2, '2026-12-01', 1, 2, 'Izin',  2),
(3, '2026-12-01', 1, 3, 'Sakit', 2),
(4, '2026-12-01', 1, 4, 'Alpha', 2),
(5, '2026-12-07', 2, 1, 'Hadir', 1),
(6, '2026-12-07', 2, 2, 'Hadir', 1),
(7, '2026-12-07', 2, 3, 'Hadir', 1),
(8, '2026-12-07', 2, 4, 'Hadir', 1);

INSERT INTO `leave_requests` (`id`, `tanggal`, `student_id`, `jenis`, `keterangan`, `dokumen_url`, `status`, `verified_by`, `verified_at`) VALUES
(1, '2026-12-05', 1, 'Izin', 'Mengikuti lomba hackathon tingkat nasional', 'uploads/surat_tugas_lomba.pdf', 'Menunggu persetujuan', NULL, NULL),
(2, '2026-12-01', 3, 'Sakit', 'Demam tinggi, surat dokter terlampir', 'uploads/surat_dokter_citra.jpg', 'Disetujui', 1, '2026-12-01 09:30:00');
