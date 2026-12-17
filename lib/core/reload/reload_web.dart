import 'dart:js_interop';

@JS('window.location.reload')
external void _reload();

/// Reloads the page so the browser fetches the newest web build.
bool reloadApp() {
  _reload();
  return true;
}
