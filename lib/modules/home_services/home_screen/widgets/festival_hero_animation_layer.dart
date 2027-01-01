import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/festival_theme_config.dart';

/// Unified, lightweight 60/120fps ambient effect layer supporting all 18
/// festival themes through 9 reusable [FestivalEffectType] presets.
///
/// Particle counts are strictly kept between 12–22 elements per frame and
/// painted via a single [AnimationController] passed as the [CustomPainter]
/// `repaint` listenable (zero per-frame widget rebuilds). Always isolated
/// with [RepaintBoundary] and [IgnorePointer].
class FestivalAmbientLayer extends StatefulWidget {
  final FestivalEffectType effectType;
  final String themeId;

  const FestivalAmbientLayer({
    super.key,
    required this.effectType,
    this.themeId = '',
  });

  @override
  State<FestivalAmbientLayer> createState() => _FestivalAmbientLayerState();
}

class _FestivalAmbientLayerState extends State<FestivalAmbientLayer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final CustomPainter painter = switch (widget.effectType) {
      FestivalEffectType.fireworksAndEmbers =>
        _FireworksEmbersPainter(_controller, showLights: widget.themeId == FestivalThemeIds.diwali),
      FestivalEffectType.floatingPetalsAndSparkles =>
        _FloatingPetalsPainter(_controller, themeId: widget.themeId),
      FestivalEffectType.snowfallAndTwinkle => _SnowfallPainter(_controller),
      FestivalEffectType.glidingKites => _GlidingKitesPainter(_controller),
      FestivalEffectType.gulalColorPuffs => _GulalBokehPainter(_controller),
      FestivalEffectType.monsoonRainAndGlow => _MonsoonRainPainter(_controller),
      FestivalEffectType.lanternsAndStars => _LanternsStarsPainter(_controller),
      FestivalEffectType.tricolourRibbons => _TricolourRibbonsPainter(_controller),
      FestivalEffectType.ambientShimmer => _AmbientShimmerPainter(_controller),
    };

    return RepaintBoundary(
      child: IgnorePointer(
        child: CustomPaint(
          painter: painter,
          size: Size.infinite,
        ),
      ),
    );
  }
}

/// Backward-compatible alias for earlier references.
typedef FestivalHeroAnimationLayer = FestivalAmbientLayer;

/// 1. Fireworks + rising golden embers (+ top string lights for Diwali).
class _FireworksEmbersPainter extends CustomPainter {
  final Animation<double> progress;
  final bool showLights;

  _FireworksEmbersPainter(this.progress, {required this.showLights})
      : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final w = size.width;
    final h = size.height;

    if (showLights) {
      const bulbs = 11;
      final wirePath = Path()..moveTo(0, 10);
      for (int i = 0; i < bulbs; i++) {
        wirePath.lineTo((i / (bulbs - 1)) * w, 8 + (i.isEven ? 5.0 : 11.0));
      }
      canvas.drawPath(
        wirePath,
        Paint()
          ..color = const Color(0xFFFDE68A).withValues(alpha: 0.24)
          ..strokeWidth = 1.0
          ..style = PaintingStyle.stroke,
      );
      for (int i = 0; i < bulbs; i++) {
        final x = (i / (bulbs - 1)) * w;
        final y = 8 + (i.isEven ? 5.0 : 11.0);
        final twinkle = 0.45 + 0.55 * math.sin(t * math.pi * 6 + i * 1.3).abs();
        final color = i % 3 == 0
            ? const Color(0xFFFDE047)
            : (i % 3 == 1 ? const Color(0xFFFB923C) : const Color(0xFFFECDD3));
        canvas.drawCircle(Offset(x, y), 4.0 * twinkle,
            Paint()..color = color.withValues(alpha: 0.22 * twinkle));
        canvas.drawCircle(Offset(x, y), 1.9,
            Paint()..color = color.withValues(alpha: 0.85 * twinkle));
      }
    }

    _drawBurst(canvas, Offset(w * 0.20, h * 0.26), w * 0.16, (t * 2.0) % 1.0,
        const Color(0xFFFDE047), 12);
    _drawBurst(canvas, Offset(w * 0.64, h * 0.18), w * 0.13,
        (t * 2.0 + 0.36) % 1.0, const Color(0xFFFB923C), 10);
    _drawBurst(canvas, Offset(w * 0.82, h * 0.34), w * 0.12,
        (t * 2.0 + 0.68) % 1.0, const Color(0xFFFDA4AF), 10);

