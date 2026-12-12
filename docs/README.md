# MoneyTrack

Aplikasi manajemen keuangan pribadi dan umum berbasis **Flutter**. MoneyTrack dirancang sebagai *Personal Finance Management System*: membantu pengguna mencatat pemasukan dan pengeluaran, mengatur anggaran dan tabungan, serta memahami kondisi keuangannya lewat laporan.

> Repositori ini berisi hasil **Pertemuan 1: Foundation & Setup**. Fitur bisnis (transaksi, anggaran, laporan) dikerjakan di pertemuan berikutnya.

## Screenshot

Aplikasi berjalan di emulator Android (Medium Phone API 37.0) dengan 5 tab bottom navigation.

| Home | Transaksi | Anggaran |
|---|---|---|
| ![Home](docs/screenshots/tab-home.png) | ![Transaksi](docs/screenshots/tab-transaksi.png) | ![Anggaran](docs/screenshots/tab-anggaran.png) |

| Laporan | Profil |
|---|---|
| ![Laporan](docs/screenshots/tab-laporan.png) | ![Profil](docs/screenshots/tab-profil.png) |

## Teknologi

| Kebutuhan | Paket |
|---|---|
| State management | `flutter_riverpod` |
| Routing | `go_router` |
| Database lokal | `drift`, `sqlite3_flutter_libs`, `path_provider`, `path` |
| Utilitas | `uuid`, `intl`, `crypto` |
| Code generation | `build_runner`, `drift_dev` |

## Struktur Folder

```
lib/
├── app/                  # Konfigurasi aplikasi (bukan logika bisnis)
│   ├── app.dart          # Root widget MaterialApp.router
│   ├── router/           # Definisi route dan app shell
│   └── theme/            # Design token dan ThemeData
├── core/                 # Infrastruktur lintas fitur
│   ├── database/         # Drift: AppDatabase, tabel, provider
│   │   └── tables/
│   ├── errors/
│   ├── security/
│   ├── utils/
│   └── widgets/
├── features/             # Feature-first: 1 folder = 1 fitur
│   ├── dashboard/
│   ├── transactions/     # domain / data / presentation
│   ├── accounts/
│   ├── categories/
│   ├── profile/
│   ├── workspace/
│   ├── onboarding/
│   └── settings/
├── shared/               # Dipakai banyak fitur tapi bukan domain
└── main.dart
```

Aturan arsitektur:

1. `domain` tidak boleh mengimpor `package:flutter/...`.
2. `presentation` tidak boleh mengimpor `package:drift/...`; akses database hanya lewat repository.
3. `data` boleh tahu semuanya (Drift, DTO) tetapi tidak tahu UI.

## Prasyarat

- Flutter SDK dan Dart SDK (stable)
- Android Studio dengan emulator Android, atau perangkat fisik dengan USB debugging
- Git

Cek lingkungan:

```bash
flutter --version
dart --version
flutter doctor
```

## Menjalankan Proyek

```bash
# 1. Ambil dependency
flutter pub get

# 2. Generate kode Drift (membuat app_database.g.dart)
dart run build_runner build

# 3. Jalankan di emulator Android
flutter devices
flutter run -d emulator-5554
```

> **Catatan platform.** Database memakai `NativeDatabase` (`dart:io`), sehingga **tidak dapat dijalankan di web (Chrome)**. Gunakan emulator atau perangkat Android. Tampilan 5 tab tanpa database tetap dapat dicoba di Chrome selama kode database tidak ikut dikompilasi.

### Smoke test database

Untuk menjalankan ulang smoke test, ganti sementara route Home di `lib/app/router/app_router.dart` menjadi `DbSmokeTestScreen`, jalankan aplikasi, lalu tekan **Jalankan Test**. Hasil yang benar berisi `SEMUA TEST PASSED`. Kembalikan route Home ke `PlaceholderScreen` setelah selesai.

### Analisis kode

```bash
flutter analyze
```

Pada Flutter versi terbaru, `package:flutter/material.dart` menampilkan info `deprecated_member_use`. Ini hanya informasi dan tidak menghalangi build.

## Penyesuaian terhadap Modul

Modul ditulis untuk Flutter 3.19, sedangkan proyek ini dibangun dengan Flutter yang jauh lebih baru. Beberapa penyesuaian:

| Bagian modul | Penyesuaian |
|---|---|
| `custom_lint` dan `riverpod_lint` di `pubspec.yaml` | Dihapus karena konflik versi dengan Dart terbaru; hanya alat lint dan tidak dipakai di Pertemuan 1 |
| `CardTheme(...)` | Diganti `CardThemeData(...)` |
| `Color.withOpacity(0.12)` | Diganti `withValues(alpha: 0.12)` |
| `dart run build_runner build --delete-conflicting-outputs` | Opsi sudah dihapus di `build_runner` baru, cukup `dart run build_runner build` |
| Tabel Drift | File tabel ditempatkan di `lib/core/database/tables/` agar sesuai import `app_database.dart` |
| `seed.dart` (Langkah 7) | Ditunda sampai tabel `categories` tersedia |
| Smoke test database | Dijalankan di emulator Android, bukan Chrome |

## Roadmap

Pertemuan berikutnya mengisi placeholder pada tiap tab: tabel kategori dan transaksi, anggaran, laporan, serta profil dengan PIN. Setiap perubahan skema database menaikkan `schemaVersion` dan menambah langkah di `onUpgrade`.

## Penulis

Dicky Nugraha Febriano, NPM 2410010146, Kelas 5E, Teknik Informatika, UNISKA.
