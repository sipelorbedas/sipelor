import 'package:material_ui/material_ui.dart';

class OkpMockData {
  // Calculate Organization Health Score
  static int calculateHealthScore(Map<String, dynamic> okp) {
    // Bobot: Legalitas (30%), Pengurus (20%), Kegiatan (25%), Laporan (15%), Anggota (10%)
    double lScore = ((okp['health_legalitas'] as int?) ?? 0) * 0.30;
    double pScore = ((okp['health_pengurus'] as int?) ?? 0) * 0.20;
    double kScore = ((okp['health_kegiatan'] as int?) ?? 0) * 0.25;
    double lpScore = ((okp['health_laporan'] as int?) ?? 0) * 0.15;
    double aScore = ((okp['health_anggota'] as int?) ?? 0) * 0.10;
    return (lScore + pScore + kScore + lpScore + aScore).round();
  }

  static String getHealthLabel(int score) {
    if (score >= 85) return 'Sangat Aktif';
    if (score >= 70) return 'Aktif';
    if (score >= 50) return 'Cukup Aktif';
    return 'Perlu Pembinaan';
  }

  static Color getHealthColor(int score) {
    if (score >= 85) return Colors.green.shade600;
    if (score >= 70) return Colors.teal.shade600;
    if (score >= 50) return Colors.amber.shade700;
    return Colors.red.shade600;
  }

