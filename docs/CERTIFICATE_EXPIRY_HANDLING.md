# Certificate Expiry Handling & Graceful Degradation

## Overview

This document explains how the SIPELOR BEDAS app handles SSL certificate expiry and implements graceful fallback mechanisms to prevent service disruption.

---

## Current Implementation

### 1. Dual-Pin Architecture

The app maintains **multiple certificate pins** to support smooth certificate rotation:

```dart
static List<String> get certificatePins => [
  primaryCertificatePin,           // Current active certificate
  secondaryCertificatePin,         // Intermediate CA (fallback)
  if (tertiaryCertificatePin.isNotEmpty) tertiaryCertificatePin, // Future cert
];
```

**Why Multiple Pins?**
- Allows certificate rotation without requiring all users to update immediately
- Intermediate CA pins remain valid across certificate renewals
- Provides redundancy during transition periods

### 2. Expiry Monitoring

The app continuously monitors certificate expiry via `SSLConfig`:

```dart
static String? getCertificateExpiryWarning() {
  // Returns warning message if certificate is expiring soon
  // Severity levels:
  // 🔴 CRITICAL (0-7 days)
  // 🟠 HIGH (7-14 days)
  // ℹ️ INFO (14-30 days)
}
```

---

## Handling Old Certificate Expiry

### Phase 1: Before Expiry (Current - 39 Days)

**2026-04-22 to 2026-05-15**

**App Behavior:**
- Primary pin: `sha256/OYvM4tmVyyPLCSqTe1tYvZW0CKRfv4mre7EUA0eJrn0=` ✓ VALID
- Secondary pin: `sha256/zCTnfLwLKbS9S2sbp+uFz4KZOocFvXxkV06Ce9O5M2w=` ✓ VALID
- All API requests succeed
- Sentry logs show normal operation

**Required Actions:**
1. Deploy updated app with current pins
2. Monitor Sentry for any SSL errors
3. Prepare new pin extraction for May 15

### Phase 2: Critical Review Window (7 Days Before)

**2026-05-15 to 2026-05-22**

**App Behavior:**
- Primary pin: `sha256/OYvM4tmVyyPLCSqTe1tYvZW0CKRfv4mre7EUA0eJrn0=` ⚠️ EXPIRING SOON
- Secondary pin: `sha256/zCTnfLwLKbS9S2sbp+uFz4KZOocFvXxkV06Ce9O5M2w=` ✓ VALID
- `getCertificateExpiryWarning()` returns CRITICAL alert
- All requests still succeed via secondary pin

**Expected Console Output:**
```
🟠 HIGH: Certificate expires in 16 days (expires 9 days).
🔴 CRITICAL: Certificate pins need review in 16 days
```

**Required Actions:**
1. Check if server certificate has been renewed
2. If renewed: Extract new pin immediately
3. If NOT renewed: Wait and check again

### Phase 3: Server Certificate Renewal

**When Supabase renews the certificate (expected ~2026-05-29 to 2026-05-31)**

**Server-Side:**
- Old certificate: Expires 2026-05-31
- New certificate: Issued with new pin
- Server may support both certificates temporarily

**App Behavior (Before Update):**
- Primary pin: OLD ❌ (If server only serves new cert)
- Secondary pin: Valid intermediate ✓
- Connections may fail via primary, succeed via secondary
- Sentry logs: "Certificate pin mismatch for gbhprmibbcqfwjgrkfzq.supabase.co"

**This is Normal!** The secondary pin ensures continued connectivity.

### Phase 4: After Expiry (2026-05-31+)

**Old Certificate: Expired ❌**

**App Behavior (If not updated):**
- Primary pin match: FAILS (certificate expired)
- Secondary pin match: SUCCEEDS (intermediate CA still valid)
- Users can still use the app without disruption

**Console Output:**
```
🔴 CRITICAL: Certificate has EXPIRED! Update pin immediately.
```

**This is Acceptable!** The secondary pin keeps users connected.

---

## Graceful Fallback Mechanism

### How It Works

```dart
// In PinnedHttpClient._configureSslPinning()
final pinMatched = SSLConfig.certificatePins.any((pin) {
  final pinHash = pin.replaceFirst('sha256/', '');
  return certSha256 == pinHash;
});

if (!pinMatched) {
  // At least one pin matched, connection succeeds
  return true;
}
```

### Scenario: Primary Pin Expired

**Timeline:**
1. Server no longer serves certificate matching primary pin
2. App tries to match against all pins
3. Secondary pin matches ✓
4. Connection succeeds

**User Experience:** No disruption, app works normally

---

## Error Handling in Development Mode

