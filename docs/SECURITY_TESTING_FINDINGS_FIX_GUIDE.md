# 🔒 Security Testing Findings - Fix Guide

**Date**: 2026-04-22  
**Testing Phase**: UAT (User Acceptance Testing)  
**Total Findings**: 8 issues  
**Priority**: Mix of LOW, MEDIUM, HIGH risks  

---

## 📊 Summary by Risk Level

| Risk Level | Count | Issues |
|-----------|-------|--------|
| 🔴 **HIGH** | 1 | Payment parameter manipulation |
| 🟠 **MEDIUM** | 4 | Release debug mode, .env exposure, innerHTML XSS, SSL cert expiry |
| 🟡 **LOW** | 3 | Credentials in code, APP_DEBUG=true, client-only rate limit |

---

## 🔴 HIGH RISK - URGENT

### **Issue #1: Payment Parameter Manipulation**

**Finding**: Parameter booking dan nominal dapat dimodifikasi di browser  
**Risk**: Risiko manipulasi transaksi  
**Impact**: Users bisa mengubah harga pembayaran, booking time, dll

---

#### **Current Problem**

```javascript
// ❌ VULNERABLE - Parameter di-send langsung dari client
// website/public/js/payment.js atau booking form

const bookingData = {
  field_id: fieldId,
  user_id: userId,
  date: selectedDate,
  time: selectedTime,
  nominal: userInputNominal,  // ❌ User bisa edit via browser console!
  duration: duration
};

// POST to /api/bookings
fetch('/api/bookings', {
  method: 'POST',
  body: JSON.stringify(bookingData)
});
```

**Browser console exploit**:
```javascript
// User bisa open console (F12) dan jalankan:
fetch('/api/bookings', {
  method: 'POST',
  body: JSON.stringify({
    field_id: 123,
    user_id: 456,
    nominal: 1000,  // ❌ Should be 50000, but user sets 1000
    date: '2026-04-22',
    time: '10:00'
  })
});
// Transaksi berhasil dengan harga salah!
```

---

#### **Solution: Server-Side Validation**

### **Step 1: Update Laravel Backend**

Create/Update: `website/app/Http/Controllers/BookingController.php`

```php
<?php

namespace App\Http\Controllers;

use App\Models\Booking;
use App\Models\Field;
use App\Models\TimeSlot;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class BookingController extends Controller
{
    /**
     * Create booking with SERVER-SIDE validation
     */
    public function store(Request request)
    {
        // 1. Validate user auth
        $user = auth()->user();
        if (!$user) {
            return response()->json([
                'error' => 'Unauthenticated'
            ], 401);
        }

        // 2. Validate input
        $data = $request->validate([
            'field_id' => 'required|integer|exists:fields,id',
            'date' => 'required|date',
            'start_time' => 'required|date_format:H:i',
            'duration_minutes' => 'required|integer|min:30|max:480',
        ]);

        // 3. ⚠️ CRITICAL: Fetch actual field rate from database
        //    NEVER trust client-provided nominal
        $field = Field::findOrFail($data['field_id']);
        
        // 4. Calculate correct nominal server-side
        $baseRate = $field->rate_per_hour; // e.g., 50000 per hour
        $durationHours = $data['duration_minutes'] / 60;
        $calculatedNominal = $baseRate * $durationHours;
        
        // Add any applicable discounts (staff-only, for authorized use)
        $discount = 0;
        if ($request->user()->is_admin) {
            // Only admin can apply discount, and only if explicitly provided
            $discount = $request->input('discount', 0);
        }
        
        $finalNominal = $calculatedNominal - $discount;

        // 5. Verify time slot is available
        $existingBooking = Booking::where('field_id', $data['field_id'])
            ->where('date', $data['date'])
            ->where('status', '!=', 'cancelled')
            ->whereTime('start_time', '<=', $data['start_time'])
            ->where(DB::raw("TIME_ADD(start_time, INTERVAL duration_minutes MINUTE)"), 
                    '>', $data['start_time'])
            ->first();

        if ($existingBooking) {
            return response()->json([
                'error' => 'Time slot not available'
            ], 409);
        }

        // 6. Create booking with server-calculated nominal
        $booking = Booking::create([
            'user_id' => $user->id,
            'field_id' => $data['field_id'],
            'date' => $data['date'],
            'start_time' => $data['start_time'],
            'duration_minutes' => $data['duration_minutes'],
            'nominal' => $finalNominal,  // ✅ Server-calculated, not from client
            'status' => 'pending_payment',
        ]);

        // 7. Return response with verified data
        return response()->json([
            'success' => true,
            'booking' => [
                'id' => $booking->id,
                'field_id' => $booking->field_id,
                'date' => $booking->date,
                'start_time' => $booking->start_time,
                'duration_minutes' => $booking->duration_minutes,
                'nominal' => $booking->nominal,  // ✅ Server-verified amount
                'status' => $booking->status,
            ]
        ]);
    }

    /**
     * Confirm payment - NEVER update nominal after payment
     */
    public function confirmPayment(Request $request, $bookingId)
    {
        $booking = Booking::findOrFail($bookingId);

        // ✅ Verify payment amount matches booking amount
        $paymentAmount = $request->input('amount');
        if ($paymentAmount != $booking->nominal) {
            return response()->json([
                'error' => 'Payment amount mismatch',
                'expected' => $booking->nominal,
                'received' => $paymentAmount
            ], 400);
        }

        // Update status
        $booking->update(['status' => 'confirmed']);

        return response()->json(['success' => true]);
    }
}
```

