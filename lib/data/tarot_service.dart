import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'tarot_card.dart';

/// Fetches the user's daily Tarot reading from `https://tarotapi.dev/api/v1/cards/random`,
/// persists it in `localStorage` (`SharedPreferences`) for the current local
/// calendar day (`YYYY-MM-DD`), automatically clears it at `00:00` local time,
/// and translates the card's meanings & description into the active UI locale.
class TarotService {
  TarotService({
    http.Client? httpClient,
    math.Random? random,
    DateTime Function()? nowProvider,
    this.timeout = const Duration(seconds: 10),
    this.enableMidnightTimer = true,
  }) : _httpClient = httpClient ?? http.Client(),
       _ownsClient = httpClient == null,
       _random = random ?? math.Random(),
       _nowProvider = nowProvider ?? DateTime.now {
    if (enableMidnightTimer) {
      _scheduleMidnightCleanup();
    }
  }

  static const String randomEndpoint =
      'https://tarotapi.dev/api/v1/cards/random?n=1';
  static const String storageKey = 'moonphy_daily_tarot_reading_v1';

  final http.Client _httpClient;
  final bool _ownsClient;
  final math.Random _random;
  final DateTime Function() _nowProvider;
  final Duration timeout;
  final bool enableMidnightTimer;

  Timer? _midnightTimer;
  _StoredDailyTarot? _memoryReading;

  /// Cache of localized `(name, meaningUp, meaningRev, description)` keyed by
  /// `nameShort:languageCode` so repeated views or language switches stay fast.
  final Map<String, _LocalizedTarotText> _translationCache =
      <String, _LocalizedTarotText>{};

  static String dateKeyFor(DateTime localTime) {
    final y = localTime.year.toString().padLeft(4, '0');
    final m = localTime.month.toString().padLeft(2, '0');
    final d = localTime.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  /// Removes any expired card from memory and `localStorage` if its stored date
  /// no longer matches today's local date (`YYYY-MM-DD`).
  Future<void> clearIfExpired() async {
    final todayKey = dateKeyFor(_nowProvider());
    if (_memoryReading != null && _memoryReading!.dateKey != todayKey) {
      _memoryReading = null;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawJson = prefs.getString(storageKey);
      if (rawJson == null) return;
      final parsed = _StoredDailyTarot.tryParse(rawJson);
      if (parsed == null || parsed.dateKey != todayKey) {
        await prefs.remove(storageKey);
      }
    } catch (_) {
      // Ignore storage errors silently.
    }
  }

  /// Returns today's persisted Tarot card for the current local day, drawing a
  /// new one from `tarotapi.dev` only once per day (after local `00:00`).
  Future<TarotCard> drawRandomCard({required String languageCode}) async {
    final todayKey = dateKeyFor(_nowProvider());
    final stored = await _loadOrDrawDailyRaw(todayKey);
    return _localizeCard(stored, languageCode: languageCode);
  }

  Future<_StoredDailyTarot> _loadOrDrawDailyRaw(String todayKey) async {
    // 1. In-memory check for today
    final mem = _memoryReading;
    if (mem != null && mem.dateKey == todayKey) {
      return mem;
    }
    if (mem != null && mem.dateKey != todayKey) {
      _memoryReading = null;
    }

    // 2. Persistent localStorage (`SharedPreferences`) check for today
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawJson = prefs.getString(storageKey);
      if (rawJson != null) {
        final parsed = _StoredDailyTarot.tryParse(rawJson);
        if (parsed != null && parsed.dateKey == todayKey) {
          _memoryReading = parsed;
          return parsed;
        }
        // Automatically clear previous day's card once local 00:00 has passed
        await prefs.remove(storageKey);
      }
    } catch (_) {
      // Fall through to live draw if storage is unavailable.
    }

    // 3. Draw fresh daily card from tarotapi.dev
    final fresh = await _fetchRandomCardFromApi(todayKey);
    _memoryReading = fresh;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(storageKey, jsonEncode(fresh.toJson()));
    } catch (_) {
      // Ignore storage persistence errors silently.
    }

