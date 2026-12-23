# 🤖 Update GitHub Secrets - Automated Script

## ⚠️ PENTING: Saya Tidak Bisa Akses GitHub Anda Langsung

Saya tidak memiliki akses ke GitHub account Anda untuk mengubah secrets. **Anda harus melakukannya sendiri** di interface GitHub atau menggunakan GitHub CLI.

---

## 🚀 OPTION 1: Menggunakan GitHub CLI (Fastest)

### Prerequisite: Install GitHub CLI
```bash
# macOS
brew install gh

# Windows
choco install gh

# Linux
sudo apt install gh
```

### Verify Installation
```bash
gh --version
```

### Login ke GitHub
```bash
gh auth login
```

Pilih opsi:
```
? What is your preferred protocol for Git operations over HTTPS? (Y/n)
? How would you like to authenticate GitHub CLI?
  > Login with a web browser
  (pilih ini)
```

### Update Secret via CLI

**Command untuk update SUPABASE_ANON_KEY:**

```bash
gh secret set SUPABASE_ANON_KEY --body "sb_publishable_20II_p8hfeZ9cd2X6rpmfQ_CHlhRgrG"
```

**Atau lebih aman (pakai file):**

```bash
echo "sb_publishable_20II_p8hfeZ9cd2X6rpmfQ_CHlhRgrG" | gh secret set SUPABASE_ANON_KEY
```

### Verify Update

```bash
gh secret list
```

Harusnya output:
```
SUPABASE_ANON_KEY  Updated now  public
SUPABASE_URL       10 days ago  public
SENTRY_DSN         1 month ago  public
```

---

## 🌐 OPTION 2: Manual via GitHub Web Interface (Detailed)

### Step 1: Go to GitHub
```
https://github.com/[YOUR-ORG]/sipelorbedas
```

### Step 2: Settings Tab
Click tab **Settings** (top right, sebelah "Code")

### Step 3: Find Secrets
Di sidebar kiri cari:
```
Security
  ↓
Secrets and variables
  ↓
Actions
```

### Step 4: Edit SUPABASE_ANON_KEY
1. Cari **SUPABASE_ANON_KEY** di list
2. Click nama secret untuk open
3. Click **[Edit]** button

### Step 5: Update Value
```
Current value:
[***hidden***]

Paste baru:
sb_publishable_20II_p8hfeZ9cd2X6rpmfQ_CHlhRgrG
```

### Step 6: Save
Click **[Update secret]** (tombol biru)

### Step 7: Verify
Lihat "Last updated" berubah ke sekarang ✓

---

## 📱 OPTION 3: PowerShell Script (Windows)

Buat file: `update-github-secret.ps1`

```powershell
# ============================================
# GitHub Secrets Updater
# ============================================

# Pastikan sudah install GitHub CLI dulu
# choco install gh

$repoOwner = "YOUR_ORG"  # Ganti dengan org/username
$repoName = "sipelorbedas"
$secretName = "SUPABASE_ANON_KEY"
$secretValue = "sb_publishable_20II_p8hfeZ9cd2X6rpmfQ_CHlhRgrG"

Write-Host "Updating GitHub Secret..."
Write-Host "Repository: $repoOwner/$repoName"
Write-Host "Secret: $secretName"
Write-Host ""

# Verify logged in
Write-Host "Checking GitHub CLI login..."
gh auth status 2>&1 | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Not logged in. Running: gh auth login"
    gh auth login
}

# Update secret
Write-Host "Updating secret..."
$secretValue | gh secret set $secretName --repo "$repoOwner/$repoName"

if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Secret updated successfully!"
    Write-Host ""
    Write-Host "Verifying..."
    gh secret list --repo "$repoOwner/$repoName"
} else {
    Write-Host "❌ Failed to update secret"
    exit 1
}
```

### Run Script:
```bash
.\update-github-secret.ps1
```

---

## 🐧 OPTION 4: Bash Script (macOS/Linux)

Buat file: `update-github-secret.sh`

