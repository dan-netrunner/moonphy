import 'dart:convert';
import 'dart:math' as math;

import 'package:http/http.dart' as http;

import 'tarot_card.dart';

/// Fetches random Tarot readings from `https://tarotapi.dev/api/v1/cards/random`
/// and translates the card's meanings & description into the user's locale.
class TarotService {
  TarotService({
    http.Client? httpClient,
    math.Random? random,
    this.timeout = const Duration(seconds: 10),
  }) : _httpClient = httpClient ?? http.Client(),
       _ownsClient = httpClient == null,
       _random = random ?? math.Random();

  static const String randomEndpoint =
      'https://tarotapi.dev/api/v1/cards/random?n=1';

  final http.Client _httpClient;
  final bool _ownsClient;
  final math.Random _random;
  final Duration timeout;

  /// Cache of localized `(name, meaningUp, meaningRev, description)` keyed by
  /// `nameShort:languageCode` so repeated draws of the same card translate once.
  final Map<String, _LocalizedTarotText> _translationCache =
      <String, _LocalizedTarotText>{};

  Future<TarotCard> drawRandomCard({required String languageCode}) async {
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
    final nameEn = (raw['name'] as String?)?.trim() ?? 'The Fool';
    final nameShort = (raw['name_short'] as String?)?.trim() ?? 'ar00';
    final type = (raw['type'] as String?)?.trim() ?? 'major';
    final value = (raw['value'] as String?)?.trim() ?? '';
    final suit = (raw['suit'] as String?)?.trim();
    final meaningUpEn = (raw['meaning_up'] as String?)?.trim() ?? '';
    final meaningRevEn = (raw['meaning_rev'] as String?)?.trim() ?? '';
    final descEn = (raw['desc'] as String?)?.trim() ?? '';

    final isReversed = _random.nextDouble() < 0.25;
    final lang = languageCode.toLowerCase();
    final imageUrl = TarotCard.imageUrlForShortName(nameShort);

    if (lang == 'en') {
      return TarotCard(
        name: nameEn,
        nameShort: nameShort,
        type: type,
        value: value,
        suit: suit,
        meaningUp: meaningUpEn,
        meaningRev: meaningRevEn,
        description: descEn,
        imageUrl: imageUrl,
        isReversed: isReversed,
        languageCode: lang,
      );
    }

    final cacheKey = '$nameShort:$lang';
    final cached = _translationCache[cacheKey];
    if (cached != null) {
      return TarotCard(
        name: cached.name,
        nameShort: nameShort,
        type: type,
        value: value,
        suit: suit,
        meaningUp: cached.meaningUp,
        meaningRev: cached.meaningRev,
        description: cached.description,
        imageUrl: imageUrl,
        isReversed: isReversed,
        languageCode: lang,
      );
    }

    final traditionalName = TarotCard.traditionalLocalizedName(nameShort, lang);
    final results = await Future.wait<String>([
      if (traditionalName != null)
        Future<String>.value(traditionalName)
      else
        _translateText(nameEn, lang),
      _translateText(meaningUpEn, lang),
      _translateText(meaningRevEn, lang),
      _translateText(descEn, lang),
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
      nameShort: nameShort,
      type: type,
      value: value,
      suit: suit,
      meaningUp: localized.meaningUp,
      meaningRev: localized.meaningRev,
      description: localized.description,
      imageUrl: imageUrl,
      isReversed: isReversed,
      languageCode: lang,
    );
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
    if (_ownsClient) {
      _httpClient.close();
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
