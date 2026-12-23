import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../widgets/custom_input_field.dart';
import '../../widgets/animated_gradient_button.dart';
import '../../services/supabase_service.dart';
import '../../services/biometric_auth_service.dart';
import '../../services/rate_limiter_service.dart';
import '../../services/server_rate_limiter_service.dart';
import '../../services/security_education_service.dart';
import '../../services/social_auth_service.dart';
import '../../services/security_event_notification_service.dart';
import '../../services/onboarding_service.dart';
import '../../utils/auth_guard.dart';
import 'onboarding_screen.dart';
import '../info/privacy_policy_screen.dart';
import '../info/services_agreement_screen.dart';
import '../../utils/password_validator.dart';
import '../../utils/input_sanitizer.dart';
import '../../widgets/security_warning_dialog.dart';

class SignInScreen extends StatefulWidget {
  final VoidCallback? onSwitchToSignUp;

  const SignInScreen({super.key, this.onSwitchToSignUp});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  late TextEditingController _usernameController;
  late TextEditingController _passwordController;
  late GlobalKey<FormState> _formKey;
  bool _isLoading = false;
  bool _biometricEnabled = false;
  String _biometricTypeName = 'Biometrik';

  @override
  void initState() {
    super.initState();
    _usernameController = TextEditingController();
    _passwordController = TextEditingController();
    _formKey = GlobalKey<FormState>();
    _checkBiometricStatus();
  }

