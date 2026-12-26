# Sistem Informasi Absensi Mahasiswa (SIA-Absensi Universitas)

Paket lengkap ini berisi aplikasi web prototipe interaktif **Sistem Informasi Absensi Mahasiswa**, skrip **Database MySQL/MariaDB**, serta dokumen **Analisis High-Level Design (HLD)**.

## Struktur Folder
```text
sistem-absensi-mahasiswa-v2.zip
├── index.html
├── README.md
├── database/
│   └── sia_absensi_database.sql
└── docs/
    └── HLD_Analisis_Sistem_Absensi.md
```

## Isi Paket
1. `index.html` — Aplikasi web lengkap (HTML, Tailwind CSS, FontAwesome, Chart.js, JavaScript + `localStorage`).
2. `database/sia_absensi_database.sql` — Skema database relasional MySQL/MariaDB (9 tabel, relasi Foreign Key, View rekap persentase otomatis, dan seed data awal).
3. `docs/HLD_Analisis_Sistem_Absensi.md` — Dokumen Analisis High-Level Design (Arsitektur, RBAC, ERD, Alur Bisnis, dan NFR).
4. `README.md` — Panduan penggunaan.

## Cara Menjalankan Aplikasi (Prototipe Web)
1. Ekstrak file `sistem-absensi-mahasiswa-v2.zip`.
2. Klik dua kali file `index.html` untuk membukanya langsung di browser (Chrome, Edge, Firefox, atau Safari).
3. Pastikan perangkat terhubung ke internet agar aset CDN (Tailwind CSS, FontAwesome, Chart.js) termuat dengan baik.

## Cara Import Database (MySQL / phpMyAdmin)
1. Jalankan Apache dan MySQL melalui XAMPP/Laragon, lalu buka `http://localhost/phpmyadmin`.
2. Klik tab **Import**, pilih file `database/sia_absensi_database.sql`, lalu klik **Import / Go**.
3. Database `sia_absensi` beserta tabel dan data awalnya akan otomatis dibuat.

## Akun Demo
| Role | Username | Password |
| :--- | :--- | :--- |
| **Admin** | `admin` | `admin123` |
| **Dosen** | `dosen` | `dosen123` |
| **Mahasiswa** | `mahasiswa` | `mhs123` |
