import 'package:flutter/foundation.dart';

/// Ignores notifications that arrive after the provider was disposed, which
/// can happen when a Firestore stream or network call finishes late.
mixin SafeNotifier on ChangeNotifier {
  bool _disposed = false;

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