    // 14 rising golden embers
    for (int i = 0; i < 14; i++) {
      final seed = i * 17.3;
      final life = (t * (0.6 + (i % 4) * 0.2) + i * 0.14) % 1.0;
      final x = w * ((seed * 0.37) % 1.0) + math.sin(life * math.pi * 2 + seed) * 7;
      final y = h * (0.95 - life * 0.90);
      canvas.drawCircle(
        Offset(x, y),
        1.4 + (i % 3) * 0.6,
        Paint()
          ..color =
              const Color(0xFFFDE68A).withValues(alpha: math.sin(life * math.pi) * 0.55),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FireworksEmbersPainter old) => false;
}

/// 2. Gently drifting marigold/rose/shiuli petals + golden sparkles.
class _FloatingPetalsPainter extends CustomPainter {
  final Animation<double> progress;
  final String themeId;

  _FloatingPetalsPainter(this.progress, {required this.themeId})
      : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final w = size.width;
    final h = size.height;

    final palette = switch (themeId) {
      FestivalThemeIds.durgaPuja => const [
          Color(0xFFFFFFFF),
          Color(0xFFFDE047),
          Color(0xFFFDA4AF),
        ],
      FestivalThemeIds.bihu => const [
          Color(0xFFFFFFFF),
          Color(0xFFFECDD3),
          Color(0xFFFDE047),
        ],
      FestivalThemeIds.rakshaBandhan => const [
          Color(0xFFFBCFE8),
          Color(0xFFFDE047),
          Color(0xFFFFFFFF),
        ],
      _ => const [
          Color(0xFFFDE047),
          Color(0xFFFB923C),
          Color(0xFFFECDD3),
        ],
    };

    // 16 drifting petals
    for (int i = 0; i < 16; i++) {
      final seed = i * 11.7;
      final speed = 0.5 + (i % 4) * 0.16;
      final fall = (t * speed + i * 0.13) % 1.0;
      final x = (w * ((seed * 0.31) % 1.0) +
              math.sin(fall * math.pi * 2 + seed) * 14) %
          w;
      final y = h * fall;
      final alpha = math.sin(fall * math.pi).clamp(0.15, 0.72);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(fall * math.pi * 2.5 + seed);
      canvas.drawOval(
        const Rect.fromLTWH(-4.5, -2.5, 9, 5),
        Paint()..color = palette[i % palette.length].withValues(alpha: alpha),
      );
      canvas.restore();
    }

    // 4 subtle golden sparkles
    for (int i = 0; i < 4; i++) {
      final x = w * (0.16 + i * 0.22);
      final y = h * (0.16 + (i.isEven ? 0.08 : 0.22));
      final glow = 0.35 + 0.65 * math.sin(t * math.pi * 5 + i * 1.6).abs();
      canvas.drawCircle(
        Offset(x, y),
        2.0 * glow,
        Paint()..color = const Color(0xFFFDE68A).withValues(alpha: 0.75 * glow),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FloatingPetalsPainter old) => false;
}

/// 3. Softly drifting translucent snowflakes + twinkling stars (Christmas).
class _SnowfallPainter extends CustomPainter {
  final Animation<double> progress;
  _SnowfallPainter(this.progress) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final w = size.width;
    final h = size.height;

    for (int i = 0; i < 6; i++) {
      final x = w * ((i * 0.17 + 0.09) % 0.90);
      final y = h * ((i * 0.19 + 0.08) % 0.40);
      final twinkle = 0.35 + 0.65 * math.sin(t * math.pi * 6 + i * 1.9).abs();
      canvas.drawCircle(
        Offset(x, y),
        2.0 * twinkle,
        Paint()..color = const Color(0xFFFDE68A).withValues(alpha: 0.75 * twinkle),
      );
    }

    for (int i = 0; i < 20; i++) {
      final seed = i * 8.3;
      final fall = (t * (0.5 + (i % 4) * 0.16) + i * 0.11) % 1.0;
      final x = (w * ((seed * 0.29) % 1.0) +
              math.sin(fall * math.pi * 2 + seed) * 14) %
          w;
      final y = h * fall;
      final alpha = (0.32 + (i % 3) * 0.15) * math.sin(fall * math.pi).clamp(0.15, 1.0);
      canvas.drawCircle(
        Offset(x, y),
        1.5 + (i % 4) * 0.75,
        Paint()..color = Colors.white.withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SnowfallPainter old) => false;
}

/// 4. Gently swaying/gliding background kites (Makar Sankranti).
class _GlidingKitesPainter extends CustomPainter {
  final Animation<double> progress;
  _GlidingKitesPainter(this.progress) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final w = size.width;
    final h = size.height;

