# 🔐 SSL Certificate Pin Update Guide

**Last Updated**: 2026-10-07  
**Current Certificate Expiry**: 2026-11-24  
**Next Review Deadline**: 2026-11-10 (⚠️ 2 weeks before expiry)  
**Priority**: 🟠 **PLAN RENEWAL** (48 days until expiry)

---

## 📋 Overview

The SSL certificate for Supabase (`gbhprmibbcqfwjgrkfzq.supabase.co`) expires on **2026-11-24**.

Certificate pinning is enforced at **two layers**:
1. **Dart-level** — `lib/config/ssl_config.dart` + `lib/services/pinned_http_client.dart`
2. **Android-level** — `android/app/src/main/res/xml/network_security_config.xml`

If we don't update the certificate pins before expiry, **the app will fail to connect to Supabase**.

---

## 📅 Current Certificate Details

| Field | Value |
|-------|-------|
| **Domain** | `gbhprmibbcqfwjgrkfzq.supabase.co` |
| **Issuer** | Google Trust Services (WE1) |
| **Subject** | CN=supabase.co |
| **Valid From** | 2026-08-26 |
| **Valid Until** | 2026-11-24 |
| **Primary SPKI Pin** | `sha256/yyBDqvMo9Jc2CwnVJBDj8TE8u5xHielbUS/+h7VM2xs=` |
| **Secondary (Intermediate CA)** | `sha256/kIdp6NNEd8wsugYyyIYFsi1ylMCED3hZbSR8ZFsa/A4=` |
| **Tertiary (Root CA)** | `sha256/mEflZT5enoR1FuXLgYYGqnVEoZvmf9c2bVBpiOjYQ0c=` |

---

## 🎯 Step 1: Extract New Certificate Pin

### **Method 1: Using OpenSSL (Recommended)**

```bash
# Extract SPKI SHA-256 pin
openssl s_client -servername gbhprmibbcqfwjgrkfzq.supabase.co \
  -connect gbhprmibbcqfwjgrkfzq.supabase.co:443 2>/dev/null \
  | openssl x509 -pubkey -noout \
  | openssl pkey -pubin -outform DER \
  | openssl dgst -sha256 -binary \
  | openssl enc -base64
```

### **Method 2: Using Python Script**

```bash
# Use the extraction script included in the repo
python scratch_extract_ssl.py
```

### **Method 3: Online Tool (Quick)**

Go to: https://www.ssllabs.com/ssltest/  
Search for: `gbhprmibbcqfwjgrkfzq.supabase.co`

---

## 📝 Step 2: Update Certificate Pins in Code

### **Files to Update** (3 files):

#### 1. `lib/config/ssl_config.dart` — Dart-level pinning

```dart
/// Primary certificate SHA-256 fingerprint (Leaf SPKI)
///
/// Extracted: 2026-XX-XX
/// Issuer: [Issuer from openssl]
/// Subject: CN=supabase.co
/// Valid: [start date] → [end date]
static const String primaryCertificatePin =
    'sha256/[NEW_SPKI_PIN]=';
```

Also update:
- `lastUpdated` date in `getCertificateInfo()`
- `certificateExpiry` in `getCertificateExpiryWarning()`
- Comment dates (`Last Updated`, `Next Review`)

#### 2. `android/app/src/main/res/xml/network_security_config.xml` — Android-level pinning

```xml
<pin-set expiration="[YYYY-MM-DD after new cert expiry]">
    <pin digest="SHA-256">[NEW_SPKI_PIN_WITHOUT_sha256/]</pin>
    <!-- Keep intermediate and root CA pins as fallback -->
    <pin digest="SHA-256">kIdp6NNEd8wsugYyyIYFsi1ylMCED3hZbSR8ZFsa/A4=</pin>
    <pin digest="SHA-256">mEflZT5enoR1FuXLgYYGqnVEoZvmf9c2bVBpiOjYQ0c=</pin>
</pin-set>
```

#### 3. `test/config/ssl_config_test.dart` — Verify tests still pass

```bash
flutter test test/config/ssl_config_test.dart
```

---

## 🧪 Step 3: Test SSL Pinning

### **Test 1: Unit Tests**

```bash
flutter clean
flutter pub get
flutter test test/config/ssl_config_test.dart
```

### **Test 2: Full App Test**

```bash
flutter build apk --debug
# Install on device, test:
# - Login works
# - Booking creation works
# - Payment processing works
# - Chat messaging works
# - No SSL errors in logs
```

### **Test 3: Monitor Logs**

```bash
flutter logs
# Look for:
# ✅ [SSL] Certificate pin validated for gbhprmibbcqfwjgrkfzq.supabase.co
# ❌ [SSL] Certificate pin mismatch (CRITICAL)
```

---

## 🚀 Step 4: Build & Deploy

### **Timeline**:

```
Date        Action
──────────────────────────────────
T+0         Extract new pin
T+1 day     Update code (all 3 files)
T+2 days    Local testing
T+3 days    Staging testing
T+5 days    Build release version
T+7 days    Deploy to app store
T+14 days   Monitor for issues
```

### **Production Build**:

```bash
flutter build appbundle --release \
  --dart-define=SUPABASE_URL=https://gbhprmibbcqfwjgrkfzq.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=[YOUR_KEY] \
  --obfuscate --split-debug-info=build/debug-info/
```

---

## ✅ Verification Checklist

### **Before Deployment**:
- [ ] New certificate pin extracted correctly
- [ ] `ssl_config.dart` updated with new pin + dates
- [ ] `network_security_config.xml` updated with new pin
- [ ] Old pin in secondary slot for redundancy
- [ ] All unit tests passing
- [ ] Staging app works with new pin
- [ ] No SSL errors in logs

### **After Deployment**:
- [ ] App store shows new version
- [ ] Sentry shows no SSL pin mismatch errors
- [ ] Users can login and use all features
- [ ] Monitor for 48 hours

---

## 🚨 Emergency: Certificate Expired Before Update

```
Problem:
- App fails to connect to Supabase
- Users can't login, book, or chat
- Production outage

Solution (Emergency):
1. Extract new pin IMMEDIATELY
2. Update all 3 files
3. Build and release new version SAME DAY
4. Push force-update notification via Sentry
5. Monitor uptake rate
```

---

## 📞 Support Resources

| Resource | URL |
|----------|-----|
| Supabase Docs | https://supabase.com/docs |
| SSL Labs Test | https://www.ssllabs.com/ssltest/ |
| Google PKI Repository | https://pki.goog/repository/ |
| Flutter Security | https://flutter.dev/security |

---

**Last Updated**: 2026-10-07  
**Maintained by**: SIPELOR Development Team
