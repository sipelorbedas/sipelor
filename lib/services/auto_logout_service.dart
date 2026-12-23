import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/build_config.dart';

class AutoLogoutService {
  static final AutoLogoutService _instance = AutoLogoutService._internal();
  factory AutoLogoutService({void Function()? onTimeout, int? timeoutMinutes}) {
    _instance._configure(onTimeout: onTimeout, timeoutMinutes: timeoutMinutes);
    return _instance;
  }
  AutoLogoutService._internal()
    : _timeoutMinutes = BuildConfig.autoLogoutMinutes;

  void _configure({void Function()? onTimeout, int? timeoutMinutes}) {
    if (onTimeout != null) {
      _onTimeout = onTimeout;
    }
    if (timeoutMinutes != null) {
      _timeoutMinutes = timeoutMinutes;
    }
  }

  Timer? _inactivityTimer;
  DateTime? _timerExpiration;
  bool _isPaused = false;
  void Function()? _onTimeout;
  int _timeoutMinutes;

  // FIX: Gunakan BuildConfig.autoLogoutMinutes agar konsisten dengan config terpusat
  Duration get _inactivityDuration => Duration(minutes: _timeoutMinutes);
  BuildContext? _context;
  bool _isEnabled = true;

  void initialize(BuildContext context) {
    _context = context;
    _resetTimer();
  }

  void setEnabled(bool enabled) {
    _isEnabled = enabled;
    if (enabled) {
      _isPaused = false;
      _resetTimer();
    } else {
      _pause();
      _cancelTimer();
    }
  }

  void _pause() {
    _isPaused = true;
    _cancelTimer();
  }

  void _resetTimer() {
    if (!_isEnabled || _isPaused) return;

    _cancelTimer();
    _timerExpiration = DateTime.now().add(_inactivityDuration);
    _inactivityTimer = Timer(_inactivityDuration, () {
      _performLogout();
    });
  }

  void _cancelTimer() {
    _inactivityTimer?.cancel();
    _inactivityTimer = null;
    _timerExpiration = null;
  }

  void onUserActivity() {
    if (!_isEnabled || _isPaused) return;
    _resetTimer();
  }

  void resetTimer() {
    _resetTimer();
  }

  void pause() {
    if (!_isEnabled) return;
    _isPaused = true;
    _cancelTimer();
  }

  void resume() {
    if (!_isEnabled) return;
    if (!_isPaused) return;
    _isPaused = false;
    _resetTimer();
  }

  Duration getTimeoutDuration() {
    return _inactivityDuration;
  }

  bool isActive() {
    return _inactivityTimer != null && !_isPaused;
  }

  Duration? getRemainingTime() {
    if (_inactivityTimer == null || _timerExpiration == null || _isPaused) {
      return null;
    }
    final remaining = _timerExpiration!.difference(DateTime.now());
    return remaining.isNegative ? Duration.zero : remaining;
  }

  Future<void> _performLogout() async {
    if (_onTimeout != null) {
      _onTimeout?.call();
      return;
    }

    if (_context == null || !_context!.mounted) return;

    try {
      // Sign out from Supabase
      await Supabase.instance.client.auth.signOut();

      // Navigate to splash/login screen
      if (_context != null && _context!.mounted) {
        Navigator.of(_context!).pushNamedAndRemoveUntil('/', (route) => false);

        // Show logout message
        ScaffoldMessenger.of(_context!).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Icon(Icons.info_outline, color: Colors.white),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Anda telah logout otomatis karena tidak aktif selama ${BuildConfig.autoLogoutMinutes} menit',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            backgroundColor: Colors.orange,
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      debugPrint('Error during auto logout: $e');
    }
  }

  void dispose() {
    _cancelTimer();
    _context = null;
  }
}
