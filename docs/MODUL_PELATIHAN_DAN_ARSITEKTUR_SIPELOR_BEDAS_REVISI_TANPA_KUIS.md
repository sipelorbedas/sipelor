PEMERINTAH KABUPATEN BANDUNG
DINAS PEMUDA DAN OLAHRAGA

MODUL PELATIHAN TEKNIS DAN ARSITEKTUR SISTEM
SIPELOR BEDAS

Sistem Informasi Pelayanan Olahraga dan Kepemudaan Kabupaten Bandung
Panduan Analisis Kebutuhan Diklat (DIF & Pohon Keputusan DOE-HDBK-1078-94),
Analisis Tugas Terpilih (Form 5), Desain Instruksional, dan Arsitektur Teknologi


| DISUSUN OLEH: RAMA AGIMULIA, S.Kom. Operator Layanan Operasional / Pranata Komputer Dinas Pemuda dan Olahraga Kabupaten Bandung  NOMOR DOKUMEN: 800.1.2/MODUL-SIPELOR/DISPORA/2026 TAHUN ANGGARAN 2026 |
| --- |


# KATA PENGANTAR

Puji dan syukur kami panjatkan ke hadirat Allah SWT atas rahmat dan karunia-Nya sehingga Modul Pelatihan Teknis dan Arsitektur Sistem SIPELOR BEDAS (Sistem Informasi Pelayanan Olahraga dan Kepemudaan) Dinas Pemuda dan Olahraga Kabupaten Bandung ini dapat diselesaikan dengan baik.

Modul komprehensif ini disusun sebagai rujukan utama dalam pengembangan kompetensi aparatur pengelola layanan keolahragaan dan sarana kepemudaan daerah. Melalui penerapan metodologi ilmiah analisis kebutuhan diklat Difficulty, Importance, and Frequency (DIF) yang merujuk pada standar Department of Energy Handbook (DOE-HDBK-1078-94), modul ini berfokus secara mendalam pada tugas paling kritis aparatur, yaitu Mitigasi dan Resolusi Bentrok Penjadwalan Fasilitas (Tugas T02).

Selain memuat analisis tugas, lembar kerja desain instruksional, dan skenario pembelajaran, modul ini juga dilengkapi dengan arsitektur teknologi perangkat lunak (Flutter, Supabase PostgreSQL, dan Panel Admin Desktop Leaflet GIS) guna memastikan interoperabilitas antara kapasitas aparatur dan keandalan infrastruktur teknologi informasi pemerintah daerah.

Semoga modul ini memberikan kontribusi nyata dalam mewujudkan tata kelola pelayanan publik yang akuntabel, transparan, dan profesional demi tercapainya visi Kabupaten Bandung yang BEDAS (Bangkit, Edukatif, Dinamis, Agamis, dan Sejahtera).

Soreang, November 2026



Tim Penyusun & Pengembang Teknis
DISPORA Kabupaten Bandung


# DAFTAR ISI

KATA PENGANTAR ····························································· ii

DAFTAR ISI ································································· iii

PETUNJUK PENGGUNAAN MODUL ·················································· iv

BAB I: PENDAHULUAN ························································· 1

1.1 Latar Belakang Transformasi Layanan Keolahragaan & Kepemudaan ········ 1

1.2 Landasan Hukum dan Regulasi ·········································· 2

1.3 Maksud dan Tujuan Penyusunan Modul ··································· 3

1.4 Ruang Lingkup dan Sasaran Peserta Pelatihan ·························· 4

BAB II: ANALISIS KEBUTUHAN DIKLAT (DIF & POHON KEPUTUSAN DOE-HDBK-1078-94) ····· 5

2.1 Konsep Dasar Analisis DIF ············································ 5

2.2 Kriteria Skala Penilaian Difficulty, Importance, dan Frequency ······· 6

2.3 Matriks Penilaian 7 Tugas Jabatan Operator Layanan Operasional ······· 7

2.4 Logika Pohon Keputusan DOE-HDBK-1078-94 ······························ 9

2.5 Rekomendasi Bentuk Pembelajaran Hasil Analisis ······················· 11

BAB III: ANALISIS TUGAS TERPILIH (FORM 5: T02 - MITIGASI & RESOLUSI BENTROK JADWAL) ····· 13

3.1 Profil dan Justifikasi Pemilihan Tugas Kritis T02 ···················· 13

3.2 Analisis Tahapan Kinerja (Performance Steps & Sub-Tasks) ············· 14

3.3 Matriks Pengetahuan, Keterampilan, dan Sikap Kerja (KSA Matrix) ······ 16

3.4 Sarana, Alat, Bahan, dan Regulasi Acuan Operasional ·················· 18

3.5 Standar Kinerja dan Indikator Keberhasilan Tugas ····················· 19

BAB IV: DESAIN INSTRUKSIONAL & LEMBAR KERJA PESERTA (LK 1 - LK 4) ·········· 21

