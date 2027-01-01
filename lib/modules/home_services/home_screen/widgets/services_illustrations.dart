import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Centralized, GPU-cached rich vector illustration library for the Services
/// Bento Grid and the 4x2 "Our Services" grid.
///
/// Every illustration uses multi-stop gradients, layered 3D-style shapes, and
/// crisp highlights with true alpha transparency (zero flat single-line icons
/// or emoji boxes). All widgets are wrapped in [RepaintBoundary] for 60/120fps
/// scrolling.
enum ServiceIllustrationType {
  // 5 Bento Grid visuals
  bentoHomeCleaning,
  bentoTopServices,
  bentoFlatDeals,
  bentoCarBike,
  bentoAcRepair,

  // 8 "Our Services" grid visuals
  washroomCleaning,
  tankCleaning,
  kitchenCleaning,
  sofaCleaning,
  pestControl,
  acService,
  plumbing,
  carWash,
}

class ServiceIllustration extends StatelessWidget {
  final ServiceIllustrationType type;
  final double size;

  const ServiceIllustration({
    super.key,
    required this.type,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final CustomPainter painter = switch (type) {
      ServiceIllustrationType.bentoHomeCleaning => const _HomeCleaningPainter(),
      ServiceIllustrationType.bentoTopServices => const _AwardRibbonPainter(),
      ServiceIllustrationType.bentoFlatDeals => const _DiscountTagPainter(),
      ServiceIllustrationType.bentoCarBike => const _CarWashPainter(accent: Color(0xFF0284C7)),
      ServiceIllustrationType.bentoAcRepair => const _AcUnitPainter(),
      ServiceIllustrationType.washroomCleaning => const _WashroomPainter(),
      ServiceIllustrationType.tankCleaning => const _TankPainter(),
      ServiceIllustrationType.kitchenCleaning => const _KitchenPainter(),
      ServiceIllustrationType.sofaCleaning => const _SofaPainter(),
      ServiceIllustrationType.pestControl => const _PestControlPainter(),
      ServiceIllustrationType.acService => const _AcUnitPainter(),
      ServiceIllustrationType.plumbing => const _PlumbingPainter(),
      ServiceIllustrationType.carWash => const _CarWashPainter(accent: Color(0xFFEC4899)),
    };

    return RepaintBoundary(
      child: CustomPaint(
        size: Size(size, size),
        painter: painter,
      ),
    );
  }
}

/// Sparkling modern home + bucket + foam bubbles (Left Bento Tall Card).
class _HomeCleaningPainter extends CustomPainter {
  const _HomeCleaningPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Soft rose halo behind
    canvas.drawCircle(
      Offset(w * 0.56, h * 0.56),
      w * 0.40,
      Paint()..color = const Color(0xFFFFE4E6),
    );

    // Home body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.24, h * 0.36, w * 0.54, h * 0.44),
        const Radius.circular(8),
      ),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFFFFFF), Color(0xFFF1F5F9)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(w * 0.24, h * 0.36, w * 0.54, h * 0.44)),
    );

    // Coral pitched roof
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.51, h * 0.14)
        ..lineTo(w * 0.88, h * 0.44)
        ..lineTo(w * 0.14, h * 0.44)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFB7185), Color(0xFFE11D48)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Rect.fromLTWH(w * 0.14, h * 0.14, w * 0.74, h * 0.30)),
    );

    // Bright window
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.40, h * 0.50, w * 0.22, h * 0.18),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF38BDF8),
    );

    // Small teal spray bottle overlapping right corner
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.66, h * 0.54, w * 0.20, h * 0.32),
        const Radius.circular(5),
      ),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF2DD4BF), Color(0xFF0F766E)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(w * 0.66, h * 0.54, w * 0.20, h * 0.32)),
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.71, h * 0.46, w * 0.10, h * 0.09),
      Paint()..color = const Color(0xFF0F172A),
    );

    // Soap bubbles + golden shine stars
    canvas.drawCircle(Offset(w * 0.20, h * 0.74), w * 0.08, Paint()..color = const Color(0xFFBAE6FD));
    canvas.drawCircle(Offset(w * 0.30, h * 0.82), w * 0.055, Paint()..color = const Color(0xFF7DD3FC));
    _drawStar(canvas, Offset(w * 0.22, h * 0.24), w * 0.10, const Color(0xFFFBBF24));
    _drawStar(canvas, Offset(w * 0.84, h * 0.26), w * 0.08, const Color(0xFFF59E0B));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Verified glossy teal/gold award rosette ribbon.
