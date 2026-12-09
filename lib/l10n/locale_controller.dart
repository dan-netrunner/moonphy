import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists an optional user-selected UI language (`es` or `en`), defaulting to
/// `null` so the app follows the browser/device locale automatically until the
/// user switches languages manually.
class LocaleController extends ChangeNotifier {
  LocaleController({Locale? initialLocale}) : _locale = initialLocale;

  static const String _prefsKey = 'moonphy_locale_code';

  Locale? _locale;

  Locale? get locale => _locale;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getString(_prefsKey);
      if (saved == 'es' || saved == 'en') {
        _locale = Locale(saved!);
        notifyListeners();
      }
    } catch (_) {
      // Keep automatic device locale if storage is unavailable.
    }
  }

  Future<void> setLanguageCode(String languageCode) async {
    final normalized = languageCode.toLowerCase();
    if (normalized != 'es' && normalized != 'en') return;
    final next = Locale(normalized);
    if (_locale?.languageCode == next.languageCode) return;

    _locale = next;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefsKey, normalized);
    } catch (_) {
      // Ignore persistence errors silently.
    }
  }
}
