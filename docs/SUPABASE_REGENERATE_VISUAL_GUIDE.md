# 🎯 Supabase - Mana Yang Harus Di-Ganti? (Visual Guide)

## 📸 Berdasarkan Gambar Dashboard Supabase

Dari gambar yang Anda attach, ini adalah halaman API Keys Supabase. Mari saya jelaskan mana yang perlu di-ganti:

---

## ✅ YANG HARUS DI-REGENERATE

### **Pilih: "anon" (public)**

```
┌─────────────────────────────────────────┐
│ anon  public                            │  ← INI YANG HARUS DI-REGENERATE
│                                         │
│ eyJhbGciOi0jT1UzI1N1NzI1N1NzI...     │
│                                    [Copy] │
└─────────────────────────────────────────┘

Penjelasan:
- Ini adalah SUPABASE_ANON_KEY
- Digunakan oleh Flutter app (client-side)
- Safe untuk di-share dalam public code
- INI YANG PERLU DIGANTI ✅
```

---

## ❌ YANG JANGAN DI-TOUCH

### **Jangan sentuh: "service_role" (secret)**

```
┌─────────────────────────────────────────┐
│ service_role [secret] 🔴               │  ← JANGAN TOUCH!
│                                         │
│ eyJhbGciOi0jT1UzI1N1NzI1N1NzI...     │
│                                    [Copy] │
└─────────────────────────────────────────┘

Penjelasan:
- Ini adalah SERVICE_ROLE_KEY
- Untuk backend saja (sangat rahasia)
- JANGAN pernah expose
- Tidak perlu di-ganti untuk security fix ini ❌
```

---

## 🎯 LANGKAH YANG TEPAT

### Langkah 1: Di Dashboard Supabase
```
Settings
   ↓
API
   ↓
Cari: "anon public" (bukan service_role)
   ↓
Click tombol Regenerate di sebelahnya
   ↓
Copy key baru
```

### Langkah 2: Di GitHub
```
Repo Settings
   ↓
Secrets and variables → Actions
   ↓
Cari: SUPABASE_ANON_KEY (bukan SERVICE_ROLE_KEY)
   ↓
Edit
   ↓
Paste key baru
   ↓
Update secret
```

---

## 📋 Cheat Sheet

| Key | Label di Supabase | Guna | Perlu Ganti? |
|-----|-------------------|------|-------------|
| **ANON KEY** | anon, public | Flutter app (client) | ✅ **YES** |
| **SERVICE ROLE KEY** | service_role, secret | Backend only | ❌ **NO** |
| **JWT SECRET** | jwt_secret | Internal | ❌ **NO** |

---

## 🔍 Visual Cue: Cara Membedakan

### ANON KEY (yang mau diubah):
- Label: **"anon"** + **"public"**
- Warna: Normal (tidak ada warning)
- Keterangan: "This key is safe to use in browser if you have enabled Row Level Security"
- Lokasi: **PALING ATAS**

### SERVICE ROLE KEY (jangan sentuh):
- Label: **"service_role"** + **"secret"** (merah!)
- Warna: Ada label merah "secret"
- Keterangan: "This key has the ability to bypass Row Level Security"
- Lokasi: Di bawah anon key

---

## ⚠️ Jangan Bingung Ini:

❌ **SALAH**: Regenerate service_role
✅ **BENAR**: Regenerate anon saja

❌ **SALAH**: Ganti dua-duanya
✅ **BENAR**: Ganti anon key saja

---

## 📸 Screenshot Reference

Dari gambar Anda:

```
[Judul] API Keys
[Sub]   Configure API keys to securely control access to your project

[Tab] Publishable and secret API keys | Legacy anon, service_role API keys ← Click ini
                                        
┌─ BAGIAN INI ─────────────────────────────────────┐
│                                                    │
│  anon  public        ← PILIH INI                  │
│  [Key yang panjang]                               │
│  [Copy button]       ← CLICK REGENERATE di sini   │
│                                                    │
│  service_role [secret] ← ABAIKAN, jangan sentuh!  │
│  [Key yang panjang]                               │
│  [Copy button]                                    │
│                                                    │
└────────────────────────────────────────────────────┘
```

---

## ✨ Ringkasan Singkat

**Yang perlu diganti**: `anon key` (public) 
**Yang tidak perlu**: `service_role key` (secret)

**Tempat regenerate**: Settings → API → "anon public" section

---

**Sudah jelas?** 🎯

Kalau masih bingung, cukup:
1. Buka Supabase (https://app.supabase.com)
2. Cari yang label **"anon"** (bukan "service_role")
3. Click regenerate
4. Copy & paste ke GitHub

Done! ✅