class _AwardRibbonPainter extends CustomPainter {
  const _AwardRibbonPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Two hanging ribbons
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.36, h * 0.56)
        ..lineTo(w * 0.22, h * 0.90)
        ..lineTo(w * 0.36, h * 0.82)
        ..lineTo(w * 0.46, h * 0.90)
        ..lineTo(w * 0.48, h * 0.56)
        ..close(),
      Paint()..color = const Color(0xFF0D9488),
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.52, h * 0.56)
        ..lineTo(w * 0.54, h * 0.90)
        ..lineTo(w * 0.64, h * 0.82)
        ..lineTo(w * 0.78, h * 0.90)
        ..lineTo(w * 0.64, h * 0.56)
        ..close(),
      Paint()..color = const Color(0xFF0F766E),
    );

    // Outer gold scalloped medal
    final center = Offset(w * 0.50, h * 0.40);
    canvas.drawCircle(
      center,
      w * 0.30,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFFFDE047), Color(0xFFF59E0B)],
        ).createShader(Rect.fromCircle(center: center, radius: w * 0.30)),
    );
    canvas.drawCircle(center, w * 0.21, Paint()..color = const Color(0xFF0F766E));

    // White checkmark
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.40, h * 0.41)
        ..lineTo(w * 0.47, h * 0.48)
        ..lineTo(w * 0.62, h * 0.33),
      Paint()
        ..color = Colors.white
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Tilted glossy coral `%` discount tag.
class _DiscountTagPainter extends CustomPainter {
  const _DiscountTagPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.save();
    canvas.translate(w * 0.50, h * 0.50);
    canvas.rotate(-0.22);
    canvas.translate(-w * 0.50, -h * 0.50);

    final tagPath = Path()
      ..moveTo(w * 0.16, h * 0.26)
      ..lineTo(w * 0.58, h * 0.18)
      ..lineTo(w * 0.88, h * 0.48)
      ..lineTo(w * 0.52, h * 0.86)
      ..lineTo(w * 0.16, h * 0.56)
      ..close();
    canvas.drawPath(
      tagPath,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFB7185), Color(0xFFE11D48)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(Rect.fromLTWH(w * 0.16, h * 0.18, w * 0.72, h * 0.68)),
    );

    // Tag punch hole
    canvas.drawCircle(Offset(w * 0.28, h * 0.38), w * 0.06, Paint()..color = Colors.white);

    // White % sign
    final pctPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(w * 0.44, h * 0.64), Offset(w * 0.66, h * 0.40), pctPaint);
    canvas.drawCircle(Offset(w * 0.46, h * 0.44), w * 0.06, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(w * 0.64, h * 0.60), w * 0.06, Paint()..color = Colors.white);

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Sleek hatchback car with foamy soap bubbles and shine sparkles.
class _CarWashPainter extends CustomPainter {
  final Color accent;
  const _CarWashPainter({required this.accent});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final lightAccent = Color.lerp(accent, Colors.white, 0.36)!;

    // Car cabin roof
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.22, h * 0.52)
        ..lineTo(w * 0.34, h * 0.30)
        ..lineTo(w * 0.68, h * 0.30)
        ..lineTo(w * 0.80, h * 0.52)
        ..close(),
      Paint()..color = lightAccent,
    );

    // Window cutout
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.28, h * 0.50)
        ..lineTo(w * 0.37, h * 0.35)
        ..lineTo(w * 0.65, h * 0.35)
        ..lineTo(w * 0.74, h * 0.50)
        ..close(),
      Paint()..color = const Color(0xFFE0F2FE),
    );

    // Lower body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.12, h * 0.48, w * 0.76, h * 0.26),
        const Radius.circular(10),
      ),
      Paint()
        ..shader = LinearGradient(
          colors: [lightAccent, accent],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(w * 0.12, h * 0.48, w * 0.76, h * 0.26)),
    );

    // Wheels
    for (final cx in [w * 0.28, w * 0.72]) {
      canvas.drawCircle(Offset(cx, h * 0.74), w * 0.10, Paint()..color = const Color(0xFF0F172A));
      canvas.drawCircle(Offset(cx, h * 0.74), w * 0.045, Paint()..color = const Color(0xFFCBD5E1));
    }

    // Soap suds bubbles & sparkle
    canvas.drawCircle(Offset(w * 0.18, h * 0.38), w * 0.08, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(w * 0.80, h * 0.36), w * 0.07, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(w * 0.72, h * 0.26), w * 0.055, Paint()..color = const Color(0xFFBAE6FD));
    _drawStar(canvas, Offset(w * 0.18, h * 0.20), w * 0.09, const Color(0xFFFBBF24));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Modern white split AC unit with green LED & cool wavy airflow ribbons.
