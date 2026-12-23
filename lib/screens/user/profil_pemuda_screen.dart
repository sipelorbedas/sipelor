import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../constants/app_colors.dart';

class ProfilPemudaScreen extends StatefulWidget {
  const ProfilPemudaScreen({super.key});

  @override
  State<ProfilPemudaScreen> createState() => _ProfilPemudaScreenState();
}

class _ProfilPemudaScreenState extends State<ProfilPemudaScreen> {
  String _activeTab = 'dashboard';
  String _searchQuery = '';
  String _filterKecamatan = 'Semua';
  String _filterStatus = 'Semua';
  String _filterPotensi = 'Semua';

  // Matching variables
  String _matchProgram = 'Pelatihan Digital Marketing';
  String _matchKecamatan = 'Semua';

  // State-based mock database for Pemuda
  late List<Map<String, dynamic>> _pemudaList;

  @override
  void initState() {
    super.initState();
    _pemudaList = _getInitialPemudaData();
  }

  List<Map<String, dynamic>> _getInitialPemudaData() {
    return [
      {
        'nik': '3204111208970001',
        'nama': 'Aditya Pratama',
        'gender': 'L',
        'ttl': 'Bandung, 12 Agustus 1997',
        'alamat': 'Jl. Soreang Indah No. 45, Soreang',
        'kecamatan': 'Soreang',
        'kelurahan_desa': 'Pamekaran',
        'hp': '081234567890',
        'email': 'aditya.pratama@gmail.com',

        // Status Kepemudaan
        'usia': 28,
        'status': 'Bekerja',
        'pendidikan_terakhir': 'S1 Teknik Informatika',
        'nama_sekolah_kampus': 'Institut Teknologi Bandung',
        'pekerjaan': 'Software Engineer',
        'bidang_pekerjaan': 'Teknologi Informasi',

        // Potensi & Kompetensi
        'keahlian_utama': 'Software Development & IT Security',
        'sertifikasi': 'Oracle Java Certified, Cisco CCNA',
        'kemampuan_digital': 'Mahir',
        'bahasa_asing': 'Inggris (Aktif)',
        'prestasi': 'Juara 1 Hackathon Tingkat Nasional 2024',
        'minat_bakat': 'Teknologi, Desain Grafis, Musik',
        'potensi_utama': 'Teknologi',

        // Kewirausahaan
        'memiliki_usaha': 'Tidak',
        'nama_usaha': '-',
        'jenis_usaha': '-',
        'lama_usaha': 0,
        'omzet_bulanan': 0,
        'jumlah_karyawan': 0,
        'kebutuhan_pendampingan': '-',

        // Organisasi & Kepemimpinan
        'anggota_organisasi': 'Ya',
        'nama_organisasi': 'DPD KNPI Kab. Bandung',
        'jabatan': 'Ketua Bidang IT & Informasi',
        'pengalaman_kepanitiaan': 'Koordinator IT Jambore Pemuda 2026',
        'pelatihan_kepemimpinan': 'Pernah',

        // Olahraga
        'cabang_olahraga': 'Futsal',
        'atlet_aktif': 'Tidak',
        'tingkat_prestasi': 'Kecamatan',
        'komunitas_olahraga': 'Soreang Futsal Club',

        // Partisipasi Sosial
        'relawan': 'Ya',
        'aktivitas_social': 'Mengajar Pemrograman Dasar untuk Anak Yatim',
        'jam_pengabdian': 120,
        'komunitas': 'Bandung Mengajar',

        // Kebutuhan Pengembangan
        'kebutuhan_pelatihan': 'Pelatihan Cloud Architecture & DevOps',
        'kebutuhan_modal': 'Tidak',
        'minat_program_dispora': 'Inkubasi Teknologi & Kepemimpinan',
        'kendala_utama': 'Keterbatasan akses sertifikasi internasional',

        // IPD Score Sub-components
        'ipd_pendidikan': 95,
        'ipd_pekerjaan': 95,
        'ipd_kewirausahaan': 0,
        'ipd_kepemimpinan': 90,
        'ipd_prestasi': 95,
        'ipd_sosial': 90,
      },
      {
        'nik': '3204121503990002',
        'nama': 'Siti Rahmawati',
        'gender': 'P',
        'ttl': 'Bandung, 15 Maret 1999',
        'alamat': 'Kp. Solokan Jeruk RT 03/02, Majalaya',
        'kecamatan': 'Majalaya',
        'kelurahan_desa': 'Majalaya Kulon',
        'hp': '082345678901',
        'email': 'siti.rahma@gmail.com',

        // Status Kepemudaan
        'usia': 27,
        'status': 'Wirausaha',
        'pendidikan_terakhir': 'D3 Tata Boga',
        'nama_sekolah_kampus': 'Politeknik Negeri Bandung',
        'pekerjaan': 'Pemilik Catering & Restoran',
        'bidang_pekerjaan': 'Kuliner / Food & Beverage',

        // Potensi & Kompetensi
        'keahlian_utama': 'Kuliner, Pastry, & Manajemen Bisnis',
        'sertifikasi': 'Sertifikasi Halal MUI, Food Safety Certified',
        'kemampuan_digital': 'Menengah',
        'bahasa_asing': 'Inggris (Pasif)',
        'prestasi': 'Juara Harapan 1 Kompetisi Wirausaha Muda Jabar 2025',
        'minat_bakat': 'Memasak, Fotografi Makanan, Dekoirasi',
        'potensi_utama': 'Kreatif',

        // Kewirausahaan
        'memiliki_usaha': 'Ya',
        'nama_usaha': 'Dapur Rahma Bedas',
        'jenis_usaha': 'Kuliner / Catering',
        'lama_usaha': 3,
        'omzet_bulanan': 15000000,
        'jumlah_karyawan': 4,
        'kebutuhan_pendampingan': 'Pemasaran Digital & Bantuan Modal Usaha',

        // Organisasi & Kepemimpinan
        'anggota_organisasi': 'Ya',
        'nama_organisasi': 'Karang Taruna Kecamatan Majalaya',
        'jabatan': 'Bendahara Harian',
        'pengalaman_kepanitiaan': 'Ketua Panitia Bazar UMKM Pemuda Majalaya',
        'pelatihan_kepemimpinan': 'Pernah',

        // Olahraga
        'cabang_olahraga': '-',
        'atlet_aktif': 'Tidak',
        'tingkat_prestasi': '-',
        'komunitas_olahraga': '-',

        // Partisipasi Sosial
        'relawan': 'Ya',
        'aktivitas_social': 'Penyedia Makanan Gratis saat Bencana Banjir',
        'jam_pengabdian': 150,
        'komunitas': 'Majalaya Peduli',

        // Kebutuhan Pengembangan
        'kebutuhan_pelatihan':
            'Pelatihan Digital Marketing & Manajemen Keuangan',
        'kebutuhan_modal': 'Ya',
        'minat_program_dispora': 'Wirausaha Pemuda & Akses Permodalan',
        'kendala_utama': 'Akses modal pengembangan dan peralatan modern',

        // IPD Score Sub-components
        'ipd_pendidikan': 80,
        'ipd_pekerjaan': 90,
        'ipd_kewirausahaan': 95,
        'ipd_kepemimpinan': 85,
        'ipd_prestasi': 80,
        'ipd_sosial': 95,
      },
      {
        'nik': '3204132204980003',
        'nama': 'Rian Hidayat',
        'gender': 'L',
        'ttl': 'Bandung, 22 April 1998',
        'alamat': 'Kp. Pasirjambu RT 01/04, Ciwidey',
        'kecamatan': 'Ciwidey',
        'kelurahan_desa': 'Ciwidey',
        'hp': '083456789012',
        'email': 'rian.ciwidey@gmail.com',

        // Status Kepemudaan
        'usia': 28,
        'status': 'Wirausaha',
        'pendidikan_terakhir': 'SMA / Sederajat',
        'nama_sekolah_kampus': 'SMKN 1 Ciwidey',
        'pekerjaan': 'Petani Strawberry Modern & Distributor',
        'bidang_pekerjaan': 'Pertanian / Agribisnis',

        // Potensi & Kompetensi
        'keahlian_utama': 'Pertanian Hidroponik & Manajemen Supply Chain',
        'sertifikasi': 'Sertifikasi Kompetensi Tani Muda Kementan',
        'kemampuan_digital': 'Menengah',
        'bahasa_asing': 'Inggris (Pasif)',
        'prestasi': 'Petani Muda Berprestasi Tingkat Kabupaten 2025',
        'minat_bakat': 'Budidaya Tanaman, Otomotif, Adventure',
        'potensi_utama': 'Pertanian',

        // Kewirausahaan
        'memiliki_usaha': 'Ya',
        'nama_usaha': 'Ciwidey Strawberry Hydro',
        'jenis_usaha': 'Pertanian Strawberry',
        'lama_usaha': 4,
        'omzet_bulanan': 22000000,
        'jumlah_karyawan': 6,
        'kebutuhan_pendampingan': 'Legalitas Usaha (NIB & PIRT) & Modal Usaha',

        // Organisasi & Kepemimpinan
        'anggota_organisasi': 'Ya',
        'nama_organisasi': 'Pramuka Kwartir Ciwidey',
        'jabatan': 'Anggota DKR',
        'pengalaman_kepanitiaan': 'Panitia Kemah Bakti Pemuda Ciwidey',
        'pelatihan_kepemimpinan': 'Pernah',

        // Olahraga
        'cabang_olahraga': 'Sepeda Gunung (MTB)',
        'atlet_aktif': 'Ya',
        'tingkat_prestasi': 'Provinsi',
        'komunitas_olahraga': 'Ciwidey Downhill Community',

        // Partisipasi Sosial
        'relawan': 'Ya',
        'aktivitas_social': 'Reboisasi Lahan Gundul Gunung Tilu',
        'jam_pengabdian': 90,
        'komunitas': 'Pemuda Pecinta Hutan',

        // Kebutuhan Pengembangan
        'kebutuhan_pelatihan': 'Pelatihan Ekspor Hasil Pertanian & E-Commerce',
        'kebutuhan_modal': 'Ya',
        'minat_program_dispora': 'Wirausaha Pemuda & Pembinaan Olahraga',
        'kendala_utama': 'Sistem distribusi dan fluktuasi harga pasar',

        // IPD Score Sub-components
        'ipd_pendidikan': 70,
        'ipd_pekerjaan': 88,
        'ipd_kewirausahaan': 92,
        'ipd_kepemimpinan': 75,
        'ipd_prestasi': 85,
        'ipd_sosial': 85,
      },
      {
        'nik': '3204141011020004',
        'nama': 'Dina Mariana',
        'gender': 'P',
        'ttl': 'Bandung, 10 November 2002',
        'alamat': 'Perum Griya Prima Asri Blok D No. 2, Baleendah',
        'kecamatan': 'Baleendah',
        'kelurahan_desa': 'Baleendah',
        'hp': '084567890123',
        'email': 'dina.mariana@gmail.com',

        // Status Kepemudaan
        'usia': 23,
        'status': 'Pelajar/Mahasiswa',
        'pendidikan_terakhir': 'SMA (Sedang S1 Sastra)',
        'nama_sekolah_kampus': 'Universitas Padjadjaran',
        'pekerjaan': 'Mahasiswa',
        'bidang_pekerjaan': 'Pendidikan / Bahasa',

        // Potensi & Kompetensi
        'keahlian_utama': 'Copywriting, Public Speaking, Public Relations',
        'sertifikasi': 'Sertifikat TOEFL 580, Public Speaking Master',
        'kemampuan_digital': 'Menengah',
        'bahasa_asing': 'Inggris (Aktif), Jepang (Dasar)',
        'prestasi': 'Juara 1 Lomba Pidato Bahasa Inggris Provinsi 2024',
        'minat_bakat': 'Menulis, Teater, Debat',
        'potensi_utama': 'Kreatif',

        // Kewirausahaan
        'memiliki_usaha': 'Tidak',
        'nama_usaha': '-',
        'jenis_usaha': '-',
        'lama_usaha': 0,
        'omzet_bulanan': 0,
        'jumlah_karyawan': 0,
        'kebutuhan_pendampingan': '-',

        // Organisasi & Kepemimpinan
        'anggota_organisasi': 'Ya',
        'nama_organisasi': 'PC PMII Kabupaten Bandung',
        'jabatan': 'Anggota Bidang Keperempuanan',
        'pengalaman_kepanitiaan': 'Sekretaris Panitia MAPABA 2026',
        'pelatihan_kepemimpinan': 'Belum',

        // Olahraga
        'cabang_olahraga': 'Bulu Tangkis',
        'atlet_aktif': 'Tidak',
        'tingkat_prestasi': '-',
        'komunitas_olahraga': '-',

        // Partisipasi Sosial
        'relawan': 'Ya',
        'aktivitas_social': 'Relawan Rumah Baca & Mengajar Anak Jalanan',
        'jam_pengabdian': 180,
        'komunitas': 'Baleendah Pintar',

        // Kebutuhan Pengembangan
        'kebutuhan_pelatihan':
            'Pelatihan Kepemimpinan Perempuan & Digital Marketing',
        'kebutuhan_modal': 'Tidak',
        'minat_program_dispora': 'Pelatihan Kepemimpinan & Partisipasi Sosial',
        'kendala_utama': 'Akses informasi program kepemudaan',

        // IPD Score Sub-components
        'ipd_pendidikan': 85,
        'ipd_pekerjaan': 50,
        'ipd_kewirausahaan': 0,
        'ipd_kepemimpinan': 75,
        'ipd_prestasi': 80,
        'ipd_sosial': 100,
      },
      {
        'nik': '3204150508000005',
        'nama': 'Fajar Nugraha',
        'gender': 'L',
        'ttl': 'Bandung, 05 Agustus 2000',
        'alamat': 'Jl. Raya Soreang-Banjaran No. 102, Soreang',
        'kecamatan': 'Soreang',
        'kelurahan_desa': 'Sadu',
        'hp': '085678901234',
        'email': 'fajar.nugraha@gmail.com',

        // Status Kepemudaan
        'usia': 25,
        'status': 'Bekerja',
        'pendidikan_terakhir': 'S1 Pendidikan Olahraga',
        'nama_sekolah_kampus': 'Universitas Pendidikan Indonesia',
        'pekerjaan': 'Guru Olahraga & Pelatih Bulutangkis',
        'bidang_pekerjaan': 'Olahraga / Pendidikan',

        // Potensi & Kompetensi
        'keahlian_utama': 'Coaching Bulutangkis, Sport Science',
        'sertifikasi': 'Lisensi B Pelatih PBSI, Wasit Kabupaten',
        'kemampuan_digital': 'Dasar',
        'bahasa_asing': 'Inggris (Pasif)',
        'prestasi':
            'Medali Emas PORPROV Jabar Cabang Bulutangkis Ganda Putra 2024',
        'minat_bakat': 'Olahraga Bulutangkis, Renang, Kepelatihan',
        'potensi_utama': 'Olahraga',

        // Kewirausahaan
        'memiliki_usaha': 'Ya',
        'nama_usaha': 'Bedas Badminton Academy',
        'jenis_usaha': 'Jasa Pelatihan Olahraga',
        'lama_usaha': 1,
        'omzet_bulanan': 6000000,
        'jumlah_karyawan': 2,
        'kebutuhan_pendampingan': 'Pemasaran Digital & Manajemen Organisasi',

        // Organisasi & Kepemimpinan
        'anggota_organisasi': 'Ya',
        'nama_organisasi': 'PBSI Kabupaten Bandung',
        'jabatan': 'Anggota Pengurus Bidang Pembinaan Prestasi',
        'pengalaman_kepanitiaan':
            'Ketua Panitia Kejuaraan Bulutangkis Pemuda Cup 2025',
        'pelatihan_kepemimpinan': 'Belum',

        // Olahraga
        'cabang_olahraga': 'Bulu Tangkis',
        'atlet_aktif': 'Ya',
        'tingkat_prestasi': 'Nasional',
        'komunitas_olahraga': 'PB Soreang Perkasa',

        // Partisipasi Sosial
        'relawan': 'Ya',
        'aktivitas_social':
            'Pembinaan Atlet Cilik Berbakat dari Keluarga Kurang Mampu',
        'jam_pengabdian': 110,
        'komunitas': 'Bedas Sport Foundation',

        // Kebutuhan Pengembangan
        'kebutuhan_pelatihan':
            'Pelatihan Kepemimpinan Pemuda & Manajemen Kewirausahaan',
        'kebutuhan_modal': 'Ya',
        'minat_program_dispora':
            'Pembinaan Atlet & Wirausaha Olahraga (Sportpreneur)',
        'kendala_utama': 'Sarana prasarana latihan yang kurang memadai di desa',

        // IPD Score Sub-components
        'ipd_pendidikan': 90,
        'ipd_pekerjaan': 85,
        'ipd_kewirausahaan': 80,
        'ipd_kepemimpinan': 75,
        'ipd_prestasi': 100,
        'ipd_sosial': 85,
      },
      {
        'nik': '3204164106010006',
        'nama': 'Amel Amalia',
        'gender': 'P',
        'ttl': 'Bandung, 01 Juni 2001',
        'alamat': 'Perum Rancaekek Kencana No. 78, Rancaekek',
        'kecamatan': 'Rancaekek',
        'kelurahan_desa': 'Rancaekek Kencana',
        'hp': '089612345678',
        'email': 'amel.amalia@gmail.com',

        // Status Kepemudaan
        'usia': 25,
        'status': 'Pencari Kerja',
        'pendidikan_terakhir': 'S1 Manajemen Bisnis',
        'nama_sekolah_kampus': 'Universitas Widyatama',
        'pekerjaan': '-',
        'bidang_pekerjaan': '-',

        // Potensi & Kompetensi
        'keahlian_utama': 'Manajemen Keuangan, Analisis Bisnis',
        'sertifikasi': 'Sertifikat Kompetensi Staff Keuangan Dasar',
        'kemampuan_digital': 'Menengah',
        'bahasa_asing': 'Inggris (Aktif)',
        'prestasi': 'Lulusan Terbaik Fakultas Bisnis 2024',
        'minat_bakat': 'Bisnis, Literasi Keuangan, Fotografi',
        'potensi_utama': 'Teknologi',

        // Kewirausahaan
        'memiliki_usaha': 'Tidak',
        'nama_usaha': '-',
        'jenis_usaha': '-',
        'lama_usaha': 0,
        'omzet_bulanan': 0,
        'jumlah_karyawan': 0,
        'kebutuhan_pendampingan': '-',

        // Organisasi & Kepemimpinan
        'anggota_organisasi': 'Ya',
        'nama_organisasi': 'HMI Cabang Kabupaten Bandung',
        'jabatan': 'Bendahara Umum',
        'pengalaman_kepanitiaan':
            'Panitia Seminar Nasional Kewirausahaan Pemuda',
        'pelatihan_kepemimpinan': 'Belum',

        // Olahraga
        'cabang_olahraga': '-',
        'atlet_aktif': 'Tidak',
        'tingkat_prestasi': '-',
        'komunitas_olahraga': '-',

        // Partisipasi Sosial
        'relawan': 'Ya',
        'aktivitas_social':
            'Penyuluhan Literasi Keuangan untuk Ibu Rumah Tangga',
        'jam_pengabdian': 60,
        'komunitas': 'Komunitas Literasi Bandung',

        // Kebutuhan Pengembangan
        'kebutuhan_pelatihan':
            'Pelatihan Digital Marketing & Sertifikasi Microsoft Office Specialist',
        'kebutuhan_modal': 'Tidak',
        'minat_program_dispora': 'Wirausaha Pemuda & Pelatihan Kerja',
        'kendala_utama': 'Kurangnya relasi jaringan kerja industri regional',

        // IPD Score Sub-components
        'ipd_pendidikan': 90,
        'ipd_pekerjaan': 20,
        'ipd_kewirausahaan': 0,
        'ipd_kepemimpinan': 75,
        'ipd_prestasi': 75,
        'ipd_sosial': 70,
      },
      {
        'nik': '3204170311980007',
        'nama': 'Budi Santoso',
        'gender': 'L',
        'ttl': 'Bandung, 03 November 1998',
        'alamat': 'Kp. Majalaya RT 02/05, Majalaya',
        'kecamatan': 'Majalaya',
        'kelurahan_desa': 'Majalaya Wetan',
        'hp': '081223344556',
        'email': 'budi.santoso@yahoo.com',

        // Status Kepemudaan
        'usia': 27,
        'status': 'Wirausaha',
        'pendidikan_terakhir': 'SMA (Sedang Kuliah Kelas Karyawan)',
        'nama_sekolah_kampus': 'STIE Bandung',
        'pekerjaan': 'Pengrajin & Penjual Tenun Majalaya',
        'bidang_pekerjaan': 'Industri Kreatif / Tekstil',

        // Potensi & Kompetensi
        'keahlian_utama': 'Desain Tenun Tradisional, Pemasaran Offline',
        'sertifikasi': 'Sertifikat Kompetensi Kriya Tekstil Disperindag',
        'kemampuan_digital': 'Dasar',
        'bahasa_asing': '-',
        'prestasi': 'Peserta Pameran Kriya Budaya Jabar 2024',
        'minat_bakat': 'Kesenian Tradisional, Tenun, Bisnis',
        'potensi_utama': 'Kreatif',

        // Kewirausahaan
        'memiliki_usaha': 'Ya',
        'nama_usaha': 'Tenun Bedas Lestari',
        'jenis_usaha': 'Tekstil & Kriya Tenun',
        'lama_usaha': 5,
        'omzet_bulanan': 18000000,
        'jumlah_karyawan': 3,
        'kebutuhan_pendampingan':
            'Pemasaran E-Commerce (Shopee/TikTok Shop) & Legalitas NIB',

        // Organisasi & Kepemimpinan
        'anggota_organisasi': 'Ya',
        'nama_organisasi': 'Karang Taruna Majalaya',
        'jabatan': 'Anggota Unit Usaha Ekonomi Produktif',
        'pengalaman_kepanitiaan': 'Anggota Panitia Pameran Budaya Lokal',
        'pelatihan_kepemimpinan': 'Belum',

        // Olahraga
        'cabang_olahraga': 'Pencak Silat',
        'atlet_aktif': 'Tidak',
        'tingkat_prestasi': 'Kabupaten',
        'komunitas_olahraga': 'Paguyuban Silat Majalaya',

        // Partisipasi Sosial
        'relawan': 'Ya',
        'aktivitas_social': 'Melatih Silat Tradisional Gratis untuk Anak-anak',
        'jam_pengabdian': 85,
        'komunitas': 'Silat Bedas',

        // Kebutuhan Pengembangan
        'kebutuhan_pelatihan':
            'Pelatihan Digital Marketing & E-Commerce Bisnis',
        'kebutuhan_modal': 'Ya',
        'minat_program_dispora': 'Wirausaha Pemuda & Pelestarian Budaya Pemuda',
        'kendala_utama': 'Akses pemasaran online dan peralihan teknologi',

        // IPD Score Sub-components
        'ipd_pendidikan': 70,
        'ipd_pekerjaan': 85,
        'ipd_kewirausahaan': 90,
        'ipd_kepemimpinan': 65,
        'ipd_prestasi': 75,
        'ipd_sosial': 80,
      },
      {
        'nik': '3204184809010008',
        'nama': 'Dewi Sartika',
        'gender': 'P',
        'ttl': 'Bandung, 08 September 2001',
        'alamat': 'Jl. Raya Ciwidey Km 1.5, Ciwidey',
        'kecamatan': 'Ciwidey',
        'kelurahan_desa': 'Ciwidey',
        'hp': '089567890123',
        'email': 'dewi.sartika@gmail.com',

        // Status Kepemudaan
        'usia': 24,
        'status': 'Bekerja',
        'pendidikan_terakhir': 'S1 Desain Komunikasi Visual',
        'nama_sekolah_kampus': 'Universitas Telkom',
        'pekerjaan': 'UI/UX Designer & Ilustrator',
        'bidang_pekerjaan': 'Industri Kreatif / Digital Design',

        // Potensi & Kompetensi
        'keahlian_utama':
            'User Interface Design, Vector Illustration, Branding',
        'sertifikasi': 'Google UX Design Professional Certificate',
        'kemampuan_digital': 'Mahir',
        'bahasa_asing': 'Inggris (Aktif)',
        'prestasi': 'Juara 3 Desain Poster Pariwisata Jawa Barat 2024',
        'minat_bakat': 'Menggambar Digital, Fotografi, traveling',
        'potensi_utama': 'Kreatif',

        // Kewirausahaan
        'memiliki_usaha': 'Tidak',
        'nama_usaha': '-',
        'jenis_usaha': '-',
        'lama_usaha': 0,
        'omzet_bulanan': 0,
        'jumlah_karyawan': 0,
        'kebutuhan_pendampingan': '-',

        // Organisasi & Kepemimpinan
        'anggota_organisasi': 'Tidak',
        'nama_organisasi': '-',
        'jabatan': '-',
        'pengalaman_kepanitiaan': '-',
        'pelatihan_kepemimpinan': 'Belum',

        // Olahraga
        'cabang_olahraga': 'Renang',
        'atlet_aktif': 'Tidak',
        'tingkat_prestasi': '-',
        'komunitas_olahraga': '-',

        // Partisipasi Sosial
        'relawan': 'Ya',
        'aktivitas_social':
            'Relawan Pembuat Konten Media Sosial Yayasan Kemanusiaan',
        'jam_pengabdian': 75,
        'komunitas': 'Bandung UX Volunteer',

        // Kebutuhan Pengembangan
        'kebutuhan_pelatihan':
            'Pelatihan Kepemimpinan Pemuda & Manajemen Agensi',
        'kebutuhan_modal': 'Tidak',
        'minat_program_dispora':
            'Pelatihan Kepemimpinan & Inkubasi StartUp Kreatif',
        'kendala_utama':
            'Sulit mendapatkan izin usaha legalitas agensi perorangan',

        // IPD Score Sub-components
        'ipd_pendidikan': 95,
        'ipd_pekerjaan': 92,
        'ipd_kewirausahaan': 0,
        'ipd_kepemimpinan': 40,
        'ipd_prestasi': 80,
        'ipd_sosial': 75,
      },
    ];
  }