```bash
#!/bin/bash

# ============================================
# GitHub Secrets Updater
# ============================================

REPO_OWNER="YOUR_ORG"  # Ganti dengan org/username
REPO_NAME="sipelorbedas"
SECRET_NAME="SUPABASE_ANON_KEY"
SECRET_VALUE="sb_publishable_20II_p8hfeZ9cd2X6rpmfQ_CHlhRgrG"

echo "Updating GitHub Secret..."
echo "Repository: $REPO_OWNER/$REPO_NAME"
echo "Secret: $SECRET_NAME"
echo ""

# Check if gh is installed
if ! command -v gh &> /dev/null; then
    echo "❌ GitHub CLI not found. Installing..."
    brew install gh
fi

# Check login status
echo "Checking GitHub CLI login..."
gh auth status &> /dev/null
if [ $? -ne 0 ]; then
    echo "Not logged in. Running: gh auth login"
    gh auth login
fi

# Update secret
echo "Updating secret..."
echo "$SECRET_VALUE" | gh secret set "$SECRET_NAME" --repo "$REPO_OWNER/$REPO_NAME"

if [ $? -eq 0 ]; then
    echo "✅ Secret updated successfully!"
    echo ""
    echo "Verifying..."
    gh secret list --repo "$REPO_OWNER/$REPO_NAME"
else
    echo "❌ Failed to update secret"
    exit 1
fi
```

### Run Script:
```bash
chmod +x update-github-secret.sh
./update-github-secret.sh
```

---

## ✅ Verification Commands

### Check Secret Updated
```bash
gh secret list --repo [ORG]/sipelorbedas
```

Output harus menunjukkan:
```
SUPABASE_ANON_KEY    Updated just now
```

### Check Secret Value (optional)
```bash
# Note: Tidak bisa lihat value untuk keamanan
# Tapi bisa verify di GitHub UI
```

---

## 🚀 Next: Push Code

Setelah secret updated:

```bash
# Push commit ke GitHub
git push origin main

# Trigger GitHub Actions
# (akan otomatis run dengan secret baru)

# Monitor build
gh run list --repo [ORG]/sipelorbedas
```

---

## 📋 Checklist

### Jika pakai GitHub CLI:
- [ ] Install GitHub CLI (`gh --version`)
- [ ] Login (`gh auth login`)
- [ ] Run command update secret
- [ ] Verify (`gh secret list`)
- [ ] Done! ✅

### Jika pakai Web UI:
- [ ] Buka GitHub repo
- [ ] Settings → Secrets
- [ ] Edit SUPABASE_ANON_KEY
- [ ] Paste value baru
- [ ] Click Update
- [ ] Done! ✅

### Jika pakai Script:
- [ ] Edit script (ganti ORG_NAME)
- [ ] Run script
- [ ] Verify output
- [ ] Done! ✅

---

## ⚠️ PENTING: Ganti YOUR_ORG

Di semua command/script di atas, ganti:
```
YOUR_ORG → nama organization/username Anda
```

Contoh:
```
sipelorbedas/sipelor  ← Jika itu nama repo lengkap
```

---

## 🆘 Troubleshooting

### Issue: "gh: command not found"
**Solution**: Install GitHub CLI terlebih dahulu

### Issue: "Not authenticated"
**Solution**: Run `gh auth login`

### Issue: "Repository not found"
**Solution**: 
- Verify ORG_NAME benar
- Check akses (perlu write permission)
- Check internet connection

### Issue: Permission denied
**Solution**:
- Pastikan Anda owner/admin repo
- Atau minta access dari owner
- Gunakan personal access token jika perlu

---

## 💡 Pro Tips

1. **Use GitHub CLI** - Paling cepat & aman
2. **Save script** - Untuk future updates
3. **Verify always** - Check secret terupdate
4. **Document** - Catat waktu update di changelog

---

## 📞 Bantuan Lebih Lanjut

Kalau masih error, screenshot dan share:
1. Error message
2. Command yang dijalankan
3. Output yang muncul

Saya bisa bantu troubleshoot! 🔧

---

**Pilih salah satu method dan jalankan!** ✨