4.1 Lembar Kerja 1: Analisis Instruksional dan Pemetaan Hirarki ·········· 21

4.2 Lembar Kerja 2: Perumusan TIU dan TIK/IHB Berbasis Kaidah ABCD ······· 23

4.3 Lembar Kerja 3: Pemetaan Materi Pokok (MP 1–5) dan Submateri Pokok (SMP) ····· 25

4.4 Lembar Kerja 4: Rencana Skenario Pembelajaran & Alokasi Waktu ········ 27

4.5 Rubrik Penilaian Observasi Unjuk Kerja (Performance Assessment Checklist) ····· 29

BAB V: ARSITEKTUR TEKNOLOGI & PANDUAN KODE SUMBER SIPELOR BEDAS ············ 31

5.1 Arsitektur Sistem Tiga-Lapis (Three-Tier Enterprise Cloud) ··········· 31

5.2 Aplikasi Mobile SIPELOR (Flutter, Clean Architecture & Offline Cache) ····· 33

5.3 Basis Data Cloud Supabase (PostgreSQL, RLS Policies & Atomic RPC) ····· 35

5.4 Panel Administrasi Desktop & Web (Role-Based Access Control & GIS Leaflet) ····· 38

5.5 Tata Kelola Keamanan Siber (Anti-Tampering, RASP & Audit Logging) ····· 41

BAB VI: PENUTUP, RENCANA TINDAK LANJUT & LEMBAR PENGESAHAN RESMI ··········· 44

6.1 Kesimpulan ··························································· 44

6.2 Rencana Aksi Pasca Diklat ············································ 45

6.3 Lembar Pengesahan Pelatihan Resmi ···································· 46

DAFTAR PUSTAKA ····························································· 47


# PETUNJUK PENGGUNAAN MODUL

Untuk mencapai penguasaan kompetensi operasional dan pemahaman arsitektur secara optimal, peserta pelatihan disarankan mengikuti langkah-langkah belajar sebagai berikut:

- 1. Pemahaman Konteks: Pelajari BAB I untuk memahami urgensi transformasi digital dan landasan regulasi retribusi sarana keolahragaan daerah.
- 2. Telaah Metodologi: Pelajari BAB II untuk mengetahui justifikasi ilmiah mengapa tugas resolusi bentrok jadwal dipilih sebagai prioritas pelatihan.
- 3. Penguasaan Tugas Form 5: Dalami BAB III untuk menguasai tahapan kerja operasional, batas kritis waktu resolusi, dan standar etika pelayanan aparatur.
- 4. Praktik Instruksional: Kerjakan Lembar Kerja Peserta (LK 1–4) pada BAB IV secara bertahap dalam simulasi kelompok dan latihan role-play.
- 5. Evaluasi Kinerja: Gunakan Rubrik Observasi Kinerja pada akhir BAB IV untuk mengevaluasi kesiapan operasional di lapangan.
- 6. Penerapan Teknologi: Rujuk BAB V untuk memahami implementasi perangkat lunak Flutter, konfigurasi Row Level Security Supabase, dan pemetaan Leaflet GIS.

# BAB I: PENDAHULUAN


## 1.1 Latar Belakang Transformasi Layanan Keolahragaan & Kepemudaan

Dinas Pemuda dan Olahraga (DISPORA) Kabupaten Bandung mengemban amanah strategis dalam mengelola berbagai gelanggang dan sarana keolahragaan berstandar nasional dan internasional, termasuk Stadion Si Jalak Harupat (SJH), Gedung Olahraga (GOR) Indoor Soreang, Lapangan Tenis, Lapangan Panahan, serta sarana prasarana olahraga di tingkat kecamatan dan desa se-Kabupaten Bandung.

Tingginya antusiasme masyarakat, klub olahraga profesional, komunitas kepemudaan, serta agenda kedinasan Pemerintah Daerah sering kali menimbulkan gesekan penjadwalan pemakaian sarana. Pengelolaan secara manual atau semi-digital konvensional telah terbukti rentan menimbulkan tumpang tindih jadwal (double booking), keterlambatan verifikasi retribusi daerah, dan minimnya transparansi penerimaan Pendapatan Asli Daerah (PAD). Menjawab tantangan tersebut, DISPORA Kabupaten Bandung meluncurkan platform terintegrasi SIPELOR BEDAS (Sistem Informasi Pelayanan Olahraga dan Kepemudaan) yang mengintegrasikan aplikasi mobile publik, panel administrasi verifikasi, dan pemetaan spasial (GIS) Satu Data Kepemudaan.


## 1.2 Landasan Hukum dan Regulasi

