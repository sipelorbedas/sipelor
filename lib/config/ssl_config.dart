import 'package:flutter/foundation.dart';

/// SSL Certificate Pinning Configuration
///
/// This configuration contains SHA-256 hashes of SSL certificates
/// used to prevent Man-in-the-Middle (MITM) attacks.
///
/// SECURITY NOTES:
/// - Certificates are pinned for production builds only
/// - Development builds bypass pinning for easier debugging
/// - Multiple pins are used for certificate rotation
///
/// MAINTENANCE:
/// - Check certificate expiry every 6 months
/// - Update pins before certificate rotation
/// - Always maintain at least 2 valid pins (current + backup)
///
/// Last Updated: 2026-10-07
/// Next Review: 2026-11-10 (CRITICAL - Before certificate expires on 2026-11-24)
class SSLConfig {
  // ==================== Environment Detection ====================

  /// Check if running in production mode
  static bool get isProduction {
    return kReleaseMode;
  }

  /// Check if running in development mode
  static bool get isDevelopment {
    return kDebugMode;
  }

  // ==================== SSL Pinning Configuration ====================

  /// Enable SSL certificate pinning
  ///
  /// Production: true (enforced)
  /// Development: false (bypass for debugging)
  static bool get sslPinningEnabled {
    // Always enable in production
    if (isProduction) {
      return true;
    }

    // In development, can be toggled via environment variable
    const devPinning = String.fromEnvironment('ENABLE_SSL_PINNING');
    return devPinning.toLowerCase() == 'true';
  }

  // ==================== Certificate Pins ====================

  /// Supabase domain for certificate pinning
  static const String supabaseDomain = 'gbhprmibbcqfwjgrkfzq.supabase.co';

  /// Primary certificate SHA-256 fingerprint (Leaf SPKI)
  ///
  /// Extracted: 2026-10-07
  /// Issuer: Google Trust Services (WE1)
  /// Subject: CN=supabase.co
  /// Valid: 2026-08-26 → 2026-11-24
  ///
  /// ⚠️  EXPIRY ALERT: Certificate expires 2026-11-24
  /// ACTION: Must be updated before 2026-11-10!
  static const String primaryCertificatePin =
      'sha256/yyBDqvMo9Jc2CwnVJBDj8TE8u5xHielbUS/+h7VM2xs=';

  /// Secondary certificate SHA-256 fingerprint (Intermediate CA)
  ///
  /// Google Trust Services WE1 Intermediate CA — provides fallback during rotation.
  /// Valid: 2023-12-13 → 2029-02-20
  /// This is stable and supports certificate rotation without code changes.
  /// Referensi: https://pki.goog/repository/
  static const String secondaryCertificatePin =
      'sha256/kIdp6NNEd8wsugYyyIYFsi1ylMCED3hZbSR8ZFsa/A4=';

  /// Tertiary certificate SHA-256 fingerprint (Root CA Fallback)
  ///
  /// Google Trust Services GTS Root R4
  /// Valid: 2023-11-15 → 2028-01-28
  static const String tertiaryCertificatePin =
      'sha256/mEflZT5enoR1FuXLgYYGqnVEoZvmf9c2bVBpiOjYQ0c=';

  /// All certificate pins to check
  ///
  /// At least one of these must match for connection to succeed.
  /// Invalid pins (empty strings) are automatically filtered out.
  static List<String> get certificatePins => [
    primaryCertificatePin,
    secondaryCertificatePin,
    if (tertiaryCertificatePin.isNotEmpty) tertiaryCertificatePin,
  ];

  // ==================== Pinning Rules ====================

  /// Domains that require certificate pinning
  static List<String> get pinnedDomains => [
    supabaseDomain,
    '*.supabase.co', // All Supabase subdomains
  ];

  /// Timeout for SSL handshake (seconds)
  static const int sslHandshakeTimeout = 10;

  /// Allow connection on pinning failure in development
  static bool get allowBypassOnFailure => isDevelopment;

  // ==================== Certificate Information ====================

  /// Get certificate information summary
  static Map<String, dynamic> getCertificateInfo() {
    return {
      'ssl_pinning_enabled': sslPinningEnabled,
      'environment': isProduction ? 'production' : 'development',
      'pinned_domain': supabaseDomain,
      'primary_pin': '${primaryCertificatePin.substring(0, 20)}...',
      'secondary_pin': '${secondaryCertificatePin.substring(0, 20)}...',
      'total_pins': certificatePins.length,
      'last_updated': '2026-10-07',
      'next_review': '2026-11-10',
      'expiry_date': '2026-11-24',
      'days_until_expiry': DateTime(2026, 11, 24).difference(DateTime.now()).inDays,
    };
  }

  /// Get certificate expiry warning
  static String? getCertificateExpiryWarning() {
    final now = DateTime.now();
    // ⚠️ Current certificate expires 2026-11-24
    final certificateExpiry = DateTime(2026, 11, 24);
    final criticalReviewDate = DateTime(2026, 11, 10); // 2 weeks before expiry

    final daysUntilExpiry = certificateExpiry.difference(now).inDays;
    final daysUntilCritical = criticalReviewDate.difference(now).inDays;

    if (daysUntilExpiry < 0) {
      return '🔴 CRITICAL: Certificate has EXPIRED! Update pin immediately.';
    } else if (daysUntilCritical < 0) {
      return '🔴 CRITICAL: Certificate renewal OVERDUE! Deploy updated pins immediately.';
    } else if (daysUntilExpiry < 7) {
      return '🔴 URGENT: Certificate expires in $daysUntilExpiry days. Deploy update NOW.';
    } else if (daysUntilExpiry < 14) {
      return '🟠 HIGH: Certificate expires in $daysUntilExpiry days. Prepare for renewal.';
    } else if (daysUntilExpiry < 30) {
      return 'ℹ️ Certificate expires in $daysUntilExpiry days. Plan renewal soon.';
    }

    return null;
  }

  // ==================== Validation ====================

  /// Validate SSL configuration
  static bool validate() {
    // Must have at least 2 pins for redundancy
    if (certificatePins.length < 2) {
      if (kDebugMode) {
        print(
          '❌ [SSLConfig] Warning: Less than 2 certificate pins configured',
        );
      }
      return false;
    }

    // All pins must be in correct format
    for (final pin in certificatePins) {
      if (!pin.startsWith('sha256/')) {
        if (kDebugMode) {
          print('❌ [SSLConfig] Invalid pin format: $pin');
        }
        return false;
      }
    }

    // Check expiry warning - CRITICAL in production
    final warning = getCertificateExpiryWarning();
    if (warning != null) {
      if (kDebugMode) {
        print('[SSLConfig] $warning');
      }
      // In production, log critical warnings
      if (isProduction && warning.startsWith('🔴')) {
        debugPrint('[SSLConfig] $warning');
      }
    }

    return true;
  }
}
