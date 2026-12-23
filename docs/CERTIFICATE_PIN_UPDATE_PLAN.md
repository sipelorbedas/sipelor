# SSL Certificate Pin Update Plan - SIPELOR BEDAS

**Date:** 2026-10-07  
**Status:** COMPLETED & ACTIVE  
**Priority:** COMPLETED (Reviewed and verified for v1.2.0)

## Current Certificate Status
- **Domain:** gbhprmibbcqfwjgrkfzq.supabase.co
- **Issuer:** Google Trust Services LLC (WE1)
- **Subject:** CN=*.supabase.co
- **Valid From:** 2026-08-26
- **Valid Until:** 2026-11-24
- **Next Review Date:** 2026-11-10 (14 days before expiry)
- **Primary Pin (Leaf SPKI):** `sha256/yyBDqvMo9Jc2CwnVJBDj8TE8u5xHielbUS/+h7VM2xs=`
- **Secondary Pin (Intermediate GTS WE1):** `sha256/kIdp6NNEd8wsugYyyIYFsi1ylMCED3hZbSR8ZFsa/A4=`
- **Tertiary Pin (Root GTS R1):** `sha256/mEflZT5enoR1FuXLgYYGqnVEoZvmf9c2bVBpiOjYQ0c=`

## Action Items

### [x] Step 1: Extract New SSL Certificate Pin
- ✓ Extracted from live server `gbhprmibbcqfwjgrkfzq.supabase.co:443` (2026-10-07)
- ✓ Verified complete certificate chain (Leaf -> Intermediate WE1 -> Root GTS R1)
- ✓ Generated SHA-256 SPKI fingerprint for all chain levels

### [x] Step 2: Update Pin in Code
- ✓ Updated `lib/config/ssl_config.dart` with all 3 pins and current dates
- ✓ Updated `android/app/src/main/res/xml/network_security_config.xml` (pin-set enabled with all 3 pins)
- ✓ Updated `docs/SSL_CERTIFICATE_PIN_UPDATE_GUIDE.md`
- ✓ Updated `SECURITY.md` (v1.2.0 entry)
- ✓ Enhanced `SSL_CERTIFICATE_MONTHLY_CHECK.sh` with automated SPKI pin verification

### [x] Step 3: Verify & Test
- ✓ Unit tests in `test/config/ssl_config_test.dart` pass (15/15)
- ✓ Verified dual format hashing (Base64 + Hex) in `PinnedHttpClient`
- ✓ Verified `SecureHttpClient` certificate pinning interceptor integration

### [ ] Step 4: Next Scheduled Rotation (November 2026)
- [ ] Run `SSL_CERTIFICATE_MONTHLY_CHECK.sh` on 2026-11-10
- [ ] Check if Supabase has renewed certificate ahead of 2026-11-24 expiry
- [ ] If renewed, extract new leaf pin and add to `ssl_config.dart`
- [ ] Intermediate (`kIdp6NN...`) and Root (`mEflZT5...`) pins remain valid as fallback (valid through 2028/2029)

## Certificate Rotation Strategy

### Multi-Tier Pinning Redundancy
1. **Tier 1 (Leaf):** `sha256/yyBDqvMo9Jc2CwnVJBDj8TE8u5xHielbUS/+h7VM2xs=` (expires 2026-11-24)
2. **Tier 2 (Intermediate WE1):** `sha256/kIdp6NNEd8wsugYyyIYFsi1ylMCED3hZbSR8ZFsa/A4=` (expires 2029-02-20)
3. **Tier 3 (Root GTS R1):** `sha256/mEflZT5enoR1FuXLgYYGqnVEoZvmf9c2bVBpiOjYQ0c=` (expires 2028-01-28)

With intermediate and root pins in place, even if Supabase renews the leaf certificate before the app is updated, the app will continue to connect securely without disruption.

## Files Maintained
1. `lib/config/ssl_config.dart` - Certificate pins and dates
2. `android/app/src/main/res/xml/network_security_config.xml` - Android OS-level pin enforcement
3. `docs/SSL_CERTIFICATE_PIN_UPDATE_GUIDE.md` - Operational manual
4. `docs/CERTIFICATE_PIN_UPDATE_PLAN.md` - Strategic plan and tracking
5. `SECURITY.md` - Security policy and version changelog
6. `SSL_CERTIFICATE_MONTHLY_CHECK.sh` - Automated health check script