- a. Undang-Undang Republik Indonesia Nomor 11 Tahun 2022 tentang Keolahragaan.
- b. Undang-Undang Republik Indonesia Nomor 40 Tahun 2009 tentang Kepemudaan.
- c. Peraturan Presiden Republik Indonesia Nomor 95 Tahun 2018 tentang Sistem Pemerintahan Berbasis Elektronik (SPBE).
- d. Peraturan Menteri Pemuda dan Olahraga Republik Indonesia tentang Standar Sarana dan Prasarana Olahraga.
- e. Peraturan Daerah Kabupaten Bandung Nomor 1 Tahun 2024 tentang Pajak Daerah dan Retribusi Daerah (khususnya pemanfaatan sarana dan prasarana keolahragaan milik pemerintah daerah).
- f. Standar Operasional Prosedur DISPORA Kabupaten Bandung Nomor SOP-04/DISPORA/2026 tentang Penyesuaian dan Resolusi Jadwal Penggunaan Fasilitas Olahraga Daerah.

## 1.3 Maksud dan Tujuan Penyusunan Modul

Penyusunan modul ini dimaksudkan untuk memberikan pedoman terstruktur dan terstandar bagi penyelenggaraan diklat aparatur DISPORA Kabupaten Bandung. Adapun tujuannya adalah:

- 1. Membekali operator layanan operasional dengan pemahaman hukum dan SOP penanganan bentrok jadwal pemakaian lapangan.
- 2. Meningkatkan keterampilan teknis navigasi dan manipulasi data pada sistem SIPELOR BEDAS (Supabase Backend & Admin Panel).
- 3. Membangun sikap kerja aparatur yang solutif, transparan, beretika, dan bebas dari praktik gratifikasi dalam alokasi sarana publik.
- 4. Menyediakan dokumentasi arsitektur sistem dan kode sumber bagi tim teknis IT DISPORA demi kesinambungan pemeliharaan aplikasi.

## 1.4 Ruang Lingkup dan Sasaran Peserta Pelatihan

Modul ini mencakup analisis kebutuhan diklat berbasis metode DIF, analisis tugas terpilih Form 5 (T02), desain kurikulum instruksional (LK 1 s/d LK 4), instrumen observasi unjuk kerja, serta kajian arsitektur kode sumber perangkat lunak (Flutter, PostgreSQL Supabase, Electron Desktop, dan Leaflet GIS). Sasaran peserta adalah Pranata Komputer, Pengelola Sarana dan Prasarana, Petugas Loket/Verifikator, serta Staf Bidang Kepemudaan di lingkungan DISPORA Kabupaten Bandung.


# BAB II: ANALISIS KEBUTUHAN DIKLAT (DIF & POHON KEPUTUSAN DOE-HDBK-1078-94)


## 2.1 Konsep Dasar Analisis DIF

Analisis DIF merupakan pendekatan kuantitatif terstandar internasional yang diperkenalkan oleh Departemen Energi Amerika Serikat (DOE-HDBK-1078-94: A Systematic Approach to Training) untuk menyaring dan menentukan tugas-tugas jabatan yang paling layak dan mendesak untuk diintervensi melalui program pelatihan terstruktur (Training Intervention). Analisis ini mengevaluasi setiap tugas berdasarkan tiga dimensi kritis:

- 1. Difficulty (Tingkat Kesulitan): Tingkat kerumitan kognitif, psikomotorik, atau afektif dalam menyelesaikan tugas.
- 2. Importance (Tingkat Kepentingan/Dampak): Besarnya dampak atau konsekuensi fatalitas terhadap pelayanan, hukum, dan keuangan daerah jika tugas gagal dilaksanakan secara benar.
- 3. Frequency (Frekuensi Keterjadian): Tingkat keseringan tugas tersebut dihadapi atau dilaksanakan oleh aparatur dalam kurun waktu operasional kerja harian/mingguan.

## 2.2 Kriteria Skala Penilaian Standar

Setiap parameter dinilai menggunakan skala Likert 1 sampai 5 dengan deskriptor objektif:


| Skor | Difficulty (Kesulitan) | Importance (Kepentingan) | Frequency (Frekuensi) |
| --- | --- | --- | --- |
| 1 | Sangat Mudah: Prosedur rutin tanpa variasi. | Sangat Rendah: Tidak berdampak pada layanan. | Jarang Sekali: < 1 kali per tahun. |
| 2 | Mudah: Butuh sedikit panduan umum. | Rendah: Dampak administratif kecil dapat diperbaiki. | Jarang: 1–3 kali dalam 6 bulan. |
| 3 | Sedang: Butuh pemahaman aturan kerja. | Sedang: Berdampak pada keterlambatan minor layanan. | Sedang: 1–3 kali per bulan. |
| 4 | Sulit: Melibatkan negosiasi regulasi multi-pihak. | Tinggi: Komplain publik & potensi sengketa hukum. | Sering: 1–4 kali per minggu. |
| 5 | Sangat Sulit: Tekanan tinggi, konflik jadwal & audit PAD. | Sangat Kritis: Fatalitas PAD, gugatan hukum, citra dinas. | Sangat Sering: Dilakukan setiap hari kerja. |


## 2.3 Matriks Penilaian 7 Tugas Jabatan Operator Layanan Operasional