  // Formula IPD: Pendidikan (25%), Pekerjaan (20%), Kewirausahaan (20%), Organisasi (15%), Prestasi (10%), Sosial (10%)
  int _calculateIpdScore(Map<String, dynamic> p) {
    double edu = (p['ipd_pendidikan'] as int) * 0.25;
    double job = (p['ipd_pekerjaan'] as int) * 0.20;
    double ent = (p['ipd_kewirausahaan'] as int) * 0.20;
    double lead = (p['ipd_kepemimpinan'] as int) * 0.15;
    double pres = (p['ipd_prestasi'] as int) * 0.10;
    double soc = (p['ipd_sosial'] as int) * 0.10;
    return (edu + job + ent + lead + pres + soc).round();
  }

  String _getIpdLabel(int score) {
    if (score >= 85) return 'Unggul / Calon Pemimpin';
    if (score >= 70) return 'Potensial';
    if (score >= 50) return 'Berkembang';
    return 'Butuh Pendampingan';
  }

  Color _getIpdColor(int score) {
    if (score >= 85) return Colors.indigo.shade600;
    if (score >= 70) return Colors.teal.shade600;
    if (score >= 50) return Colors.amber.shade700;
    return Colors.red.shade600;
  }

  // Mask NIK: Last 6 digits masked to xxxxxx
  String _maskNik(String nik) {
    if (nik.length < 6) return nik;
    return '${nik.substring(0, nik.length - 6)}xxxxxx';
  }

