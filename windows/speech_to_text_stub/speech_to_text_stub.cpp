#include "speech_to_text_windows/speech_to_text_windows.h"

// Stub implementation for speech_to_text_windows.
// Speech recognition is not available on the Windows development build
// because the plugin requires NuGet (Microsoft speech packages) which
// may not be configured. The Dart-side _isSpeechSupported guard in
// home_header.dart ensures this feature is gracefully disabled at runtime.
void SpeechToTextWindowsRegisterWithRegistrar(
    flutter::PluginRegistrarWindows* registrar) {
  // No-op: speech recognition not available on this Windows build.
  (void)registrar;
}