Berdasarkan identifikasi tugas pokok aparatur pengelola SIPELOR BEDAS, diperoleh matriks DIF sebagai berikut:


| Kode | Nama Tugas Jabatan | D | I | F | Total (D×I×F) | Keputusan Diklat |
| --- | --- | --- | --- | --- | --- | --- |
| T01 | Verifikasi Berkas Persyaratan Pemesanan Lapangan | 2 | 4 | 5 | 40 | Job Aid (Alat Bantu) |
| T02 | Mitigasi & Resolusi Bentrok Jadwal Pemakaian Lapangan | 5 | 5 | 4 | 100 | PELATIHAN DIKLAT UTAMA |
| T03 | Validasi Bukti Pembayaran & Penerbitan Billing Retribusi | 3 | 5 | 4 | 60 | Job Aid / On the Job |
| T04 | Pelayanan Check-in Pengguna via Pemindaian QR Code | 2 | 3 | 5 | 30 | On the Job Training |
| T05 | Rekonsiliasi Penerimaan Kas Retribusi Daerah Mingguan | 3 | 4 | 3 | 36 | On the Job Training |
| T06 | Penanganan Pengaduan dan Kendala Fasilitas Lapangan | 3 | 4 | 3 | 36 | Job Aid / SOP |
| T07 | Inventarisasi dan Pemutakhiran Kondisi Sarpras | 2 | 4 | 2 | 16 | Job Aid / Formulir |


## 2.4 Logika Pohon Keputusan DOE-HDBK-1078-94

Berdasarkan diagram alur pohon keputusan DOE-HDBK-1078-94, Tugas T02 dievaluasi melalui serangkaian gerbang logika penentu:

- Gerbang 1 (Importance > 3?): YA. Tugas T02 memiliki dampak langsung terhadap kepatuhan Perda No. 1/2024 dan potensi sengketa hukum publik. Konsekuensi kesalahan fatal.
- Gerbang 2 (Difficulty > 3?): YA. Tugas T02 membutuhkan analisis hak istimewa protokoler daerah vs penyewa umum, negosiasi persuasi, serta manipulasi data sistem. Tidak dapat diselesaikan hanya dengan membaca formulir sederhana.
- Gerbang 3 (Frequency > 2?): YA. Terjadi 1–4 kali per minggu akibat padatnya permohonan sarana olahraga di Kabupaten Bandung.
- Keputusan Akhir Pohon DOE: T02 dialokasikan secara mutlak ke dalam Pelatihan Terstruktur Berbasis Kelas dan Praktik Simulasi Laboratorium Komputer.

# BAB III: ANALISIS TUGAS TERPILIH (FORM 5: T02 - MITIGASI & RESOLUSI BENTROK JADWAL)


## 3.1 Profil dan Justifikasi Pemilihan Tugas Kritis T02

FORM 5 - LEMBAR ANALISIS TUGAS TERPILIH (SELECTED TASK ANALYSIS)

- Jabatan: Operator Layanan Operasional / Pranata Komputer / Pengelola Sarpras.
- Nama Tugas: T02 — Mitigasi, Negosiasi, dan Resolusi Bentrok Jadwal Pemakaian Lapangan Olahraga.
- Unit Kerja: Dinas Pemuda dan Olahraga Kabupaten Bandung.
- Justifikasi Kritis: Tugas ini merupakan titik tumpu utama keberhasilan tata kelola sistem SIPELOR. Kesalahan dalam menangani bentrok jadwal berdampak pada sengketa keterbukaan informasi, potensi kerugian retribusi daerah, dan hilangnya kepercayaan publik terhadap profesionalitas aparatur DISPORA.

## 3.2 Analisis Tahapan Kinerja (Performance Steps & Sub-Tasks)

Pelaksanaan Tugas T02 diuraikan ke dalam 5 langkah kerja operasional berurutan:


### Langkah 1: Deteksi Dini & Identifikasi Konflik Jadwal

- 1.1 Membuka menu 'Kalender Penggunaan' dan 'Notifikasi Konflik' pada Dashboard Admin SIPELOR.
- 1.2 Mengidentifikasi kode booking yang saling tumpang tindih pada tanggal, jam, dan venue yang sama.
- 1.3 Mencatat profil kedua pihak pemohon (kategori: agenda kedinasan Pemkab/KONI vs pemohon masyarakat umum).

### Langkah 2: Analisis Hierarki Prioritas & Regulasi Acuan

- 2.1 Memeriksa status legalitas surat permohonan acara protokoler daerah sesuai SOP-04/DISPORA/2026.
- 2.2 Menguji status pembayaran retribusi pihak penyewa umum berdasarkan bukti transfer Kas Daerah.
- 2.3 Menetapkan pihak yang berhak mempertahankan jadwal dan pihak yang diajukan untuk penyesuaian (rescheduling) secara objektif tanpa diskriminasi.

