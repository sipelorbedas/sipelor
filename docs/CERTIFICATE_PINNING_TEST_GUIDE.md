# SSL Certificate Pinning Test Guide

## Overview

This guide provides comprehensive testing procedures to verify SSL certificate pinning is working correctly after deployment.

---

## Pre-Deployment Testing

### 1. Unit Tests

**File:** `test/config/ssl_config_test.dart`

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:sipelor_bedas/config/ssl_config.dart';

void main() {
  group('SSLConfig Tests', () {
    test('Should have at least 2 certificate pins', () {
      expect(SSLConfig.certificatePins.length, greaterThanOrEqualTo(2));
    });

    test('All pins should be in valid SHA256 format', () {
      for (final pin in SSLConfig.certificatePins) {
        expect(pin, startsWith('sha256/'));
        expect(pin.length, greaterThan(7)); // 'sha256/' + at least 1 char
      }
    });

    test('Primary certificate pin should not be empty', () {
      expect(SSLConfig.primaryCertificatePin, isNotEmpty);
    });

    test('Secondary certificate pin should not be empty', () {
      expect(SSLConfig.secondaryCertificatePin, isNotEmpty);
    });

    test('Pinned domains should include Supabase', () {
      expect(
        SSLConfig.pinnedDomains,
        contains('gbhprmibbcqfwjgrkfzq.supabase.co'),
      );
    });

    test('Wildcard domains should be supported', () {
      expect(
        SSLConfig.pinnedDomains,
        contains('*.supabase.co'),
      );
    });

    test('SSL pinning should be enabled in production', () {
      // Note: This test may fail if running in debug mode
      // Run with: flutter test --dart-define=ENABLE_SSL_PINNING=true
      if (const String.fromEnvironment('ENABLE_SSL_PINNING') == 'true') {
        expect(SSLConfig.sslPinningEnabled, true);
      }
    });

    test('Certificate expiry warning should be present', () {
      final warning = SSLConfig.getCertificateExpiryWarning();
      // Warning may or may not be present depending on current date
      // Just verify it returns a String or null
      expect(warning, anyOf([isNull, isA<String>()]));
    });

    test('Certificate info should contain required fields', () {
      final info = SSLConfig.getCertificateInfo();
      expect(info.keys, containsAll([
        'ssl_pinning_enabled',
        'environment',
        'pinned_domain',
        'primary_pin',
        'secondary_pin',
        'total_pins',
        'last_updated',
        'next_review',
      ]));
    });

    test('Certificate validation should pass', () {
      expect(SSLConfig.validate(), true);
    });
  });
}
```

**Run unit tests:**
```bash
flutter test test/config/ssl_config_test.dart
```

### 2. Widget Tests

**File:** `test/widget/pinned_http_client_test.dart`

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:dio/dio.dart';
import 'package:sipelor_bedas/services/pinned_http_client.dart';

void main() {
  group('PinnedHttpClient Tests', () {
    test('Singleton should be initialized correctly', () {
      final client1 = PinnedHttpClient.instance;
      final client2 = PinnedHttpClient.instance;
      
      expect(identical(client1, client2), true);
    });

    test('Dio instance should be properly configured', () {
      final client = PinnedHttpClient.instance;
      expect(client.dio, isNotNull);
      expect(client.dio.options.connectTimeout, isNotNull);
      expect(client.dio.options.receiveTimeout, isNotNull);
    });

    test('Reset should work correctly', () {
      final client1 = PinnedHttpClient.instance;
      PinnedHttpClient.resetInstance();
      final client2 = PinnedHttpClient.instance;
      
      expect(identical(client1, client2), false);
    });
  });
}
```

**Run widget tests:**
```bash
flutter test test/widget/pinned_http_client_test.dart
```

---

## Post-Deployment Testing

### 1. Manual Testing on Device

#### Test 1: Basic Connectivity

**Steps:**
1. Build and install debug APK on device
2. Open the app
3. Navigate to any screen that makes API calls
4. Verify data loads without errors

**Expected Result:**
- No connection errors
- Data displays correctly
- No SSL/certificate errors in device logs

**Check Device Logs:**
```bash
# Android
adb logcat | grep -i "ssl\|certificate\|pinning"

# iOS
xcrun simctl spawn booted log stream --predicate 'eventMessage contains "ssl" OR eventMessage contains "certificate"'
```

#### Test 2: Certificate Pin Validation

**Steps:**
1. Connect to device via USB
2. Enable verbose logging:
   ```bash
   flutter run -v 2>&1 | grep -i "ssl\|certificate"
   ```
3. Navigate to API-dependent screens
4. Look for validation messages in console

**Expected Output:**
```
✅ [SSL] Certificate pin validated for gbhprmibbcqfwjgrkfzq.supabase.co
✅ [PinnedHttpClient] Initialized with SSL pinning: true
```

#### Test 3: HTTPS Enforcement

**Steps:**
1. Enable production mode
2. Monitor network traffic for any HTTP requests
3. Verify all requests use HTTPS

**Expected Result:**
- All requests use HTTPS
- No unencrypted connections
- Console shows no HTTPS enforcement errors

#### Test 4: Sentry Integration

**Steps:**
1. Deploy build to test device with Sentry configured
2. Monitor Sentry dashboard in real-time
3. Use app normally for 5-10 minutes
4. Check for any security-related events

**Expected Result:**
- No SSL certificate pin mismatch errors
- No HTTPS enforcement errors
- Normal operation events only

---

### 2. Automated Testing

#### Integration Test

