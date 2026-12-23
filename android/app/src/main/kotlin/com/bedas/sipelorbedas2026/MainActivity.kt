package com.bedas.sipelorbedas2026

import android.os.Build
import android.os.Bundle
import android.view.WindowManager
import androidx.core.view.WindowCompat
import io.flutter.embedding.android.FlutterFragmentActivity

/**
 * 🏛️ BANKING-GRADE SECURITY MAIN ACTIVITY
 * =======================================
 * 
 * Key Features:
 * 1. Extends FlutterFragmentActivity for reliable Biometric Authentication (local_auth).
 * 2. Enforces WindowManager.LayoutParams.FLAG_SECURE (anti-screenshot & anti-screen recording).
 * 3. Prevents background recents screenshot snooping.
 * 4. Enables EdgeToEdge layout for Android 15+ (API 35) via WindowCompat.
 */
class MainActivity : FlutterFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        
        // 🔒 Banking Security Standard:
        // Block screen captures, screen recording, and app switcher preview snapshots
        window.setFlags(
            WindowManager.LayoutParams.FLAG_SECURE,
            WindowManager.LayoutParams.FLAG_SECURE
        )
    }

    override fun onPostResume() {
        super.onPostResume()
        
        // EdgeToEdge layout for Android 14+ / 15+ (API 34+)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            WindowCompat.setDecorFitsSystemWindows(window, false)
        }
    }
}
