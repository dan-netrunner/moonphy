import 'dart:js_interop';

import 'package:flutter_web_plugins/url_strategy.dart';

@JS('window.history.replaceState')
external void _replaceState(JSAny? data, String unused, String url);

@JS('window.location.pathname')
external String get _currentPathname;

@JS('window.location.href')
external String get _currentHref;

@JS('window.gtag')
external JSFunction? get _gtag;

void configureUrlStrategy() {
  usePathUrlStrategy();
}

void syncBrowserPath(String path) {
  try {
    if (_currentPathname != path) {
      _replaceState(null, '', path);
      final gtagFn = _gtag;
      if (gtagFn != null) {
        final params = <String, Object>{
          'page_path': path,
          'page_location': _currentHref,
          'content_group': 'moonphy',
        }.jsify();
        gtagFn.callAsFunction(null, 'event'.toJS, 'page_view'.toJS, params);
      }
    }
  } catch (_) {
    // Ignore history/analytics errors in restricted contexts.
  }
}
