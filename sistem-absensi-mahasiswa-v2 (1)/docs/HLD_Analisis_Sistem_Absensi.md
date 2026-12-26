# High-Level Design (HLD)
## Sistem Informasi Absensi Mahasiswa Berbasis Web (SIA-Absensi Universitas)

---

## 1. Tujuan & Ruang Lingkup Sistem
**SIA-Absensi** adalah sistem informasi berbasis web yang dirancang untuk mendigitalisasi proses pencatatan kehadiran mahasiswa, pengelolaan jadwal kuliah, pengajuan izin/sakit, serta pelaporan rekapitulasi absensi di lingkungan perguruan tinggi. Sistem ini melayani tiga peran utama (**Admin**, **Dosen**, dan **Mahasiswa**) dengan mekanisme kontrol akses berbasis peran (*Role-Based Access Control / RBAC*).

---

## 2. Arsitektur Sistem (High-Level Architecture)

```text
+-------------------------------------------------------------------+
|                        CLIENT / PRESENTATION                      |
|   Browser (Desktop / Tablet / Mobile) - SPA Responsive UI         |
|   [Admin Portal]      [Dosen Portal]      [Mahasiswa Portal]      |
+---------------------------------+---------------------------------+
                                  | HTTPS (REST API / JSON)
                                  v
+-------------------------------------------------------------------+
|                     APPLICATION / API GATEWAY                     |
|   Authentication (JWT / Session) & RBAC Middleware                |
+---------------------------------+---------------------------------+
                                  |
        +-------------------------+-------------------------+
        v                         v                         v
+---------------+       +-------------------+     +-----------------+
| Core Academic |       | Attendance Engine |     | Reporting &     |
| Service       |       | - Input Absensi   |     | Document Svc    |
| - Mahasiswa   |       | - Riwayat Absensi |     | - Rekap & %     |
| - Dosen/Kelas |       | - Pengajuan Izin  |     | - Export Excel  |
| - Matkul/Jdwl |       | - Approval Flow   |     | - Upload Surat  |
+-------+-------+       +---------+---------+     +--------+--------+
        |                         |                        |
        +-------------------------+------------------------+
                                  v
+-------------------------------------------------------------------+
|                       DATA & STORAGE LAYER                        |
|   Relational DB (PostgreSQL / MySQL)  |  Object Storage (Dokumen) |
+-------------------------------------------------------------------+
```

> **Catatan Implementasi Prototipe:** Pada paket ZIP ini, seluruh modul antarmuka dan alur bisnis berjalan secara penuh di sisi klien (*Client-Side Prototype*) menggunakan `index.html` dengan `localStorage` sebagai simulasi basis data agar dapat langsung dijalankan tanpa instalasi server.

---

## 3. Matriks Hak Akses (Role-Based Access Control)

| Modul / Fitur | Admin | Dosen | Mahasiswa |
| :--- | :---: | :---: | :---: |
| **Dashboard & Statistik** | Seluruh Universitas | Ringkasan Kelas | Ringkasan Pribadi |
| **Data Master (Mahasiswa, Dosen, Kelas)** | CRUD + Import/Export | - | - |
| **Mata Kuliah** | CRUD | Lihat | - |
| **Jadwal Perkuliahan** | CRUD + Filter | Lihat + Filter | Lihat + Filter |
| **Absensi Mahasiswa** | Input, Edit, Riwayat | Input, Edit, Riwayat | Lihat Riwayat Pribadi |
| **Laporan & Rekap Absensi** | Semua Filter + Export | Filter Kelas/Matkul | Rekap Pribadi |
| **Pengajuan Izin / Sakit** | Verifikasi (Approve/Reject) | Verifikasi (Approve/Reject) | Ajukan + Upload Surat |
| **Pengelolaan Akun Pengguna** | CRUD, Reset PW, Aktif/Nonaktif | - | - |
| **Pengaturan Sistem** | Profil Univ, TA/Smt, Akun | Profil & Ubah Password | Profil & Ubah Password |

