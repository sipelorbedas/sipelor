# 🔄 Regenerate API Keys - Supabase NEW Interface

## ✅ Sekarang Saya Lihat Interface yang Benar!

Dari screenshot Anda, ini adalah **Supabase NEW interface** dengan layout berbeda. Berikut cara regenerate:

---

## 🎯 LANGKAH YANG TEPAT

### **Step 1: Cari Tombol 3 Titik (⋮) Menu**

Di setiap key (publishable atau secret), ada tombol **⋮** (three dots menu) di sebelah kanan:

```
Publishable key
├─ Name: "default"
├─ API KEY: sb_publishable_i1LZ5Ye1szt...
├─ [Copy button]
└─ [⋮ MENU] ← CLICK INI!
```

### **Step 2: Click Menu 3 Titik**

Ketika di-click, akan muncul dropdown menu dengan opsi:
- Edit
- **Rotate** (atau Regenerate)
- Delete
- Copy

### **Step 3: Click "Rotate" atau "Regenerate"**

```
⋮ Menu dropdown:
├─ Edit
├─ Rotate API Key  ← CLICK INI
├─ Delete
└─ Copy
```

### **Step 4: Confirm**

Dialog akan muncul:
```
⚠️ Are you sure?
"Rotating this key will make the old key invalid.
Applications using the old key will stop working."

[Cancel] [Confirm]
```

Click **[Confirm]**

### **Step 5: Copy New Key**

Key baru akan di-generate dan ditampilkan. Click **Copy** untuk copy ke clipboard.

---

## 📸 Visual Reference dari Screenshot Anda

```
┌─────────────────────────────────────────────┐
│ Publishable key                             │
├─────────────────────────────────────────────┤
│ Name:    default                            │
│ API KEY: sb_publishable_i1LZ5Ye1szt...  │
│                                        [Copy]│
│                                         [⋮] │ ← CLICK HERE!
│                                             │
│ Description: Publishable keys can be safely│
│             shared publicly                 │
└─────────────────────────────────────────────┘
```

---

## 🔑 WHICH KEY TO ROTATE?

### **✅ Rotate: Publishable key**
```
"This key is safe to use in browser if you have 
enabled Row Level Security (RLS) for your tables 
and configured policies."

Dalam code: SUPABASE_ANON_KEY
```

### **❌ Don't touch: Secret keys**
```
"These API keys allow privileged access to your 
project's APIs. Use in servers, functions, 
workers or other backend components of your 
application."

Dalam code: SUPABASE_SERVICE_ROLE_KEY
```

**UNTUK SECURITY FIX INI, HANYA ROTATE PUBLISHABLE KEY SAJA!**

---

## 🚀 COMPLETE WORKFLOW

```
1. Buka Settings → API Keys ✓ (Anda sudah di sini)
   
2. Cari PUBLISHABLE KEY section
   
3. Click ⋮ (three dots menu)
   
4. Click "Rotate API Key"
   
5. Confirm di dialog
   
6. Copy key baru
   
7. Go to GitHub
   ├─ Settings → Secrets → Actions
   ├─ Find: SUPABASE_ANON_KEY
   ├─ Edit
   ├─ Paste key baru
   └─ Update secret
```

**Total time: 5 menit** ⏱️

---

## 📋 Verification Checklist

### Di Supabase:
- [ ] Buka Settings → API Keys
- [ ] Lihat Publishable key section
- [ ] Click ⋮ menu di sebelah kanan
- [ ] Click "Rotate API Key"
- [ ] Confirm rotation
- [ ] Copy key baru

### Di GitHub:
- [ ] Go to repo Settings → Secrets → Actions
- [ ] Find SUPABASE_ANON_KEY
- [ ] Click Edit
- [ ] Paste key baru
- [ ] Update secret

### Verification:
- [ ] Old key invalid
- [ ] New key updated in GitHub
- [ ] Ready to deploy! ✅

---

## 🆘 Jika Masih Tidak Ketemu?

Coba ini:
1. **Scroll ke kanan** - Mungkin tombol di luar viewport
2. **Hover di area key** - Mungkin tombol muncul saat hover
3. **Cek 3-dot menu** - Pasti ada di sana

---

## 💡 Pro Tips

### Tip 1: Publishable vs Secret Key
- **Publishable** (bisa di-share public) ← ROTATE INI
- **Secret** (sangat rahasia) ← JANGAN SENTUH

### Tip 2: Interface Baru Supabase
- Mereka ganti dari "anon/service_role" ke "publishable/secret"
- Sebenarnya sama, cuma nama dan layout yang beda

### Tip 3: Timing
- Bisa langsung rotate setelah confirmation
- Old key jadi invalid instantly
- Grace period: ~5-10 menit untuk transition

---

**Status**: Sekarang jelas dimana tombolnya! ✅

Silakan:
1. Click ⋮ menu di publishable key
2. Click "Rotate API Key"
3. Confirm
4. Copy key baru
5. Update GitHub Secrets

Done! 🎉
