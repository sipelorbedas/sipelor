import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../constants/app_colors.dart';
import '../../constants/app_text_styles.dart';
import '../../widgets/custom_input_field.dart';
import '../../widgets/animated_gradient_button.dart';
import '../../utils/password_validator.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _identityController;
  late TextEditingController _newPasswordController;
  late TextEditingController _confirmPasswordController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _identityController = TextEditingController();
    _newPasswordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
  }

  @override
  void dispose() {
    _identityController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleResetPassword() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final identity = _identityController.text.trim();
      final newPassword = _newPasswordController.text.trim();

      if (kDebugMode) {
        print('🔑 [ForgotPasswordScreen] Attempting direct password reset for: $identity');
      }

      // Call the database function to reset password directly without email validation
      final response = await Supabase.instance.client.rpc(
        'reset_user_password_direct',
        params: {
          'input_identity': identity,
          'new_password': newPassword,
        },
      );

      final isSuccess = response['success'] as bool? ?? false;
      final message = response['message'] as String? ?? 'Gagal memproses permintaan';

      if (!mounted) return;

      if (isSuccess) {
        if (kDebugMode) {
          print('✅ [ForgotPasswordScreen] Password reset successful');
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(child: Text(message)),
              ],
            ),
            backgroundColor: Colors.green.shade600,
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );

        // Small delay, then go back to login screen
        await Future.delayed(const Duration(seconds: 1));
        if (mounted) {
          Navigator.of(context).pop();
        }
      } else {
        if (kDebugMode) {
          print('❌ [ForgotPasswordScreen] Reset failed: $message');
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(child: Text(message)),
              ],
            ),
            backgroundColor: Colors.red.shade600,
            duration: const Duration(seconds: 4),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ [ForgotPasswordScreen] Error: $e');
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error_outline, color: Colors.white),
                const SizedBox(width: 12),
                Expanded(child: Text('Terjadi kesalahan: ${e.toString().replaceAll('Exception: ', '')}')),
              ],
            ),
            backgroundColor: Colors.red.shade600,
            duration: const Duration(seconds: 4),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final topPadding = MediaQuery.of(context).padding.top;
    final bottomPadding = MediaQuery.of(context).padding.bottom;
    final availableHeight = screenHeight - topPadding - bottomPadding;

    return Scaffold(
      backgroundColor: AppColors.whiteBg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: availableHeight),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 10),
                    Image.asset(
                      'assets/images/sipelor.png',
                      width: 130,
                      height: 130,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Lupa Kata Sandi',
                      style: AppTextStyles.lightHeadingLarge,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Ubah kata sandi akun Anda secara langsung tanpa verifikasi email.',
                      style: AppTextStyles.lightLabelText,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),

                    // Username / Email Field
                    CustomInputField(
                      label: 'Username atau Email',
                      placeholder: 'Masukkan username atau email Anda',
                      iconPath: 'assets/icons/user_icon.svg',
                      controller: _identityController,
                      isLightTheme: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Username atau Email tidak boleh kosong';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // New Password Field
                    CustomInputField(
                      label: 'Kata Sandi Baru',
                      placeholder: '••••••••',
                      iconPath: 'assets/icons/lock_icon.svg',
                      isPassword: true,
                      controller: _newPasswordController,
                      isLightTheme: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Kata sandi baru tidak boleh kosong';
                        }
                        return PasswordValidator.validate(value, isSignUp: true);
                      },
                    ),
                    const SizedBox(height: 20),

                    // Confirm New Password Field
                    CustomInputField(
                      label: 'Konfirmasi Kata Sandi Baru',
                      placeholder: '••••••••',
                      iconPath: 'assets/icons/lock_icon.svg',
                      isPassword: true,
                      controller: _confirmPasswordController,
                      isLightTheme: true,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Konfirmasi kata sandi tidak boleh kosong';
                        }
                        if (value != _newPasswordController.text) {
                          return 'Kata sandi tidak cocok';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 32),

                    // Submit Button
                    AnimatedGradientButton(
                      text: 'Ubah Kata Sandi',
                      onPressed: _handleResetPassword,
                      isLoading: _isLoading,
                      gradientColors: const [
                        Color.fromARGB(255, 0, 113, 72),
                        Color.fromARGB(255, 0, 117, 164),
                      ],
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
