import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/festival_theme_config.dart';

/// 60/120fps GPU-cached ambient festival particle & lighting overlay.
///
/// Uses a single [AnimationController] passed directly as the [CustomPainter]
/// `repaint` listenable so **zero** widget rebuilds occur per frame. Always
/// wrapped in [RepaintBoundary] and [IgnorePointer] so touch input and scroll
/// performance remain completely unaffected.
class FestivalHeroAnimationLayer extends StatefulWidget {
  final String themeId;

  const FestivalHeroAnimationLayer({
    super.key,
    required this.themeId,
  });

  @override
  State<FestivalHeroAnimationLayer> createState() =>
      _FestivalHeroAnimationLayerState();
}

class _FestivalHeroAnimationLayerState extends State<FestivalHeroAnimationLayer>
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
    final CustomPainter painter = switch (widget.themeId) {
      FestivalThemeIds.diwali => _DiwaliFireworksPainter(_controller),
      FestivalThemeIds.christmas => _ChristmasSnowPainter(_controller),
      FestivalThemeIds.newYear => _NewYearCelebrationPainter(_controller),
      FestivalThemeIds.makarSankranti => _SankrantiKitesPainter(_controller),
      FestivalThemeIds.holi => _HoliBokehPainter(_controller),
      _ => _DefaultShimmerPainter(_controller),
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

/// Diwali: Twinkling top string lights + bursting golden fireworks + rising embers.
class _DiwaliFireworksPainter extends CustomPainter {
  final Animation<double> progress;

  _DiwaliFireworksPainter(this.progress) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final w = size.width;
    final h = size.height;

    // 1. Subtle fairy string lights along top edge
    final wirePaint = Paint()
      ..color = const Color(0xFFFDE68A).withValues(alpha: 0.25)
      ..strokeWidth = 1.0
      ..style = PaintingStyle.stroke;
    final wirePath = Path()..moveTo(0, 12);
    const bulbs = 11;
    for (int i = 0; i < bulbs; i++) {
      final x = (i / (bulbs - 1)) * w;
      final sag = 10 + (i.isEven ? 6.0 : 12.0);
      wirePath.lineTo(x, sag);
    }
    canvas.drawPath(wirePath, wirePaint);

    for (int i = 0; i < bulbs; i++) {
      final x = (i / (bulbs - 1)) * w;
      final y = 10 + (i.isEven ? 6.0 : 12.0);
      final twinkle = 0.45 + 0.55 * math.sin((t * math.pi * 6) + i * 1.3).abs();
      final color = i % 3 == 0
          ? const Color(0xFFFDE047)
          : (i % 3 == 1 ? const Color(0xFFFB923C) : const Color(0xFFFECDD3));
      canvas.drawCircle(
        Offset(x, y),
        4.5 * twinkle,
        Paint()..color = color.withValues(alpha: 0.22 * twinkle),
      );
      canvas.drawCircle(
        Offset(x, y),
        2.0,
        Paint()..color = color.withValues(alpha: 0.85 * twinkle),
      );
    }

    // 2. Three staggered golden firework bursts across upper hero
    _drawFireworkBurst(
      canvas,
      center: Offset(w * 0.22, h * 0.28),
      maxRadius: w * 0.17,
      phase: (t * 2.0) % 1.0,
      color: const Color(0xFFFDE047),
      rays: 14,
    );
    _drawFireworkBurst(
      canvas,
      center: Offset(w * 0.62, h * 0.18),
      maxRadius: w * 0.14,
      phase: (t * 2.0 + 0.37) % 1.0,
      color: const Color(0xFFFB923C),
      rays: 12,
    );
    _drawFireworkBurst(
      canvas,
      center: Offset(w * 0.82, h * 0.36),
      maxRadius: w * 0.13,
      phase: (t * 2.0 + 0.68) % 1.0,
      color: const Color(0xFFFDA4AF),
      rays: 12,
    );

    // 3. Gently rising warm golden embers
    for (int i = 0; i < 16; i++) {
      final seed = i * 19.7;
      final xFrac = (seed * 0.37) % 1.0;
      final speed = 0.6 + (i % 4) * 0.22;
      final life = (t * speed + (i * 0.13)) % 1.0;
      final y = h * (0.95 - life * 0.90);
      final x = w * xFrac + math.sin(life * math.pi * 2 + seed) * 8;
      final alpha = math.sin(life * math.pi) * 0.55;
      canvas.drawCircle(
        Offset(x, y),
        1.5 + (i % 3) * 0.7,
        Paint()..color = const Color(0xFFFDE68A).withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _DiwaliFireworksPainter oldDelegate) => false;
}

/// New Year: Royal navy + champagne firework bursts + drifting golden confetti.
class _NewYearCelebrationPainter extends CustomPainter {
  final Animation<double> progress;

  _NewYearCelebrationPainter(this.progress) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final w = size.width;
    final h = size.height;

    _drawFireworkBurst(
      canvas,
      center: Offset(w * 0.18, h * 0.26),
      maxRadius: w * 0.16,
      phase: (t * 2.2) % 1.0,
      color: const Color(0xFFFDE68A),
      rays: 14,
    );
    _drawFireworkBurst(
      canvas,
      center: Offset(w * 0.74, h * 0.20),
      maxRadius: w * 0.15,
      phase: (t * 2.2 + 0.45) % 1.0,
      color: const Color(0xFF7DD3FC),
      rays: 12,
    );
    _drawFireworkBurst(
      canvas,
      center: Offset(w * 0.48, h * 0.34),
      maxRadius: w * 0.12,
      phase: (t * 2.2 + 0.76) % 1.0,
      color: const Color(0xFFFDA4AF),
      rays: 10,
    );

    // Drifting golden confetti rectangles
    const palette = [
      Color(0xFFFDE047),
      Color(0xFFFEF3C7),
      Color(0xFF38BDF8),
      Color(0xFFFB7185),
    ];
    for (int i = 0; i < 20; i++) {
      final seed = i * 13.3;
      final baseX = (seed * 0.41) % 1.0;
      final fall = (t * (0.7 + (i % 3) * 0.25) + i * 0.17) % 1.0;
      final x = w * baseX + math.sin(fall * math.pi * 2 + seed) * 10;
      final y = h * fall;
      final alpha = math.sin(fall * math.pi) * 0.65;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(fall * math.pi * 3 + seed);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-3, -1.5, 6, 3),
          const Radius.circular(1),
        ),
        Paint()..color = palette[i % palette.length].withValues(alpha: alpha),
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _NewYearCelebrationPainter oldDelegate) => false;
}

