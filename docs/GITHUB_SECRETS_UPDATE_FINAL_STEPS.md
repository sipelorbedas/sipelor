# 🔐 Update GitHub Secrets - Final Steps

## ✅ Key Baru Anda Siap Untuk Di-Update

**New Supabase API Key** (Publishable):
```
sb_publishable_20II_p8hfeZ9cd2X6rpmfQ_CHlhRgrG
```

---

## 🚀 UPDATE GITHUB SECRETS SEKARANG

### **Step 1: Go to GitHub Repository**

Buka repository Anda di GitHub:
```
https://github.com/[YOUR-ORG]/sipelorbedas
```

### **Step 2: Open Settings**

Klik tab **Settings** (sebelah kanan, di atas code)

### **Step 3: Open Secrets and Variables**

Di sidebar kiri, cari **"Secrets and variables"**:
```
Secrets and variables
  ↓
Actions
```

Click **Actions**

### **Step 4: Find SUPABASE_ANON_KEY**

Anda akan lihat list secrets:
```
Repository secrets
├─ SUPABASE_ANON_KEY    [Edit] [🗑️]
├─ SUPABASE_URL         [Edit] [🗑️]
└─ SENTRY_DSN           [Edit] [🗑️]
```

Click **SUPABASE_ANON_KEY** untuk open

### **Step 5: Edit Secret**

Akan muncul:
```
Secret name: SUPABASE_ANON_KEY

Value: [________________________________]

[Update secret] button (blue)
```

Click tombol **[Edit]** atau **[Update]** jika ada

### **Step 6: Paste New Key**

Di field **Value**, paste key baru:
```
sb_publishable_20II_p8hfeZ9cd2X6rpmfQ_CHlhRgrG
```

### **Step 7: Update Secret**

Click tombol **[Update secret]** (blue button)

---

## ✅ Done!

Secret updated instantly! ✓

Sekarang key baru siap digunakan untuk deployment.

---

## 🔍 Verification

Untuk verify bahwa secret sudah updated:

1. Go to **Settings → Secrets and variables → Actions**
2. Cari **SUPABASE_ANON_KEY**
3. Lihat **"Last updated"** timestamp
4. Harus menunjukkan **"Updated just now"** atau waktu terbaru

---

## 📋 Verification Checklist

- [ ] Buka GitHub repository
- [ ] Click Settings tab
- [ ] Click Secrets and variables → Actions
- [ ] Find SUPABASE_ANON_KEY
- [ ] Click Edit
- [ ] Paste: `sb_publishable_20II_p8hfeZ9cd2X6rpmfQ_CHlhRgrG`
- [ ] Click Update secret
- [ ] Check "Last updated" shows recent time
- [ ] Done! ✅

---

## 🚀 Next Steps

Setelah GitHub Secrets updated:

1. **Push code changes** (jika ada):
   ```bash
   git push origin main
   ```

2. **Trigger deployment**:
   - GitHub Actions akan otomatis run
   - Menggunakan key baru dari secrets
   - Deploy ke production

3. **Verify app works**:
   - Download app atau refresh web
   - Login dengan test credentials
   - Cek koneksi ke Supabase OK

4. **Monitor logs**:
   - GitHub Actions logs
   - Lihat ada error atau success message

---

## 💾 Reference: Current Keys Setup

```
SUPABASE_ANON_KEY (UPDATED ✓)
└─ sb_publishable_20II_p8hfeZ9cd2X6rpmfQ_CHlhRgrG

SUPABASE_URL (NO CHANGE)
└─ https://gbhprmibbcqfwjgrkfzq.supabase.co

SENTRY_DSN (NO CHANGE)
└─ https://[key]@[domain]/[project]
```

---

## ⏰ Timeline

| Time | Status |
|------|--------|
| Now | Key updated in GitHub ✓ |
| Next push | GitHub Actions uses new key |
| Deployment | App uses new key |
| 1-2 hours | Full transition complete |

---

## ✨ You're Done!

**Congratulations!** 🎉

Supabase API key sudah:
✅ Di-generate di Supabase console
✅ Di-update di GitHub Secrets
✅ Ready untuk production deployment

Sekarang app akan menggunakan key baru dan secure! 🔒

---

**Status**: COMPLETE ✅  
**Next**: Deploy & verify in production