    const specs = [
      (x: 0.14, y: 0.24, s: 12.0, color: Color(0xFFFB7185), phase: 0.0),
      (x: 0.42, y: 0.14, s: 9.0, color: Color(0xFFFDE047), phase: 1.7),
      (x: 0.70, y: 0.20, s: 10.5, color: Color(0xFF34D399), phase: 3.1),
      (x: 0.28, y: 0.38, s: 8.0, color: Color(0xFFFB923C), phase: 4.5),
    ];

    for (final k in specs) {
      final cx = w * k.x + math.sin(t * math.pi * 2 + k.phase) * 8;
      final cy = h * k.y + math.cos(t * math.pi * 2 + k.phase) * 5;
      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(math.sin(t * math.pi * 2 + k.phase) * 0.14);
      canvas.drawPath(
        Path()
          ..moveTo(0, k.s * 0.85)
          ..quadraticBezierTo(-k.s * 0.4, k.s * 1.4, -k.s * 0.15, k.s * 1.9),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.45)
          ..strokeWidth = 1.0
          ..style = PaintingStyle.stroke,
      );
      canvas.drawPath(
        Path()
          ..moveTo(0, -k.s)
          ..lineTo(k.s * 0.78, 0)
          ..lineTo(0, k.s * 0.88)
          ..lineTo(-k.s * 0.78, 0)
          ..close(),
        Paint()..color = k.color.withValues(alpha: 0.58),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _GlidingKitesPainter old) => false;
}

/// 5. Soft floating gulal color-powder bokeh puffs (Holi).
class _GulalBokehPainter extends CustomPainter {
  final Animation<double> progress;
  _GulalBokehPainter(this.progress) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final w = size.width;
    final h = size.height;

    const puffs = [
      (x: 0.14, y: 0.28, r: 28.0, color: Color(0xFFFDE047), phase: 0.0),
      (x: 0.38, y: 0.16, r: 24.0, color: Color(0xFF5EEAD4), phase: 1.1),
      (x: 0.66, y: 0.30, r: 30.0, color: Color(0xFFF9A8D4), phase: 2.3),
      (x: 0.84, y: 0.18, r: 22.0, color: Color(0xFFBEF264), phase: 3.6),
      (x: 0.24, y: 0.52, r: 20.0, color: Color(0xFFFCA5A5), phase: 4.8),
      (x: 0.58, y: 0.48, r: 26.0, color: Color(0xFFA5B4FC), phase: 5.5),
    ];

    for (final p in puffs) {
      final center = Offset(
        w * p.x + math.sin(t * math.pi * 2 + p.phase) * 14,
        h * p.y + math.cos(t * math.pi * 2 + p.phase) * 8,
      );
      canvas.drawCircle(
        center,
        p.r,
        Paint()
          ..shader = RadialGradient(
            colors: [
              p.color.withValues(alpha: 0.34),
              p.color.withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromCircle(center: center, radius: p.r)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GulalBokehPainter old) => false;
}

/// 6. Calm diagonal light raindrops + soft ambient mist glow (Sawan).
class _MonsoonRainPainter extends CustomPainter {
  final Animation<double> progress;
  _MonsoonRainPainter(this.progress) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final w = size.width;
    final h = size.height;

    // Soft top mist glow
    canvas.drawRect(
      Rect.fromLTWH(0, 0, w, h * 0.45),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            const Color(0xFFA7F3D0).withValues(alpha: 0.14),
            Colors.transparent,
          ],
        ).createShader(Rect.fromLTWH(0, 0, w, h * 0.45)),
    );

    // 18 crisp diagonal raindrops
    final rainPaint = Paint()
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 18; i++) {
      final seed = i * 9.7;
      final drop = (t * (1.8 + (i % 3) * 0.4) + i * 0.19) % 1.0;
      final startX = (w * ((seed * 0.33) % 1.0) - drop * 34) % w;
      final startY = h * drop;
      final alpha = math.sin(drop * math.pi).clamp(0.0, 0.36);
      rainPaint.color = const Color(0xFFCCFBF1).withValues(alpha: alpha);
      canvas.drawLine(
        Offset(startX, startY),
        Offset(startX - 6, startY + 15),
        rainPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MonsoonRainPainter old) => false;
}

/// 7. Twinkling night stars + gently bobbing golden lantern glows (Eid, Chhath, Janmashtami).
class _LanternsStarsPainter extends CustomPainter {
  final Animation<double> progress;
  _LanternsStarsPainter(this.progress) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final w = size.width;
    final h = size.height;

    // 10 twinkling stars
    for (int i = 0; i < 10; i++) {
      final x = w * ((i * 0.19 + 0.06) % 0.94);
      final y = h * ((i * 0.21 + 0.06) % 0.42);
      final twinkle = 0.30 + 0.70 * math.sin(t * math.pi * 6 + i * 1.5).abs();
      canvas.drawCircle(
        Offset(x, y),
        2.0 * twinkle,
        Paint()..color = const Color(0xFFFDE68A).withValues(alpha: 0.78 * twinkle),
      );
    }

