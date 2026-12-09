import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:fase_lunar/theme/app_tokens.dart';
import 'package:fase_lunar/widgets/moon_phase_illustration.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<ByteData> _renderMoonRgba(double phaseFraction) async {
  const size = 100;
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(
    recorder,
    const Rect.fromLTWH(0, 0, 100, 100),
  );

  // Fill background dark so we measure the painted moon clearly
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, 100, 100),
    Paint()..color = const Color(0xFF111418),
  );

  final painter = MoonPhasePainter(
    phaseFraction: phaseFraction,
    moonTexture: null,
    colors: LunarThemeColors.dark,
    isDark: true,
    showGlow: false,
    isHighlighted: false,
  );
  painter.paint(canvas, const Size(100, 100));

  final picture = recorder.endRecording();
  final image = await picture.toImage(size, size);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  image.dispose();
  picture.dispose();
  return bytes!;
}

int _redAt(ByteData rgba, int x, int y, {int width = 100}) {
  final offset = (y * width + x) * 4;
  return rgba.getUint8(offset);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MoonPhasePainter pixel-level phase shading', () {
    test('New Moon (0.0) shades entire disc dark', () async {
      final rgba = await _renderMoonRgba(0.0);
      expect(_redAt(rgba, 22, 50), lessThan(45));
      expect(_redAt(rgba, 50, 50), lessThan(45));
      expect(_redAt(rgba, 78, 50), lessThan(45));
    });

    test('Waxing Crescent (0.10) shades left & center dark, right limb bright', () async {
      final rgba = await _renderMoonRgba(0.10);
      expect(_redAt(rgba, 22, 50), lessThan(45));
      expect(_redAt(rgba, 50, 50), lessThan(45));
      expect(_redAt(rgba, 88, 50), greaterThan(110));
    });

    test('First Quarter (0.25) shades left dark and right bright', () async {
      final rgba = await _renderMoonRgba(0.25);
      expect(_redAt(rgba, 22, 50), lessThan(45));
      expect(_redAt(rgba, 78, 50), greaterThan(150));
    });

    test('Full Moon (0.50) illuminates left, center, and right bright', () async {
      final rgba = await _renderMoonRgba(0.50);
      expect(_redAt(rgba, 22, 50), greaterThan(150));
      expect(_redAt(rgba, 50, 50), greaterThan(150));
      expect(_redAt(rgba, 78, 50), greaterThan(150));
    });

    test('Waning Gibbous (0.62) illuminates left & center, shades far right dark', () async {
      final rgba = await _renderMoonRgba(0.62);
      expect(_redAt(rgba, 22, 50), greaterThan(150));
      expect(_redAt(rgba, 45, 50), greaterThan(150));
      expect(_redAt(rgba, 88, 50), lessThan(55));
    });

    test('Last Quarter (0.75) illuminates left bright and shades right dark', () async {
      final rgba = await _renderMoonRgba(0.75);
      expect(_redAt(rgba, 22, 50), greaterThan(150));
      expect(_redAt(rgba, 78, 50), lessThan(45));
    });
  });
}
