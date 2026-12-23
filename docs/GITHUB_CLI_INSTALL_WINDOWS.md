# 🔧 Install GitHub CLI di Windows

## ❌ Error: "gh is not recognized"

Dari screenshot Anda, GitHub CLI belum terinstall di Windows. Mari install terlebih dahulu.

---

## 🚀 OPTION 1: Gunakan Chocolatey (Recommended)

### Step 1: Install Chocolatey (jika belum punya)

Buka **PowerShell as Administrator** dan jalankan:

```powershell
Set-ExecutionPolicy Bypass -Scope Process -Force
[System.Net.ServicePointManager]::SecurityProtocol = [System.Net.ServicePointManager]::SecurityProtocol -bor 3072
iex ((New-Object System.Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
```

### Step 2: Install GitHub CLI

```powershell
choco install gh
```

### Step 3: Verify Installation

```powershell
gh --version
```

Harusnya output:
```
gh version X.X.X (YYYY-MM-DD)
```

---

## 🚀 OPTION 2: Download Installer (Manual)

### Step 1: Download
Buka: https://github.com/cli/cli/releases

Cari file: `gh_*_windows_amd64.msi`

Contoh: `gh_2.48.0_windows_amd64.msi`

Click untuk download.

### Step 2: Run Installer
Double-click file `.msi` yang sudah di-download.

Ikuti wizard sampai selesai.

### Step 3: Restart PowerShell
Close dan buka PowerShell baru.

### Step 4: Verify
```powershell
gh --version
```

---

## 🚀 OPTION 3: Gunakan WinGet (Windows 11+)

```powershell
winget install GitHub.cli
```

Verify:
```powershell
gh --version
```

---

## ✅ Setelah Install: Login

```powershell
gh auth login
```

Ikuti prompt:
```
? What is your preferred protocol for Git operations over HTTPS? (Y/n)
→ Y (tekan Enter)

? How would you like to authenticate GitHub CLI?
→ Login with a web browser (pilih ini)

(Browser akan terbuka untuk authenticate)
```

---

## 🎯 Setelah Login: Update Secret

```powershell
echo "sb_publishable_20II_p8hfeZ9cd2X6rpmfQ_CHlhRgrG" | gh secret set SUPABASE_ANON_KEY
```

Harusnya output:
```
✓ Set secret SUPABASE_ANON_KEY for [org]/[repo]
```

---

## ✨ Verify Secret Updated

```powershell
gh secret list
```

Output:
```
SUPABASE_ANON_KEY    Updated just now  internal
SUPABASE_URL         10 days ago       internal
SENTRY_DSN          1 month ago       internal
```

---

## 🆘 Jika Masih Error

### Error: "Chocolatey is not recognized"
**Solution**: Tutup dan buka PowerShell baru sebagai Administrator

### Error: "Failed to initialize: unable to access GitHub"
**Solution**: 
- Check internet connection
- Run: `gh auth login` dulu
- Then try again

### Error: Permission denied
**Solution**:
- Buka PowerShell **as Administrator**
- Try again

---

## ⏭️ Setelah Berhasil

```powershell
# 1. Verify update
gh secret list

# 2. Push code
git push origin main

# 3. GitHub Actions akan otomatis run dengan key baru
```

---

## 💡 Pro Tips

1. **Always use PowerShell as Admin** untuk install/update
2. **Verify version**: `gh --version` untuk pastikan terinstall
3. **Login once**: `gh auth login` cukup 1x, permanent
4. **Can use anywhere**: Setelah install, bisa di folder manapun

---

## 📋 Checklist

- [ ] Buka PowerShell as Administrator
- [ ] Install GitHub CLI (choco/installer/winget)
- [ ] Verify: `gh --version`
- [ ] Login: `gh auth login`
- [ ] Update secret: `echo "key" | gh secret set SUPABASE_ANON_KEY`
- [ ] Verify: `gh secret list`
- [ ] Done! ✅

---

**Jalankan install terlebih dahulu, lalu secret update!** 🚀