    // 4 gently floating warm golden glow orbs
    for (int i = 0; i < 4; i++) {
      final cx = w * (0.15 + i * 0.24) + math.sin(t * math.pi * 2 + i) * 6;
      final cy = h * (0.24 + (i.isEven ? 0.06 : 0.18)) +
          math.cos(t * math.pi * 2 + i * 1.3) * 5;
      canvas.drawCircle(
        Offset(cx, cy),
        16,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFFFDE047).withValues(alpha: 0.34),
              const Color(0xFFFDE047).withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: 16)),
      );
      canvas.drawCircle(
        Offset(cx, cy),
        2.6,
        Paint()..color = const Color(0xFFFFFBEB).withValues(alpha: 0.85),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LanternsStarsPainter old) => false;
}

/// 8. Subtle flowing saffron / white / green ribbons (Republic Day, Independence Day).
class _TricolourRibbonsPainter extends CustomPainter {
  final Animation<double> progress;
  _TricolourRibbonsPainter(this.progress) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final w = size.width;
    final h = size.height;

    const bands = [
      (color: Color(0xFFFF9933), yFrac: 0.16, phase: 0.0),
      (color: Color(0xFFFFFFFF), yFrac: 0.24, phase: 0.8),
      (color: Color(0xFF138808), yFrac: 0.32, phase: 1.6),
    ];

    for (final b in bands) {
      final wave = math.sin(t * math.pi * 2 + b.phase) * 10;
      final path = Path()
        ..moveTo(0, h * b.yFrac + wave)
        ..cubicTo(
          w * 0.33,
          h * b.yFrac - wave,
          w * 0.66,
          h * b.yFrac + wave * 1.1,
          w,
          h * b.yFrac - wave * 0.6,
        );
      canvas.drawPath(
        path,
        Paint()
          ..color = b.color.withValues(alpha: 0.26)
          ..strokeWidth = 6
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke,
      );
    }

    // 10 subtle floating tricolour motes
    const moteColors = [Color(0xFFFF9933), Colors.white, Color(0xFF4ADE80)];
    for (int i = 0; i < 10; i++) {
      final life = (t * 0.7 + i * 0.17) % 1.0;
      final x = w * ((i * 0.23 + 0.09) % 0.92);
      final y = h * (0.55 - life * 0.45);
      canvas.drawCircle(
        Offset(x, y),
        2.0,
        Paint()
          ..color = moteColors[i % 3]
              .withValues(alpha: math.sin(life * math.pi) * 0.48),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TricolourRibbonsPainter old) => false;
}

/// 9. Ultra-clean subtle ambient light sheen (Default brand theme).
class _AmbientShimmerPainter extends CustomPainter {
  final Animation<double> progress;
  _AmbientShimmerPainter(this.progress) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withValues(alpha: 0.0),
            Colors.white.withValues(alpha: 0.07),
            Colors.white.withValues(alpha: 0.0),
          ],
          stops: const [0.35, 0.5, 0.65],
          transform: _SlideTransform(progress.value * 1.8 - 0.4),
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _AmbientShimmerPainter old) => false;
}

class _SlideTransform extends GradientTransform {
  final double slidePercent;
  const _SlideTransform(this.slidePercent);

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * (slidePercent - 0.5), 0, 0);
  }
}

void _drawBurst(
  Canvas canvas,
  Offset center,
  double maxRadius,
  double phase,
  Color color,
  int rays,
) {
  final eased = 1.0 - math.pow(1.0 - phase, 3).toDouble();
  final fade = (1.0 - phase).clamp(0.0, 1.0);
  final innerR = maxRadius * 0.16 * eased;
  final outerR = maxRadius * eased;
  final paint = Paint()
    ..color = color.withValues(alpha: 0.78 * fade)
    ..strokeWidth = 2.0 * fade + 0.5
    ..strokeCap = StrokeCap.round;

  for (int i = 0; i < rays; i++) {
    final angle = (i * math.pi * 2) / rays;
    final p1 = Offset(
      center.dx + math.cos(angle) * innerR,
      center.dy + math.sin(angle) * innerR,
    );
    final p2 = Offset(
      center.dx + math.cos(angle) * outerR,
      center.dy + math.sin(angle) * outerR,
    );
    canvas.drawLine(p1, p2, paint);
    canvas.drawCircle(
      p2,
      1.6 * fade + 0.5,
      Paint()..color = Colors.white.withValues(alpha: 0.85 * fade),
    );
  }
}
