/// Certificate Rotation Service
///
/// Manages SSL certificate pinning with support for certificate rotation.
/// Implements primary and backup pins to prevent service disruption during rotation.
// ignore_for_file: avoid_print
library;

import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import '../config/ssl_config.dart';
import 'error_tracking_service.dart';

/// Service for managing certificate rotation
class CertificateRotationService {
  /// Primary certificate pins (currently in use from SSLConfig)
  static List<String> get primaryPins => [SSLConfig.primaryCertificatePin];

  /// Backup certificate pins (for rotation from SSLConfig)
  static List<String> get backupPins => [
    SSLConfig.secondaryCertificatePin,
    if (SSLConfig.tertiaryCertificatePin.isNotEmpty)
      SSLConfig.tertiaryCertificatePin,
  ];

  /// Certificate expiry dates mapped to each pin
  static Map<String, DateTime> get certificateExpiry => {
    SSLConfig.primaryCertificatePin: DateTime(2026, 11, 24),
    SSLConfig.secondaryCertificatePin: DateTime(2029, 2, 20),
    if (SSLConfig.tertiaryCertificatePin.isNotEmpty)
      SSLConfig.tertiaryCertificatePin: DateTime(2028, 1, 28),
  };

  /// Get all valid certificate pins (primary + backup)
  static List<String> getAllValidPins() {
    return SSLConfig.certificatePins;
  }

  /// Get primary certificate pins currently in use.
  static List<String> getPrimaryPins() {
    return primaryPins;
  }

  /// Get backup certificate pins for rotation.
  static List<String> getBackupPins() {
    return backupPins;
  }

  /// Get all configured certificate pins.
  static List<String> getAllPins() {
    return getAllValidPins();
  }

  /// Check if any certificate is expiring soon
  ///
  /// [daysThreshold] Number of days before expiry to trigger alert (default: 30)
  /// Returns true if any certificate expires within the threshold
  static bool isCertificateExpiringSoon({int daysThreshold = 30}) {
    if (certificateExpiry.isEmpty) return false;

    final now = DateTime.now();

    for (final entry in certificateExpiry.entries) {
      final daysUntilExpiry = entry.value.difference(now).inDays;
      if (daysUntilExpiry <= daysThreshold) {
        return true;
      }
    }

    return false;
  }

  /// Get detailed expiry information for all certificates
  ///
  /// Returns a map of certificate pin to days remaining until expiry
  static Map<String, int> getCertificateExpiryDetails() {
    final now = DateTime.now();
    final details = <String, int>{};

    certificateExpiry.forEach((pin, expiry) {
      details[pin] = expiry.difference(now).inDays;
    });

    return details;
  }

  /// Validate certificate against configured pins
  ///
  /// Returns true if the certificate matches any primary or backup pin
  static bool validateCertificate(X509Certificate cert) {
    final certPins = _getCertificatePinFormats(cert);

    // Check against primary pins first
    for (final primary in primaryPins) {
      final cleanPrimary = primary.replaceFirst('sha256/', '').trim();
      if (certPins.contains(cleanPrimary) || certPins.contains(primary)) {
        if (kDebugMode) {
          print('✅ Certificate validated against PRIMARY pin');
        }
        return true;
      }
    }

    // Check against backup pins
    for (final backup in backupPins) {
      final cleanBackup = backup.replaceFirst('sha256/', '').trim();
      if (certPins.contains(cleanBackup) || certPins.contains(backup)) {
        if (kDebugMode) {
          print('⚠️ Certificate validated against BACKUP pin');
          print('This indicates certificate rotation has occurred');
        }

        // Log this event for monitoring
        _logBackupPinUsage(backup);
        return true;
      }
    }

    // Certificate not recognized
    if (kDebugMode) {
      print('❌ Certificate validation FAILED');
      print('Certificate pins checked: $certPins');
    }

    return false;
  }

  /// Extract SHA-256 pin formats (Base64 & Hex) from certificate
  static Set<String> _getCertificatePinFormats(X509Certificate cert) {
    try {
      final der = cert.der;
      final digest = sha256.convert(der);
      final b64 = base64.encode(digest.bytes);
      final hexUpper = digest.toString().toUpperCase();

      return {
        b64,
        'sha256/$b64',
        hexUpper,
        'sha256/$hexUpper',
      };
    } catch (e) {
      if (kDebugMode) {
        print('Error extracting certificate pin: $e');
      }
      return {};
    }
  }

  /// Log backup pin usage for monitoring
  static void _logBackupPinUsage(String pin) {
    if (kDebugMode) {
      print('📊 BACKUP PIN USED: ${pin.length > 20 ? pin.substring(0, 20) : pin}...');
      print('Action required: Update app with new primary pins');
    }

    ErrorTrackingService.logMessage(
      '[Security] Backup SSL certificate pin used — certificate rotation in effect',
      level: SentryLevel.warning,
      extra: {
        'pin': pin,
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
  }

  /// Perform rotation check and send alerts if needed
  ///
  /// Should be called periodically (e.g., daily) to check certificate status
  static Future<void> checkAndAlertRotation() async {
    if (isCertificateExpiringSoon(daysThreshold: 30)) {
      final details = getCertificateExpiryDetails();

      if (kDebugMode) {
        print('⚠️ ======================================');
        print('⚠️ CERTIFICATE ROTATION ALERT');
        print('⚠️ ======================================');

        details.forEach((pin, daysRemaining) {
          final displayPin = pin.length > 20 ? pin.substring(0, 20) : pin;
          print('⚠️ Pin: $displayPin...');
          print('⚠️ Days remaining: $daysRemaining');
          print('⚠️ ');
        });

        print('⚠️ Action Required:');
        print('⚠️ 1. Request new certificate from CA');
        print('⚠️ 2. Add new pin to backupPins');
        print('⚠️ 3. Deploy app update');
        print('⚠️ 4. Install new certificate on server');
        print('⚠️ 5. Move new pin to primaryPins');
        print('⚠️ ======================================');
      }

      ErrorTrackingService.logMessage(
        '[Security Alert] SSL Certificate is expiring soon within 30 days',
        level: SentryLevel.warning,
        extra: {
          'details': details,
          'timestamp': DateTime.now().toIso8601String(),
        },
      );
    }
  }

  /// Get rotation status report
  static String getRotationStatusReport() {
    final buffer = StringBuffer();
    buffer.writeln('Certificate Rotation Status Report');
    buffer.writeln('=' * 50);
    buffer.writeln();

    buffer.writeln('Primary Pins: ${primaryPins.length}');
    buffer.writeln('Backup Pins: ${backupPins.length}');
    buffer.writeln();

    final details = getCertificateExpiryDetails();
    if (details.isNotEmpty) {
      buffer.writeln('Certificate Expiry Details:');
      details.forEach((pin, days) {
        final status = days <= 30 ? '⚠️ EXPIRING SOON' : '✅ OK';
        final displayPin = pin.length > 30 ? pin.substring(0, 30) : pin;
        buffer.writeln('  $displayPin... : $days days ($status)');
      });
    } else {
      buffer.writeln('No expiry dates configured');
    }

    buffer.writeln();
    buffer.writeln('=' * 50);

    return buffer.toString();
  }
}
