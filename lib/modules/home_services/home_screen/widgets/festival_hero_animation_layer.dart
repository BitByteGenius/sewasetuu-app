import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/festival_theme_config.dart';

/// Unified, lightweight 60/120fps ambient effect layer with a strict
/// **left-title safe zone** so glowing dots/sparks never overlap or clutter
/// the festival greeting or title typography.
///
/// Particle counts are lean (12–20 max per frame), driven by a single
/// [AnimationController] passed as the [CustomPainter] `repaint` listenable,
/// and isolated inside [RepaintBoundary] + [IgnorePointer].
class FestivalAmbientLayer extends StatefulWidget {
  final FestivalEffectType effectType;
  final String themeId;
  final FestivalMotifFamily motifFamily;

  const FestivalAmbientLayer({
    super.key,
    required this.effectType,
    this.themeId = '',
    this.motifFamily = FestivalMotifFamily.none,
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
      FestivalEffectType.fireworksAndEmbers => _FireworksEmbersPainter(
          _controller,
          showLights: widget.themeId == FestivalThemeIds.diwali,
        ),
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
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Whisper-thin (8–10% opacity) cultural top-edge motif
            if (widget.motifFamily != FestivalMotifFamily.none)
              CustomPaint(
                painter: _TopMotifPainter(widget.motifFamily),
              ),
            CustomPaint(painter: painter),
          ],
        ),
      ),
    );
  }
}

typedef FestivalHeroAnimationLayer = FestivalAmbientLayer;

/// Whisper-thin (8–10% opacity) cultural top-edge motif tailored per theme family.
class _TopMotifPainter extends CustomPainter {
  final FestivalMotifFamily family;
  const _TopMotifPainter(this.family);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    switch (family) {
      case FestivalMotifFamily.toran:
        final paint = Paint()
          ..color = const Color(0xFFFDE68A).withValues(alpha: 0.10)
          ..style = PaintingStyle.fill;
        const count = 9;
        final step = w / count;
        for (int i = 0; i < count; i++) {
          final cx = step * i + step / 2;
          canvas.drawPath(
            Path()
              ..moveTo(step * i, 0)
              ..quadraticBezierTo(cx, 20, step * (i + 1), 0)
              ..close(),
            paint,
          );
        }
        break;
      case FestivalMotifFamily.gamosa:
        final paint = Paint()..color = Colors.white.withValues(alpha: 0.09);
        const step = 22.0;
        for (double x = 8; x < w; x += step) {
          canvas.drawPath(
            Path()
              ..moveTo(x, 4)
              ..lineTo(x + 6, 10)
              ..lineTo(x, 16)
              ..lineTo(x - 6, 10)
              ..close(),
            paint,
          );
        }
        break;
      case FestivalMotifFamily.arch:
        final paint = Paint()
          ..color = const Color(0xFFFDE68A).withValues(alpha: 0.09)
          ..strokeWidth = 1.4
          ..style = PaintingStyle.stroke;
        canvas.drawPath(
          Path()
            ..moveTo(w * 0.12, 34)
            ..quadraticBezierTo(w * 0.50, -8, w * 0.88, 34),
          paint,
        );
        break;
      case FestivalMotifFamily.lights:
        final linePaint = Paint()
          ..color = Colors.white.withValues(alpha: 0.09)
          ..strokeWidth = 1.0
          ..style = PaintingStyle.stroke;
        canvas.drawPath(
          Path()
            ..moveTo(0, 8)
            ..quadraticBezierTo(w * 0.25, 22, w * 0.50, 10)
            ..quadraticBezierTo(w * 0.75, 22, w, 8),
          linePaint,
        );
        break;
      case FestivalMotifFamily.tricolour:
        canvas.drawRect(
          Rect.fromLTWH(0, 0, w, 3),
          Paint()..color = const Color(0xFFFF9933).withValues(alpha: 0.28),
        );
        canvas.drawRect(
          Rect.fromLTWH(0, 3, w, 2),
          Paint()..color = Colors.white.withValues(alpha: 0.22),
        );
        canvas.drawRect(
          Rect.fromLTWH(0, 5, w, 3),
          Paint()..color = const Color(0xFF138808).withValues(alpha: 0.28),
        );
        break;
      case FestivalMotifFamily.none:
        break;
    }
  }

  @override
  bool shouldRepaint(covariant _TopMotifPainter oldDelegate) =>
      oldDelegate.family != family;
}

