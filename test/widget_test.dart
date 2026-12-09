import 'dart:convert';
import 'dart:math' as math;

import 'package:fase_lunar/data/lunar_repository.dart';
import 'package:fase_lunar/data/tarot_service.dart';
import 'package:fase_lunar/data/usno_api_client.dart';
import 'package:fase_lunar/main.dart';
import 'package:fase_lunar/theme/theme_controller.dart';
import 'package:fase_lunar/widgets/moon_phase_illustration.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class _MockUsnoClient extends http.BaseClient {
  static const String _phasesJson = '''
{
  "apiversion": "4.0.1",
  "phasedata": [
    {"day": 18, "month": 10, "phase": "First Quarter", "time": "14:12", "year": 2026},
    {"day": 26, "month": 10, "phase": "Full Moon", "time": "04:11", "year": 2026},
    {"day": 1, "month": 11, "phase": "Last Quarter", "time": "20:28", "year": 2026},
    {"day": 9, "month": 11, "phase": "New Moon", "time": "07:02", "year": 2026},
    {"day": 17, "month": 11, "phase": "First Quarter", "time": "11:48", "year": 2026},
    {"day": 24, "month": 11, "phase": "Full Moon", "time": "14:53", "year": 2026},
    {"day": 1, "month": 12, "phase": "Last Quarter", "time": "06:08", "year": 2026},
    {"day": 9, "month": 12, "phase": "New Moon", "time": "00:52", "year": 2026},
    {"day": 17, "month": 12, "phase": "First Quarter", "time": "05:42", "year": 2026},
    {"day": 24, "month": 12, "phase": "Full Moon", "time": "01:28", "year": 2026},
    {"day": 30, "month": 12, "phase": "Last Quarter", "time": "18:59", "year": 2026},
    {"day": 7, "month": 1, "phase": "New Moon", "time": "20:24", "year": 2027}
  ]
}
''';

  static const String _oneDayJson = '''
{
  "apiversion": "4.0.1",
  "properties": {
    "data": {
      "closestphase": {"day": 9, "month": 12, "phase": "New Moon", "time": "00:52", "year": 2026},
      "curphase": "New Moon",
      "day": 8,
      "fracillum": "0%",
      "month": 12,
      "year": 2026
    }
  }
}
''';

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final body = request.url.path.contains('/moon/phases/date')
        ? _phasesJson
        : _oneDayJson;
    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode(body)),
      200,
      request: request,
    );
  }
}

class _MockTarotClient extends http.BaseClient {
  int _drawIndex = 0;

  static const List<Map<String, dynamic>> _cards = [
    {
      'name': 'The Moon',
      'name_short': 'ar18',
      'value': '18',
      'type': 'major',
      'meaning_up': 'Intuition, dreams, and hidden nocturnal mysteries.',
      'meaning_rev': 'Release of fear and emerging clarity.',
      'desc': 'A luminous lunar path unfolds between two ancient towers.',
    },
    {
      'name': 'The Star',
      'name_short': 'ar17',
      'value': '17',
      'type': 'major',
      'meaning_up': 'Hope, cosmic inspiration, and serene renewal.',
      'meaning_rev': 'Temporary doubt waiting for renewed faith.',
      'desc': 'Eight radiant stars shimmer above tranquil waters.',
    },
  ];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    if (request.url.host == 'tarotapi.dev') {
      final card = _cards[_drawIndex % _cards.length];
      _drawIndex++;
      return http.StreamedResponse(
        Stream<List<int>>.value(utf8.encode(jsonEncode({'cards': [card]}))),
        200,
        request: request,
      );
    }

    if (request.url.host == 'translate.googleapis.com') {
      final q = request.url.queryParameters['q'] ?? '';
      final translated = switch (q) {
        'Intuition, dreams, and hidden nocturnal mysteries.' =>
          'Intuición, sueños y misterios nocturnos ocultos.',
        'Release of fear and emerging clarity.' =>
          'Liberación del miedo y claridad emergente.',
        'A luminous lunar path unfolds between two ancient towers.' =>
          'Un sendero lunar luminoso se despliega entre dos torres antiguas.',
        'Hope, cosmic inspiration, and serene renewal.' =>
          'Esperanza, inspiración cósmica y renovación serena.',
        'Temporary doubt waiting for renewed faith.' =>
          'Duda temporal a la espera de fe renovada.',
        'Eight radiant stars shimmer above tranquil waters.' =>
          'Ocho estrellas radiantes brillan sobre aguas tranquilas.',
        _ => q,
      };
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

    return http.StreamedResponse(
      Stream<List<int>>.value(utf8.encode('error')),
      404,
      request: request,
    );
  }
}

