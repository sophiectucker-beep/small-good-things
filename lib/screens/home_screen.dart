import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/garden_state.dart';
import '../models/life_type.dart';
import '../models/world_type.dart';
import '../theme/app_tokens.dart';
import '../widgets/gratitude_sheet.dart';
import '../widgets/pixel_garden.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.gardenState,
    required this.currentDateTime,
    required this.quote,
    required this.onAddGratitude,
    required this.onPlantSomethingNew,
    required this.onUnlockWorld,
    required this.onFocusLife,
    required this.onViewGarden,
    this.milestoneMessage,
  });

  final GardenState gardenState;
  final DateTime currentDateTime;
  final String quote;
  final ValueChanged<String> onAddGratitude;
  final VoidCallback onPlantSomethingNew;
  final VoidCallback onUnlockWorld;
  final ValueChanged<String> onFocusLife;
  final VoidCallback onViewGarden;
  final String? milestoneMessage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = currentDateTime;
    final todaysEntries = gardenState.entriesForDay(now);
    final world = gardenState.selectedWorld ?? WorldType.land;
    final activeLifeLabel = gardenState.selectedLifeLabel;
    final activeLifeLower = gardenState.selectedLifeLabelLower;
    final growthStage = gardenState.growthStageIndex;
    final currentGrowthLabel = switch (growthStage) {
      0 => 'seed',
      1 => 'sprout',
      2 => 'bud',
      _ => activeLifeLower,
    };
    final gardenLives = gardenState.gardenLives;
    final isCollectionComplete = gardenState.currentWorldCollectionComplete;
    final canUnlockWorld = gardenState.canUnlockWorld;
    final tendingLine = switch (growthStage) {
      0 => 'You are tending a seed.',
      1 => 'You are tending a sprout.',
      2 => 'A little bud is forming.',
      _ => 'You grew a $activeLifeLower.',
    };
    final addButtonLabel = gardenState.canAddMoreToday(now)
        ? world == WorldType.water
            ? 'Add a gratitude for your $currentGrowthLabel'
            : 'Add a gratitude for your $currentGrowthLabel'
        : 'Today is complete';
    final addAnotherLabel = world == WorldType.water
        ? 'Welcome something new into the ocean'
        : 'Welcome something new into the garden';
    final notesLabel = world == WorldType.water
        ? 'Today\'s notes for your $activeLifeLabel'
        : 'Today\'s notes for your $activeLifeLabel';
    final completeLine = world == WorldType.water
        ? 'Your first ocean collection is complete for now. Keep tending what is already swimming here.'
        : 'Your first garden collection is complete for now. Keep tending what is already growing here.';

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            AppColors.paper,
            world == WorldType.water
                ? const Color(0xFFEAF5FB)
                : const Color(0xFFF3EEE7),
            world == WorldType.water
                ? const Color(0xFFD8ECF5)
                : AppColors.cream,
          ],
        ),
      ),
      child: Stack(
        children: <Widget>[
          if (world == WorldType.water) ...<Widget>[
            Positioned(
              left: 26,
              right: 26,
              top: 42,
              child: IgnorePointer(
                child: Container(
                  height: 132,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        Colors.white.withValues(alpha: 0.4),
                        Colors.transparent,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
            Positioned(
              left: -18,
              right: -18,
              bottom: 108,
              child: IgnorePointer(
                child: Container(
                  height: 132,
                  decoration: BoxDecoration(
                    color: AppColors.sky.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 28,
              right: 28,
              bottom: 54,
              child: IgnorePointer(
                child: Container(
                  height: 122,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        Colors.white.withValues(alpha: 0.2),
                        AppColors.sky.withValues(alpha: 0.22),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ),
          ],
          SafeArea(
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            Text(
                              'TODAY',
                              style: theme.textTheme.labelMedium,
                            ),
                            TextButton(
                              onPressed: onViewGarden,
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.deepLeaf,
                                padding: EdgeInsets.zero,
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: Text(
                                'View garden',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontFamily: GoogleFonts.cormorantGaramond()
                                      .fontFamily,
                                  fontStyle: FontStyle.italic,
                                  color: AppColors.deepLeaf,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          tendingLine,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.deepLeaf.withValues(alpha: 0.72),
                          ),
                        ),
                        if (gardenState.gardenLifeCount > 1) ...<Widget>[
                          const SizedBox(height: AppSpacing.sm),
                          SizedBox(
                            height: 38,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: gardenLives.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(width: AppSpacing.xs),
                              itemBuilder: (BuildContext context, int index) {
                                final life = gardenLives[index];
                                final isSelected =
                                    life.id == gardenState.activeLifeId;

                                return ChoiceChip(
                                  label: Text(life.type.label),
                                  selected: isSelected,
                                  onSelected: (_) => onFocusLife(life.id),
                                  labelStyle:
                                      theme.textTheme.bodyMedium?.copyWith(
                                    color: isSelected
                                        ? AppColors.paper
                                        : AppColors.deepLeaf,
                                    fontFamily: GoogleFonts.cormorantGaramond()
                                        .fontFamily,
                                  ),
                                  selectedColor: AppColors.deepLeaf,
                                  backgroundColor: AppColors.cream,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                    side: BorderSide(
                                      color: AppColors.deepLeaf
                                          .withValues(alpha: 0.12),
                                    ),
                                  ),
                                  showCheckmark: false,
                                  visualDensity: VisualDensity.compact,
                                );
                              },
                            ),
                          ),
                        ],
                      ],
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
                    child: Center(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 420),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder:
                            (Widget child, Animation<double> animation) {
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
                        child: KeyedSubtree(
                          key: ValueKey<String>(
                            '${gardenState.selectedLife}-${gardenState.growthStageIndex}-${gardenState.stageLabel(now)}',
                          ),
                          child: PixelGarden(
                            stage: gardenState.growthStageIndex,
                            type: gardenState.selectedLife ?? LifeType.flower,
                            auraVisible: gardenState.hasAura(now),
                            neglected: gardenState.daysSinceLastCare(now) >= 7,
                            severelyNeglected:
                                gardenState.daysSinceLastCare(now) >= 14,
                          ),
                        ),
                      ),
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
                                  fontFamily: GoogleFonts.cormorantGaramond()
                                      .fontFamily,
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
                                    ? world == WorldType.water
                                        ? ' (fully formed now)   '
                                        : ' (in bloom now)   '
                                    : ' (next change in ${gardenState.daysUntilNextGrowthStage} day${gardenState.daysUntilNextGrowthStage == 1 ? '' : 's'})   ',
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  fontFamily: GoogleFonts.cormorantGaramond()
                                      .fontFamily,
                                  fontStyle: FontStyle.italic,
                                  color: AppColors.deepLeaf,
                                ),
                              ),
                              TextSpan(
                                text: 'Streak: ',
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  fontFamily: GoogleFonts.cormorantGaramond()
                                      .fontFamily,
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
                                  color: AppColors.deepLeaf
                                      .withValues(alpha: 0.12),
                                ),
                              ),
                            ),
                            onPressed: () => showModalBottomSheet<void>(
                              context: context,
                              isScrollControlled: true,
                              builder: (BuildContext context) {
                                return GratitudeSheet(
                                  canAddMore: gardenState.canAddMoreToday(now),
                                  remaining:
                                      gardenState.remainingGratitudes(now),
                                  onSubmit: onAddGratitude,
                                  worldType: world,
                                );
                              },
                            ),
                            child: Text(
                              addButtonLabel,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontFamily:
                                    GoogleFonts.cormorantGaramond().fontFamily,
                                color: AppColors.deepLeaf,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                        if (canUnlockWorld) ...<Widget>[
                          const SizedBox(height: AppSpacing.sm),
                          _UnlockWorldCard(
                            world: world,
                            onUnlockWorld: onUnlockWorld,
                          ),
                        ] else if (gardenState.canAddAnotherLife) ...<Widget>[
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
                              addAnotherLabel,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontFamily:
                                    GoogleFonts.cormorantGaramond().fontFamily,
                                fontStyle: FontStyle.italic,
                                color: AppColors.deepLeaf,
                              ),
                            ),
                          ),
                        ] else if (isCollectionComplete) ...<Widget>[
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            completeLine,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontFamily:
                                  GoogleFonts.cormorantGaramond().fontFamily,
                              fontStyle: FontStyle.italic,
                              color: AppColors.deepLeaf.withValues(alpha: 0.74),
                              height: 1.2,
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
                                      notesLabel,
                                      style: theme.textTheme.headlineSmall
                                          ?.copyWith(
                                        fontFamily:
                                            GoogleFonts.cormorantGaramond()
                                                .fontFamily,
                                        fontStyle: FontStyle.italic,
                                        color: AppColors.deepLeaf,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    for (final entry in todaysEntries)
                                      Padding(
                                        padding: const EdgeInsets.only(
                                            bottom: AppSpacing.sm),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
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
                                                style:
                                                    theme.textTheme.bodyLarge,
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
        ],
      ),
    );
  }
}

class _UnlockWorldCard extends StatelessWidget {
  const _UnlockWorldCard({
    required this.world,
    required this.onUnlockWorld,
  });

  final WorldType world;
  final VoidCallback onUnlockWorld;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.paper.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: AppColors.deepLeaf.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            world.completionTitle,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontFamily: GoogleFonts.cormorantGaramond().fontFamily,
              color: AppColors.deepLeaf,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            world.completionBody,
            style: theme.textTheme.bodyMedium?.copyWith(
              height: 1.3,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'One-time unlock: £9.99',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontFamily: GoogleFonts.cormorantGaramond().fontFamily,
              fontStyle: FontStyle.italic,
              color: AppColors.deepLeaf.withValues(alpha: 0.74),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.deepLeaf,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              onPressed: onUnlockWorld,
              child: Text(world.unlockLabel),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Center(
            child: Text(
              'You can keep tending this one for free.',
              style: theme.textTheme.bodySmall?.copyWith(
                fontFamily: GoogleFonts.cormorantGaramond().fontFamily,
                fontStyle: FontStyle.italic,
                color: AppColors.deepLeaf.withValues(alpha: 0.66),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
