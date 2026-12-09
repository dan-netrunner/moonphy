import 'dart:convert';
import 'dart:math' as math;

import 'package:fase_lunar/data/tarot_card.dart';
import 'package:fase_lunar/data/tarot_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

class _FakeTarotHttpClient extends http.BaseClient {
  _FakeTarotHttpClient({this.failGtx = false});

  final bool failGtx;
  int tarotCalls = 0;
  int gtxCalls = 0;
  int myMemoryCalls = 0;

  static const String _kingOfCupsJson = '''
{
  "nhits": 1,
  "cards": [
    {
      "name": "King of Cups",
      "name_short": "cuki",
      "value": "king",
      "value_int": 14,
      "suit": "cups",
      "type": "minor",
      "meaning_up": "Fair man, man of business, law, or divinity.",
      "meaning_rev": "Dishonest, double-dealing man; roguery.",
      "desc": "He holds a short sceptre in his left hand and a great cup in his right."
    }
  ]
}
''';

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final host = request.url.host;
    if (host == 'tarotapi.dev') {
      tarotCalls++;
      return http.StreamedResponse(
        Stream<List<int>>.value(utf8.encode(_kingOfCupsJson)),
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
      expect(TarotCard.imageFileNameForShortName('javascript:alert(1)'), 'm00.jpg');
    });

    test('returns traditional localized titles for Spanish, Portuguese, and French', () {
      expect(TarotCard.traditionalLocalizedName('ar18', 'es'), 'La Luna');
      expect(TarotCard.traditionalLocalizedName('ar18', 'pt'), 'A Lua');
      expect(TarotCard.traditionalLocalizedName('ar18', 'fr'), 'La Lune');
      expect(TarotCard.traditionalLocalizedName('cuki', 'es'), 'Rey de Copas');
      expect(TarotCard.traditionalLocalizedName('swac', 'es'), 'As de Espadas');
      expect(TarotCard.traditionalLocalizedName('pequ', 'pt'), 'Rainha de Ouros');
      expect(TarotCard.traditionalLocalizedName('wakn', 'fr'), 'Cavalier de Bâtons');
    });
  });

  group('TarotService', () {
    test('draws English card directly without calling translation endpoints', () async {
      final client = _FakeTarotHttpClient();
      final service = TarotService(
        httpClient: client,
        random: math.Random(1),
      );

      final card = await service.drawRandomCard(languageCode: 'en');
      expect(card.name, 'King of Cups');
      expect(card.nameShort, 'cuki');
      expect(card.imageUrl, '${TarotCard.imageBaseUrl}/c14.jpg');
      expect(card.meaningUp, contains('Fair man'));
      expect(card.description, contains('short sceptre'));
      expect(client.tarotCalls, 1);
      expect(client.gtxCalls, 0);
      expect(client.myMemoryCalls, 0);
    });

    test('translates meanings and description into Spanish and caches per card', () async {
      final client = _FakeTarotHttpClient();
      final service = TarotService(
        httpClient: client,
        random: math.Random(2),
      );

      final card1 = await service.drawRandomCard(languageCode: 'es');
      expect(card1.name, 'Rey de Copas');
      expect(card1.meaningUp, startsWith('[es] Fair man'));
      expect(card1.meaningRev, startsWith('[es] Dishonest'));
      expect(card1.description, startsWith('[es] He holds a short sceptre'));
      expect(client.gtxCalls, 3);

      // Second draw of same card uses cache -> zero additional translation calls
      final card2 = await service.drawRandomCard(languageCode: 'es');
      expect(card2.name, 'Rey de Copas');
      expect(client.tarotCalls, 2);
      expect(client.gtxCalls, 3);
    });

    test('falls back to MyMemory when primary translator fails', () async {
      final client = _FakeTarotHttpClient(failGtx: true);
      final service = TarotService(
        httpClient: client,
        random: math.Random(3),
      );

      final card = await service.drawRandomCard(languageCode: 'es');
      expect(card.name, 'Rey de Copas');
      expect(card.meaningUp, startsWith('[fallback] Fair man'));
      expect(card.description, startsWith('[fallback] He holds a short sceptre'));
      expect(client.myMemoryCalls, 3);
    });
  });
}
