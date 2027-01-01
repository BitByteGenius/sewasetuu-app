import 'dart:math' as math;
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../models/festival_theme_config.dart';

/// Borderless rich illustrated festival graphic floating directly on the
/// dynamic hero gradient (no translucent square boxes or flat emojis).
///
/// Supports remote `artworkUrl`, bundled `heroArtworkAsset`, and crisp
/// offline-safe custom shaded vector illustrations wrapped in [RepaintBoundary].
class FestivalHeroArtwork extends StatelessWidget {
  final FestivalThemeConfig theme;
  final double size;

  const FestivalHeroArtwork({
    super.key,
    required this.theme,
    this.size = 94,
  });

  @override
  Widget build(BuildContext context) {
    if (theme.artworkUrl != null && theme.artworkUrl!.isNotEmpty) {
      return RepaintBoundary(
        child: SizedBox(
          width: size,
          height: size,
          child: CachedNetworkImage(
            imageUrl: theme.artworkUrl!,
            fit: BoxFit.contain,
            errorWidget: (_, __, ___) => _buildVectorArtwork(),
            placeholder: (_, __) => _buildVectorArtwork(),
          ),
        ),
      );
    }

    if (theme.heroArtworkAsset != null && theme.heroArtworkAsset!.isNotEmpty) {
      return RepaintBoundary(
        child: SizedBox(
          width: size,
          height: size,
          child: Image.asset(
            theme.heroArtworkAsset!,
            fit: BoxFit.contain,
            errorBuilder: (_, __, ___) => _buildVectorArtwork(),
          ),
        ),
      );
    }

    return _buildVectorArtwork();
  }

  Widget _buildVectorArtwork() {
    if (theme.artworkType.toLowerCase() == 'diya') {
      return _AnimatedDiyaArtwork(size: size);
    }

    final CustomPainter painter = switch (theme.artworkType.toLowerCase()) {
      'kite' => const _MakarSankrantiPainter(),
      'tree' => const _ChristmasTreePainter(),
      'holi' => const _HoliSplashPainter(),
      'sparkles' => const _NewYearBurstPainter(),
      _ => const _DefaultHomeEmblemPainter(),
    };

    return RepaintBoundary(
      child: CustomPaint(
        size: Size(size, size),
        painter: painter,
      ),
    );
  }
}

/// Flickering Diwali diya with gentle pulsing warm flame glow (60fps GPU repaint).
class _AnimatedDiyaArtwork extends StatefulWidget {
  final double size;

  const _AnimatedDiyaArtwork({required this.size});

  @override
  State<_AnimatedDiyaArtwork> createState() => _AnimatedDiyaArtworkState();
}

class _AnimatedDiyaArtworkState extends State<_AnimatedDiyaArtwork>
    with SingleTickerProviderStateMixin {
  late final AnimationController _flicker;

  @override
  void initState() {
    super.initState();
    _flicker = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _flicker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        size: Size(widget.size, widget.size),
        painter: _DiwaliDiyaPainter(flicker: _flicker),
      ),
    );
  }
}

