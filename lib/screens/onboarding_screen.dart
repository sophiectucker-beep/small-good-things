import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/plant_type.dart';
import '../theme/app_tokens.dart';
import '../widgets/three_seeds_wordmark.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({
    super.key,
    required this.onPlantSelected,
  });

  final ValueChanged<PlantType> onPlantSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              Color(0xFFE6F1FA),
              AppColors.cream,
              AppColors.paper,
            ],
          ),
        ),
        child: Stack(
          children: <Widget>[
            const Positioned(
              top: 84,
              left: -30,
              child: _SkyBlush(
                width: 160,
                height: 160,
                color: Color(0x22EFA9B6),
              ),
            ),
            const Positioned(
              top: 28,
              right: -18,
              child: _SkyBlush(
                width: 130,
                height: 130,
                color: Color(0x1FBED7EB),
              ),
            ),
            const Positioned(
              top: 170,
              right: 32,
              child: _Cloud(width: 82),
            ),
            const Positioned(
              top: 128,
              left: 40,
              child: _Cloud(width: 64),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.lg,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const ThreeSeedsWordmark(
                      compact: true,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const _IntroScene(),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      'Grow something gentle.',
                      style: theme.textTheme.displayLarge?.copyWith(
                        fontSize: 46,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'Choose the little living thing you want to care for. One gratitude is enough to begin, and up to three can make it glow.',
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.paper.withValues(alpha: 0.78),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: AppColors.deepLeaf.withValues(alpha: 0.08),
                        ),
                      ),
                      child: Text(
                        'Start with one seed a day. Keep going gently, and your flower or tree will change over time.',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    _PlantChoiceCard(
                      plantType: PlantType.flower,
                      accentColor: AppColors.petalRose,
                      backgroundColor: const Color(0xFFFFF4F6),
                      onTap: () => onPlantSelected(PlantType.flower),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _PlantChoiceCard(
                      plantType: PlantType.tree,
                      accentColor: AppColors.moss,
                      backgroundColor: const Color(0xFFF1F7EF),
                      onTap: () => onPlantSelected(PlantType.tree),
                    ),
                    const Spacer(),
                    Center(
                      child: Text(
                        'You can switch between Flower and Tree later in Settings.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.cormorantGaramond(
                          fontSize: 20,
                          fontStyle: FontStyle.italic,
                          color: AppColors.deepLeaf.withValues(alpha: 0.72),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IntroScene extends StatelessWidget {
  const _IntroScene();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 160,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Positioned(
            bottom: 8,
            child: Container(
              width: 220,
              height: 62,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    AppColors.moss.withValues(alpha: 0.12),
                    AppColors.butter.withValues(alpha: 0.18),
                  ],
                ),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          Positioned(
            left: 40,
            bottom: 38,
            child: _MiniFlower(),
          ),
          Positioned(
            right: 34,
            bottom: 34,
            child: _MiniTree(),
          ),
          Positioned(
            top: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: AppColors.paper.withValues(alpha: 0.78),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(
                  color: AppColors.deepLeaf.withValues(alpha: 0.08),
                ),
              ),
              child: Text(
                'A tiny garden you grow with gratitude',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlantChoiceCard extends StatelessWidget {
  const _PlantChoiceCard({
    required this.plantType,
    required this.accentColor,
    required this.backgroundColor,
    required this.onTap,
  });

  final PlantType plantType;
  final Color accentColor;
  final Color backgroundColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(32),
        onTap: onTap,
        child: Ink(
          decoration: BoxDecoration(
            color: AppColors.paper.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(32),
            border: Border.all(
              color: AppColors.deepLeaf.withValues(alpha: 0.08),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Row(
              children: <Widget>[
                Container(
                  width: 92,
                  height: 92,
                  decoration: BoxDecoration(
                    color: backgroundColor.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(28),
                    border: Border.all(
                      color: accentColor.withValues(alpha: 0.16),
                    ),
                  ),
                  alignment: Alignment.center,
                  child: plantType == PlantType.flower
                      ? const _ChoiceFlowerPreview()
                      : const _ChoiceTreePreview(),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Text(
                            plantType.label,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: AppColors.deepLeaf,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Icon(
                            Icons.chevron_right_rounded,
                            size: 20,
                            color: AppColors.deepLeaf.withValues(alpha: 0.5),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        plantType.subtitle,
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        plantType.gardenLine,
                        style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MiniFlower extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 86,
      height: 96,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: <Widget>[
          Positioned(
            bottom: 4,
            child: Container(
              width: 8,
              height: 50,
              decoration: BoxDecoration(
                color: AppColors.bark,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          Positioned(
            bottom: 52,
            child: _PetalBloom(
              petalColor: AppColors.petalPink,
              centerColor: AppColors.butter,
              scale: 0.72,
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniTree extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 108,
      height: 98,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: <Widget>[
          Positioned(
            bottom: 8,
            child: Container(
              width: 12,
              height: 50,
              decoration: BoxDecoration(
                color: AppColors.bark,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          Positioned(
            bottom: 44,
            child: Container(
              width: 82,
              height: 58,
              decoration: BoxDecoration(
                color: AppColors.moss,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          Positioned(
            bottom: 62,
            left: 24,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: AppColors.petalPink.withValues(alpha: 0.8),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: 58,
            right: 26,
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: AppColors.petalPink.withValues(alpha: 0.66),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ChoiceFlowerPreview extends StatelessWidget {
  const _ChoiceFlowerPreview();

  @override
  Widget build(BuildContext context) {
    return const _PetalBloom(
      petalColor: AppColors.petalRose,
      centerColor: AppColors.butter,
      scale: 0.95,
    );
  }
}

class _ChoiceTreePreview extends StatelessWidget {
  const _ChoiceTreePreview();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 68,
      height: 68,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: <Widget>[
          Positioned(
            bottom: 2,
            child: Container(
              width: 12,
              height: 34,
              decoration: BoxDecoration(
                color: AppColors.bark,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          Positioned(
            top: 4,
            child: Container(
              width: 56,
              height: 38,
              decoration: BoxDecoration(
                color: AppColors.moss,
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          Positioned(
            top: 10,
            left: 18,
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: AppColors.petalPink.withValues(alpha: 0.72),
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PetalBloom extends StatelessWidget {
  const _PetalBloom({
    required this.petalColor,
    required this.centerColor,
    required this.scale,
  });

  final Color petalColor;
  final Color centerColor;
  final double scale;

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: scale,
      child: SizedBox(
        width: 74,
        height: 74,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            for (final offset in <Offset>[
              const Offset(0, -18),
              const Offset(18, -2),
              const Offset(10, 16),
              const Offset(-10, 16),
              const Offset(-18, -2),
            ])
              Transform.translate(
                offset: offset,
                child: Container(
                  width: 22,
                  height: 28,
                  decoration: BoxDecoration(
                    color: petalColor,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: centerColor,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Cloud extends StatelessWidget {
  const _Cloud({
    required this.width,
  });

  final double width;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: width * 0.42,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          for (final puff in <({double x, double y, double w, double h})>[
            (x: 0, y: 8, w: width * 0.56, h: width * 0.24),
            (x: -width * 0.18, y: 8, w: width * 0.32, h: width * 0.2),
            (x: width * 0.2, y: 10, w: width * 0.34, h: width * 0.2),
            (x: 0, y: 0, w: width * 0.3, h: width * 0.18),
          ])
            Transform.translate(
              offset: Offset(puff.x, puff.y),
              child: Container(
                width: puff.w,
                height: puff.h,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.34),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SkyBlush extends StatelessWidget {
  const _SkyBlush({
    required this.width,
    required this.height,
    required this.color,
  });

  final double width;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: math.pi / 5,
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }
}
