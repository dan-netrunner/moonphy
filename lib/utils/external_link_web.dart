import 'dart:js_interop';

@JS('window.open')
external void _windowOpen(String url, String target, String features);

/// Opens an external URL safely in a new browser tab on Flutter Web.
void openExternalUrl(String url) {
  _windowOpen(url, '_blank', 'noopener,noreferrer');
}