/// Dual colorful diamond kites, bow tail, and wooden spool (charkhi).
class _MakarSankrantiPainter extends CustomPainter {
  const _MakarSankrantiPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Soft warm sun glow behind kites
    canvas.drawCircle(
      Offset(w * 0.58, h * 0.36),
      w * 0.34,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFDE68A).withValues(alpha: 0.45),
            const Color(0xFFFDE68A).withValues(alpha: 0.0),
          ],
        ).createShader(
          Rect.fromCircle(center: Offset(w * 0.58, h * 0.36), radius: w * 0.34),
        ),
    );

    // Secondary small teal/yellow kite in background
    final smallKite = Path()
      ..moveTo(w * 0.24, h * 0.14)
      ..lineTo(w * 0.39, h * 0.27)
      ..lineTo(w * 0.22, h * 0.42)
      ..lineTo(w * 0.10, h * 0.26)
      ..close();
    canvas.drawPath(smallKite, Paint()..color = const Color(0xFF14B8A6));
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.24, h * 0.14)
        ..lineTo(w * 0.39, h * 0.27)
        ..lineTo(w * 0.22, h * 0.42)
        ..close(),
      Paint()..color = const Color(0xFFFACC15),
    );

    // String from spool to main kite
    final stringPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.9)
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.52, h * 0.64)
        ..quadraticBezierTo(w * 0.36, h * 0.72, w * 0.24, h * 0.84),
      stringPaint,
    );

    // Main kite shadow
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.60, h * 0.10)
        ..lineTo(w * 0.90, h * 0.35)
        ..lineTo(w * 0.54, h * 0.64)
        ..lineTo(w * 0.32, h * 0.36)
        ..close(),
      Paint()..color = Colors.black.withValues(alpha: 0.12),
    );

    // Main diamond kite left & right shaded halves
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.58, h * 0.08)
        ..lineTo(w * 0.52, h * 0.62)
        ..lineTo(w * 0.30, h * 0.34)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFB7185), Color(0xFFE11D48)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(w * 0.3, h * 0.08, w * 0.3, h * 0.55)),
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.58, h * 0.08)
        ..lineTo(w * 0.88, h * 0.33)
        ..lineTo(w * 0.52, h * 0.62)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFDE047), Color(0xFFF97316)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(w * 0.52, h * 0.08, w * 0.36, h * 0.55)),
    );

    // Cross spars
    final sparPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.85)
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;
    canvas.drawLine(Offset(w * 0.58, h * 0.08), Offset(w * 0.52, h * 0.62), sparPaint);
    canvas.drawArc(
      Rect.fromLTWH(w * 0.30, h * 0.28, w * 0.58, h * 0.24),
      math.pi * 1.05,
      math.pi * 0.88,
      false,
      sparPaint,
    );

    // Kite tail triangle
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.52, h * 0.62)
        ..lineTo(w * 0.44, h * 0.74)
        ..lineTo(w * 0.58, h * 0.75)
        ..close(),
      Paint()..color = const Color(0xFFFB7185),
    );

    // Wooden spool (charkhi)
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(w * 0.22, h * 0.84), width: w * 0.24, height: h * 0.14),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFFFEF3C7),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(w * 0.22, h * 0.84), width: w * 0.16, height: h * 0.14),
        const Radius.circular(2),
      ),
      Paint()..color = const Color(0xFFF43F5E),
    );
    canvas.drawCircle(
      Offset(w * 0.11, h * 0.84),
      w * 0.045,
      Paint()..color = const Color(0xFFB45309),
    );
    canvas.drawCircle(
      Offset(w * 0.33, h * 0.84),
      w * 0.045,
      Paint()..color = const Color(0xFFB45309),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Golden festive starburst, swirling ribbons & champagne sparkle glow.
class _NewYearBurstPainter extends CustomPainter {
  const _NewYearBurstPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w * 0.54, h * 0.48);

    // Warm radiant glow
    canvas.drawCircle(
      center,
      w * 0.40,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFDE68A).withValues(alpha: 0.42),
            const Color(0xFFFDE68A).withValues(alpha: 0.0),
          ],
        ).createShader(Rect.fromCircle(center: center, radius: w * 0.40)),
    );

    // Layered fireworks rays
    for (int i = 0; i < 12; i++) {
      final angle = (i * math.pi * 2) / 12;
      final isLong = i.isEven;
      final inner = w * (isLong ? 0.10 : 0.14);
      final outer = w * (isLong ? 0.36 : 0.26);
      canvas.drawLine(
        Offset(center.dx + math.cos(angle) * inner, center.dy + math.sin(angle) * inner),
        Offset(center.dx + math.cos(angle) * outer, center.dy + math.sin(angle) * outer),
        Paint()
          ..color = isLong ? const Color(0xFFFDE047) : const Color(0xFF99F6E4)
          ..strokeWidth = isLong ? 3.0 : 2.0
          ..strokeCap = StrokeCap.round,
      );
    }

    // Center 4-point star
    _drawFourPointStar(canvas, center, w * 0.22, const Color(0xFFFFFBEB));
    _drawFourPointStar(canvas, Offset(w * 0.20, h * 0.24), w * 0.10, const Color(0xFFFBBF24));
    _drawFourPointStar(canvas, Offset(w * 0.84, h * 0.22), w * 0.08, const Color(0xFFFB7185));

    // Confetti dots
    final confetti = [
      (Offset(w * 0.22, h * 0.76), const Color(0xFFFB7185), 4.0),
      (Offset(w * 0.82, h * 0.74), const Color(0xFFFDE047), 4.5),
      (Offset(w * 0.34, h * 0.16), const Color(0xFF5EEAD4), 3.2),
      (Offset(w * 0.74, h * 0.84), const Color(0xFF5EEAD4), 3.0),
    ];
    for (final dot in confetti) {
      canvas.drawCircle(dot.$1, dot.$3, Paint()..color = dot.$2);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Lush layered pine tree with gold star, ornaments, and gift box.
class _ChristmasTreePainter extends CustomPainter {
  const _ChristmasTreePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Trunk
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(w * 0.50, h * 0.84), width: w * 0.14, height: h * 0.14),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF92400E),
    );

    // Three shaded pine tiers
    final treePaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFF34D399), Color(0xFF065F46)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(w * 0.15, h * 0.18, w * 0.7, h * 0.65));

    for (final tier in [
      (topY: 0.44, botY: 0.78, halfW: 0.36),
      (topY: 0.30, botY: 0.60, halfW: 0.29),
      (topY: 0.18, botY: 0.44, halfW: 0.21),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(w * 0.50, h * tier.topY)
          ..lineTo(w * (0.50 + tier.halfW), h * tier.botY)
          ..quadraticBezierTo(w * 0.50, h * (tier.botY + 0.04), w * (0.50 - tier.halfW), h * tier.botY)
          ..close(),
        treePaint,
      );
    }

    // Gold topper star
    _drawFourPointStar(canvas, Offset(w * 0.50, h * 0.14), w * 0.11, const Color(0xFFFDE047));

    // Glossy ornaments
    for (final orb in [
      (Offset(w * 0.42, h * 0.42), const Color(0xFFFB7185), 4.2),
      (Offset(w * 0.58, h * 0.52), const Color(0xFFFDE047), 4.5),
      (Offset(w * 0.36, h * 0.66), const Color(0xFF38BDF8), 4.2),
      (Offset(w * 0.62, h * 0.70), const Color(0xFFFB7185), 4.6),
    ]) {
      canvas.drawCircle(orb.$1, orb.$3, Paint()..color = orb.$2);
      canvas.drawCircle(
        Offset(orb.$1.dx - 1.2, orb.$1.dy - 1.2),
        orb.$3 * 0.32,
        Paint()..color = Colors.white.withValues(alpha: 0.8),
      );
    }

    // Wrapped gift box bottom-right
    final giftRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.64, h * 0.72, w * 0.22, h * 0.18),
      const Radius.circular(3),
    );
    canvas.drawRRect(giftRect, Paint()..color = const Color(0xFFF43F5E));
    canvas.drawRect(
      Rect.fromLTWH(w * 0.73, h * 0.72, w * 0.04, h * 0.18),
      Paint()..color = const Color(0xFFFDE047),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Glowing terracotta diya lamp with animated flickering flame & sparkle halo.
class _DiwaliDiyaPainter extends CustomPainter {
  final Animation<double> flicker;

  _DiwaliDiyaPainter({required this.flicker}) : super(repaint: flicker);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final pulse = 0.88 + (flicker.value * 0.24);
    final sway = (flicker.value - 0.5) * 3.0;
    final flameCenter = Offset(w * 0.50 + sway * 0.4, h * 0.38);

    // Radiant pulsing halo around flame
    canvas.drawCircle(
      flameCenter,
      w * 0.38 * pulse,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFDE047).withValues(alpha: 0.58 * pulse.clamp(0.7, 1.0)),
            const Color(0xFFF59E0B).withValues(alpha: 0.16),
            const Color(0xFFF59E0B).withValues(alpha: 0.0),
          ],
        ).createShader(
          Rect.fromCircle(center: flameCenter, radius: w * 0.38 * pulse),
        ),
    );

    // Outer orange flickering flame
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.50 + sway, h * (0.16 - (flicker.value * 0.03)))
        ..quadraticBezierTo(w * 0.68, h * 0.40, w * 0.50, h * 0.56)
        ..quadraticBezierTo(w * 0.32, h * 0.40, w * 0.50 + sway, h * (0.16 - (flicker.value * 0.03)))
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFDE047), Color(0xFFF97316)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(w * 0.32, h * 0.14, w * 0.36, h * 0.42)),
    );

    // Inner bright flame core
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.50 + sway * 0.5, h * 0.30)
        ..quadraticBezierTo(w * 0.58, h * 0.44, w * 0.50, h * 0.53)
        ..quadraticBezierTo(w * 0.42, h * 0.44, w * 0.50 + sway * 0.5, h * 0.30)
        ..close(),
      Paint()..color = const Color(0xFFFFFBEB),
    );

    // Terracotta diya bowl
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.14, h * 0.56)
        ..quadraticBezierTo(w * 0.50, h * 0.64, w * 0.86, h * 0.56)
        ..quadraticBezierTo(w * 0.78, h * 0.86, w * 0.50, h * 0.86)
        ..quadraticBezierTo(w * 0.22, h * 0.86, w * 0.14, h * 0.56)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFD97706), Color(0xFF9A3412)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(w * 0.14, h * 0.56, w * 0.72, h * 0.30)),
    );

    // Gold decorative rim
    canvas.drawOval(
      Rect.fromCenter(center: Offset(w * 0.50, h * 0.57), width: w * 0.70, height: h * 0.10),
      Paint()..color = const Color(0xFFFDE68A),
    );
    _drawFourPointStar(canvas, Offset(w * 0.20, h * 0.28), w * 0.08 * pulse, const Color(0xFFFDE047));
    _drawFourPointStar(canvas, Offset(w * 0.82, h * 0.24), w * 0.09 * pulse, const Color(0xFFFFFBEB));
  }

  @override
  bool shouldRepaint(covariant _DiwaliDiyaPainter oldDelegate) => false;
}

