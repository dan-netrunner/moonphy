import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:fase_lunar/data/lunar_repository.dart';
import 'package:fase_lunar/main.dart';
import 'package:fase_lunar/theme/app_tokens.dart';
import 'package:fase_lunar/theme/lunar_rotation_controller.dart';
import 'package:fase_lunar/theme/theme_controller.dart';
import 'package:fase_lunar/widgets/moon_phase_illustration.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ui.Image> _buildTwoToneMoonTexture() async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, 64, 64));
  // Bright white top half (y < 32), dark gray bottom half (y >= 32)
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, 64, 32),
    Paint()..color = const Color(0xFFF5F5F5),
  );
  canvas.drawRect(
    const Rect.fromLTWH(0, 32, 64, 32),
    Paint()..color = const Color(0xFF404040),
  );
  final pic = recorder.endRecording();
  final img = await pic.toImage(64, 64);
  pic.dispose();
  return img;
}

Future<ByteData> _renderMoonWithRotation({
  required ui.Image texture,
  required LunarQuaternion rotation,
  double phaseFraction = 0.50,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder, const Rect.fromLTWH(0, 0, 100, 100));
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, 100, 100),
    Paint()..color = const Color(0xFF111418),
  );
  final painter = MoonPhasePainter(
    phaseFraction: phaseFraction,
    moonTexture: texture,
    colors: LunarThemeColors.dark,
    isDark: true,
    showGlow: false,
    isHighlighted: false,
    rotation: rotation,
  );
  painter.paint(canvas, const Size(100, 100));
  final pic = recorder.endRecording();
  final img = await pic.toImage(100, 100);
  final bytes = await img.toByteData(format: ui.ImageByteFormat.rawRgba);
  img.dispose();
  pic.dispose();
  return bytes!;
}

int _redAt(ByteData rgba, int x, int y, {int width = 100}) =>
    rgba.getUint8((y * width + x) * 4);

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  group('LunarRotationController 3D trackball math', () {
    test('dragging up pitches front center upward and stays rotated', () {
      final controller = LunarRotationController();
      addTearDown(controller.dispose);

      expect(controller.isIdentity, isTrue);

      controller.applyTrackballDrag(
        previousLocal: const Offset(100, 100),
        currentLocal: const Offset(100, 60),
        center: const Offset(100, 100),
        radius: 80,
      );

      expect(controller.isIdentity, isFalse);
      // Front-center crater (0, 0, 1) must move UP (negative Y on screen)
      final (_, ry, _) = controller.orientation.rotateVector(0, 0, 1);
      expect(ry, lessThan(-0.3));
    });

    test('dragging down pitches front center downward', () {
      final controller = LunarRotationController();
      addTearDown(controller.dispose);

      controller.applyTrackballDrag(
        previousLocal: const Offset(100, 100),
        currentLocal: const Offset(100, 140),
        center: const Offset(100, 100),
        radius: 80,
      );

      // Front-center crater (0, 0, 1) must move DOWN (positive Y on screen)
      final (_, ry, _) = controller.orientation.rotateVector(0, 0, 1);
      expect(ry, greaterThan(0.3));
    });
  });

  group('MoonPhasePainter 3D rotated sphere mesh rendering', () {
    test('vertical 180-degree rotation flips top/bottom surface texture while keeping phase shadow', () async {
      final texture = await _buildTwoToneMoonTexture();
      addTearDown(texture.dispose);

      // At identity on Full Moon: top (50, 25) is bright, bottom (50, 75) is dark gray
      final unrotated = await _renderMoonWithRotation(
        texture: texture,
        rotation: LunarQuaternion.identity,
      );
      expect(_redAt(unrotated, 50, 25), greaterThan(200));
      expect(_redAt(unrotated, 50, 75), lessThan(90));

      // Rotate 180° around X axis (flipping top & bottom of the Moon vertically)
      final flipped = LunarQuaternion.fromAxisAngle(1, 0, 0, math.pi);
      final rotatedFull = await _renderMoonWithRotation(
        texture: texture,
        rotation: flipped,
      );
      expect(_redAt(rotatedFull, 50, 25), lessThan(90));
      expect(_redAt(rotatedFull, 50, 75), greaterThan(180));

      // On First Quarter (0.25), left side must STILL stay in astronomical night shadow
      final rotatedQuarter = await _renderMoonWithRotation(
        texture: texture,
        rotation: flipped,
        phaseFraction: 0.25,
      );
      expect(_redAt(rotatedQuarter, 22, 50), lessThan(45));
      expect(_redAt(rotatedQuarter, 75, 70), greaterThan(170));
    });
  });

  testWidgets(
    'Easter egg: dragging hero Moon up/down rotates permanently and never snaps back',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final themeController = ThemeController();
      final rotationController = LunarRotationController();
      final repository = LunarRepository(enableRemote: false);
      addTearDown(() {
        themeController.dispose();
        rotationController.dispose();
        repository.dispose();
      });

      await tester.pumpWidget(
        FaseLunarApp(
          themeController: themeController,
          lunarRepository: repository,
          rotationController: rotationController,
          initialToday: DateTime(2026, 12, 8),
        ),
      );
      await tester.pumpAndSettle();

      expect(rotationController.isIdentity, isTrue);

      // Drag the Moon UPWARD
      final moonFinder = find.byKey(const Key('interactive_hero_moon'));
      expect(moonFinder, findsOneWidget);
      await tester.drag(moonFinder, const Offset(0, -65));
      await tester.pumpAndSettle();

      final afterUpDrag = rotationController.orientation;
      expect(afterUpDrag.isIdentity, isFalse);

      // Must STAY rotated (never return to original) even after switching days & tabs!
      await tester.tap(find.byKey(const Key('next_day_button')));
      await tester.pumpAndSettle();
      expect(rotationController.orientation, equals(afterUpDrag));

      await tester.tap(find.byKey(const Key('nav_desktop_monthly')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('nav_desktop_daily')));
      await tester.pumpAndSettle();
      expect(rotationController.orientation, equals(afterUpDrag));

      // Now drag the Moon DOWNWARD -> rotates to the new orientation and stays there
      await tester.drag(moonFinder, const Offset(0, 95));
      await tester.pumpAndSettle();
      expect(rotationController.orientation, isNot(equals(afterUpDrag)));
      expect(rotationController.isIdentity, isFalse);
    },
  );
}
