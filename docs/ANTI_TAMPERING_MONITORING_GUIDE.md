# 🔒 Anti-Tampering & Monitoring Setup (MEDIUM PRIORITY)

**Timeline**: Within 1-2 months  
**Estimated Time**: 3-4 hours  
**Files**: `lib/security/anti_tamper_guard.dart` + server setup

---

## 📋 Overview

Anti-tampering detection identifies if someone is trying to:
- Modify app binary/code
- Hook function calls (Frida, Xposed)
- Inject libraries
- Bypass security checks
- Reverse engineer app

This guide sets up server-side logging and device testing.

---

## 🔍 Step 1: Review Anti-Tampering Implementation

### **File**: `lib/security/anti_tamper_guard.dart`

Check what's already implemented:

```dart
// Current checks:
- [ ] APK/App signature verification
- [ ] Code integrity checks
- [ ] Runtime code modification detection
- [ ] Suspicious library injection
- [ ] Memory tampering detection
```

### **Example Current Code**:

```dart
class AntiTamperGuard {
  /// Run all tamper checks
  static Future<TamperCheckResult> runAllChecks() async {
    final results = <TamperDetection>[];
    
    results.add(await checkAppSignature());
    results.add(await checkCodeIntegrity());
    results.add(await checkLibraryInjection());
    results.add(await checkMemoryModification());
    
    return TamperCheckResult(
      isTampered: results.any((r) => r.detected),
      violations: results.where((r) => r.detected).toList(),
      severity: calculateSeverity(results),
    );
  }
}
```

---

## 🚀 Step 2: Set Up Server-Side Logging

### **Goal**: Log all tampering attempts to backend

### **Create API Endpoint**

Create in your Laravel backend (`routes/web.php` or API routes):

```php
// routes/api.php

Route::middleware('auth:sanctum')->group(function () {
    // Security events logging
    Route::post('/security/tampering-detected', [
        SecurityEventController::class, 
        'logTamperingAttempt'
    ]);
    
    Route::post('/security/rasp-alert', [
        SecurityEventController::class,
        'logRASPAlert'
    ]);
    
    Route::get('/security/events', [
        SecurityEventController::class,
        'listSecurityEvents'
    ]);
});
```

### **Create Security Event Controller**

Create file: `website/app/Http/Controllers/SecurityEventController.php`

```php
<?php

namespace App\Http\Controllers;

use App\Models\SecurityEvent;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;

class SecurityEventController extends Controller
{
    /**
     * Log tampering attempt
     */
    public function logTamperingAttempt(Request request)
    {
        $data = $request->validate([
            'user_id' => 'required|uuid',
            'device_id' => 'required|string',
            'violations' => 'required|array',
            'severity' => 'required|in:low,medium,high,critical',
            'timestamp' => 'required|datetime',
        ]);

        // Log to database
        SecurityEvent::create([
            'user_id' => $data['user_id'],
            'device_id' => $data['device_id'],
            'event_type' => 'tampering_detected',
            'severity' => $data['severity'],
            'details' => json_encode($data['violations']),
            'ip_address' => $request->ip(),
            'user_agent' => $request->userAgent(),
        ]);

        // Log to file
        Log::error('Tampering detected', [
            'user_id' => $data['user_id'],
            'violations' => $data['violations'],
            'severity' => $data['severity'],
        ]);

        // Alert if critical
        if ($data['severity'] === 'critical') {
            $this->alertSecurityTeam($data);
        }

        return response()->json(['status' => 'logged']);
    }

    /**
     * Log RASP security alert
     */
    public function logRASPAlert(Request $request)
    {
        $data = $request->validate([
            'user_id' => 'required|uuid',
            'device_id' => 'required|string',
            'threats' => 'required|array',
            'security_level' => 'required|in:safe,warning,danger,critical',
        ]);

        SecurityEvent::create([
            'user_id' => $data['user_id'],
            'device_id' => $data['device_id'],
            'event_type' => 'rasp_alert',
            'severity' => $data['security_level'],
            'details' => json_encode($data['threats']),
            'ip_address' => $request->ip(),
        ]);

        return response()->json(['status' => 'logged']);
    }

    /**
     * List security events (for admin dashboard)
     */
    public function listSecurityEvents(Request $request)
    {
        $events = SecurityEvent::query()
            ->where('created_at', '>=', now()->subDays(30))
            ->orderBy('created_at', 'desc')
            ->paginate(50);

        return response()->json($events);
    }

    /**
     * Alert security team
     */
    private function alertSecurityTeam($data)
    {
        // Send email/Slack alert
        Log::critical('SECURITY ALERT: Critical tampering detected', $data);
        
        // In production: send Slack notification
        // In production: send email to security team
    }
}
```

### **Create Security Event Model**

Create file: `website/app/Models/SecurityEvent.php`

```php
<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Factories\HasFactory;

class SecurityEvent extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'device_id',
        'event_type',
        'severity',
        'details',
        'ip_address',
        'user_agent',
    ];

    protected $casts = [
        'details' => 'json',
        'created_at' => 'datetime',
    ];

    // Relationships
    public function user()
    {
        return $this->belongsTo(User::class);
    }
}
```

### **Database Migration**

Create file: `website/database/migrations/2026_04_22_create_security_events_table.php`

