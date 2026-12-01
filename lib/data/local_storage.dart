import 'dart:js_interop';

import 'package:flutter/foundation.dart';

/// Two small wrappers over `window.localStorage`, no plugins needed.
@JS('localStorage')
external _Storage get _storage;

@JS('Storage')
extension type _Storage._(JSObject _) implements JSObject {
  external String? getItem(String key);
  external void setItem(String key, String value);
}

String? readStoredValue(String key) {
  if (!kIsWeb) return null;
  try {
    return _storage.getItem(key);
  } catch (_) {
    return null; // Private mode / storage disabled.
  }
}

void writeStoredValue(String key, String value) {
  if (!kIsWeb) return;
  try {
    _storage.setItem(key, value);
  } catch (_) {
    // Losing the saved order is not worth breaking the page.
  }
}
