# SSL Certificate Pin Deployment Guide

## Overview
This guide provides step-by-step instructions for deploying updated SSL certificate pins to production.

**Current Certificate Status:**
- Domain: `gbhprmibbcqfwjgrkfzq.supabase.co`
- Expires: 2026-05-31 (39 days remaining)
- Critical Update Deadline: 2026-05-15

---

## Pre-Deployment Checklist

- [ ] Certificate pin extracted and verified
- [ ] Configuration updated in `lib/config/ssl_config.dart`
- [ ] All tests pass locally
- [ ] Build configuration reviewed
- [ ] Sentry monitoring configured
- [ ] Rollback plan prepared
- [ ] Team notified of deployment

---

## Deployment Steps

### 1. Update Configuration
The configuration has already been updated with:
```dart
/// Primary certificate SHA-256 fingerprint
static const String primaryCertificatePin =
    'sha256/OYvM4tmVyyPLCSqTe1tYvZW0CKRfv4mre7EUA0eJrn0=';

/// Secondary certificate SHA-256 fingerprint (Intermediate CA)
static const String secondaryCertificatePin =
    'sha256/zCTnfLwLKbS9S2sbp+uFz4KZOocFvXxkV06Ce9O5M2w=';
```

### 2. Build Release APK

```bash
# Clean previous builds
flutter clean

# Get dependencies
flutter pub get

# Build release APK with platform-specific settings
flutter build apk --release \
  --dart-define=SUPABASE_URL=https://gbhprmibbcqfwjgrkfzq.supabase.co \
  --dart-define-from-file=.env

# For iOS
flutter build ios --release \
  --dart-define=SUPABASE_URL=https://gbhprmibbcqfwjgrkfzq.supabase.co \
  --dart-define-from-file=.env
```

### 3. Test SSL Pinning

**On Emulator/Simulator:**
```bash
# Run with SSL pinning enabled
flutter run -d <device-id> \
  --dart-define=ENABLE_SSL_PINNING=true \
  --release
```

**Manual Tests:**
1. Open app and navigate to API-dependent screens
2. Verify data loads without errors
3. Check device logs for SSL validation messages
4. Monitor Sentry for any pin mismatch alerts

### 4. Staged Deployment

**Phase 1: Internal Testing (Day 1-2)**
- Deploy to test group or beta testers
- Monitor Sentry closely
- Collect feedback on functionality

**Phase 2: Gradual Rollout (Day 3-7)**
- Release to 10% of users
- Monitor error rates and network issues
- Verify SSL validation in production

**Phase 3: Full Release (Day 8+)**
- Release to 100% of users
- Continue monitoring for 48 hours
- Keep rollback plan ready

### 5. Monitoring

**Sentry Alerts to Monitor:**
- `[Security] SSL certificate pin mismatch`
- `[Security] HTTPS enforcement: blocked insecure request`
- Network errors related to SSL

**Expected Behavior:**
- Increased traffic to Supabase API
- All requests should succeed with no pin mismatch errors
- No connection timeouts

### 6. Rollback Plan

If certificate pins are causing issues:

```bash
# Revert to previous version
git revert HEAD --no-edit

# Rebuild and redeploy
flutter build apk --release
```

---

## Post-Deployment Verification

### 1. Certificate Chain Validation

Run the verification script to confirm pins are correct:

```powershell
# Windows
powershell -ExecutionPolicy Bypass -File scripts/certificate_rotation_helper.ps1

# Linux/macOS
bash scripts/certificate_rotation_helper.sh
```

Expected output:
```
Domain             : gbhprmibbcqfwjgrkfzq.supabase.co
Issuer             : CN=WE1, O=Google Trust Services, C=US
SHA-256 Fingerprint: sha256/OYvM4tmVyyPLCSqTe1tYvZW0CKRfv4mre7EUA0eJrn0=
STATUS: OK - Certificate valid for X days
RESULT: Pins match! Configuration is up to date.
```

### 2. Application Health Check

Monitor key metrics:
- **API Success Rate:** Should be 100%
- **Connection Failures:** Should be 0
- **SSL Errors in Logs:** Should be 0
- **User Reports:** No network-related issues

### 3. Sentry Dashboard Review

1. Go to Sentry project dashboard
2. Check for any new errors or warnings
3. Monitor error rate trend (should be stable)
4. Review security-related events

---

## Certificate Renewal (30 days before expiry)

When approaching 2026-05-15, follow this process:

### Check for Server-Side Certificate Update

```powershell
# Run the extraction script
powershell -ExecutionPolicy Bypass -File scripts/extract_certificate.ps1
```

If the certificate pin differs from config:

```dart
// Update tertiaryCertificatePin in lib/config/ssl_config.dart
static const String tertiaryCertificatePin =
    'sha256/<NEW_PIN_FROM_EXTRACTION>';
```

Then repeat the deployment steps above.

---

## Emergency Procedures

### If Certificate Has Expired

1. **Immediate Action:** Users cannot connect to Supabase
2. **Extract New Pin:** Run extraction script
3. **Emergency Release:** Build and release immediately
4. **Notify Users:** Inform of temporary connectivity issues

### If Certificate Changed Unexpectedly

1. **Run Extraction Script:** Get new pin
2. **Update tertiaryCertificatePin:** Add new pin to config
3. **Fast-Track Release:** Deploy emergency update
4. **Investigate:** Contact Supabase support about unexpected change

---

## Maintenance Schedule

- **Monthly:** Run `certificate_rotation_helper.ps1` script
- **2026-05-15:** Critical deadline for next certificate update
- **2026-05-31:** Certificate expiry date
- **After Expiry:** Update must be deployed or users cannot connect

---

## Support & Documentation

- **Certificate Info:** Run `SSLConfig.getCertificateInfo()` from code
- **Expiry Warning:** Check `SSLConfig.getCertificateExpiryWarning()` output
- **Sentry Logs:** Monitor for `[Security]` tagged events
- **Error Logs:** Check device logs for SSL validation messages

