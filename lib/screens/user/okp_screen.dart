import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../constants/app_colors.dart';
import '../../services/youth_service.dart';
import 'okp/okp_mock_data.dart';

class OkpScreen extends StatefulWidget {
  const OkpScreen({super.key});

  @override
  State<OkpScreen> createState() => _OkpScreenState();
}

class _OkpScreenState extends State<OkpScreen> {
  String _activeTab = 'dashboard';
  String _searchQuery = '';
  String _filterKecamatan = 'Semua';
  String _filterKategori = 'Semua';
  String _filterStatus = 'Semua';
  String _filterDana = 'Semua';

  // State-based mock database for OKPs
  late List<Map<String, dynamic>> _okpList;
  bool _isLoadingLive = false;

  @override
  void initState() {
    super.initState();
    _okpList = OkpMockData.getInitialOkpData();
    _loadLiveOkpData();
  }

  Future<void> _loadLiveOkpData() async {
    if (mounted) setState(() => _isLoadingLive = true);
    try {
      final liveRaw = await YouthService.fetchOKP();
      if (liveRaw.isNotEmpty && mounted) {
        final List<Map<String, dynamic>> convertedList = [];
        for (final item in liveRaw) {
          convertedList.add(_normalizeOkpData(item));
        }

        setState(() {
          _okpList = convertedList;
        });
      }
    } catch (e) {
      if (kDebugMode) {
        print('⚠️ [OkpScreen] Error loading live OKP: $e');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingLive = false);
      }
    }
  }

  Map<String, dynamic> _normalizeOkpData(Map<String, dynamic> item) {
    // 1. Parse Anggota List (By Name By Address)
    List<Map<String, dynamic>> parsedMembers = [];
    if (item['anggota_list'] != null) {
      if (item['anggota_list'] is List) {
        parsedMembers = (item['anggota_list'] as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
      } else if (item['anggota_list'] is String && (item['anggota_list'] as String).isNotEmpty) {
        try {
          final decoded = jsonDecode(item['anggota_list'] as String);
          if (decoded is List) {
            parsedMembers = decoded
                .map((e) => Map<String, dynamic>.from(e as Map))
                .toList();
          }
        } catch (_) {}
      }
    }

    final int idNum = item['id'] is int
        ? item['id'] as int
        : int.tryParse(item['id']?.toString() ?? '1') ?? 1;

    // Fallback: sertakan ketua & pengurus jika daftar anggota belum ada
    if (parsedMembers.isEmpty &&
        (item['nama_ketua'] != null && (item['nama_ketua'] as String).isNotEmpty)) {
      parsedMembers.add({
        'nama': item['nama_ketua'],
        'nik': '3204${(100000000000 + idNum).toString().substring(1, 13)}',
        'jabatan': 'Ketua Umum',
        'gender': 'L',
        'usia': 29,
        'alamat': item['alamat_sekretariat'] ?? 'Kecamatan ${item['kecamatan'] ?? 'Soreang'}',
        'kecamatan': item['kecamatan'] ?? 'Soreang',
        'telepon': item['telepon'] ?? '',
      });
      if (item['nama_sekretaris'] != null && (item['nama_sekretaris'] as String).isNotEmpty) {
        parsedMembers.add({
          'nama': item['nama_sekretaris'],
          'nik': '3204${(200000000000 + idNum).toString().substring(1, 13)}',
          'jabatan': 'Sekretaris',
          'gender': 'L',
          'usia': 27,
          'alamat': item['alamat_sekretariat'] ?? 'Kecamatan ${item['kecamatan'] ?? 'Soreang'}',
          'kecamatan': item['kecamatan'] ?? 'Soreang',
          'telepon': item['telepon'] ?? '',
        });
      }
      if (item['nama_bendahara'] != null && (item['nama_bendahara'] as String).isNotEmpty) {
        parsedMembers.add({
          'nama': item['nama_bendahara'],
          'nik': '3204${(300000000000 + idNum).toString().substring(1, 13)}',
          'jabatan': 'Bendahara',
          'gender': 'P',
          'usia': 25,
          'alamat': item['alamat_sekretariat'] ?? 'Kecamatan ${item['kecamatan'] ?? 'Soreang'}',
          'kecamatan': item['kecamatan'] ?? 'Soreang',
          'telepon': item['telepon'] ?? '',
        });
      }
    }

    final countL = parsedMembers.where((m) => m['gender'] == 'L').length;
    final countP = parsedMembers.where((m) => m['gender'] == 'P').length;
    final int totalAnggota = parsedMembers.isNotEmpty
        ? parsedMembers.length
        : ((item['jumlah_anggota'] as int?) ?? 10);

    final int anggotaLaki = countL > 0 ? countL : (totalAnggota * 0.6).round();
    final int anggotaPerempuan = countP > 0 ? countP : (totalAnggota - anggotaLaki);

    final String docSK = (item['dokumen_sk'] as String?) ?? '';
    final int rawHealth = (item['health_score'] as int?) ?? 80;

    return {
      'id_okp': idNum,
      'nama_okp': item['nama_okp'] ?? 'Organisasi Kepemudaan',
      'singkatan': item['singkatan'] ?? 'OKP',
      'kategori': item['kategori'] ?? 'Kepemudaan',
      'tahun_berdiri': (item['tahun_berdiri'] as int?) ?? 2020,
      'alamat_sekretariat': item['alamat_sekretariat'] ?? 'Kabupaten Bandung',
      'kecamatan': item['kecamatan'] ?? 'Soreang',
      'kelurahan_desa': item['kelurahan_desa'] ?? '-',
      'email': item['email'] ?? '-',
      'telepon': item['telepon'] ?? '-',
      'website': item['website'] ?? '-',
      'status_aktif': item['status_aktif'] ?? 'Ya',
      'status_verifikasi':
          item['status_aktif'] == 'Ya' ? 'Terverifikasi' : 'Belum Verifikasi',
      'catatan_verifikator':
          item['catatan_verifikator'] ?? 'Tercatat di Bidang Kepemudaan Dispora',

      // Legalitas SK & Kemenkumham
      'nomor_sk': item['nomor_sk'] ?? 'SK/DISPORA/2026',
      'tanggal_sk': item['tanggal_sk'] ?? '01 Januari 2026',
      'penerbit_sk': item['penerbit_sk'] ?? 'Kemenkumham RI / Dispora',
      'nomor_akta': item['nomor_akta'] ?? 'ACT-DISPORA-2026',
      'npwp': item['npwp'] ?? '01.234.567.8-404.000',
      'rekening_organisasi': item['rekening_organisasi'] ?? '-',
      'nama_bank': item['nama_bank'] ?? 'BJB',
      'masa_berlaku_pengurus': item['masa_berlaku_pengurus'] ?? '2024 - 2027',
      'dokumen_sk': docSK.isNotEmpty ? docSK : 'sk_legalitas_resmi.pdf',
      'dokumen_ad_art': item['dokumen_ad_art'] ?? 'ad_art_organisasi.pdf',

      // Kepengurusan
      'nama_ketua': item['nama_ketua'] ?? '-',
      'nama_sekretaris': item['nama_sekretaris'] ?? '-',
      'nama_bendahara': item['nama_bendahara'] ?? '-',
      'no_hp_ketua': item['telepon'] ?? '-',
      'pendidikan_ketua': item['pendidikan_ketua'] ?? 'S1 Sarjana',
      'pekerjaan_ketua': item['pekerjaan_ketua'] ?? 'Tokoh Pemuda / Wirausaha',
      'jumlah_pengurus': (item['jumlah_pengurus'] as int?) ??
          (parsedMembers.isNotEmpty ? parsedMembers.length : 25),

      // Keanggotaan By Name By Address
      'anggota_laki': anggotaLaki,
      'anggota_perempuan': anggotaPerempuan,
      'usia_16_20': (totalAnggota * 0.25).round(),
      'usia_21_25': (totalAnggota * 0.45).round(),
      'usia_26_30': (totalAnggota * 0.30).round(),
      'anggota_aktif': totalAnggota,
      'anggota_list': parsedMembers,

      // Health Score
      'health_legalitas': docSK.isNotEmpty ? 95 : ((item['health_legalitas'] as int?) ?? 85),
      'health_pengurus': (item['health_pengurus'] as int?) ?? 85,
      'health_kegiatan': (item['health_kegiatan'] as int?) ?? 80,
      'health_laporan': (item['health_laporan'] as int?) ?? 85,
      'health_anggota': (item['health_anggota'] as int?) ?? 80,
      'health_score': rawHealth,

      // Program & Pembinaan
      'kegiatan': item['kegiatan'] ?? [
        {
          'judul': 'Rapat Kerja & Konsolidasi Pengurus OKP',
          'tanggal': '15 Februari 2026',
          'lokasi': 'Gedung Ormas Soreang',
          'sumber_dana': 'Dispora',
          'anggaran': 15000000,
          'output': 'Tersusunnya Rencana Kerja 2026'
        }
      ],
      'pernah_pelatihan': item['pernah_pelatihan'] ?? 'Ya',
      'jenis_pelatihan': item['jenis_pelatihan'] ?? 'Manajemen Organisasi Kepemudaan',
      'tahun_pelatihan': 2025,
      'bantuan_diterima': item['bantuan_diterima'] ?? 'Ya',
      'nilai_bantuan': (item['nilai_bantuan'] as int?) ?? 20000000,
    };
  }

  // Calculate Organization Health Score
  int _calculateHealthScore(Map<String, dynamic> okp) =>
      OkpMockData.calculateHealthScore(okp);

  String _getHealthLabel(int score) => OkpMockData.getHealthLabel(score);

  Color _getHealthColor(int score) => OkpMockData.getHealthColor(score);

  // --- ACTIONS ---
  void _verifyOkp(int idOkp, String notes, bool isApprove) {
    setState(() {
      final index = _okpList.indexWhere((o) => o['id_okp'] == idOkp);
      if (index != -1) {
        if (isApprove) {
          _okpList[index]['status_verifikasi'] = 'Terverifikasi';
          _okpList[index]['status_aktif'] = 'Ya';
          _okpList[index]['catatan_verifikator'] = notes;
          // Upgrade health score elements due to validated legalities
          _okpList[index]['health_legalitas'] = 100;
          _okpList[index]['health_laporan'] = 90;
        } else {
          _okpList[index]['status_verifikasi'] = 'Perlu Pembinaan';
          _okpList[index]['status_aktif'] = 'Tidak';
          _okpList[index]['catatan_verifikator'] = notes;
          _okpList[index]['health_legalitas'] = 30;
        }
      }
    });
  }

  void _addActivity(int idOkp, Map<String, dynamic> newKeg) {
    setState(() {
      final index = _okpList.indexWhere((o) => o['id_okp'] == idOkp);
      if (index != -1) {
        final List<Map<String, dynamic>> currentKegs =
            List<Map<String, dynamic>>.from(_okpList[index]['kegiatan']);
        currentKegs.add(newKeg);
        _okpList[index]['kegiatan'] = currentKegs;

        // Boost health kegiatan score due to new programs
        int prevKegScore = _okpList[index]['health_kegiatan'] as int;
        _okpList[index]['health_kegiatan'] = (prevKegScore + 10).clamp(0, 100);
      }
    });
  }

  void _addCoaching(int idOkp, int tahun, String jenis, int bantuan) {
    setState(() {
      final index = _okpList.indexWhere((o) => o['id_okp'] == idOkp);
      if (index != -1) {
        _okpList[index]['pernah_pelatihan'] = 'Ya';
        _okpList[index]['jenis_pelatihan'] = jenis;
        _okpList[index]['tahun_pelatihan'] = tahun;
        if (bantuan > 0) {
          _okpList[index]['bantuan_diterima'] = 'Ya';
          _okpList[index]['nilai_bantuan'] =
              (_okpList[index]['nilai_bantuan'] as int) + bantuan;
        }

        // Boost health pengurus & laporan score due to training
        _okpList[index]['health_pengurus'] = 100;
        _okpList[index]['health_laporan'] =
            ((_okpList[index]['health_laporan'] as int) + 15).clamp(0, 100);
      }
    });
  }

  // --- STATS HELPER ---
  int get _totalOkpCount => 245; // Simulated general DB count
  int get _aktifOkpCount =>
      _okpList.where((o) => o['status_aktif'] == 'Ya').length + 195;
  int get _pendingOkpCount =>
      _okpList
          .where((o) => o['status_verifikasi'] == 'Belum Verifikasi')
          .length +
      45;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.screenBg,
      appBar: AppBar(
        title: Text(
          'DATABASE OKP DISPORA',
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
        actions: [
          IconButton(
            icon: _isLoadingLive
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.sync_rounded),
            tooltip: 'Sinkronisasi Data OKP Live',
            onPressed: _loadLiveOkpData,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadLiveOkpData,
        color: AppColors.primaryDark,
        child: Column(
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
                    'Sistem Informasi Manajemen Kepemudaan • Terhubung Live Supabase',
                    style: GoogleFonts.mulish(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            // Navigation Tab Selector (Pills)
            _buildTabSelector(),

            // Main Tab Body
            Expanded(
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                child: _buildActiveTabContent(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- TAB SELECTOR WIDGET ---
  Widget _buildTabSelector() {
    final tabs = [
      {'id': 'dashboard', 'label': 'Dashboard', 'icon': Icons.analytics},
      {'id': 'data', 'label': 'Data OKP', 'icon': Icons.business},
      {'id': 'verifikasi', 'label': 'Verifikasi', 'icon': Icons.verified_user},
      {'id': 'kegiatan', 'label': 'Kegiatan', 'icon': Icons.event_note},
      {'id': 'pembinaan', 'label': 'Pembinaan', 'icon': Icons.school},
      {'id': 'laporan', 'label': 'Laporan', 'icon': Icons.insert_drive_file},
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

  // --- ACTIVATE TAB ROUTER ---
  Widget _buildActiveTabContent() {
    switch (_activeTab) {
      case 'dashboard':
        return _buildDashboardTab();
      case 'data':
        return _buildDataTab();
      case 'verifikasi':
        return _buildVerifikasiTab();
      case 'kegiatan':
        return _buildKegiatanTab();
      case 'pembinaan':
        return _buildPembinaanTab();
      case 'laporan':
        return _buildLaporanTab();
      default:
        return const SizedBox();
    }
  }

  // ==========================================
  // 1. DASHBOARD TAB VIEW
  // ==========================================
  Widget _buildDashboardTab() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Stat Cards Grid (2x2)
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: [
              _buildStatCard(
                'Total OKP',
                '$_totalOkpCount',
                'Organisasi Terdaftar',
                Icons.business,
                Colors.indigo,
              ),
              _buildStatCard(
                'OKP Aktif',
                '$_aktifOkpCount',
                'Status Diverifikasi',
                Icons.check_circle,
                Colors.green,
              ),
              _buildStatCard(
                'Belum Verifikasi',
                '$_pendingOkpCount',
                'Menunggu Validasi',
                Icons.hourglass_empty,
                Colors.red,
              ),
              _buildStatCard(
                'Total Anggota',
                '12.450',
                'Pemuda Terdata',
                Icons.people,
                Colors.blue,
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Sebaran per Kecamatan Chart
          _buildDashboardCard(
            title: 'Grafik OKP per Kecamatan',
            icon: Icons.map,
            child: Column(
              children: [
                _buildBarRow('Kec. Soreang', 48, 50, Colors.teal),
                const SizedBox(height: 8),
                _buildBarRow('Kec. Majalaya', 32, 50, Colors.teal),
                const SizedBox(height: 8),
                _buildBarRow('Kec. Baleendah', 28, 50, Colors.teal),
                const SizedBox(height: 8),
                _buildBarRow('Kec. Ciwidey', 20, 50, Colors.teal),
                const SizedBox(height: 8),
                _buildBarRow('Kec. Rancaekek', 18, 50, Colors.teal),
                const SizedBox(height: 8),
                _buildBarRow('Kecamatan Lainnya', 99, 100, Colors.grey),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Bidang Organisasi Distribution
          _buildDashboardCard(
            title: 'Grafik Bidang Organisasi',
            icon: Icons.donut_large,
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
                          flex: 35,
                          child: Container(color: Colors.green),
                        ),
                        Expanded(
                          flex: 25,
                          child: Container(color: Colors.indigo),
                        ),
                        Expanded(
                          flex: 15,
                          child: Container(color: Colors.amber),
                        ),
                        Expanded(
                          flex: 15,
                          child: Container(color: Colors.blue),
                        ),
                        Expanded(
                          flex: 10,
                          child: Container(color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                // Legend
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildLegendItem('Sosial (35%)', Colors.green),
                    _buildLegendItem('Keagamaan (25%)', Colors.indigo),
                    _buildLegendItem('Mahasiswa (15%)', Colors.amber),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildLegendItem('Olahraga (15%)', Colors.blue),
                    _buildLegendItem('Lainnya (10%)', Colors.grey),
                    const SizedBox(width: 80), // spacer
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Indikator Kunci Kepala Dispora
          _buildDashboardCard(
            title: 'Indikator Penting Kepala Dispora',
            icon: Icons.star_border,
            child: Column(
              children: [
                _buildIndicatorRow(
                  'OKP Aktif & Terverifikasi',
                  '80.8%',
                  'Target 90%',
                  Colors.green,
                ),
                const Divider(),
                _buildIndicatorRow(
                  'Dokumen Legalitas Lengkap',
                  '198 OKP',
                  'Total 245 OKP',
                  Colors.blue,
                ),
                const Divider(),
                _buildIndicatorRow(
                  'Kecamatan dengan OKP Terbanyak',
                  'Soreang',
                  '48 Organisasi',
                  Colors.orange,
                ),
                const Divider(),
                _buildIndicatorRow(
                  'Rata-rata Usia Anggota Terdata',
                  '21 - 25 Thn',
                  'Masa Pemuda Produktif',
                  Colors.purple,
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Skor Kesehatan Organisasi (Rekomendasi Skema Scoring)
          _buildDashboardCard(
            title: 'Skor Kesehatan Organisasi',
            icon: Icons.favorite_border,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Skema pembobotan skor kelayakan pembinaan:',
                  style: GoogleFonts.mulish(
                    fontSize: 12,
                    color: Colors.grey.shade700,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                _buildWeightRow('Legalitas Dokumen Resmi', '30%', Colors.teal),
                _buildWeightRow(
                  'Keaktifan Pengurus Terdata',
                  '20%',
                  Colors.indigo,
                ),
                _buildWeightRow(
                  'Pelaksanaan Kegiatan Tahunan',
                  '25%',
                  Colors.purple,
                ),
                _buildWeightRow(
                  'Pelaporan Administrasi Bulanan',
                  '15%',
                  Colors.orange,
                ),
                _buildWeightRow('Rasio Keanggotaan Aktif', '10%', Colors.pink),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.shade100),
                  ),
                  child: Text(
                    'Catatan: Skor digunakan oleh Kepala Dispora untuk dasar pemberian hibah, bantuan sosial, rekomendasi pelatihan, dan verifikasi status aktif OKP.',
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
                  fontSize: 18,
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
          width: 100,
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
          width: 40,
          child: Text(
            '$value',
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
            color: Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildIndicatorRow(
    String title,
    String value,
    String subtitle,
    Color color,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.mulish(
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
                color: Colors.black87,
              ),
            ),
            Text(
              subtitle,
              style: GoogleFonts.mulish(fontSize: 9.5, color: Colors.grey),
            ),
          ],
        ),
        Text(
          value,
          style: GoogleFonts.mulish(
            fontSize: 14,
            fontWeight: FontWeight.w900,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildWeightRow(String component, String weight, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.check_circle, color: color.withValues(alpha: 0.7), size: 14),
              const SizedBox(width: 6),
              Text(
                component,
                style: GoogleFonts.mulish(
                  fontSize: 11.5,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          Text(
            weight,
            style: GoogleFonts.mulish(
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================
  // 2. DATA OKP TAB VIEW
  // ==========================================
  Widget _buildDataTab() {
    // Search + Filter Logic
    final filteredList = _okpList.where((okp) {
      final matchesSearch =
          okp['nama_okp'].toString().toLowerCase().contains(
            _searchQuery.toLowerCase(),
          ) ||
          okp['singkatan'].toString().toLowerCase().contains(
            _searchQuery.toLowerCase(),
          );

      final matchesKecamatan =
          _filterKecamatan == 'Semua' || okp['kecamatan'] == _filterKecamatan;
      final matchesKategori =
          _filterKategori == 'Semua' || okp['kategori'] == _filterKategori;

      final String activeStatusStr = okp['status_aktif'] == 'Ya'
          ? 'Aktif'
          : 'Belum Verifikasi';
      final matchesStatus =
          _filterStatus == 'Semua' || activeStatusStr == _filterStatus;

      return matchesSearch &&
          matchesKecamatan &&
          matchesKategori &&
          matchesStatus;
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
              hintText: 'Cari Organisasi Kepemudaan...',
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

          // Filters row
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
                  'Bidang',
                  _filterKategori,
                  [
                    'Semua',
                    'Kepemudaan',
                    'Mahasiswa',
                    'Keagamaan',
                    'Sosial',
                    'Olahraga',
                  ],
                  (val) {
                    setState(() => _filterKategori = val!);
                  },
                ),
                const SizedBox(width: 8),
                _buildFilterDropdown(
                  'Status',
                  _filterStatus,
                  ['Semua', 'Aktif', 'Belum Verifikasi'],
                  (val) {
                    setState(() => _filterStatus = val!);
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // List Count
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Menampilkan ${filteredList.length} Organisasi',
                style: GoogleFonts.mulish(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Cards list
          filteredList.isEmpty
              ? _buildEmptyState('Organisasi tidak ditemukan')
              : ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredList.length,
                  itemBuilder: (context, index) {
                    final okp = filteredList[index];
                    final healthScore = _calculateHealthScore(okp);
                    final healthLabel = _getHealthLabel(healthScore);
                    final healthColor = _getHealthColor(healthScore);
                    final isAktif = okp['status_aktif'] == 'Ya';

                    return Card(
                      color: Colors.white,
                      surfaceTintColor: Colors.white,
                      margin: const EdgeInsets.only(bottom: 10),
                      elevation: 1,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: InkWell(
                        onTap: () => _showOkpDetailsBottomSheet(context, okp),
                        borderRadius: BorderRadius.circular(14),
                        child: Padding(
                          padding: const EdgeInsets.all(14.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Top line: singkatan, status, category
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
                                          color: isAktif
                                              ? Colors.green.shade50
                                              : Colors.red.shade50,
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: Text(
                                          isAktif
                                              ? 'Aktif'
                                              : 'Menunggu Verifikasi',
                                          style: GoogleFonts.mulish(
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                            color: isAktif
                                                ? Colors.green.shade700
                                                : Colors.red.shade700,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.blue.shade50,
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: Text(
                                          okp['kategori'],
                                          style: GoogleFonts.mulish(
                                            fontSize: 9,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.blue.shade700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  // Health Rating
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: healthColor.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      'Skor: $healthScore ($healthLabel)',
                                      style: GoogleFonts.mulish(
                                        fontSize: 9,
                                        fontWeight: FontWeight.bold,
                                        color: healthColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),

                              // Name
                              Text(
                                okp['nama_okp'],
                                style: GoogleFonts.mulish(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                              Text(
                                'Akronim: ${okp['singkatan']}  |  Tahun Berdiri: ${okp['tahun_berdiri']}',
                                style: GoogleFonts.mulish(
                                  fontSize: 10.5,
                                  color: Colors.grey.shade600,
                                ),
                              ),

                              const Divider(height: 18),

                              // Bottom info: Ketua, Anggota
                              Row(
                                children: [
                                  Expanded(
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.person,
                                          size: 14,
                                          color: Colors.grey.shade500,
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            'Ketua: ${okp['nama_ketua']}',
                                            style: GoogleFonts.mulish(
                                              fontSize: 11,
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
                                        Icons.groups,
                                        size: 14,
                                        color: Colors.grey.shade500,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        'Anggota: ${okp['anggota_laki'] + okp['anggota_perempuan']} jiwa',
                                        style: GoogleFonts.mulish(
                                          fontSize: 11,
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
  // 3. VERIFIKASI TAB VIEW
  // ==========================================
  Widget _buildVerifikasiTab() {
    final pendingOkp = _okpList
        .where((o) => o['status_verifikasi'] == 'Belum Verifikasi')
        .toList();

    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.amber.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.amber.shade100),
            ),
            child: Row(
              children: [
                const Icon(Icons.info_outline, color: Colors.amber, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pemeriksaan Legalitas OKP',
                        style: GoogleFonts.mulish(
                          fontSize: 12.5,
                          fontWeight: FontWeight.bold,
                          color: Colors.amber.shade900,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Terdapat ${pendingOkp.length} pendaftaran data OKP baru/pembaruan berkas SK kepengurusan yang memerlukan persetujuan petugas verifikator Dispora.',
                        style: GoogleFonts.mulish(
                          fontSize: 11,
                          color: Colors.amber.shade900,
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

          Text(
            'Daftar Antrean Verifikasi Dokumen',
            style: GoogleFonts.mulish(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: 8),

          pendingOkp.isEmpty
              ? _buildEmptyState(
                  'Tidak ada antrean verifikasi saat ini. Semua data OKP terverifikasi bersih!',
                )
              : ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: pendingOkp.length,
                  itemBuilder: (context, index) {
                    final okp = pendingOkp[index];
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
                                Text(
                                  'ID OKP: #${okp['id_okp']}',
                                  style: GoogleFonts.mulish(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.grey,
                                  ),
                                ),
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
                                    'Pemberitahuan Baru',
                                    style: GoogleFonts.mulish(
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.orange.shade800,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              okp['nama_okp'],
                              style: GoogleFonts.mulish(
                                fontSize: 14,
                                fontWeight: FontWeight.w900,
                                color: AppColors.primaryDark,
                              ),
                            ),
                            Text(
                              'Bidang: ${okp['kategori']}  |  Alamat: ${okp['alamat_sekretariat']}',
                              style: GoogleFonts.mulish(
                                fontSize: 10.5,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const Divider(height: 18),

                            // Checklist berkas
                            Wrap(
                              spacing: 12,
                              runSpacing: 6,
                              children: [
                                _buildDocBadge(
                                  'PDF SK',
                                  okp['dokumen_sk'] != null,
                                ),
                                _buildDocBadge(
                                  'PDF AD/ART',
                                  okp['dokumen_ad_art'] != null,
                                ),
                                _buildDocBadge('NPWP', okp['npwp'] != null),
                              ],
                            ),
                            const SizedBox(height: 12),

                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () =>
                                        _showDocumentInspectionDialog(
                                          context,
                                          okp,
                                        ),
                                    style: OutlinedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 10,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      side: const BorderSide(
                                        color: AppColors.gradientStart,
                                      ),
                                    ),
                                    child: Text(
                                      'Periksa Berkas',
                                      style: GoogleFonts.mulish(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.gradientStart,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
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

  Widget _buildDocBadge(String label, bool isAvailable) {
    return Row(
      children: [
        Icon(
          isAvailable ? Icons.check_circle : Icons.cancel,
          color: isAvailable ? Colors.green : Colors.red,
          size: 14,
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: GoogleFonts.mulish(
            fontSize: 10.5,
            color: Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // ==========================================
  // 4. KEGIATAN TAB VIEW
  // ==========================================
  Widget _buildKegiatanTab() {
    // Gather all activities
    List<Map<String, dynamic>> allKegiatan = [];
    for (var okp in _okpList) {
      if (okp['kegiatan'] != null) {
        for (var keg in okp['kegiatan']) {
          allKegiatan.add({
            'id_okp': okp['id_okp'],
            'nama_okp': okp['nama_okp'],
            'singkatan': okp['singkatan'],
            'nama_kegiatan': keg['nama_kegiatan'],
            'tanggal_kegiatan': keg['tanggal_kegiatan'],
            'lokasi': keg['lokasi'],
            'jumlah_peserta': keg['jumlah_peserta'],
            'sumber_dana': keg['sumber_dana'],
            'anggaran': keg['anggaran'],
            'dokumentasi': keg['dokumentasi'],
            'laporan': keg['laporan'],
          });
        }
      }
    }

    final filteredKegiatan = allKegiatan.where((keg) {
      return _filterDana == 'Semua' || keg['sumber_dana'] == _filterDana;
    }).toList();

    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Laporan Aktivitas Kegiatan OKP',
                style: GoogleFonts.mulish(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDark,
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => _showAddActivityDialog(context),
                icon: const Icon(Icons.add, size: 16, color: Colors.white),
                label: Text(
                  'Tambah',
                  style: GoogleFonts.mulish(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.gradientStart,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Filters for Kegiatan
          Row(
            children: [
              _buildFilterDropdown(
                'Sumber Dana',
                _filterDana,
                ['Semua', 'Dispora', 'Mandiri', 'Sponsor'],
                (val) {
                  setState(() => _filterDana = val!);
                },
              ),
            ],
          ),
          const SizedBox(height: 12),

          filteredKegiatan.isEmpty
              ? _buildEmptyState('Belum ada laporan kegiatan terdaftar')
              : ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredKegiatan.length,
                  itemBuilder: (context, index) {
                    final keg = filteredKegiatan[index];
                    final danaColor = keg['sumber_dana'] == 'Dispora'
                        ? Colors.blue.shade700
                        : keg['sumber_dana'] == 'Mandiri'
                        ? Colors.purple.shade700
                        : Colors.orange.shade800;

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
                                Text(
                                  keg['singkatan'],
                                  style: GoogleFonts.mulish(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.primaryDark,
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: danaColor.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    'Dana: ${keg['sumber_dana']}',
                                    style: GoogleFonts.mulish(
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      color: danaColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              keg['nama_kegiatan'],
                              style: GoogleFonts.mulish(
                                fontSize: 13.5,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.calendar_today,
                                  size: 12,
                                  color: Colors.grey.shade500,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  keg['tanggal_kegiatan'],
                                  style: GoogleFonts.mulish(
                                    fontSize: 10.5,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Icon(
                                  Icons.location_on,
                                  size: 12,
                                  color: Colors.grey.shade500,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  keg['lokasi'],
                                  style: GoogleFonts.mulish(
                                    fontSize: 10.5,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.monetization_on,
                                      size: 14,
                                      color: Colors.grey.shade600,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Anggaran: Rp. ${_formatNominal(keg['anggaran'])}',
                                      style: GoogleFonts.mulish(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.black87,
                                      ),
                                    ),
                                  ],
                                ),
                                Text(
                                  '${keg['jumlah_peserta']} Peserta',
                                  style: GoogleFonts.mulish(
                                    fontSize: 11,
                                    color: Colors.grey.shade600,
                                  ),
                                ),
                              ],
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
  // 5. PEMBINAAN TAB VIEW
  // ==========================================
  Widget _buildPembinaanTab() {
    // Total aid Dispora calculation
    int totalAid = 0;
    int trainingCount = 0;
    for (var okp in _okpList) {
      totalAid += (okp['nilai_bantuan'] as int);
      if (okp['pernah_pelatihan'] == 'Ya') {
        trainingCount++;
      }
    }

    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row totals cards
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade100),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Hibah Bantuan',
                        style: GoogleFonts.mulish(
                          fontSize: 10,
                          color: Colors.grey,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Rp. ${_formatNominal(totalAid)}',
                        style: GoogleFonts.mulish(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.teal.shade800,
                        ),
                      ),
                      Text(
                        'Anggaran Tahun 2026',
                        style: GoogleFonts.mulish(
                          fontSize: 8,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade100),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'OKP Pernah Pelatihan',
                        style: GoogleFonts.mulish(
                          fontSize: 10,
                          color: Colors.grey,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$trainingCount / ${_okpList.length} Organisasi',
                        style: GoogleFonts.mulish(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo.shade800,
                        ),
                      ),
                      Text(
                        'Inkubasi & Kepemimpinan',
                        style: GoogleFonts.mulish(
                          fontSize: 8,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Data Pembinaan & Bantuan Dispora',
                  style: GoogleFonts.mulish(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primaryDark,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: () => _showAddCoachingDialog(context),
                icon: const Icon(Icons.add, size: 14, color: Colors.white),
                label: Text(
                  'Bina',
                  style: GoogleFonts.mulish(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryDark,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _okpList.length,
            itemBuilder: (context, index) {
              final okp = _okpList[index];
              final hasAid = (okp['nilai_bantuan'] as int) > 0;
              final hasTraining = okp['pernah_pelatihan'] == 'Ya';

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
                          Expanded(
                            child: Text(
                              okp['nama_okp'],
                              style: GoogleFonts.mulish(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                color: AppColors.primaryDark,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: hasAid
                                  ? Colors.teal.shade50
                                  : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              hasAid ? 'Penerima Bantuan' : 'Non-Bantuan',
                              style: GoogleFonts.mulish(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: hasAid
                                    ? Colors.teal.shade800
                                    : Colors.grey.shade600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 16),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Status Pelatihan:',
                            style: GoogleFonts.mulish(
                              fontSize: 11,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              hasTraining
                                  ? okp['jenis_pelatihan']
                                  : 'Belum Pernah Pelatihan',
                              textAlign: TextAlign.end,
                              style: GoogleFonts.mulish(
                                fontSize: 11.5,
                                fontWeight: FontWeight.bold,
                                color: hasTraining
                                    ? Colors.indigo.shade800
                                    : Colors.red.shade700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Nominal Bantuan Hibah:',
                            style: GoogleFonts.mulish(
                              fontSize: 11,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          Text(
                            hasAid
                                ? 'Rp. ${_formatNominal(okp['nilai_bantuan'])}'
                                : '-',
                            style: GoogleFonts.mulish(
                              fontSize: 12,
                              fontWeight: FontWeight.w900,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),

                      if (hasTraining) ...[
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Tahun Pembinaan:',
                              style: GoogleFonts.mulish(
                                fontSize: 11,
                                color: Colors.grey.shade600,
                              ),
                            ),
                            Text(
                              '${okp['tahun_pelatihan']}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.black87,
                                fontFamily: 'monospace',
                              ),
                            ),
                          ],
                        ),
                      ],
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
  // 6. LAPORAN TAB VIEW (EXPORT)
  // ==========================================
  Widget _buildLaporanTab() {
    final reports = [
      {
        'title': 'Rekapitulasi OKP per Kecamatan',
        'desc':
            'Laporan distribusi sebaran total OKP aktif, alamat sekretariat, dan legalitas berdasar kec/kel.',
        'type': 'PDF / CSV',
      },
      {
        'title': 'Rekapitulasi Anggota Pemuda',
        'desc':
            'Data statistik pengurus dan anggota OKP berdasar klasifikasi usia (16-30 tahun) dan jenis kelamin.',
        'type': 'PDF / Excel',
      },
      {
        'title': 'Rekapitulasi Laporan Kegiatan',
        'desc':
            'Histori program kerja OKP yang telah disetujui beserta laporan pertanggungjawaban dana diserap.',
        'type': 'PDF',
      },
      {
        'title': 'Rekapitulasi Bantuan & Pembinaan',
        'desc':
            'Catatan dana hibah pembinaan Dispora Kabupaten Bandung yang telah dialokasikan ke masing-masing OKP.',
        'type': 'PDF / Excel',
      },
    ];

    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue.shade50,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.blue.shade100),
            ),
            child: Text(
              'Petunjuk: Menu ini digunakan untuk mengekspor data komprehensif ke format eksternal untuk bahan rapat dinas, evaluasi tahunan, maupun pengarsipan fisik Dispora.',
              style: GoogleFonts.mulish(
                fontSize: 11.5,
                color: Colors.blue.shade900,
                height: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 16),

          Text(
            'Dokumen Laporan Siap Unduh',
            style: GoogleFonts.mulish(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryDark,
            ),
          ),
          const SizedBox(height: 8),

          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: reports.length,
            itemBuilder: (context, index) {
              final rep = reports[index];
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
                          Expanded(
                            child: Text(
                              rep['title']!,
                              style: GoogleFonts.mulish(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                color: AppColors.primaryDark,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              rep['type']!,
                              style: GoogleFonts.mulish(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey.shade800,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        rep['desc']!,
                        style: GoogleFonts.mulish(
                          fontSize: 11,
                          color: Colors.grey.shade600,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _simulateReportDownload(
                                context,
                                rep['title']!,
                              ),
                              icon: const Icon(
                                Icons.download,
                                size: 14,
                                color: Colors.white,
                              ),
                              label: Text(
                                'Unduh Berkas Laporan',
                                style: GoogleFonts.mulish(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.gradientStart,
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),
                        ],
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
  // SIMULATION DIALOGS & BOTTOM SHEETS
  // ==========================================

  // 1. REPORT DOWNLOAD SIMULATION
  void _simulateReportDownload(BuildContext context, String reportTitle) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        return _DownloadDialog(reportTitle: reportTitle);
      },
    );
  }

  // 2. DETAILED OKP DETAILS BOTTOM SHEET
  void _showOkpDetailsBottomSheet(
    BuildContext context,
    Map<String, dynamic> okp,
  ) {
    final healthScore = _calculateHealthScore(okp);
    final healthLabel = _getHealthLabel(healthScore);
    final healthColor = _getHealthColor(healthScore);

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

              // Sticky Header in sheet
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
                            okp['nama_okp'],
                            style: GoogleFonts.mulish(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: AppColors.primaryDark,
                            ),
                          ),
                          Text(
                            'Kecamatan: ${okp['kecamatan']}  |  Berdiri: ${okp['tahun_berdiri']}',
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

              // Scrollable Sheet Details Content
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Health scorecard
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: healthColor.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: healthColor.withValues(alpha: 0.15),
                          ),
                        ),
                        child: Row(
                          children: [
                            // Score Circle
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: healthColor,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: healthColor.withValues(alpha: 0.3),
                                    blurRadius: 6,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '$healthScore',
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
                                    'Kesehatan Organisasi: $healthLabel',
                                    style: GoogleFonts.mulish(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: healthColor,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Berdasarkan verifikasi administrasi berkas legalitas, rasio kepengurusan, kegiatan, dan pelaporan.',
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

                      // Breakdown Score components
                      _buildDetailSectionHeader(
                        'Rincian Komponen Skor Kesehatan',
                      ),
                      const SizedBox(height: 8),
                      _buildScoreBreakdownBar(
                        'Legalitas Dokumen (30%)',
                        okp['health_legalitas'] as int,
                        Colors.teal,
                      ),
                      const SizedBox(height: 8),
                      _buildScoreBreakdownBar(
                        'Keaktifan Pengurus (20%)',
                        okp['health_pengurus'] as int,
                        Colors.indigo,
                      ),
                      const SizedBox(height: 8),
                      _buildScoreBreakdownBar(
                        'Kegiatan Tahunan (25%)',
                        okp['health_kegiatan'] as int,
                        Colors.purple,
                      ),
                      const SizedBox(height: 8),
                      _buildScoreBreakdownBar(
                        'Pelaporan Administrasi (15%)',
                        okp['health_laporan'] as int,
                        Colors.orange,
                      ),
                      const SizedBox(height: 8),
                      _buildScoreBreakdownBar(
                        'Rasio Anggota Aktif (10%)',
                        okp['health_anggota'] as int,
                        Colors.pink,
                      ),

                      const SizedBox(height: 24),

                      // 1. DATA MASTER ORGANISASI
                      _buildDetailSectionHeader('1. Data Master Organisasi'),
                      _buildDataFieldRow('ID OKP', '#${okp['id_okp']}'),
                      _buildDataFieldRow('Nama Organisasi', okp['nama_okp']),
                      _buildDataFieldRow(
                        'Singkatan / Akronim',
                        okp['singkatan'],
                      ),
                      _buildDataFieldRow('Kategori Bidang', okp['kategori']),
                      _buildDataFieldRow(
                        'Tahun Berdiri',
                        '${okp['tahun_berdiri']}',
                      ),
                      _buildDataFieldRow(
                        'Alamat Sekretariat',
                        okp['alamat_sekretariat'],
                      ),
                      _buildDataFieldRow('Kecamatan', okp['kecamatan']),
                      _buildDataFieldRow(
                        'Kelurahan / Desa',
                        okp['kelurahan_desa'],
                      ),
                      _buildDataFieldRow('Email Resmi', okp['email']),
                      _buildDataFieldRow('Nomor Telepon', okp['telepon']),
                      _buildDataFieldRow(
                        'Website Resmi',
                        okp['website'] ?? '-',
                      ),
                      _buildDataFieldRow(
                        'Status Keaktifan',
                        okp['status_aktif'] == 'Ya' ? 'Aktif' : 'Non-Aktif',
                      ),

                      const SizedBox(height: 20),

                      // 2. DATA LEGALITAS
                      _buildDetailSectionHeader(
                        '2. Data Legalitas & Perizinan',
                      ),
                      _buildDataFieldRow(
                        'Nomor SK Pengesahan',
                        okp['nomor_sk'] ?? '-',
                      ),
                      _buildDataFieldRow(
                        'Tanggal SK',
                        okp['tanggal_sk'] ?? '-',
                      ),
                      _buildDataFieldRow(
                        'Instansi Penerbit SK',
                        okp['penerbit_sk'] ?? '-',
                      ),
                      _buildDataFieldRow(
                        'Nomor Akta Notaris',
                        okp['nomor_akta'] ?? '-',
                      ),
                      _buildDataFieldRow(
                        'Nomor NPWP Organisasi',
                        okp['npwp'] ?? '-',
                      ),
                      _buildDataFieldRow(
                        'Nomor Rekening Binaan',
                        okp['rekening_organisasi'] ?? '-',
                      ),
                      _buildDataFieldRow(
                        'Nama Bank Rekening',
                        okp['nama_bank'] ?? '-',
                      ),
                      _buildDataFieldRow(
                        'Masa Berlaku Pengurus',
                        okp['masa_berlaku_pengurus'] ?? '-',
                      ),
                      _buildPdfDownloadMockRow(
                        'Unduh SK Pengesahan',
                        okp['dokumen_sk'] ?? '',
                      ),
                      _buildPdfDownloadMockRow(
                        'Unduh Dokumen AD / ART',
                        okp['dokumen_ad_art'] ?? '',
                      ),

                      const SizedBox(height: 20),

                      // 3. DATA KEPENGURUSAN
                      _buildDetailSectionHeader('3. Data Kepengurusan Inti'),
                      _buildDataFieldRow('Nama Ketua Umum', okp['nama_ketua']),
                      _buildDataFieldRow(
                        'Nama Sekretaris Jenderal',
                        okp['nama_sekretaris'],
                      ),
                      _buildDataFieldRow(
                        'Nama Bendahara Umum',
                        okp['nama_bendahara'],
                      ),
                      _buildDataFieldRow(
                        'Nomor Kontak Ketua',
                        okp['no_hp_ketua'],
                      ),
                      _buildDataFieldRow(
                        'Pendidikan Terakhir Ketua',
                        okp['pendidikan_ketua'],
                      ),
                      _buildDataFieldRow(
                        'Pekerjaan Ketua',
                        okp['pekerjaan_ketua'],
                      ),
                      _buildDataFieldRow(
                        'Jumlah Pengurus Terdata',
                        '${okp['jumlah_pengurus']} pengurus',
                      ),

                      const SizedBox(height: 20),

                      // 4. DATA KEANGGOTAAN
                      _buildDetailSectionHeader('4. Data Keanggotaan Pemuda'),
                      _buildDataFieldRow(
                        'Anggota Laki-Laki',
                        '${okp['anggota_laki']} jiwa',
                      ),
                      _buildDataFieldRow(
                        'Anggota Perempuan',
                        '${okp['anggota_perempuan']} jiwa',
                      ),
                      _buildDataFieldRow(
                        'Total Keanggotaan',
                        '${okp['anggota_laki'] + okp['anggota_perempuan']} jiwa',
                      ),
                      _buildDataFieldRow(
                        'Klasifikasi Usia 16-20 Tahun',
                        '${okp['usia_16_20']} jiwa',
                      ),
                      _buildDataFieldRow(
                        'Klasifikasi Usia 21-25 Tahun',
                        '${okp['usia_21_25']} jiwa',
                      ),
                      _buildDataFieldRow(
                        'Klasifikasi Usia 26-30 Tahun',
                        '${okp['usia_26_30']} jiwa',
                      ),
                      _buildDataFieldRow(
                        'Jumlah Anggota Aktif Harian',
                        '${okp['anggota_aktif']} jiwa',
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            _showAnggotaListBottomSheet(context, okp);
                          },
                          icon: const Icon(
                            Icons.people,
                            size: 16,
                            color: Colors.white,
                          ),
                          label: Text(
                            'Lihat Detail Anggota (By Name By Address)',
                            style: GoogleFonts.mulish(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.gradientStart,
                            padding: const EdgeInsets.symmetric(vertical: 11),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            elevation: 0,
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // 5. DATA KEGIATAN
                      _buildDetailSectionHeader(
                        '5. Riwayat Program & Kegiatan',
                      ),
                      _buildKegiatanHistoryList(okp['kegiatan']),

                      const SizedBox(height: 20),

                      // 6. DATA PEMBINAAN DISPORA
                      _buildDetailSectionHeader('6. Catatan Pembinaan Dispora'),
                      _buildDataFieldRow(
                        'Pernah Pelatihan Dispora',
                        okp['pernah_pelatihan'],
                      ),
                      _buildDataFieldRow(
                        'Jenis Pelatihan Diikuti',
                        okp['jenis_pelatihan'],
                      ),
                      if (okp['pernah_pelatihan'] == 'Ya')
                        _buildDataFieldRow(
                          'Tahun Pelaksanaan Pelatihan',
                          '${okp['tahun_pelatihan']}',
                        ),
                      _buildDataFieldRow(
                        'Menerima Bantuan Sos/Hibah',
                        okp['bantuan_diterima'],
                      ),
                      if (okp['bantuan_diterima'] == 'Ya')
                        _buildDataFieldRow(
                          'Total Nilai Hibah Diterima',
                          'Rp. ${_formatNominal(okp['nilai_bantuan'])}',
                        ),
                      _buildDataFieldRow(
                        'Status Verifikasi Petugas',
                        okp['status_verifikasi'],
                      ),
                      _buildDataFieldRow(
                        'Catatan Tambahan Verifikator',
                        okp['catatan_verifikator'] ?? '-',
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

  // --- SECONDARY BOTTOM SHEET: ANGGOTA LIST BY NAME BY ADDRESS ---
  void _showAnggotaListBottomSheet(
    BuildContext context,
    Map<String, dynamic> okp,
  ) {
    final List<Map<String, dynamic>> allMembers =
        List<Map<String, dynamic>>.from(okp['anggota_list'] ?? []);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        String searchQuery = '';
        String genderFilter = 'Semua'; // 'Semua', 'L', 'P'

        return StatefulBuilder(
          builder: (context, setStateModal) {
            final filteredMembers = allMembers.where((m) {
              final matchesSearch =
                  m['nama'].toString().toLowerCase().contains(
                    searchQuery.toLowerCase(),
                  ) ||
                  m['alamat'].toString().toLowerCase().contains(
                    searchQuery.toLowerCase(),
                  );
              final matchesGender =
                  genderFilter == 'Semua' || m['gender'] == genderFilter;
              return matchesSearch && matchesGender;
            }).toList();

            final totalL = filteredMembers
                .where((m) => m['gender'] == 'L')
                .length;
            final totalP = filteredMembers
                .where((m) => m['gender'] == 'P')
                .length;

            return Container(
              height: MediaQuery.of(context).size.height * 0.85,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  // Drag indicator handle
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

                  // Header title
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 8.0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Daftar Anggota ${okp['singkatan']}',
                                style: GoogleFonts.mulish(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.primaryDark,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'By Name By Address - Dispora Kab. Bandung',
                                style: GoogleFonts.mulish(
                                  fontSize: 10.5,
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

                  // Search & Filter controls
                  Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      children: [
                        // Search bar
                        TextField(
                          onChanged: (val) {
                            setStateModal(() {
                              searchQuery = val;
                            });
                          },
                          style: GoogleFonts.mulish(fontSize: 12),
                          decoration: InputDecoration(
                            hintText: 'Cari anggota berdasarkan nama/alamat...',
                            hintStyle: GoogleFonts.mulish(fontSize: 11),
                            prefixIcon: const Icon(Icons.search, size: 18),
                            filled: true,
                            fillColor: Colors.grey.shade50,
                            contentPadding: const EdgeInsets.symmetric(
                              vertical: 8,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(
                                color: Colors.grey.shade200,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                              borderSide: BorderSide(
                                color: Colors.grey.shade200,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Gender filter pills
                        Row(
                          children: [
                            Text(
                              'Filter Gender:  ',
                              style: GoogleFonts.mulish(
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey.shade700,
                              ),
                            ),
                            ...['Semua', 'L', 'P'].map((genderOption) {
                              final isSelected = genderFilter == genderOption;
                              final label = genderOption == 'Semua'
                                  ? 'Semua'
                                  : (genderOption == 'L'
                                        ? 'Laki-laki (L)'
                                        : 'Perempuan (P)');

                              return Container(
                                margin: const EdgeInsets.only(right: 6),
                                child: InkWell(
                                  onTap: () {
                                    setStateModal(() {
                                      genderFilter = genderOption;
                                    });
                                  },
                                  borderRadius: BorderRadius.circular(14),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColors.primaryDark
                                          : Colors.grey.shade100,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(
                                        color: isSelected
                                            ? AppColors.primaryDark
                                            : Colors.grey.shade200,
                                      ),
                                    ),
                                    child: Text(
                                      label,
                                      style: GoogleFonts.mulish(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.bold,
                                        color: isSelected
                                            ? Colors.white
                                            : Colors.grey.shade700,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Stats overview card
                  Container(
                    width: double.infinity,
                    margin: const EdgeInsets.only(
                      left: 12,
                      right: 12,
                      bottom: 8,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue.shade100),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Menampilkan ${filteredMembers.length} Anggota',
                          style: GoogleFonts.mulish(
                            fontSize: 10.5,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade900,
                          ),
                        ),
                        Text(
                          'Laki-laki: $totalL  |  Perempuan: $totalP',
                          style: GoogleFonts.mulish(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue.shade900,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Scrollable members list
                  Expanded(
                    child: filteredMembers.isEmpty
                        ? Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 40),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.search_off,
                                    size: 40,
                                    color: Colors.grey.shade400,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Tidak ada anggota yang cocok dengan filter.',
                                    style: GoogleFonts.mulish(
                                      fontSize: 11.5,
                                      color: Colors.grey.shade500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        : ListView.builder(
                            physics: const BouncingScrollPhysics(),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            itemCount: filteredMembers.length,
                            itemBuilder: (context, idx) {
                              final m = filteredMembers[idx];
                              final isL = m['gender'] == 'L';

                              return Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.grey.shade200,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.01),
                                      blurRadius: 3,
                                      offset: const Offset(0, 1),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Row 1: Name & Gender Badge
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            m['nama'],
                                            style: GoogleFonts.mulish(
                                              fontSize: 12.5,
                                              fontWeight: FontWeight.w900,
                                              color: AppColors.primaryDark,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isL
                                                ? Colors.blue.shade50
                                                : Colors.pink.shade50,
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                            border: Border.all(
                                              color: isL
                                                  ? Colors.blue.shade100
                                                  : Colors.pink.shade100,
                                            ),
                                          ),
                                          child: Text(
                                            isL ? 'Laki-laki' : 'Perempuan',
                                            style: GoogleFonts.mulish(
                                              fontSize: 8.5,
                                              fontWeight: FontWeight.bold,
                                              color: isL
                                                  ? Colors.blue.shade700
                                                  : Colors.pink.shade700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),

                                    // Row 2: Jabatan & Usia
                                    Row(
                                      children: [
                                        // Jabatan badge
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.grey.shade100,
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.person,
                                                size: 10,
                                                color: Colors.grey.shade600,
                                              ),
                                              const SizedBox(width: 3),
                                              Text(
                                                m['jabatan'],
                                                style: GoogleFonts.mulish(
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.grey.shade700,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 8),

                                        // Usia badge
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.amber.shade50,
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.cake,
                                                size: 10,
                                                color: Colors.amber.shade800,
                                              ),
                                              const SizedBox(width: 3),
                                              Text(
                                                '${m['usia']} Thn',
                                                style: GoogleFonts.mulish(
                                                  fontSize: 9,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.amber.shade800,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),

                                    // Row 3: Address
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Icon(
                                          Icons.location_on,
                                          size: 12,
                                          color: Colors.grey.shade500,
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Text(
                                            m['alamat'],
                                            style: GoogleFonts.mulish(
                                              fontSize: 10,
                                              color: Colors.grey.shade600,
                                              height: 1.3,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (m['nik'] != null && (m['nik'].toString()).isNotEmpty) ...[
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.badge_outlined,
                                            size: 11,
                                            color: Colors.grey.shade500,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            'NIK: ${m['nik']}',
                                            style: GoogleFonts.mulish(
                                              fontSize: 9.5,
                                              color: Colors.grey.shade600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                    if (m['telepon'] != null && (m['telepon'].toString()).isNotEmpty) ...[
                                      const SizedBox(height: 3),
                                      Row(
                                        children: [
                                          Icon(
                                            Icons.phone_iphone,
                                            size: 11,
                                            color: Colors.teal.shade700,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            'Kontak: ${m['telepon']}',
                                            style: GoogleFonts.mulish(
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w600,
                                              color: Colors.teal.shade700,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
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

  Widget _buildPdfDownloadMockRow(String label, String fileName) {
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
            child: Row(
              children: [
                const Icon(Icons.picture_as_pdf, color: Colors.red, size: 14),
                const SizedBox(width: 4),
                Expanded(
                  child: InkWell(
                    onTap: () {
                      _showPdfMockViewer(fileName);
                    },
                    child: Text(
                      fileName,
                      style: GoogleFonts.mulish(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                        decoration: TextDecoration.underline,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showPdfMockViewer(String fileName) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              const Icon(Icons.picture_as_pdf, color: Colors.red, size: 24),
              const SizedBox(width: 8),
              Text(
                'Pratinjau Dokumen',
                style: GoogleFonts.mulish(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Pratinjau Dokumen Mockup:',
                style: GoogleFonts.mulish(fontSize: 11, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.description, color: Colors.grey),
                    const SizedBox(width: 8),
                    Text(
                      fileName,
                      style: GoogleFonts.mulish(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '[SIMULASI DOKUMEN PDF]\nSemua berkas diunggah menggunakan format enkripsi SSL dan tersimpan dengan aman pada Supabase Storage Dispora.',
                textAlign: TextAlign.center,
                style: GoogleFonts.mulish(
                  fontSize: 10,
                  color: Colors.grey.shade700,
                  fontStyle: FontStyle.italic,
                  height: 1.3,
                ),
              ),
            ],
          ),
          actions: [
            if (fileName.startsWith('http://') || fileName.startsWith('https://'))
              ElevatedButton.icon(
                onPressed: () async {
                  final uri = Uri.parse(fileName);
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  }
                },
                icon: const Icon(Icons.open_in_new, size: 14),
                label: const Text('Buka Dokumen Asli'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryDark,
                  foregroundColor: Colors.white,
                ),
              ),
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(
                'Tutup',
                style: GoogleFonts.mulish(
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryDark,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildKegiatanHistoryList(dynamic kegiatanList) {
    if (kegiatanList == null || (kegiatanList as List).isEmpty) {
      return Text(
        'Belum ada riwayat kegiatan terlapor.',
        style: GoogleFonts.mulish(
          fontSize: 11,
          fontStyle: FontStyle.italic,
          color: Colors.grey,
        ),
      );
    }

    final list = kegiatanList;
    return Column(
      children: list.map<Widget>((keg) {
        return Container(
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade100),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                keg['nama_kegiatan'],
                style: GoogleFonts.mulish(
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 2),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Tgl: ${keg['tanggal_kegiatan']} | Lokasi: ${keg['lokasi']}',
                    style: GoogleFonts.mulish(
                      fontSize: 9.5,
                      color: Colors.grey.shade600,
                    ),
                  ),
                  Text(
                    'Rp. ${_formatNominal(keg['anggaran'])}',
                    style: GoogleFonts.mulish(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.green.shade800,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // 3. DOCUMENT INSPECTION FOR VERIFICATION
  void _showDocumentInspectionDialog(
    BuildContext context,
    Map<String, dynamic> okp,
  ) {
    final notesController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Periksa Dokumen Legalitas',
                style: GoogleFonts.mulish(
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                okp['nama_okp'],
                style: GoogleFonts.mulish(
                  fontSize: 11.5,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInspectionFileRow(
                  '1. SK Pengesahan',
                  okp['dokumen_sk'] ?? '',
                ),
                _buildInspectionFileRow(
                  '2. AD / ART',
                  okp['dokumen_ad_art'] ?? '',
                ),
                _buildInspectionFileRow('3. Nomor NPWP', okp['npwp'] ?? ''),
                _buildInspectionFileRow(
                  '4. Akta Notaris',
                  okp['nomor_akta'] ?? '',
                ),
                const Divider(height: 24),

                Text(
                  'Catatan Hasil Pemeriksaan Verifikator:',
                  style: GoogleFonts.mulish(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey.shade800,
                  ),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: notesController,
                  maxLines: 3,
                  style: GoogleFonts.mulish(fontSize: 12),
                  decoration: InputDecoration(
                    hintText:
                        'Tulis rekomendasi perbaikan berkas atau persetujuan di sini...',
                    hintStyle: GoogleFonts.mulish(fontSize: 11),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.all(10),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                _verifyOkp(
                  okp['id_okp'],
                  notesController.text.isEmpty
                      ? 'Berkas ditolak karena ketidaksesuaian administrasi.'
                      : notesController.text,
                  false,
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Pendaftaran OKP ditolak & diarahkan untuk pembinaan!',
                    ),
                    backgroundColor: Colors.red,
                  ),
                );
              },
              child: Text(
                'Tolak & Bina',
                style: GoogleFonts.mulish(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                _verifyOkp(
                  okp['id_okp'],
                  notesController.text.isEmpty
                      ? 'Dokumen diverifikasi lengkap dan valid.'
                      : notesController.text,
                  true,
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Selamat! Organisasi berhasil diverifikasi aktif.',
                    ),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Setujui Data',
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
  }

  Widget _buildInspectionFileRow(String label, String file) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.mulish(fontSize: 11.5)),
          InkWell(
            onTap: () => _showPdfMockViewer(file),
            child: Row(
              children: [
                const Icon(Icons.remove_red_eye, size: 14, color: Colors.blue),
                const SizedBox(width: 4),
                Text(
                  'Buka File',
                  style: GoogleFonts.mulish(
                    fontSize: 11,
                    color: Colors.blue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 4. ADD NEW ACTIVITY MODAL
  void _showAddActivityDialog(BuildContext context) {
    final titleController = TextEditingController();
    final locationController = TextEditingController();
    final budgetController = TextEditingController();
    final countController = TextEditingController();
    int selectedOkpId = _okpList.first['id_okp'];
    String sourceDana = 'Mandiri';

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
                'Laporkan Kegiatan Baru',
                style: GoogleFonts.mulish(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Select OKP Dropdown
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Organisasi:',
                          style: GoogleFonts.mulish(
                            fontSize: 11.5,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        DropdownButton<int>(
                          value: selectedOkpId,
                          onChanged: (val) {
                            setModalState(() {
                              selectedOkpId = val!;
                            });
                          },
                          items: _okpList.map((o) {
                            return DropdownMenuItem<int>(
                              value: o['id_okp'] as int,
                              child: Text(
                                o['singkatan'],
                                style: GoogleFonts.mulish(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    TextField(
                      controller: titleController,
                      style: GoogleFonts.mulish(fontSize: 12),
                      decoration: InputDecoration(
                        labelText: 'Nama Kegiatan / Program',
                        labelStyle: GoogleFonts.mulish(fontSize: 11),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),

                    TextField(
                      controller: locationController,
                      style: GoogleFonts.mulish(fontSize: 12),
                      decoration: InputDecoration(
                        labelText: 'Lokasi Kegiatan',
                        labelStyle: GoogleFonts.mulish(fontSize: 11),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),

                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: countController,
                            keyboardType: TextInputType.number,
                            style: GoogleFonts.mulish(fontSize: 12),
                            decoration: InputDecoration(
                              labelText: 'Jumlah Peserta',
                              labelStyle: GoogleFonts.mulish(fontSize: 11),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: TextField(
                            controller: budgetController,
                            keyboardType: TextInputType.number,
                            style: GoogleFonts.mulish(fontSize: 12),
                            decoration: InputDecoration(
                              labelText: 'Anggaran (Rp)',
                              labelStyle: GoogleFonts.mulish(fontSize: 11),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Source Dana Dropdown
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Sumber Anggaran:',
                          style: GoogleFonts.mulish(
                            fontSize: 11.5,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        DropdownButton<String>(
                          value: sourceDana,
                          onChanged: (val) {
                            setModalState(() {
                              sourceDana = val!;
                            });
                          },
                          items: ['Mandiri', 'Dispora', 'Sponsor'].map((s) {
                            return DropdownMenuItem<String>(
                              value: s,
                              child: Text(
                                s,
                                style: GoogleFonts.mulish(
                                  fontSize: 11.5,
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
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(
                    'Batal',
                    style: GoogleFonts.mulish(color: Colors.grey.shade600),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    final title = titleController.text;
                    final loc = locationController.text;
                    final pes = int.tryParse(countController.text) ?? 0;
                    final ang = int.tryParse(budgetController.text) ?? 0;

                    if (title.isNotEmpty && loc.isNotEmpty) {
                      Navigator.pop(ctx);
                      _addActivity(selectedOkpId, {
                        'nama_kegiatan': title,
                        'tanggal_kegiatan': 'Hari Ini',
                        'lokasi': loc,
                        'jumlah_peserta': pes,
                        'sumber_dana': sourceDana,
                        'anggaran': ang,
                        'dokumentasi': 'new_doc.jpg',
                        'laporan': 'new_report.pdf',
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Laporan kegiatan baru berhasil ditambahkan!',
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

  // 5. ADD COACHING MODAL
  void _showAddCoachingDialog(BuildContext context) {
    int selectedOkpId = _okpList.first['id_okp'];
    final trainingController = TextEditingController(
      text: 'Pelatihan Kewirausahaan & Manajemen Kas',
    );
    final aidController = TextEditingController(text: '15000000');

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
                'Alokasikan Program Pembinaan',
                style: GoogleFonts.mulish(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Select OKP Dropdown
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Pilih OKP:',
                          style: GoogleFonts.mulish(
                            fontSize: 11.5,
                            color: Colors.grey.shade700,
                          ),
                        ),
                        DropdownButton<int>(
                          value: selectedOkpId,
                          onChanged: (val) {
                            setModalState(() {
                              selectedOkpId = val!;
                            });
                          },
                          items: _okpList.map((o) {
                            return DropdownMenuItem<int>(
                              value: o['id_okp'] as int,
                              child: Text(
                                o['singkatan'],
                                style: GoogleFonts.mulish(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    TextField(
                      controller: trainingController,
                      style: GoogleFonts.mulish(fontSize: 12),
                      decoration: InputDecoration(
                        labelText: 'Program Pelatihan',
                        labelStyle: GoogleFonts.mulish(fontSize: 11),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    TextField(
                      controller: aidController,
                      keyboardType: TextInputType.number,
                      style: GoogleFonts.mulish(fontSize: 12),
                      decoration: InputDecoration(
                        labelText: 'Nilai Dana Hibah Pembinaan (Rp)',
                        labelStyle: GoogleFonts.mulish(fontSize: 11),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: Text(
                    'Batal',
                    style: GoogleFonts.mulish(color: Colors.grey.shade600),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    final trainName = trainingController.text;
                    final aidVal = int.tryParse(aidController.text) ?? 0;

                    if (trainName.isNotEmpty) {
                      Navigator.pop(ctx);
                      _addCoaching(selectedOkpId, 2026, trainName, aidVal);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Pembinaan & bantuan dana berhasil dialokasikan!',
                          ),
                          backgroundColor: Colors.green,
                        ),
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryDark,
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

  // --- HELPERS ---
  String _formatNominal(dynamic val) {
    if (val == null) return '0';
    final n = int.tryParse(val.toString()) ?? 0;

    // Simple localization number formatting (e.g. 15000000 -> 15.000.000)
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
}

// -------------------------------------------------------------------
// DOWNLOAD ANIMATION DIALOG
// -------------------------------------------------------------------
class _DownloadDialog extends StatefulWidget {
  final String reportTitle;
  const _DownloadDialog({required this.reportTitle});

  @override
  State<_DownloadDialog> createState() => _DownloadDialogState();
}

class _DownloadDialogState extends State<_DownloadDialog> {
  double _progress = 0.0;
  String _statusText = 'Menghubungkan ke database...';
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startDownload();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startDownload() {
    const ticks = 20;
    int currentTick = 0;

    _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!mounted) return;
      currentTick++;
      setState(() {
        _progress = currentTick / ticks;
        if (currentTick < 5) {
          _statusText = 'Mempersiapkan data relasi...';
        } else if (currentTick < 12) {
          _statusText = 'Mengompilasi tabel statistik...';
        } else if (currentTick < 18) {
          _statusText = 'Membuat tanda tangan enkripsi PDF...';
        } else {
          _statusText = 'Menyimpan berkas di penyimpanan lokal...';
        }
      });

      if (currentTick >= ticks) {
        timer.cancel();
        Navigator.pop(context); // Close download dialog
        _showSuccessDialog();
      }
    });
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.green, size: 28),
              const SizedBox(width: 10),
              Text(
                'Laporan Berhasil!',
                style: GoogleFonts.mulish(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          content: Text(
            'Berkas "${widget.reportTitle}" telah berhasil diunduh dan disimpan ke folder penyimpanan perangkat Anda.',
            style: GoogleFonts.mulish(fontSize: 11.5, height: 1.4),
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryDark,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                'Kembali',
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
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      content: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppColors.gradientStart,
                ),
                strokeWidth: 3.5,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Sedang Mengekspor...',
              style: GoogleFonts.mulish(
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _statusText,
              textAlign: TextAlign.center,
              style: GoogleFonts.mulish(
                fontSize: 11,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 12),
            // Progress percentage
            Text(
              '${(_progress * 100).round()}%',
              style: GoogleFonts.mulish(
                fontSize: 11,
                fontWeight: FontWeight.w900,
                color: AppColors.gradientStart,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
