cmake_minimum_required(VERSION 3.14)

# Stub library untuk speech_to_text_windows.
# Digunakan sebagai pengganti plugin asli yang membutuhkan NuGet.
project(speech_to_text_windows_stub LANGUAGES CXX)

add_library(speech_to_text_windows_plugin STATIC
  speech_to_text_stub.cpp
)

target_include_directories(speech_to_text_windows_plugin PUBLIC
  "${CMAKE_CURRENT_SOURCE_DIR}"
)

target_compile_features(speech_to_text_windows_plugin PUBLIC cxx_std_17)

# Link dengan Flutter library untuk mendapatkan PluginRegistrarWindows
target_link_libraries(speech_to_text_windows_plugin PUBLIC
  flutter
  flutter_wrapper_plugin
)
