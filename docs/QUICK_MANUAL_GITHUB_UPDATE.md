# 🌐 MANUAL Way (Tanpa GitHub CLI)

Kalau tidak mau install GitHub CLI, bisa langsung di web GitHub:

---

## 🎯 3 Langkah Mudah

### **Langkah 1: Buka GitHub**
```
https://github.com/[YOUR-ORG]/sipelorbedas
```

### **Langkah 2: Settings → Secrets**
```
[Settings] tab (top right)
  ↓
[Secrets and variables] (left sidebar)
  ↓
[Actions] tab
```

### **Langkah 3: Update SUPABASE_ANON_KEY**

1. Cari **SUPABASE_ANON_KEY** di list
2. Click nama secret untuk open
3. Click **[Update]** atau **[Edit]** button
4. **Hapus** value lama
5. **Paste** value baru:
   ```
   sb_publishable_20II_p8hfeZ9cd2X6rpmfQ_CHlhRgrG
   ```
6. Click **[Update secret]** (blue button)

---

## ✅ Done!

Secret updated in GitHub! ✓

Sekarang tinggal push code:

```bash
git push origin main
```

GitHub Actions akan otomatis deploy dengan key baru! 🚀

---

**Ini adalah cara paling simpel tanpa perlu install apapun!** 👍