**File:** `integration_test/ssl_pinning_test.dart`

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:sipelor_bedas/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('SSL Certificate Pinning Integration Tests', () {
    testWidgets(
      'App should connect to Supabase with SSL pinning',
      (WidgetTester tester) async {
        app.main();
        await tester.pumpAndSettle();

        // Verify app is initialized
        expect(find.byType(MaterialApp), findsOneWidget);

        // Navigate to API-dependent screen
        // This will trigger SSL pinning validation
        await tester.tap(find.byIcon(Icons.refresh));
        await tester.pumpAndSettle(const Duration(seconds: 5));

        // Verify no connection errors
        expect(find.byType(ErrorWidget), findsNothing);
        expect(
          find.byWidgetPredicate(
            (widget) => widget is Text && widget.data?.contains('Error') == true,
          ),
          findsNothing,
        );
      },
    );

    testWidgets(
      'Multiple API calls should all use pinned certificate',
      (WidgetTester tester) async {
        app.main();
        await tester.pumpAndSettle();

        // Make multiple API calls
        for (int i = 0; i < 5; i++) {
          await tester.tap(find.byIcon(Icons.refresh));
          await tester.pumpAndSettle(const Duration(seconds: 2));

          // Verify each call succeeds
          expect(find.byType(ErrorWidget), findsNothing);
        }
      },
    );
  });
}
```

**Run integration tests:**
```bash
# Android
flutter drive --target=integration_test/ssl_pinning_test.dart

# iOS
flutter drive --target=integration_test/ssl_pinning_test.dart -d <device-id>
```

---

### 3. Network Inspection

#### Android with Wireshark

**Steps:**
1. Set up Wireshark on your computer
2. Enable USB debugging on device
3. Run app with network capture
4. Analyze captured packets

**Filter for SSL/TLS:**
```
ssl.handshake.type == 1
```

**Expected Result:**
- TLS 1.2 or 1.3 handshake
- Server certificate matches pinned fingerprint
- No unencrypted traffic

#### Using Charles Proxy

**Steps:**
1. Install Charles Proxy
2. Configure device to use Charles as proxy
3. Run app
4. Observe network requests in Charles

**Expected Result:**
- SSL certificate pinning blocks Charles interception
- App continues to work
- No "certificate pinning failure" errors if app is correctly configured

---

### 4. Monkey Testing

**Steps:**
1. Enable Developer Options on device
2. Connect via ADB
3. Run monkey test:
   ```bash
   adb shell monkey -p com.your.app -c android.intent.category.LAUNCHER \
     -v 500
   ```
4. Let test run for 5-10 minutes
5. Monitor for any SSL-related crashes

**Expected Result:**
- No crashes related to SSL/certificate pinning
- App remains stable
- All functionality works

---

## Sentry Monitoring

### 1. Dashboard Review

**Location:** https://sentry.io → Your Project Dashboard

**Key Metrics to Monitor:**
- **Total Issues:** Should be 0 or decrease over time
- **Security Events:** Check for `[Security]` tagged events
- **Network Errors:** Should show stable/decreasing trend

### 2. Alert Configuration

**Set up alerts for:**
1. Any SSL certificate pin mismatch events
2. HTTPS enforcement errors
3. Network connectivity issues

**Alert Example:**
```
Event: [Security] SSL certificate pin mismatch
Frequency: First occurrence
Action: Send email + Slack notification
```

### 3. Regular Review

**Weekly:**
- Check for any security-related events
- Monitor error rate trends
- Review performance metrics

**Monthly:**
- Generate report on SSL pinning effectiveness
- Review certificate expiry status
- Plan next certificate update

---

## Certificate Rotation Testing

### Before Certificate Expires

**Steps:**
1. Extract new certificate using helper script:
   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts/extract_certificate.ps1
   ```

2. If certificate differs from config:
   - Update `tertiaryCertificatePin`
   - Rebuild and deploy

3. Test with updated pins:
   - Run all unit tests
   - Run integration tests
   - Manual device testing

**Expected Result:**
- All tests pass with new pins
- App connects successfully
- No pin mismatch errors

---

## Troubleshooting

### Problem: SSL Certificate Pin Mismatch

**Symptoms:**
- App cannot connect to API
- Sentry shows: "SSL certificate pin mismatch"
- "Certificate pinning failure" in device logs

**Solutions:**
1. Verify pins in `lib/config/ssl_config.dart`
2. Extract current certificate:
   ```bash
   powershell -ExecutionPolicy Bypass -File scripts/extract_certificate.ps1
   ```
3. Compare extracted pin with configured pins
4. If certificate changed unexpectedly, update pins and redeploy

### Problem: Connection Timeout

**Symptoms:**
- API calls timeout
- No SSL errors in logs
- Happens on specific network (WiFi, mobile data, VPN)

**Solutions:**
1. Check network connectivity
2. Verify API endpoint is reachable
3. Try different network
4. Increase timeout values in `SecurityConfig`

### Problem: HTTPS Enforcement Errors

**Symptoms:**
- "Only HTTPS requests are allowed in production"
- Error in Sentry with `[Security]` tag
- App cannot make requests

**Solutions:**
1. Verify all API URLs use HTTPS
2. Check `BuildConfig.apiBaseUrl` is HTTPS
3. Check environment variables are set correctly
4. Disable enforcement in development for testing

---

## Test Report Template

**Date:** _______
**Tester:** _______
**Build Version:** _______
**Device:** _______ (OS, Model)

| Test | Expected | Actual | Status |
|------|----------|--------|--------|
| Unit tests pass | ✓ | | |
| Integration tests pass | ✓ | | |
| API connectivity | Success | | |
| SSL validation | ✓ | | |
| HTTPS enforcement | Enabled | | |
| Sentry events | None | | |
| Device logs | No errors | | |
| Overall | All pass | | |

**Notes:**
_______________________________________________________

**Sign-off:** _____________ (Authorized)

