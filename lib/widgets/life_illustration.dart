import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/garden_state.dart';
import '../models/life_type.dart';
import '../models/world_type.dart';
import '../theme/app_tokens.dart';

class LifeIllustration extends StatefulWidget {
  const LifeIllustration({
    super.key,
    required this.gardenState,
    required this.now,
  });

  final GardenState gardenState;
  final DateTime now;

  @override
  State<LifeIllustration> createState() => _LifeIllustrationState();
}

class _LifeIllustrationState extends State<LifeIllustration>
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
    final world = widget.gardenState.selectedWorld ?? WorldType.land;
    final selectedType = widget.gardenState.selectedLife ?? LifeType.flower;
    final isLand = world == WorldType.land;
    final daysMissed = widget.gardenState.daysSinceLastCare(widget.now);
    final auraVisible =
        widget.gardenState.hasAura(widget.now) && daysMissed < 7;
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
                world: world,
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
                  width: isLand ? 204 : 220,
                  height: isLand ? 48 : 62,
                  decoration: BoxDecoration(
                    color: isLand
                        ? AppColors.bark.withValues(alpha: 0.09)
                        : AppColors.sky.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              Transform.translate(
                offset: Offset(0, floatOffset),
                child: Transform.rotate(
                  angle: neglected ? sway * 0.45 : sway,
                  child: switch (selectedType) {
                    LifeType.flower => _FlowerPlant(
                        stage: stage,
                        leafColor: leafColor,
                        neglected: neglected,
                        severelyNeglected: severelyNeglected,
                      ),
                    LifeType.cherryBlossomTree => _TreePlant(
                        stage: stage,
                        leafColor: leafColor,
                        neglected: neglected,
                        severelyNeglected: severelyNeglected,
                      ),
                    LifeType.dandelion => _FlowerPlant(
                        stage: stage,
                        leafColor: leafColor,
                        neglected: neglected,
                        severelyNeglected: severelyNeglected,
                      ),
                    LifeType.tulip => _FlowerPlant(
                        stage: stage,
                        leafColor: leafColor,
                        neglected: neglected,
                        severelyNeglected: severelyNeglected,
                      ),
                    LifeType.butterfly => _FlowerPlant(
                        stage: stage,
                        leafColor: leafColor,
                        neglected: neglected,
                        severelyNeglected: severelyNeglected,
                      ),
                    LifeType.fish => _WaterPlant(
                        stage: stage,
                        neglected: neglected,
                        severelyNeglected: severelyNeglected,
                        type: selectedType,
                      ),
                    LifeType.seahorse => _WaterPlant(
                        stage: stage,
                        neglected: neglected,
                        severelyNeglected: severelyNeglected,
                        type: selectedType,
                      ),
                    LifeType.whaleShark => _WaterPlant(
                        stage: stage,
                        neglected: neglected,
                        severelyNeglected: severelyNeglected,
                        type: selectedType,
                      ),
                    LifeType.turtle => _WaterPlant(
                        stage: stage,
                        neglected: neglected,
                        severelyNeglected: severelyNeglected,
                        type: selectedType,
                      ),
                  },
                ),
              ),
              if (neglected)
                _FallingBits(
                  animationValue: _controller.value,
                  color: isLand
                      ? leafColor.withValues(alpha: 0.72)
                      : AppColors.sky.withValues(alpha: 0.72),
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
                if (auraVisible)
                  const Color(0x66F8E3A6)
                else
                  const Color(0x14BED7EB),
                if (auraVisible)
                  const Color(0x22F8E3A6)
                else
                  const Color(0x10BED7EB),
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
    required this.world,
    required this.animationValue,
  });

  final WorldType world;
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
            width: world == WorldType.water ? 74 : 92,
            opacity: 0.28,
          ),
        ),
        Positioned(
          top: 60 - drift * 0.4,
          right: 18,
          child: _CloudPuff(
            width: world == WorldType.water ? 58 : 76,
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
                  (world == WorldType.water ? AppColors.sky : AppColors.butter)
                      .withValues(alpha: 0.12),
                  (world == WorldType.water
                          ? AppColors.mist
                          : AppColors.petalPink)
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
    final isSprout = stage <= 1;
    final stemHeight = switch (stage) {
      0 => 26.0,
      1 => 86.0,
      2 => 130.0,
      3 => 158.0,
      4 => 182.0,
      _ => 196.0,
    };

    final bloomStage = severelyNeglected
        ? 0
        : neglected
            ? 1
            : switch (stage) {
                0 => 0,
                1 => 1,
                2 => 2,
                3 => 3,
                4 => 4,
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
      width: 236,
      height: 360,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: <Widget>[
          if (isSeed)
            Positioned(
              bottom: 48,
              child: Transform.rotate(
                angle: -0.18,
                child: Container(
                  width: 20,
                  height: 14,
                  decoration: BoxDecoration(
                    color: AppColors.bark,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
          Positioned(
            bottom: 34,
            child: Container(
              width: isSeed
                  ? 4
                  : stage >= 4
                      ? 8
                      : 6,
              height: stemHeight,
              decoration: BoxDecoration(
                color: AppColors.bark,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          if (stage >= 1)
            Positioned(
              bottom: isSprout ? 78 : 104,
              left: isSprout ? 84 : 52,
              child: _Leaf(
                width: isSprout ? 30 : 52,
                height: isSprout ? 12 : 18,
                color: leafColor,
                angle: -0.72,
              ),
            ),
          if (stage >= 1)
            Positioned(
              bottom: isSprout ? 72 : 126,
              right: isSprout ? 84 : 54,
              child: _Leaf(
                width: isSprout ? 28 : 50,
                height: isSprout ? 11 : 18,
                color: leafColor,
                angle: 0.66,
              ),
            ),
          if (stage >= 3)
            Positioned(
              bottom: 160,
              left: 60,
              child: _Leaf(
                width: 40,
                height: 14,
                color: leafColor.withValues(alpha: 0.94),
                angle: -0.38,
              ),
            ),
          if (stage >= 4)
            Positioned(
              bottom: 182,
              right: 66,
              child: _Leaf(
                width: 34,
                height: 12,
                color: leafColor.withValues(alpha: 0.88),
                angle: 0.28,
              ),
            ),
          if (stage >= 3 && !neglected)
            Positioned(
              bottom: 184,
              right: 76,
              child: Container(
                width: stage >= 5 ? 10 : 8,
                height: stage >= 5 ? 16 : 12,
                decoration: BoxDecoration(
                  color: AppColors.petalPink.withValues(alpha: 0.84),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          Positioned(
            bottom: isSeed ? 58 : 24 + stemHeight,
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
              width: isSeed
                  ? 8
                  : stage <= 1
                      ? 10
                      : 16,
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
              child:
                  _Leaf(width: 62, height: 18, color: leafColor, angle: -0.48),
            ),
          if (stage >= 3)
            Positioned(
              bottom: 178,
              right: 54,
              child:
                  _Leaf(width: 66, height: 19, color: leafColor, angle: 0.44),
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

class _WaterPlant extends StatelessWidget {
  const _WaterPlant({
    required this.stage,
    required this.neglected,
    required this.severelyNeglected,
    required this.type,
  });

  final int stage;
  final bool neglected;
  final bool severelyNeglected;
  final LifeType type;

  @override
  Widget build(BuildContext context) {
    final bodyColor = severelyNeglected
        ? AppColors.wither
        : neglected
            ? AppColors.fadedOlive
            : type == LifeType.seahorse
                ? AppColors.petalPink
                : type == LifeType.turtle
                    ? AppColors.moss
                    : type == LifeType.whaleShark
                        ? AppColors.deepLeaf.withValues(alpha: 0.72)
                        : AppColors.sky;

    final matureSize = switch (type) {
      LifeType.seahorse => const Size(70, 112),
      LifeType.whaleShark => const Size(132, 58),
      LifeType.turtle => const Size(96, 64),
      _ => const Size(104, 50),
    };

    final growthScale = switch (stage) {
      0 => 0.18,
      1 => 0.24,
      2 => 0.38,
      3 => 0.58,
      4 => 0.78,
      _ => 1.0,
    };

    final bodyWidth = math.max(16.0, matureSize.width * growthScale);
    final bodyHeight = math.max(16.0, matureSize.height * growthScale);

    return SizedBox(
      width: 250,
      height: 290,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: <Widget>[
          if (stage <= 1)
            Positioned(
              bottom: 128,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: List<Widget>.generate(
                  stage == 0 ? 4 : 6,
                  (int index) => Container(
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: stage == 0 ? 9 : 7,
                    height: stage == 0 ? 9 : 7,
                    decoration: BoxDecoration(
                      color: AppColors.sky.withValues(alpha: 0.72),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ),
            ),
          if (stage >= 2)
            for (final bubble in <Offset>[
              const Offset(-54, -8),
              const Offset(48, 12),
              if (stage >= 4) const Offset(66, -24),
            ])
              Positioned(
                bottom: 104 + bubble.dy,
                left: 116 + bubble.dx,
                child: Container(
                  width: stage >= 4 ? 8 : 6,
                  height: stage >= 4 ? 8 : 6,
                  decoration: BoxDecoration(
                    color: AppColors.sky.withValues(alpha: 0.34),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          if (stage >= 1)
            Positioned(
              bottom: 90 + (stage * 10),
              child: switch (type) {
                LifeType.seahorse => _SeahorseShape(
                    width: bodyWidth,
                    height: bodyHeight,
                    color: bodyColor,
                  ),
                LifeType.whaleShark => _WhaleSharkShape(
                    width: bodyWidth,
                    height: bodyHeight,
                    color: bodyColor,
                  ),
                LifeType.turtle => _TurtleShape(
                    width: bodyWidth,
                    height: bodyHeight,
                    color: bodyColor,
                  ),
                _ => _FishShape(
                    width: bodyWidth,
                    height: bodyHeight,
                    color: bodyColor,
                  ),
              },
            ),
        ],
      ),
    );
  }
}

class _FishShape extends StatelessWidget {
  const _FishShape({
    required this.width,
    required this.height,
    required this.color,
  });

  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width + 26,
      height: height + 18,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Positioned(
            left: 20,
            child: Container(
              width: width,
              height: height,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          Positioned(
            left: 0,
            child: CustomPaint(
              size: Size(width * 0.34, height * 0.72),
              painter: _TailPainter(color: color),
            ),
          ),
          Positioned(
            top: 0,
            left: width * 0.36,
            child: Transform.rotate(
              angle: -0.2,
              child: Container(
                width: width * 0.18,
                height: height * 0.34,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
          Positioned(
            top: height * 0.36,
            right: width * 0.24,
            child: Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                color: AppColors.ink,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SeahorseShape extends StatelessWidget {
  const _SeahorseShape({
    required this.width,
    required this.height,
    required this.color,
  });

  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Positioned(
            top: 0,
            child: Container(
              width: width * 0.36,
              height: height * 0.26,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          Positioned(
            top: height * 0.18,
            child: Container(
              width: width * 0.42,
              height: height * 0.52,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            child: Transform.rotate(
              angle: 0.55,
              child: Container(
                width: width * 0.24,
                height: height * 0.24,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
          Positioned(
            top: height * 0.34,
            left: width * 0.12,
            child: Container(
              width: width * 0.12,
              height: height * 0.22,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          Positioned(
            top: height * 0.12,
            right: width * 0.28,
            child: Container(
              width: 4,
              height: 4,
              decoration: const BoxDecoration(
                color: AppColors.ink,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WhaleSharkShape extends StatelessWidget {
  const _WhaleSharkShape({
    required this.width,
    required this.height,
    required this.color,
  });

  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width + 34,
      height: height + 28,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Positioned(
            left: 26,
            child: Container(
              width: width,
              height: height,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          Positioned(
            left: 0,
            child: CustomPaint(
              size: Size(width * 0.3, height * 0.78),
              painter: _TailPainter(color: color.withValues(alpha: 0.9)),
            ),
          ),
          Positioned(
            right: 0,
            child: Container(
              width: width * 0.22,
              height: height * 0.58,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.86),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          for (final spot in <Offset>[
            Offset(width * 0.32, height * 0.28),
            Offset(width * 0.48, height * 0.46),
            Offset(width * 0.66, height * 0.3),
          ])
            Positioned(
              left: 26 + spot.dx,
              top: 14 + spot.dy,
              child: Container(
                width: math.max(3, width * 0.055),
                height: math.max(3, width * 0.055),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.55),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          Positioned(
            top: 13 + height * 0.34,
            right: width * 0.18,
            child: Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                color: AppColors.ink,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TurtleShape extends StatelessWidget {
  const _TurtleShape({
    required this.width,
    required this.height,
    required this.color,
  });

  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final shellColor = color;
    final limbColor = color.withValues(alpha: 0.78);

    return SizedBox(
      width: width + 36,
      height: height + 30,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Positioned(
            right: 3,
            child: Container(
              width: width * 0.24,
              height: height * 0.28,
              decoration: BoxDecoration(
                color: limbColor,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          for (final fin in <({double left, double top, double angle})>[
            (left: 26, top: 4, angle: -0.55),
            (left: 28, top: height + 4, angle: 0.55),
            (left: width * 0.62, top: 6, angle: 0.48),
            (left: width * 0.62, top: height + 2, angle: -0.48),
          ])
            Positioned(
              left: fin.left,
              top: fin.top,
              child: Transform.rotate(
                angle: fin.angle,
                child: Container(
                  width: width * 0.26,
                  height: height * 0.18,
                  decoration: BoxDecoration(
                    color: limbColor,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
          Positioned(
            left: 24,
            child: Container(
              width: width,
              height: height,
              decoration: BoxDecoration(
                color: shellColor,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Center(
                child: Container(
                  width: width * 0.54,
                  height: height * 0.44,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppColors.paper.withValues(alpha: 0.34),
                      width: 1,
                    ),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 15 + height * 0.18,
            right: width * 0.12,
            child: Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                color: AppColors.ink,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TailPainter extends CustomPainter {
  const _TailPainter({
    required this.color,
  });

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(size.width, size.height / 2)
      ..lineTo(0, 0)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _TailPainter oldDelegate) {
    return oldDelegate.color != color;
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
          final x = 160 +
              particle.x +
              (math.sin(local * math.pi * 2) * particle.drift);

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
