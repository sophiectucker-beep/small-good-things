import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/garden_state.dart';
import '../models/plant_type.dart';
import '../theme/app_tokens.dart';

class PlantIllustration extends StatefulWidget {
  const PlantIllustration({
    super.key,
    required this.gardenState,
    required this.now,
  });

  final GardenState gardenState;
  final DateTime now;

  @override
  State<PlantIllustration> createState() => _PlantIllustrationState();
}

class _PlantIllustrationState extends State<PlantIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isFlower = widget.gardenState.selectedPlant == PlantType.flower;
    final daysMissed = widget.gardenState.daysSinceLastCare(widget.now);
    final auraVisible = widget.gardenState.hasAura(widget.now) && daysMissed < 7;
    final neglected = daysMissed >= 7;
    final severelyNeglected = daysMissed >= 14;
    final stage = widget.gardenState.growthStageIndex;

    final leafColor = severelyNeglected
        ? AppColors.wither
        : neglected
            ? AppColors.fadedOlive
            : AppColors.moss;

    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        final sway = math.sin(_controller.value * math.pi * 2) * 0.045;
        final floatOffset = math.cos(_controller.value * math.pi * 2) * 4;

        return SizedBox(
          width: 340,
          height: 420,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              _SceneAtmosphere(
                isFlower: isFlower,
                animationValue: _controller.value,
              ),
              _BackdropHalo(
                auraVisible: auraVisible,
                animationValue: _controller.value,
                neglected: neglected,
              ),
              Positioned(
                bottom: 16,
                child: Container(
                  width: 204,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.bark.withValues(alpha: 0.09),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              Transform.translate(
                offset: Offset(0, floatOffset),
                child: Transform.rotate(
                  angle: neglected ? sway * 0.45 : sway,
                  child: isFlower
                      ? _FlowerPlant(
                          stage: stage,
                          leafColor: leafColor,
                          neglected: neglected,
                          severelyNeglected: severelyNeglected,
                        )
                      : _TreePlant(
                          stage: stage,
                          leafColor: leafColor,
                          neglected: neglected,
                          severelyNeglected: severelyNeglected,
                        ),
                ),
              ),
              if (neglected)
                _FallingBits(
                  animationValue: _controller.value,
                  color: leafColor.withValues(alpha: 0.72),
                  severe: severelyNeglected,
                ),
            ],
          ),
        );
      },
    );
  }
}

class _BackdropHalo extends StatelessWidget {
  const _BackdropHalo({
    required this.auraVisible,
    required this.animationValue,
    required this.neglected,
  });

  final bool auraVisible;
  final double animationValue;
  final bool neglected;

  @override
  Widget build(BuildContext context) {
    final pulse = 0.94 + (math.sin(animationValue * math.pi * 2) * 0.06);

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 500),
      opacity: auraVisible ? 1 : 0.35,
      child: Transform.scale(
        scale: auraVisible ? pulse : 1,
        child: Container(
          width: neglected ? 220 : 260,
          height: neglected ? 220 : 260,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: <Color>[
                if (auraVisible) const Color(0x66F8E3A6) else const Color(0x14BED7EB),
                if (auraVisible) const Color(0x22F8E3A6) else const Color(0x10BED7EB),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SceneAtmosphere extends StatelessWidget {
  const _SceneAtmosphere({
    required this.isFlower,
    required this.animationValue,
  });

  final bool isFlower;
  final double animationValue;

  @override
  Widget build(BuildContext context) {
    final drift = math.sin(animationValue * math.pi * 2) * 8;

    return Stack(
      children: <Widget>[
        Positioned(
          top: 34 + drift,
          left: 26,
          child: _CloudPuff(
            width: isFlower ? 74 : 92,
            opacity: 0.28,
          ),
        ),
        Positioned(
          top: 60 - drift * 0.4,
          right: 18,
          child: _CloudPuff(
            width: isFlower ? 58 : 76,
            opacity: 0.2,
          ),
        ),
        Positioned(
          bottom: 8,
          child: Container(
            width: 230,
            height: 58,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  (isFlower ? AppColors.butter : AppColors.moss)
                      .withValues(alpha: 0.12),
                  (isFlower ? AppColors.petalPink : AppColors.deepLeaf)
                      .withValues(alpha: 0.16),
                ],
              ),
              borderRadius: BorderRadius.circular(999),
            ),
          ),
        ),
      ],
    );
  }
}

class _CloudPuff extends StatelessWidget {
  const _CloudPuff({
    required this.width,
    required this.opacity,
  });

