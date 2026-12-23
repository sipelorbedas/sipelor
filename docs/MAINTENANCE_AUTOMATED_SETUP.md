# 🤖 Maintenance Automation Setup

**Status**: Ready to deploy  
**Components**: GitHub Actions, Calendar, Scripts  

---

## 🚀 Setup Instructions

### **Step 1: Create GitHub Actions Workflow**

Create file: `.github/workflows/maintenance-checks.yml`

```yaml
name: Maintenance Checks

on:
  schedule:
    # SSL certificate check - 1st of every month at 9 AM UTC
    - cron: '0 9 1 * *'

jobs:
  ssl-certificate-check:
    runs-on: ubuntu-latest
    steps:
      - name: Check SSL Certificate
        run: |
          echo "🔐 Checking SSL Certificate for Supabase..."
          openssl s_client -servername gbhprmibbcqfwjgrkfzq.supabase.co \
            -connect gbhprmibbcqfwjgrkfzq.supabase.co:443 2>/dev/null \
            | openssl x509 -noout -dates
          
          echo ""
          echo "⚠️  If certificate expires in < 30 days, update pin immediately!"
          echo "📝 See: lib/config/ssl_config.dart"
```

### **Step 2: Set Up Calendar Reminders**

#### **Google Calendar**

```
1. Open Google Calendar
2. Create recurring event:
   
   Event: "SSL Certificate Check"
   Date: 1st of every month
   Time: 9:00 AM
   Repeat: Monthly on the 1st
   Notification: 2 weeks before
   
   Event: "Dependency Update (Q1)"
   Date: January 15
   Time: 10:00 AM
   Repeat: Yearly
   Description: flutter pub upgrade
   
   Event: "Dependency Update (Q2)"
   Date: April 15
   Time: 10:00 AM
   
   Event: "Dependency Update (Q3)"
   Date: July 15
   Time: 10:00 AM
   
   Event: "Dependency Update (Q4)"
   Date: October 15
   Time: 10:00 AM
   
   Event: "Security Audit + Penetration Test"
   Date: October 22
   Time: 09:00 AM
   Repeat: Every 6 months
   Duration: 1 day
```

#### **Outlook / Microsoft Calendar**

```
Similar steps as Google Calendar
- New Event
- Recurring
- Set frequency and date
- Add reminders
```

### **Step 3: Add Maintenance Documentation to README**

Add to `README.md`:

```markdown
## 🔧 Maintenance Schedule

SIPELOR BEDAS follows a regular maintenance schedule:

### Monthly
- **SSL Certificate Check** (1st of month)
  - Verify Supabase certificate expiry
  - Alert if < 30 days remaining
  - Update certificate pin if needed

### Quarterly (Every 3 Months)
- **Dependency Updates** (Jan 15, Apr 15, Jul 15, Oct 15)
  - `flutter pub upgrade`
  - Run tests
  - Deploy to production

### Bi-Annual (Every 6 Months)
- **Security Audit** (Apr 22, Oct 22)
  - Code security review
  - Infrastructure audit
  - Vulnerability scanning
  - Penetration testing

See [MAINTENANCE_SCHEDULE_2026.md](./MAINTENANCE_SCHEDULE_2026.md) for details.
```

### **Step 4: Create Maintenance Checklist Issue Template**

Create file: `.github/ISSUE_TEMPLATE/maintenance.yml`

```yaml
name: Maintenance Task
description: Track maintenance activities
title: "[MAINTENANCE] "
labels: ["maintenance", "scheduled"]

body:
  - type: dropdown
    id: task-type
    attributes:
      label: Maintenance Type
      options:
        - SSL Certificate Check
        - Dependency Update
        - Security Audit
        - Penetration Testing
    validations:
      required: true

  - type: input
    id: due-date
    attributes:
      label: Due Date
      placeholder: YYYY-MM-DD
    validations:
      required: true

  - type: textarea
    id: checklist
    attributes:
      label: Task Checklist
      value: |
        - [ ] Task item 1
        - [ ] Task item 2
        - [ ] Task item 3
    validations:
      required: true

  - type: input
    id: owner
    attributes:
      label: Responsible Person
      placeholder: @username
    validations:
      required: true
```

---

## 📋 Quick Reference

### **Monthly (1st)**
```bash
# SSL Certificate Check
# No action needed - GitHub Actions will check automatically
# Or run manually:
openssl s_client -servername gbhprmibbcqfwjgrkfzq.supabase.co \
  -connect gbhprmibbcqfwjgrkfzq.supabase.co:443 2>/dev/null \
  | openssl x509 -noout -dates
```

### **Quarterly (Jan/Apr/Jul/Oct 15)**
```bash
# Dependency Update
cd d:\RAMA\PROJECT-DISPORA\sipelorbedas\sipelor
flutter pub upgrade --dry-run
flutter pub upgrade
flutter test
git add pubspec.yaml pubspec.lock
git commit -m "chore: update dependencies (QX 2026)"
git push origin main
```

### **Bi-Annual (Apr 22, Oct 22)**
```bash
# Security Audit + Penetration Test
# 1. Complete audit checklist
# 2. Generate report
# 3. Document findings
# 4. Plan remediation
# See: SECURITY_AUDIT_TEMPLATE_6MONTHLY.md
```

---

## 🔔 Alert Levels

### **🔴 CRITICAL** (Act within 24 hours)
- Certificate expiry < 7 days
- Critical vulnerability found
- Unresolved high-severity issue

### **🟠 HIGH** (Act within 1 week)
- Certificate expiry < 30 days
- High-severity vulnerability
- Security audit due soon

### **🟡 MEDIUM** (Act within 2 weeks)
- Dependency updates available
- Medium-severity vulnerability
- Maintenance task due

### **🟢 INFO** (Plan ahead)
- Low-priority updates
- Reminders for upcoming tasks
- Informational notices

---

## ✅ Checklist: Maintenance Setup

- [ ] Copy GitHub Actions workflow to `.github/workflows/`
- [ ] Create calendar reminders (Google/Outlook)
- [ ] Update README.md with maintenance info
- [ ] Create issue templates
- [ ] Share schedule with team
- [ ] Document responsible persons
- [ ] Add to project onboarding
- [ ] Schedule first quarterly update (2026-07-15)

---

## 📞 Team Communication

### **Email Template**

```
Subject: Monthly Maintenance Reminder - SSL Certificate Check

Hi Team,

Monthly SSL certificate check is due today (1st of month).

❓ What: Check Supabase SSL certificate expiry
⏱️ Duration: 5 minutes
📍 Location: https://app.supabase.co → Settings → SSL
🚨 Action: If < 30 days, start certificate update

More info: See MAINTENANCE_SCHEDULE_2026.md

Thanks!
```

---

## 🎯 Success Metrics

✅ **Automation working when**:
- GitHub Actions triggers on schedule
- Email/Slack notifications sent
- Calendar reminders appear
- Team completes tasks on time
- No missed maintenance windows

---

## 🚀 Next Steps

1. ✅ Set up GitHub Actions workflow
2. ✅ Create calendar reminders  
3. ✅ Update README.md
4. ✅ Notify team about schedule
5. ✅ Schedule first quarterly update (2026-07-15)
6. ✅ Schedule first bi-annual audit (2026-10-22)

---

**Setup Date**: 2026-04-22  
**Status**: Ready to implement  
**First Automated Check**: 2026-05-01 (SSL certificate)
