import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/world_type.dart';
import '../theme/app_tokens.dart';
import '../widgets/small_good_things_wordmark.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({
    super.key,
    required this.onBegin,
  });

  final VoidCallback onBegin;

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
              child:
                  _SkyBlush(width: 160, height: 160, color: Color(0x22EFA9B6)),
            ),
            const Positioned(
              top: 28,
              right: -18,
              child:
                  _SkyBlush(width: 130, height: 130, color: Color(0x1FBED7EB)),
            ),
            const Positioned(top: 170, right: 32, child: _Cloud(width: 82)),
            const Positioned(top: 128, left: 40, child: _Cloud(width: 64)),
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
                    const ThreeSeedsWordmark(compact: true),
                    const SizedBox(height: AppSpacing.lg),
                    const _IntroScene(),
                    const SizedBox(height: AppSpacing.xl),
                    Text(
                      'Plant three small good things.',
                      style:
                          theme.textTheme.displayLarge?.copyWith(fontSize: 44),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'One gratitude a day is enough to begin. Add up to three, watch your little garden glow, and return tomorrow to keep it growing.',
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
                        'Your first seed becomes a tiny garden of colour, movement, and good things tended over time.',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: onBegin,
                        child: const Text('Plant my first seed'),
                      ),
                    ),
                    const Spacer(),
                    Center(
                      child: Text(
                        'A little garden, tended gently.',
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
                    AppColors.moss.withValues(alpha: 0.1),
                    AppColors.sky.withValues(alpha: 0.12),
                  ],
                ),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const Positioned(left: 40, bottom: 38, child: _MiniFlower()),
          const Positioned(right: 34, bottom: 34, child: _MiniFish()),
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
                'Something small, good, and alive',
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

// Kept with the shelved Land/Water onboarding so it can be revived later.
// ignore: unused_element
class _WorldChoiceCard extends StatelessWidget {
  const _WorldChoiceCard({
    required this.worldType,
    required this.accentColor,
    required this.backgroundColor,
    required this.onTap,
  });

  final WorldType worldType;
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
                  child: worldType == WorldType.land
                      ? const _ChoiceFlowerPreview()
                      : const _ChoiceFishPreview(),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Text(
                            worldType.onboardingTitle,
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
                      Text(worldType.onboardingSubtitle,
                          style: theme.textTheme.bodyMedium),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        worldType.onboardingLine,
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
  const _MiniFlower();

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
          const Positioned(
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

class _MiniFish extends StatelessWidget {
  const _MiniFish();

  @override
  Widget build(BuildContext context) {
    return const SizedBox(
      width: 92,
      height: 86,
      child: Center(child: _FishPreview(scale: 0.9)),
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

class _ChoiceFishPreview extends StatelessWidget {
  const _ChoiceFishPreview();

  @override
  Widget build(BuildContext context) {
    return const _FishPreview(scale: 0.82);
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

class _FishPreview extends StatelessWidget {
  const _FishPreview({
    required this.scale,
  });

  final double scale;

  @override
  Widget build(BuildContext context) {
    return Transform.scale(
      scale: scale,
      child: SizedBox(
        width: 74,
        height: 52,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Positioned(
              right: 8,
              child: Container(
                width: 40,
                height: 22,
                decoration: BoxDecoration(
                  color: AppColors.sky,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            Positioned(
              left: 10,
              child: Transform.rotate(
                angle: math.pi,
                child: CustomPaint(
                  size: const Size(22, 18),
                  painter: _TailPainter(color: AppColors.sky),
                ),
              ),
            ),
            Positioned(
              right: 18,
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
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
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
                  color: Colors.white.withValues(alpha: 0.28),
                  borderRadius: BorderRadius.circular(999),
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
      ..moveTo(0, size.height / 2)
      ..lineTo(size.width, 0)
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _TailPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
