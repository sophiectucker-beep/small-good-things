import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/garden_state.dart';
import '../models/life_instance.dart';
import '../models/life_type.dart';
import '../theme/app_tokens.dart';
import '../widgets/pixel_garden.dart';

class GardenCollectionScreen extends StatelessWidget {
  const GardenCollectionScreen({
    super.key,
    required this.gardenState,
  });

  final GardenState gardenState;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final completedLives = gardenState.gardenLives
        .where(
          (LifeInstance life) =>
              gardenState.growthStageIndexForLife(life.id) >= 3,
        )
        .toList(growable: false);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              AppColors.paper,
              Color(0xFFF1F5EA),
              AppColors.cream
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text('GARDEN', style: theme.textTheme.labelMedium),
                const SizedBox(height: AppSpacing.xs),
                Text('My garden', style: theme.textTheme.displayMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  completedLives.isEmpty
                      ? 'Your first bloom will settle here when it is ready.'
                      : 'Every completed growth is kept here.',
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: AppSpacing.lg),
                Expanded(
                  child: completedLives.isEmpty
                      ? Center(
                          child: Text(
                            'A little quiet space, waiting for its first flower.',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.cormorantGaramond(
                              fontSize: 24,
                              fontStyle: FontStyle.italic,
                              color: AppColors.deepLeaf.withValues(alpha: 0.68),
                            ),
                          ),
                        )
                      : GridView.builder(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.82,
                            crossAxisSpacing: AppSpacing.md,
                            mainAxisSpacing: AppSpacing.md,
                          ),
                          itemCount: completedLives.length,
                          itemBuilder: (BuildContext context, int index) {
                            final life = completedLives[index];
                            return Container(
                              decoration: BoxDecoration(
                                color: AppColors.paper.withValues(alpha: 0.74),
                                borderRadius: BorderRadius.circular(24),
                                border: Border.all(
                                  color: AppColors.deepLeaf
                                      .withValues(alpha: 0.08),
                                ),
                              ),
                              child: Column(
                                children: <Widget>[
                                  Expanded(
                                    child: FittedBox(
                                      fit: BoxFit.contain,
                                      child: PixelGarden(
                                        stage: 3,
                                        type: life.type,
                                        auraVisible: false,
                                        neglected: false,
                                        severelyNeglected: false,
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      AppSpacing.sm,
                                      0,
                                      AppSpacing.sm,
                                      AppSpacing.sm,
                                    ),
                                    child: Text(
                                      life.type.label,
                                      textAlign: TextAlign.center,
                                      style:
                                          theme.textTheme.titleMedium?.copyWith(
                                        fontFamily:
                                            GoogleFonts.cormorantGaramond()
                                                .fontFamily,
                                        color: AppColors.deepLeaf,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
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