class _AcUnitPainter extends CustomPainter {
  const _AcUnitPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Split AC white body
    final body = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.10, h * 0.20, w * 0.80, h * 0.34),
      const Radius.circular(8),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..shader = const LinearGradient(
          colors: [Colors.white, Color(0xFFE2E8F0)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(w * 0.10, h * 0.20, w * 0.80, h * 0.34)),
    );
    canvas.drawRRect(
      body,
      Paint()
        ..color = const Color(0xFF94A3B8).withValues(alpha: 0.45)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    // Louver vent
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.18, h * 0.42, w * 0.64, h * 0.06),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF334155),
    );

    // Status LED
    canvas.drawCircle(Offset(w * 0.78, h * 0.31), 2.8, Paint()..color = const Color(0xFF10B981));

    // Cool blue airflow waves
    final wavePaint = Paint()
      ..color = const Color(0xFF38BDF8)
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (final xFrac in [0.30, 0.50, 0.70]) {
      canvas.drawPath(
        Path()
          ..moveTo(w * xFrac, h * 0.58)
          ..quadraticBezierTo(w * (xFrac - 0.06), h * 0.70, w * xFrac, h * 0.82),
        wavePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Bucket, tilted mop & spray bottle for Washroom Cleaning.
class _WashroomPainter extends CustomPainter {
  const _WashroomPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Mop handle
    canvas.drawLine(
      Offset(w * 0.66, h * 0.12),
      Offset(w * 0.48, h * 0.58),
      Paint()
        ..color = const Color(0xFF0369A1)
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round,
    );

    // Bucket body
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.18, h * 0.42)
        ..lineTo(w * 0.68, h * 0.42)
        ..lineTo(w * 0.60, h * 0.84)
        ..lineTo(w * 0.26, h * 0.84)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF38BDF8), Color(0xFF0284C7)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(w * 0.18, h * 0.42, w * 0.50, h * 0.42)),
    );
    // Bucket rim & foam
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.15, h * 0.37, w * 0.56, h * 0.08),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF0369A1),
    );
    canvas.drawCircle(Offset(w * 0.34, h * 0.36), w * 0.08, Paint()..color = Colors.white);
    canvas.drawCircle(Offset(w * 0.48, h * 0.35), w * 0.07, Paint()..color = const Color(0xFFE0F2FE));

    // Spray bottle beside bucket
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.66, h * 0.48, w * 0.20, h * 0.36),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFFFB7185),
    );
    canvas.drawRect(
      Rect.fromLTWH(w * 0.72, h * 0.40, w * 0.08, h * 0.09),
      Paint()..color = const Color(0xFF0F172A),
    );
    _drawStar(canvas, Offset(w * 0.24, h * 0.22), w * 0.09, const Color(0xFFFBBF24));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Overhead blue cylindrical water tank with ribs and water shimmer.
class _TankPainter extends CustomPainter {
  const _TankPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Lid
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(w * 0.50, h * 0.19), width: w * 0.30, height: h * 0.10),
        const Radius.circular(4),
      ),
      Paint()..color = const Color(0xFF0F766E),
    );

    // Tank cylinder
    final tankRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.20, h * 0.22, w * 0.60, h * 0.62),
      const Radius.circular(12),
    );
    canvas.drawRRect(
      tankRect,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFF38BDF8), Color(0xFF0284C7), Color(0xFF0369A1)],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ).createShader(Rect.fromLTWH(w * 0.20, h * 0.22, w * 0.60, h * 0.62)),
    );

    // Horizontal structural ribs
    final ribPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.42)
      ..strokeWidth = 2.4;
    for (final yFrac in [0.38, 0.54, 0.70]) {
      canvas.drawLine(Offset(w * 0.22, h * yFrac), Offset(w * 0.78, h * yFrac), ribPaint);
    }

    // Water droplet badge
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.50, h * 0.40)
        ..quadraticBezierTo(w * 0.62, h * 0.56, w * 0.50, h * 0.64)
        ..quadraticBezierTo(w * 0.38, h * 0.56, w * 0.50, h * 0.40)
        ..close(),
      Paint()..color = Colors.white.withValues(alpha: 0.92),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Kitchen chimney hood, stove cooktop & sparkle cleaner.
class _KitchenPainter extends CustomPainter {
  const _KitchenPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Chimney shaft
    canvas.drawRect(
      Rect.fromLTWH(w * 0.40, h * 0.12, w * 0.20, h * 0.20),
      Paint()..color = const Color(0xFF94A3B8),
    );
    // Chimney hood trapezoid
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.38, h * 0.30)
        ..lineTo(w * 0.62, h * 0.30)
        ..lineTo(w * 0.84, h * 0.44)
        ..lineTo(w * 0.16, h * 0.44)
        ..close(),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFCBD5E1), Color(0xFF64748B)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(w * 0.16, h * 0.30, w * 0.68, h * 0.14)),
    );

    // Stove cooktop counter
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.14, h * 0.72, w * 0.72, h * 0.14),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFF334155),
    );

    // Glossy amber cooking pot
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.32, h * 0.56, w * 0.34, h * 0.18),
        const Radius.circular(6),
      ),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFBBF24), Color(0xFFD97706)],
        ).createShader(Rect.fromLTWH(w * 0.32, h * 0.56, w * 0.34, h * 0.18)),
    );
    _drawStar(canvas, Offset(w * 0.78, h * 0.56), w * 0.09, const Color(0xFFF59E0B));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Plush purple sofa with cushions & scrub sparkle.