/// Safe-zone mapper keeping particles cleanly off the left-side title copy.
double _rightZoneX(double rawFrac, double w) {
  return w * (0.48 + (rawFrac % 1.0) * 0.50);
}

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
      const bulbs = 10;
      for (int i = 0; i < bulbs; i++) {
        final x = (i / (bulbs - 1)) * w;
        final y = 9 + (i.isEven ? 3.0 : 8.0);
        final twinkle = 0.45 + 0.55 * math.sin(t * math.pi * 6 + i * 1.3).abs();
        final color = i % 3 == 0
            ? const Color(0xFFFDE047)
            : (i % 3 == 1 ? const Color(0xFFFB923C) : const Color(0xFFFECDD3));
        canvas.drawCircle(Offset(x, y), 4.0 * twinkle,
            Paint()..color = color.withValues(alpha: 0.22 * twinkle));
        canvas.drawCircle(Offset(x, y), 1.8,
            Paint()..color = color.withValues(alpha: 0.85 * twinkle));
      }
    }

    // Fireworks placed cleanly in upper-right safe zone
    _drawBurst(canvas, Offset(w * 0.62, h * 0.16), w * 0.13, (t * 2.0) % 1.0,
        const Color(0xFFFDE047), 12);
    _drawBurst(canvas, Offset(w * 0.86, h * 0.28), w * 0.12,
        (t * 2.0 + 0.42) % 1.0, const Color(0xFFFB923C), 10);

    for (int i = 0; i < 12; i++) {
      final seed = i * 17.3;
      final life = (t * (0.6 + (i % 4) * 0.2) + i * 0.14) % 1.0;
      final x = _rightZoneX(seed * 0.37, w) + math.sin(life * math.pi * 2 + seed) * 6;
      final y = h * (0.94 - life * 0.88);
      canvas.drawCircle(
        Offset(x, y),
        1.4 + (i % 3) * 0.5,
        Paint()
          ..color = const Color(0xFFFDE68A)
              .withValues(alpha: math.sin(life * math.pi) * 0.52),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FireworksEmbersPainter old) => false;
}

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

    for (int i = 0; i < 14; i++) {
      final seed = i * 11.7;
      final fall = (t * (0.5 + (i % 4) * 0.16) + i * 0.13) % 1.0;
      final x = _rightZoneX(seed * 0.31, w) + math.sin(fall * math.pi * 2 + seed) * 10;
      final y = h * fall;
      final alpha = math.sin(fall * math.pi).clamp(0.14, 0.68);

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(fall * math.pi * 2.4 + seed);
      canvas.drawOval(
        const Rect.fromLTWH(-4.0, -2.2, 8, 4.4),
        Paint()..color = palette[i % palette.length].withValues(alpha: alpha),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _FloatingPetalsPainter old) => false;
}

class _SnowfallPainter extends CustomPainter {
  final Animation<double> progress;
  _SnowfallPainter(this.progress) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final w = size.width;
    final h = size.height;

    for (int i = 0; i < 18; i++) {
      final seed = i * 8.3;
      final fall = (t * (0.5 + (i % 4) * 0.16) + i * 0.11) % 1.0;
      final x = (w * ((seed * 0.29) % 1.0) +
              math.sin(fall * math.pi * 2 + seed) * 12) %
          w;
      final y = h * fall;
      // Keep flakes ultra-subtle on left title zone
      final leftFade = x < w * 0.45 ? 0.35 : 1.0;
      final alpha = (0.34 + (i % 3) * 0.14) *
          math.sin(fall * math.pi).clamp(0.15, 1.0) *
          leftFade;
      canvas.drawCircle(
        Offset(x, y),
        1.4 + (i % 4) * 0.7,
        Paint()..color = Colors.white.withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SnowfallPainter old) => false;
}

class _GlidingKitesPainter extends CustomPainter {
  final Animation<double> progress;
  _GlidingKitesPainter(this.progress) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final w = size.width;
    final h = size.height;

    const specs = [
      (x: 0.56, y: 0.18, s: 11.0, color: Color(0xFFFB7185), phase: 0.0),
      (x: 0.76, y: 0.12, s: 9.0, color: Color(0xFFFDE047), phase: 1.7),
      (x: 0.88, y: 0.28, s: 9.5, color: Color(0xFF34D399), phase: 3.1),
    ];

    for (final k in specs) {
      final cx = w * k.x + math.sin(t * math.pi * 2 + k.phase) * 7;
      final cy = h * k.y + math.cos(t * math.pi * 2 + k.phase) * 4;
      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(math.sin(t * math.pi * 2 + k.phase) * 0.12);
      canvas.drawPath(
        Path()
          ..moveTo(0, -k.s)
          ..lineTo(k.s * 0.78, 0)
          ..lineTo(0, k.s * 0.88)
          ..lineTo(-k.s * 0.78, 0)
          ..close(),
        Paint()..color = k.color.withValues(alpha: 0.55),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _GlidingKitesPainter old) => false;
}

class _GulalBokehPainter extends CustomPainter {
  final Animation<double> progress;
  _GulalBokehPainter(this.progress) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final w = size.width;
    final h = size.height;