/// Christmas: Smoothly drifting translucent snowflakes + twinkling gold stars.
class _ChristmasSnowPainter extends CustomPainter {
  final Animation<double> progress;

  _ChristmasSnowPainter(this.progress) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final w = size.width;
    final h = size.height;

    // Twinkling stars
    for (int i = 0; i < 8; i++) {
      final x = w * ((i * 0.19 + 0.08) % 0.92);
      final y = h * ((i * 0.23 + 0.07) % 0.42);
      final twinkle = 0.35 + 0.65 * math.sin(t * math.pi * 6 + i * 1.9).abs();
      canvas.drawCircle(
        Offset(x, y),
        2.0 * twinkle,
        Paint()..color = const Color(0xFFFDE68A).withValues(alpha: 0.78 * twinkle),
      );
    }

    // Soft drifting snowflakes
    for (int i = 0; i < 28; i++) {
      final seed = i * 7.9;
      final speed = 0.55 + (i % 4) * 0.18;
      final fall = (t * speed + i * 0.11) % 1.0;
      final x = (w * ((seed * 0.29) % 1.0) +
              math.sin(fall * math.pi * 2 + seed) * 14) %
          w;
      final y = h * fall;
      final radius = 1.6 + (i % 4) * 0.85;
      final alpha = (0.30 + (i % 3) * 0.16) * math.sin(fall * math.pi).clamp(0.15, 1.0);

      canvas.drawCircle(
        Offset(x, y),
        radius,
        Paint()..color = Colors.white.withValues(alpha: alpha),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ChristmasSnowPainter oldDelegate) => false;
}

/// Makar Sankranti: Gently swaying miniature diamond kites gliding across sky.
class _SankrantiKitesPainter extends CustomPainter {
  final Animation<double> progress;