  Future<void> _checkBiometricStatus() async {
    final enabled = await BiometricAuthService.isBiometricEnabled();
    final typeName = await BiometricAuthService.getBiometricTypeName();

    if (mounted) {
      setState(() {
        _biometricEnabled = enabled;
        _biometricTypeName = typeName;
      });
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final availableHeight = screenHeight - topPadding - bottomPadding;

    return Scaffold(
      backgroundColor: AppColors.whiteBg,
      body: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: availableHeight),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 1),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Logo
                  const SizedBox(height: 0),
                  Image.asset(
                    'assets/images/sipelor.png',
                    width: 150,
                    height: 150,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(height: 0),

                  // Teks sambutan
                  Text(
                    'SELAMAT DATANG',
                    style: AppTextStyles.lightHeadingLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Sistem Informasi Penyewaan Lapangan Olahraga \n di Kabupaten Bandung',
                    style: AppTextStyles.lightLabelText,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),

                  // Formulir
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        // Field Username
                        CustomInputField(
                          label: 'Username',
                          placeholder: 'Masukkan username Anda',
                          iconPath: 'assets/icons/user_icon.svg',
                          controller: _usernameController,
                          isLightTheme: true,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Username tidak boleh kosong';
                            }
                            if (value.length < 3) {
                              return 'Username minimal 3 karakter';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 20),

                        // Field Password
                        CustomInputField(
                          label: 'Kata Sandi',
                          placeholder: '••••••••',
                          iconPath: 'assets/icons/lock_icon.svg',
                          isPassword: true,
                          controller: _passwordController,
                          isLightTheme: true,
                          validator: (value) {
                            return PasswordValidator.validate(
                              value,
                              isSignUp: false,
                            );
                          },
                        ),
                        const SizedBox(height: 12),

                        // Lupa password — mengarah ke ForgotPasswordScreen secara langsung
                        Align(
                          alignment: Alignment.centerRight,
                          child: GestureDetector(
                            onTap: () {
                              Navigator.of(context).pushNamed('/forgot-password');
                            },
                            behavior: HitTestBehavior.opaque,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
                              child: Text(
                                'Lupa kata sandi?',
                                style: AppTextStyles.lightForgotPasswordText.copyWith(
                                  color: const Color.fromARGB(255, 0, 14, 212),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // Tombol Masuk
                        AnimatedGradientButton(
                          text: 'Masuk',
                          onPressed: _handleSignIn,
                          isLoading: _isLoading,
                          gradientColors: const [
                            Color.fromARGB(255, 0, 113, 72),
                            Color.fromARGB(255, 0, 117, 164),
                          ],
                        ),

                        // Tombol Login Biometrik
                        if (_biometricEnabled) ...[
                          const SizedBox(height: 16),
                          OutlinedButton.icon(
                            onPressed: _isLoading
                                ? null
                                : _handleBiometricLogin,
                            icon: Icon(
                              _biometricTypeName == 'Face ID'
                                  ? Icons.face
                                  : Icons.fingerprint,
                              color: const Color.fromARGB(255, 0, 113, 72),
                            ),
                            label: Text(
                              'Masuk dengan $_biometricTypeName',
                              style: AppTextStyles.lightLabelText.copyWith(
                                color: const Color.fromARGB(255, 0, 113, 72),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 16,
                              ),
                              side: const BorderSide(
                                color: Color.fromARGB(255, 0, 113, 72),
                                width: 2,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(30),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Atau lanjutkan dengan
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 1,
                          color: AppColors.darkLabelText.withValues(alpha: 0.3),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Atau lanjutkan dengan',
                        style: AppTextStyles.lightDividerText,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          height: 1,
                          color: AppColors.darkLabelText.withValues(alpha: 0.3),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Tombol masuk dengan Gmail
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: OutlinedButton.icon(
                      onPressed: _isLoading ? null : _handleGoogleSignIn,
                      icon: SvgPicture.asset(
                        'assets/icons/google_button.svg',
                        width: 24,
                        height: 24,
                      ),
                      label: Text(
                        'Masuk dengan Gmail',
                        style: AppTextStyles.lightLabelText.copyWith(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1F1F1F),
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.white,
                        side: BorderSide(
                          color: AppColors.darkLabelText.withValues(alpha: 0.3),
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Tautan daftar akun
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Belum punya akun? ',
                        style: AppTextStyles.lightLabelText,
                      ),
                      GestureDetector(
                        onTap: widget.onSwitchToSignUp,
                        behavior: HitTestBehavior.opaque,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          child: Text(
                            'Daftar',
                            style: AppTextStyles.lightLabelText.copyWith(
                              color: const Color.fromARGB(255, 0, 14, 212),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Persetujuan Layanan dan Kebijakan Privasi
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: GoogleFonts.mulish(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: AppColors.secondaryDark,
                          height: 1.5,
                        ),
                        children: [
                          const TextSpan(
                            text: 'Dengan memilih Masuk, saya menyetujui ',
                          ),
                          WidgetSpan(
                            child: GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const ServicesAgreementScreen(),
                                  ),
                                );
                              },
                              child: Text(
                                'Perjanjian Layanan Sipelor Bedas',
                                style: GoogleFonts.mulish(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: const Color.fromARGB(255, 0, 113, 72),
                                  decoration: TextDecoration.underline,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ),
                          const TextSpan(text: ' dan '),
                          WidgetSpan(
                            child: GestureDetector(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const PrivacyPolicyScreen(),
                                  ),
                                );
                              },
                              child: Text(
                                'Pernyataan Privasi',
                                style: GoogleFonts.mulish(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: const Color.fromARGB(255, 0, 113, 72),
                                  decoration: TextDecoration.underline,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ),
                          const TextSpan(text: '.'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Teks hak cipta
                  Text(
                    '© 2026 Dev Dispora Kabupaten Bandung',
                    style: GoogleFonts.mulish(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: AppColors.secondaryDark.withValues(alpha: 0.6),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleSignIn() async {
    if (kDebugMode) print('🔵 [SignInScreen] _handleSignIn dipanggil');

    if (!_formKey.currentState!.validate()) {
      if (kDebugMode) print('❌ [SignInScreen] Validasi formulir gagal');
      return;
    }

    if (kDebugMode) print('✅ [SignInScreen] Validasi formulir berhasil');

    setState(() {
      _isLoading = true;
    });

    // Sanitasi input username (deklarasi di luar try-catch agar bisa diakses di error handler)
    final username = InputSanitizer.sanitizeUsername(
      _usernameController.text.trim(),
    );
    final password = _passwordController.text.trim();

    // Periksa pola berbahaya
    if (InputSanitizer.containsMaliciousPattern(username) ||
        InputSanitizer.containsMaliciousPattern(password)) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Input mengandung karakter tidak valid'),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }

    try {
      // Periksa rate limit sebelum percobaan login (server-side utama, lokal sebagai cadangan)
      final serverRateLimiter = ServerRateLimiterService();
      final canAttempt = await serverRateLimiter.checkLogin(username);
      final rateLimiter = RateLimiterService();

      if (!canAttempt) {
        final blockedDuration = rateLimiter.getBlockedDuration(
          'login_$username',
        );
        final minutes = blockedDuration?.inMinutes ?? 30;
        throw Exception(
          'Terlalu banyak percobaan login. Akun diblokir selama $minutes menit. '
          'Silakan coba lagi nanti.',
        );
      }

      if (kDebugMode) {
        print('📝 [SignInScreen] Mencoba masuk:');
        print('   - Username: $username');
        print('   - Password: ${password.replaceAll(RegExp(r'.'), '*')}');
        final remaining = rateLimiter.getRemainingAttempts(
          key: 'login_$username',
          maxAttempts: 5,
          window: const Duration(minutes: 15),
        );
        print('   - Sisa percobaan: $remaining');
      }

      await SupabaseService.signIn(identifier: username, password: password);

      // Reset rate limit setelah login berhasil
      rateLimiter.resetAttempts('login_$username');

      // Jalankan tracking di background — tidak di-await agar tidak menunda navigasi
      final currentUser = SupabaseService.currentUser;
      if (currentUser != null && currentUser.email != null) {
        SecurityEventNotificationService.resetFailedLoginCount().catchError(
          (_) {},
        );
        SecurityEventNotificationService.trackLogin(
          userId: currentUser.id,
          email: currentUser.email!,
        ).catchError((_) {});
      }

      if (kDebugMode) print('✅ [SignInScreen] Login berhasil!');

      if (mounted) {
        // Periksa apakah ini login pertama dan tampilkan peringatan keamanan
        final isFirstLogin = await SecurityEducationService.isFirstLogin();

        if (isFirstLogin && mounted) {
          await SecurityWarningDialog.show(context);
          if (!mounted) return;
          await SecurityEducationService.markFirstLoginShown();
        }

        // Periksa apakah pengguna sudah melihat onboarding
        final hasSeenOnboarding = await OnboardingService.hasSeenOnboarding();

        if (!hasSeenOnboarding && mounted) {
          if (kDebugMode) {
            print('📚 [SignInScreen] Pengguna baru, menampilkan onboarding');
          }

          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => OnboardingScreen(
                onFinish: () {
                  AuthGuard.navigateByRole(context);
                },
              ),
            ),
          );
        } else {
          // onAuthStateChange di MyApp sudah menangani navigasi ke /home.
          // Navigasi manual di sini hanya sebagai fallback jika listener belum terpicu.
          if (mounted) {
            Navigator.of(
              context,
            ).pushNamedAndRemoveUntil('/home', (route) => false);
          }
        }
      }
    } catch (e) {
      if (kDebugMode) print('❌ [SignInScreen] Error: $e');

      if (mounted) {
        String errorMessage = e.toString();

        // Bersihkan format pesan error
        errorMessage = errorMessage
            .replaceAll('Exception: ', '')
            .replaceAll('AuthException: ', '')
            .replaceAll('PostgrestException: ', '');

        // Tangani error kredensial tidak valid
        if (errorMessage.contains('Invalid login') ||
            errorMessage.contains('Invalid password') ||
            errorMessage.contains('Invalid email or password')) {
          errorMessage = 'Username atau kata sandi salah';

          // Catat percobaan login gagal
          await SecurityEventNotificationService.trackFailedLogin(
            email: username,
          );
        }

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleBiometricLogin() async {
    if (kDebugMode) print('🔵 [SignInScreen] _handleBiometricLogin dipanggil');

    setState(() {
      _isLoading = true;
    });

    try {
      // Autentikasi dengan biometrik
      final authenticated = await BiometricAuthService.authenticate(
        reason: 'Masuk ke akun Anda',
      );

      if (!authenticated) {
        if (kDebugMode) print('❌ [SignInScreen] Autentikasi biometrik gagal');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Autentikasi biometrik gagal'),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 2),
            ),
          );
        }
        return;
      }

      // Ambil kredensial tersimpan
      final credentials = await BiometricAuthService.getSavedCredentials();
      if (credentials == null) {
        if (kDebugMode) print('❌ [SignInScreen] Kredensial tersimpan tidak ditemukan');
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Kredensial tidak ditemukan. Silakan login manual.',
              ),
              backgroundColor: Colors.red,
              duration: Duration(seconds: 3),
            ),
          );
        }
        return;
      }

      if (kDebugMode) print('✅ [SignInScreen] Kredensial ditemukan, mencoba masuk');

      // Masuk dengan kredensial tersimpan
      await SupabaseService.signIn(
        identifier: credentials['username']!,
        password: credentials['password']!,
      );

      if (kDebugMode) print('✅ [SignInScreen] Login biometrik berhasil!');

      if (mounted) {
        // Periksa apakah ini login pertama dan tampilkan peringatan keamanan
        final isFirstLogin = await SecurityEducationService.isFirstLogin();

        if (isFirstLogin && mounted) {
          await SecurityWarningDialog.show(context);
          if (!mounted) return;
          await SecurityEducationService.markFirstLoginShown();
        }

        // Periksa apakah pengguna sudah melihat onboarding
        final hasSeenOnboarding = await OnboardingService.hasSeenOnboarding();

        if (!hasSeenOnboarding && mounted) {
          if (kDebugMode) {
            print(
              '📚 [SignInScreen] Pengguna baru (biometrik), menampilkan onboarding',
            );
          }

          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => OnboardingScreen(
                onFinish: () {
                  AuthGuard.navigateByRole(context);
                },
              ),
            ),
          );
        } else {
          if (mounted) {
            await AuthGuard.navigateByRole(context);
          }
        }
      }
    } catch (e) {
      if (kDebugMode) print('❌ [SignInScreen] Error login biometrik: $e');

      if (mounted) {
        String errorMessage = e.toString();

        // Bersihkan format pesan error
        errorMessage = errorMessage
            .replaceAll('Exception: ', '')
            .replaceAll('AuthException: ', '')
            .replaceAll('PostgrestException: ', '');

        // Tangani pesan error spesifik untuk login biometrik
        if (errorMessage.contains('Username not found') ||
            errorMessage.contains('Invalid login') ||
            errorMessage.contains('Invalid password') ||
            errorMessage.contains('Account configuration error')) {
          errorMessage =
              'Kredensial tersimpan tidak valid. Silakan login manual.';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(errorMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _handleGoogleSignIn() async {
    if (kDebugMode) print('🔵 [SignInScreen] Login Google dimulai');

    setState(() {
      _isLoading = true;
    });

    try {
      final success = await SocialAuthService.signInWithGoogle();

      if (!success) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Login Google gagal. Silakan coba lagi.'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (kDebugMode) print('❌ [SignInScreen] Error login Google: $e');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Terjadi kesalahan: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