### Langkah 3: Komunikasi & Negosiasi Persuasif

- 3.1 Menghubungi kontak penanggung jawab pihak pemohon terdampak dalam waktu maksimal 2 jam sejak deteksi sistem.
- 3.2 Menyampaikan permohonan maaf dinas dan penjelasan landasan regulasi kedinasan secara santun.
- 3.3 Menawarkan minimal 2 alternatif solusi: (a) Penggeseran jam pada hari yang sama, (b) Pemindahan ke venue setara, atau (c) Pengalihan ke pekan berikutnya dengan fasilitas kompensasi gratis penerangan lampu.

### Langkah 4: Eksekusi Penyesuaian Jadwal pada Sistem SIPELOR

- 4.1 Mengakses detail booking pada Admin Panel dan memilih opsi 'Reschedule / Pindah Jadwal'.
- 4.2 Memilih slot tanggal dan jam pengganti yang telah disepakati bersama pemohon.
- 4.3 Menyimpan perubahan sehingga sistem secara otomatis mengunci (lock) slot baru dan membebaskan slot lama.
- 4.4 Mengirimkan pembaruan e-tiket dan kode QR valid ke akun mobile penyewa.

### Langkah 5: Penerbitan Berita Acara & Pelaporan Audit Trail

- 5.1 Menyusun Berita Acara Penyesuaian Jadwal (Format BA-02) yang ditandatangani operator dan pemohon.
- 5.2 Mengunggah berkas scan BA-02 ke repositori berkas booking pada sistem.
- 5.3 Mencatat log audit mutasi jadwal untuk keperluan pemeriksaan BPK / Inspektorat Daerah.

## 3.3 Matriks Pengetahuan, Keterampilan, dan Sikap Kerja (KSA Matrix)


| Langkah | Knowledge (Pengetahuan) | Skill (Keterampilan) | Attitude (Sikap Kerja) |
| --- | --- | --- | --- |
| Langkah 1 | Paham arsitektur kalender SIPELOR & basis data Supabase. | Cepat memfilter data konflik dan memvalidasi ID booking. | Cermat, waspada, dan teliti memeriksa rincian jam. |
| Langkah 2 | Kuasai Perda No. 1/2024 dan SOP-04 skala prioritas. | Menganalisis urgensi acara dan status hukum pembayaran. | Objektif, adil, tegas, dan berintegritas tinggi. |
| Langkah 3 | Teknik komunikasi persuasif dan manajemen komplain. | Negosiasi win-win solution dan peredaman emosi pemohon. | Empatik, santun, sabar, dan mengutamakan pelayanan prima. |
| Langkah 4 | Prosedur modul admin SIPELOR dan alur transaksi RLS. | Cepat mengeksekusi mutasi jadwal tanpa error sistem. | Disiplin, bertanggung jawab, dan tepat waktu. |
| Langkah 5 | Format baku Berita Acara dan prinsip audit trail SPBE. | Menyusun dokumentasi yuridis dan mengunggah e-dokumen. | Akuntabel, transparan, dan patuh tata kelola arsip. |


## 3.4 Sarana, Alat, Bahan, dan Regulasi Acuan Operasional

- 1. Perangkat Keras: Komputer Desktop / Laptop kerja terhubung internet dengan web browser modern dan SIPELOR Admin Desktop Client.
- 2. Perangkat Lunak: Platform SIPELOR BEDAS (Admin Dashboard, Database PostgreSQL Supabase, WhatsApp Gateway Notifikasi).
- 3. Dokumen & Formulir: Formulir Berita Acara Penyesuaian Jadwal (BA-02), lembar verifikasi pembayaran Kasda, stempel dinas.
- 4. Regulasi Acuan: Perda Kab. Bandung No. 1/2024, Keputusan Bupati tentang Penggunaan Si Jalak Harupat, SOP-04/DISPORA/2026.

## 3.5 Standar Kinerja dan Indikator Keberhasilan Tugas

- a. Kecepatan Respons: Waktu tanggap (response time) deteksi bentrok jadwal maksimal 60 menit sejak terbitnya permohonan ganda.
- b. Efektivitas Negosiasi: Tingkat penerimaan pemohon terhadap opsi solusi penyesuaian jadwal minimal 90% tanpa eskalasi sengketa.
- c. Kepatuhan Administratif: 100% mutasi jadwal tercatat pada log audit sistem dan memiliki arsip Berita Acara sah.
- d. Akuntabilitas Keuangan: Nol rupiah kerugian retribusi daerah (PAD) akibat kesalahan pemindahan jadwal atau pembatalan sepihak.

# BAB IV: DESAIN INSTRUKSIONAL & LEMBAR KERJA PESERTA (LK 1 - LK 4)


## 4.1 Lembar Kerja 1: Analisis Instruksional dan Pemetaan Hirarki

