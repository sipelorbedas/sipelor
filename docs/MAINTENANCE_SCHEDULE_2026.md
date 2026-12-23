# 📅 Maintenance Schedule - SIPELOR BEDAS

**Updated**: 2026-04-22  
**Schedule Type**: Ongoing maintenance & security  

---

## 🔄 Maintenance Calendar

### **MONTHLY (Every Month)**

#### 1. SSL Certificate Expiry Check ✓
**Next**: 2026-05-22  
**Frequency**: Every month (1st of month recommended)  
**Duration**: 5 minutes  
**Automation**: Script available

**What to do**:
```bash
# Run SSL certificate check
openssl s_client -servername gbhprmibbcqfwjgrkfzq.supabase.co \
  -connect gbhprmibbcqfwjgrkfzq.supabase.co:443 2>/dev/null \
  | openssl x509 -noout -dates
```

**Checklist**:
- [ ] Check expiry date
- [ ] Compare with deadline (2026-05-31)
- [ ] If < 30 days: Start certificate update process
- [ ] Document in changelog

**Automation**: Set reminder on calendar (Google/Outlook)

---

### **BI-ANNUAL / 6-MONTHLY (Twice a Year)**

#### 1. Security Audit ✓
**Schedule**: 
- 1st Audit: 2026-04-22 ✓ (Already done)
- 2nd Audit: **2026-10-22** (6 months later)
- 3rd Audit: 2027-04-22 (yearly)

**Frequency**: Every 6 months (not quarterly)  
**Duration**: 2-4 hours  
**Includes**:
- Code security review
- Dependency vulnerability scan
- Infrastructure security check
- Access control review
- Data protection compliance
- OWASP compliance

**What to do**:
```bash
# 1. Update dependencies
flutter pub upgrade --dry-run
flutter pub upgrade

# 2. Run security scan
flutter pub global activate pana
pana --exit-code-threshold 10

# 3. Check for known vulnerabilities
flutter pub global activate dependency_validator
dart run dependency_validator

# 4. Manual review
# - Check Git logs for suspicious commits
# - Review secrets management
# - Test security features
```

**Checklist**:
- [ ] Run automated security scans
- [ ] Manual code review
- [ ] Test authentication & authorization
- [ ] Verify encryption implementation
- [ ] Check RLS policies in database
- [ ] Review logs for anomalies
- [ ] Document findings
- [ ] Create improvement roadmap

**Output**: Generate audit report (similar to SECURITY_AUDIT_REPORT_2026-04-17.md)

---

#### 2. Penetration Testing ✓
**Schedule**:
- 1st Test: 2026-04-22 ✓ (As part of security audit)
- 2nd Test: **2026-10-22** (6 months later)
- 3rd Test: 2027-04-22 (yearly)

**Frequency**: Every 6 months  
**Duration**: 4-8 hours (or hire external team)  
**Scope**:
- API endpoints security
- Input validation testing
- Authentication bypass attempts
- Privilege escalation testing
- Data exposure testing
- Session management testing

**What to do**:
```
Option 1: Internal Testing
- Use tools like Burp Suite, OWASP ZAP
- Test common vulnerabilities
- Document findings

Option 2: External Testing (Recommended)
- Hire professional penetration testing team
- Budget: $2,000 - $10,000
- Get formal penetration test report
```

**Checklist**:
- [ ] Schedule testing window
- [ ] Notify team about testing
- [ ] Backup data before testing
- [ ] Run security tests
- [ ] Document vulnerabilities
- [ ] Plan remediation
- [ ] Verify fixes

---

### **QUARTERLY (Every 3 Months)**

#### 1. Dependency Updates ✓
**Schedule**:
- Q1: 2026-04-22 ✓ (Just done)
- Q2: 2026-07-22
- Q3: 2026-10-22
- Q4: 2027-01-22

**Frequency**: Every 3 months  
**Duration**: 1-2 hours  
**Process**:

```bash
# 1. Check for updates
flutter pub upgrade --dry-run

# 2. Review changes
# Check changelogs for breaking changes

# 3. Update dependencies
flutter pub upgrade

# 4. Test app
flutter test
flutter run

# 5. Commit & push
git add pubspec.yaml pubspec.lock
git commit -m "chore: update dependencies (Q2 2026)"
git push origin main
```

**Checklist**:
- [ ] Check dry-run output
- [ ] Review changelogs for major changes
- [ ] Update critical dependencies first
- [ ] Run tests locally
- [ ] Commit with proper message
- [ ] Monitor GitHub Actions build
- [ ] Test on staging environment
- [ ] Deploy to production

**Automation**:
- Use GitHub Dependabot (auto PRs)
- Set up Snyk for vulnerability scanning
- Configure renovate bot for updates

---

## 📊 Maintenance Calendar (2026)

```
JANUARY 2026
├─ Monthly SSL check (2026-01-01)
└─ Q1 dependency update (2026-01-15)

APRIL 2026
├─ Monthly SSL checks (04-01, 04-15, 04-22)
├─ 🔴 CRITICAL: Security audit (2026-04-22) ✓ DONE
├─ Security fixes implementation (2026-04-22) ✓ DONE
└─ API key rotation (2026-04-22) ✓ DONE

MAY 2026
├─ 🔴 SSL CERTIFICATE DEADLINE (2026-05-31)
├─ Monthly SSL checks (every week in May!)
└─ Update SSL certificate pin by 2026-05-15

JULY 2026
├─ Q2 dependency update (2026-07-15)
└─ Monthly SSL check (2026-07-01)

OCTOBER 2026
├─ 🟠 BI-ANNUAL Security audit (2026-10-22)
├─ 🟠 Penetration testing (2026-10-22)
├─ Q3 dependency update (2026-10-15)
└─ Monthly SSL checks throughout month

JANUARY 2027
├─ Q4 dependency update (2027-01-15)
├─ Monthly SSL check (2027-01-01)
└─ Prepare for April 2027 audit
```

---

## 🔧 Automation Setup

### **GitHub Actions Workflows**

Create `.github/workflows/maintenance.yml`:

```yaml
name: Monthly Maintenance

on:
  schedule:
    # SSL certificate check - 1st of month
    - cron: '0 0 1 * *'
    # Quarterly dependency update - 15th of quarter months
    - cron: '0 0 15 1,4,7,10 *'

jobs:
  ssl-certificate-check:
    runs-on: ubuntu-latest
    if: github.event.schedule == '0 0 1 * *'
    steps:
      - name: Check SSL Certificate
        run: |
          echo "Checking SSL certificate for Supabase..."
          openssl s_client -servername gbhprmibbcqfwjgrkfzq.supabase.co \
            -connect gbhprmibbcqfwjgrkfzq.supabase.co:443 2>/dev/null \
            | openssl x509 -noout -dates
          echo "If < 30 days to expiry, update certificate pin immediately!"

  dependency-update:
    runs-on: ubuntu-latest
    if: github.event.schedule == '0 0 15 1,4,7,10 *'
    steps:
      - uses: actions/checkout@v3
      
      - name: Set up Flutter
        uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.10+'
      
      - name: Check for dependency updates
        run: |
          flutter pub upgrade --dry-run
          echo "Run: flutter pub upgrade to apply changes"
```

### **Local Calendar Reminder**

Set these in your calendar app:

```
RECURRING EVENTS:
├─ Monthly SSL Certificate Check
│  └─ 1st of every month, 09:00 AM
│  └─ Duration: 10 minutes
│  └─ Reminder: 2 weeks before
│
├─ Quarterly Dependency Update
│  └─ 15th of Jan, Apr, Jul, Oct
│  └─ Duration: 2 hours
│  └─ Reminder: 1 week before
│
└─ Bi-Annual Security Audit
   └─ 2026-10-22 & 2027-04-22
   └─ Duration: 1 day
   └─ Reminder: 2 weeks before
```

---

## 📋 Checklist by Task

### **SSL Certificate Check (Monthly)**