  final double width;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: width * 0.38,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          for (final bubble in <({double x, double y, double w, double h})>[
            (x: 0, y: 6, w: width * 0.55, h: width * 0.25),
            (x: -width * 0.18, y: 6, w: width * 0.34, h: width * 0.22),
            (x: width * 0.18, y: 8, w: width * 0.36, h: width * 0.2),
            (x: 0, y: -2, w: width * 0.32, h: width * 0.2),
          ])
            Transform.translate(
              offset: Offset(bubble.x, bubble.y),
              child: Container(
                width: bubble.w,
                height: bubble.h,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: opacity),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FlowerPlant extends StatelessWidget {
  const _FlowerPlant({
    required this.stage,
    required this.leafColor,
    required this.neglected,
    required this.severelyNeglected,
  });

  final int stage;
  final Color leafColor;
  final bool neglected;
  final bool severelyNeglected;

  @override
  Widget build(BuildContext context) {
    final isSeed = stage == 0;
    final isSprout = stage == 1;
    final isEstablished = stage == 3;
    final isMature = stage >= 4;
    final stemHeight = switch (stage) {
      0 => 44.0,
      1 => 126.0,
      2 => 152.0,
      3 => 176.0,
      4 => 194.0,
      _ => 210.0,
    };

    final bloomStage = severelyNeglected
        ? 0
        : neglected
            ? 1
            : switch (stage) {
                0 => 0,
                1 => 1,
                2 => 2,
                3 => 2,
                4 => 3,
                _ => 4,
              };

    final bloomColor = severelyNeglected
        ? AppColors.wither
        : neglected
            ? AppColors.fadedOlive
            : stage >= 4
                ? AppColors.petalRose
                : AppColors.petalPink;

    return SizedBox(
      width: 220,
      height: 360,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: <Widget>[
          if (isSeed)
            Positioned(
              bottom: 52,
              child: Container(
                width: 18,
                height: 24,
                decoration: BoxDecoration(
                  color: AppColors.bark,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          Positioned(
            bottom: 40,
            child: Container(
              width: isSeed ? 5 : 9,
              height: stemHeight,
              decoration: BoxDecoration(
                color: AppColors.bark,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          if (stage >= 1)
            Positioned(
              bottom: isSprout ? 78 : 126,
              left: isSprout ? 82 : 52,
              child: _Leaf(
                width: isSprout ? 38 : 56,
                height: isSprout ? 14 : 20,
                color: leafColor,
                angle: -0.55,
              ),
            ),
          if (stage >= 2)
            Positioned(
              bottom: 152,
              right: 50,
              child: _Leaf(width: 60, height: 22, color: leafColor, angle: 0.48),
            ),
          if (stage >= 4 && !severelyNeglected)
            Positioned(
              bottom: 196,
              left: 72,
              child: _Leaf(width: 42, height: 16, color: leafColor, angle: -0.28),
            ),
          if (isEstablished && !neglected)
            Positioned(
              bottom: 210,
              right: 76,
              child: Container(
                width: 10,
                height: 16,
                decoration: BoxDecoration(
                  color: AppColors.petalPink.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          if (isMature && !neglected)
            for (final accent in <Offset>[
              const Offset(-26, -2),
              const Offset(24, 6),
            ])
              Positioned(
                bottom: 240 + accent.dy,
                left: 110 + accent.dx,
                child: Container(
                  width: 8,
                  height: 12,
                  decoration: BoxDecoration(
                    color: AppColors.petalPink.withValues(alpha: 0.82),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
          Positioned(
            bottom: isSeed ? 74 : 26 + stemHeight - 8,
            child: _Bloom(
              color: bloomColor,
              stage: bloomStage,
              centerColor: stage >= 4 ? AppColors.glow : AppColors.butter,
            ),
          ),
        ],
      ),
    );
  }
}

class _TreePlant extends StatelessWidget {
  const _TreePlant({
    required this.stage,
    required this.leafColor,
    required this.neglected,
    required this.severelyNeglected,
  });

  final int stage;
  final Color leafColor;
  final bool neglected;
  final bool severelyNeglected;

  @override
  Widget build(BuildContext context) {
    final isSeed = stage == 0;
    final isGrowing = stage == 2;
    final isEstablished = stage == 3;
    final isMature = stage >= 4;
    final trunkHeight = switch (stage) {
      0 => 42.0,
      1 => 78.0,
      2 => 142.0,
      3 => 168.0,
      4 => 186.0,
      _ => 200.0,
    };
    final canopyWidth = switch (stage) {
      0 => 42.0,
      1 => 76.0,
      2 => 152.0,
      3 => 184.0,
      4 => 206.0,
      _ => 220.0,
    };
    final canopyHeight = switch (stage) {
      0 => 22.0,
      1 => 44.0,
      2 => 92.0,
      3 => 108.0,
      4 => 122.0,
      _ => 132.0,
    };

    final canopyColor = severelyNeglected
        ? AppColors.wither
        : neglected
            ? AppColors.fadedOlive
            : AppColors.moss;

    return SizedBox(
      width: 280,
      height: 380,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: <Widget>[
          Positioned(
            bottom: 36,
            child: Container(
              width: isSeed ? 8 : stage <= 1 ? 10 : 16,
              height: trunkHeight,
              decoration: BoxDecoration(
                color: AppColors.bark,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          if (stage >= 2)
            Positioned(
              bottom: 162,
              left: 54,
              child: _Leaf(width: 62, height: 18, color: leafColor, angle: -0.48),
            ),
          if (stage >= 3)
            Positioned(
              bottom: 178,
              right: 54,
              child: _Leaf(width: 66, height: 19, color: leafColor, angle: 0.44),
            ),
          if (isGrowing && !neglected)
            Positioned(
              bottom: 236,
              left: 106,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: AppColors.petalPink.withValues(alpha: 0.8),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          if (isEstablished && !neglected)
            for (final accent in <Offset>[
              const Offset(-32, 0),
              const Offset(28, 12),
            ])
              Positioned(
                bottom: 258 + accent.dy,
                left: 136 + accent.dx,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: AppColors.petalPink.withValues(alpha: 0.84),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          if (isMature && !neglected)
            for (final accent in <Offset>[
              const Offset(-50, 2),
              const Offset(-18, -18),
              const Offset(18, -12),
              const Offset(48, 10),
            ])
              Positioned(
                bottom: 270 + accent.dy,
                left: 136 + accent.dx,
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: AppColors.petalPink.withValues(alpha: 0.88),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          Positioned(
            bottom: isSeed ? 96 : trunkHeight + 74,
            child: _TreeCanopy(
              width: canopyWidth,
              height: canopyHeight,
              color: canopyColor,
              bloom: stage >= 4 && !neglected,
              severe: severelyNeglected,
            ),
          ),
        ],
      ),
    );
  }
}

class _TreeCanopy extends StatelessWidget {
  const _TreeCanopy({
    required this.width,
    required this.height,
    required this.color,
    required this.bloom,
    required this.severe,
  });

  final double width;
  final double height;
  final Color color;
  final bool bloom;
  final bool severe;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width + 36,
      height: height + 28,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          for (final bubble in <({double x, double y, double w, double h})>[
            (x: 0, y: 12, w: width * 0.6, h: height * 0.66),
            (x: -width * 0.25, y: 18, w: width * 0.42, h: height * 0.48),
            (x: width * 0.25, y: 18, w: width * 0.42, h: height * 0.48),
            (x: 0, y: -height * 0.1, w: width * 0.46, h: height * 0.38),
          ])
            Transform.translate(
              offset: Offset(bubble.x, bubble.y),
              child: Container(
                width: bubble.w,
                height: bubble.h,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.97),
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: color.withValues(alpha: severe ? 0.06 : 0.12),
                      blurRadius: 18,
                      spreadRadius: 4,
                    ),
                  ],
                ),
              ),
            ),
          if (bloom)
            for (final spark in <Offset>[
              const Offset(-34, -4),
              const Offset(18, -20),
              const Offset(30, 12),
              const Offset(-14, 20),
            ])
              Transform.translate(
                offset: spark,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: AppColors.petalPink.withValues(alpha: 0.9),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class _Bloom extends StatelessWidget {
  const _Bloom({
    required this.color,
    required this.stage,
    required this.centerColor,
  });

  final Color color;
  final int stage;
  final Color centerColor;

  @override
  Widget build(BuildContext context) {
    final isBud = stage == 0;
    final petalSize = switch (stage) {
      0 => 10.0,
      1 => 16.0,
      2 => 22.0,
      3 => 28.0,
      _ => 34.0,
    };

    final offsets = switch (stage) {
      0 => <Offset>[const Offset(0, -6)],
      1 => <Offset>[
          const Offset(0, -16),
          const Offset(14, 0),
          const Offset(-14, 0),
        ],
      2 => <Offset>[
          const Offset(0, -20),
          const Offset(18, -2),
          const Offset(10, 16),
          const Offset(-10, 16),
          const Offset(-18, -2),
        ],
      _ => <Offset>[
          const Offset(0, -24),
          const Offset(22, -8),
          const Offset(14, 18),
          const Offset(-14, 18),
          const Offset(-22, -8),
          const Offset(0, 4),
        ],
    };

    return SizedBox(
      width: 108,
      height: 108,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          if (isBud)
            Container(
              width: 16,
              height: 22,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          for (final offset in offsets)
            if (!isBud)
              Transform.translate(
                offset: offset,
                child: Container(
                  width: petalSize,
                  height: petalSize + (stage >= 3 ? 9 : 6),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
          Container(
            width: stage >= 3 ? 20 : 16,
            height: stage >= 3 ? 20 : 16,
            decoration: BoxDecoration(
              color: centerColor,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}

class _Leaf extends StatelessWidget {
  const _Leaf({
    required this.width,
    required this.height,
    required this.color,
    required this.angle,
  });

  final double width;
  final double height;
  final Color color;
  final double angle;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(999),
            bottomLeft: Radius.circular(999),
            bottomRight: Radius.circular(999),
          ),
        ),
      ),
    );
  }
}

class _FallingBits extends StatelessWidget {
  const _FallingBits({
    required this.animationValue,
    required this.color,
    required this.severe,
  });

  final double animationValue;
  final Color color;
  final bool severe;

  @override
  Widget build(BuildContext context) {
    final particles = <({double x, double start, double drift, double size})>[
      (x: -72, start: 0.18, drift: -14, size: 16),
      (x: 68, start: 0.48, drift: 16, size: 14),
      if (severe) (x: -12, start: 0.7, drift: 8, size: 12),
    ];

    return IgnorePointer(
      child: Stack(
        children: particles.map((particle) {
          final local = ((animationValue - particle.start) % 1 + 1) % 1;
          final y = 120 + (local * 146);
          final x = 160 + particle.x + (math.sin(local * math.pi * 2) * particle.drift);

          return Positioned(
            left: x,
            top: y,
            child: Transform.rotate(
              angle: local * 2.4,
              child: Container(
                width: particle.size,
                height: particle.size * 0.62,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
