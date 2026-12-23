import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../constants/app_colors.dart';
import '../../services/youth_service.dart';
import 'okp_screen.dart';
import 'profil_pemuda_screen.dart';

class KepemudaanScreen extends StatefulWidget {
  const KepemudaanScreen({super.key});

  @override
  State<KepemudaanScreen> createState() => _KepemudaanScreenState();
}

class _KepemudaanScreenState extends State<KepemudaanScreen> with SingleTickerProviderStateMixin {
  final PageController _carouselController = PageController();
  int _carouselIndex = 0;
  Timer? _carouselTimer;
  late AnimationController _pulseController;

  String _selectedMapCategory = 'pelopor';
  MapLocation? _activeLocation;

  // Data for Banners/Carousel (Live synced from Supabase with offline fallbacks)
  List<Map<String, String>> _banners = [
    {
      'title': 'Seleksi Pemuda Pelopor 2026',
      'subtitle': 'Pendaftaran Pemuda Pelopor Tingkat Kabupaten Bandung Resmi Dibuka!',
      'tag': 'PENGUMUMAN',
      'colorStart': '0xFF3B82F6',
      'colorEnd': '0xFF1D4ED8',
      'image': 'assets/images/stadium_jalak_harupat.jpg', // Fallback, we will style with gradient overlays
    },
    {
      'title': 'Bimbingan Teknis Wirausaha Muda',
      'subtitle': 'Ayo ikuti pelatihan inkubasi bisnis dan bantuan permodalan Dispora.',
      'tag': 'PELATIHAN',
      'colorStart': '0xFFEC4899',
      'colorEnd': '0xFFBE185D',
      'image': 'assets/images/stadium_jalak_harupat.jpg',
    },
    {
      'title': 'Forum Komunikasi OKP Bedas',
      'subtitle': 'Sinergi Organisasi Kepemudaan mewujudkan Kabupaten Bandung Bedas.',
      'tag': 'KEGIATAN',
      'colorStart': '0xFFF59E0B',
      'colorEnd': '0xFFB45309',
      'image': 'assets/images/stadium_jalak_harupat.jpg',
    },
  ];

  // Data for Kegiatan Terbaru
  List<Map<String, dynamic>> _kegiatanList = [
    {
      'title': 'Latihan Kepemimpinan Pemuda (LDKP)',
      'date': '18 Juni 2026',
      'location': 'Pusdikpom, Cimahi',
      'status': 'Pendaftaran Dibuka',
      'icon': Icons.groups_rounded,
      'color': Colors.blue,
    },
    {
      'title': 'Sosialisasi Pencegahan Bahaya Narkoba',
      'date': '24 Juni 2026',
      'location': 'Gedung Solokan Jeruk',
      'status': 'Segera Hadir',
      'icon': Icons.security_rounded,
      'color': Colors.red,
    },
    {
      'title': 'Pelatihan Digital Marketing Wirausaha Muda',
      'date': '02 Juli 2026',
      'location': 'Hotel Sutan Raja, Soreang',
      'status': 'Pendaftaran Dibuka',
      'icon': Icons.trending_up_rounded,
      'color': Colors.green,
    },
  ];

  // Data for Berita Kepemudaan
  List<Map<String, dynamic>> _beritaList = [
    {
      'title': 'Pemuda asal Soreang raih Juara 1 Pemuda Pelopor Nasional Bidang IT',
      'category': 'Prestasi',
      'date': '10 Juni 2026',
      'views': '1.2k views',
      'summary': 'Rama (24), pemuda asal Soreang, meraih penghargaan Pemuda Pelopor Nasional berkat inovasi sistem informasi manajemen kebencanaan.',
      'image': 'assets/images/stadium_jalak_harupat.jpg',
    },
    {
      'title': 'Dispora Kab. Bandung Gelar Jambore Pemuda Bedas 2026',
      'category': 'Event',
      'date': '05 Juni 2026',
      'views': '850 views',
      'summary': 'Jambore Pemuda Bedas 2026 dihadiri oleh lebih dari 50 OKP tingkat kecamatan untuk mempererat tali silaturahmi.',
      'image': 'assets/images/stadium_jalak_harupat.jpg',
    },
  ];

