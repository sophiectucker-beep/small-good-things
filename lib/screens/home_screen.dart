import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/garden_state.dart';
import '../models/plant_type.dart';
import '../theme/app_tokens.dart';
import '../widgets/gratitude_sheet.dart';
import '../widgets/plant_illustration.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.gardenState,
    required this.currentDateTime,
    required this.quote,
    required this.onAddGratitude,
    required this.onPlantSomethingNew,
    this.milestoneMessage,
  });

  final GardenState gardenState;
  final DateTime currentDateTime;
  final String quote;
  final ValueChanged<String> onAddGratitude;
  final VoidCallback onPlantSomethingNew;
  final String? milestoneMessage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = currentDateTime;
    final todaysEntries = gardenState.entriesForDay(now);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            AppColors.paper,
            gardenState.selectedPlant == PlantType.flower
                ? const Color(0xFFF3EEE7)
                : const Color(0xFFF0F3EA),
            AppColors.cream,
          ],
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
          ),
          child: Column(
            children: <Widget>[
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'TODAY',
                  style: theme.textTheme.labelMedium,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Text(
                quote,
                textAlign: TextAlign.center,
                style: GoogleFonts.cormorantGaramond(
                  fontSize: 22,
                  fontStyle: FontStyle.italic,
                  fontWeight: FontWeight.w300,
                  color: AppColors.deepLeaf.withValues(alpha: 0.74),
                  height: 1.2,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Expanded(
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    final targetHeight = constraints.maxHeight * 0.95;
                    final targetWidth = constraints.maxWidth * 0.94;
                    final scaleByHeight = targetHeight / 380;
                    final scaleByWidth = targetWidth / 320;
                    final sceneScale =
                        scaleByHeight < scaleByWidth ? scaleByHeight : scaleByWidth;

                    return Align(
                      alignment: Alignment.bottomCenter,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 420),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (Widget child, Animation<double> animation) {
                          final slide = Tween<Offset>(
                            begin: const Offset(0, 0.015),
                            end: Offset.zero,
                          ).animate(animation);

                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: slide,
                              child: child,
                            ),
                          );
                        },
                        child: Transform.scale(
                          key: ValueKey<String>(
                            '${gardenState.selectedPlant}-${gardenState.growthStageIndex}-${gardenState.stageLabel(now)}',
                          ),
                          scale: sceneScale.clamp(1.08, 1.45),
                          alignment: Alignment.bottomCenter,
                          child: Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.sm),
                            child: PlantIllustration(
                              gardenState: gardenState,
                              now: now,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Align(
                alignment: Alignment.centerLeft,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    RichText(
                      text: TextSpan(
                        style: theme.textTheme.bodyLarge,
                        children: <InlineSpan>[
                          TextSpan(
                            text: 'State: ',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontFamily: GoogleFonts.cormorantGaramond().fontFamily,
                              fontStyle: FontStyle.italic,
                              color: AppColors.deepLeaf,
                            ),
                          ),
                          TextSpan(
                            text: gardenState.stageLabel(now),
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: AppColors.ink,
                            ),
                          ),
                          TextSpan(
                            text: gardenState.daysUntilNextGrowthStage == 0
                                ? ' (in bloom now)   '
                                : ' (bloom in ${gardenState.daysUntilNextGrowthStage} day${gardenState.daysUntilNextGrowthStage == 1 ? '' : 's'})   ',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontFamily: GoogleFonts.cormorantGaramond().fontFamily,
                              fontStyle: FontStyle.italic,
                              color: AppColors.deepLeaf,
                            ),
                          ),
                          TextSpan(
                            text: 'Streak: ',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontFamily: GoogleFonts.cormorantGaramond().fontFamily,
                              fontStyle: FontStyle.italic,
                              color: AppColors.deepLeaf,
                            ),
                          ),
                          TextSpan(
                            text:
                                '${gardenState.currentCareStreak(now)} day${gardenState.currentCareStreak(now) == 1 ? '' : 's'}',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: AppColors.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.cream,
                          foregroundColor: AppColors.deepLeaf,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                            side: BorderSide(
                              color: AppColors.deepLeaf.withValues(alpha: 0.12),
                            ),
                          ),
                        ),
                        onPressed: () => showModalBottomSheet<void>(
                          context: context,
                          isScrollControlled: true,
                          builder: (BuildContext context) {
                            return GratitudeSheet(
                              canAddMore: gardenState.canAddMoreToday(now),
                              remaining: gardenState.remainingGratitudes(now),
                              onSubmit: onAddGratitude,
                            );
                          },
                        ),
                        child: Text(
                          gardenState.canAddMoreToday(now)
                              ? 'Plant a gratitude'
                              : 'Today is complete',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontFamily: GoogleFonts.cormorantGaramond().fontFamily,
                            color: AppColors.deepLeaf,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    if (gardenState.canPlantAnother) ...<Widget>[
                      const SizedBox(height: AppSpacing.sm),
                      TextButton(
                        onPressed: onPlantSomethingNew,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.deepLeaf,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 0,
                            vertical: AppSpacing.xs,
                          ),
                        ),
                        child: Text(
                          'Plant something new',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontFamily: GoogleFonts.cormorantGaramond().fontFamily,
                            fontStyle: FontStyle.italic,
                            color: AppColors.deepLeaf,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    SizedBox(
                      height: 144,
                      child: todaysEntries.isEmpty
                          ? const SizedBox.shrink()
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(
                                  'Today\'s seeds',
                                  style: theme.textTheme.headlineSmall?.copyWith(
                                    fontFamily: GoogleFonts.cormorantGaramond().fontFamily,
                                    fontStyle: FontStyle.italic,
                                    color: AppColors.deepLeaf,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.sm),
                                for (final entry in todaysEntries)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: 6,
                                            right: AppSpacing.sm,
                                          ),
                                          child: Container(
                                            width: 6,
                                            height: 6,
                                            decoration: const BoxDecoration(
                                              color: AppColors.deepLeaf,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: Text(
                                            entry.text,
                                            style: theme.textTheme.bodyLarge,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