Tujuan Instruksional Umum (TIU): Peserta pelatihan mampu melaksanakan mitigasi, analisis regulasi, negosiasi persuasif, dan eksekusi teknis penyesuaian jadwal bentrok pada sistem SIPELOR BEDAS sesuai dengan SOP-04/DISPORA/2026 dan Perda No. 1/2024 secara tepat, cepat, dan akuntabel.

Struktur Hirarki Kompetensi Instruksional:

- • Sub-Kompetensi 1 (Mendasari): Mengidentifikasi hierarki prioritas penggunaan fasilitas dan dasar hukum Perda No. 1/2024.
- • Sub-Kompetensi 2 (Menganalisis): Mendeteksi potensi bentrok jadwal pada sistem SIPELOR dan memverifikasi validitas permohonan.
- • Sub-Kompetensi 3 (Menerapkan): Merumuskan opsi alternatif solusi (rescheduling / venue setara) dan menyusun Berita Acara.
- • Sub-Kompetensi 4 (Mendemonstrasikan): Melakukan komunikasi persuasif kepada pemohon dan mengeksekusi mutasi jadwal pada sistem.

## 4.2 Lembar Kerja 2: Perumusan TIU dan TIK/IHB Berbasis Kaidah ABCD

Perumusan Indikator Hasil Belajar (IHB) dirumuskan berdasarkan format Audience, Behavior, Condition, and Degree (ABCD):


| No | Kode | Rumusan TIK / IHB (Kaidah ABCD) | Level Bloom | Keterkaitan Materi |
| --- | --- | --- | --- | --- |
| 1 | IHB 1 | Peserta dapat mengidentifikasi hierarki prioritas pemanfaatan fasilitas sarana olahraga sesuai regulasi Perda No. 1/2024 secara tepat tanpa kesalahan acuan. | C1 (Mengingat) | Struktur Regulasi Retribusi & Hak Pakai |
| 2 | IHB 2 | Diberikan data notifikasi tumpang tindih pesanan, peserta dapat menganalisis akar penyebab konflik jadwal pada kalender SIPELOR secara akurat. | C2 (Memahami) | Navigasi Kalender Admin & Supabase |
| 3 | IHB 3 | Diberikan kasus bentrok antara OPD Pemkab dan penyewa umum berbayar, peserta dapat menentukan opsi solusi resolusi jadwal sesuai SOP-04 dengan cepat. | C3 (Menerapkan) | Penyusunan Opsi Kompensasi & Rescheduling |
| 4 | IHB 4 | Melalui simulasi meja, peserta dapat mendemonstrasikan teknik komunikasi persuasif dan penyusunan Berita Acara Rekonsiliasi tanpa keluhan. | C3 (Menerapkan) | Komunikasi Pelayanan & Administrasi BA |
| 5 | IHB 5 | Diberikan skenario sengketa jadwal multi-pihak, peserta dapat mengevaluasi dan menetapkan keputusan alokasi lapangan terbaik secara objektif dan akuntabel. | C4 (Menganalisis) | Audit Trail & Pengesahan Mutasi Sistem |


## 4.3 Lembar Kerja 3: Pemetaan Materi Pokok (MP 1–5) dan Submateri Pokok (SMP)

Kurikulum diklat diturunkan ke dalam 5 Materi Pokok (MP) terpadu:

- MP 1: Kerangka Hukum & Kebijakan Hak Pakai Sarana Olahraga → Regulasi Retribusi Daerah, Ketentuan Hak Pakai, Hak Istimewa Acara Kenegaraan/Protokoler Daerah, dan Klausul Force Majeure.
- MP 2: Prosedur Operasional Standar (SOP) Penanganan Bentrok Jadwal → Matriks Deteksi Dini Sistem, Alur Notifikasi Tumpang Tindih, dan Prosedur Validasi Surat Perintah Pimpinan.
- MP 3: Rekayasa Solusi Penjadwalan & Kompensasi Layanan → Teknik Penyesuaian Slot Waktu (Rescheduling), Penawaran Lapangan Setara, dan Mekanisme Penerbitan Voucher Kompensasi Retribusi.
- MP 4: Komunikasi Pelayanan & Administrasi Berita Acara → Psikologi Pelayanan Prima, Teknik De-eskalasi Ketegangan Penyewa, dan Format Baku Berita Acara Rekonsiliasi (BA-02).
- MP 5: Eksekusi Teknis Sistem SIPELOR & Audit Log Trail → Pembaruan Status Jadwal Real-time, Pemutakhiran Database Supabase, dan Pengiriman E-tiket QR Code Pengganti.

## 4.4 Lembar Kerja 4: Rencana Skenario Pembelajaran & Alokasi Waktu

Pelatihan dilaksanakan selama 2 hari kerja (Total 16 Jam Pelajaran / JP @ 45 menit):