  // Data for Pengumuman Dispora
  List<Map<String, dynamic>> _pengumumanList = [
    {
      'title': 'Surat Edaran Keaktifan Data Organisasi Kepemudaan (OKP) Tahun 2026',
      'number': 'SE/DISPORA/YOUTH/2026/089',
      'date': '08 Juni 2026',
      'type': 'PDF (1.2 MB)',
    },
    {
      'title': 'Panduan Teknis Pelaksanaan Seleksi Pemuda Pelopor Tingkat Kabupaten',
      'number': 'SE/DISPORA/YOUTH/2026/074',
      'date': '01 Juni 2026',
      'type': 'PDF (3.4 MB)',
    },
  ];

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();

    _activeLocation = _getLocationsForCategory('pelopor')[0];

    // Load real-time data from Supabase
    _loadLiveDataFromSupabase();

    // Auto scroll carousel every 4 seconds
    _carouselTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (_carouselController.hasClients) {
        int nextIndex = _carouselIndex + 1;
        if (nextIndex >= _banners.length) {
          nextIndex = 0;
        }
        _carouselController.animateToPage(
          nextIndex,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  Future<void> _loadLiveDataFromSupabase() async {
    try {
      // 1. Live Banners
      final liveBanners = await YouthService.fetchBanners();
      if (liveBanners.isNotEmpty && mounted) {
        setState(() {
          _banners = liveBanners.map((b) => {
            'title': (b['judul'] as String?) ?? 'Pemuda Bedas',
            'subtitle': (b['subjudul'] as String?) ?? '',
            'tag': 'INFO DISPORA',
            'colorStart': '0xFF3B82F6',
            'colorEnd': '0xFF1D4ED8',
            'image': 'assets/images/stadium_jalak_harupat.jpg',
          }).toList();
        });
      }

      // 2. Live Kegiatan
      final liveKegiatan = await YouthService.fetchActivities();
      if (liveKegiatan.isNotEmpty && mounted) {
        setState(() {
          _kegiatanList = liveKegiatan.map((k) => {
            'title': (k['judul_kegiatan'] as String?) ?? '',
            'date': (k['tanggal_mulai'] as String?) ?? '',
            'location': (k['lokasi'] as String?) ?? '',
            'status': (k['status_kegiatan'] as String?) ?? 'Buka Pendaftaran',
            'icon': Icons.event_note_rounded,
            'color': Colors.blue,
          }).toList();
        });
      }

      // 3. Live Berita
      final liveBerita = await YouthService.fetchPosts(tipeKonten: 'Berita');
      if (liveBerita.isNotEmpty && mounted) {
        setState(() {
          _beritaList = liveBerita.map((b) => {
            'title': (b['judul'] as String?) ?? '',
            'category': (b['kategori'] as String?) ?? 'Berita',
            'date': (b['tanggal_publikasi'] as String?) ?? '',
            'views': '${b['views_count'] ?? 120} views',
            'summary': (b['ringkasan'] as String?) ?? '',
            'image': 'assets/images/stadium_jalak_harupat.jpg',
          }).toList();
        });
      }

      // 4. Live Pengumuman
      final livePengumuman = await YouthService.fetchPosts(tipeKonten: 'Pengumuman');
      if (livePengumuman.isNotEmpty && mounted) {
        setState(() {
          _pengumumanList = livePengumuman.map((p) => {
            'title': (p['judul'] as String?) ?? '',
            'number': 'SE/DISPORA/YOUTH/2026',
            'date': (p['tanggal_publikasi'] as String?) ?? '',
            'type': 'PDF Resmi',
          }).toList();
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _carouselTimer?.cancel();
    _carouselController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.screenBg,
      appBar: AppBar(
        title: Text(
          'DATA KEPEMUDAAN DISPORA',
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
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.only(bottom: 15),
              decoration: const BoxDecoration(
                color: AppColors.primaryDark,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(24),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    'KABUPATEN BANDUNG',
                    style: GoogleFonts.mulish(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Mewujudkan Pemuda Kreatif, Inovatif, & Bedas',
                    style: GoogleFonts.mulish(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // 1. CAROUSEL BANNER
            _buildCarouselSection(),

            const SizedBox(height: 16),

            // 2. 3X3 GRID MENU (Layanan & Menu Utama)
            _buildGridMenuSection(),

            const SizedBox(height: 20),

            // 3. DASHBOARD / STATS
            _buildDashboardSection(),

            const SizedBox(height: 24),

            // 4. PETA SEBARAN INTERAKTIF
            _buildMapSebaranSection(),

            const SizedBox(height: 28),

            // 5. KEGIATAN TERBARU
            _buildSectionHeader('Kegiatan Terbaru'),
            _buildKegiatanList(),

            const SizedBox(height: 20),           // 5. BERITA KEPEMUDAAN
            _buildSectionHeader('Berita Kepemudaan'),
            _buildBeritaList(),

            const SizedBox(height: 20),

            // 6. PENGUMUMAN DISPORA
            _buildSectionHeader('Pengumuman Dispora'),
            _buildPengumumanList(),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // Helper Widget for Section Header
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: GoogleFonts.mulish(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppColors.primaryDark,
            ),
          ),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.gradientStart,
              borderRadius: BorderRadius.circular(2),
            ),
          )
        ],
      ),
    );
  }

  // --- 1. CAROUSEL BANNER ---
  Widget _buildCarouselSection() {
    return SizedBox(
      height: 140,
      child: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _carouselController,
              itemCount: _banners.length,
              onPageChanged: (index) {
                setState(() {
                  _carouselIndex = index;
                });
              },
              itemBuilder: (context, index) {
                final banner = _banners[index];
                final startColor = Color(int.parse(banner['colorStart']!));
                final endColor = Color(int.parse(banner['colorEnd']!));

                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [startColor, endColor],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: startColor.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Stack(
                      children: [
                        // Decorative Pattern Circle
                        Positioned(
                          right: -30,
                          top: -30,
                          child: Container(
                            width: 140,
                            height: 140,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.08),
                            ),
                          ),
                        ),
                        Positioned(
                          left: -50,
                          bottom: -50,
                          child: Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.05),
                            ),
                          ),
                        ),

                        // Banner Content
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  banner['tag']!,
                                  style: GoogleFonts.mulish(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 9,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                banner['title']!,
                                style: GoogleFonts.mulish(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w900,
                                  fontSize: 16,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                banner['subtitle']!,
                                style: GoogleFonts.mulish(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  fontWeight: FontWeight.w500,
                                  fontSize: 11,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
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
          ),
          const SizedBox(height: 8),
          // Dots Indicator
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              _banners.length,
              (index) => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: _carouselIndex == index ? 16 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: _carouselIndex == index
                      ? AppColors.primaryDark
                      : AppColors.dividerColor,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- 2. DASHBOARD / STATS ---
  Widget _buildDashboardSection() {
    final List<Map<String, dynamic>> stats = [
      {
        'value': '342.150',
        'label': 'Jumlah Pemuda',
        'subtitle': 'Umur 16-30 tahun',
        'icon': Icons.people_alt_rounded,
        'colorStart': const Color(0xFF6366F1), // Indigo
        'colorEnd': const Color(0xFF4F46E5),
      },
      {
        'value': '124',
        'label': 'OKP Aktif',
        'subtitle': 'Terdaftar di Dispora',
        'icon': Icons.business_rounded,
        'colorStart': const Color(0xFF0D9488), // Teal
        'colorEnd': const Color(0xFF0F766E),
      },
      {
        'value': '85',
        'label': 'Pemuda Pelopor',
        'subtitle': 'Kab / Prov / Nas',
        'icon': Icons.military_tech_rounded,
        'colorStart': const Color(0xFFF59E0B), // Amber
        'colorEnd': const Color(0xFFD97706),
      },
      {
        'value': '412',
        'label': 'Wirausaha Muda',
        'subtitle': 'Binaan Dispora',
        'icon': Icons.lightbulb_rounded,
        'colorStart': const Color(0xFFEC4899), // Pink
        'colorEnd': const Color(0xFFE11D48),
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.analytics_outlined,
                color: AppColors.primaryDark,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Dashboard Statistik Ringkas',
                style: GoogleFonts.mulish(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: stats.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.45,
            ),
            itemBuilder: (context, index) {
              final stat = stats[index];
              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [stat['colorStart'], stat['colorEnd']],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: stat['colorStart'].withOpacity(0.25),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Icon(
                          stat['icon'],
                          color: Colors.white70,
                          size: 24,
                        ),
                        Text(
                          stat['value'],
                          style: GoogleFonts.mulish(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          stat['label'],
                          style: GoogleFonts.mulish(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          stat['subtitle'],
                          style: GoogleFonts.mulish(
                            color: Colors.white70,
                            fontSize: 9,
                            fontWeight: FontWeight.w500,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    )
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // --- 3. 3X3 GRID MENU ---
  Widget _buildGridMenuSection() {
    final List<Map<String, dynamic>> menuItems = [
      {
        'label': 'Profil Pemuda',
        'icon': Icons.person_pin_rounded,
        'color': const Color(0xFF3B82F6), // Blue
        'action': 'profil',
      },
      {
        'label': 'OKP',
        'icon': Icons.corporate_fare_rounded,
        'color': const Color(0xFF10B981), // Emerald
        'action': 'okp',
      },
      {
        'label': 'Kegiatan',
        'icon': Icons.event_note_rounded,
        'color': const Color(0xFFF59E0B), // Amber
        'action': 'kegiatan',
      },
      {
        'label': 'Informasi',
        'icon': Icons.school_rounded,
        'color': const Color(0xFF8B5CF6), // Purple
        'action': 'informasi',
      },
      {
        'label': 'Prestasi',
        'icon': Icons.emoji_events_rounded,
        'color': const Color(0xFFEC4899), // Pink
        'action': 'prestasi',
      },
      {
        'label': 'Wirausaha',
        'icon': Icons.storefront_rounded,
        'color': const Color(0xFFF97316), // Orange
        'action': 'wirausaha',
      },
      {
        'label': 'Pemuda Pelopor',
        'icon': Icons.workspace_premium_rounded,
        'color': const Color(0xFF06B6D4), // Cyan
        'action': 'pelopor',
      },
      {
        'label': 'Info Kepemudaan',
        'icon': Icons.campaign_rounded,
        'color': const Color(0xFF14B8A6), // Teal
        'action': 'berita',
      },
      {
        'label': 'Statistik',
        'icon': Icons.bar_chart_rounded,
        'color': const Color(0xFFEF4444), // Red
        'action': 'statistik',
      },
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.grid_view_rounded,
                color: AppColors.primaryDark,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Layanan & Menu Utama',
                style: GoogleFonts.mulish(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: menuItems.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 10,
              mainAxisSpacing: 12,
              childAspectRatio: 0.98,
            ),
            itemBuilder: (context, index) {
              final item = menuItems[index];
              return InkWell(
                onTap: () => _handleMenuTap(context, item),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              item['color'].withOpacity(0.85),
                              item['color'],
                            ],
                          ),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: item['color'].withOpacity(0.3),
                              blurRadius: 6,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Icon(
                          item['icon'],
                          color: Colors.white,
                          size: 24,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          item['label'],
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.mulish(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.black87,
                            height: 1.2,
                          ),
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

  void _handleMenuTap(BuildContext context, Map<String, dynamic> item) {
    if (item['action'] == 'statistik') {
      _showStatistikDialog(context);
    } else if (item['action'] == 'okp') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const OkpScreen()),
      );
    } else if (item['action'] == 'profil') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ProfilPemudaScreen()),
      );
    } else {
      _showComingSoonBottomSheet(context, item);
    }
  }

  Future<void> _openInGoogleMaps(double latitude, double longitude) async {
    final List<String> urlSchemes = [
      'https://www.google.com/maps/search/?api=1&query=$latitude,$longitude',
      'https://maps.google.com/?q=$latitude,$longitude',
    ];

    for (final urlString in urlSchemes) {
      final Uri url = Uri.parse(urlString);
      try {
        if (await canLaunchUrl(url)) {
          await launchUrl(
            url,
            mode: LaunchMode.externalApplication,
          );
          return;
        }
      } catch (e) {
        continue;
      }
    }
  }

  // --- Stat Dialog Box with Graphs ---
  void _showStatistikDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: Row(
            children: [
              const Icon(Icons.bar_chart_rounded, color: Colors.red, size: 28),
              const SizedBox(width: 12),
              Text(
                'Statistik Kepemudaan',
                style: GoogleFonts.mulish(fontWeight: FontWeight.w800),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Perbandingan Data Binaan Dispora Kabupaten Bandung:',
                  style: GoogleFonts.mulish(fontSize: 13, color: Colors.grey.shade700),
                ),
                const SizedBox(height: 16),
                
                // OKP Progress
                _buildStatBar('OKP Terdaftar', 124, 200, Colors.teal),
                const SizedBox(height: 12),
                
                // Pemuda Pelopor Progress
                _buildStatBar('Pemuda Pelopor', 85, 200, Colors.amber),
                const SizedBox(height: 12),
                
                // Wirausaha Muda Progress
                _buildStatBar('Wirausaha Muda', 412, 500, Colors.pink),
                
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade100,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '*Data di atas merupakan data binaan aktif Dinas Kepemudaan dan Olahraga Kabupaten Bandung.',
                    style: GoogleFonts.mulish(
                      fontSize: 10,
                      color: Colors.black54,
                      fontStyle: FontStyle.italic,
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
                'Tutup',
                style: GoogleFonts.mulish(
                  color: AppColors.primaryDark,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatBar(String label, int value, int maxVal, Color color) {
    final double percentage = value / maxVal;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: GoogleFonts.mulish(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
              ),
            ),
            Text(
              '$value data',
              style: GoogleFonts.mulish(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Stack(
          children: [
            Container(
              height: 12,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
            FractionallySizedBox(
              widthFactor: percentage > 1.0 ? 1.0 : percentage,
              child: Container(
                height: 12,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color.withValues(alpha: 0.7), color],
                  ),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // --- Bottom Sheet detail for Menu Items ---
  void _showComingSoonBottomSheet(BuildContext context, Map<String, dynamic> item) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: item['color'].withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  item['icon'],
                  color: item['color'],
                  size: 36,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                item['label'],
                style: GoogleFonts.mulish(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Menu ${item['label']} sedang dihubungkan dengan database Dispora Kabupaten Bandung. Modul ini akan segera aktif pada pembaruan versi berikutnya.',
                textAlign: TextAlign.center,
                style: GoogleFonts.mulish(
                  fontSize: 13,
                  color: Colors.grey.shade600,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(ctx),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: item['color'],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Mengerti',
                    style: GoogleFonts.mulish(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // --- 4. KEGIATAN TERBARU LIST ---
  Widget _buildKegiatanList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _kegiatanList.length,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemBuilder: (context, index) {
        final activity = _kegiatanList[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey.shade100),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: activity['color'].withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  activity['icon'],
                  color: activity['color'],
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      activity['title'],
                      style: GoogleFonts.mulish(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: Colors.black87,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.calendar_month_rounded, size: 12, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          activity['date'],
                          style: GoogleFonts.mulish(fontSize: 11, color: Colors.grey),
                        ),
                        const SizedBox(width: 12),
                        const Icon(Icons.location_on_rounded, size: 12, color: Colors.grey),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            activity['location'],
                            style: GoogleFonts.mulish(fontSize: 11, color: Colors.grey),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: activity['color'].withOpacity(0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  activity['status'],
                  style: GoogleFonts.mulish(
                    color: activity['color'],
                    fontWeight: FontWeight.w700,
                    fontSize: 9,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // --- 5. BERITA KEPEMUDAAN LIST ---
  Widget _buildBeritaList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _beritaList.length,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemBuilder: (context, index) {
        final news = _beritaList[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image / Fallback Placeholder (Gradient)
              Container(
                height: 100,
                width: double.infinity,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                  gradient: LinearGradient(
                    colors: [Colors.grey.shade400, Colors.grey.shade300],
                  ),
                ),
                child: Stack(
                  children: [
                    const Center(
                      child: Icon(
                        Icons.image_outlined,
                        color: Colors.white54,
                        size: 32,
                      ),
                    ),
                    Positioned(
                      left: 12,
                      bottom: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.primaryDark.withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          news['category'],
                          style: GoogleFonts.mulish(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      news['title'],
                      style: GoogleFonts.mulish(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: Colors.black87,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      news['summary'],
                      style: GoogleFonts.mulish(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                        height: 1.4,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          news['date'],
                          style: GoogleFonts.mulish(
                            fontSize: 10,
                            color: Colors.grey,
                          ),
                        ),
                        Row(
                          children: [
                            const Icon(Icons.remove_red_eye_outlined, size: 12, color: Colors.grey),
                            const SizedBox(width: 4),
                            Text(
                              news['views'],
                              style: GoogleFonts.mulish(
                                fontSize: 10,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // --- 6. PENGUMUMAN DISPORA LIST ---
  Widget _buildPengumumanList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _pengumumanList.length,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemBuilder: (context, index) {
        final announcement = _pengumumanList[index];
        return Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey.shade100),
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.campaign_outlined,
                  color: Colors.amber,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      announcement['title'],
                      style: GoogleFonts.mulish(
                        fontWeight: FontWeight.w700,
                        fontSize: 12,
                        color: Colors.black87,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'No: ${announcement['number']}',
                      style: TextStyle(
                        fontSize: 9,
                        color: Colors.grey.shade600,
                        fontFamily: 'monospace',
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Text(
                          announcement['date'],
                          style: GoogleFonts.mulish(
                            fontSize: 10,
                            color: Colors.grey,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          announcement['type'],
                          style: GoogleFonts.mulish(
                            fontSize: 10,
                            color: AppColors.primaryDark,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMapSebaranSection() {
    final Color categoryColor = _selectedMapCategory == 'pelopor'
        ? const Color(0xFFF59E0B) // Amber
        : _selectedMapCategory == 'wirausaha'
            ? const Color(0xFFEC4899) // Pink
            : const Color(0xFF0D9488); // Teal

    final List<MapLocation> locations = _getLocationsForCategory(_selectedMapCategory);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.map_outlined,
                color: AppColors.primaryDark,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                'Peta Sebaran Kepemudaan',
                style: GoogleFonts.mulish(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          
          // Selection choices
          Row(
            children: [
              _buildMapTabButton('Pemuda Pelopor', 'pelopor', const Color(0xFFF59E0B)),
              const SizedBox(width: 8),
              _buildMapTabButton('Wirausaha', 'wirausaha', const Color(0xFFEC4899)),
              const SizedBox(width: 8),
              _buildMapTabButton('OKP', 'okp', const Color(0xFF0D9488)),
            ],
          ),
          const SizedBox(height: 12),

          // Peta Container
          Container(
            height: 220,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Stack(
                    children: [
                      // Real map background of Kabupaten Bandung with fallback
                      Image.asset(
                        'assets/images/map_kab_bandung.png',
                        fit: BoxFit.cover,
                        width: double.infinity,
                        height: double.infinity,
                        errorBuilder: (context, error, stackTrace) {
                          // Fallback to stylized outline path if image is missing
                          return CustomPaint(
                            size: Size.infinite,
                            painter: MapOutlinePainter(themeColor: categoryColor),
                          );
                        },
                      ),

                      // Location Pins
                      for (final loc in locations)
                        Positioned(
                          left: loc.dx * constraints.maxWidth - 20,
                          top: loc.dy * constraints.maxHeight - 20,
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _activeLocation = loc;
                              });
                            },
                            child: SizedBox(
                              width: 40,
                              height: 40,
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  // Animated expanding pulse
                                  AnimatedBuilder(
                                    animation: _pulseController,
                                    builder: (context, child) {
                                      return Container(
                                        width: 14 + (22 * _pulseController.value),
                                        height: 14 + (22 * _pulseController.value),
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: categoryColor.withValues(
                                            alpha: (1.0 - _pulseController.value).clamp(0.0, 1.0),
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                  // Solid Pin base
                                  Container(
                                    width: 18,
                                    height: 18,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: categoryColor,
                                      border: Border.all(
                                        color: Colors.white,
                                        width: 2.0,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha: 0.2),
                                          blurRadius: 4,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Inner count bubble
                                  Positioned(
                                    top: 0,
                                    right: 0,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 4,
                                        vertical: 1,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryDark,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        '${loc.count}',
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 7,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                      // Floating instructions
                      Positioned(
                        left: 12,
                        bottom: 8,
                        child: Text(
                          '*Ketuk pin untuk melihat detail',
                          style: GoogleFonts.mulish(
                            fontSize: 10,
                            color: Colors.grey.shade500,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Detail Info Panel
          if (_activeLocation != null)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade100),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.01),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 4,
                    height: 50,
                    decoration: BoxDecoration(
                      color: categoryColor,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Kecamatan: ${_activeLocation!.district}',
                              style: GoogleFonts.mulish(
                                fontWeight: FontWeight.w900,
                                fontSize: 13,
                                color: AppColors.primaryDark,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: categoryColor.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${_activeLocation!.count} Terdaftar',
                                style: GoogleFonts.mulish(
                                  color: categoryColor,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Profil Unggulan: ${_activeLocation!.flagship}',
                          style: GoogleFonts.mulish(
                            fontWeight: FontWeight.w800,
                            fontSize: 11,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _activeLocation!.detail,
                          style: GoogleFonts.mulish(
                            fontSize: 11,
                            color: Colors.grey.shade600,
                            height: 1.3,
                          ),
                        ),
                        if (_activeLocation!.latitude != null && _activeLocation!.longitude != null) ...[
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () => _openInGoogleMaps(
                                _activeLocation!.latitude!,
                                _activeLocation!.longitude!,
                              ),
                              icon: const Icon(
                                Icons.map_rounded,
                                size: 14,
                                color: Colors.blue,
                              ),
                              label: Text(
                                'Buka di Google Maps',
                                style: GoogleFonts.mulish(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.blue,
                                ),
                              ),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMapTabButton(String title, String category, Color color) {
    final bool isSelected = _selectedMapCategory == category;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedMapCategory = category;
            _activeLocation = _getLocationsForCategory(category)[0];
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? color : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? color : Colors.grey.shade200,
              width: 1.0,
            ),
            boxShadow: [
              if (isSelected)
                BoxShadow(
                  color: color.withValues(alpha: 0.25),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
            ],
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.mulish(
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.w900 : FontWeight.w700,
              color: isSelected ? Colors.white : Colors.grey.shade600,
            ),
          ),
        ),
      ),
    );
  }

  List<MapLocation> _getLocationsForCategory(String category) {
    if (category == 'pelopor') {
      return const [
        MapLocation(
          district: 'Soreang (Pusat)',
          dx: 0.45,
          dy: 0.35,
          count: 15,
          flagship: 'Ahmad S. (Teknologi)',
          detail: 'Pelopor Bidang IT dan Pengelolaan Sampah Mandiri',
          latitude: -7.0313,
          longitude: 107.5186,
        ),
        MapLocation(
          district: 'Ciwidey',
          dx: 0.25,
          dy: 0.65,
          count: 12,
          flagship: 'Rian A. (Lingkungan)',
          detail: 'Pelopor Bidang Pemberdayaan Hutan Wisata',
          latitude: -7.0950,
          longitude: 107.4526,
        ),
        MapLocation(
          district: 'Majalaya',
          dx: 0.72,
          dy: 0.42,
          count: 10,
          flagship: 'Siti H. (Pendidikan)',
          detail: 'Pelopor Bidang Rumah Belajar Anak Jalanan',
          latitude: -7.0494,
          longitude: 107.7551,
        ),
        MapLocation(
          district: 'Rancaekek',
          dx: 0.85,
          dy: 0.25,
          count: 9,
          flagship: 'Eko W. (Pangan)',
          detail: 'Pelopor Bidang Budidaya Pangan Organik',
          latitude: -6.9749,
          longitude: 107.7667,
        ),
        MapLocation(
          district: 'Baleendah',
          dx: 0.58,
          dy: 0.40,
          count: 8,
          flagship: 'Dewi K. (Seni Budaya)',
          detail: 'Pelopor Bidang Pelestarian Angklung Bedas',
          latitude: -7.0125,
          longitude: 107.6324,
        ),
      ];
    } else if (category == 'wirausaha') {
      return const [
        MapLocation(
          district: 'Soreang (Pusat)',
          dx: 0.45,
          dy: 0.35,
          count: 45,
          flagship: 'Kopi Bedas Soreang',
          detail: 'UMKM Kopi Bubuk Asli Soreang Binaan Dispora',
          latitude: -7.0313,
          longitude: 107.5186,
        ),
        MapLocation(
          district: 'Ciwidey',
          dx: 0.25,
          dy: 0.65,
          count: 55,
          flagship: 'Strawberry Jam',
          detail: 'Olahan Selai Buah Segar Kelompok Wirausaha',
          latitude: -7.0950,
          longitude: 107.4526,
        ),
        MapLocation(
          district: 'Pangalengan',
          dx: 0.48,
          dy: 0.80,
          count: 35,
          flagship: 'Yogurt Pangalengan',
          detail: 'Koperasi Susu Sapi & Olahan Susu Kemasan',
          latitude: -7.1856,
          longitude: 107.6186,
        ),
        MapLocation(
          district: 'Majalaya',
          dx: 0.72,
          dy: 0.42,
          count: 40,
          flagship: 'Tenun Ikat Majalaya',
          detail: 'Wirausaha Industri Tekstil Tradisional',
          latitude: -7.0494,
          longitude: 107.7551,
        ),
        MapLocation(
          district: 'Rancaekek',
          dx: 0.85,
          dy: 0.25,
          count: 30,
          flagship: 'Keripik Singkong Pedas',
          detail: 'Sentra Kuliner Makanan Ringan Kreatif',
          latitude: -6.9749,
          longitude: 107.7667,
        ),
      ];
    } else {
      return const [
        MapLocation(
          district: 'Soreang (Pusat)',
          dx: 0.45,
          dy: 0.35,
          count: 12,
          flagship: 'KNPI DPD Kab. Bandung',
          detail: 'Induk Organisasi Kepemudaan Pusat Soreang',
          latitude: -7.0313,
          longitude: 107.5186,
        ),
        MapLocation(
          district: 'Majalaya',
          dx: 0.72,
          dy: 0.42,
          count: 14,
          flagship: 'Karang Taruna Majalaya',
          detail: 'Organisasi Sosial Kepemudaan Tingkat Desa',
          latitude: -7.0494,
          longitude: 107.7551,
        ),
        MapLocation(
          district: 'Baleendah',
          dx: 0.58,
          dy: 0.40,
          count: 10,
          flagship: 'Pramuka Kwarcab Bandung',
          detail: 'Gerakan Kepanduan Aktif Baleendah',
          latitude: -7.0125,
          longitude: 107.6324,
        ),
        MapLocation(
          district: 'Rancaekek',
          dx: 0.85,
          dy: 0.25,
          count: 8,
          flagship: 'PC PMII Kabupaten Bandung',
          detail: 'Organisasi Kepemudaan Mahasiswa Rancaekek',
          latitude: -6.9749,
          longitude: 107.7667,
        ),
        MapLocation(
          district: 'Ciwidey',
          dx: 0.25,
          dy: 0.65,
          count: 6,
          flagship: 'Purna Paskibraka Ciwidey',
          detail: 'Persatuan Paskibraka Kecamatan Ciwidey',
          latitude: -7.0950,
          longitude: 107.4526,
        ),
      ];
    }
  }
}

class MapLocation {
  final String district;
  final double dx;
  final double dy;
  final int count;
  final String flagship;
  final String detail;
  final double? latitude;
  final double? longitude;

  const MapLocation({
    required this.district,
    required this.dx,
    required this.dy,
    required this.count,
    required this.flagship,
    required this.detail,
    this.latitude,
    this.longitude,
  });
}

class MapOutlinePainter extends CustomPainter {
  final Color themeColor;

  MapOutlinePainter({required this.themeColor});

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Draw Grid lines
    final gridPaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.08)
      ..strokeWidth = 1.0;

    const int gridCount = 8;
    for (int i = 1; i < gridCount; i++) {
      // Horizontal
      final y = size.height * i / gridCount;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
      // Vertical
      final x = size.width * i / gridCount;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }

    // 2. Draw Kabupaten Bandung stylized outline path
    final mapPath = Path();
    mapPath.moveTo(size.width * 0.50, size.height * 0.15);
    mapPath.quadraticBezierTo(size.width * 0.65, size.height * 0.10, size.width * 0.80, size.height * 0.20);
    mapPath.quadraticBezierTo(size.width * 0.95, size.height * 0.25, size.width * 0.90, size.height * 0.45);
    mapPath.quadraticBezierTo(size.width * 0.85, size.height * 0.65, size.width * 0.70, size.height * 0.75);
    mapPath.quadraticBezierTo(size.width * 0.55, size.height * 0.90, size.width * 0.45, size.height * 0.85);
    mapPath.quadraticBezierTo(size.width * 0.35, size.height * 0.80, size.width * 0.20, size.height * 0.80);
    mapPath.quadraticBezierTo(size.width * 0.05, size.height * 0.70, size.width * 0.10, size.height * 0.55);
    mapPath.quadraticBezierTo(size.width * 0.15, size.height * 0.40, size.width * 0.30, size.height * 0.35);
    mapPath.quadraticBezierTo(size.width * 0.40, size.height * 0.30, size.width * 0.50, size.height * 0.15);
    mapPath.close();

    final fillPaint = Paint()
      ..color = themeColor.withValues(alpha: 0.04)
      ..style = PaintingStyle.fill;

    final strokePaint = Paint()
      ..color = themeColor.withValues(alpha: 0.35)
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    canvas.drawPath(mapPath, fillPaint);
    canvas.drawPath(mapPath, strokePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