  static List<Map<String, dynamic>> getInitialOkpData() {
    return [
      {
        'id_okp': 1,
        'nama_okp': 'DPD KNPI Kabupaten Bandung',
        'singkatan': 'KNPI',
        'kategori': 'Kepemudaan',
        'tahun_berdiri': 1973,
        'alamat_sekretariat': 'Jl. Soreang Raya No. 45, Soreang',
        'kecamatan': 'Soreang',
        'kelurahan_desa': 'Soreang',
        'email': 'knpi.kabbandung@gmail.com',
        'telepon': '08123456789',
        'website': 'www.knpikabbandung.or.id',
        'status_aktif': 'Ya',

        // Legalitas
        'nomor_sk': 'SK/001/KNPI/2024',
        'tanggal_sk': '12 Maret 2024',
        'penerbit_sk': 'Kemenkumham RI',
        'nomor_akta': 'ACT-8899-2024',
        'npwp': '01.234.567.8-404.000',
        'rekening_organisasi': '1234567890',
        'nama_bank': 'BJB',
        'masa_berlaku_pengurus': '2024 - 2027',
        'dokumen_sk': 'sk_knpi_signed.pdf',
        'dokumen_ad_art': 'ad_art_knpi.pdf',

        // Kepengurusan
        'nama_ketua': 'M. Rifqy Fauzi',
        'nama_sekretaris': 'Dedi Suhendar',
        'nama_bendahara': 'Amel Amalia',
        'no_hp_ketua': '0812-3333-4444',
        'pendidikan_ketua': 'S2 Pascasarjana',
        'pekerjaan_ketua': 'Wirausaha / CEO',
        'jumlah_pengurus': 45,

        // Keanggotaan
        'anggota_laki': 2500,
        'anggota_perempuan': 1800,
        'usia_16_20': 800,
        'usia_21_25': 1500,
        'usia_26_30': 2000,
        'anggota_aktif': 3500,

        // Anggota list
        'anggota_list': [
          {
            'nama': 'M. Rifqy Fauzi',
            'alamat': 'Jl. Soreang Raya No. 45, Soreang',
            'gender': 'L',
            'usia': 29,
            'jabatan': 'Ketua Umum',
          },
          {
            'nama': 'Dedi Suhendar',
            'alamat': 'Kp. Gandasoli RT 03/02, Soreang',
            'gender': 'L',
            'usia': 28,
            'jabatan': 'Sekretaris',
          },
          {
            'nama': 'Amel Amalia',
            'alamat': 'Perum Soreang Indah Blok A No. 10, Soreang',
            'gender': 'P',
            'usia': 26,
            'jabatan': 'Bendahara',
          },
          {
            'nama': 'Hendra Setiawan',
            'alamat': 'Kp. Ciluncat RT 01/04, Kutawaringin',
            'gender': 'L',
            'usia': 27,
            'jabatan': 'Ketua Bidang Organisasi',
          },
          {
            'nama': 'Fitriani Lestari',
            'alamat': 'Jl. Banjaran No. 15, Banjaran',
            'gender': 'P',
            'usia': 24,
            'jabatan': 'Anggota',
          },
          {
            'nama': 'Roni Hermawan',
            'alamat': 'Kp. Parungserab RT 02/09, Soreang',
            'gender': 'L',
            'usia': 25,
            'jabatan': 'Anggota',
          },
          {
            'nama': 'Siti Nurhaliza',
            'alamat': 'Jl. Katapang Indah No. 12, Katapang',
            'gender': 'P',
            'usia': 23,
            'jabatan': 'Anggota',
          },
        ],

        // Kegiatan
        'kegiatan': [
          {
            'nama_kegiatan': 'Jambore Pemuda Bedas 2026',
            'tanggal_kegiatan': '05 Juni 2026',
            'lokasi': 'Baleendah',
            'jumlah_peserta': 150,
            'sumber_dana': 'Dispora',
            'anggaran': 50000000,
            'dokumentasi': 'jambore_pict.jpg',
            'laporan': 'lpj_jambore.pdf',
          },
          {
            'nama_kegiatan': 'Latihan Kepemimpinan Pemuda (LDKP)',
            'tanggal_kegiatan': '18 Juni 2026',
            'lokasi': 'Pusdikpom, Cimahi',
            'jumlah_peserta': 80,
            'sumber_dana': 'Mandiri',
            'anggaran': 20000000,
            'dokumentasi': 'ldkp_pict.jpg',
            'laporan': 'lpj_ldkp.pdf',
          },
        ],

        // Pembinaan
        'pernah_pelatihan': 'Ya',
        'jenis_pelatihan': 'Kepemimpinan Organisasi & Manajemen Konflik',
        'tahun_pelatihan': 2025,
        'bantuan_diterima': 'Ya',
        'nilai_bantuan': 35000000,
        'status_verifikasi': 'Terverifikasi',
        'catatan_verifikator':
            'Dokumen lengkap, pengurus sangat kooperatif, laporan tepat waktu.',

        // Health component scores (out of 100)
        'health_legalitas': 100,
        'health_pengurus': 100,
        'health_kegiatan': 95,
        'health_laporan': 90,
        'health_anggota': 100,
      },
      {
        'id_okp': 2,
        'nama_okp': 'Karang Taruna Kabupaten Bandung',
        'singkatan': 'Karang Taruna',
        'kategori': 'Sosial',
        'tahun_berdiri': 1980,
        'alamat_sekretariat': 'Kompleks Pemkab Blok C, Soreang',
        'kecamatan': 'Majalaya',
        'kelurahan_desa': 'Majalaya',
        'email': 'katar.kabbandung@yahoo.com',
        'telepon': '08234567890',
        'website': 'www.karangtarunakabbandung.org',
        'status_aktif': 'Ya',

        // Legalitas
        'nomor_sk': 'SK/992/KT/2023',
        'tanggal_sk': '20 Juni 2023',
        'penerbit_sk': 'Bupati Bandung',
        'nomor_akta': 'ACT-7788-2023',
        'npwp': '02.345.678.9-404.000',
        'rekening_organisasi': '0987654321',
        'nama_bank': 'BJB',
        'masa_berlaku_pengurus': '2023 - 2028',
        'dokumen_sk': 'sk_katar.pdf',
        'dokumen_ad_art': 'ad_art_katar.pdf',

        // Kepengurusan
        'nama_ketua': 'Asep Kurniawan',
        'nama_sekretaris': 'Wawan Kuswandi',
        'nama_bendahara': 'Lina Marlina',
        'no_hp_ketua': '0823-4444-5555',
        'pendidikan_ketua': 'S1 Ilmu Sosial',
        'pekerjaan_ketua': 'PNS / ASN',
        'jumlah_pengurus': 60,

        // Keanggotaan
        'anggota_laki': 5000,
        'anggota_perempuan': 4200,
        'usia_16_20': 3000,
        'usia_21_25': 3500,
        'usia_26_30': 2700,
        'anggota_aktif': 7500,

        // Anggota list
        'anggota_list': [
          {
            'nama': 'Asep Kurniawan',
            'alamat': 'Kompleks Pemkab Blok C, Soreang',
            'gender': 'L',
            'usia': 30,
            'jabatan': 'Ketua',
          },
          {
            'nama': 'Wawan Kuswandi',
            'alamat': 'Kp. Majalaya RT 01/05, Majalaya',
            'gender': 'L',
            'usia': 29,
            'jabatan': 'Sekretaris',
          },
          {
            'nama': 'Lina Marlina',
            'alamat': 'Kp. Solokan Jeruk RT 03/03, Solokan Jeruk',
            'gender': 'P',
            'usia': 27,
            'jabatan': 'Bendahara',
          },
          {
            'nama': 'Cecep Supriatna',
            'alamat': 'Kp. Bojong RT 02/07, Majalaya',
            'gender': 'L',
            'usia': 25,
            'jabatan': 'Koordinator Lingkungan Hidup',
          },
          {
            'nama': 'Dewi Sartika',
            'alamat': 'Jl. Laswi No. 110, Majalaya',
            'gender': 'P',
            'usia': 22,
            'jabatan': 'Anggota Bidang Sosial',
          },
          {
            'nama': 'Agus Mulyana',
            'alamat': 'Kp. Ciparay RT 04/01, Ciparay',
            'gender': 'L',
            'usia': 24,
            'jabatan': 'Anggota',
          },
          {
            'nama': 'Rina Astuti',
            'alamat': 'Jl. Raya Pacet No. 45, Pacet',
            'gender': 'P',
            'usia': 26,
            'jabatan': 'Anggota',
          },
        ],

        // Kegiatan
        'kegiatan': [
          {
            'nama_kegiatan': 'Bakti Sosial & Penghijauan Bantaran Sungai',
            'tanggal_kegiatan': '22 Mei 2026',
            'lokasi': 'Solokan Jeruk',
            'jumlah_peserta': 300,
            'sumber_dana': 'Sponsor',
            'anggaran': 15000000,
            'dokumentasi': 'baksos_katar.jpg',
            'laporan': 'lpj_baksos.pdf',
          },
        ],

        // Pembinaan
        'pernah_pelatihan': 'Ya',
        'jenis_pelatihan': 'Pemberdayaan Ekonomi Produktif & UMKM',
        'tahun_pelatihan': 2025,
        'bantuan_diterima': 'Ya',
        'nilai_bantuan': 25000000,
        'status_verifikasi': 'Terverifikasi',
        'catatan_verifikator':
            'Data legalitas akurat, program kerja sosial terlaksana rutin.',

        // Health component scores
        'health_legalitas': 100,
        'health_pengurus': 95,
        'health_kegiatan': 85,
        'health_laporan': 85,
        'health_anggota': 90,
      },
      {
        'id_okp': 3,
        'nama_okp': 'PC Pergerakan Mahasiswa Islam Indonesia',
        'singkatan': 'PMII',
        'kategori': 'Mahasiswa',
        'tahun_berdiri': 1960,
        'alamat_sekretariat': 'Perum Rancaekek Kencana No. 12, Rancaekek',
        'kecamatan': 'Rancaekek',
        'kelurahan_desa': 'Rancaekek Kulon',
        'email': 'pmii.bandungkab@pmii.id',
        'telepon': '08345678901',
        'website': 'www.pmiikabbandung.or.id',
        'status_aktif': 'Ya',

        // Legalitas
        'nomor_sk': 'SK/045/PB-PMII/2025',
        'tanggal_sk': '10 Januari 2025',
        'penerbit_sk': 'PB PMII Jakarta',
        'nomor_akta': 'ACT-2233-1960',
        'npwp': '03.456.789.0-404.000',
        'rekening_organisasi': '5432109876',
        'nama_bank': 'Mandiri',
        'masa_berlaku_pengurus': '2025 - 2026',
        'dokumen_sk': 'sk_pmii_2025.pdf',
        'dokumen_ad_art': 'ad_art_pmii.pdf',

        // Kepengurusan
        'nama_ketua': 'Farhan Alamsyah',
        'nama_sekretaris': 'Ilham Habibi',
        'nama_bendahara': 'Nabila Syakieb',
        'no_hp_ketua': '0838-5555-6666',
        'pendidikan_ketua': 'D4/S1 Sedang Studi',
        'pekerjaan_ketua': 'Mahasiswa',
        'jumlah_pengurus': 35,

        // Keanggotaan
        'anggota_laki': 650,
        'anggota_perempuan': 550,
        'usia_16_20': 500,
        'usia_21_25': 600,
        'usia_26_30': 100,
        'anggota_aktif': 950,

        // Anggota list
        'anggota_list': [
          {
            'nama': 'Farhan Alamsyah',
            'alamat': 'Perum Rancaekek Kencana No. 12, Rancaekek',
            'gender': 'L',
            'usia': 23,
            'jabatan': 'Ketua Cabang',
          },
          {
            'nama': 'Ilham Habibi',
            'alamat': 'Kp. Bojongloa RT 02/01, Rancaekek',
            'gender': 'L',
            'usia': 22,
            'jabatan': 'Sekretaris Cabang',
          },
          {
            'nama': 'Nabila Syakieb',
            'alamat': 'Jl. Rancaekek-Majalaya No. 8, Rancaekek',
            'gender': 'P',
            'usia': 21,
            'jabatan': 'Bendahara Cabang',
          },
          {
            'nama': 'Rahmat Hidayat',
            'alamat': 'Kp. Cicalengka RT 01/03, Cicalengka',
            'gender': 'L',
            'usia': 20,
            'jabatan': 'Kader Komisariat UIN',
          },
          {
            'nama': 'Siska Amelia',
            'alamat': 'Kp. Rancaekek Wetan RT 03/05, Rancaekek',
            'gender': 'P',
            'usia': 19,
            'jabatan': 'Anggota',
          },
          {
            'nama': 'Yusuf Mansur',
            'alamat': 'Jl. Dangdeur No. 50, Rancaekek',
            'gender': 'L',
            'usia': 22,
            'jabatan': 'Anggota',
          },
        ],

        // Kegiatan
        'kegiatan': [
          {
            'nama_kegiatan': 'Masa Penerimaan Anggota Baru (MAPABA)',
            'tanggal_kegiatan': '10 April 2026',
            'lokasi': 'Kampus UIN SGD, Rancaekek',
            'jumlah_peserta': 120,
            'sumber_dana': 'Mandiri',
            'anggaran': 8000000,
            'dokumentasi': 'mapaba_pmii.png',
            'laporan': 'lpj_mapaba.pdf',
          },
        ],

        // Pembinaan
        'pernah_pelatihan': 'Ya',
        'jenis_pelatihan':
            'Kaderisasi Mahasiswa & Kepemimpinan Tingkat Menengah',
        'tahun_pelatihan': 2026,
        'bantuan_diterima': 'Tidak',
        'nilai_bantuan': 0,
        'status_verifikasi': 'Terverifikasi',
        'catatan_verifikator':
            'Aktif dalam pembinaan akademis mahasiswa di Kabupaten Bandung.',

        // Health component scores
        'health_legalitas': 95,
        'health_pengurus': 90,
        'health_kegiatan': 80,
        'health_laporan': 75,
        'health_anggota': 80,
      },
      {
        'id_okp': 4,
        'nama_okp': 'Kwartir Cabang Gerakan Pramuka',
        'singkatan': 'Pramuka',
        'kategori': 'Kepemudaan',
        'tahun_berdiri': 1961,
        'alamat_sekretariat': 'Jl. Raya Baleendah No. 102, Baleendah',
        'kecamatan': 'Baleendah',
        'kelurahan_desa': 'Baleendah',
        'email': 'pramuka.kabbandung@gmail.com',
        'telepon': '08456789012',
        'website': 'www.pramukakabbandung.org',
        'status_aktif': 'Ya',

        // Legalitas
        'nomor_sk': 'SK/005/PRAMUKA/2023',
        'tanggal_sk': '15 Agustus 2023',
        'penerbit_sk': 'Kwartir Nasional Pramuka',
        'nomor_akta': 'ACT-1122-1961',
        'npwp': '04.567.890.1-404.000',
        'rekening_organisasi': '9876123450',
        'nama_bank': 'BJB',
        'masa_berlaku_pengurus': '2023 - 2028',
        'dokumen_sk': 'sk_pramuka.pdf',
        'dokumen_ad_art': 'ad_art_pramuka.pdf',

        // Kepengurusan
        'nama_ketua': 'H. Dadang M. Naser',
        'nama_sekretaris': 'Endang Sudrajat',
        'nama_bendahara': 'Yeni Wahyuni',
        'no_hp_ketua': '0811-7777-8888',
        'pendidikan_ketua': 'S2 Manajemen',
        'pekerjaan_ketua': 'Pensiunan PNS / Tokoh Masyarakat',
        'jumlah_pengurus': 75,

        // Keanggotaan
        'anggota_laki': 15000,
        'anggota_perempuan': 13500,
        'usia_16_20': 20000,
        'usia_21_25': 6000,
        'usia_26_30': 2500,
        'anggota_aktif': 22000,

        // Anggota list
        'anggota_list': [
          {
            'nama': 'H. Dadang M. Naser',
            'alamat': 'Jl. Raya Baleendah No. 102, Baleendah',
            'gender': 'L',
            'usia': 30,
            'jabatan': 'Ketua Kwartir',
          },
          {
            'nama': 'Endang Sudrajat',
            'alamat': 'Kp. Manggahang RT 02/04, Baleendah',
            'gender': 'L',
            'usia': 29,
            'jabatan': 'Sekretaris',
          },
          {
            'nama': 'Yeni Wahyuni',
            'alamat': 'Perum Griya Prima Asri Blok E, Baleendah',
            'gender': 'P',
            'usia': 28,
            'jabatan': 'Bendahara',
          },
          {
            'nama': 'Taufik Hidayat',
            'alamat': 'Kp. Jelekong RT 01/05, Baleendah',
            'gender': 'L',
            'usia': 22,
            'jabatan': 'Pramuka Pandega',
          },
          {
            'nama': 'Lia Safitri',
            'alamat': 'Kp. Bojongsoang RT 03/06, Bojongsoang',
            'gender': 'P',
            'usia': 20,
            'jabatan': 'Pramuka Penegak Bantara',
          },
          {
            'nama': 'Dadan Ramdani',
            'alamat': 'Jl. Ciparay-Baleendah No. 22, Baleendah',
            'gender': 'L',
            'usia': 24,
            'jabatan': 'Anggota DKR',
          },
          {
            'nama': 'Restu Amelia',
            'alamat': 'Kp. Cileunyi RT 02/02, Cileunyi',
            'gender': 'P',
            'usia': 18,
            'jabatan': 'Pramuka Penegak',
          },
        ],

        // Kegiatan
        'kegiatan': [
          {
            'nama_kegiatan': 'Jambore Cabang Gerakan Pramuka',
            'tanggal_kegiatan': '12 Maret 2026',
            'lokasi': 'Bumi Perkemahan Ranca Upas',
            'jumlah_peserta': 1200,
            'sumber_dana': 'Dispora',
            'anggaran': 120000000,
            'dokumentasi': 'jamcab_pramuka.jpg',
            'laporan': 'lpj_jamcab.pdf',
          },
        ],

        // Pembinaan
        'pernah_pelatihan': 'Ya',
        'jenis_pelatihan': 'Kursus Mahir Dasar (KMD) Pembina Pramuka',
        'tahun_pelatihan': 2025,
        'bantuan_diterima': 'Ya',
        'nilai_bantuan': 75000000,
        'status_verifikasi': 'Terverifikasi',
        'catatan_verifikator':
            'Organisasi kepanduan terbesar di Kabupaten, tertata sangat profesional.',

        // Health component scores
        'health_legalitas': 100,
        'health_pengurus': 100,
        'health_kegiatan': 90,
        'health_laporan': 95,
        'health_anggota': 95,
      },
      {
        'id_okp': 5,
        'nama_okp': 'Purna Paskibraka Indonesia (PPI)',
        'singkatan': 'PPI',
        'kategori': 'Kepemudaan',
        'tahun_berdiri': 1989,
        'alamat_sekretariat': 'Jl. Raya Ciwidey Km 2, Ciwidey',
        'kecamatan': 'Ciwidey',
        'kelurahan_desa': 'Ciwidey',
        'email': 'ppi.kabbandung@gmail.com',
        'telepon': '08567890123',
        'website': 'www.ppikabbandung.or.id',
        'status_aktif': 'Tidak',

        // Legalitas
        'nomor_sk': 'SK/PENDING/PPI/2026',
        'tanggal_sk': '01 Januari 2026',
        'penerbit_sk': 'Pengurus Provinsi PPI Jabar',
        'nomor_akta': 'ACT-5544-2026',
        'npwp': '05.678.901.2-404.000',
        'rekening_organisasi': '4567890123',
        'nama_bank': 'BJB',
        'masa_berlaku_pengurus': '2026 - 2030',
        'dokumen_sk': 'sk_ppi_draft.pdf',
        'dokumen_ad_art': 'ad_art_ppi_draft.pdf',

        // Kepengurusan
        'nama_ketua': 'Rian Hidayat',
        'nama_sekretaris': 'Sari Mutia',
        'nama_bendahara': 'Toni Kusuma',
        'no_hp_ketua': '0852-2222-3333',
        'pendidikan_ketua': 'S1 Hukum',
        'pekerjaan_ketua': 'Karyawan Swasta',
        'jumlah_pengurus': 28,

        // Keanggotaan
        'anggota_laki': 450,
        'anggota_perempuan': 500,
        'usia_16_20': 600,
        'usia_21_25': 250,
        'usia_26_30': 100,
        'anggota_aktif': 750,

        // Anggota list
        'anggota_list': [
          {
            'nama': 'Rian Hidayat',
            'alamat': 'Jl. Raya Ciwidey Km 2, Ciwidey',
            'gender': 'L',
            'usia': 25,
            'jabatan': 'Ketua',
          },
          {
            'nama': 'Sari Mutia',
            'alamat': 'Kp. Ciwidey RT 01/01, Ciwidey',
            'gender': 'P',
            'usia': 24,
            'jabatan': 'Sekretaris',
          },
          {
            'nama': 'Toni Kusuma',
            'alamat': 'Kp. Panundaan RT 02/03, Ciwidey',
            'gender': 'L',
            'usia': 23,
            'jabatan': 'Bendahara',
          },
          {
            'nama': 'Bambang Pamungkas',
            'alamat': 'Kp. Pasirjambu RT 03/04, Pasirjambu',
            'gender': 'L',
            'usia': 21,
            'jabatan': 'Liaison Officer Paskibraka',
          },
          {
            'nama': 'Novianti Lestari',
            'alamat': 'Kp. Rancabali RT 01/02, Rancabali',
            'gender': 'P',
            'usia': 20,
            'jabatan': 'Anggota Purna 2024',
          },
          {
            'nama': 'Indra Lesmana',
            'alamat': 'Jl. Raya Soreang-Ciwidey No. 56, Ciwidey',
            'gender': 'L',
            'usia': 22,
            'jabatan': 'Anggota Purna 2025',
          },
        ],

        // Kegiatan
        'kegiatan': [
          {
            'nama_kegiatan': 'Prapelatihan Seleksi Paskibraka Kabupaten',
            'tanggal_kegiatan': '15 Mei 2026',
            'lokasi': 'SOR Jalak Harupat, Kutawaringin',
            'jumlah_peserta': 500,
            'sumber_dana': 'Dispora',
            'anggaran': 80000000,
            'dokumentasi': 'paskibra_prep.jpg',
            'laporan': 'lpj_paskibra.pdf',
          },
        ],

        // Pembinaan
        'pernah_pelatihan': 'Ya',
        'jenis_pelatihan': 'Pendidikan Karakter & Kedisiplinan Pemuda',
        'tahun_pelatihan': 2025,
        'bantuan_diterima': 'Ya',
        'nilai_bantuan': 40000000,
        'status_verifikasi': 'Belum Verifikasi',
        'catatan_verifikator':
            'Dokumen SK perpanjangan sedang ditinjau ulang oleh Dispora.',

        // Health component scores
        'health_legalitas': 50,
        'health_pengurus': 80,
        'health_kegiatan': 70,
        'health_laporan': 50,
        'health_anggota': 60,
      },
      {
        'id_okp': 6,
        'nama_okp': 'Himpunan Mahasiswa Islam (HMI) Cabang',
        'singkatan': 'HMI',
        'kategori': 'Mahasiswa',
        'tahun_berdiri': 1947,
        'alamat_sekretariat': 'Gedung Ormas Lt. 2, Soreang',
        'kecamatan': 'Soreang',
        'kelurahan_desa': 'Pamekaran',
        'email': 'hmi.kabbandung@hmi.or.id',
        'telepon': '08678901234',
        'website': 'www.hmikabbandung.org',
        'status_aktif': 'Tidak',

        // Legalitas
        'nomor_sk': 'SK/PB-HMI/998/2026',
        'tanggal_sk': '15 Februari 2026',
        'penerbit_sk': 'Pengurus Besar HMI Jakarta',
        'nomor_akta': 'ACT-3322-1947',
        'npwp': '06.789.012.3-404.000',
        'rekening_organisasi': '6789012345',
        'nama_bank': 'BNI',
        'masa_berlaku_pengurus': '2026 - 2027',
        'dokumen_sk': 'sk_hmi_pb.pdf',
        'dokumen_ad_art': 'ad_art_hmi.pdf',

        // Kepengurusan
        'nama_ketua': 'Wildan Ginanjar',
        'nama_sekretaris': 'Yusuf Sulaeman',
        'nama_bendahara': 'Fitri Anggraeni',
        'no_hp_ketua': '0896-1234-5678',
        'pendidikan_ketua': 'S1 Sedang Studi',
        'pekerjaan_ketua': 'Mahasiswa',
        'jumlah_pengurus': 24,

        // Keanggotaan
        'anggota_laki': 350,
        'anggota_perempuan': 250,
        'usia_16_20': 300,
        'usia_21_25': 250,
        'usia_26_30': 50,
        'anggota_aktif': 450,

        // Anggota list
        'anggota_list': [
          {
            'nama': 'Wildan Ginanjar',
            'alamat': 'Gedung Ormas Lt. 2, Soreang',
            'gender': 'L',
            'usia': 24,
            'jabatan': 'Ketua Umum',
          },
          {
            'nama': 'Yusuf Sulaeman',
            'alamat': 'Kp. Pamekaran RT 01/02, Soreang',
            'gender': 'L',
            'usia': 23,
            'jabatan': 'Sekretaris Umum',
          },
          {
            'nama': 'Fitri Anggraeni',
            'alamat': 'Jl. Gandasari No. 34, Soreang',
            'gender': 'P',
            'usia': 22,
            'jabatan': 'Bendahara Umum',
          },
          {
            'nama': 'Ahmad Fauzi',
            'alamat': 'Kp. Sadu RT 02/03, Soreang',
            'gender': 'L',
            'usia': 21,
            'jabatan': 'Kabid PTKP',
          },
          {
            'nama': 'Siti Aminah',
            'alamat': 'Jl. Soreang-Banjaran No. 78, Soreang',
            'gender': 'P',
            'usia': 20,
            'jabatan': 'Kader HMI Wati (Kohati)',
          },
          {
            'nama': 'Rendi Setiawan',
            'alamat': 'Kp. Cikoneng RT 03/04, Kutawaringin',
            'gender': 'L',
            'usia': 19,
            'jabatan': 'Anggota Komisariat',
          },
        ],

        // Kegiatan
        'kegiatan': [
          {
            'nama_kegiatan': 'Latihan Kader 1 (Basic Training)',
            'tanggal_kegiatan': '01 Juni 2026',
            'lokasi': 'Aula KNPI Soreang',
            'jumlah_peserta': 50,
            'sumber_dana': 'Mandiri',
            'anggaran': 5000000,
            'dokumentasi': 'lk1_hmi.png',
            'laporan': 'lpj_lk1.pdf',
          },
        ],

        // Pembinaan
        'pernah_pelatihan': 'Tidak',
        'jenis_pelatihan': '-',
        'tahun_pelatihan': 0,
        'bantuan_diterima': 'Tidak',
        'nilai_bantuan': 0,
        'status_verifikasi': 'Belum Verifikasi',
        'catatan_verifikator':
            'Dokumen akta notaris kepengurusan terbaru belum lengkap diunggah.',

        // Health component scores
        'health_legalitas': 40,
        'health_pengurus': 70,
        'health_kegiatan': 50,
        'health_laporan': 40,
        'health_anggota': 50,
      },
    ];
  }
}