  String _formatNominal(dynamic val) {
    if (val == null) return '0';
    final n = int.tryParse(val.toString()) ?? 0;
    final str = n.toString();
    final sb = StringBuffer();
    int c = 0;
    for (int i = str.length - 1; i >= 0; i--) {
      sb.write(str[i]);
      c++;
      if (c == 3 && i > 0) {
        sb.write('.');
        c = 0;
      }
    }
    return sb.toString().split('').reversed.join('');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.screenBg,
      appBar: AppBar(
        title: Text(
          'DATABASE PROFIL PEMUDA',
          style: GoogleFonts.mulish(
            fontWeight: FontWeight.w800,
            fontSize: 16,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        backgroundColor: AppColors.primaryDark,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Column(
        children: [
          // Subheader Info
          Container(
            width: double.infinity,
            padding: const EdgeInsets.only(bottom: 12),
            decoration: const BoxDecoration(
              color: AppColors.primaryDark,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
            ),
            child: Column(
              children: [
                Text(
                  'Sistem Pemetaan Potensi Pemuda Dispora',
                  style: GoogleFonts.mulish(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),

          // Sub-Tab selector
          _buildTabSelector(),

          // Active tab body
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: _buildActiveTabContent(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabSelector() {
    final tabs = [
      {'id': 'dashboard', 'label': 'Dashboard', 'icon': Icons.analytics},
      {'id': 'explorer', 'label': 'Data Explorer', 'icon': Icons.people},
      {
        'id': 'entrepreneurs',
        'label': 'Kewirausahaan',
        'icon': Icons.storefront,
      },
      {'id': 'matching', 'label': 'Program Matching', 'icon': Icons.tune},
    ];

    return Container(
      height: 48,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: tabs.length,
        itemBuilder: (context, index) {
          final tab = tabs[index];
          final isSelected = _activeTab == tab['id'];

          return GestureDetector(
            onTap: () {
              setState(() {
                _activeTab = tab['id'] as String;
              });
            },
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.primaryDark : Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
                border: Border.all(
                  color: isSelected
                      ? AppColors.primaryDark
                      : Colors.grey.shade200,
                  width: 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    tab['icon'] as IconData,
                    size: 16,
                    color: isSelected ? Colors.white : Colors.grey.shade600,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    tab['label'] as String,
                    style: GoogleFonts.mulish(
                      fontSize: 11,
                      fontWeight: isSelected
                          ? FontWeight.w800
                          : FontWeight.w700,
                      color: isSelected ? Colors.white : Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildActiveTabContent() {
    switch (_activeTab) {
      case 'dashboard':
        return _buildDashboardTab();
      case 'explorer':
        return _buildExplorerTab();
      case 'entrepreneurs':
        return _buildEntrepreneursTab();
      case 'matching':
        return _buildMatchingTab();
      default:
        return const SizedBox();
    }
  }

  // ==========================================
  // 1. DASHBOARD TAB
  // ==========================================
  Widget _buildDashboardTab() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Stat Cards Grid
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: [
              _buildStatCard(
                'Total Pemuda',
                '45.230',
                'Umur 16 - 30 Thn',
                Icons.people,
                Colors.indigo,
              ),
              _buildStatCard(
                'Laki-laki',
                '23.100',
                '51.1% Rasio',
                Icons.person,
                Colors.blue,
              ),
              _buildStatCard(
                'Perempuan',
                '22.130',
                '48.9% Rasio',
                Icons.person,
                Colors.pink,
              ),
              _buildStatCard(
                'Usaha Aktif',
                '1.200',
                'Wirausaha Muda',
                Icons.storefront,
                Colors.orange,
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Pekerjaan status segment bar
          _buildSectionTitle('Grafik Status Kepemudaan (Regulasi Dispora)'),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade100),
            ),
            child: Column(
              children: [
                // Horizontal Stack Segment Bar
                Container(
                  height: 16,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.grey.shade200,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 52,
                          child: Container(color: Colors.blue),
                        ),
                        Expanded(
                          flex: 28,
                          child: Container(color: Colors.teal),
                        ),
                        Expanded(
                          flex: 10,
                          child: Container(color: Colors.orange),
                        ),
                        Expanded(flex: 10, child: Container(color: Colors.red)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildLegendItem('Mhs/Pelajar (52%)', Colors.blue),
                    _buildLegendItem('Bekerja (28%)', Colors.teal),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildLegendItem('Wirausaha (10%)', Colors.orange),
                    _buildLegendItem('Mencari Kerja (10%)', Colors.red),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Peta Potensi Pemuda
          _buildDashboardCard(
            title: 'Peta Potensi & Kompetensi Pemuda',
            icon: Icons.map,
            child: Column(
              children: [
                _buildBarRow('Bidang Teknologi', 5200, 6000, Colors.indigo),
                const SizedBox(height: 8),
                _buildBarRow('Bidang Kreatif', 3800, 6000, Colors.purple),
                const SizedBox(height: 8),
                _buildBarRow('Bidang Olahraga', 2500, 6000, Colors.teal),
                const SizedBox(height: 8),
                _buildBarRow('Bidang Pertanian', 1700, 6000, Colors.orange),
                const SizedBox(height: 8),
                _buildBarRow('Wirausaha Aktif', 1200, 6000, Colors.pink),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Kebutuhan Terbanyak
          _buildDashboardCard(
            title: 'Kebutuhan Terbanyak Pemuda (Input Usulan)',
            icon: Icons.lightbulb,
            child: Column(
              children: [
                _buildNeedRow(
                  'Pelatihan Digital Marketing',
                  '42.5%',
                  Colors.red,
                ),
                const Divider(),
                _buildNeedRow(
                  'Pelatihan Kewirausahaan',
                  '28.3%',
                  Colors.orange,
                ),
                const Divider(),
                _buildNeedRow('Bantuan Modal Usaha', '15.8%', Colors.teal),
                const Divider(),
                _buildNeedRow('Pelatihan Kepemimpinan', '10.2%', Colors.blue),
                const Divider(),
                _buildNeedRow(
                  'Sertifikasi Kompetensi Industri',
                  '3.2%',
                  Colors.grey,
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Indeks Pemuda Daerah
          _buildDashboardCard(
            title: 'Skema Indeks Pemuda Daerah (IPD Lokal)',
            icon: Icons.star,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bobot penilaian skor IPD internal Dispora Kab. Bandung:',
                  style: GoogleFonts.mulish(
                    fontSize: 12,
                    color: Colors.grey.shade700,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                _buildWeightRow('Pendidikan Pemuda', '25%', Colors.blue),
                _buildWeightRow('Status Pekerjaan Mandiri', '20%', Colors.teal),
                _buildWeightRow(
                  'Aktivitas Kewirausahaan',
                  '20%',
                  Colors.orange,
                ),
                _buildWeightRow(
                  'Partisipasi Organisasi / Kepemimpinan',
                  '15%',
                  Colors.indigo,
                ),
                _buildWeightRow(
                  'Prestasi (Akademik / Non-Akademik)',
                  '10%',
                  Colors.purple,
                ),
                _buildWeightRow(
                  'Kontribusi Sosial & Kerelawanan',
                  '10%',
                  Colors.pink,
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.shade100),
                  ),
                  child: Text(
                    'Catatan Dispora: Indeks ini membantu mengidentifikasi pemuda unggul untuk didelegasikan ke program kepemimpinan daerah atau penerima bantuan inkubasi bisnis.',
                    style: GoogleFonts.mulish(
                      fontSize: 10.5,
                      color: Colors.blue.shade900,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    String subtitle,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 18),
              ),
              Text(
                value,
                style: GoogleFonts.mulish(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.mulish(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: Colors.black87,
                ),
              ),
              Text(
                subtitle,
                style: GoogleFonts.mulish(
                  fontSize: 9,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Text(
        title,
        style: GoogleFonts.mulish(
          fontSize: 12.5,
          fontWeight: FontWeight.w800,
          color: AppColors.primaryDark,
        ),
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: GoogleFonts.mulish(
            fontSize: 11,
            color: Colors.grey.shade700,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildDashboardCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: AppColors.gradientStart, size: 18),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.mulish(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _buildBarRow(String label, int value, int maxVal, Color color) {
    double percentage = value / maxVal;
    return Row(
      children: [
        SizedBox(
          width: 110,
          child: Text(
            label,
            style: GoogleFonts.mulish(
              fontSize: 11,
              color: Colors.grey.shade700,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Expanded(
          child: Stack(
            children: [
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              FractionallySizedBox(
                widthFactor: percentage.clamp(0.0, 1.0),
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 50,
          child: Text(
            '$value jiwa',
            textAlign: TextAlign.end,
            style: GoogleFonts.mulish(
              fontSize: 11,
              color: AppColors.primaryDark,
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNeedRow(String need, String percentage, Color color) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Icon(Icons.check_circle, color: color.withValues(alpha: 0.8), size: 14),
            const SizedBox(width: 8),
            Text(
              need,
              style: GoogleFonts.mulish(
                fontSize: 11.5,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ],
        ),
        Text(
          percentage,
          style: GoogleFonts.mulish(
            fontSize: 12,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildWeightRow(String label, String weight, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.check, color: color, size: 14),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.mulish(
                  fontSize: 11.5,
                  color: Colors.grey.shade800,
                ),
              ),
            ],
          ),
          Text(
            weight,
            style: GoogleFonts.mulish(
              fontSize: 11.5,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 2. DATA EXPLORER TAB (BY NAME BY ADDRESS)
  // ==========================================
  Widget _buildExplorerTab() {
    final filtered = _pemudaList.where((p) {
      final matchesSearch =
          p['nama'].toString().toLowerCase().contains(
            _searchQuery.toLowerCase(),
          ) ||
          p['nik'].toString().contains(_searchQuery) ||
          p['alamat'].toString().toLowerCase().contains(
            _searchQuery.toLowerCase(),
          );

      final matchesKecamatan =
          _filterKecamatan == 'Semua' || p['kecamatan'] == _filterKecamatan;
      final matchesStatus =
          _filterStatus == 'Semua' || p['status'] == _filterStatus;
      final matchesPotensi =
          _filterPotensi == 'Semua' || p['potensi_utama'] == _filterPotensi;

      return matchesSearch &&
          matchesKecamatan &&
          matchesStatus &&
          matchesPotensi;
    }).toList();

    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        children: [
          // Search box
          TextField(
            onChanged: (val) => setState(() => _searchQuery = val),
            style: GoogleFonts.mulish(fontSize: 13),
            decoration: InputDecoration(
              hintText: 'Cari berdasarkan nama, NIK, alamat...',
              prefixIcon: const Icon(Icons.search, size: 20),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 10),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade200),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade200),
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Filters Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                _buildFilterDropdown(
                  'Kecamatan',
                  _filterKecamatan,
                  [
                    'Semua',
                    'Soreang',
                    'Majalaya',
                    'Baleendah',
                    'Ciwidey',
                    'Rancaekek',
                  ],
                  (val) {
                    setState(() => _filterKecamatan = val!);
                  },
                ),
                const SizedBox(width: 8),
                _buildFilterDropdown(
                  'Status',
                  _filterStatus,
                  [
                    'Semua',
                    'Pelajar/Mahasiswa',
                    'Bekerja',
                    'Wirausaha',
                    'Pencari Kerja',
                  ],
                  (val) {
                    setState(() => _filterStatus = val!);
                  },
                ),
                const SizedBox(width: 8),
                _buildFilterDropdown(
                  'Potensi',
                  _filterPotensi,
                  ['Semua', 'Teknologi', 'Kreatif', 'Olahraga', 'Pertanian'],
                  (val) {
                    setState(() => _filterPotensi = val!);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // List statistics
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Menampilkan ${filtered.length} Pemuda Terdata',
                style: GoogleFonts.mulish(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade600,
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _showAddPemudaDialog(context),
                icon: const Icon(Icons.add, size: 14, color: Colors.white),
                label: Text(
                  'Tambah',
                  style: GoogleFonts.mulish(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.gradientStart,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // List View
          filtered.isEmpty
              ? _buildEmptyState('Tidak ada data pemuda yang cocok')
              : ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filtered.length,
                  itemBuilder: (context, index) {
                    final p = filtered[index];
                    final ipdScore = _calculateIpdScore(p);
                    final ipdLabel = _getIpdLabel(ipdScore);
                    final ipdColor = _getIpdColor(ipdScore);

                    return Card(
                      color: Colors.white,
                      surfaceTintColor: Colors.white,
                      margin: const EdgeInsets.only(bottom: 10),
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: InkWell(
                        onTap: () => _showPemudaDetailsBottomSheet(context, p),
                        borderRadius: BorderRadius.circular(14),
                        child: Padding(
                          padding: const EdgeInsets.all(14.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Top badges row
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.indigo.shade50,
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: Text(
                                          p['status'],
                                          style: GoogleFonts.mulish(
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.indigo.shade700,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.purple.shade50,
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: Text(
                                          p['potensi_utama'],
                                          style: GoogleFonts.mulish(
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.purple.shade700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  // IPD Rating
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: ipdColor.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      'IPD: $ipdScore ($ipdLabel)',
                                      style: GoogleFonts.mulish(
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                        color: ipdColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),

                              // Name & Masked NIK
                              Text(
                                p['nama'],
                                style: GoogleFonts.mulish(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'NIK: ${_maskNik(p['nik'])}  |  Usia: ${p['usia']} Tahun (${p['gender'] == 'L' ? 'Laki-laki' : 'Perempuan'})',
                                style: GoogleFonts.mulish(
                                  fontSize: 10.5,
                                  color: Colors.grey.shade600,
                                ),
                              ),

                              const Divider(height: 18),

                              // Bottom Address & Contact
                              Row(
                                children: [
                                  Expanded(
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.location_on,
                                          size: 14,
                                          color: Colors.grey.shade500,
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            '${p['alamat']}, Kec. ${p['kecamatan']}',
                                            style: GoogleFonts.mulish(
                                              fontSize: 10.5,
                                              color: Colors.black87,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.phone,
                                        size: 12,
                                        color: Colors.grey.shade500,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        p['hp'],
                                        style: GoogleFonts.mulish(
                                          fontSize: 10.5,
                                          color: Colors.black87,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ],
      ),
    );
  }

  Widget _buildFilterDropdown(
    String label,
    String currentVal,
    List<String> items,
    ValueChanged<String?> onChanged,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      height: 32,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: currentVal,
          items: items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(
                '$label: $item',
                style: GoogleFonts.mulish(
                  fontSize: 10.5,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade800,
                ),
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }

  // ==========================================
  // 3. KEWIRAUSAHAAN TAB (WIRAUSAHA MUDA)
  // ==========================================
  Widget _buildEntrepreneursTab() {
    final entrepreneurs = _pemudaList
        .where((p) => p['memiliki_usaha'] == 'Ya')
        .toList();

    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.orange.shade100),
            ),
            child: Row(
              children: [
                const Icon(Icons.storefront, color: Colors.orange, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Inkubasi Wirausaha Muda',
                        style: GoogleFonts.mulish(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.orange.shade900,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Menampilkan database pemuda yang memiliki usaha aktif di Kabupaten Bandung guna pemetaan bantuan hibah modal & pendampingan legalitas.',
                        style: GoogleFonts.mulish(
                          fontSize: 10.5,
                          color: Colors.orange.shade900,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Daftar Wirausaha Muda Aktif (${entrepreneurs.length} Terdata)',
                style: GoogleFonts.mulish(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDark,
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _showAddWirausahaDialog(context),
                icon: const Icon(Icons.add, size: 14, color: Colors.white),
                label: Text(
                  'Tambah',
                  style: GoogleFonts.mulish(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.gradientStart,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: entrepreneurs.length,
            itemBuilder: (context, index) {
              final p = entrepreneurs[index];
              return Card(
                color: Colors.white,
                surfaceTintColor: Colors.white,
                margin: const EdgeInsets.only(bottom: 10),
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.orange.shade50,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              p['jenis_usaha'],
                              style: GoogleFonts.mulish(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: Colors.orange.shade800,
                              ),
                            ),
                          ),
                          Text(
                            'Lama Usaha: ${p['lama_usaha']} Tahun',
                            style: GoogleFonts.mulish(
                              fontSize: 10,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        p['nama_usaha'],
                        style: GoogleFonts.mulish(
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      Text(
                        'Pemilik: ${p['nama']}  |  Kec. ${p['kecamatan']}',
                        style: GoogleFonts.mulish(
                          fontSize: 11,
                          color: Colors.grey.shade700,
                        ),
                      ),
                      const Divider(height: 16),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Omzet Bulanan:',
                                style: GoogleFonts.mulish(
                                  fontSize: 10,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                'Rp. ${_formatNominal(p['omzet_bulanan'])}',
                                style: GoogleFonts.mulish(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green.shade800,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                'Jumlah Karyawan:',
                                style: GoogleFonts.mulish(
                                  fontSize: 10,
                                  color: Colors.grey,
                                ),
                              ),
                              Text(
                                '${p['jumlah_karyawan']} Orang',
                                style: GoogleFonts.mulish(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.grey.shade50,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade100),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.help_outline,
                              size: 14,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Kebutuhan: ${p['kebutuhan_pendampingan']}',
                                style: GoogleFonts.mulish(
                                  fontSize: 9.5,
                                  color: Colors.grey.shade800,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 4. PROGRAM MATCHING TAB
  // ==========================================
  Widget _buildMatchingTab() {
    // Programs List options
    final List<String> programsList = [
      'Pelatihan Digital Marketing',
      'Pelatihan Kewirausahaan & Manajemen Kas',
      'Pelatihan Ekspor Hasil Pertanian',
      'Pelatihan Kepemimpinan Pemuda & Manajemen Organisasi',
    ];

    // Filter logic for matching
    final matchedList = _pemudaList.where((p) {
      final matchesKec =
          _matchKecamatan == 'Semua' || p['kecamatan'] == _matchKecamatan;

      bool matchesProg = false;
      final needText = p['kebutuhan_pelatihan'].toString().toLowerCase();
      final targetProg = _matchProgram.toLowerCase();

      if (targetProg.contains('digital marketing') &&
          needText.contains('digital marketing')) {
        matchesProg = true;
      } else if (targetProg.contains('kewirausahaan') &&
          needText.contains('kewirausahaan')) {
        matchesProg = true;
      } else if (targetProg.contains('pertanian') &&
          needText.contains('pertanian')) {
        matchesProg = true;
      } else if (targetProg.contains('kepemimpinan') &&
          needText.contains('kepemimpinan')) {
        matchesProg = true;
      }
      return matchesKec && matchesProg;
    }).toList();

    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Instruction header
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue.shade100),
            ),
            child: Text(
              'Petunjuk: Gunakan pencocokan data ini untuk secara otomatis memetakan siapa saja pemuda di setiap wilayah kecamatan yang mengajukan usulan pelatihan tertentu, guna pengalokasian peserta program dinas yang tepat sasaran.',
              style: GoogleFonts.mulish(
                fontSize: 11,
                color: Colors.blue.shade900,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Selector Card
          Card(
            color: Colors.white,
            surfaceTintColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 1,
            child: Padding(
              padding: const EdgeInsets.all(14.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '1. Pilih Program Dispora & Wilayah Target',
                    style: GoogleFonts.mulish(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey.shade700,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Program Dropdown
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Program Pelatihan: ',
                        style: GoogleFonts.mulish(
                          fontSize: 11.5,
                          color: Colors.black87,
                        ),
                      ),
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerRight,
                          child: DropdownButton<String>(
                            value: _matchProgram,
                            onChanged: (val) {
                              setState(() {
                                _matchProgram = val!;
                              });
                            },
                            items: programsList.map((String val) {
                              return DropdownMenuItem<String>(
                                value: val,
                                child: SizedBox(
                                  width: 160,
                                  child: Text(
                                    val,
                                    style: GoogleFonts.mulish(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Kecamatan Dropdown
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Kecamatan Target: ',
                        style: GoogleFonts.mulish(
                          fontSize: 11.5,
                          color: Colors.black87,
                        ),
                      ),
                      DropdownButton<String>(
                        value: _matchKecamatan,
                        onChanged: (val) {
                          setState(() {
                            _matchKecamatan = val!;
                          });
                        },
                        items:
                            [
                              'Semua',
                              'Soreang',
                              'Majalaya',
                              'Baleendah',
                              'Ciwidey',
                              'Rancaekek',
                            ].map((String val) {
                              return DropdownMenuItem<String>(
                                value: val,
                                child: Text(
                                  val,
                                  style: GoogleFonts.mulish(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              );
                            }).toList(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '2. Hasil Rekomendasi Kandidat Pelatihan',
                style: GoogleFonts.mulish(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDark,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${matchedList.length} Pemuda Relevan',
                  style: GoogleFonts.mulish(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          matchedList.isEmpty
              ? _buildEmptyState(
                  'Tidak ada pemuda yang mengajukan kebutuhan pelatihan tersebut di wilayah terpilih',
                )
              : ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: matchedList.length,
                  itemBuilder: (context, index) {
                    final p = matchedList[index];
                    return Card(
                      color: Colors.white,
                      surfaceTintColor: Colors.white,
                      margin: const EdgeInsets.only(bottom: 8),
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        onTap: () => _showPemudaDetailsBottomSheet(context, p),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 6,
                        ),
                        title: Text(
                          p['nama'],
                          style: GoogleFonts.mulish(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primaryDark,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Kec. ${p['kecamatan']}  |  NIK: ${_maskNik(p['nik'])}',
                              style: GoogleFonts.mulish(
                                fontSize: 10,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Usulan: ${p['kebutuhan_pelatihan']}',
                              style: GoogleFonts.mulish(
                                fontSize: 10,
                                color: AppColors.gradientStart,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        trailing: CircleAvatar(
                          radius: 18,
                          backgroundColor: Colors.blue.shade50,
                          child: Icon(
                            Icons.chevron_right,
                            color: AppColors.primaryDark,
                            size: 18,
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ],
      ),
    );
  }

  // ==========================================
  // DETAIL BOTTOM SHEET FOR PEMUDA
  // ==========================================
  void _showPemudaDetailsBottomSheet(
    BuildContext context,
    Map<String, dynamic> p,
  ) {
    final ipdScore = _calculateIpdScore(p);
    final ipdLabel = _getIpdLabel(ipdScore);
    final ipdColor = _getIpdColor(ipdScore);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.88,
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              // Pull Bar
              const SizedBox(height: 12),
              Container(
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(height: 8),

              // Sticky Header
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            p['nama'],
                            style: GoogleFonts.mulish(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: AppColors.primaryDark,
                            ),
                          ),
                          Text(
                            'NIK: ${_maskNik(p['nik'])}  |  Kecamatan: ${p['kecamatan']}',
                            style: GoogleFonts.mulish(
                              fontSize: 11,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),

              // Scrollable Details
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // IPD Scorecard
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: ipdColor.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: ipdColor.withValues(alpha: 0.15)),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: ipdColor,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: ipdColor.withValues(alpha: 0.3),
                                    blurRadius: 6,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '$ipdScore',
                                style: GoogleFonts.mulish(
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Indeks Pemuda Daerah (IPD): $ipdLabel',
                                    style: GoogleFonts.mulish(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: ipdColor,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Skor terintegrasi potensi dari aspek akademis, status pekerjaan, keaktifan organisasi, kepemimpinan, prestasi, dan kerelawanan.',
                                    style: GoogleFonts.mulish(
                                      fontSize: 10,
                                      color: Colors.grey.shade700,
                                      height: 1.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Score Breakdown Details
                      _buildSectionTitle('Skor Komponen IPD'),
                      const SizedBox(height: 8),
                      _buildScoreBreakdownBar(
                        'Pendidikan Resmi (25%)',
                        p['ipd_pendidikan'] as int,
                        Colors.blue,
                      ),
                      const SizedBox(height: 8),
                      _buildScoreBreakdownBar(
                        'Status Pekerjaan (20%)',
                        p['ipd_pekerjaan'] as int,
                        Colors.teal,
                      ),
                      const SizedBox(height: 8),
                      _buildScoreBreakdownBar(
                        'Aktivitas Usaha (20%)',
                        p['ipd_kewirausahaan'] as int,
                        Colors.orange,
                      ),
                      const SizedBox(height: 8),
                      _buildScoreBreakdownBar(
                        'Keaktifan Organisasi (15%)',
                        p['ipd_kepemimpinan'] as int,
                        Colors.indigo,
                      ),
                      const SizedBox(height: 8),
                      _buildScoreBreakdownBar(
                        'Raihan Prestasi (10%)',
                        p['ipd_prestasi'] as int,
                        Colors.purple,
                      ),
                      const SizedBox(height: 8),
                      _buildScoreBreakdownBar(
                        'Partisipasi Sosial (10%)',
                        p['ipd_sosial'] as int,
                        Colors.pink,
                      ),

                      const SizedBox(height: 24),

                      // 1. DATA IDENTITAS DASAR
                      _buildDetailSectionHeader('1. Data Identitas Dasar'),
                      _buildDataFieldRow(
                        'NIK Pemuda (Masked)',
                        _maskNik(p['nik']),
                      ),
                      _buildDataFieldRow('Nama Lengkap', p['nama']),
                      _buildDataFieldRow(
                        'Jenis Kelamin',
                        p['gender'] == 'L' ? 'Laki-laki (L)' : 'Perempuan (P)',
                      ),
                      _buildDataFieldRow('Tempat, Tanggal Lahir', p['ttl']),
                      _buildDataFieldRow('Alamat Lengkap', p['alamat']),
                      _buildDataFieldRow('Kecamatan', p['kecamatan']),
                      _buildDataFieldRow(
                        'Desa / Kelurahan',
                        p['kelurahan_desa'],
                      ),
                      _buildDataFieldRow('Nomor HP / WA', p['hp']),
                      _buildDataFieldRow('Email Resmi', p['email'] ?? '-'),

                      const SizedBox(height: 20),

                      // 2. STATUS KEPEMUDAAN
                      _buildDetailSectionHeader('2. Status Kepemudaan'),
                      _buildDataFieldRow(
                        'Usia Saat Ini',
                        '${p['usia']} Tahun (Pemuda Produktif)',
                      ),
                      _buildDataFieldRow('Status Aktivitas', p['status']),
                      _buildDataFieldRow(
                        'Pendidikan Terakhir',
                        p['pendidikan_terakhir'],
                      ),
                      _buildDataFieldRow(
                        'Nama Institusi Pendidikan',
                        p['nama_sekolah_kampus'] ?? '-',
                      ),
                      _buildDataFieldRow(
                        'Pekerjaan Sekarang',
                        p['pekerjaan'] == '-'
                            ? 'Belum Bekerja'
                            : p['pekerjaan'],
                      ),
                      _buildDataFieldRow(
                        'Bidang Pekerjaan',
                        p['bidang_pekerjaan'] == '-'
                            ? '-'
                            : p['bidang_pekerjaan'],
                      ),

                      const SizedBox(height: 20),

                      // 3. POTENSI DAN KOMPETENSI
                      _buildDetailSectionHeader(
                        '3. Potensi & Kompetensi Pemuda',
                      ),
                      _buildDataFieldRow('Keahlian Utama', p['keahlian_utama']),
                      _buildDataFieldRow(
                        'Sertifikasi Dimiliki',
                        p['sertifikasi'],
                      ),
                      _buildDataFieldRow(
                        'Tingkat Kemampuan Digital',
                        p['kemampuan_digital'],
                      ),
                      _buildDataFieldRow(
                        'Penguasaan Bahasa Asing',
                        p['bahasa_asing'],
                      ),
                      _buildDataFieldRow('Prestasi Terakhir', p['prestasi']),
                      _buildDataFieldRow('Minat & Bakat', p['minat_bakat']),

                      const SizedBox(height: 20),

                      // 4. KEWIRAUSAHAAN
                      _buildDetailSectionHeader(
                        '4. Profil Kewirausahaan Pemuda',
                      ),
                      _buildDataFieldRow(
                        'Memiliki Usaha Aktif',
                        p['memiliki_usaha'],
                      ),
                      if (p['memiliki_usaha'] == 'Ya') ...[
                        _buildDataFieldRow('Nama Usaha', p['nama_usaha']),
                        _buildDataFieldRow(
                          'Jenis / Bidang Usaha',
                          p['jenis_usaha'],
                        ),
                        _buildDataFieldRow(
                          'Lama Usaha Berjalan',
                          '${p['lama_usaha']} Tahun',
                        ),
                        _buildDataFieldRow(
                          'Omzet Usaha per Bulan',
                          'Rp. ${_formatNominal(p['omzet_bulanan'])}',
                        ),
                        _buildDataFieldRow(
                          'Jumlah Karyawan',
                          '${p['jumlah_karyawan']} Orang',
                        ),
                        _buildDataFieldRow(
                          'Kebutuhan Pendampingan',
                          p['kebutuhan_pendampingan'],
                        ),
                      ],

                      const SizedBox(height: 20),

                      // 5. ORGANISASI & KEPEMIMPINAN
                      _buildDetailSectionHeader('5. Organisasi & Kepemimpinan'),
                      _buildDataFieldRow(
                        'Anggota Organisasi Aktif',
                        p['anggota_organisasi'],
                      ),
                      if (p['anggota_organisasi'] == 'Ya') ...[
                        _buildDataFieldRow(
                          'Nama Organisasi Kepemudaan',
                          p['nama_organisasi'],
                        ),
                        _buildDataFieldRow('Jabatan Pengurus', p['jabatan']),
                        _buildDataFieldRow(
                          'Pengalaman Kepanitiaan',
                          p['pengalaman_kepanitiaan'],
                        ),
                        _buildDataFieldRow(
                          'Pernah Pelatihan Pemimpin',
                          p['pelatihan_kepemimpinan'],
                        ),
                      ],

                      const SizedBox(height: 20),

                      // 6. OLAHRAGA
                      _buildDetailSectionHeader(
                        '6. Cabang Olahraga & Kepemudaan',
                      ),
                      _buildDataFieldRow(
                        'Cabang Olahraga Minat',
                        p['cabang_olahraga'],
                      ),
                      _buildDataFieldRow(
                        'Atlet Aktif Terdaftar',
                        p['atlet_aktif'],
                      ),
                      _buildDataFieldRow(
                        'Tingkat Prestasi Olahraga',
                        p['tingkat_prestasi'],
                      ),
                      _buildDataFieldRow(
                        'Komunitas / Club Diikuti',
                        p['komunitas_olahraga'],
                      ),

                      const SizedBox(height: 20),

                      // 7. PARTISIPASI SOSIAL
                      _buildDetailSectionHeader(
                        '7. Partisipasi Sosial & Kerelawanan',
                      ),
                      _buildDataFieldRow('Aktif sebagai Relawan', p['relawan']),
                      _buildDataFieldRow(
                        'Aktivitas Sosial Diikuti',
                        p['aktivitas_social'],
                      ),
                      _buildDataFieldRow(
                        'Akumulasi Jam Pengabdian',
                        '${p['jam_pengabdian']} Jam',
                      ),
                      _buildDataFieldRow(
                        'Komunitas Sosial Terdaftar',
                        p['komunitas'],
                      ),

                      const SizedBox(height: 20),

                      // 8. KEBUTUHAN PENGEMBANGAN
                      _buildDetailSectionHeader(
                        '8. Kebutuhan Pengembangan Pemuda',
                      ),
                      _buildDataFieldRow(
                        'Pelatihan yang Dibutuhkan',
                        p['kebutuhan_pelatihan'],
                      ),
                      _buildDataFieldRow(
                        'Membutuhkan Bantuan Modal',
                        p['kebutuhan_modal'],
                      ),
                      _buildDataFieldRow(
                        'Minat Program Kerja Dispora',
                        p['minat_program_dispora'],
                      ),
                      _buildDataFieldRow(
                        'Kendala Utama yang Dihadapi',
                        p['kendala_utama'],
                      ),

                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDetailSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Text(
        title,
        style: GoogleFonts.mulish(
          fontSize: 13,
          fontWeight: FontWeight.w900,
          color: AppColors.gradientStart,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildScoreBreakdownBar(String label, int val, Color color) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: GoogleFonts.mulish(
                fontSize: 10.5,
                color: Colors.grey.shade800,
              ),
            ),
            Text(
              '$val%',
              style: GoogleFonts.mulish(
                fontSize: 10.5,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Stack(
          children: [
            Container(
              height: 6,
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            FractionallySizedBox(
              widthFactor: (val / 100).clamp(0.0, 1.0),
              child: Container(
                height: 6,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDataFieldRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: GoogleFonts.mulish(
                fontSize: 11,
                color: Colors.grey.shade600,
              ),
            ),
          ),
          Expanded(
            flex: 6,
            child: Text(
              value,
              style: GoogleFonts.mulish(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(String msg) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            Icon(Icons.search, size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 12),
            Text(
              msg,
              textAlign: TextAlign.center,
              style: GoogleFonts.mulish(
                fontSize: 12.5,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- 5. SIMULATION DIALOG: ADD GENERAL YOUTH PROFILE ---
  void _showAddPemudaDialog(BuildContext context) {
    final nikController = TextEditingController();
    final namaController = TextEditingController();
    final alamatController = TextEditingController();
    final hpController = TextEditingController();

    String gender = 'L';
    String kecamatan = 'Soreang';
    String status = 'Pencari Kerja';
    String potensi = 'Teknologi';
    String pelatihan = 'Pelatihan Digital Marketing';

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(
                'Daftarkan Pemuda Baru',
                style: GoogleFonts.mulish(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: AppColors.primaryDark,
                ),
              ),
              content: SizedBox(
                width: MediaQuery.of(context).size.width * 0.9,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: nikController,
                        keyboardType: TextInputType.number,
                        style: GoogleFonts.mulish(fontSize: 12),
                        decoration: InputDecoration(
                          labelText: 'NIK (16 Digit)',
                          labelStyle: GoogleFonts.mulish(fontSize: 11),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.all(10),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: namaController,
                        style: GoogleFonts.mulish(fontSize: 12),
                        decoration: InputDecoration(
                          labelText: 'Nama Lengkap',
                          labelStyle: GoogleFonts.mulish(fontSize: 11),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.all(10),
                        ),
                      ),
                      const SizedBox(height: 4),
                      // Gender Dropdown
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Jenis Kelamin:',
                            style: GoogleFonts.mulish(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          DropdownButton<String>(
                            value: gender,
                            onChanged: (val) =>
                                setModalState(() => gender = val!),
                            items: [
                              DropdownMenuItem(
                                value: 'L',
                                child: Text(
                                  'Laki-laki (L)',
                                  style: GoogleFonts.mulish(fontSize: 11),
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'P',
                                child: Text(
                                  'Perempuan (P)',
                                  style: GoogleFonts.mulish(fontSize: 11),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      // Kecamatan Dropdown
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Kecamatan:',
                            style: GoogleFonts.mulish(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          DropdownButton<String>(
                            value: kecamatan,
                            onChanged: (val) =>
                                setModalState(() => kecamatan = val!),
                            items:
                                [
                                  'Soreang',
                                  'Majalaya',
                                  'Baleendah',
                                  'Ciwidey',
                                  'Rancaekek',
                                ].map((k) {
                                  return DropdownMenuItem(
                                    value: k,
                                    child: Text(
                                      k,
                                      style: GoogleFonts.mulish(fontSize: 11),
                                    ),
                                  );
                                }).toList(),
                          ),
                        ],
                      ),
                      // Status Dropdown
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Status:',
                            style: GoogleFonts.mulish(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          DropdownButton<String>(
                            value: status,
                            onChanged: (val) =>
                                setModalState(() => status = val!),
                            items:
                                [
                                  'Pelajar/Mahasiswa',
                                  'Bekerja',
                                  'Wirausaha',
                                  'Pencari Kerja',
                                ].map((s) {
                                  return DropdownMenuItem(
                                    value: s,
                                    child: Text(
                                      s,
                                      style: GoogleFonts.mulish(fontSize: 11),
                                    ),
                                  );
                                }).toList(),
                          ),
                        ],
                      ),
                      // Potensi Dropdown
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Potensi Utama:',
                            style: GoogleFonts.mulish(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          DropdownButton<String>(
                            value: potensi,
                            onChanged: (val) =>
                                setModalState(() => potensi = val!),
                            items:
                                [
                                  'Teknologi',
                                  'Kreatif',
                                  'Olahraga',
                                  'Pertanian',
                                ].map((p) {
                                  return DropdownMenuItem(
                                    value: p,
                                    child: Text(
                                      p,
                                      style: GoogleFonts.mulish(fontSize: 11),
                                    ),
                                  );
                                }).toList(),
                          ),
                        ],
                      ),
                      // Kebutuhan Pelatihan Dropdown
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Pelatihan Minat:',
                            style: GoogleFonts.mulish(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          DropdownButton<String>(
                            value: pelatihan,
                            onChanged: (val) =>
                                setModalState(() => pelatihan = val!),
                            items:
                                [
                                  'Pelatihan Digital Marketing',
                                  'Pelatihan Kewirausahaan & Manajemen Kas',
                                  'Pelatihan Ekspor Hasil Pertanian',
                                  'Pelatihan Kepemimpinan Pemuda & Manajemen Organisasi',
                                ].map((t) {
                                  return DropdownMenuItem(
                                    value: t,
                                    child: SizedBox(
                                      width: 130,
                                      child: Text(
                                        t,
                                        style: GoogleFonts.mulish(
                                          fontSize: 10.5,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  );
                                }).toList(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: alamatController,
                        style: GoogleFonts.mulish(fontSize: 12),
                        decoration: InputDecoration(
                          labelText: 'Alamat Lengkap',
                          labelStyle: GoogleFonts.mulish(fontSize: 11),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.all(10),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: hpController,
                        keyboardType: TextInputType.phone,
                        style: GoogleFonts.mulish(fontSize: 12),
                        decoration: InputDecoration(
                          labelText: 'Nomor HP',
                          labelStyle: GoogleFonts.mulish(fontSize: 11),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.all(10),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(
                    'Batal',
                    style: GoogleFonts.mulish(
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    final nik = nikController.text;
                    final nama = namaController.text;
                    final alamat = alamatController.text;
                    final hp = hpController.text;

                    if (nik.isNotEmpty &&
                        nama.isNotEmpty &&
                        alamat.isNotEmpty) {
                      Navigator.pop(ctx);
                      setState(() {
                        _pemudaList.add({
                          'nik': nik,
                          'nama': nama,
                          'gender': gender,
                          'ttl': 'Bandung, 10 Juni 2000',
                          'alamat': alamat,
                          'kecamatan': kecamatan,
                          'kelurahan_desa': 'Pamekaran',
                          'hp': hp.isEmpty ? '0812-xxxx-xxxx' : hp,
                          'email':
                              '${nama.toLowerCase().replaceAll(' ', '')}@gmail.com',
                          'usia': 26,
                          'status': status,
                          'pendidikan_terakhir': 'S1',
                          'nama_sekolah_kampus': 'Universitas Padjadjaran',
                          'pekerjaan': status == 'Bekerja'
                              ? 'Karyawan Swasta'
                              : '-',
                          'bidang_pekerjaan': status == 'Bekerja'
                              ? 'Umum'
                              : '-',
                          'keahlian_utama': potensi == 'Teknologi'
                              ? 'IT Support'
                              : 'Kreatif / Seni',
                          'sertifikasi': '-',
                          'kemampuan_digital': 'Menengah',
                          'bahasa_asing': 'Inggris',
                          'prestasi': '-',
                          'minat_bakat': potensi,
                          'potensi_utama': potensi,
                          'memiliki_usaha': 'Tidak',
                          'nama_usaha': '-',
                          'jenis_usaha': '-',
                          'lama_usaha': 0,
                          'omzet_bulanan': 0,
                          'jumlah_karyawan': 0,
                          'kebutuhan_pendampingan': '-',
                          'anggota_organisasi': 'Tidak',
                          'nama_organisasi': '-',
                          'jabatan': '-',
                          'pengalaman_kepanitiaan': '-',
                          'pelatihan_kepemimpinan': 'Belum',
                          'cabang_olahraga': '-',
                          'atlet_aktif': 'Tidak',
                          'tingkat_prestasi': '-',
                          'komunitas_olahraga': '-',
                          'relawan': 'Tidak',
                          'aktivitas_social': '-',
                          'jam_pengabdian': 0,
                          'komunitas': '-',
                          'kebutuhan_pelatihan': pelatihan,
                          'kebutuhan_modal': 'Tidak',
                          'minat_program_dispora': 'Pelatihan Kerja',
                          'kendala_utama': '-',
                          'ipd_pendidikan': 85,
                          'ipd_pekerjaan': status == 'Bekerja' ? 85 : 30,
                          'ipd_kewirausahaan': 0,
                          'ipd_kepemimpinan': 50,
                          'ipd_prestasi': 50,
                          'ipd_sosial': 50,
                        });
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Pemuda baru berhasil didaftarkan!'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gradientStart,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Simpan',
                    style: GoogleFonts.mulish(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // --- 6. SIMULATION DIALOG: ADD ENTREPRENEUR PROFILE ---
  void _showAddWirausahaDialog(BuildContext context) {
    final nikController = TextEditingController();
    final namaController = TextEditingController();
    final alamatController = TextEditingController();
    final hpController = TextEditingController();

    final namaUsahaController = TextEditingController();
    final jenisUsahaController = TextEditingController();
    final lamaUsahaController = TextEditingController(text: '1');
    final omzetController = TextEditingController(text: '5000000');
    final karyawanController = TextEditingController(text: '2');
    final pendampinganController = TextEditingController();

    String gender = 'L';
    String kecamatan = 'Soreang';
    String potensi = 'Kreatif';

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(
                'Daftarkan Wirausaha Baru',
                style: GoogleFonts.mulish(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: AppColors.primaryDark,
                ),
              ),
              content: SizedBox(
                width: MediaQuery.of(context).size.width * 0.9,
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextField(
                        controller: nikController,
                        keyboardType: TextInputType.number,
                        style: GoogleFonts.mulish(fontSize: 12),
                        decoration: InputDecoration(
                          labelText: 'NIK (16 Digit)',
                          labelStyle: GoogleFonts.mulish(fontSize: 11),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.all(10),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: namaController,
                        style: GoogleFonts.mulish(fontSize: 12),
                        decoration: InputDecoration(
                          labelText: 'Nama Lengkap',
                          labelStyle: GoogleFonts.mulish(fontSize: 11),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.all(10),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Jenis Kelamin:',
                            style: GoogleFonts.mulish(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          DropdownButton<String>(
                            value: gender,
                            onChanged: (val) =>
                                setModalState(() => gender = val!),
                            items: [
                              DropdownMenuItem(
                                value: 'L',
                                child: Text(
                                  'Laki-laki (L)',
                                  style: GoogleFonts.mulish(fontSize: 11),
                                ),
                              ),
                              DropdownMenuItem(
                                value: 'P',
                                child: Text(
                                  'Perempuan (P)',
                                  style: GoogleFonts.mulish(fontSize: 11),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Kecamatan:',
                            style: GoogleFonts.mulish(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          DropdownButton<String>(
                            value: kecamatan,
                            onChanged: (val) =>
                                setModalState(() => kecamatan = val!),
                            items:
                                [
                                  'Soreang',
                                  'Majalaya',
                                  'Baleendah',
                                  'Ciwidey',
                                  'Rancaekek',
                                ].map((k) {
                                  return DropdownMenuItem(
                                    value: k,
                                    child: Text(
                                      k,
                                      style: GoogleFonts.mulish(fontSize: 11),
                                    ),
                                  );
                                }).toList(),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Potensi Utama:',
                            style: GoogleFonts.mulish(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey.shade700,
                            ),
                          ),
                          DropdownButton<String>(
                            value: potensi,
                            onChanged: (val) =>
                                setModalState(() => potensi = val!),
                            items:
                                [
                                  'Teknologi',
                                  'Kreatif',
                                  'Olahraga',
                                  'Pertanian',
                                ].map((p) {
                                  return DropdownMenuItem(
                                    value: p,
                                    child: Text(
                                      p,
                                      style: GoogleFonts.mulish(fontSize: 11),
                                    ),
                                  );
                                }).toList(),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: namaUsahaController,
                        style: GoogleFonts.mulish(fontSize: 12),
                        decoration: InputDecoration(
                          labelText: 'Nama Usaha',
                          labelStyle: GoogleFonts.mulish(fontSize: 11),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.all(10),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: jenisUsahaController,
                        style: GoogleFonts.mulish(fontSize: 12),
                        decoration: InputDecoration(
                          labelText: 'Jenis / Bidang Usaha (e.g. Kuliner)',
                          labelStyle: GoogleFonts.mulish(fontSize: 11),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.all(10),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: lamaUsahaController,
                              keyboardType: TextInputType.number,
                              style: GoogleFonts.mulish(fontSize: 12),
                              decoration: InputDecoration(
                                labelText: 'Lama Usaha (Thn)',
                                labelStyle: GoogleFonts.mulish(fontSize: 11),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                contentPadding: const EdgeInsets.all(10),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: karyawanController,
                              keyboardType: TextInputType.number,
                              style: GoogleFonts.mulish(fontSize: 12),
                              decoration: InputDecoration(
                                labelText: 'Jml Karyawan',
                                labelStyle: GoogleFonts.mulish(fontSize: 11),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                contentPadding: const EdgeInsets.all(10),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: omzetController,
                        keyboardType: TextInputType.number,
                        style: GoogleFonts.mulish(fontSize: 12),
                        decoration: InputDecoration(
                          labelText: 'Omzet Bulanan (Rp)',
                          labelStyle: GoogleFonts.mulish(fontSize: 11),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.all(10),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: pendampinganController,
                        style: GoogleFonts.mulish(fontSize: 12),
                        decoration: InputDecoration(
                          labelText: 'Kebutuhan Pendampingan',
                          labelStyle: GoogleFonts.mulish(fontSize: 11),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.all(10),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: alamatController,
                        style: GoogleFonts.mulish(fontSize: 12),
                        decoration: InputDecoration(
                          labelText: 'Alamat Lengkap',
                          labelStyle: GoogleFonts.mulish(fontSize: 11),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.all(10),
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: hpController,
                        keyboardType: TextInputType.phone,
                        style: GoogleFonts.mulish(fontSize: 12),
                        decoration: InputDecoration(
                          labelText: 'Nomor HP',
                          labelStyle: GoogleFonts.mulish(fontSize: 11),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                          contentPadding: const EdgeInsets.all(10),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(
                    'Batal',
                    style: GoogleFonts.mulish(
                      color: Colors.grey.shade600,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    final nik = nikController.text;
                    final nama = namaController.text;
                    final nUsaha = namaUsahaController.text;
                    final jUsaha = jenisUsahaController.text;
                    final lUsaha = int.tryParse(lamaUsahaController.text) ?? 1;
                    final omzet = int.tryParse(omzetController.text) ?? 0;
                    final karyawan = int.tryParse(karyawanController.text) ?? 0;
                    final pendamp = pendampinganController.text;
                    final alamat = alamatController.text;
                    final hp = hpController.text;

                    if (nik.isNotEmpty &&
                        nama.isNotEmpty &&
                        nUsaha.isNotEmpty &&
                        alamat.isNotEmpty) {
                      Navigator.pop(ctx);
                      setState(() {
                        _pemudaList.add({
                          'nik': nik,
                          'nama': nama,
                          'gender': gender,
                          'ttl': 'Bandung, 01 Juni 1999',
                          'alamat': alamat,
                          'kecamatan': kecamatan,
                          'kelurahan_desa': 'Pamekaran',
                          'hp': hp.isEmpty ? '0812-xxxx-xxxx' : hp,
                          'email':
                              '${nama.toLowerCase().replaceAll(' ', '')}@gmail.com',
                          'usia': 27,
                          'status': 'Wirausaha',
                          'pendidikan_terakhir': 'SMA / Sederajat',
                          'nama_sekolah_kampus': '-',
                          'pekerjaan': 'Pemilik Usaha $nUsaha',
                          'bidang_pekerjaan': jUsaha,
                          'keahlian_utama': 'Kewirausahaan',
                          'sertifikasi': '-',
                          'kemampuan_digital': 'Menengah',
                          'bahasa_asing': '-',
                          'prestasi': '-',
                          'minat_bakat': 'Kewirausahaan & Bisnis',
                          'potensi_utama': potensi,
                          'memiliki_usaha': 'Ya',
                          'nama_usaha': nUsaha,
                          'jenis_usaha': jUsaha,
                          'lama_usaha': lUsaha,
                          'omzet_bulanan': omzet,
                          'jumlah_karyawan': karyawan,
                          'kebutuhan_pendampingan': pendamp.isEmpty
                              ? 'Bantuan Modal Usaha & Pemasaran'
                              : pendamp,
                          'anggota_organisasi': 'Tidak',
                          'nama_organisasi': '-',
                          'jabatan': '-',
                          'pengalaman_kepanitiaan': '-',
                          'pelatihan_kepemimpinan': 'Belum',
                          'cabang_olahraga': '-',
                          'atlet_aktif': 'Tidak',
                          'tingkat_prestasi': '-',
                          'komunitas_olahraga': '-',
                          'relawan': 'Tidak',
                          'aktivitas_social': '-',
                          'jam_pengabdian': 0,
                          'komunitas': '-',
                          'kebutuhan_pelatihan':
                              'Pelatihan Kewirausahaan & Manajemen Kas',
                          'kebutuhan_modal': 'Ya',
                          'minat_program_dispora': 'Wirausaha Pemuda',
                          'kendala_utama': 'Permodalan & Pemasaran',
                          'ipd_pendidikan': 75,
                          'ipd_pekerjaan': 90,
                          'ipd_kewirausahaan': 95,
                          'ipd_kepemimpinan': 50,
                          'ipd_prestasi': 50,
                          'ipd_sosial': 50,
                        });
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Wirausaha muda baru berhasil didaftarkan!',
                          ),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gradientStart,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    'Simpan',
                    style: GoogleFonts.mulish(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