  _SankrantiKitesPainter(this.progress) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final w = size.width;
    final h = size.height;

    const kiteSpecs = [
      (x: 0.14, y: 0.24, s: 12.0, color: Color(0xFFFB7185), phase: 0.0),
      (x: 0.42, y: 0.14, s: 9.0, color: Color(0xFFFDE047), phase: 1.7),
      (x: 0.70, y: 0.20, s: 10.5, color: Color(0xFF34D399), phase: 3.1),
      (x: 0.28, y: 0.38, s: 8.0, color: Color(0xFFFB923C), phase: 4.5),
    ];

    for (final k in kiteSpecs) {
      final swayX = math.sin(t * math.pi * 2 + k.phase) * 8;
      final swayY = math.cos(t * math.pi * 2 + k.phase) * 5;
      final cx = w * k.x + swayX;
      final cy = h * k.y + swayY;
      final tilt = math.sin(t * math.pi * 2 + k.phase) * 0.14;

      canvas.save();
      canvas.translate(cx, cy);
      canvas.rotate(tilt);

      // Tail string
      canvas.drawPath(
        Path()
          ..moveTo(0, k.s * 0.85)
          ..quadraticBezierTo(-k.s * 0.4, k.s * 1.4, -k.s * 0.15, k.s * 1.9),
        Paint()
          ..color = Colors.white.withValues(alpha: 0.45)
          ..strokeWidth = 1.0
          ..style = PaintingStyle.stroke,
      );

      // Kite diamond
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
  bool shouldRepaint(covariant _SankrantiKitesPainter oldDelegate) => false;
}

/// Holi: Softly drifting translucent gulal color-powder bokeh puffs.
class _HoliBokehPainter extends CustomPainter {
  final Animation<double> progress;

  _HoliBokehPainter(this.progress) : super(repaint: progress);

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
      final dx = math.sin(t * math.pi * 2 + p.phase) * 14;
      final dy = math.cos(t * math.pi * 2 + p.phase) * 8;
      final center = Offset(w * p.x + dx, h * p.y + dy);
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
  bool shouldRepaint(covariant _HoliBokehPainter oldDelegate) => false;
}

/// Default: Calm, clean diagonal ambient light shimmer (zero heavy particles).
class _DefaultShimmerPainter extends CustomPainter {
  final Animation<double> progress;

  _DefaultShimmerPainter(this.progress) : super(repaint: progress);

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final sweepX = -size.width * 0.4 + (size.width * 1.8) * t;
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
          transform: _SlideGradientTransform(sweepX / size.width),
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _DefaultShimmerPainter oldDelegate) => false;
}

class _SlideGradientTransform extends GradientTransform {
  final double slidePercent;
  const _SlideGradientTransform(this.slidePercent);

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) {
    return Matrix4.translationValues(bounds.width * (slidePercent - 0.5), 0, 0);
  }
}

void _drawFireworkBurst(
  Canvas canvas, {
  required Offset center,
  required double maxRadius,
  required double phase,
  required Color color,
  required int rays,
}) {
  // Smooth ease-out expansion & fade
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
    // Glowing spark tip
    canvas.drawCircle(
      p2,
      1.8 * fade + 0.5,
      Paint()..color = Colors.white.withValues(alpha: 0.85 * fade),
    );
  }
}
