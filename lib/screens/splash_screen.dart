import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'user/home_screen.dart';
import '../main.dart';

/// Branded splash screen yang muncul segera setelah Flutter engine siap.
///
/// Flow:
///  1. Logo SIPELOR muncul dengan animasi fade + scale
///  2. Nama app dan tagline muncul dengan delay
///  3. Loading dots beranimasi
///  4. Setelah [_kMinDisplayDuration], navigate ke HomeScreen atau AuthScreen
///     berdasarkan status auth Supabase
///
/// Native splash (Android launch_background.xml) menggunakan warna yang sama
/// (#1A1A2E) sehingga transisi native → Flutter tampak mulus tanpa flash putih.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  // Waktu minimum splash ditampilkan agar animasi sempat terlihat
  static const _kMinDisplayDuration = Duration(seconds: 5);

  // Warna yang sama dengan native splash agar tidak ada flash
  static const _kBgColor = Color(0xFF1A1A2E);

  late AnimationController _logoController;
  late AnimationController _textController;
  late AnimationController _dotsController;

  late Animation<double> _logoFade;

  String? _remoteSplashImageUrl;

  @override
  void initState() {
    super.initState();

    // Paksa status bar & navigation bar gelap agar menyatu
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        systemNavigationBarColor: _kBgColor,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
    );

    _setupAnimations();
    _loadRemoteSplashUrl();
    _startSequence();
  }

  Future<void> _loadRemoteSplashUrl() async {
    const cacheKey = 'splash_image_url';
    const expiresKey = 'splash_expires_at';

    bool isExpired(String? iso) {
      if (iso == null || iso.isEmpty) return false;
      final dt = DateTime.tryParse(iso);
      return dt != null && DateTime.now().isAfter(dt);
    }

    // 1) Load cached value first (agar splash tetap bisa berubah meski query Supabase lambat/gagal)
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString(cacheKey);
      final cachedExp = prefs.getString(expiresKey);
      if (isExpired(cachedExp)) {
        await prefs.remove(cacheKey);
        await prefs.remove(expiresKey);
      } else if (mounted && cached != null && cached.isNotEmpty) {
        setState(() => _remoteSplashImageUrl = cached);
      }
    } catch (_) {
      // ignore cache errors
    }

    // 2) Try fetch remote value from Supabase, lalu update cache
    if (!isSupabaseInitialized) {
      debugPrint('[SplashScreen] Skipping remote config load: Supabase not initialized');
      return;
    }

    try {
      final rows = await Supabase.instance.client
          .from('app_configs')
          .select('config_key, config_value')
          .inFilter('config_key', [cacheKey, expiresKey]);

      String? value;
      String? expiresAt;
      for (final row in (rows as List)) {
        if (row['config_key'] == cacheKey) value = row['config_value'] as String?;
        if (row['config_key'] == expiresKey) expiresAt = row['config_value'] as String?;
      }

      if (!mounted) return;

      final prefs = await SharedPreferences.getInstance();
      if (value != null && value.isNotEmpty && !isExpired(expiresAt)) {
        setState(() => _remoteSplashImageUrl = value);
        await prefs.setString(cacheKey, value);
        if (expiresAt != null && expiresAt.isNotEmpty) {
          await prefs.setString(expiresKey, expiresAt);
        } else {
          await prefs.remove(expiresKey);
        }
      } else {
        // Kosong / direset admin / sudah kedaluwarsa -> kembali ke X-Banner default
        setState(() => _remoteSplashImageUrl = null);
        await prefs.remove(cacheKey);
        await prefs.remove(expiresKey);
      }
    } catch (error) {
      debugPrint('[SplashScreen] load remote splash config failed: $error');
    }
  }

  void _setupAnimations() {
    // Logo: fade-in + scale dari 0.6 → 1.0
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _logoFade = CurvedAnimation(parent: _logoController, curve: Curves.easeOut);

    // Nama + tagline: slide-up + fade-in
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    // Dots: repeat animasi loading
    _dotsController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  Future<void> _startSequence() async {
    // Step 1: Logo muncul
    await Future.delayed(const Duration(milliseconds: 200));
    if (mounted) _logoController.forward();

    // Step 2: Teks muncul setelah logo selesai
    await Future.delayed(const Duration(milliseconds: 700));
    if (mounted) _textController.forward();

    // Step 3: Tunggu durasi minimum splash
    await Future.delayed(_kMinDisplayDuration);

    // Step 4: Navigate ke halaman yang sesuai
    if (mounted) _navigateNext();
  }

  void _navigateNext() {
    if (!isSupabaseInitialized) {
      _pushReplacement(const SupabaseErrorScreen());
    } else {
      // Always navigate to HomeScreen first after splash
      _pushReplacement(const HomeScreen());
    }
  }

  void _pushReplacement(Widget screen) {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, _, _) => screen,
        transitionsBuilder: (_, animation, _, child) {
          return FadeTransition(
            opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
            child: child,
          );
        },
        transitionDuration: const Duration(milliseconds: 400),
      ),
    );
  }

  @override
  void dispose() {
    _logoController.dispose();
    _textController.dispose();
    _dotsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Jika ada image dari admin, tampilkan sebagai full-screen splash
    if (_remoteSplashImageUrl != null) {
      return Scaffold(
        backgroundColor: _kBgColor,
        body: _buildFullScreenAdminSplash(),
      );
    }

    // Default Splash Screen: X-Banner SIPELOR BEDAS v2
    return Scaffold(
      backgroundColor: const Color(0xFF0A2550),
      body: _buildDefaultXBannerSplash(),
    );
  }

  Widget _buildDefaultXBannerSplash() {
    return FadeTransition(
      opacity: _logoFade,
      child: Image.asset(
        'assets/images/splash_default.jpg',
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      ),
    );
  }

  Widget _buildFullScreenAdminSplash() {
    // Cache-busting: tambahkan querystring unik agar refresh splash benar-benar terlihat
    final url = _remoteSplashImageUrl!;
    final sep = url.contains('?') ? '&' : '?';
    final bustUrl = '$url${sep}v=${DateTime.now().millisecondsSinceEpoch}';

    return FadeTransition(
      opacity: _logoFade,
      child: Image.network(
        bustUrl,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        loadingBuilder: (context, child, loadingProgress) {
          // Hilangkan spinner muter: cukup tampilkan background sampai image selesai.
          if (loadingProgress == null) return child;
          return Container(color: _kBgColor);
        },
        errorBuilder: (_, _, _) => _buildDefaultXBannerSplash(),
      ),
    );
  }
}