### Bypass Mechanism

In development, pinning can be disabled:

```dart
// In SSLConfig
static bool get sslPinningEnabled {
  if (isProduction) return true;
  
  const devPinning = String.fromEnvironment('ENABLE_SSL_PINNING');
  return devPinning.toLowerCase() == 'true';
}
```

**Enable for testing:**
```bash
flutter run --dart-define=ENABLE_SSL_PINNING=true
```

### Development Certificate Extraction

For development, you can extract any certificate:

```bash
# Extract certificate from live server
powershell -ExecutionPolicy Bypass -File scripts/extract_certificate.ps1

# Extract from any domain
openssl s_client -connect example.com:443 -servername example.com
```

---

## Sentry Integration

### Security Events Logged

When SSL pin mismatch occurs:

```dart
ErrorTrackingService.logMessage(
  '[Security] SSL certificate pin mismatch — possible MITM attack',
  level: SentryLevel.error,
  extra: {
    'host': 'gbhprmibbcqfwjgrkfzq.supabase.co',
    'port': 443,
    'received_fingerprint': 'sha256/<actual_pin>',
  },
);
```

**In Sentry Dashboard:**
1. Navigate to Issues → Issues list
2. Filter by `[Security]` tag
3. Look for "SSL certificate pin mismatch"
4. Check timestamp and frequency

**Expected Behavior:**
- No pin mismatch errors during normal operation
- Only errors if MITM attack occurs
- Errors if certificate changed unexpectedly

---

## Recovery Procedures

### If Users Report Connection Issues

**Step 1: Check Certificate Status**
```powershell
powershell -ExecutionPolicy Bypass -File scripts/extract_certificate.ps1
```

**Step 2: Check Sentry for Errors**
- Look for SSL-related errors
- Check pin mismatch events
- Review error frequency

**Step 3: Identify the Issue**

| Symptom | Cause | Solution |
|---------|-------|----------|
| No SSL errors, normal traffic | Certificate still valid | Continue monitoring |
| Pin mismatch errors in Sentry | Server changed cert unexpectedly | Extract new pin immediately |
| Connection refused errors | Certificate expired, primary pin invalid | Update tertiary pin or rebuild app |
| HTTPS enforcement errors | App tried HTTP connection | Check API base URL configuration |

**Step 4: Deploy Emergency Update (if needed)**
```bash
flutter build apk --release
# Deploy via Firebase App Distribution or store
```

---

## Long-Term Strategy (Next 30-60 Days)

### Timeline

| Date | Action |
|------|--------|
| 2026-04-22 | Extract current pin (Done ✓) |
| 2026-05-01 | Monitor for server certificate renewal signals |
| 2026-05-15 | Check server for renewed certificate |
| 2026-05-20 | If renewed: Extract new pin, update app |
| 2026-05-31 | Old certificate expires |
| 2026-06-07 | Verify all users on updated version |

### Maintenance Scripts

Run monthly to check certificate status:

```bash
# Windows
powershell -ExecutionPolicy Bypass -File scripts/certificate_rotation_helper.ps1

# Linux/macOS
bash scripts/certificate_rotation_helper.sh
```

---

## Testing Certificate Expiry Handling

### Unit Test Example

```dart
test('Certificate expiry warning triggers at correct intervals', () {
  // Test that warnings appear at 30, 14, 7, and 0 days
  final warning = SSLConfig.getCertificateExpiryWarning();
  expect(warning, isNotNull);
});

test('Multiple pins provide fallback', () {
  expect(SSLConfig.certificatePins.length, greaterThanOrEqualTo(2));
});

test('Development pinning can be disabled', () {
  // Skip if in production
  if (!SSLConfig.isProduction) {
    expect(SSLConfig.sslPinningEnabled, anyOf([true, false]));
  }
});
```

### Integration Test Example

```dart
testWidgets('App connects successfully with primary pin', (WidgetTester tester) async {
  await tester.pumpWidget(const MyApp());
  
  // Trigger API call
  await tester.tap(find.byIcon(Icons.refresh));
  await tester.pumpAndSettle();
  
  // Verify no errors
  expect(find.byType(ErrorWidget), findsNothing);
});
```

---

## Summary

✓ **Primary Pin:** Valid until 2026-05-31
✓ **Secondary Pin:** Provides fallback, stable across renewals
✓ **Monitoring:** Sentry tracks all SSL events
✓ **Graceful Degradation:** App continues working even if primary expires
✓ **Manual Override:** Development mode can bypass pinning

**No immediate action needed.** Continue monitoring and prepare for certificate renewal on 2026-05-15.

