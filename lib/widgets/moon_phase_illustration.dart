import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import '../theme/app_tokens.dart';
import '../theme/lunar_rotation_controller.dart';

/// Shared singleton loader for the bundled public-domain NASA LRO nearside
/// lunar surface texture so all moon widgets share one decoded GPU image.
class _LunarTextureStore {
  static const String assetPath = 'assets/images/moon_lro.webp';
  static final ValueNotifier<ui.Image?> texture = ValueNotifier<ui.Image?>(
    null,
  );
  static bool _loadingStarted = false;

  static void ensureLoaded() {
    if (_loadingStarted || texture.value != null) return;
    _loadingStarted = true;
    _decode();
  }

  static Future<void> _decode() async {
    try {
      final byteData = await rootBundle.load(assetPath);
      final codec = await ui.instantiateImageCodec(
        byteData.buffer.asUint8List(),
      );
      final frame = await codec.getNextFrame();
      texture.value = frame.image;
    } catch (_) {
      // Fall back gracefully to smooth 3D spherical shading if asset is absent.
    }
  }
}

/// Precomputed unit elliptical-disc 3D hemisphere grid for smooth 60fps
/// `canvas.drawVertices` spherical texture projection without pole pinching.
class _SphericalDiscMesh {
  _SphericalDiscMesh._() {
    const n = gridResolution;
    const vertCount = (n + 1) * (n + 1);
    nx = Float32List(vertCount);
    ny = Float32List(vertCount);
    nz = Float32List(vertCount);

    var vi = 0;
    for (var j = 0; j <= n; j++) {
      final v = (j / n) * 2.0 - 1.0;
      for (var i = 0; i <= n; i++) {
        final u = (i / n) * 2.0 - 1.0;
        final x = u * math.sqrt(math.max(0.0, 1.0 - (v * v) * 0.5));
        final y = v * math.sqrt(math.max(0.0, 1.0 - (u * u) * 0.5));
        final z = math.sqrt(math.max(0.0, 1.0 - x * x - y * y));
        nx[vi] = x;
        ny[vi] = y;
        nz[vi] = z;
        vi++;
      }
    }

    final idx = Uint16List(n * n * 6);
    var ii = 0;
    for (var j = 0; j < n; j++) {
      for (var i = 0; i < n; i++) {
        final a = j * (n + 1) + i;
        final b = a + 1;
        final c = a + (n + 1);
        final d = c + 1;
        idx[ii++] = a;
        idx[ii++] = b;
        idx[ii++] = c;
        idx[ii++] = b;
        idx[ii++] = d;
        idx[ii++] = c;
      }
    }
    indices = idx;
  }

  static const int gridResolution = 28;
  static final _SphericalDiscMesh instance = _SphericalDiscMesh._();

  late final Float32List nx;
  late final Float32List ny;
  late final Float32List nz;
  late final Uint16List indices;

  int get vertexCount => nx.length;
}

/// Moonphy Neon & Light Mode concentric orbital aperture housing the hero
/// photorealistic NASA LRO Moon plus the permanent 3D trackball rotation
/// Easter Egg (grab and drag the Moon in any direction and it spins and stays
/// permanently where you leave it).
class HeroLunarAperture extends StatefulWidget {
  const HeroLunarAperture({
    super.key,
    required this.phaseFraction,
    required this.apertureSize,
    this.rotationController,
    this.semanticsLabel,
  });

  final double phaseFraction;
  final double apertureSize;
  final LunarRotationController? rotationController;
  final String? semanticsLabel;

  @override
  State<HeroLunarAperture> createState() => _HeroLunarApertureState();
}

