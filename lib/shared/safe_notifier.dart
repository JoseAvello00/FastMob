import 'package:flutter/foundation.dart';

/// Lets a ViewModel finish an async call after its screen was closed without
/// crashing: [notifyListeners] after [dispose] is ignored.
mixin SafeNotifier on ChangeNotifier {
  bool _disposed = false;

  bool get isDisposed => _disposed;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
