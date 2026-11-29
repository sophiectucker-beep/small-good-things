import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/life_type.dart';
import '../theme/app_tokens.dart';

class PixelGarden extends StatefulWidget {
  const PixelGarden({
    super.key,
    required this.stage,
    required this.type,
    required this.auraVisible,
    required this.neglected,
    required this.severelyNeglected,
  });

  final int stage;
  final LifeType type;
  final bool auraVisible;
  final bool neglected;
  final bool severelyNeglected;

  @override
  State<PixelGarden> createState() => _PixelGardenState();
}

class _PixelGardenState extends State<PixelGarden>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) => CustomPaint(
          painter: _PixelGardenPainter(
            stage: widget.stage,
            type: widget.type,
            auraVisible: widget.auraVisible,
            neglected: widget.neglected,
            severelyNeglected: widget.severelyNeglected,
            progress: _controller.value,
          ),
          child: const SizedBox(width: 330, height: 310),
        ),
      ),
    );
  }
}

class _PixelGardenPainter extends CustomPainter {
  const _PixelGardenPainter({
    required this.stage,
    required this.type,
    required this.auraVisible,
    required this.neglected,
    required this.severelyNeglected,
    required this.progress,
  });

  final int stage;
  final LifeType type;
  final bool auraVisible;
  final bool neglected;
  final bool severelyNeglected;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final pixel = size.width / 96;
    canvas.translate((size.width - (48 * pixel)) / 2, -size.height * 0.24);
    final sway = math.sin(progress * math.pi * 2) * pixel;
    final flutter = math.sin(progress * math.pi * 4);
    final grass = severelyNeglected ? AppColors.fadedOlive : AppColors.moss;
    final leaves = severelyNeglected
        ? AppColors.wither
        : neglected
            ? AppColors.fadedOlive
            : AppColors.deepLeaf;
    final bloomColor = _bloomColor(type);

    const grassHighlight = Color(0xFFA8C891);
    const grassMid = Color(0xFF83A873);
    const grassShadow = Color(0xFF5B865A);
    _grassBed(canvas, pixel, grassMid, grassShadow);

    if (auraVisible && !neglected) {
      final glow = Paint()..color = AppColors.glow.withValues(alpha: 0.22);
      canvas.drawCircle(
          Offset(24 * pixel, size.height * 0.53), pixel * 12, glow);
      canvas.drawCircle(
          Offset(24 * pixel, size.height * 0.53), pixel * 8, glow);
    }

    for (final tuft in <(double, double, double, Color)>[
      (-2, 38, 1.5, grassHighlight),
      (3, 38.5, 1.1, grass),
      (7, 38, 1.9, grassHighlight),
      (12, 38.5, 1.35, grass),
      (17, 38, 1.7, grassHighlight),
      (20, 38.5, 1.1, grassShadow),
      (30, 38.5, 1.4, grassHighlight),
      (35, 38, 1.8, grass),
      (41, 38.5, 1.4, grassHighlight),
      (45, 38, 1.6, grassShadow),
      (49, 38, 1.9, grassHighlight),
    ]) {
      _grass(
        canvas,
        tuft.$1,
        tuft.$2,
        tuft.$3,
        pixel,
        tuft.$4,
        sway * 0.25,
      );
    }

    for (final accent in <(double, double)>[
      (-3, 39),
      (5, 39.5),
      (10, 40),
      (15, 39.5),
      (32, 39.5),
      (38, 40),
      (52, 39),
    ]) {
      _rect(canvas, accent.$1, accent.$2, 1.2, 0.45, pixel, grassHighlight);
    }

    _plant(canvas, pixel, sway, leaves, bloomColor);

