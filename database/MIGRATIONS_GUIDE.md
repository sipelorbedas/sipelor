# Database Migrations & Schema Catalog — SIPELOR BEDAS

Dokumen ini berisi panduan penataan, katalog berkas SQL, dan urutan eksekusi migrasi database PostgreSQL pada proyek **SIPELOR BEDAS**.

---

## 1. Arsitektur Relasi Database (ERD)

Skema database terdiri dari tabel-tabel berikut:

```
  [profiles] (1) <---------- (N) [bookings] (1) <-------- (1) [payment_proofs]
     |                           (N)      |
     |                            |       +-------------> (N) [chat_messages]
     |                            v
     +----------------------> (1) [fields] (1) <--------- (N) [time_slots]
```

* **`profiles`**: Pengguna terdaftar (disinkronkan dari `auth.users` melalui trigger).
* **`fields`**: Fasilitas/lapangan olahraga yang disewakan.
* **`bookings`**: Reservasi lapangan oleh pengguna.
* **`payment_proofs`**: Bukti transfer pembayaran untuk setiap pesanan.
* **`chat_messages`**: Riwayat percakapan antara pengguna dengan admin/petugas lapangan.
* **`reviews`**: Evaluasi dan rating pengguna terhadap layanan lapangan.
* **`notifications`**: Pemberitahuan sistem kepada pengguna (misal: persetujuan booking).

---

## 2. Urutan Instalasi Database (Chronological Steps)

Untuk menyiapkan database Supabase baru dari awal hingga siap digunakan (baik untuk staging maupun produksi), jalankan berkas-berkas SQL berikut secara berurutan di **Supabase SQL Editor**:

### Langkah 1: Skema Utama & Relasi Dasar
Jalankan berkas utama untuk membuat seluruh tabel dasar dan relasinya:
1. **[CREATE_BOOKINGS_FINAL.sql](file:///d:/RAMA/PROJECT-DISPORA/sipelorbedas/sipelor/database/CREATE_BOOKINGS_FINAL.sql)**
   * Membuat tabel: `profiles`, `fields`, `bookings`, `payment_proofs`, `reviews`, `notifications`.
   * Menetapkan foreign key, status enum, dan trigger dasar.

### Langkah 2: Konfigurasi Sistem & Pemasaran
Tambahkan tabel pendukung untuk data konfigurasi dinamis aplikasi:
2. **[APP_CONFIG_SETUP.sql](file:///d:/RAMA/PROJECT-DISPORA/sipelorbedas/sipelor/database/APP_CONFIG_SETUP.sql)**
   * Membuat tabel `app_configs` untuk pengaturan global (logo, email kontak, alamat, dll).
3. **[carousel_banners_setup.sql](file:///d:/RAMA/PROJECT-DISPORA/sipelorbedas/sipelor/database/carousel_banners_setup.sql)**
   * Membuat tabel `carousel_banners` untuk pengelolaan banner promosi di beranda.

### Langkah 3: Komunikasi & Chat
4. **[CREATE_SIMPLE_CHAT_TABLE.sql](file:///d:/RAMA/PROJECT-DISPORA/sipelorbedas/sipelor/database/CREATE_SIMPLE_CHAT_TABLE.sql)**
   * Membuat tabel `chat_messages` untuk fitur chat interaktif terkait booking lapangan.

### Langkah 4: Otentikasi & Hirarki Hak Akses (RBAC)
Terapkan otentikasi admin, superadmin, serta operator OPD:
5. **[ADMIN_ROLE_HIERARCHY_MIGRATION.sql](file:///d:/RAMA/PROJECT-DISPORA/sipelorbedas/sipelor/database/ADMIN_ROLE_HIERARCHY_MIGRATION.sql)**
   * Membuat hirarki peran di tabel `profiles`.
   * Menambahkan fungsi pembantu keamanan: `is_admin()`, `is_superadmin()`, `get_user_role()`.
6. **[security_db_migrations.sql](file:///d:/RAMA/PROJECT-DISPORA/sipelorbedas/sipelor/database/security_db_migrations.sql)**
   * Menambahkan tabel pendukung keamanan: `rate_limit_log`, `moderation_logs`, `audit_logs`.

### Langkah 5: Penerapan Pengamanan Baris (RLS Hardening)
Perbarui aturan Row Level Security (RLS) untuk mengatasi masalah dependensi melingkar (circular recursion):
7. **[SUPABASE_SQL_SCRIPTS_SAFE.sql](file:///d:/RAMA/PROJECT-DISPORA/sipelorbedas/sipelor/database/SUPABASE_SQL_SCRIPTS_SAFE.sql)**
   * Menghapus kebijakan lama yang redundan dan menetapkan aturan baru untuk `profiles`, `bookings`, dan `chat_messages`.
   * Menerapkan RPC `get_user_profile_data(UUID)` dengan izin keamanan ketat.

### Langkah 6: Ekspos Statistik Publik
8. **[GET_PUBLIC_STATS_RPC.sql](file:///d:/RAMA/PROJECT-DISPORA/sipelorbedas/sipelor/database/GET_PUBLIC_STATS_RPC.sql)**
   * Membuat fungsi database `get_public_stats()` dengan klausa `SECURITY DEFINER` agar jumlah pengguna dan booking dapat dibaca di homepage secara anonim tanpa mengekspos isi profil.

### Langkah 7: Inisialisasi Akun OPD Otomatis
Setelah database Supabase siap, jalankan script Node.js berikut di terminal lokal untuk membuat seluruh akun dinas/OPD secara massal:
```bash
cd database
npm install
node run_opd.js
```

---

## 3. Direktori File SQL Tambahan (Utilitas & Perbaikan)

Jika Anda menemui kendala khusus selama masa pengembangan, Anda dapat menggunakan beberapa script berikut:

* **[FIX_TRIGGER_AND_CLEANUP_OPD.sql](file:///d:/RAMA/PROJECT-DISPORA/sipelorbedas/sipelor/database/FIX_TRIGGER_AND_CLEANUP_OPD.sql)**: Mengatasi kegagalan trigger `handle_new_user` saat proses inisialisasi OPD.
* **[RESET_PASSWORD_DIRECT.sql](file:///d:/RAMA/PROJECT-DISPORA/sipelorbedas/sipelor/database/RESET_PASSWORD_DIRECT.sql)**: Mereset kata sandi akun auth Supabase secara langsung melalui SQL Editor.
* **[NUCLEAR_FIX_DROP_ALL_TRIGGERS.sql](file:///d:/RAMA/PROJECT-DISPORA/sipelorbedas/sipelor/database/NUCLEAR_FIX_DROP_ALL_TRIGGERS.sql)**: Menghapus seluruh trigger kustom untuk keperluan pengujian performa database (gunakan dengan hati-hati).
