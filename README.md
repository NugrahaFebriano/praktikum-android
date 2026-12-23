# MoneyTrack

Aplikasi manajemen keuangan pribadi dan umum berbasis **Flutter**. MoneyTrack dirancang sebagai *Personal Finance Management System*: membantu pengguna mencatat pemasukan dan pengeluaran, mengatur anggaran dan tabungan, serta memahami kondisi keuangannya lewat laporan.

> Repositori ini berisi hasil **Pertemuan 1 (Foundation & Setup)** dan **Pertemuan 2 (Profil, PIN, dan Workspace)**. Fitur bisnis (transaksi, anggaran, laporan) dikerjakan di pertemuan berikutnya; tab-tabnya masih berupa placeholder.

## Fitur

**Pertemuan 1: fondasi**

- Struktur proyek Clean Architecture (feature-first)
- Design system: token warna, spacing, radius, tema terang dan gelap (Material 3)
- Navigasi 5 tab dengan GoRouter (`StatefulShellRoute`)
- State management Riverpod, database lokal Drift

**Pertemuan 2: profil dan keamanan**

- Onboarding: Splash, Welcome, Buat Profil, Buat PIN
- PIN 6 digit disimpan sebagai hash (SHA-256 dengan salt acak), bukan plaintext
- Layar PIN Unlock dengan pembatasan percobaan (5 kali salah, tunggu 30 detik)
- Workspace (pribadi atau keluarga) dengan keanggotaan, pembuatan atomik lewat transaksi database
- Workspace switcher di AppBar, termasuk menu **Tambah Workspace**
- Halaman Profil: kunci aplikasi, keluar, dan toggle biometrik (opsional)
- Migrasi database v1 ke v2 tanpa menghapus data lama

## Alur Aplikasi

Router bereaksi terhadap `AuthState`, sehingga perpindahan layar terjadi otomatis tanpa `context.go()` di tiap layar.

```
Splash
 ├─ belum ada profil        -> Welcome -> Buat Profil -> Buat PIN
 ├─ ada profil, terkunci    -> PIN Unlock
 └─ sudah unlock
     ├─ belum ada workspace -> Buat Workspace
     └─ siap                -> Home (5 tab)
```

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
| Keamanan | `crypto` (SHA-256), `flutter_secure_storage`, `local_auth` |
| Utilitas | `uuid`, `intl` |
| Code generation | `build_runner`, `drift_dev` |

## Keamanan PIN

- Salt acak 16 byte (`Random.secure`) dibuat untuk setiap profil, sehingga dua pengguna dengan PIN sama tetap memiliki hash berbeda.
- Hash yang disimpan: `SHA-256("salt:pin")`. PIN asli tidak pernah disimpan.
- Verifikasi memakai perbandingan constant-time untuk mengurangi risiko timing attack.
- ID profil aktif dan preferensi biometrik disimpan di `flutter_secure_storage` (Android Keystore).
- Biometrik bersifat opsional dan hanya aktif jika perangkat mendukung dan sudah mendaftarkan sidik jari atau wajah.

## Database

`schemaVersion = 2`

| Tabel | Isi |
|---|---|
| `app_profiles` | Profil lokal: nama, `pin_hash`, `pin_salt` |
| `workspaces` | Workspace: nama, tipe (`personal` atau `family`), pemilik, mata uang |
| `workspace_members` | Keanggotaan (kunci gabungan `workspace_id` + `profile_id`), peran, status |

Pengguna lama (v1) hanya menjalankan blok `if (from < 2)` yang membuat tabel `workspace_members`, sehingga data tidak hilang.

## Struktur Folder