    return fresh;
  }

  Future<_StoredDailyTarot> _fetchRandomCardFromApi(String todayKey) async {
    final uri = Uri.parse(randomEndpoint);
    final response = await _httpClient.get(uri).timeout(timeout);
    if (response.statusCode != 200) {
      throw http.ClientException(
        'Tarot API returned HTTP ${response.statusCode}',
        uri,
      );
    }

    final decoded = jsonDecode(response.body) as Map<String, dynamic>;
    final cards = decoded['cards'] as List<dynamic>?;
    if (cards == null || cards.isEmpty || cards.first is! Map<String, dynamic>) {
      throw const FormatException('Missing cards array in Tarot API response');
    }

    final raw = cards.first as Map<String, dynamic>;
    return _StoredDailyTarot(
      dateKey: todayKey,
      nameEn: (raw['name'] as String?)?.trim() ?? 'The Fool',
      nameShort: (raw['name_short'] as String?)?.trim() ?? 'ar00',
      type: (raw['type'] as String?)?.trim() ?? 'major',
      value: (raw['value'] as String?)?.trim() ?? '',
      suit: (raw['suit'] as String?)?.trim(),
      meaningUpEn: (raw['meaning_up'] as String?)?.trim() ?? '',
      meaningRevEn: (raw['meaning_rev'] as String?)?.trim() ?? '',
      descEn: (raw['desc'] as String?)?.trim() ?? '',
      isReversed: _random.nextDouble() < 0.25,
    );
  }

  Future<TarotCard> _localizeCard(
    _StoredDailyTarot raw, {
    required String languageCode,
  }) async {
    final lang = languageCode.toLowerCase();
    final imageUrl = TarotCard.imageUrlForShortName(raw.nameShort);

    if (lang == 'en') {
      return TarotCard(
        name: raw.nameEn,
        nameShort: raw.nameShort,
        type: raw.type,
        value: raw.value,
        suit: raw.suit,
        meaningUp: raw.meaningUpEn,
        meaningRev: raw.meaningRevEn,
        description: raw.descEn,
        imageUrl: imageUrl,
        isReversed: raw.isReversed,
        languageCode: lang,
      );
    }

    final cacheKey = '${raw.nameShort}:$lang';
    final cached = _translationCache[cacheKey];
    if (cached != null) {
      return TarotCard(
        name: cached.name,
        nameShort: raw.nameShort,
        type: raw.type,
        value: raw.value,
        suit: raw.suit,
        meaningUp: cached.meaningUp,
        meaningRev: cached.meaningRev,
        description: cached.description,
        imageUrl: imageUrl,
        isReversed: raw.isReversed,
        languageCode: lang,
      );
    }

    final traditionalName = TarotCard.traditionalLocalizedName(
      raw.nameShort,
      lang,
    );
    final results = await Future.wait<String>([
      if (traditionalName != null)
        Future<String>.value(traditionalName)
      else
        _translateText(raw.nameEn, lang),
      _translateText(raw.meaningUpEn, lang),
      _translateText(raw.meaningRevEn, lang),
      _translateText(raw.descEn, lang),
    ]);

    final localized = _LocalizedTarotText(
      name: results[0],
      meaningUp: results[1],
      meaningRev: results[2],
      description: results[3],
    );
    _translationCache[cacheKey] = localized;

    return TarotCard(
      name: localized.name,
      nameShort: raw.nameShort,
      type: raw.type,
      value: raw.value,
      suit: raw.suit,
      meaningUp: localized.meaningUp,
      meaningRev: localized.meaningRev,
      description: localized.description,
      imageUrl: imageUrl,
      isReversed: raw.isReversed,
      languageCode: lang,
    );
  }

  void _scheduleMidnightCleanup() {
    _midnightTimer?.cancel();
    final now = _nowProvider();
    final nextMidnight = DateTime(now.year, now.month, now.day + 1, 0, 0, 1);
    final delay = nextMidnight.difference(now);
    if (delay.isNegative) return;
    _midnightTimer = Timer(delay, () async {
      await clearIfExpired();
      if (enableMidnightTimer) {
        _scheduleMidnightCleanup();
      }
    });
  }

  Future<String> _translateText(String source, String targetLang) async {
    final trimmed = source.trim();
    if (trimmed.isEmpty) return trimmed;

    // Primary: Google Translate GTX public CORS-enabled endpoint
    try {
      final uri = Uri.https(
        'translate.googleapis.com',
        '/translate_a/single',
        <String, String>{
          'client': 'gtx',
          'sl': 'en',
          'tl': targetLang,
          'dt': 't',
          'q': trimmed,
        },
      );
      final res = await _httpClient.get(uri).timeout(timeout);
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (decoded is List && decoded.isNotEmpty && decoded[0] is List) {
          final buffer = StringBuffer();
          for (final segment in decoded[0] as List) {
            if (segment is List && segment.isNotEmpty && segment[0] is String) {
              buffer.write(segment[0] as String);
            }
          }
          final translated = buffer.toString().trim();
          if (translated.isNotEmpty) return translated;
        }
      }
    } catch (_) {
      // Fall through to secondary translator
    }

    // Secondary: MyMemory CORS-enabled translation API
    try {
      final uri = Uri.https(
        'api.mymemory.translated.net',
        '/get',
        <String, String>{
          'q': trimmed,
          'langpair': 'en|$targetLang',
        },
      );
      final res = await _httpClient.get(uri).timeout(timeout);
      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body) as Map<String, dynamic>;
        final data = decoded['responseData'] as Map<String, dynamic>?;
        final translated = (data?['translatedText'] as String?)?.trim();
        if (translated != null && translated.isNotEmpty) {
          return translated;
        }
      }
    } catch (_) {
      // Fall back to original English text gracefully
    }

    return trimmed;
  }

  void dispose() {
    _midnightTimer?.cancel();
    if (_ownsClient) {
      _httpClient.close();
    }
  }
}

