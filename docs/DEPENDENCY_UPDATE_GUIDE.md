# 📦 Quarterly Dependency Update Guide

**Schedule**: Every 3 months (Jan 15, Apr 15, Jul 15, Oct 15)  
**Duration**: 1-2 hours  
**Last Updated**: 2026-04-22

---

## 🚀 Quick Start

### Run in 5 minutes:

```bash
# 1. Check what will be updated
flutter pub upgrade --dry-run

# 2. Update dependencies
flutter pub upgrade

# 3. Test the app
flutter test
flutter run

# 4. Commit
git add pubspec.yaml pubspec.lock
git commit -m "chore: update dependencies (Q2 2026)"
git push origin main
```

---

## 📋 Step-by-Step Process

### **Step 1: Check for Updates (5 min)**

```bash
cd d:\RAMA\PROJECT-DISPORA\sipelorbedas\sipelor

# See what will be updated
flutter pub upgrade --dry-run
```

**Output example**:
```
Resolving dependencies...
  archive 3.3.7 -> 3.4.0
  crypto 3.1.3 -> 3.1.4
  dio 5.2.0 -> 5.3.0
  flutter_riverpod 2.2.0 -> 2.3.0
  ...
```

### **Step 2: Review Changes (10-15 min)**

For each major dependency, check:

```bash
# Example: check Riverpod changelog
# Go to: https://github.com/rrousselGit/riverpod/releases
# Or: https://pub.dev/packages/flutter_riverpod/changelog

# Search for:
# - BREAKING CHANGES
# - Migration guide
# - Major version bump
```

**Common tools**:
| Tool | Purpose |
|------|---------|
| `pub.dev` | View package info & changelog |
| `GitHub releases` | Detailed release notes |
| `pub.dev/score` | Check package quality |

### **Step 3: Update Dependencies (10 min)**

```bash
# Update all dependencies
flutter pub upgrade

# Or update specific packages
flutter pub upgrade package_name

# Or update to specific version
flutter pub upgrade package_name:x.y.z
```

### **Step 4: Test Locally (15-30 min)**

```bash
# Run unit tests
flutter test

# Run integration tests (if available)
cd test/integration
flutter test

# Test the app manually
flutter run

# Key things to test:
# - Login flow
# - Booking functionality
# - Payment processing
# - Chat feature
# - Admin dashboard
```

### **Step 5: Commit Changes (5 min)**

```bash
# Review changes
git diff pubspec.yaml
git diff pubspec.lock

# Stage changes
git add pubspec.yaml pubspec.lock

# Commit with clear message
git commit -m "chore: update dependencies (Q2 2026)

Updated packages:
- flutter_riverpod to 2.3.0
- dio to 5.3.0
- ... and others

All tests passing. No breaking changes detected."

# Push to main
git push origin main
```

### **Step 6: Monitor CI/CD (5-10 min)**

```bash
# GitHub Actions will automatically:
# 1. Build app with new dependencies
# 2. Run tests
# 3. Deploy to staging/production

# Monitor at:
# https://github.com/sipelorbedas/sipelor/actions
```

---

## ⚠️ Dependency Update Checklist

### Before Update:
- [ ] Create backup (git branch)
- [ ] Check changelog for breaking changes
- [ ] Plan testing approach
- [ ] Notify team about update

### During Update:
- [ ] Run `flutter pub upgrade --dry-run`
- [ ] Review major changes
- [ ] Update dependencies
- [ ] Run tests locally
- [ ] Fix any compilation errors
- [ ] Verify app functionality

### After Update:
- [ ] All tests passing
- [ ] App builds successfully
- [ ] No new warnings/errors
- [ ] Commit with clear message
- [ ] Push to main
- [ ] Monitor GitHub Actions
- [ ] Verify deployment

---

## 🔍 Common Issues & Solutions

### Issue 1: Build Fails After Update

**Solution**:
```bash
# 1. Clean and get fresh
flutter clean
flutter pub get

# 2. Check for conflicts
git status

# 3. Review error messages carefully
# 4. Check package changelogs for breaking changes
# 5. Update code if needed
# 6. Test again
```

### Issue 2: New Warnings in Console

**Solution**:
```bash
# 1. Don't ignore warnings - they indicate issues
# 2. Check if warning is from new dependency
# 3. Report issue to package author if critical
# 4. Downgrade if breaking
# 5. Or update code to fix warning
```

### Issue 3: Conflicts with Other Packages

**Solution**:
```bash
# 1. Check pubspec.yaml for constraints
# 2. Run: flutter pub upgrade --dry-run (shows conflicts)
# 3. Update conflicting packages together
# 4. May need to downgrade one to satisfy both
# 5. Use explicit version constraints if needed
```

### Issue 4: Breaking Changes in Major Update

**Solution**:
```bash
# If breaking changes:
# 1. Read migration guide carefully
# 2. Update code to use new API
# 3. Run tests to verify changes work
# 4. Commit separately if large refactoring
# 5. Test thoroughly before deploying

# If too risky:
# git revert
# Wait for patch version
# Or pin to older version temporarily
```

---

## 🛡️ Security Check

After updating, verify:

```bash
# 1. Check for known vulnerabilities
flutter pub global activate pana
pana --exit-code-threshold 10

# 2. Run security scan
flutter pub global activate dependency_validator
dart run dependency_validator

# 3. Check for high-severity issues
# Fix any high-severity vulnerabilities immediately
```

---

## 📅 Quarterly Schedule

```
Q1: January 15
├─ flutter pub upgrade --dry-run
├─ Review changes
├─ flutter pub upgrade
└─ Test & deploy

Q2: April 15 (Just done on 2026-04-22!)
├─ flutter pub upgrade --dry-run
├─ Review changes
├─ flutter pub upgrade
└─ Test & deploy

Q3: July 15
├─ flutter pub upgrade --dry-run
├─ Review changes
├─ flutter pub upgrade
└─ Test & deploy

Q4: October 15
├─ flutter pub upgrade --dry-run
├─ Review changes
├─ flutter pub upgrade
└─ Test & deploy
```

---

## 🚀 Automation (Optional)

### GitHub Dependabot

Add to `.github/dependabot.yml`:

```yaml
version: 2
updates:
  - package-ecosystem: "pub"
    directory: "/"
    schedule:
      interval: "quarterly"
      day: "monday"
    open-pull-requests-limit: 5
    labels:
      - "dependencies"
      - "pub"
```

### Benefits:
- Auto PRs for updates
- Automated testing
- Manual review & merge only
- Reduces manual work

---

## 📞 Support

If you encounter issues:

1. Check package changelog on pub.dev
2. Search GitHub issues for the package
3. Check Flutter/Dart forums
4. Ask in Flutter community Slack
5. File issue with reproducible example

---

## 📋 Post-Update Checklist

- [ ] All tests passing
- [ ] App builds without errors
- [ ] No new warnings
- [ ] Manual testing complete
- [ ] Changes committed
- [ ] Push successful
- [ ] GitHub Actions passed
- [ ] Deployment verified
- [ ] Document in changelog

---

**Next Update**: 2026-07-15 (Q3)  
**Last Update**: 2026-04-22  
**Schedule**: Quarterly (Jan, Apr, Jul, Oct)