/// Vibrant gulal color clouds & floating festive splashes for Holi.
class _HoliSplashPainter extends CustomPainter {
  const _HoliSplashPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final clouds = [
      (Offset(w * 0.36, h * 0.42), w * 0.24, const Color(0xFFFDE047)),
      (Offset(w * 0.66, h * 0.38), w * 0.22, const Color(0xFF5EEAD4)),
      (Offset(w * 0.52, h * 0.62), w * 0.24, const Color(0xFFF9A8D4)),
    ];
    for (final c in clouds) {
      canvas.drawCircle(c.$1, c.$2, Paint()..color = c.$3.withValues(alpha: 0.92));
    }

    // Center bright sparkle
    _drawFourPointStar(canvas, Offset(w * 0.52, h * 0.44), w * 0.14, Colors.white);

    // Floating splash droplets
    for (final d in [
      (Offset(w * 0.16, h * 0.24), 4.5, const Color(0xFF5EEAD4)),
      (Offset(w * 0.84, h * 0.22), 5.0, const Color(0xFFFDE047)),
      (Offset(w * 0.22, h * 0.78), 4.2, const Color(0xFFFFFBEB)),
      (Offset(w * 0.84, h * 0.76), 4.5, const Color(0xFFF472B6)),
    ]) {
      canvas.drawCircle(d.$1, d.$2, Paint()..color = d.$3);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Sleek home-shield emblem for the Default theme.
class _DefaultHomeEmblemPainter extends CustomPainter {
  const _DefaultHomeEmblemPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawCircle(
      Offset(w * 0.52, h * 0.50),
      w * 0.38,
      Paint()..color = Colors.white.withValues(alpha: 0.16),
    );

    // Cozy modern roof + home body
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.52, h * 0.20)
        ..lineTo(w * 0.82, h * 0.46)
        ..lineTo(w * 0.74, h * 0.46)
        ..lineTo(w * 0.74, h * 0.78)
        ..lineTo(w * 0.30, h * 0.78)
        ..lineTo(w * 0.30, h * 0.46)
        ..lineTo(w * 0.22, h * 0.46)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          colors: [Colors.white, Color(0xFFCCFBF1)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(w * 0.22, h * 0.20, w * 0.60, h * 0.58)),
    );

    // Warm arched door
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(w * 0.45, h * 0.54, w * 0.14, h * 0.24),
        topLeft: const Radius.circular(8),
        topRight: const Radius.circular(8),
      ),
      Paint()..color = const Color(0xFF0F766E),
    );

    _drawFourPointStar(canvas, Offset(w * 0.80, h * 0.22), w * 0.10, const Color(0xFFFDE047));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

void _drawFourPointStar(Canvas canvas, Offset center, double radius, Color color) {
  final path = Path();
  for (int i = 0; i < 8; i++) {
    final r = i.isEven ? radius : radius * 0.34;
    final angle = (i * math.pi / 4) - (math.pi / 2);
    final pt = Offset(center.dx + math.cos(angle) * r, center.dy + math.sin(angle) * r);
    if (i == 0) {
      path.moveTo(pt.dx, pt.dy);
    } else {
      path.lineTo(pt.dx, pt.dy);
    }
  }
  path.close();
  canvas.drawPath(path, Paint()..color = color);
}
