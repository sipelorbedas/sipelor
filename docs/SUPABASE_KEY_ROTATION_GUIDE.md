# 🔑 Supabase API Keys Regeneration Guide

## 📋 Overview

This guide walks you through regenerating your Supabase API keys as part of the security fix implementation.

**Why regenerate?**
- The old `.env` file (with exposed keys) is still in git history
- New keys ensure only authorized applications can access your database
- This is a CRITICAL security step

---

## 🚀 Step-by-Step Instructions

### Step 1: Open Supabase Console

1. Go to: **https://app.supabase.com**
2. Login with your Supabase account
3. Select your **SIPELOR BEDAS** project

**Screenshot location**: Click on your project name from the dashboard

---

### Step 2: Navigate to API Settings

1. In the left sidebar, click **Settings** (gear icon)
2. Click **API** from the submenu
3. You'll see:
   - Project URL
   - Anon Key (for client-side)
   - Service Role Key (for server-side)
   - JWT Secret
   - And more...

**Current Keys Section** shows your active keys with:
- 🔑 **Project URL**: `https://gbhprmibbcqfwjgrkfzq.supabase.co` (stays the same)
- 🔑 **Anon Key**: `eyJhbGciOiJIUzI1NiIs...` (THIS WILL CHANGE)

---

### Step 3: Regenerate Anon Key

1. In the **API** settings page, find the **Anon Key** section
2. Look for a **⚙️ Regenerate** button next to the key
3. Click the regenerate button
4. A confirmation dialog will appear:
   ```
   ⚠️ Regenerating this key will invalidate the old one
   Applications using the old key will stop working
   Continue?
   ```
5. Click **Confirm** to proceed

**New key will be generated instantly** ✨

---

### Step 4: Copy New Anon Key

1. You'll see the new key displayed
2. Click the **📋 Copy** button to copy it to clipboard
3. Store it securely (use password manager, GitHub Secrets, etc.)

**Format**: Starts with `eyJhbGciOiJIUzI1NiIs...` (JWT format)

---

### Step 5: (Optional) Regenerate Service Role Key

⚠️ **Only if needed for backend services**

1. Find **Service Role Key** section (usually below Anon Key)
2. Click **Regenerate** button
3. Confirm the action
4. Copy the new key

**Note**: Service Role Key has higher privileges, use carefully

---

### Step 6: Update GitHub Secrets

Once you have the new keys, update GitHub:

#### For Anon Key:

1. Go to your GitHub repository
2. Click **Settings** tab
3. Sidebar → **Secrets and variables** → **Actions**
4. Find **SUPABASE_ANON_KEY** secret
5. Click the **🖊️ Edit** button
6. Paste the **new key** from step 4
7. Click **Update secret**

#### For Project URL (usually stays same):

1. Find **SUPABASE_URL** secret
2. Verify it's still: `https://gbhprmibbcqfwjgrkfzq.supabase.co`
3. If it changed, update it similarly

---

## 📝 What You're Looking For

### Anon Key Characteristics:
- Starts with: `eyJhbGc...`
- Format: JWT token (long string, ~200+ characters)
- Purpose: Client-side authentication (safe to share in app code)
- Exposed in: `.env` file, build config, public URLs

### Service Role Key Characteristics:
- Starts with: `eyJhbGc...` (similar format)
- Format: JWT token (very long string, ~250+ characters)
- Purpose: Server-side database operations (keep SECRET)
- Should NEVER be exposed in app code

---

## 🔄 Complete Key Rotation Workflow

```
1. 🔑 Open Supabase console
   ↓
2. 📋 Navigate to API settings
   ↓
3. 🔄 Regenerate Anon Key
   ↓
4. 📋 Copy new Anon Key
   ↓
5. 🔐 Go to GitHub Secrets
   ↓
6. ✏️ Update SUPABASE_ANON_KEY
   ↓
7. 📤 Push code changes
   ↓
8. 🚀 Deploy new version
   ↓
9. ✅ DONE - Old keys invalid
```

---

## ✅ Verification Checklist

### In Supabase Console:
- [ ] Logged into correct project
- [ ] API settings page open
- [ ] New Anon Key displayed
- [ ] New key copied to clipboard

