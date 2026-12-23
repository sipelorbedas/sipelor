# 🔑 Create NEW API Key (Tidak Ada Rotate/Regenerate)

## ✅ Sekarang Jelas! Tidak Ada Opsi Rotate/Regenerate

Dari screenshot terbaru, interface Supabase **tidak memiliki tombol Rotate/Regenerate**. 

**Cara Supabase menangani ini**: **Delete lama, Create baru!**

---

## 🚀 LANGKAH YANG TEPAT

### **Step 1: Create New Publishable Key**

Di bagian **"Publishable key"**, ada tombol:
```
+ New publishable key  ← CLICK INI!
```

### **Step 2: Create Dialog**

Setelah click, dialog akan muncul untuk membuat key baru:
```
Create new publishable key

Name: [input field]
(e.g., "production", "mobile_app", etc.)

[Cancel] [Create]
```

Isi nama, misal: `production` atau `app-v2`

Click **[Create]**

### **Step 3: Copy New Key**

Key baru sudah ter-generate. Lihat di list:
```
Publishable key
├─ default (lama) → sb_publishable_i1LZ5Ye1szt...
└─ production (BARU) → sb_publishable_[NEW KEY]
```

Click **[Copy]** pada key baru.

### **Step 4: Update GitHub Secrets**

```
GitHub Settings
  ↓
Secrets and variables → Actions
  ↓
Find: SUPABASE_ANON_KEY
  ↓
Edit
  ↓
Paste key baru
  ↓
Update secret
```

### **Step 5: (Optional) Delete Old Key**

Setelah beberapa hari (pastikan app sudah pakai key baru):

```
Publishable key → default (lama)
  ↓
Click ⋮ menu
  ↓
Click "Delete API key"
  ↓
Confirm
```

---

## 📸 Visual dari Screenshot Anda

```
┌──────────────────────────────────────────┐
│ Publishable key                          │
│                                          │
│ ┌─ NAME ──────── API KEY ────┐          │
│ │ default      sb_publishable │ [Copy]  │
│ │              [hidden...]    │ [⋮]     │
│ │ "Publishable keys can be... │          │
│ └──────────────────────────────┘          │
│                              + New publishable key │
│                                          │
└──────────────────────────────────────────┘
```

---

## ✨ WORKFLOW COMPLETE

```
1. Click "+ New publishable key"
   
2. Enter name (e.g., "production")
   
3. Click [Create]
   
4. Copy new key
   
5. Update GitHub Secrets with new key
   
6. (Wait few hours for app to use new key)
   
7. Delete old key (optional, but recommended)
```

**Total time: 5-10 menit** ⏱️

---

## 📋 Verification Checklist

### Step 1: Create New Key
- [ ] Click "+ New publishable key"
- [ ] Enter name for new key
- [ ] Click [Create]
- [ ] New key appears in list

### Step 2: Copy & Update GitHub
- [ ] Copy new key
- [ ] Go to GitHub Settings → Secrets
- [ ] Find SUPABASE_ANON_KEY
- [ ] Edit and paste new key
- [ ] Update secret

### Step 3: Deploy & Verify
- [ ] Push changes to main
- [ ] GitHub Actions builds with new key
- [ ] Deploy new version
- [ ] Test app connectivity

### Step 4: Cleanup (After Verified)
- [ ] Wait 24-48 hours for full transition
- [ ] Delete old key (click ⋮ → Delete API key)
- [ ] Confirm deletion

---

## 🎯 Key Naming Convention

Saran nama untuk key baru:

```
❌ JANGAN: "new_key", "temp", "test"
✅ BAIK:   "production", "mobile_app", "v2", "current"

Contoh:
- "production" (untuk prod deployment)
- "mobile-app-v2" (untuk app version baru)
- "sipelor-main" (untuk project-specific)
```

---

## ⚠️ PENTING: Timing

### Sebelum Delete Key Lama:
1. Pastikan app sudah pakai key baru (tunggu deployment)
2. Lihat di logs: app connect dengan key baru ✓
3. Test semua feature (login, booking, etc.)

### Jangan Delete Terlalu Cepat:
```
Time    Status
─────────────────────────────
T+0min  Create new key ✓
T+5min  Update GitHub Secrets ✓
T+10min Push code
T+15min GitHub Actions build ✓
T+20min App deployed
T+30min App uses new key ✓
────────────────────────── 
T+1hr   SAFE to delete old key
```

---

## 💡 Pro Tips

### Tip 1: Keep 2 Keys During Transition
- Old key: masih aktif untuk app lama
- New key: untuk app baru/updated
- Jangan delete sampe semua clients updated

### Tip 2: Naming untuk Multiple Keys
```
Supabase bisa punya multiple active keys:
├─ production (active)
├─ staging (untuk testing)
└─ mobile-app (for apps)
```

### Tip 3: Secret Key
- Untuk secret key, sama prosesnya
- Tapi untuk backend saja (jangan share)
- Biasanya tidak perlu rotate sering-sering

---

## 🔒 Security Best Practices

✅ **DO**:
- Create named keys untuk berbagai environment
- Delete old key setelah transition
- Keep track of active keys
- Rotate keys setiap 3-6 bulan

❌ **DON'T**:
- Delete key terlalu cepat
- Share new key di public
- Lupa update semua tempat yang pakai key
- Biarkan multiple old keys active

---

## 📚 Summary: OLD vs NEW Key Method

| Aspek | Old Supabase | New Supabase (Anda) |
|-------|--------------|-------------------|
| Rotate Key | 1 button | Create new + Delete old |
| Time | 1 step | 3 steps |
| Safety | Instant | Safer (transition time) |
| Naming | Generic | Custom names |

---

## ✅ You're Ready!

Sekarang sudah jelas cara regenerate key di Supabase Anda:

1. **Create** new key dengan "+ New publishable key"
2. **Copy** key baru
3. **Update** GitHub Secrets
4. **Deploy** dengan key baru
5. **Delete** key lama setelah verified

Go! 🚀