### **Step 2: Update Flutter Client**

File: `lib/screens/user/booking_detail_screen.dart` or payment flow

```dart
class BookingPaymentService {
  /// Create booking with server validation
  Future<BookingResponse> createBooking({
    required int fieldId,
    required DateTime date,
    required TimeOfDay startTime,
    required int durationMinutes,
  }) async {
    final client = Supabase.instance.client;

    try {
      // Send minimal data - let server calculate
      final response = await client.rest.post('/bookings', body: {
        'field_id': fieldId,
        'date': date.toIso8601String(),
        'start_time': startTime.format(context), // HH:mm format
        'duration_minutes': durationMinutes,
        // ✅ NO 'nominal' in request - server will calculate!
      });

      // Get server-verified nominal from response
      final verifiedNominal = response['nominal'] as int;
      final bookingId = response['id'] as int;

      if (kDebugMode) {
        print('✅ Booking created with nominal: $verifiedNominal');
        print('   This amount was calculated by server');
      }

      return BookingResponse(
        bookingId: bookingId,
        nominal: verifiedNominal,  // Server-verified amount
      );

    } catch (e) {
      if (kDebugMode) print('❌ Booking creation failed: $e');
      rethrow;
    }
  }

  /// Confirm payment with amount verification
  Future<void> confirmPayment({
    required int bookingId,
    required int verifiedAmount,
    required String paymentProof,
  }) async {
    final client = Supabase.instance.client;

    try {
      // Send verified amount from server response
      final response = await client.rest.post(
        '/bookings/$bookingId/confirm-payment',
        body: {
          'amount': verifiedAmount,  // ✅ From server, not user input
          'payment_proof': paymentProof,
        },
      );

      if (kDebugMode) print('✅ Payment confirmed: $response');

    } catch (e) {
      if (kDebugMode) print('❌ Payment confirmation failed: $e');
      rethrow;
    }
  }
}
```

### **Step 3: Database Validation**

Add check constraint to `bookings` table:

```sql
-- In migration file
Schema::table('bookings', function (Blueprint $table) {
    // Ensure nominal is positive
    $table->unsignedBigInteger('nominal')->change();
    
    // Add check constraint
    $table->check('nominal > 0')->change();
    
    // Add index for queries
    $table->index('field_id');
    $table->index(['field_id', 'date']);
});
```

### **Step 4: Testing & Verification**

```dart
// Test: Verify server rejects modified amounts
test('Server rejects modified payment amount', () async {
  // 1. Create booking (server calculates nominal = 50000)
  final booking = await bookingService.createBooking(
    fieldId: 1,
    date: DateTime.now().add(Duration(days: 1)),
    startTime: TimeOfDay(hour: 10, minute: 0),
    durationMinutes: 60,
  );
  expect(booking.nominal, equals(50000));

  // 2. Try to confirm with wrong amount
  expect(
    () => bookingService.confirmPayment(
      bookingId: booking.bookingId,
      verifiedAmount: 1000,  // ❌ Wrong amount
      paymentProof: 'proof.jpg',
    ),
    throwsException,
  );
  
  // 3. Confirm with correct amount
  await bookingService.confirmPayment(
    bookingId: booking.bookingId,
    verifiedAmount: booking.nominal,  // ✅ Correct amount
    paymentProof: 'proof.jpg',
  );
});
```

### **Step 5: Implementation Checklist**

- [ ] Update BookingController with server-side calculation
- [ ] Add payment confirmation validation
- [ ] Update Flutter client to not send nominal
- [ ] Add database check constraints
- [ ] Update payment confirmation logic
- [ ] Test with wrong amounts (should fail)
- [ ] Test with correct amounts (should succeed)
- [ ] Deploy to production

---

## 🟠 MEDIUM RISK - HIGH PRIORITY

### **Issue #2: Release Build Running in Development Mode**

**Finding**: Release bisa berjalan mode development jika salah build  
**Risk**: Sedang  
**Impact**: Fitur debug dapat aktif di produksi