```
lib/
├── app/                      # Konfigurasi aplikasi (bukan logika bisnis)
│   ├── app.dart              # Root widget MaterialApp.router
│   ├── router/               # Router reaktif terhadap auth state
│   └── theme/                # Design token dan ThemeData (terang + gelap)
├── core/                     # Infrastruktur lintas fitur
│   ├── database/             # Drift: AppDatabase, tabel, provider
│   │   └── tables/
│   ├── security/             # PinHasher, SecureStorage, BiometricService
│   ├── errors/
│   ├── utils/
│   └── widgets/
├── features/                 # Feature-first: 1 folder = 1 fitur
│   ├── dashboard/
│   ├── onboarding/           # Splash, Welcome, Buat Profil, PIN
│   ├── profile/              # data: ProfileRepository, presentation: auth + Profil
│   ├── workspace/            # data: WorkspaceRepository, presentation: switcher
│   ├── transactions/
│   ├── accounts/
│   ├── categories/
│   └── settings/
├── shared/
└── main.dart
test/
└── security/pin_hasher_test.dart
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

> **Catatan platform.** Database memakai `NativeDatabase` (`dart:io`) dan `flutter_secure_storage` untuk Android, sehingga aplikasi **tidak dapat dijalankan di web (Chrome)**. Gunakan emulator atau perangkat Android.

### Mencoba alur aplikasi

1. Buka aplikasi pertama kali, tekan **Mulai**, isi nama, lalu buat PIN 6 digit.
2. Buat workspace pertama; aplikasi masuk ke Home dengan 5 tab.
3. Tekan nama workspace di AppBar untuk berpindah atau memilih **Tambah Workspace**.
4. Di terminal `flutter run`, tekan `R` (hot restart) untuk melihat layar PIN Unlock.
5. Di tab **Profil**, gunakan **Kunci Aplikasi** untuk meminta PIN lagi.

### Pengujian dan analisis

```bash
flutter analyze
flutter test
```

`flutter test` menjalankan tes `PinHasher` (hash deterministik, salt berbeda menghasilkan hash berbeda, verifikasi benar dan salah, serta ketahanan terhadap input tidak valid).

## Penyesuaian terhadap Modul

Modul ditulis untuk Flutter 3.19, sedangkan proyek ini dibangun dengan Flutter yang jauh lebih baru. Beberapa penyesuaian:

| Bagian modul | Penyesuaian |
|---|---|
| `custom_lint` dan `riverpod_lint` di `pubspec.yaml` | Dihapus karena konflik versi dengan Dart terbaru; hanya alat lint |
| `CardTheme(...)` dan `withOpacity` | Diganti `CardThemeData(...)` dan `withValues(alpha: ...)` |
| `build_runner build --delete-conflicting-outputs` | Opsi sudah dihapus di versi baru, cukup `dart run build_runner build` |
| Smoke test database dan seluruh aplikasi | Dijalankan di emulator Android, bukan Chrome |
| `seed.dart` (Pertemuan 1) | Ditunda sampai tabel `categories` tersedia |
| Simbol `││` dan `\\d`, `\\n` pada kode modul | Diperbaiki menjadi `\|\|`, `\d`, dan `\n` agar kode dapat dikompilasi dan regex PIN berfungsi |
| Router pada saat onboarding | Rute `/pin-setup` ditambahkan ke daftar rute yang diizinkan; di modul rute ini langsung dialihkan kembali ke Welcome |
| Workspace switcher | Ditulis ulang karena file contoh di modul berisi salinan layar lain; ditambah menu **Tambah Workspace** |
| `maybeWhen` pada `AsyncValue` | Diganti `.value` agar tidak bergantung pada versi Riverpod |
| `analysis_options.yaml` | Info `deprecated_member_use` disembunyikan karena modul masih memakai `package:flutter/material.dart` |

## Roadmap

Pertemuan berikutnya mengisi placeholder pada tiap tab: tabel kategori dan akun, transaksi, anggaran, dan laporan. Setiap perubahan skema database menaikkan `schemaVersion` dan menambah langkah `if (from < N)` di `onUpgrade`.

## Penulis

Dicky Nugraha Febriano, NPM 2410010146, Kelas 5E, Teknik Informatika, UNISKA.
