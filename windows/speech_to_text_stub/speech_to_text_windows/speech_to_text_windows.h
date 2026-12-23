#pragma once

// Stub header for speech_to_text_windows.
// The actual Windows speech recognition plugin has build issues (requires NuGet).
// This stub allows the Windows app to compile while disabling speech features on Windows.

#include <flutter/plugin_registrar_windows.h>

// Stub declaration - implemented as no-op in speech_to_text_stub.cpp
void SpeechToTextWindowsRegisterWithRegistrar(
    flutter::PluginRegistrarWindows *registrar);