- • Hari 1 (8 JP): Pembahasan Regulasi Perda No. 1/2024, Prosedur Baku SOP-04, Telaah Studi Kasus Nyata Si Jalak Harupat, dan Diskusi Kelompok Terarah.
- • Hari 2 (8 JP): Praktik Simulasi Komunikasi Persuasif (Role-Play), Eksekusi Sistem di Laboratorium Komputer Admin SIPELOR, Evaluasi Unjuk Kerja, dan Penyusunan Berita Acara.

## 4.5 Rubrik Penilaian Observasi Unjuk Kerja (Performance Assessment Checklist)

Penilaian unjuk kerja peserta dilakukan secara autentik oleh fasilitator/instruktur selama sesi simulasi praktik role-play dan manipulasi sistem admin laboratorium dengan rubrik berbobot:


| No | Dimensi Unjuk Kerja (Kinerja Praktik) | Bobot | Indikator Penilaian Kinerja (Skor 1-100) |
| --- | --- | --- | --- |
| 1 | Kecepatan & Akurasi Deteksi Jadwal | 20% | Kemampuan memfilter slot bentrok di kalender admin dalam < 5 menit. |
| 2 | Ketepatan Analisis Regulasi & Prioritas | 20% | Mendasarkan urutan prioritas pada Perda 1/2024 dan instruksi kedinasan. |
| 3 | Etika Komunikasi & Negosiasi Persuasif | 25% | Penggunaan bahasa santun, empati, dan keberhasilan menawarkan solusi win-win. |
| 4 | Keterampilan Operasional Sistem SIPELOR | 20% | Kecepatan dan ketepatan melakukan mutasi jadwal, generate QR e-tiket baru. |
| 5 | Kelengkapan Berita Acara & Audit Trail | 15% | Kerapian dokumen BA-02, tanda tangan para pihak, dan catatan log mutasi. |


# BAB V: ARSITEKTUR TEKNOLOGI & PANDUAN KODE SUMBER SIPELOR BEDAS


## 5.1 Arsitektur Sistem Tiga-Lapis (Three-Tier Enterprise Cloud)

Platform SIPELOR BEDAS dibangun dengan arsitektur enterprise modern yang menjamin skalabilitas, integritas data, dan ketersediaan tinggi:

- 1. Presentation Tier (Frontend): Aplikasi Mobile Android/iOS (Flutter) untuk penyewa umum dan wasit, serta Web Portal / Desktop Admin (Electron) untuk operator dinas.
- 2. Application / Logic Tier: RESTful API Supabase, Node.js Microservices, Engine Pengesahan QR Code, dan Background Workers sinkronisasi pembayaran.
- 3. Data Tier (Cloud Database): PostgreSQL Database berkinerja tinggi, Supabase Auth dengan GoTrue, Row Level Security (RLS) terisolasi per role, dan Object Storage terenkripsi.

## 5.2 Aplikasi Mobile SIPELOR (Flutter, Clean Architecture & Offline Cache)

- • Struktur Folder: Mengikuti prinsip Clean Architecture (data layer, domain layer, presentation layer) yang memisahkan logika bisnis dari UI.
- • State Management: Menggunakan Provider / Riverpod untuk reaktivitas antarmuka yang cepat dan hemat memori.
- • Offline-First Caching: Memanfaatkan SharedPreferences terenkripsi dan SQLite lokal sehingga e-tiket tetap dapat ditampilkan meski tanpa koneksi internet di gerbang stadion.

## 5.3 Basis Data Cloud Supabase (PostgreSQL, RLS Policies & Triggers)

Seluruh data tersimpan secara aman pada engine PostgreSQL dengan pengamanan Row Level Security (RLS) aktif:

- • Tabel bookings: Menyimpan data reservasi lapangan, kode booking unik, status pembayaran, dan relasi waktu sewa.
- • Tabel fields / sarpras_desa: Menyimpan metadata gelanggang olahraga, titik koordinat latitude/longitude, foto fasilitas, dan tarif retribusi.
- • Tabel youth_organizations / bedas_preneur: Menyimpan database Satu Data Kepemudaan (OKP, Pemuda Pelopor, dan Wirausaha Muda).
- • Pencegahan Double Booking Atomik: Menggunakan PostgreSQL Stored Procedure dengan mekanisme row-locking (SELECT ... FOR UPDATE) untuk mencegah race condition saat ribuan pemohon mengakses slot populer di waktu bersamaan.

## 5.4 Panel Administrasi Desktop & Web (Role-Based Access Control & GIS Leaflet)

- • Teknologi: Dibangun dengan arsitektur SPA (Single Page Application) modern dan dibungkus menggunakan Electron untuk platform desktop Windows installer.
- • Role-Based Access: Pembagian hak akses berjenjang (Superadmin, Verifikator Sarpras, Pengelola Pemuda, Petugas Lapangan).
- • Integrasi GIS Interaktif: Memanfaatkan Leaflet.js dengan basemap CartoDB Voyager dan citra satelit Esri World Imagery untuk memetakan sebaran sarpras olahraga dan organisasi pemuda se-Kabupaten Bandung secara real-time.