class _HeroLunarApertureState extends State<HeroLunarAperture>
    with SingleTickerProviderStateMixin {
  late final Ticker _inertiaTicker;
  Offset? _lastDragPosition;
  bool _isDragging = false;

  // Friction-only coast state (never springs back to original orientation)
  double _velAx = 0;
  double _velAy = 0;
  double _velAz = 0;
  double _angularSpeedPerSec = 0;
  Duration? _lastTickElapsed;

  @override
  void initState() {
    super.initState();
    _inertiaTicker = createTicker(_onInertiaTick);
  }

  @override
  void dispose() {
    _inertiaTicker.dispose();
    super.dispose();
  }

  void _stopInertia() {
    if (_inertiaTicker.isActive) {
      _inertiaTicker.stop();
    }
    _lastTickElapsed = null;
    _angularSpeedPerSec = 0;
  }

  void _onInertiaTick(Duration elapsed) {
    final controller = widget.rotationController;
    if (controller == null) {
      _stopInertia();
      return;
    }

    final prev = _lastTickElapsed;
    _lastTickElapsed = elapsed;
    if (prev == null) return;

    final dt = ((elapsed - prev).inMicroseconds / 1e6).clamp(0.0, 0.05);
    if (dt <= 0) return;

    final stepAngle = _angularSpeedPerSec * dt;
    controller.applyAxisAngleStep(_velAx, _velAy, _velAz, stepAngle);

    // Smooth exponential friction decay until rest (zero snap-back)
    _angularSpeedPerSec *= math.pow(0.04, dt).toDouble();
    if (_angularSpeedPerSec < 0.04) {
      _stopInertia();
      controller.persist();
    }
  }

  void _handlePanDown(DragDownDetails details) {
    _stopInertia();
    _lastDragPosition = details.localPosition;
    setState(() => _isDragging = true);
  }

  void _handlePanStart(DragStartDetails details) {
    _stopInertia();
    _lastDragPosition = details.localPosition;
    if (!_isDragging) {
      setState(() => _isDragging = true);
    }
  }

  void _handlePanUpdate(DragUpdateDetails details, double moonSize) {
    final controller = widget.rotationController;
    if (controller == null) return;

    final prev = _lastDragPosition ?? (details.localPosition - details.delta);
    final curr = details.localPosition;
    _lastDragPosition = curr;

    final center = Offset(moonSize / 2, moonSize / 2);
    final radius = (moonSize * 0.78) / 2;

    final spin = controller.applyTrackballDrag(
      previousLocal: prev,
      currentLocal: curr,
      center: center,
      radius: radius,
    );
    if (spin != null) {
      _velAx = spin.ax;
      _velAy = spin.ay;
      _velAz = spin.az;
      _angularSpeedPerSec = (spin.angleRad * 45.0).clamp(0.0, 9.0);
    }
  }

  void _handlePanEnd(DragEndDetails details) {
    setState(() => _isDragging = false);
    _lastDragPosition = null;
    final controller = widget.rotationController;
    if (controller == null) return;

    final speedPx = details.velocity.pixelsPerSecond.distance;
    if (speedPx > 85 && _angularSpeedPerSec > 0.25) {
      _lastTickElapsed = null;
      _inertiaTicker.start();
    } else {
      _angularSpeedPerSec = 0;
      controller.persist();
    }
  }

  void _handlePanCancel() {
    setState(() => _isDragging = false);
    _lastDragPosition = null;
    widget.rotationController?.persist();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.lunarColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final outerRingSize = widget.apertureSize;
    final innerDiscSize = outerRingSize * 0.84;
    final moonSize = innerDiscSize * 0.68;
    final rotationController = widget.rotationController;

    Widget buildMoon(LunarQuaternion rotation) {
      final moon = MoonPhaseIllustration(
        phaseFraction: widget.phaseFraction,
        size: moonSize,
        showGlow: true,
        showCoronaRim: true,
        axisTiltRadians: -0.18,
        rotation: rotation,
        semanticsLabel: widget.semanticsLabel,
      );

      if (rotationController == null) return moon;

      return MouseRegion(
        cursor: _isDragging
            ? SystemMouseCursors.grabbing
            : SystemMouseCursors.grab,
        child: RawGestureDetector(
          key: const Key('interactive_hero_moon'),
          behavior: HitTestBehavior.opaque,
          gestures: <Type, GestureRecognizerFactory>{
            _EagerPanGestureRecognizer:
                GestureRecognizerFactoryWithHandlers<
                  _EagerPanGestureRecognizer
                >(
                  () => _EagerPanGestureRecognizer(),
                  (_EagerPanGestureRecognizer instance) {
                    instance.onDown = _handlePanDown;
                    instance.onStart = _handlePanStart;
                    instance.onUpdate = (details) {
                      _handlePanUpdate(details, moonSize);
                    };
                    instance.onEnd = _handlePanEnd;
                    instance.onCancel = _handlePanCancel;
                  },
                ),
          },
          child: moon,
        ),
      );
    }

    return SizedBox(
      width: outerRingSize,
      height: outerRingSize,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Wide Moonphy Neon / Lavender ambient halo behind the orbital ring
          Positioned.fill(
            child: IgnorePointer(
              child: OverflowBox(
                maxWidth: outerRingSize * 1.48,
                maxHeight: outerRingSize * 1.48,
                child: Container(
                  width: outerRingSize * 1.48,
                  height: outerRingSize * 1.48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        colors.accent.withValues(alpha: isDark ? 0.22 : 0.16),
                        colors.secondaryCyan.withValues(
                          alpha: isDark ? 0.06 : 0.04,
                        ),
                        Colors.transparent,
                      ],
                      stops: const [0.0, 0.52, 1.0],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Outer neon orbital ring matching Stitch Moonphy Neon & Light Mode
          Container(
            width: outerRingSize,
            height: outerRingSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDark
                  ? colors.indigoSurface.withValues(alpha: 0.45)
                  : colors.indigoSurface.withValues(alpha: 0.72),
              border: Border.all(
                color: colors.accent.withValues(alpha: isDark ? 0.36 : 0.24),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: colors.moonGlow,
                  blurRadius: isDark ? 48 : 34,
                  spreadRadius: isDark ? 2 : 0,
                ),
                if (!isDark)
                  BoxShadow(
                    color: colors.accent.withValues(alpha: 0.10),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
              ],
            ),
            child: Center(
              // Deep space observatory aperture housing the photorealistic Moon
              child: Container(
                width: innerDiscSize,
                height: innerDiscSize,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const RadialGradient(
                    colors: [
                      Color(0xFF152233),
                      Color(0xFF0E1621),
                      Color(0xFF090D14),
                    ],
                    stops: [0.0, 0.62, 1.0],
                  ),
                  border: Border.all(
                    color: isDark
                        ? colors.accent.withValues(alpha: 0.22)
                        : Colors.white.withValues(alpha: 0.85),
                    width: isDark ? 1.5 : 2.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(
                        alpha: isDark ? 0.55 : 0.18,
                      ),
                      blurRadius: 24,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Center(
                  child: rotationController != null
                      ? ListenableBuilder(
                          listenable: rotationController,
                          builder: (context, _) =>
                              buildMoon(rotationController.orientation),
                        )
                      : buildMoon(LunarQuaternion.identity),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Astronomical moon phase renderer backed by the bundled NASA LRO surface
/// mosaic (when `neonStyle` is false) or the Stitch Moonphy Neon / Light Mode
/// lavender-violet phase disc (when `neonStyle` is true for calendar & arc
/// miniatures), using direct `BlendMode.srcOver` terminator shading.
class MoonPhaseIllustration extends StatefulWidget {
  const MoonPhaseIllustration({
    super.key,
    required this.phaseFraction,
    required this.size,
    this.showGlow = false,
    this.showCoronaRim = false,
    this.isHighlighted = false,
    this.neonStyle = false,
    this.axisTiltRadians = 0.0,
    this.rotation = LunarQuaternion.identity,
    this.semanticsLabel,
  });

  /// Cycle fraction in [0.0, 1.0): 0 = New Moon, 0.25 = First Quarter,
  /// 0.50 = Full Moon, 0.75 = Last Quarter.
  final double phaseFraction;
  final double size;
  final bool showGlow;
  final bool showCoronaRim;
  final bool isHighlighted;
  final bool neonStyle;
  final double axisTiltRadians;
  final LunarQuaternion rotation;
  final String? semanticsLabel;

  @override
  State<MoonPhaseIllustration> createState() => _MoonPhaseIllustrationState();
}

class _MoonPhaseIllustrationState extends State<MoonPhaseIllustration> {
  @override
  void initState() {
    super.initState();
    if (!widget.neonStyle) {
      _LunarTextureStore.ensureLoaded();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.lunarColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Semantics(
      label: widget.semanticsLabel ?? 'Fase lunar',
      image: true,
      child: RepaintBoundary(
        child: ValueListenableBuilder<ui.Image?>(
          valueListenable: _LunarTextureStore.texture,
          builder: (context, moonTexture, _) {
            return SizedBox(
              width: widget.size,
              height: widget.size,
              child: CustomPaint(
                painter: MoonPhasePainter(
                  phaseFraction: widget.phaseFraction,
                  moonTexture: widget.neonStyle ? null : moonTexture,
                  colors: colors,
                  isDark: isDark,
                  showGlow: widget.showGlow,
                  showCoronaRim: widget.showCoronaRim,
                  isHighlighted: widget.isHighlighted,
                  neonStyle: widget.neonStyle,
                  axisTiltRadians: widget.axisTiltRadians,
                  rotation: widget.rotation,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Public [CustomPainter] for rendering any lunar phase (`phaseFraction` in
/// `[0.0, 1.0)`) and 3D globe orientation (`rotation`) using direct
/// `BlendMode.srcOver` shadow projection.
class MoonPhasePainter extends CustomPainter {
  const MoonPhasePainter({
    required this.phaseFraction,
    required this.moonTexture,
    required this.colors,
    required this.isDark,
    required this.showGlow,
    required this.isHighlighted,
    this.showCoronaRim = false,
    this.neonStyle = false,
    this.axisTiltRadians = 0.0,
    this.rotation = LunarQuaternion.identity,
  });

  final double phaseFraction;
  final ui.Image? moonTexture;
  final LunarThemeColors colors;
  final bool isDark;
  final bool showGlow;
  final bool showCoronaRim;
  final bool isHighlighted;
  final bool neonStyle;
  final double axisTiltRadians;
  final LunarQuaternion rotation;

  static final Float64List _identityMatrix = Matrix4.identity().storage;

  @override
  void paint(Canvas canvas, Size size) {
    if (neonStyle) {
      _paintNeonCalendarMoon(canvas, size);
      return;
    }

    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = math.min(size.width, size.height) / 2;
    final discRadius = showGlow ? outerRadius * 0.78 : outerRadius * 0.92;
    final discRect = Rect.fromCircle(center: center, radius: discRadius);
    final p = ((phaseFraction % 1.0) + 1.0) % 1.0;

    // 1. Tight celestial atmospheric corona around the lunar disc
    if (showGlow) {
      final coronaPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(
              0xFF7CB7FF,
            ).withValues(alpha: showCoronaRim ? 0.50 : 0.30),
            colors.accent.withValues(alpha: showCoronaRim ? 0.22 : 0.14),
            Colors.transparent,
          ],
          stops: const [0.70, 0.85, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: outerRadius));
      canvas.drawCircle(center, outerRadius, coronaPaint);
    }

    // 2. Clip everything inside the exact lunar disc
    final sphereClip = Path()..addOval(discRect);
    canvas.save();
    canvas.clipPath(sphereClip);

    // Deep space disc foundation
    canvas.drawCircle(
      center,
      discRadius,
      Paint()..color = const Color(0xFF070A10),
    );

    // 3. Draw bright lunar surface (3D rotated mesh if user spun the Moon, else fast drawImageRect)
    final texture = moonTexture;
    if (texture != null) {
      if (rotation.isIdentity) {
        final srcRect = Rect.fromLTWH(
          0,
          0,
          texture.width.toDouble(),
          texture.height.toDouble(),
        );
        canvas.drawImageRect(
          texture,
          srcRect,
          discRect,
          Paint()..filterQuality = FilterQuality.medium,
        );
      } else {
        _paintRotatedSphereTexture(
          canvas: canvas,
          texture: texture,
          center: center,
          discRadius: discRadius,
        );
      }
    } else {
      final (fx, fy, _) = rotation.rotateVector(
        p < 0.5 ? 0.25 : -0.25,
        -0.22,
        0.92,
      );
      final litGradient = RadialGradient(
        center: Alignment(fx.clamp(-0.85, 0.85), fy.clamp(-0.85, 0.85)),
        radius: 1.15,
        colors: [
          colors.moonLitPrimary,
          colors.moonLitSecondary,
          const Color(0xFF94A3B8),
        ],
        stops: const [0.0, 0.68, 1.0],
      );
      canvas.drawCircle(
        center,
        discRadius,
        Paint()..shader = litGradient.createShader(discRect),
      );
    }

    // 4. Overlay the unlit night hemisphere directly with BlendMode.srcOver
    final isNewMoon = p < 0.008 || p > 0.992;
    final isFullMoon = (p - 0.5).abs() < 0.008;
    final shadowColor = const Color(
      0xFF070B12,
    ).withValues(alpha: isDark ? 0.91 : 0.89);

    if (isNewMoon) {
      canvas.drawCircle(center, discRadius, Paint()..color = shadowColor);
    } else if (!isFullMoon) {
      final terminatorSigma = showCoronaRim
          ? (discRadius * 0.072).clamp(1.0, 9.5)
          : (discRadius * 0.042).clamp(0.6, 6.5);

      canvas.save();
      if (axisTiltRadians != 0.0) {
        canvas.translate(center.dx, center.dy);
        canvas.rotate(axisTiltRadians);
        canvas.translate(-center.dx, -center.dy);
      }

      final shadowPath = _buildShadowPath(
        center: center,
        r: discRadius,
        p: p,
        pad: terminatorSigma * 3.5,
      );
      final shadowPaint = Paint()
        ..color = shadowColor
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, terminatorSigma);
      canvas.drawPath(shadowPath, shadowPaint);
      canvas.restore();
    }

    // 5. Subtle 3D spherical limb darkening for natural astronomical volume
    final limbVignette = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.transparent,
          Colors.transparent,
          Colors.black.withValues(alpha: 0.28),
        ],
        stops: const [0.0, 0.72, 1.0],
      ).createShader(discRect);
    canvas.drawCircle(center, discRadius, limbVignette);

    canvas.restore();

    // 6. Outer atmospheric rim halo
    if (showCoronaRim) {
      final coronaEdgePaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = const Color(0xFF9BC6FF).withValues(alpha: 0.55)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.2);
      canvas.drawCircle(center, discRadius, coronaEdgePaint);
    } else {
      final rimPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = isHighlighted ? math.max(2.0, discRadius * 0.05) : 1.0
        ..color = isHighlighted
            ? colors.accent
            : (isDark
                  ? colors.accent.withValues(alpha: 0.22)
                  : colors.border);
      canvas.drawCircle(center, discRadius, rimPaint);
    }
  }

  /// Renders the stylized Stitch Moonphy Neon / Light Mode lavender-violet
  /// lunar phase disc used in the Monthly Calendar and 5-day Orbital Arc.
  void _paintNeonCalendarMoon(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = math.min(size.width, size.height) / 2;
    final discRadius = showGlow ? outerRadius * 0.80 : outerRadius * 0.90;
    final discRect = Rect.fromCircle(center: center, radius: discRadius);
    final p = ((phaseFraction % 1.0) + 1.0) % 1.0;

    final isNewMoon = p < 0.015 || p > 0.985;
    final isFullMoon = (p - 0.5).abs() < 0.015;

    // Optional soft neon bloom around highlighted / full calendar moons
    if (showGlow || isHighlighted || isFullMoon) {
      final glowPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            colors.accent.withValues(
              alpha: isDark ? (isHighlighted ? 0.42 : 0.24) : 0.22,
            ),
            Colors.transparent,
          ],
          stops: const [0.55, 1.0],
        ).createShader(
          Rect.fromCircle(center: center, radius: outerRadius * 1.15),
        );
      canvas.drawCircle(center, outerRadius * 1.15, glowPaint);
    }

    canvas.save();
    canvas.clipPath(Path()..addOval(discRect));

    // Lit neon lavender / vibrant violet surface
    final litShader = RadialGradient(
      center: const Alignment(-0.28, -0.28),
      radius: 1.15,
      colors: [
        colors.calendarMoonLitStart,
        colors.calendarMoonLitEnd,
      ],
    ).createShader(discRect);
    canvas.drawCircle(center, discRadius, Paint()..shader = litShader);

    // Shadow hemisphere painted directly with BlendMode.srcOver
    final shadowPaint = Paint()..color = colors.calendarMoonBackdrop;
    if (isNewMoon) {
      canvas.drawCircle(center, discRadius, shadowPaint);
    } else if (!isFullMoon) {
      final shadowPath = _buildShadowPath(
        center: center,
        r: discRadius,
        p: p,
        pad: 2.0,
      );
      canvas.drawPath(shadowPath, shadowPaint);
    }

    canvas.restore();

    // Crisp rim outline so even New Moon (0%) stays unmistakably legible
    final rimColor = isHighlighted
        ? colors.accent
        : (isDark
              ? colors.accent.withValues(alpha: isNewMoon ? 0.34 : 0.24)
              : colors.accent.withValues(alpha: isNewMoon ? 0.30 : 0.22));
    canvas.drawCircle(
      center,
      discRadius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = isHighlighted ? 1.5 : 1.0
        ..color = rimColor,
    );
  }

  void _paintRotatedSphereTexture({
    required Canvas canvas,
    required ui.Image texture,
    required Offset center,
    required double discRadius,
  }) {
    final mesh = _SphericalDiscMesh.instance;
    final count = mesh.vertexCount;
    final positions = Float32List(count * 2);
    final texCoords = Float32List(count * 2);
    final colorsBuf = Int32List(count);

    final texW = texture.width.toDouble();
    final texH = texture.height.toDouble();
    final cx = center.dx;
    final cy = center.dy;

    for (var i = 0; i < count; i++) {
      final x = mesh.nx[i];
      final y = mesh.ny[i];
      final z = mesh.nz[i];

      positions[i * 2] = cx + x * discRadius;
      positions[i * 2 + 1] = cy + y * discRadius;

      final (sx, sy, sz) = rotation.rotateInverse(x, y, z);
      texCoords[i * 2] = (0.5 + 0.494 * sx) * texW;
      texCoords[i * 2 + 1] = (0.5 + 0.494 * sy) * texH;

      final farsideFactor = sz < 0 ? (1.0 + 0.10 * sz).clamp(0.88, 1.0) : 1.0;
      final rShade = (255 * farsideFactor).round();
      final gShade = (255 * farsideFactor).round();
      final bShade = (255 * math.min(1.0, farsideFactor + 0.03)).round();
      colorsBuf[i] = (0xFF << 24) | (rShade << 16) | (gShade << 8) | bShade;
    }

    final vertices = ui.Vertices.raw(
      VertexMode.triangles,
      positions,
      textureCoordinates: texCoords,
      colors: colorsBuf,
      indices: mesh.indices,
    );

    final paint = Paint()
      ..shader = ui.ImageShader(
        texture,
        TileMode.clamp,
        TileMode.clamp,
        _identityMatrix,
      )
      ..filterQuality = FilterQuality.medium;

    canvas.drawVertices(vertices, BlendMode.modulate, paint);
  }

  /// Builds the **unlit night hemisphere** path for phase [p] in `(0, 1)`.
  Path _buildShadowPath({
    required Offset center,
    required double r,
    required double p,
    required double pad,
  }) {
    final theta = 2.0 * math.pi * p;
    final cosTheta = math.cos(theta);
    final terminatorRx = r * cosTheta.abs();
    final terminatorRect = Rect.fromCenter(
      center: center,
      width: terminatorRx * 2.0,
      height: r * 2.0,
    );

    final path = Path();
    if (p < 0.5) {
      // Waxing: right side illuminated -> shadow covers the LEFT side.
      path.moveTo(center.dx, center.dy + r + pad);
      path.lineTo(center.dx - r - pad, center.dy + r + pad);
      path.lineTo(center.dx - r - pad, center.dy - r - pad);
      path.lineTo(center.dx, center.dy - r - pad);
      path.lineTo(center.dx, center.dy - r);

      if (terminatorRx < 0.5) {
        path.lineTo(center.dx, center.dy + r);
      } else if (cosTheta > 0) {
        path.arcTo(terminatorRect, -math.pi / 2, math.pi, false);
      } else {
        path.arcTo(terminatorRect, -math.pi / 2, -math.pi, false);
      }

      path.lineTo(center.dx, center.dy + r + pad);
    } else {
      // Waning: left side illuminated -> shadow covers the RIGHT side.
      path.moveTo(center.dx, center.dy - r - pad);
      path.lineTo(center.dx + r + pad, center.dy - r - pad);
      path.lineTo(center.dx + r + pad, center.dy + r + pad);
      path.lineTo(center.dx, center.dy + r + pad);
      path.lineTo(center.dx, center.dy + r);

      if (terminatorRx < 0.5) {
        path.lineTo(center.dx, center.dy - r);
      } else if (cosTheta < 0) {
        path.arcTo(terminatorRect, math.pi / 2, -math.pi, false);
      } else {
        path.arcTo(terminatorRect, math.pi / 2, math.pi, false);
      }

      path.lineTo(center.dx, center.dy - r - pad);
    }

    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant MoonPhasePainter oldDelegate) {
    return oldDelegate.phaseFraction != phaseFraction ||
        oldDelegate.moonTexture != moonTexture ||
        oldDelegate.colors != colors ||
        oldDelegate.isDark != isDark ||
        oldDelegate.showGlow != showGlow ||
        oldDelegate.showCoronaRim != showCoronaRim ||
        oldDelegate.isHighlighted != isHighlighted ||
        oldDelegate.neonStyle != neonStyle ||
        oldDelegate.axisTiltRadians != axisTiltRadians ||
        oldDelegate.rotation != rotation;
  }
}

/// Immediately claims the gesture arena when a pointer starts directly on the
/// hero Moon so vertical or horizontal drags spin the 3D Moon instead of
/// scrolling the page or swiping days.
class _EagerPanGestureRecognizer extends PanGestureRecognizer {
  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}
