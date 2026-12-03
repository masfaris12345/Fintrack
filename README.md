# FinTrack — Personal Finance Manager

[![Flutter](https://img.shields.io/badge/Flutter-3.47.7-02569B?logo=flutter)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.13.5-0175C2?logo=dart)](https://dart.dev)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Windows-blue)](#)

FinTrack adalah aplikasi manajemen keuangan pribadi berbasis Flutter untuk mencatat pemasukan, pengeluaran, anggaran, dan laporan keuangan. Aplikasi berjalan offline dengan penyimpanan lokal SQLite (Drift).

## Fitur Utama

- **Dashboard**: saldo total, pemasukan/pengeluaran bulan ini, selisih, grafik ringkasan pengeluaran, transaksi terbaru, ringkasan anggaran, dan tombol tambah transaksi.
- **Manajemen Transaksi (CRUD)**: tambah, lihat, ubah, hapus transaksi dengan validasi lengkap.
- **Pencarian & Filter**: cari transaksi, filter jenis/kategori/rentang tanggal, urutkan berdasarkan tanggal/nominal.
- **Manajemen Kategori**: kategori bawaan income/expense, tambah/ubah/hapus kategori kustom, proteksi kategori yang masih digunakan.
- **Manajemen Anggaran**: anggaran bulanan per kategori, progres, sisa, status Aman/Mendekati batas/Melebihi batas.
- **Laporan & Analitik**: grafik pemasukan vs pengeluaran, pie chart kategori pengeluaran, ringkasan periode harian/mingguan/bulanan.
- **Ekspor CSV**: ekspor transaksi ke CSV dan bagikan melalui share sheet.
- **Pengaturan**: Light/Dark/System theme, mata uang, kelola kategori, info aplikasi, hapus semua data dengan konfirmasi.
- **Data Demo**: isi data contoh dari dashboard saat database kosong.

## Teknologi

- **Flutter SDK** / **Dart**
- **Material Design 3**
- **Riverpod** — state management
- **GoRouter** — navigasi
- **Drift + sqlite3_flutter_libs** — database lokal SQLite
- **FL Chart** — grafik
- **Intl** — format tanggal/mata uang Indonesia
- **UUID** — ID data
- **Shared Preferences / Drift settings table** — preferensi
- **CSV + Share Plus + Path Provider** — ekspor CSV

## Screenshots

> Tambahkan screenshot aplikasi di folder `docs/screenshots/` dan perbarui bagian ini.

| Dashboard | Transaksi | Anggaran |
|---|---|---|
| _screenshot_ | _screenshot_ | _screenshot_ |

| Laporan | Pengaturan | Form Transaksi |
|---|---|---|
| _screenshot_ | _screenshot_ | _screenshot_ |

## Struktur Folder

```text
lib/
  main.dart
  app/
    app.dart
    router.dart
    theme/
      app_theme.dart
  core/
    constants/
    database/
      daos/
      tables/
      app_database.dart
    utils/
    widgets/
  features/
    dashboard/
      presentation/
    transactions/
      data/
      domain/
      presentation/
    categories/
      data/
      domain/
      presentation/
    budgets/
      data/
      domain/
      presentation/
    reports/
      presentation/
    settings/
      presentation/
test/
  unit/
  widget_test.dart
```

## Persyaratan Instalasi

- Flutter SDK stable (proyek diuji pada Flutter 3.47.7 / Dart 3.13.5)
- Android SDK untuk build Android
- Visual Studio / Xcode sesuai platform target
- Git

## Cara Menjalankan Proyek

```bash
# 1. Clone repository
git clone <repo-url>
cd fintrack

# 2. Install dependencies
flutter pub get

# 3. Generate Drift code (jika diperlukan)
dart run build_runner build --delete-conflicting-outputs

# 4. Jalankan aplikasi
flutter run
```

## Informasi Database

Database lokal menggunakan **Drift (SQLite)** dengan file `fintrack.sqlite` di direktori dokumen aplikasi.

### Tabel

| Tabel | Kolom Utama | Keterangan |
|---|---|---|
| `categories` | id, name, iconKey, colorValue, type, isDefault, createdAt | Kategori pemasukan/pengeluaran |
| `transactions` | id, title, amount, type, categoryId, date, note, createdAt | Transaksi; `categoryId` FK ke `categories.id` |
| `budgets` | id, categoryId, amount, month, year, createdAt | Anggaran bulanan; FK ke `categories.id`, unik per kategori+bulan+tahun |
| `app_settings` | key, value | Preferensi aplikasi (tema, mata uang) |

## Cara Menjalankan Testing

```bash
# Analisis statis
flutter analyze

# Unit & widget tests
flutter test

# Build APK debug
flutter build apk --debug
```

## Roadmap Pengembangan

- [ ] Sinkronisasi cloud opsional.
- [ ] Notifikasi pengingat anggaran lokal.
- [ ] Multi-wallet / multi-akun.
- [ ] Ekspor PDF.
- [ ] Grafik tren multi-bulan.
- [ ] Backup/restore data.

## Lisensi

Proyek ini dilisensikan di bawah [MIT License](LICENSE).
