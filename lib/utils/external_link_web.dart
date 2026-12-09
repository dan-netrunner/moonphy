import 'dart:js_interop';

@JS('window.open')
external void _windowOpen(String url, String target, String features);

/// Opens an external URL safely in a new browser tab on Flutter Web.
/// Only allows `https://` URLs and same-origin relative paths (`/`).
void openExternalUrl(String url) {
  final trimmed = url.trim();
  if (!trimmed.startsWith('https://') && !trimmed.startsWith('/')) {
    return;
  }
  _windowOpen(trimmed, '_blank', 'noopener,noreferrer');
}
