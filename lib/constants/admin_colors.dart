import 'package:material_ui/material_ui.dart';

/// Admin Dashboard UI Color Palette
class AdminColors {
  // Primary & Status Colors
  static const Color primary = Color(0xFF4880FF);
  static const Color primaryBlue = Color(0xFF4880FF);
  static const Color successGreen = Color(0xFF00B69B);
  static const Color errorRed = Color(0xFFF93C65);
  static const Color warningOrange = Color(0xFFFFA500);

  // Text Colors
  static const Color darkText = Color(0xFF202224);
  static const Color mediumText = Color(0xFF646464);
  static const Color lightText = Color(0xFF565656);
  static const Color placeholderText = Color(0xFF2B3034);

  // Background Colors
  static const Color white = Color(0xFFFFFFFF);
  static const Color lightGrayBg = Color(0xFFF5F6FA);
  static const Color tableHeaderBg = Color(0xFFF1F4F9);
  static const Color screenBg = Color(0xFFFCFDFD);

  // Border Colors
  static const Color borderGray = Color(0xFFE0E0E0);
  static const Color borderLight = Color(0xFFD5D5D5);

  // Stat Icon Colors
  static const Color userIcon = Color(0xFF4880FF);
  static const Color orderIcon = Color(0xFFFFA500);
  static const Color salesIcon = Color(0xFF00C4A1);
  static const Color pendingIcon = Color(0xFFFF6B6B);

  // Icon Backgrounds (with opacity)
  static final Color userIconBg = const Color(0xFF4880FF).withValues(alpha: 0.15);
  static final Color orderIconBg = const Color(0xFFFFA500).withValues(alpha: 0.15);
  static final Color salesIconBg = const Color(0xFF00C4A1).withValues(alpha: 0.15);
  static final Color pendingIconBg = const Color(0xFFFF6B6B).withValues(alpha: 0.15);

  // Delivered Status
  static const Color deliveredStatus = Color(0xFF00B69B);
  static const Color deliveredBg = Color(0xFFE6F9F5);

  // Compatibility getters
  static Color get background => screenBg;
  static Color get textPrimary => darkText;
  static Color get textSecondary => mediumText;
  static Color get border => borderGray;
  static Color get cardBackground => tableHeaderBg;
}