class _StoredDailyTarot {
  const _StoredDailyTarot({
    required this.dateKey,
    required this.nameEn,
    required this.nameShort,
    required this.type,
    required this.value,
    required this.meaningUpEn,
    required this.meaningRevEn,
    required this.descEn,
    required this.isReversed,
    this.suit,
  });

  final String dateKey;
  final String nameEn;
  final String nameShort;
  final String type;
  final String value;
  final String? suit;
  final String meaningUpEn;
  final String meaningRevEn;
  final String descEn;
  final bool isReversed;

  Map<String, Object?> toJson() => <String, Object?>{
    'dateKey': dateKey,
    'nameEn': nameEn,
    'nameShort': nameShort,
    'type': type,
    'value': value,
    'suit': suit,
    'meaningUpEn': meaningUpEn,
    'meaningRevEn': meaningRevEn,
    'descEn': descEn,
    'isReversed': isReversed,
  };

  static _StoredDailyTarot? tryParse(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return null;
      final dateKey = decoded['dateKey'] as String?;
      final nameEn = decoded['nameEn'] as String?;
      final nameShort = decoded['nameShort'] as String?;
      if (dateKey == null || nameEn == null || nameShort == null) return null;
      return _StoredDailyTarot(
        dateKey: dateKey,
        nameEn: nameEn,
        nameShort: nameShort,
        type: (decoded['type'] as String?) ?? 'major',
        value: (decoded['value'] as String?) ?? '',
        suit: decoded['suit'] as String?,
        meaningUpEn: (decoded['meaningUpEn'] as String?) ?? '',
        meaningRevEn: (decoded['meaningRevEn'] as String?) ?? '',
        descEn: (decoded['descEn'] as String?) ?? '',
        isReversed: (decoded['isReversed'] as bool?) ?? false,
      );
    } catch (_) {
      return null;
    }
  }
}

class _LocalizedTarotText {
  const _LocalizedTarotText({
    required this.name,
    required this.meaningUp,
    required this.meaningRev,
    required this.description,
  });

  final String name;
  final String meaningUp;
  final String meaningRev;
  final String description;
}