LunarRepository _createTestRepository() {
  return LunarRepository(
    apiClient: UsnoApiClient(httpClient: _MockUsnoClient()),
    localOffsetOverride: const Duration(hours: -4),
  );
}

TarotService _createTestTarotService() {
  return TarotService(
    httpClient: _MockTarotClient(),
    random: math.Random(42),
    nowProvider: () => DateTime(2026, 12, 8, 14, 0),
    enableMidnightTimer: false,
  );
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  testWidgets(
    'defaults to ThemeMode.system, shows Spanish Cyberpunk Neón UI, opens Tarot Future dialog, and navigates days',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final themeController = ThemeController();
      final repository = _createTestRepository();
      final tarotService = _createTestTarotService();
      addTearDown(() {
        repository.dispose();
        tarotService.dispose();
      });

      await tester.pumpWidget(
        FaseLunarApp(
          themeController: themeController,
          lunarRepository: repository,
          tarotService: tarotService,
          localeOverride: const Locale('es'),
          initialToday: DateTime(2026, 12, 8),
        ),
      );
      await tester.pumpAndSettle();

      // Defaults to system theme
      final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
      expect(materialApp.themeMode, ThemeMode.system);

      // Shows localized date, local user time 20:52 (no UTC), and "VER MI FUTURO" CTA
      expect(find.text('HOY, 8 DE DICIEMBRE DE 2026'), findsOneWidget);
      expect(find.text('Fase principal • 20:52'), findsOneWidget);
      expect(find.textContaining('UTC'), findsNothing);
      expect(find.text('VER MI FUTURO'), findsOneWidget);
      expect(find.byType(HeroLunarAperture), findsOneWidget);
      expect(find.byKey(const Key('return_to_today_button')), findsNothing);

      // Verify centered layout geometry: CTA above Moon, < > flanking Moon, and
      // 5-day bottom strip arranged on a true upward-curving circular arc.
      final moonRect = tester.getRect(find.byType(HeroLunarAperture));
      final ctaRect = tester.getRect(find.byKey(const Key('tarot_future_button')));
      final prevRect = tester.getRect(find.byKey(const Key('prev_day_button')));
      final nextRect = tester.getRect(find.byKey(const Key('next_day_button')));
      expect((moonRect.center.dx - 640).abs(), lessThan(4.0));
      expect(ctaRect.bottom, lessThan(moonRect.top));
      expect(prevRect.right, lessThan(moonRect.left));
      expect(nextRect.left, greaterThan(moonRect.right));

      final centerArcTop =
          tester.getTopLeft(find.byKey(const Key('strip_day_offset_0'))).dy;
      final midArcTop =
          tester.getTopLeft(find.byKey(const Key('strip_day_offset_-1'))).dy;
      final outerArcTop =
          tester.getTopLeft(find.byKey(const Key('strip_day_offset_-2'))).dy;
      expect(centerArcTop, lessThan(midArcTop));
      expect(midArcTop, lessThan(outerArcTop));

      // Open Tarot Future Reading dialog ("Ver mi futuro")
      await tester.tap(find.byKey(const Key('tarot_future_button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('tarot_reading_dialog')), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('tarot_card_name'))).data,
        'La Luna',
      );
      expect(
        find.text('Un sendero lunar luminoso se despliega entre dos torres antiguas.'),
        findsOneWidget,
      );
      expect(
        find.text('Tu carta del día • Se renueva a las 00:00'),
        findsOneWidget,
      );

      // Close dialog and tap "Ver mi futuro" again -> must show the EXACT SAME daily card
      await tester.tap(find.byKey(const Key('tarot_close_button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('tarot_reading_dialog')), findsNothing);

      await tester.tap(find.byKey(const Key('tarot_future_button')));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(const Key('tarot_card_name'))).data,
        'La Luna',
      );
      await tester.tap(find.byKey(const Key('tarot_footer_close_button')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('tarot_reading_dialog')), findsNothing);

      // Navigate right (+1 day)
      await tester.tap(find.byKey(const Key('next_day_button')));
      await tester.pumpAndSettle();
      expect(find.text('MAÑANA, 9 DE DICIEMBRE DE 2026'), findsOneWidget);
      expect(find.byKey(const Key('return_to_today_button')), findsOneWidget);

      // Navigate left twice (-2 days -> AYER, 7 DE DICIEMBRE DE 2026)
      await tester.tap(find.byKey(const Key('prev_day_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('prev_day_button')));
      await tester.pumpAndSettle();
      expect(find.text('AYER, 7 DE DICIEMBRE DE 2026'), findsOneWidget);

      // Return to Today
      await tester.tap(find.byKey(const Key('return_to_today_button')));
      await tester.pumpAndSettle();
      expect(find.text('HOY, 8 DE DICIEMBRE DE 2026'), findsOneWidget);

      // Footer must NOT appear on the main daily page; text selection must be enabled
      expect(find.byType(SelectionArea), findsOneWidget);
      expect(find.byKey(const Key('site_footer')), findsNothing);

      // Navigate to /about via header link and verify Moonphy info + signature
      await tester.tap(find.byKey(const Key('nav_desktop_about')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('about_page_title')), findsOneWidget);
      expect(find.text('EXPLORAR'), findsNothing);
      expect(find.text('DATOS Y APIS'), findsNothing);
      expect(find.textContaining('Identidad Visual'), findsNothing);
      expect(
        find.text('© 2026 Moonphy · Made in outer space.'),
        findsOneWidget,
      );
      expect(find.text('@moonphy.netdan.dev'), findsOneWidget);
      expect(find.text('> SYS // MOONPHY.NETDAN.DEV _'), findsOneWidget);
    },
  );

  testWidgets(
    'adapts entire UI, CTA, and Tarot card descriptions automatically to English locale',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final themeController = ThemeController();
      final repository = _createTestRepository();
      final tarotService = _createTestTarotService();
      addTearDown(() {
        repository.dispose();
        tarotService.dispose();
      });

      await tester.pumpWidget(
        FaseLunarApp(
          themeController: themeController,
          lunarRepository: repository,
          tarotService: tarotService,
          localeOverride: const Locale('en'),
          initialToday: DateTime(2026, 12, 8),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Moonphy'), findsOneWidget);
      expect(find.byKey(const Key('moonphy_brand_logo')), findsOneWidget);
      expect(find.text('SEE MY FUTURE'), findsOneWidget);
      expect(find.text('TODAY, DECEMBER 8, 2026'), findsOneWidget);
      expect(find.text('MONTHLY CALENDAR'), findsOneWidget);

      // Open English Tarot dialog
      await tester.tap(find.byKey(const Key('tarot_future_button')));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(const Key('tarot_card_name'))).data,
        'The Moon',
      );
      expect(
        find.text('A luminous lunar path unfolds between two ancient towers.'),
        findsOneWidget,
      );
      await tester.tap(find.byKey(const Key('tarot_close_button')));
      await tester.pumpAndSettle();

      // Open Monthly Calendar in English
      await tester.tap(find.byKey(const Key('nav_desktop_monthly')));
      await tester.pumpAndSettle();
      expect(find.text('December 2026'), findsOneWidget);
      expect(find.text('(31 DAYS)'), findsOneWidget);

      // Toggle discreet ES / EN switcher back to Spanish live
      await tester.tap(find.byKey(const Key('locale_option_es')));
      await tester.pumpAndSettle();
      expect(find.text('Diciembre 2026'), findsOneWidget);
      expect(find.text('(31 DÍAS)'), findsOneWidget);

      // Switch back to English via discreet switcher
      await tester.tap(find.byKey(const Key('locale_option_en')));
      await tester.pumpAndSettle();
      expect(find.text('December 2026'), findsOneWidget);
    },
  );

  testWidgets(
    'Monthly calendar renders all days of the month with neon moons, local milestone hours, and changes months',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 1000);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final themeController = ThemeController();
      final repository = _createTestRepository();
      final tarotService = _createTestTarotService();
      addTearDown(() {
        repository.dispose();
        tarotService.dispose();
      });

      await tester.pumpWidget(
        FaseLunarApp(
          themeController: themeController,
          lunarRepository: repository,
          tarotService: tarotService,
          localeOverride: const Locale('es'),
          initialToday: DateTime(2026, 12, 8),
        ),
      );
      await tester.pumpAndSettle();

      // Switch to Monthly Calendar
      await tester.tap(find.byKey(const Key('nav_desktop_monthly')));
      await tester.pumpAndSettle();

      expect(find.text('Diciembre 2026'), findsOneWidget);
      expect(find.text('(31 DÍAS)'), findsOneWidget);
      expect(find.text('8 DIC • 20:52'), findsOneWidget);
      expect(find.textContaining('UTC'), findsNothing);
      expect(find.byKey(const Key('calendar_day_1')), findsOneWidget);
      expect(find.byKey(const Key('calendar_day_31')), findsOneWidget);
      expect(find.byType(MoonPhaseIllustration), findsWidgets);

      // Move to previous month (November -> 30 days)
      await tester.tap(find.byKey(const Key('prev_month_button')));
      await tester.pumpAndSettle();
      expect(find.text('Noviembre 2026'), findsOneWidget);
      expect(find.text('(30 DÍAS)'), findsOneWidget);
      expect(find.byKey(const Key('calendar_day_30')), findsOneWidget);
      expect(find.byKey(const Key('calendar_day_31')), findsNothing);
    },
  );

  testWidgets('Theme Chooser switches between System, Light, and Dark modes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final themeController = ThemeController();
    final repository = _createTestRepository();
    final tarotService = _createTestTarotService();
    addTearDown(() {
      repository.dispose();
      tarotService.dispose();
    });

    await tester.pumpWidget(
      FaseLunarApp(
        themeController: themeController,
        lunarRepository: repository,
        tarotService: tarotService,
        localeOverride: const Locale('es'),
        initialToday: DateTime(2026, 12, 8),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('theme_option_light')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.light,
    );

    await tester.tap(find.byKey(const Key('theme_option_dark')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.dark,
    );

    await tester.tap(find.byKey(const Key('theme_option_system')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
      ThemeMode.system,
    );
  });

  testWidgets(
    'Mobile viewport uses bottom navigation, Tarot dialog, and theme sheet without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final themeController = ThemeController();
      final repository = _createTestRepository();
      final tarotService = _createTestTarotService();
      addTearDown(() {
        repository.dispose();
        tarotService.dispose();
      });

      await tester.pumpWidget(
        FaseLunarApp(
          themeController: themeController,
          lunarRepository: repository,
          tarotService: tarotService,
          localeOverride: const Locale('es'),
          initialToday: DateTime(2026, 12, 8),
        ),
      );
      await tester.pumpAndSettle();

      // Open mobile theme chooser sheet and pick Dark
      await tester.tap(find.byKey(const Key('theme_chooser_compact_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('theme_sheet_option_dark')));
      await tester.pumpAndSettle();
      expect(
        tester.widget<MaterialApp>(find.byType(MaterialApp)).themeMode,
        ThemeMode.dark,
      );

      // Navigate to Monthly Calendar via mobile bottom nav
      await tester.tap(find.byKey(const Key('nav_mobile_monthly')));
      await tester.pumpAndSettle();
      expect(find.text('Diciembre 2026'), findsOneWidget);
      expect(find.byKey(const Key('calendar_day_31')), findsOneWidget);
    },
  );

  testWidgets('direct /about route loads AboutPage without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final themeController = ThemeController();
    final repository = _createTestRepository();
    final tarotService = _createTestTarotService();
    addTearDown(() {
      repository.dispose();
      tarotService.dispose();
    });

    await tester.pumpWidget(
      FaseLunarApp(
        themeController: themeController,
        lunarRepository: repository,
        tarotService: tarotService,
        localeOverride: const Locale('en'),
        initialRoute: '/about',
        initialToday: DateTime(2026, 12, 8),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('about_page_title')), findsOneWidget);
    expect(find.text('© 2026 Moonphy · Made in outer space.'), findsOneWidget);
    expect(find.byType(SelectionArea), findsOneWidget);
  });
}