    const puffs = [
      (x: 0.58, y: 0.20, r: 28.0, color: Color(0xFFFDE047), phase: 0.0),
      (x: 0.78, y: 0.14, r: 24.0, color: Color(0xFF5EEAD4), phase: 1.1),
      (x: 0.88, y: 0.34, r: 28.0, color: Color(0xFFF9A8D4), phase: 2.3),
      (x: 0.64, y: 0.42, r: 22.0, color: Color(0xFFBEF264), phase: 3.6),
    ];

    for (final p in puffs) {
      final center = Offset(
        w * p.x + math.sin(t * math.pi * 2 + p.phase) * 12,
        h * p.y + math.cos(t * math.pi * 2 + p.phase) * 7,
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

class _MonsoonRainPainter extends CustomPainter {
  final Animation<double> progress;
  _MonsoonRainPainter(this.progress) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final w = size.width;
    final h = size.height;

    final rainPaint = Paint()
      ..strokeWidth = 1.25
      ..strokeCap = StrokeCap.round;
    for (int i = 0; i < 16; i++) {
      final seed = i * 9.7;
      final drop = (t * (1.8 + (i % 3) * 0.4) + i * 0.19) % 1.0;
      final startX = (w * ((seed * 0.33) % 1.0) - drop * 30) % w;
      final startY = h * drop;
      final leftFade = startX < w * 0.45 ? 0.35 : 1.0;
      final alpha = math.sin(drop * math.pi).clamp(0.0, 0.32) * leftFade;
      rainPaint.color = const Color(0xFFCCFBF1).withValues(alpha: alpha);
      canvas.drawLine(
        Offset(startX, startY),
        Offset(startX - 5, startY + 14),
        rainPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MonsoonRainPainter old) => false;
}

/// Safe-zone night stars & golden lantern glow (NEVER overlaps left title copy).
class _LanternsStarsPainter extends CustomPainter {
  final Animation<double> progress;
  _LanternsStarsPainter(this.progress) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final w = size.width;
    final h = size.height;

    // 7 stars placed strictly inside right-side sky zone (x >= 0.50)
    for (int i = 0; i < 7; i++) {
      final x = w * (0.52 + ((i * 0.11) % 0.42));
      final y = h * (0.06 + ((i * 0.09) % 0.34));
      final twinkle = 0.30 + 0.70 * math.sin(t * math.pi * 6 + i * 1.5).abs();
      canvas.drawCircle(
        Offset(x, y),
        1.8 * twinkle,
        Paint()..color = const Color(0xFFFDE68A).withValues(alpha: 0.75 * twinkle),
      );
    }

    // 3 soft golden glow orbs hovering around right-side artwork
    for (int i = 0; i < 3; i++) {
      final cx = w * (0.58 + i * 0.16) + math.sin(t * math.pi * 2 + i) * 5;
      final cy = h * (0.14 + (i.isEven ? 0.05 : 0.22)) +
          math.cos(t * math.pi * 2 + i * 1.3) * 4;
      canvas.drawCircle(
        Offset(cx, cy),
        14,
        Paint()
          ..shader = RadialGradient(
            colors: [
              const Color(0xFFFDE047).withValues(alpha: 0.28),
              const Color(0xFFFDE047).withValues(alpha: 0.0),
            ],
          ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: 14)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LanternsStarsPainter old) => false;
}

class _TricolourRibbonsPainter extends CustomPainter {
  final Animation<double> progress;
  _TricolourRibbonsPainter(this.progress) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final w = size.width;
    final h = size.height;

    const bands = [
      (color: Color(0xFFFF9933), yFrac: 0.14, phase: 0.0),
      (color: Color(0xFFFFFFFF), yFrac: 0.21, phase: 0.8),
      (color: Color(0xFF138808), yFrac: 0.28, phase: 1.6),
    ];

    for (final b in bands) {
      final wave = math.sin(t * math.pi * 2 + b.phase) * 8;
      canvas.drawPath(
        Path()
          ..moveTo(w * 0.45, h * b.yFrac + wave)
          ..quadraticBezierTo(
            w * 0.72,
            h * b.yFrac - wave,
            w,
            h * b.yFrac + wave * 0.7,
          ),
        Paint()
          ..color = b.color.withValues(alpha: 0.26)
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round
          ..style = PaintingStyle.stroke,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TricolourRibbonsPainter old) => false;
}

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
    ..strokeWidth = 1.9 * fade + 0.5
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
      1.5 * fade + 0.4,
      Paint()..color = Colors.white.withValues(alpha: 0.85 * fade),
    );
  }
}
