import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_tokens.dart';

class ThreeSeedsWordmark extends StatelessWidget {
  const ThreeSeedsWordmark({
    super.key,
    this.compact = false,
  });

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final titleStyle = compact
        ? GoogleFonts.dmSerifDisplay(
            fontSize: 24,
            color: AppColors.ink,
            height: 1,
          )
        : GoogleFonts.dmSerifDisplay(
            fontSize: 34,
            color: AppColors.ink,
            height: 1,
          );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _ThreeSeedsMark(compact: compact),
        SizedBox(width: compact ? AppSpacing.sm : AppSpacing.md),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(
              'DAILY GRATITUDE',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: AppColors.deepLeaf.withValues(alpha: 0.72),
                    letterSpacing: 0.8,
                  ),
            ),
            Text(
              'Three Seeds',
              style: titleStyle,
            ),
          ],
        ),
      ],
    );
  }
}

class _ThreeSeedsMark extends StatelessWidget {
  const _ThreeSeedsMark({
    required this.compact,
  });

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final size = compact ? 34.0 : 48.0;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Positioned(
            bottom: 1,
            child: Container(
              width: size * 0.84,
              height: 2,
              color: AppColors.deepLeaf.withValues(alpha: 0.16),
            ),
          ),
          Positioned(
            left: 2,
            bottom: size * 0.16,
            child: _SeedPod(
              width: size * 0.34,
              height: size * 0.54,
              tilt: -0.28,
            ),
          ),
          Positioned(
            bottom: size * 0.28,
            child: _SeedPod(
              width: size * 0.38,
              height: size * 0.6,
            ),
          ),
          Positioned(
            right: 2,
            bottom: size * 0.16,
            child: _SeedPod(
              width: size * 0.34,
              height: size * 0.54,
              tilt: 0.28,
            ),
          ),
        ],
      ),
    );
  }
}

class _SeedPod extends StatelessWidget {
  const _SeedPod({
    required this.width,
    required this.height,
    this.tilt = 0,
  });

  final double width;
  final double height;
  final double tilt;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: tilt,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: AppColors.deepLeaf,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          Container(
            width: width * 0.54,
            height: height * 0.58,
            decoration: BoxDecoration(
              color: AppColors.moss,
              borderRadius: BorderRadius.circular(999),
            ),
          ),
          Positioned(
            top: -1,
            child: Container(
              width: width * 0.24,
              height: width * 0.24,
              decoration: const BoxDecoration(
                color: AppColors.petalPink,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
