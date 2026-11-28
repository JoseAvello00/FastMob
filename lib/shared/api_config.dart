import 'package:flutter/foundation.dart';

/// Where the real API lives during development.
abstract final class ApiConfig {
  /// The Android emulator reaches the host machine at 10.0.2.2.
  static String defaultBaseUrl() {
    final android = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    return android ? 'http://10.0.2.2:8080' : 'http://localhost:8080';
  }

  static const Duration timeout = Duration(seconds: 10);
}