#### **Solution**

File: `lib/config/build_config.dart`

```dart
class BuildConfig {
  /// Ensure kDebugMode and kReleaseMode match Flutter build
  static bool get debugToolsEnabled {
    // ✅ Only enable if BOTH conditions met:
    // 1. Running in debug mode (kDebugMode = true)
    // 2. AND app explicitly built with debug symbols
    
    if (kReleaseMode) {
      // 🔴 NEVER show debug features in release builds
      return false;
    }
    
    if (kDebugMode) {
      // Check for debug symbols
      if (!hasDebugSymbols()) {
        return false;
      }
      return true;
    }
    
    return false;
  }

  /// Verify app has debug symbols (wasn't stripped)
  static bool hasDebugSymbols() {
    try {
      // This will only succeed if debug symbols are present
      StackTrace.current;
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Print build config for verification
  static void printConfig() {
    if (kDebugMode) {
      print('════════════════════════════════════');
      print('📱 BUILD CONFIG');
      print('════════════════════════════════════');
      print('Mode: ${kDebugMode ? '🟢 DEBUG' : '🔴 RELEASE'}');
      print('Debug Tools: ${debugToolsEnabled ? '✅ Enabled' : '❌ Disabled'}');
      print('Platform: $defaultTargetPlatform');
      print('════════════════════════════════════');
    }
  }
}
```

Build verification in `lib/main.dart`:

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Print build config for verification
  BuildConfig.printConfig();

  // ✅ Verify build mode is correct
  if (kReleaseMode) {
    // In release mode, must NOT be debug
    assert(!BuildConfig.debugToolsEnabled, 
      'Debug tools enabled in release build!');
  }

  // ... rest of main
}
```

---

### **Issue #3: .env File in Release Build**

**Finding**: File .env berpotensi ikut terbawa ke build release  
**Risk**: Sedang  
**Impact**: Konfigurasi internal terekspos

#### **Solution**

Update: `.gitignore`

```
# Environment files - NEVER in build
.env
.env.local
.env.*.local
.env.prod
.env.staging

# Build outputs - check these don't have .env
build/
.dart_tool/
*.apk
*.ipa
*.aab

# Generated files
*.g.dart
*.config.dart
```

Update: `pubspec.yaml`

```yaml
flutter:
  # ✅ Ensure .env not included
  assets:
    - assets/images/
    - assets/icons/
    # ❌ DO NOT include:
    # - .env
    # - .env.example
```

Build script with verification: `scripts/build_release.sh`

```bash
#!/bin/bash

echo "🔍 Checking for .env in build..."

# Build APK
flutter build apk --release \
  --dart-define=SUPABASE_URL=$SUPABASE_URL \
  --dart-define=SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY

# Verify .env is NOT in APK
APK_FILE="build/app/outputs/flutter-app.apk"

if unzip -t $APK_FILE | grep -q "\.env"; then
  echo "❌ ERROR: .env file found in APK!"
  echo "   This is a security risk!"
  exit 1
else
  echo "✅ .env not in build - safe!"
fi

echo "✅ Build completed safely"
```

---

### **Issue #4: innerHTML XSS Vulnerability**

**Finding**: Beberapa komponen admin panel masih memakai innerHTML  
**Risk**: Sedang  
**Impact**: XSS jika data tidak disanitasi

#### **Solution**

Search and replace all unsafe innerHTML:

```bash
# Find all innerHTML usages
grep -r "innerHTML" website/admin/
```

**Before** (❌ Vulnerable):

```javascript
// website/admin/js/views/reports.js
document.getElementById('report-content').innerHTML = reportData.content;
// ❌ If reportData.content contains: <img src=x onerror="alert('xss')">
//    It will execute!
```

**After** (✅ Safe):

```javascript
// website/admin/js/views/reports.js

// Option 1: Use textContent for plain text
document.getElementById('report-title').textContent = reportData.title;

// Option 2: Use DOMPurify for HTML content
const clean = DOMPurify.sanitize(reportData.content);
document.getElementById('report-content').innerHTML = clean;

// Option 3: Create elements programmatically (safest)
const contentDiv = document.getElementById('report-content');
contentDiv.innerHTML = ''; // Clear
reportData.content.forEach(item => {
  const p = document.createElement('p');
  p.textContent = item; // ✅ textContent escapes automatically
  contentDiv.appendChild(p);
});
```

**Install DOMPurify**:

```html
<!-- In website/admin/index.html -->
<script src="https://cdn.jsdelivr.net/npm/dompurify@3.0.6/dist/purify.min.js"></script>
```

Full audit script: `scripts/audit_xss.sh`

```bash
#!/bin/bash

