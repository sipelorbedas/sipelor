# 📜 Dokumen Persiapan Pengajuan HAKI (Hak Cipta)
## Aplikasi: SIPELOR BEDAS (Sistem Pemesanan Lapangan Olahraga DISPORA Kabupaten Bandung)

Dokumen ini disusun untuk membantu mempermudah proses pendaftaran Hak Cipta (HAKI) atas **Program Komputer** SIPELOR BEDAS ke Direktorat Jenderal Kekayaan Intelektual (DJKI) Kementerian Hukum dan HAM Republik Indonesia.

---

## 📑 DAFTAR ISI
1. [Informasi Umum Pendaftaran](#1-informasi-umum-pendaftaran)
2. [Uraian Singkat Ciptaan (Untuk Form DJKI)](#2-uraian-singkat-ciptaan-untuk-form-djki)
3. [Spesifikasi Teknis Ciptaan](#3-spesifikasi-teknis-ciptaan)
4. [Template Surat Pernyataan Keaslian Karya](#4-template-surat-pernyataan-keaslian-karya)
5. [Template Surat Pengalihan Hak Cipta](#5-template-surat-pengalihan-hak-cipta)
6. [Panduan Penyusunan Lampiran Kode Sumber (Source Code)](#6-panduan-penyusunan-lampiran-kode-sumber-source-code)
7. [Panduan Tangkapan Layar (Screenshots) Aplikasi](#7-panduan-tangkapan-layar-screenshots-aplikasi)

---

## 1. Informasi Umum Pendaftaran

Berikut adalah data administratif yang biasanya diperlukan saat mengisi form pendaftaran di portal [e-hakcipta.dgip.go.id](https://e-hakcipta.dgip.go.id):

| Field / Form Isian | Detail Informasi |
|-------------------|------------------|
| **Jenis Permohonan** | Umum |
| **Jenis Ciptaan** | Program Komputer |
| **Sub-Jenis Ciptaan** | Program Komputer / Aplikasi Mobile & Web |
| **Judul Ciptaan** | SIPELOR BEDAS: Sistem Pemesanan Lapangan Olahraga DISPORA Kabupaten Bandung |
| **Tanggal Pertama Kali Diumumkan** | 26 Januari 2026 *(Disesuaikan dengan tanggal launching/publikasi pertama)* |
| **Negara Pertama Kali Diumumkan** | Indonesia |
| **Kota Pertama Kali Diumumkan** | Bandung |
| **Nama Pencipta** | *(Masukkan Nama Developer/Tim Pengembang Utama)* |
| **Alamat Pencipta** | *(Alamat lengkap Pencipta/Developer)* |
| **Nama Pemegang Hak Cipta** | **Dinas Pemuda dan Olahraga (DISPORA) Kabupaten Bandung** |
| **Alamat Pemegang Hak Cipta** | Jl. Raya Soreang-Banjaran, Komplek Pemkab Bandung, Soreang, Kabupaten Bandung, Jawa Barat |
| **Email Pemegang Hak Cipta** | dispora@bandungkab.go.id *(atau email resmi DISPORA lainnya)* |

---

## 2. Uraian Singkat Ciptaan (Untuk Form DJKI)

*Catatan: Uraian singkat ini dibatasi maksimal 2.000 karakter pada portal e-Hak Cipta. Berikut adalah teks formal yang siap disalin:*

> "SIPELOR BEDAS (Sistem Pemesanan Lapangan Olahraga DISPORA Kabupaten Bandung) merupakan ciptaan program komputer multi-platform (Android, iOS, dan Web) yang dirancang secara khusus untuk mendigitalisasi, mengintegrasikan, dan mempermudah sistem manajemen pemesanan (booking) lapangan olahraga di bawah naungan Dinas Pemuda dan Olahraga Kabupaten Bandung. 
>
> Sistem ini terdiri dari aplikasi sisi pengguna (Masyarakat) dan panel administrasi sisi pengelola (Admin/Staff DISPORA). Aplikasi pengguna menyediakan fitur pencarian venue olahraga secara real-time, pengecekan ketersediaan jadwal slot waktu, pemesanan lapangan, verifikasi pembayaran dengan unggahan bukti transfer terenkripsi, penerbitan e-ticket instan yang dilengkapi kode QR unik, serta fitur komunikasi interaktif (real-time chat) dengan pihak admin. 
>
> Di sisi pengelola, aplikasi menyediakan dasbor analitik pendapatan, visualisasi statistik okupansi lapangan, laporan otomatis berkala (harian, mingguan, bulanan), manajemen data venue/lapangan, kontrol akses berbasis peran (Role-Based Access Control), serta persetujuan transaksi booking secara massal (bulk approval). 
>
> Program komputer ini dibangun dengan framework Flutter dan bahasa pemrograman Dart untuk antarmuka pengguna, serta didukung oleh PostgreSQL Database pada layanan backend Supabase. Dari aspek keamanan, program ini dilengkapi dengan enkripsi AES-256 untuk data sensitif, SSL Certificate Pinning guna mencegah serangan Man-in-the-Middle (MitM), autentikasi biometrik, pembatasan laju akses (rate limiting), serta pencatatan log audit (audit logging) keamanan secara otomatis."

---

## 3. Spesifikasi Teknis Ciptaan

Detail teknis di bawah ini digunakan untuk melengkapi berkas deskripsi teknis program komputer:

### A. Lingkungan Pengembangan (Development Environment)
* **Bahasa Pemrograman:** Dart (versi ^3.10.3)
* **Framework:** Flutter SDK (versi ^3.10.3)
* **State Management:** Riverpod (versi 2.6.1)
* **Database & Backend Engine:** PostgreSQL melalui Supabase Backend-as-a-Service (BaaS)
* **Manajemen Dependency/Libraries:** Get_it, Dio (HTTP Client), FL Chart, QR Flutter, PDF & Printing
* **Error Monitoring:** Sentry SDK

### B. Lingkungan Operasional (System Architecture)
* **Arsitektur Database:** PostgreSQL dengan Row Level Security (RLS) policies aktif untuk privasi data transaksi.
* **Keamanan Aplikasi:**
  * Komunikasi aman berbasis HTTPS dengan **SSL Certificate Pinning**
  * Penyimpanan kredensial lokal yang aman menggunakan **flutter_secure_storage** (enkripsi berbasis Keychain di iOS dan Keystore di Android)
  * Enkripsi data sensitif (seperti bukti pembayaran) menggunakan algoritma **AES-256**
  * Log audit internal untuk mendeteksi kegagalan autentikasi dan aktivitas administratif sensitif

---

## 4. Template Surat Pernyataan Keaslian Karya

*Surat ini wajib diunggah dalam format PDF, dicetak, ditandatangani di atas meterai Rp 10.000, lalu dipindai (scan).*

```text
                                SURAT PERNYATAAN
                       KEASLIAN KARYA / KEPEMILIKAN CIPTAAN

Yang bertanda tangan di bawah ini:

Nama                  : [Nama Lengkap Pencipta/Ketua Tim Developer]
Kewarganegaraan       : Indonesia
Alamat                : [Alamat Lengkap Sesuai KTP]
No. HP / Email        : [Nomor HP] / [Alamat Email]

Dengan ini menyatakan dengan sebenarnya bahwa:

1. Ciptaan yang diajukan untuk didaftarkan ini adalah benar-benar karya orisinal/asli saya (atau tim kami) dan bukan merupakan tiruan, jiplakan, atau pelanggaran terhadap hak kekayaan intelektual milik pihak lain.

2. Ciptaan tersebut berupa Program Komputer dengan:
   Judul Ciptaan      : SIPELOR BEDAS: Sistem Pemesanan Lapangan Olahraga DISPORA
                        Kabupaten Bandung
   Tanggal Diumumkan  : 26 Januari 2026
   Tempat Diumumkan   : Bandung, Indonesia

3. Seluruh dokumen lampiran pendaftaran, termasuk deskripsi ciptaan dan cuplikan kode sumber (source code) yang kami sertakan adalah benar dari aplikasi tersebut.

Demikian surat pernyataan ini saya buat dengan penuh tanggung jawab dan tanpa ada paksaan dari pihak mana pun. Apabila di kemudian hari terbukti pernyataan ini tidak benar, saya bersedia dituntut sesuai dengan ketentuan hukum yang berlaku.


                                                     Bandung, [Tanggal Pengajuan]
                                                     Yang membuat pernyataan,

                                                     [Meterai Rp 10.000]
                                                     (Tanda Tangan & Nama Terang)
                                                     [Nama Lengkap Pencipta]
```

---

## 5. Template Surat Pengalihan Hak Cipta

*Surat ini diperlukan karena pembuat program komputer (Pencipta) adalah Developer/Pihak Ketiga, sedangkan hak ekonomis/kepemilikan dialihkan kepada DISPORA Kabupaten Bandung.*

```text
                            SURAT PENGALIHAN HAK CIPTA

Yang bertanda tangan di bawah ini:

PIHAK I (Pihak yang Mengalihkan / Pencipta):
Nama                  : [Nama Lengkap Pencipta / Ketua Tim Pengembang]
Pekerjaan             : Programmer / Developer
Alamat                : [Alamat Lengkap Pencipta]
Dalam hal ini bertindak untuk dan atas nama diri sendiri (atau mewakili Tim Pengembang).

PIHAK II (Pihak yang Menerima Pengalihan / Pemegang Hak Cipta):
Nama Instansi/Lembaga : Dinas Pemuda dan Olahraga (DISPORA) Kabupaten Bandung
Nama Perwakilan       : [Nama Kepala Dinas / Pejabat Pembuat Komitmen]
Jabatan               : [Jabatan, misal: Kepala Dinas / Kabid]
Alamat Instansi       : Jl. Raya Soreang-Banjaran, Komplek Pemkab Bandung, Soreang,
                        Kabupaten Bandung, Jawa Barat

Kedua belah pihak sepakat untuk melakukan Pengalihan Hak Cipta atas ciptaan karya berupa:

Jenis Ciptaan         : Program Komputer
Judul Ciptaan         : SIPELOR BEDAS: Sistem Pemesanan Lapangan Olahraga DISPORA
                        Kabupaten Bandung
Uraian Singkat        : Sistem digital multi-platform pemesanan lapangan olahraga
                        Kabupaten Bandung secara online dan real-time.

Dengan ketentuan sebagai berikut:
1. PIHAK I sebagai Pencipta mengalihkan Hak Cipta atas karya tersebut di atas kepada PIHAK II sebagai Pemegang Hak Cipta untuk selamanya (sepanjang masa perlindungan Hak Cipta berlangsung).
2. PIHAK I tetap memiliki Hak Moral (Moral Rights) sebagai Pencipta asli (nama Pencipta tetap tercantum dalam dokumen sertifikat).
3. Pengalihan Hak Cipta ini meliputi hak ekonomi untuk mengumumkan, memperbanyak, mendistribusikan, memodifikasi, dan menggunakan program komputer tersebut untuk kepentingan pelayanan publik di lingkungan Dinas Pemuda dan Olahraga Kabupaten Bandung.

Demikian Surat Pengalihan Hak Cipta ini dibuat dengan sadar dan sukarela untuk dipergunakan sebagaimana mestinya.


                                                     Bandung, [Tanggal Transaksi]

Pihak II (Penerima Pengalihan),                     Pihak I (Pencipta),


[Meterai Rp 10.000]                                 [Meterai Rp 10.000]
(Tanda Tangan & Stempel Dinas)                      (Tanda Tangan)
(____________________________)                      (____________________________)
Nama: [Nama Kepala Dinas/Pejabat]                   Nama: [Nama Pencipta/Developer]
NIP. [Nomor Induk Pegawai]
```

---

## 6. Panduan Penyusunan Lampiran Kode Sumber (Source Code)

DJKI mewajibkan pengunggahan lampiran file kode sumber dalam format PDF. Ketentuannya adalah melampirkan **20 halaman pertama** dan **20 halaman terakhir** dari kode sumber aplikasi.

Untuk proyek Flutter SIPELOR BEDAS, Anda disarankan memilih file-file representatif berikut untuk digabungkan menjadi satu PDF:

### A. Komponen Awal (20 Halaman Pertama)
Bagian ini menunjukkan inisialisasi aplikasi, setup konfigurasi keamanan, dan routing.
1. `lib/main.dart` - Titik masuk utama aplikasi (Inisialisasi Flutter, Firebase/Supabase, Sentry).
2. `lib/core/security/ssl_pinning.dart` - Implementasi SSL Certificate Pinning untuk proteksi jaringan.
3. `lib/core/security/encryption.dart` - Implementasi enkripsi AES-256.
4. `lib/core/router/app_router.dart` - Struktur routing navigasi aplikasi.

### B. Komponen Akhir (20 Halaman Terakhir)
Bagian ini menunjukkan implementasi backend database (SQL) dan business logic/view model yang menangani transaksi sensitif.
1. `supabase/migrations/` atau file SQL setup `docs/DATABASE_SETUP_ADMIN_FEATURES.sql` - Kode DDL database (PostgreSQL tables, triggers, dan RLS Policies).
2. `lib/features/booking/presentation/providers/booking_provider.dart` - Business logic pemesanan.
3. `lib/features/admin/presentation/providers/admin_dashboard_provider.dart` - Kode analitik dashboard admin.

*Tips Pembuatan PDF:*
* Gunakan editor teks seperti VS Code.
* Ekspor file kode di atas ke PDF menggunakan fitur cetak (Print to PDF) dengan tema warna gelap/terang yang bersih.
* Gabungkan halaman tersebut menggunakan tools PDF merger hingga terkumpul total sekitar 30-40 halaman.

---

## 7. Panduan Tangkapan Layar (Screenshots) Aplikasi

Selain kode sumber, disarankan melampirkan file PDF yang berisi tangkapan layar antarmuka aplikasi sebagai bukti visual fungsionalitas program komputer:

1. **Halaman Autentikasi:** Tampilan Login (dengan opsi Biometrik) dan Register.
2. **Halaman Utama (User Dashboard):** Tampilan daftar lapangan olahraga, peta lokasi (Google Maps), dan kolom pencarian.
3. **Proses Booking:** Halaman pemilihan jadwal waktu (slot) ketersediaan lapangan.
4. **Verifikasi Pembayaran:** Formulir unggah bukti transfer.
5. **E-Ticket:** QR Code tiket pemesanan yang siap dipindai.
6. **Dashboard Analitik (Admin):** Grafik statistik pendapatan bulanan dan status pemesanan lapangan.

---

*Dokumen ini dapat diperbarui dan dilengkapi seiring berjalannya proses registrasi dengan notaris/konsultan HAKI yang ditunjuk oleh DISPORA Kabupaten Bandung.*
