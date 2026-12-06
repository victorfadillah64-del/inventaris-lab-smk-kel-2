# Inventaris Laboratorium SMK Cibitung 1

Aplikasi Android (Flutter + Supabase) dengan dua peran, **Admin** dan **User**.

## Fitur
- Login (username atau email), registrasi User, registrasi Admin (dengan kode registrasi), logout
- Dashboard (statistik, barang terbaru, notifikasi barang rusak/stok habis)
- Data barang: daftar, cari, filter kategori/kondisi, detail, tambah/edit/hapus (admin), unggah foto
- Mutasi barang masuk/keluar (stok otomatis berubah di database), riwayat mutasi
- Laporan inventaris per tahun, donut chart, unduh PDF dan cetak (admin)
- Manajemen pengguna (tambah, edit, nonaktifkan, hapus), pengaturan sistem, profil, ganti password

## 1. Siapkan Supabase
1. Buat project di https://supabase.com.
2. Auth > Providers > Email: **matikan "Confirm email"**.
3. SQL Editor: jalankan `supabase/schema.sql`. (Opsional: `supabase/seed_demo.sql` untuk data contoh.)
4. Kode registrasi admin awal: `SMKC1-ADMIN-2026`. Ganti setelah login (Pengaturan > Keamanan).
5. Salin Project URL dan anon key dari Settings > API.

User yang mendaftar tanpa email memakai email teknis `username@smkcibitung1.sch.id`.
Jika Supabase menolak domain itu, build dengan `--dart-define=EMAIL_DOMAIN=domainanda.com`.

## 2. Build APK
**Lewat GitHub Actions (disarankan):** push folder ini ke repository, tambahkan secret
`SUPABASE_URL` dan `SUPABASE_ANON_KEY` (Settings > Secrets > Actions), lalu jalankan
workflow "Build APK". APK ada di Artifacts (atau di Releases bila memakai tag `v1.0.0`).

**Lokal** (Flutter stable + JDK 17 + Android SDK):
```bash
bash tool/setup_android.sh
flutter test
flutter build apk --release \
  --dart-define=SUPABASE_URL=https://xxxx.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=eyJ...
# hasil: build/app/outputs/flutter-apk/app-release.apk
```
APK ditandatangani dengan debug key (bisa diinstal). Untuk Play Store, buat keystore sendiri.

## Status pengujian (jujur)
- **Teruji:** skema SQL di PostgreSQL 16 (`supabase/tests/rls_test.sql`): trigger profil, kode admin,
  username unik, RLS user vs admin, stok mutasi masuk/keluar, stok tidak cukup, hapus mutasi
  mengembalikan stok, hapus pengguna, akun nonaktif diblokir.
- **Belum teruji:** kode Dart belum pernah dikompilasi dan APK belum dibangun, karena lingkungan
  pembuatan tidak punya Flutter/Android SDK dan tidak bisa mengunduhnya. Jalankan workflow
  atau `flutter analyze` + `flutter test` dulu; perbaiki bila ada error kecil.
- Batas bawaan Supabase: 1000 baris per query.
