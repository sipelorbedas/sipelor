# ✅ Final Step: Update Secret di GitHub

## 🎉 Sempurna! Anda Sudah di Halaman yang Benar!

Dari screenshot, Anda sudah di:
```
Settings → Secrets and variables → Actions
```

Di halaman ini saya lihat:

```
Repository secrets
├─ SUPABASE_ANON_KEY_PROD    [Last updated: now]  [Edit] [Delete]
```

---

## 🎯 LANGKAH TERAKHIR (1 Menit)

### **Option 1: Jika Ada SUPABASE_ANON_KEY (bukan _PROD)**

Cari di list:
```
SUPABASE_ANON_KEY  (tanpa _PROD)
```

Click nama secret ini.

### **Option 2: Jika Hanya Ada SUPABASE_ANON_KEY_PROD**

Gunakan yang ini (PROD version):
```
SUPABASE_ANON_KEY_PROD  ← Click ini
```

---

## 📝 Update Secret Value

### **Step 1: Click pada Secret Name**

Di screenshot, click pada:
```
🔒 SUPABASE_ANON_KEY_PROD
```

Atau kalau ada, click:
```
🔒 SUPABASE_ANON_KEY
```

### **Step 2: Editor Akan Muncul**

Akan terbuka page untuk edit, ada field:
```
Name: SUPABASE_ANON_KEY_PROD
Value: [***hidden***]
```

### **Step 3: Click Edit atau Update Button**

Cari tombol:
- **[Edit]** (pensil icon)
- atau **[Update]** button

Click untuk edit value.

### **Step 4: Paste Key Baru**

Di field Value, hapus yang lama dan paste:
```
sb_publishable_20II_p8hfeZ9cd2X6rpmfQ_CHlhRgrG
```

### **Step 5: Save**

Click **[Update secret]** (tombol biru)

---

## ✅ Verification

Setelah update, Anda akan melihat:
```
SUPABASE_ANON_KEY_PROD    Last updated: now  [Edit] [Delete]
```

Timestamp berubah ke **"now"** = Updated dengan sukses! ✓

---

## 🚀 Setelah Selesai Update

```bash
# Go to your project folder
cd d:\RAMA\PROJECT-DISPORA\sipelorbedas\sipelor

# Push changes ke GitHub
git push origin main

# GitHub Actions akan otomatis:
# 1. Build app dengan secret baru
# 2. Deploy ke production
# 3. App akan pakai SUPABASE_ANON_KEY baru
```

---

## 📋 Final Checklist

- [ ] Anda di halaman "Actions secrets and variables"
- [ ] Lihat list secrets (SUPABASE_ANON_KEY atau SUPABASE_ANON_KEY_PROD)
- [ ] Click pada secret name
- [ ] Click [Edit] button
- [ ] Hapus value lama
- [ ] Paste key baru: `sb_publishable_20II_p8hfeZ9cd2X6rpmfQ_CHlhRgrG`
- [ ] Click [Update secret]
- [ ] Verify timestamp berubah ke "now"
- [ ] Done! ✅

---

## 💡 Quick Summary

Dari gambar Anda sekarang:
1. ✓ Sudah di halaman yang benar (Actions secrets)
2. ✓ Bisa lihat SUPABASE_ANON_KEY_PROD
3. → Tinggal click, edit, paste, dan update!

**Super simpel, cuma 2-3 click!** 🎯

---

## 🎉 Hasil Akhir

Setelah update:
```
Repository secrets
├─ SUPABASE_ANON_KEY_PROD
│  └─ Value: sb_publishable_20II_p8hfeZ9cd2X6rpmfQ_CHlhRgrG ✓
│  └─ Last updated: now ✓
```

Ready untuk production! 🚀

---

**Sekarang tinggal click dan update!** 👍