## 5.5 Tata Kelola Keamanan Siber (Anti-Tampering, RASP & Audit Logging)

- • Anti-Tampering & RASP: Perlindungan aplikasi mobile dari percobaan dekompilasi, reverse engineering, deteksi root/jailbreak, dan SSL Certificate Pinning.
- • Audit Trail Imutabel: Setiap tindakan verifikasi, mutasi jadwal, dan pembatalan pesanan terekam ke tabel audit_logs dengan informasi alamat IP, user ID operator, timestamp, dan payload perubahan data.

# BAB VI: PENUTUP, RENCANA TINDAK LANJUT & LEMBAR PENGESAHAN RESMI


## 6.1 Kesimpulan

Penyusunan Modul Pelatihan Teknis dan Panduan Arsitektur Sistem SIPELOR BEDAS ini membuktikan bahwa modernisasi tata kelola sarana olahraga dan kepemudaan daerah bertumpu pada keselarasan antara integritas infrastruktur perangkat lunak dan keunggulan kompetensi aparatur pemerintah daerah.

Melalui penerapan metodologi DIF dan pohon keputusan DOE-HDBK-1078-94, tugas mitigasi bentrok jadwal (T02) telah berhasil dianalisis secara komprehensif ke dalam tahapan kinerja operasional terukur (Form 5), desain instruksional yang berfokus pada hasil (LK 1 s/d LK 4), instrumen rubrik penilaian unjuk kerja autentik, serta dokumentasi arsitektur teknologi yang kokoh dan berkelanjutan.


## 6.2 Rencana Aksi Pasca Diklat

- 1. Diklat Berkelanjutan: Penyelenggaraan pelatihan berkala bagi seluruh pengelola gelanggang olahraga dan operator loket se-Kabupaten Bandung minimal 2 kali dalam setahun.
- 2. Integrasi Satu Data: Integrasi modul pemantauan real-time ke dalam Command Center Kabupaten Bandung untuk transparansi pelaporan pimpinan.
- 3. Pemeliharaan Sistem: Pemeliharaan rutin sertifikat keamanan, backup basis data mingguan, dan audit kepatuhan SOP pelayanan secara konsisten.

## 6.3 Lembar Pengesahan Pelatihan Resmi

LEMBAR PENGESAHAN DOKUMEN MODUL PELATIHAN KEDINASAN
Nomor Dokumen: 800.1.2/MODUL-SIPELOR/DISPORA/2026


| Disusun Oleh: | Diverifikasi Oleh: | Disetujui & Disahkan Oleh: |
| --- | --- | --- |
| Tim Pengembang Teknis SIPELOR<br><br><br><br>RAMA AGIMULIA, S.Kom.<br>Pranata Komputer / Operator | Kepala Bidang Sarana & Prasarana<br><br><br><br>(___________________________)<br>NIP. | Kepala Dinas Pemuda dan Olahraga<br><br><br><br>H. ERWIN RINALDI, S.Sos., M.Si.<br>Pembina Utama Muda, IV/c<br>NIP. 19700512 199603 1 004 |


# DAFTAR PUSTAKA

- Departemen Energi Amerika Serikat (DOE). (1994). DOE-HDBK-1078-94: A Systematic Approach to Training - Training Program Handbook. Washington, D.C.: U.S. Department of Energy.
- Dinas Pemuda dan Olahraga Kabupaten Bandung. (2026). Standar Operasional Prosedur Penyesuaian Jadwal Penggunaan Sarana Olahraga Daerah (SOP-04/DISPORA/2026). Soreang: Pemkab Bandung.
- Lembaga Administrasi Negara Republik Indonesia (LAN RI). (2021). Pedoman Penyusunan Kurikulum dan Modul Pelatihan Teknis Aparatur Sipil Negara. Jakarta: LAN RI.
- Pemerintah Kabupaten Bandung. (2024). Peraturan Daerah Kabupaten Bandung Nomor 1 Tahun 2024 tentang Pajak Daerah dan Retribusi Daerah. Soreang: Lembaran Daerah Kabupaten Bandung.
- Pemerintah Republik Indonesia. (2022). Undang-Undang Republik Indonesia Nomor 11 Tahun 2022 tentang Keolahragaan. Jakarta: Lembaran Negara RI.
- Pemerintah Republik Indonesia. (2009). Undang-Undang Republik Indonesia Nomor 40 Tahun 2009 tentang Kepemudaan. Jakarta: Lembaran Negara RI.
- Pemerintah Republik Indonesia. (2018). Peraturan Presiden Nomor 95 Tahun 2018 tentang Sistem Pemerintahan Berbasis Elektronik. Jakarta: Lembaran Negara RI.
- Supabase Inc. (2025). Supabase Documentation: Row Level Security, Auth Architecture, and PostgreSQL Policies. Online: https://supabase.com/docs.
- Google Flutter Team. (2025). Flutter Architectural Overview & State Management Best Practices. Online: https://flutter.dev/docs.