    if (stage >= 3 && !severelyNeglected) {
      _butterfly(canvas, 11, 15, pixel, flutter, AppColors.butter);
      _butterfly(canvas, 37, 19, pixel, -flutter, AppColors.petalRose);
    }
    if (stage >= 3 && !neglected) {
      _petal(canvas, 15 + progress * 6, 21 + progress * 3, pixel,
          AppColors.petalPink);
      _petal(canvas, 33 - progress * 5, 24 + progress * 2, pixel,
          AppColors.petalRose);
    }
  }

  void _plant(
    Canvas canvas,
    double p,
    double sway,
    Color leafColor,
    Color bloomColor,
  ) {
    final stemX = 24 + (sway / p);
    if (stage == 0) {
      _seed(canvas, stemX, 31, p, bloomColor, cracked: false);
      return;
    }

    if (stage == 1) {
      _seed(canvas, stemX, 32, p, bloomColor, cracked: true);
      _rect(canvas, stemX + 1, 29, 1, 4, p, leafColor);
      _rect(canvas, stemX + 2, 28, 1, 1, p, leafColor);
      _rect(canvas, stemX + 3, 27, 1, 1, p, leafColor);
      _rect(canvas, stemX + 3, 26, 2, 1, p, leafColor);
      return;
    }

    final stemHeight = switch (stage) {
      2 => 13.0,
      3 => 17.0,
      _ => 19.0,
    };
    _rect(canvas, stemX, 39 - stemHeight, 1, stemHeight, p, AppColors.bark);

    _leaf(canvas, stemX - 4, 34 - stemHeight * 0.35, p, -1, leafColor);
    _leaf(canvas, stemX + 1, 36 - stemHeight * 0.48, p, 1, leafColor);
    if (stage >= 2) {
      _leaf(canvas, stemX - 5, 35 - stemHeight * 0.68, p, -1, leafColor);
      _leaf(canvas, stemX + 1, 33 - stemHeight * 0.76, p, 1, leafColor);
    }
    if (stage >= 3) {
      _flower(canvas, stemX, 39 - stemHeight - 2, p, bloomColor);
    } else {
      _bud(canvas, stemX, 39 - stemHeight - 2, p, bloomColor);
    }
  }

  void _seed(
    Canvas canvas,
    double x,
    double y,
    double p,
    Color bloomColor, {
    required bool cracked,
  }) {
    const outline = Color(0xFF5B4635);
    _rect(canvas, x, y, 1, 1, p, outline);
    _rect(canvas, x - 1, y + 1, 3, 1, p, outline);
    _rect(canvas, x - 2, y + 2, 5, 3, p, outline);
    _rect(canvas, x - 1, y + 5, 3, 1, p, outline);
    _rect(canvas, x, y + 6, 1, 1, p, outline);
    _rect(canvas, x - 0.5, y + 0.5, 2, 1, p, const Color(0xFF9B6A45));
    _rect(canvas, x - 1.5, y + 2, 4, 3, p, AppColors.bark);
    _rect(canvas, x - 0.5, y + 5, 2, 0.5, p, AppColors.bark);
    _rect(canvas, x - 0.1, y + 2.2, 0.75, 0.75, p, bloomColor);
    _rect(
      canvas,
      x + 1.05,
      y + 4.05,
      0.65,
      0.65,
      p,
      bloomColor.withValues(alpha: 0.8),
    );
    if (cracked) {
      _rect(canvas, x - 0.1, y + 1.1, 0.5, 1.3, p, AppColors.paper);
      _rect(canvas, x + 1.1, y + 4.1, 0.55, 0.55, p, AppColors.paper);
    }
  }

  void _bud(Canvas canvas, double x, double y, double p, Color bloomColor) {
    _rect(canvas, x - 2, y + 1, 1, 2, p, AppColors.ink);
    _rect(canvas, x - 1, y, 3, 4, p, AppColors.ink);
    _rect(canvas, x - 1, y + 1, 3, 2, p, bloomColor);
    _rect(canvas, x, y - 1, 1, 1, p, bloomColor);
  }

  void _flower(
    Canvas canvas,
    double x,
    double y,
    double p,
    Color bloomColor,
  ) {
    final petal = severelyNeglected
        ? AppColors.wither
        : neglected
            ? AppColors.fadedOlive
            : bloomColor;
    _rect(canvas, x - 3, y - 2, 2, 5, p, AppColors.ink);
    _rect(canvas, x + 2, y - 2, 2, 5, p, AppColors.ink);
    _rect(canvas, x - 1, y - 4, 3, 2, p, AppColors.ink);
    _rect(canvas, x - 1, y + 3, 3, 2, p, AppColors.ink);
    _rect(canvas, x - 3, y - 1, 2, 3, p, petal);
    _rect(canvas, x + 2, y - 1, 2, 3, p, petal);
    _rect(canvas, x - 1, y - 3, 3, 2, p, petal);
    _rect(canvas, x - 1, y + 2, 3, 2, p, petal);
    _rect(canvas, x - 1, y, 3, 3, p, AppColors.butter);
  }

  Color _bloomColor(LifeType type) {
    return switch (type) {
      LifeType.flower => const Color(0xFF5279C7),
      LifeType.tulip => const Color(0xFFD85158),
      LifeType.dandelion => const Color(0xFFF0B94B),
      LifeType.cherryBlossomTree => AppColors.petalPink,
      LifeType.butterfly => AppColors.petalRose,
      _ => AppColors.petalPink,
    };
  }

  void _butterfly(
      Canvas canvas, double x, double y, double p, double flap, Color color) {
    final wing = flap > 0 ? 2.0 : 1.0;
    _rect(canvas, x - wing, y, 1, 2, p, color);
    _rect(canvas, x + 1, y - wing + 1, 1, 2, p, color);
    _rect(canvas, x, y + 1, 1, 2, p, AppColors.ink);
  }

  void _petal(Canvas canvas, double x, double y, double p, Color color) {
    _rect(canvas, x, y, 2, 1, p, color.withValues(alpha: 0.84));
  }

  void _leaf(
      Canvas canvas, double x, double y, double p, int direction, Color color) {
    _rect(canvas, x, y, 3, 1, p, color);
    _rect(canvas, x + direction, y - 1, 2, 1, p, color);
  }

  void _grass(
    Canvas canvas,
    double x,
    double y,
    double height,
    double p,
    Color color,
    double sway,
  ) {
    _rect(canvas, x, y - height, 0.5, height, p, color);
    _rect(canvas, x + 0.45 + (sway / p), y - height * 0.58, 0.5, height * 0.58,
        p, color);
    _rect(canvas, x - 0.4, y - height * 0.34, 0.45, height * 0.34, p, color);
  }

  void _grassBed(
    Canvas canvas,
    double p,
    Color mid,
    Color shadow,
  ) {
    final midPaint = Paint()
      ..color = mid
      ..isAntiAlias = false;
    final shadowPaint = Paint()
      ..color = shadow
      ..isAntiAlias = false;
    final midPath = Path()
      ..moveTo(-8 * p, 41.5 * p)
      ..lineTo(56 * p, 41.5 * p)
      ..lineTo(56 * p, 39.2 * p)
      ..lineTo(52 * p, 39.2 * p)
      ..lineTo(52 * p, 38.4 * p)
      ..lineTo(45 * p, 38.4 * p)
      ..lineTo(45 * p, 37.7 * p)
      ..lineTo(37 * p, 37.7 * p)
      ..lineTo(37 * p, 38.2 * p)
      ..lineTo(29 * p, 38.2 * p)
      ..lineTo(29 * p, 37.4 * p)
      ..lineTo(20 * p, 37.4 * p)
      ..lineTo(20 * p, 38.1 * p)
      ..lineTo(11 * p, 38.1 * p)
      ..lineTo(11 * p, 37.6 * p)
      ..lineTo(3 * p, 37.6 * p)
      ..lineTo(3 * p, 38.4 * p)
      ..lineTo(-4 * p, 38.4 * p)
      ..lineTo(-4 * p, 39.1 * p)
      ..lineTo(-8 * p, 39.1 * p)
      ..close();
    final shadowPath = Path()
      ..moveTo(-8 * p, 41.5 * p)
      ..lineTo(56 * p, 41.5 * p)
      ..lineTo(56 * p, 40.2 * p)
      ..lineTo(48 * p, 40.2 * p)
      ..lineTo(48 * p, 40.7 * p)
      ..lineTo(34 * p, 40.7 * p)
      ..lineTo(34 * p, 40.3 * p)
      ..lineTo(18 * p, 40.3 * p)
      ..lineTo(18 * p, 40.8 * p)
      ..lineTo(2 * p, 40.8 * p)
      ..lineTo(2 * p, 40.3 * p)
      ..lineTo(-8 * p, 40.3 * p)
      ..close();
    canvas.drawPath(midPath, midPaint);
    canvas.drawPath(shadowPath, shadowPaint);
  }

  void _rect(Canvas canvas, double x, double y, double width, double height,
      double p, Color color) {
    canvas.drawRect(Rect.fromLTWH(x * p, y * p, width * p, height * p),
        Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _PixelGardenPainter oldDelegate) {
    return oldDelegate.stage != stage ||
        oldDelegate.auraVisible != auraVisible ||
        oldDelegate.neglected != neglected ||
        oldDelegate.severelyNeglected != severelyNeglected ||
        oldDelegate.progress != progress;
  }
}