### In GitHub:
- [ ] Settings → Secrets and variables → Actions open
- [ ] SUPABASE_ANON_KEY found
- [ ] New key pasted and saved
- [ ] Change appears immediately (no commit needed)

### In Your Code:
- [ ] `.env` file has old keys (will be ignored)
- [ ] `.env.example` has no secrets ✓
- [ ] `.gitignore` excludes `.env` ✓

### Before Deployment:
- [ ] New GitHub Secret is active
- [ ] Old keys are completely replaced
- [ ] No old keys in git history
- [ ] Ready to deploy

---

## 🚨 Common Issues & Troubleshooting

### Issue 1: "Regenerate" button not visible

**Solution**:
- Make sure you're logged in with correct account
- You might need to be a project owner/admin
- Try refreshing the page
- Contact Supabase support if permission issue

### Issue 2: Old key still works after regeneration

**Expected behavior**:
- Old key will continue working for ~5-10 minutes (grace period)
- Then it becomes invalid
- Don't worry - this is intentional to allow graceful transition

### Issue 3: GitHub Secret not updating

**Solution**:
- Secrets take effect immediately
- But new builds will use the new secret
- Try manually triggering GitHub Actions workflow
- Or push a new commit to trigger CI/CD

### Issue 4: App breaks after key rotation

**Solution**:
1. Check if you used `--dart-define` flag correctly:
   ```bash
   flutter build apk --release \
     --dart-define=SUPABASE_URL=... \
     --dart-define=SUPABASE_ANON_KEY=...new_key...
   ```
2. Verify GitHub Secrets were updated (not old key)
3. Rebuild app from scratch: `flutter clean && flutter pub get`
4. If still broken, check Supabase database permissions (RLS policies)

---

## 📖 Reference: Finding Your Keys in Supabase

### Project URL Location:
```
Settings → API → Project URL
Example: https://gbhprmibbcqfwjgrkfzq.supabase.co
```

### Anon Key Location:
```
Settings → API → Anon Key
(This is what you regenerated)
```

### Service Role Key Location:
```
Settings → API → Service Role Key
(High privilege - keep secret!)
```

### JWT Secret Location:
```
Settings → API → JWT Secret
(Used internally for token verification)
```

---

## 🔒 Security Best Practices After Rotation

✅ **DO**:
- Store new keys only in GitHub Secrets
- Never commit keys to git
- Update all environments (dev, staging, production)
- Keep track of when keys were rotated
- Document in changelog: "Keys rotated on 2026-04-22"

❌ **DON'T**:
- Put keys in `.env` and commit it
- Share keys via email/chat
- Use same keys across multiple projects
- Forget to update all places keys are used
- Leave old keys active longer than necessary

---

## ⏰ Timeline Reference

| Step | Time | Status |
|------|------|--------|
| Open Supabase | 1 min | ← Start here |
| Regenerate key | 1 min | Instant |
| Copy key | 1 min | Ready |
| Update GitHub Secrets | 2 min | Effective immediately |
| Push code changes | 1 min | Ready to deploy |
| Deploy new version | 5-10 min | Varies (CI/CD) |
| **Total** | **~10-20 mins** | ✅ Complete |

---

## 📞 Getting Help

If you encounter issues during key rotation:

1. **Supabase Docs**: https://supabase.com/docs/guides/api-keys
2. **GitHub Secrets Help**: https://docs.github.com/en/actions/security-guides/encrypted-secrets
3. **SIPELOR Docs**: Check `SECURITY_QUICK_START.md` in this repo
4. **Contact Supabase Support**: https://supabase.com/support

---

## 🎯 Next Steps After Key Rotation

1. ✅ Regenerate Supabase keys (you are here)
2. ⏳ Update GitHub Secrets
3. ⏳ Push code to remote
4. ⏳ Deploy new version
5. ⏳ Test app with new keys
6. ⏳ Monitor logs for any issues

---

**Guide Updated**: 2026-04-22  
**Related Documents**: 
- `SECURITY_QUICK_START.md` - Developer setup guide
- `SECURITY_FIXES_APPLIED.md` - What was fixed
- `SECURITY_CHECKLIST_2026-04-22.md` - Overall progress tracker

**Status**: Ready to regenerate keys! 🚀