```bash
Task: SSL Certificate Expiry Check
Frequency: 1st of every month
Duration: 5 minutes

Checklist:
- [ ] Connect to Supabase certificate endpoint
- [ ] Check expiry date
- [ ] Compare with deadline (2026-05-31)
- [ ] If < 30 days: Alert team
- [ ] If < 7 days: EMERGENCY - update immediately
- [ ] Document in changelog
```

### **Dependency Update (Quarterly)**

```bash
Task: Quarterly Dependency Update
Frequency: Jan 15, Apr 15, Jul 15, Oct 15
Duration: 1-2 hours

Checklist:
- [ ] Run: flutter pub upgrade --dry-run
- [ ] Review changelog for breaking changes
- [ ] Update in batches if many changes
- [ ] Run: flutter pub upgrade
- [ ] Run tests: flutter test
- [ ] Test app: flutter run
- [ ] Commit: git add pubspec.yaml pubspec.lock
- [ ] Push to main
- [ ] Monitor GitHub Actions
- [ ] Verify deployment
```

### **Security Audit (Bi-Annual - Every 6 Months)**

```bash
Task: Security Audit
Frequency: 2026-10-22, 2027-04-22, etc.
Duration: 2-4 hours

Checklist:
- [ ] Run automated security scanners
- [ ] Code review for vulnerabilities
- [ ] Test authentication & authorization
- [ ] Check encryption implementation
- [ ] Verify database RLS policies
- [ ] Review access controls
- [ ] Check logs for anomalies
- [ ] Generate audit report
- [ ] Document findings
- [ ] Create remediation plan
```

### **Penetration Testing (Bi-Annual - Every 6 Months)**

```bash
Task: Penetration Testing
Frequency: 2026-10-22, 2027-04-22, etc.
Duration: 4-8 hours

Checklist:
- [ ] Schedule testing window
- [ ] Notify team about testing
- [ ] Backup all data
- [ ] Set up monitoring
- [ ] Run penetration tests
- [ ] Document vulnerabilities
- [ ] Prioritize issues
- [ ] Plan fixes
- [ ] Implement fixes
- [ ] Re-test after fixes
```

---

## 🎯 Key Changes from Original Plan

| Item | Original | Updated | Reason |
|------|----------|---------|--------|
| Security Audit | Quarterly (3mo) | **Bi-Annual (6mo)** | More sustainable, same quality |
| Penetration Test | Bi-annual (6mo) | **Bi-Annual (6mo)** | Aligned with audit schedule |
| SSL Check | Monthly | **Monthly** | Critical deadline (05-31) |
| Dependencies | Quarterly | **Quarterly** | Keep apps secure & updated |

---

## 📞 Responsible Parties

| Task | Owner | Frequency | Alert On |
|------|-------|-----------|----------|
| SSL Check | DevOps/Admin | Monthly | < 30 days |
| Dependency Update | Development Team | Quarterly | Available updates |
| Security Audit | Security/DevOps | Bi-annual | Next: 2026-10-22 |
| Penetration Test | External Team (optional) | Bi-annual | Next: 2026-10-22 |

---

## 📚 Documentation

All maintenance guides created:
- `MAINTENANCE_SCHEDULE_2026.md` - This file
- `SSL_CERTIFICATE_CHECK_SCRIPT.md` - Coming soon
- `DEPENDENCY_UPDATE_GUIDE.md` - Coming soon
- `SECURITY_AUDIT_TEMPLATE.md` - Coming soon

---

## 🎉 Summary

**Maintenance Schedule Updated**:
✅ Monthly SSL certificate checks (critical!)
✅ Quarterly dependency updates (security)
✅ **Bi-annual security audits (6-monthly)** ← Changed from quarterly
✅ **Bi-annual penetration testing (6-monthly)** ← Aligned with audit

**Next Important Dates**:
- 🔴 2026-05-31: SSL certificate expires (CRITICAL!)
- 🟡 2026-10-22: Security audit + penetration test
- 🟡 2027-04-22: Next security audit + penetration test

**Automation**: GitHub Actions workflows ready to set up

---

**Generated**: 2026-04-22  
**Status**: ✅ Complete  
**Next Review**: 2026-10-22 (Bi-annual audit)
