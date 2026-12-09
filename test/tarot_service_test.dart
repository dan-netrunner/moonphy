import 'dart:convert';
import 'dart:math' as math;

import 'package:fase_lunar/data/tarot_card.dart';
import 'package:fase_lunar/data/tarot_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class _FakeTarotHttpClient extends http.BaseClient {
  _FakeTarotHttpClient({this.failGtx = false});

  final bool failGtx;
  int tarotCalls = 0;
  int gtxCalls = 0;
  int myMemoryCalls = 0;

  static const List<Map<String, Object>> _deck = [
    {
      'name': 'King of Cups',
      'name_short': 'cuki',
      'value': 'king',
      'value_int': 14,
      'suit': 'cups',
      'type': 'minor',
      'meaning_up': 'Fair man, man of business, law, or divinity.',
      'meaning_rev': 'Dishonest, double-dealing man; roguery.',
      'desc':
          'He holds a short sceptre in his left hand and a great cup in his right.',
    },
    {
      'name': 'The Star',
      'name_short': 'ar17',
      'value': '17',
      'value_int': 17,
      'type': 'major',
      'meaning_up': 'Hope, cosmic inspiration, and serene renewal.',
      'meaning_rev': 'Temporary doubt waiting for renewed faith.',
      'desc': 'Eight radiant stars shimmer above tranquil waters.',
    },
  ];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final host = request.url.host;
    if (host == 'tarotapi.dev') {
      final card = _deck[tarotCalls % _deck.length];
      tarotCalls++;
      return http.StreamedResponse(
        Stream<List<int>>.value(
          utf8.encode(jsonEncode({'nhits': 1, 'cards': [card]})),
        ),
        200,
        request: request,
      );
    }

    if (host == 'translate.googleapis.com') {
      gtxCalls++;
      if (failGtx) {
        return http.StreamedResponse(
          Stream<List<int>>.value(utf8.encode('error')),
          503,
          request: request,
        );
      }
      final q = request.url.queryParameters['q'] ?? '';
      final tl = request.url.queryParameters['tl'] ?? 'es';
      final translated = '[$tl] $q';
      final body = jsonEncode([
        [
          [translated, q, null, null, 1],
        ],
      ]);
      return http.StreamedResponse(
        Stream<List<int>>.value(utf8.encode(body)),
        200,
        request: request,
      );
    }

    if (host == 'api.mymemory.translated.net') {
      myMemoryCalls++;
      final q = request.url.queryParameters['q'] ?? '';
      final body = jsonEncode({
        'responseData': {'translatedText': '[fallback] $q'},
      });
      return http.StreamedResponse(
        Stream<List<int>>.value(utf8.encode(body)),
        200,
        request: request,
      );
    }

    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode('not found')),
      404,
      request: request,
    );
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('TarotCard artwork & localized name mapping', () {
    test('maps all 78 Rider-Waite-Smith short names to unique .jpg URLs', () {
      final shortNames = <String>[
        for (var i = 0; i <= 21; i++) 'ar${i.toString().padLeft(2, '0')}',
        for (final suit in const ['cu', 'pe', 'sw', 'wa']) ...[
          '${suit}ac',
          for (var n = 2; n <= 10; n++) '$suit${n.toString().padLeft(2, '0')}',
          '${suit}pa',
          '${suit}kn',
          '${suit}qu',
          '${suit}ki',
        ],
      ];

      expect(shortNames.length, 78);
      final urls = shortNames.map(TarotCard.imageUrlForShortName).toSet();
      expect(urls.length, 78);
      for (final url in urls) {
        expect(url, startsWith('${TarotCard.imageBaseUrl}/'));
        expect(url, endsWith('.jpg'));
      }

      // Reject path-traversal or malformed short codes safely
      expect(TarotCard.imageFileNameForShortName('ar../../evil'), 'm00.jpg');
      expect(TarotCard.imageFileNameForShortName('cu../other'), 'm00.jpg');
      expect(TarotCard.imageFileNameForShortName('ar99'), 'm00.jpg');
      expect(
        TarotCard.imageFileNameForShortName('javascript:alert(1)'),
        'm00.jpg',
      );
    });

    test(
      'returns traditional localized titles for Spanish, Portuguese, and French',
      () {
        expect(TarotCard.traditionalLocalizedName('ar18', 'es'), 'La Luna');
        expect(TarotCard.traditionalLocalizedName('ar18', 'pt'), 'A Lua');
        expect(TarotCard.traditionalLocalizedName('ar18', 'fr'), 'La Lune');
        expect(TarotCard.traditionalLocalizedName('cuki', 'es'), 'Rey de Copas');
        expect(
          TarotCard.traditionalLocalizedName('swac', 'es'),
          'As de Espadas',
        );
        expect(
          TarotCard.traditionalLocalizedName('pequ', 'pt'),
          'Rainha de Ouros',
        );
        expect(
          TarotCard.traditionalLocalizedName('wakn', 'fr'),
          'Cavalier de Bâtons',
        );
      },
    );
  });

  group('TarotService daily localStorage persistence & 00:00 reset', () {
    test(
      'persists the same daily card across repeated draws, reloads, and language switches until 00:00',
      () async {
        var fakeNow = DateTime(2026, 12, 9, 10, 30);
        final client = _FakeTarotHttpClient();

        final service1 = TarotService(
          httpClient: client,
          random: math.Random(1),
          nowProvider: () => fakeNow,
          enableMidnightTimer: false,
        );

        // First draw on Dec 9 in English
        final card1 = await service1.drawRandomCard(languageCode: 'en');
        expect(card1.name, 'King of Cups');
        expect(card1.nameShort, 'cuki');
        expect(card1.imageUrl, '${TarotCard.imageBaseUrl}/c14.jpg');
        expect(client.tarotCalls, 1);
        expect(client.gtxCalls, 0);

        // Repeated draw later the same day returns identical card with 0 extra API calls
        fakeNow = DateTime(2026, 12, 9, 23, 59, 50);
        final card2 = await service1.drawRandomCard(languageCode: 'en');
        expect(card2.nameShort, card1.nameShort);
        expect(card2.isReversed, card1.isReversed);
        expect(client.tarotCalls, 1);

        // Fresh service instance (simulating page reload) loads from localStorage
        // and translates the SAME card into Spanish without calling tarotapi.dev again
        final service2 = TarotService(
          httpClient: client,
          random: math.Random(99),
          nowProvider: () => fakeNow,
          enableMidnightTimer: false,
        );
        final cardEs = await service2.drawRandomCard(languageCode: 'es');
        expect(cardEs.name, 'Rey de Copas');
        expect(cardEs.nameShort, card1.nameShort);
        expect(cardEs.isReversed, card1.isReversed);
        expect(cardEs.meaningUp, startsWith('[es] Fair man'));
        expect(client.tarotCalls, 1);
        expect(client.gtxCalls, 3);

        // After local midnight (00:00 on Dec 10), old card is automatically cleared
        // and a brand new card is drawn for the new day
        fakeNow = DateTime(2026, 12, 10, 0, 0, 1);
        await service2.clearIfExpired();
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString(TarotService.storageKey), isNull);

        final nextDayCard = await service2.drawRandomCard(languageCode: 'en');
        expect(nextDayCard.name, 'The Star');
        expect(nextDayCard.nameShort, 'ar17');
        expect(client.tarotCalls, 2);
      },
    );

    test('falls back to MyMemory when primary translator fails', () async {
      final client = _FakeTarotHttpClient(failGtx: true);
      final service = TarotService(
        httpClient: client,
        random: math.Random(3),
        nowProvider: () => DateTime(2026, 12, 9, 12, 0),
        enableMidnightTimer: false,
      );

      final card = await service.drawRandomCard(languageCode: 'es');
      expect(card.name, 'Rey de Copas');
      expect(card.meaningUp, startsWith('[fallback] Fair man'));
      expect(card.description, startsWith('[fallback] He holds a short sceptre'));
      expect(client.myMemoryCalls, 3);
    });
  });
}
