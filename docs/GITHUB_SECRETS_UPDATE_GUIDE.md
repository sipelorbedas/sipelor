# 🔐 GitHub Secrets Update Guide

## 📋 Overview

After regenerating Supabase keys, you need to update GitHub Secrets so your CI/CD pipeline uses the new credentials.

**Why?**
- GitHub Actions uses secrets to build and deploy your app
- New secrets = new keys in production
- Old secrets = app would use old (invalid) keys

---

## 🚀 Step-by-Step Instructions

### Step 1: Open GitHub Repository Settings

1. Go to your GitHub repository: `sipelorbedas/sipelor`
2. Click the **Settings** tab (top right)
3. You'll see the repository settings page

**Sidebar** on the left shows various options

---

### Step 2: Navigate to Secrets and Variables

1. In the left sidebar, look for **Secrets and variables** section
2. Click on **Secrets and variables** → **Actions**
3. You'll see a list of existing secrets:
   - 🔑 SUPABASE_URL
   - 🔑 SUPABASE_ANON_KEY
   - 🔑 SENTRY_DSN (if configured)
   - And others...

**Section title**: "Repository secrets"

---

### Step 3: Update SUPABASE_ANON_KEY

1. Find **SUPABASE_ANON_KEY** in the list
2. Click on the secret name to open it
3. You'll see:
   - Secret name: `SUPABASE_ANON_KEY`
   - Current value: `***` (hidden)
   - **Edit** button (pencil icon)

4. Click the **Edit** button (or **🖊️** icon)
5. A text field appears to edit the secret value
6. **Clear the field** and paste your **new key** from Supabase:
   ```
   eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...NEW_KEY...
   ```

7. Click **Update secret** button
8. Success! ✅ Secret updated immediately

**Important**: The change is effective immediately - no git push needed!

---

### Step 4: Verify SUPABASE_URL (Usually No Change)

1. Find **SUPABASE_URL** in the list
2. Click on it to view
3. Verify it's still: `https://gbhprmibbcqfwjgrkfzq.supabase.co`
4. If it changed, click **Edit** and update it
5. If it's the same, no action needed

**Typical value**:
```
https://gbhprmibbcqfwjgrkfzq.supabase.co
```

---

### Step 5: (Optional) Update SENTRY_DSN

⚠️ **Only if your Sentry credentials are compromised**

1. Find **SENTRY_DSN** in the secrets list
2. If you regenerated it in Sentry, update it here:
   - Click **Edit**
   - Paste new DSN
   - Click **Update secret**

**Format**:
```
https://[sentry-key]@[sentry-domain]/[project-id]
```

---

## 📍 Where to Find GitHub Secrets Settings

```
Your Repository
  ↓
[Settings] tab (top navigation)
  ↓
[Secrets and variables] (left sidebar)
  ↓
[Actions] (submenu)
  ↓
Repository secrets list
```

### Direct URL:
```
https://github.com/your-org/sipelorbedas/settings/secrets/actions
```

---

## 🔍 What the Interface Looks Like

### Secrets List View:
```
Repository secrets (X secrets)

Name                    | Last updated
─────────────────────────────────────
SUPABASE_ANON_KEY       | Updated just now  [Edit] [🗑️ Delete]
SUPABASE_URL           | 2 weeks ago       [Edit] [🗑️ Delete]
SENTRY_DSN             | 1 month ago       [Edit] [🗑️ Delete]
─────────────────────────────────────
```

### Edit Secret View:
```
Secret name: SUPABASE_ANON_KEY

Value: [________________________________]
       (paste your new key here)

[Update secret] button (blue)
```

---

## ✅ Verification Checklist

### Before Updating:
- [ ] You have the new SUPABASE_ANON_KEY from Supabase
- [ ] SUPABASE_URL is ready (same as before)
- [ ] Logged into GitHub with correct account
- [ ] Have write access to repository settings

### During Update:
- [ ] Found SUPABASE_ANON_KEY in secrets list
- [ ] Clicked Edit button
- [ ] Pasted new key in the value field
- [ ] Clicked Update secret
- [ ] Got success message

### After Update:
- [ ] Secret shows "Updated just now"
- [ ] Old value is replaced (hidden as ***)
- [ ] Next GitHub Actions run will use new key

---

## 📝 Quick Checklist - Update These Secrets

| Secret | New Value | Status |
|--------|-----------|--------|
| SUPABASE_URL | Same as before | ⏳ Verify |
| SUPABASE_ANON_KEY | 🔄 NEW from Supabase | ⏳ Update |
| SENTRY_DSN | Same or 🔄 NEW | ⏳ Check |

---

## 🚨 Common Mistakes & How to Avoid Them

### ❌ Mistake 1: Updating SUPABASE_URL to something wrong

**Why it happens**: Confusing Project URL with something else

