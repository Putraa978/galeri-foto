# Galeri Foto

Proyek kelompok Pemrograman Berorientasi Objek (Pertemuan 13–15).
Aplikasi Flutter untuk menyimpan dan mengelola foto, dengan Supabase (online) dan SQLite (lokal, Minggu 3).

## Anggota dan peran

| Peran | Nama | NIM | Tanggung jawab |
|---|---|---|---|
| Mahasiswa A | Putra Tarnandes | 25090012 | Repo & integrasi |
| Mahasiswa B | Rehan Faisal Ahmad | 25090035 | Data & halaman galeri |
| Mahasiswa C | Candra Putra Ramdani | 25090026 | Form & dokumentasi |

## Kebutuhan

- Flutter SDK
- Git
- Android Studio atau VS Code
- Emulator atau HP Android
- Project URL dan anon key Supabase

## Cara setup

1. Clone repositori:

   ```bash
   git clone https://github.com/Putraa978/galeri-foto.git
   cd galeri-foto
   ```

2. Unduh paket:

   ```bash
   flutter pub get
   ```

3. Salin `env.example.json` menjadi `env.json`, lalu isi Project URL dan anon key.
4. Jika membuat proyek Supabase sendiri, jalankan `supabase/setup.sql` di SQL Editor.

**Penting:** jangan commit `env.json` dan jangan pernah memakai `service_role` key.

## Cara menjalankan

```bash
flutter run --dart-define-from-file=env.json
```

## Struktur folder

```
lib/
  models/     model data (Photo)
  services/   PhotoService
  pages/      halaman aplikasi
supabase/     skrip SQL
```