class _SofaPainter extends CustomPainter {
  const _SofaPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Backrest
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.18, h * 0.30, w * 0.64, h * 0.34),
        const Radius.circular(10),
      ),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFA78BFA), Color(0xFF7C3AED)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(w * 0.18, h * 0.30, w * 0.64, h * 0.34)),
    );

    // Armrests
    for (final x in [0.10, 0.76]) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(w * x, h * 0.44, w * 0.14, h * 0.32),
          const Radius.circular(6),
        ),
        Paint()..color = const Color(0xFF6D28D9),
      );
    }

    // Seat cushions
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.22, h * 0.56, w * 0.56, h * 0.20),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFF8B5CF6),
    );
    canvas.drawLine(
      Offset(w * 0.50, h * 0.34),
      Offset(w * 0.50, h * 0.74),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.35)
        ..strokeWidth = 1.6,
    );

    // Wooden legs
    for (final x in [0.22, 0.72]) {
      canvas.drawRect(
        Rect.fromLTWH(w * x, h * 0.76, w * 0.06, h * 0.10),
        Paint()..color = const Color(0xFF92400E),
      );
    }

    _drawStar(canvas, Offset(w * 0.80, h * 0.22), w * 0.10, const Color(0xFFFBBF24));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Red/white trigger pest-spray bottle with fine mist dots.
class _PestControlPainter extends CustomPainter {
  const _PestControlPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Bottle body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.24, h * 0.40, w * 0.38, h * 0.46),
        const Radius.circular(9),
      ),
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFB7185), Color(0xFFDC2626)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromLTWH(w * 0.24, h * 0.40, w * 0.38, h * 0.46)),
    );
    // White label band
    canvas.drawRect(
      Rect.fromLTWH(w * 0.24, h * 0.54, w * 0.38, h * 0.18),
      Paint()..color = Colors.white,
    );
    // Bottle neck & nozzle head
    canvas.drawRect(
      Rect.fromLTWH(w * 0.36, h * 0.28, w * 0.14, h * 0.14),
      Paint()..color = const Color(0xFFE2E8F0),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.30, h * 0.18, w * 0.34, h * 0.12),
        const Radius.circular(5),
      ),
      Paint()..color = const Color(0xFF0F172A),
    );

    // Fine spray mist droplets
    for (final dot in [
      (Offset(w * 0.72, h * 0.22), 2.6),
      (Offset(w * 0.80, h * 0.16), 2.4),
      (Offset(w * 0.84, h * 0.28), 3.0),
      (Offset(w * 0.76, h * 0.32), 2.2),
    ]) {
      canvas.drawCircle(dot.$1, dot.$2, Paint()..color = const Color(0xFF38BDF8));
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Bent pipe + chrome adjustable wrench + water drop for Plumbing.
class _PlumbingPainter extends CustomPainter {
  const _PlumbingPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // L-shaped copper/teal pipe
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.16, h * 0.68)
        ..lineTo(w * 0.54, h * 0.68)
        ..quadraticBezierTo(w * 0.68, h * 0.68, w * 0.68, h * 0.54)
        ..lineTo(w * 0.68, h * 0.24),
      Paint()
        ..color = const Color(0xFF059669)
        ..strokeWidth = w * 0.16
        ..strokeCap = StrokeCap.butt
        ..style = PaintingStyle.stroke,
    );

    // Pipe collar flanges
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(w * 0.68, h * 0.24), width: w * 0.24, height: h * 0.08),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF047857),
    );

    // Chrome wrench diagonally overlaid
    canvas.save();
    canvas.translate(w * 0.42, h * 0.44);
    canvas.rotate(-0.65);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: w * 0.56, height: w * 0.11),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFFCBD5E1),
    );
    canvas.drawCircle(Offset(w * 0.26, 0), w * 0.11, Paint()..color = const Color(0xFF64748B));
    canvas.restore();

    // Water drop bottom-right
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.80, h * 0.64)
        ..quadraticBezierTo(w * 0.90, h * 0.78, w * 0.80, h * 0.86)
        ..quadraticBezierTo(w * 0.70, h * 0.78, w * 0.80, h * 0.64)
        ..close(),
      Paint()..color = const Color(0xFF38BDF8),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

void _drawStar(Canvas canvas, Offset center, double radius, Color color) {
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