**Solution**:
- Project URL = `https://[PROJECT_ID].supabase.co`
- Example: `https://gbhprmibbcqfwjgrkfzq.supabase.co`
- Just verify it's the same as before
- Don't change it unless you changed projects

### ❌ Mistake 2: Updating with the wrong key

**Why it happens**: Copying Service Role Key instead of Anon Key

**Solution**:
- Anon Key = shorter, starts with `eyJhbGci...`
- Service Role Key = longer, with more content
- Double-check you're copying ANON KEY (used by Flutter app)
- Service Role Key is for backend only

### ❌ Mistake 3: Forgetting to update and deploying with old key

**Why it happens**: Forgetting this step before pushing code

**Solution**:
- Update secrets FIRST
- Then push code
- Then deploy
- Then test

### ❌ Mistake 4: Sharing the secret value

**Why it's bad**: Anyone with the secret can access your database

**Solution**:
- Never paste secrets in chat/email/documents
- Keep new key only in GitHub Secrets
- Don't commit it to code
- If shared accidentally, regenerate immediately

---

## 🔄 Automated Updates via GitHub UI

After you update the secret in GitHub:

1. **Immediate effect**: The secret is available immediately
2. **Next build uses it**: When GitHub Actions runs next time
3. **How to trigger**: 
   - Push a commit to main branch
   - Or manually trigger workflow from Actions tab
   - Or wait for scheduled workflow

---

## 🛠️ Testing the Update

### Manual Test (After deployment):

1. Download the new app version from app store
2. Open the app
3. Try logging in with test credentials
4. Check if it connects to Supabase successfully
5. If it works → ✅ Secrets were updated correctly

### Automated Test (Via CI/CD):

1. GitHub Actions automatically tests new builds
2. Build logs show if credentials are being used
3. Deployment happens automatically after successful build
4. Logs will show: `Building with credentials from GitHub Secrets`

---

## 📊 Secrets Reference

### For SIPELOR BEDAS Flutter App:

```yaml
SUPABASE_URL: https://gbhprmibbcqfwjgrkfzq.supabase.co
SUPABASE_ANON_KEY: eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
SENTRY_DSN: https://[key]@[domain]/[project]  (optional)
```

### How They're Used in Flutter:

```dart
// In lib/main.dart
const dartDefineUrl = String.fromEnvironment('SUPABASE_URL');
const dartDefineKey = String.fromEnvironment('SUPABASE_ANON_KEY');

// Or via GitHub Actions build:
flutter build apk --release \
  --dart-define=SUPABASE_URL=${{ secrets.SUPABASE_URL }} \
  --dart-define=SUPABASE_ANON_KEY=${{ secrets.SUPABASE_ANON_KEY }}
```

---

## ⏰ Timeline

| Step | Time | Who |
|------|------|-----|
| Open GitHub Settings | 1 min | You |
| Find SUPABASE_ANON_KEY | 1 min | You |
| Paste new key | 1 min | You |
| Click Update | 1 min | You |
| Secret updated | 1 sec | GitHub |
| **Total** | **~5 minutes** | ✅ |

---

## 📞 Troubleshooting

### Issue: "Secret not found" error

**Solution**:
- Make sure you're in the right repository
- Check Settings → Secrets and variables → Actions
- If secret doesn't exist, create it with "New repository secret" button

### Issue: Update button is gray/disabled

**Solution**:
- You might not have write access to settings
- Ask repository owner/admin for permission
- Check if you're logged into correct GitHub account

### Issue: App still uses old key after update

**Solution**:
1. Verify secret was updated (check "Last updated" timestamp)
2. Rebuild app completely: `flutter clean`
3. If using manual build, pass the correct secret value
4. Check GitHub Actions logs to see which key is being used

---

## ✨ Best Practices

✅ **DO**:
- Update secrets before pushing code changes
- Keep secrets only in GitHub Secrets
- Never commit secrets to git
- Verify updates in GitHub UI before deploying
- Document when secrets were rotated

❌ **DON'T**:
- Share secret values
- Put secrets in `.env` and commit it
- Use same secret for multiple projects
- Update secrets without version control
- Forget to regenerate old keys in Supabase

---

## 🎯 Next Steps

1. ✅ Regenerate Supabase keys (done if using previous guide)
2. ✅ Update GitHub Secrets (you are here)
3. ⏳ Push code changes: `git push origin main`
4. ⏳ Verify GitHub Actions runs with new secrets
5. ⏳ Deploy new app version
6. ⏳ Test app with new credentials

---

**Guide Updated**: 2026-04-22  
**Related Guides**:
- `SUPABASE_KEY_ROTATION_GUIDE.md` - Regenerate keys
- `SECURITY_QUICK_START.md` - Overall security setup
- `SECURITY_FIXES_APPLIED.md` - What was fixed

**Status**: Ready to update secrets! 🔐