---

## 4. Desain Basis Data Konseptual (ERD Ringkas)

1. **`users`**: `id (PK)`, `name`, `username (UNIQUE)`, `email (UNIQUE)`, `password_hash`, `role (Admin|Dosen|Mahasiswa)`, `status`, `created_at`
2. **`students`**: `id (PK)`, `nim (UNIQUE)`, `nama`, `fakultas`, `prodi`, `class_id (FK)`, `semester`, `status`
3. **`lecturers`**: `id (PK)`, `nidn (UNIQUE)`, `nama`, `fakultas`, `prodi`, `email`, `status`
4. **`classes`**: `id (PK)`, `kode (UNIQUE)`, `nama`, `prodi`, `semester`, `wali_lecturer_id (FK)`, `kapasitas`
5. **`courses`**: `id (PK)`, `kode (UNIQUE)`, `nama`, `sks`, `semester`, `prodi`, `lecturer_id (FK)`
6. **`schedules`**: `id (PK)`, `hari`, `jam_mulai`, `jam_selesai`, `course_id (FK)`, `lecturer_id (FK)`, `class_id (FK)`, `ruangan`
7. **`attendance_records`**: `id (PK)`, `tanggal`, `schedule_id (FK)`, `student_id (FK)`, `status (Hadir|Izin|Sakit|Alpha)`, `recorded_by (FK)`
8. **`leave_requests`**: `id (PK)`, `tanggal`, `student_id (FK)`, `jenis (Izin|Sakit)`, `keterangan`, `dokumen_url`, `status (Menunggu|Disetujui|Ditolak)`, `verified_by (FK)`
9. **`system_settings`**: `id (PK)`, `uni_name`, `uni_logo_url`, `uni_address`, `uni_email`, `uni_phone`, `academic_year`, `semester`

---

## 5. Alur Bisnis Utama (Core Workflows)

1. **Autentikasi & Otorisasi:** Pengguna memasukkan username/email dan password → sistem memvalidasi kredensial dan status aktif akun → sesi dibuat → pengguna diarahkan ke dashboard sesuai role.
2. **Pencatatan Absensi:** Dosen/Admin memilih tanggal, mata kuliah, kelas, dan jadwal → sistem memuat daftar mahasiswa aktif di kelas tersebut → dosen memilih status (`Hadir`, `Izin`, `Sakit`, `Alpha`) → klik **Simpan Absensi** → data tersimpan dan langsung memperbarui statistik dashboard serta persentase kehadiran di halaman Laporan.
3. **Pengajuan & Verifikasi Izin:** Mahasiswa mengisi formulir izin/sakit dan mengunggah surat pendukung → status awal `Menunggu persetujuan` → Admin/Dosen meninjau dokumen lalu memilih **Setujui** atau **Tolak** → status diperbarui secara real-time di riwayat mahasiswa.
4. **Rekapitulasi & Pelaporan:** Pengguna memilih periode (Harian/Mingguan/Bulanan/Semester) dan filter (Kelas/Mata Kuliah/Tanggal) → sistem menghitung akumulasi H/I/S/A serta persentase kehadiran `((Hadir / Total Pertemuan) * 100%)` → siap diekspor ke Excel (`.csv`/`.xlsx`) atau dicetak.

---

## 6. Kebutuhan Non-Fungsional (NFR)
* **Keamanan:** Enkripsi password (bcrypt/Argon2 pada produksi), proteksi sesi/JWT, validasi input & sanitasi XSS, serta pembatasan akses rute berbasis RBAC.
* **Usabilitas & Responsivitas:** Antarmuka modern adaptif untuk layar desktop, tablet, dan smartphone.
* **Performa:** Indexing pada kolom `nim`, `tanggal`, `class_id`, dan `schedule_id` untuk menjaga waktu muat laporan tetap cepat pada skala ribuan mahasiswa.
* **Skalabilitas & Backup:** Mendukung ekspor data berkala dan pemisahan penyimpanan dokumen lampiran izin di *object storage*.