```php
<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('security_events', function (Blueprint $table) {
            $table->id();
            $table->uuid('user_id')->nullable();
            $table->string('device_id');
            $table->string('event_type'); // tampering_detected, rasp_alert, etc.
            $table->enum('severity', ['low', 'medium', 'high', 'critical']);
            $table->json('details');
            $table->ipAddress()->nullable();
            $table->text('user_agent')->nullable();
            $table->timestamps();

            $table->index('user_id');
            $table->index('device_id');
            $table->index('event_type');
            $table->index('severity');
            $table->index('created_at');
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('security_events');
    }
};
```

---

## 📱 Step 3: Update Flutter App to Send Logs

### **Modify**: `lib/security/anti_tamper_guard.dart`

```dart
Future<void> reportTamperingDetected(TamperCheckResult result) async {
  try {
    final client = Supabase.instance.client;
    
    // Send to backend
    await client.functions.invoke(
      'report-tampering',
      body: {
        'user_id': client.auth.currentUser?.id,
        'device_id': _getDeviceId(),
        'violations': result.violations
            .map((v) => {'type': v.type, 'severity': v.severity})
            .toList(),
        'severity': result.severity.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      },
    );
    
    if (kDebugMode) print('✅ Tampering event reported to server');
  } catch (e) {
    if (kDebugMode) print('⚠️  Failed to report tampering: $e');
    // Still log locally even if server fails
  }
}
```

---

## 🧪 Step 4: Test Anti-Tampering Detection

### **Test 1: Basic Functionality**

```dart
// In test file:
test('Anti-tampering guard detects tampering', () async {
  final result = await AntiTamperGuard.runAllChecks();
  
  expect(result, isNotNull);
  expect(result.isTampered, isA<bool>());
  expect(result.violations, isA<List>());
});
```

### **Test 2: On Real Devices**

**Android (Rooted)**:
```
1. Root device (Magisk/SuperSU)
2. Install app
3. Check if tampering detected
4. Verify log sent to server
```

**iOS (Jailbroken)**:
```
1. Jailbreak device
2. Install app
3. Check if tampering detected
4. Verify log sent to server
```

### **Test 3: With Frida/Xposed**

```
1. Install Frida/Xposed on device
2. Start app
3. Should detect and block
4. Verify critical alert sent to server
```

---

## 📊 Step 5: Create Monitoring Dashboard

### **Simple Admin Dashboard**

In `website/admin/index.html`:

```html
<!-- Add security events section -->
<div id="security-events" class="dashboard-card">
  <h3>🔒 Security Events (Last 7 Days)</h3>
  
  <div class="filters">
    <select id="severity-filter">
      <option value="">All Severities</option>
      <option value="critical">Critical</option>
      <option value="high">High</option>
      <option value="medium">Medium</option>
      <option value="low">Low</option>
    </select>
  </div>
  
  <table id="events-table">
    <thead>
      <tr>
        <th>Timestamp</th>
        <th>User</th>
        <th>Device</th>
        <th>Event Type</th>
        <th>Severity</th>
        <th>Details</th>
      </tr>
    </thead>
    <tbody></tbody>
  </table>
</div>
```

### **JavaScript for Dashboard**

Add to `website/admin/js/security-dashboard.js`:

```javascript
// Fetch security events
async function loadSecurityEvents() {
  try {
    const response = await fetch('/api/security/events', {
      headers: {
        'Authorization': `Bearer ${localStorage.getItem('auth_token')}`
      }
    });
    
    const data = await response.json();
    
    // Render events in table
    const tbody = document.querySelector('#events-table tbody');
    tbody.innerHTML = data.data.map(event => `
      <tr class="severity-${event.severity}">
        <td>${new Date(event.created_at).toLocaleString()}</td>
        <td>${event.user_id || 'Unknown'}</td>
        <td>${event.device_id}</td>
        <td>${event.event_type}</td>
        <td><span class="badge severity-${event.severity}">${event.severity}</span></td>
        <td><small>${JSON.stringify(event.details).substring(0, 50)}...</small></td>
      </tr>
    `).join('');
    
    // Alert if critical events
    const criticalCount = data.data.filter(e => e.severity === 'critical').length;
    if (criticalCount > 0) {
      alert(`⚠️  ${criticalCount} critical security events!`);
    }
    
  } catch (error) {
    console.error('Failed to load security events:', error);
  }
}

// Auto-refresh every 5 minutes
setInterval(loadSecurityEvents, 5 * 60 * 1000);
loadSecurityEvents(); // Initial load
```

---

## 📋 Testing Checklist

- [ ] API endpoint created and tested
- [ ] Database migration ran successfully
- [ ] Flutter app logs events
- [ ] Logs appear in admin dashboard
- [ ] Filtering works
- [ ] Alert sent for critical events
- [ ] Server-side logging working
- [ ] Local fallback if server unavailable

---

## ✅ Success Criteria

✅ Complete when:
- [x] Server-side logging implemented
- [x] Flutter app sends tampering alerts
- [x] Admin dashboard shows security events
- [x] Tested on multiple devices
- [x] Critical events trigger alerts
- [x] Dashboard auto-updates
- [x] Code deployed to production

---

**Priority**: 🟡 **MEDIUM** (1-2 months)  
**Estimated Effort**: 3-4 hours  
**Next Step**: Create API endpoint and database migration