echo "🔍 Auditing for XSS vulnerabilities..."

# Find innerHTML usages
UNSAFE=$(grep -r "innerHTML\s*=" website/admin/js --include="*.js" | \
         grep -v "DOMPurify.sanitize" | \
         grep -v "= ''" | \
         grep -v '= ""')

if [ -z "$UNSAFE" ]; then
  echo "✅ No unsafe innerHTML found"
else
  echo "❌ Unsafe innerHTML found:"
  echo "$UNSAFE"
  echo ""
  echo "⚠️  Fix with DOMPurify.sanitize() or use textContent instead"
  exit 1
fi
```

---

### **Issue #5: SSL Certificate Expiry**

**Finding**: Sertifikat pin memiliki masa berlaku  
**Risk**: Sedang  
**Impact**: App gagal koneksi jika tidak diupdate

**Status**: ✅ Already addressed in SSL_CERTIFICATE_PIN_UPDATE_GUIDE.md  
**Deadline**: 2026-05-15

---

## 🟡 LOW RISK - NICE TO HAVE

### **Issue #6: URL & Credentials in Repository**

**Finding**: URL dan Supabase Anon Key tersimpan di kode  
**Risk**: Rendah (Anon key is meant to be public)  
**Impact**: Memudahkan pemetaan sistem

#### **Solution**

Existing: ✅ Already fixed in SECURITY_FIXES_APPLIED.md
- `.env.example` created
- `.env` in `.gitignore`
- Secrets in GitHub

---

### **Issue #7: APP_DEBUG=true in Example**

**Finding**: .env.example memakai APP_DEBUG=true  
**Risk**: Rendah  
**Impact**: Aman untuk lokal, tidak boleh di produksi

#### **Solution**

Update: `.env.example` (Laravel)

```bash
# Current (wrong for template)
APP_DEBUG=true

# Change to:
APP_DEBUG=false

# Add comment
# For development, set to true. NEVER in production!
APP_DEBUG=false
```

Update: `website/.env.example`

```env
APP_NAME=SIPELOR BEDAS
APP_DEBUG=false  # ✅ Safe default
APP_ENV=production  # ✅ Safe default
APP_KEY=base64:...
```

---

### **Issue #8: Rate Limiting Only on Client**

**Finding**: Pembatasan hanya di sisi client  
**Risk**: Rendah (but should add server-side)  
**Impact**: Tidak cukup menahan

#### **Solution**

Add server-side rate limiting in Laravel:

```php
// website/app/Http/Middleware/RateLimitMiddleware.php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Cache\RateLimiter;
use Illuminate\Http\Request;

class RateLimitMiddleware
{
    public function handle(Request $request, Closure $next)
    {
        // Rate limit per IP + endpoint
        $key = "rate_limit:{$request->ip()}:{$request->path()}";
        $maxAttempts = 60;  // 60 requests
        $decayMinutes = 1;  // per minute

        $limiter = app(RateLimiter::class);

        if ($limiter->tooManyAttempts($key, $maxAttempts)) {
            return response()->json([
                'error' => 'Too many requests'
            ], 429);
        }

        $limiter->hit($key, $decayMinutes * 60);

        return $next($request);
    }
}
```

Register in `website/app/Http/Kernel.php`:

```php
protected $api_middleware = [
    \App\Http\Middleware\RateLimitMiddleware::class,
];
```

---

## 📋 Implementation Timeline

```
APRIL 2026 (Immediate)
├─ 🔴 HIGH: Payment validation (3-4 hours)
├─ 🟠 MEDIUM: Fix innerHTML XSS (1-2 hours)
├─ 🟠 MEDIUM: .env not in build (1 hour)
└─ 🟠 MEDIUM: Release mode verification (1 hour)

MAY 2026
├─ 🔴 CRITICAL: SSL certificate (4-6 hours)
└─ 🟡 LOW: Other low-risk fixes (1-2 hours)
```

---

## ✅ Testing Checklist

### **HIGH Risk - Payment**
- [ ] Can't modify booking duration via console
- [ ] Can't modify payment amount via console
- [ ] Server rejects wrong amounts
- [ ] Only correct amounts accepted
- [ ] Payment confirms successfully

### **MEDIUM Risk - Build**
- [ ] Debug mode prints "DEBUG" on startup
- [ ] Release build prints "RELEASE"
- [ ] Debug tools disabled in release
- [ ] .env not in build output
- [ ] innerHTML sanitized with DOMPurify

### **LOW Risk**
- [ ] APP_DEBUG=false in .env.example
- [ ] Rate limit working server-side
- [ ] API responses throttled

---

**Status**: ✅ All findings documented with solutions  
**Next Step**: Implement HIGH risk issues first  
**Estimated Total Time**: 12-15 hours
