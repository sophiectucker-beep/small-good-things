import 'package:flutter/material.dart';

import '../models/app_settings.dart';
import '../models/plant_type.dart';
import '../theme/app_tokens.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.settings,
    required this.selectedPlant,
    required this.isPremiumUnlocked,
    required this.onRemindersChanged,
    required this.onReminderTimeChanged,
    required this.onPlantChanged,
    required this.onUnlockGarden,
  });

  final AppSettings settings;
  final PlantType selectedPlant;
  final bool isPremiumUnlocked;
  final ValueChanged<bool> onRemindersChanged;
  final ValueChanged<TimeOfDay> onReminderTimeChanged;
  final ValueChanged<PlantType> onPlantChanged;
  final VoidCallback onUnlockGarden;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            AppColors.paper,
            AppColors.cream,
          ],
        ),
      ),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: <Widget>[
            Text(
              'PREFERENCES',
              style: theme.textTheme.labelMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'Settings',
              style: theme.textTheme.displayMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'A few gentle controls for your garden rhythm.',
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              'Keep things simple, soft, and easy to change.',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            _SettingsBlock(
              title: 'Daily reminders',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: settings.remindersEnabled,
                    onChanged: onRemindersChanged,
                    title: const Text('Gentle daily reminder'),
                    subtitle: const Text('A soft nudge to plant at least one gratitude.'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    enabled: settings.remindersEnabled,
                    title: const Text('Reminder time'),
                    subtitle: Text(_formatTime(settings.reminderTime)),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: settings.remindersEnabled
                        ? () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: settings.reminderTime,
                            );
                            if (picked != null) {
                              onReminderTimeChanged(picked);
                            }
                          }
                        : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _SettingsBlock(
              title: 'Garden access',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    isPremiumUnlocked
                        ? 'Your garden unlock is active. You’ll be able to plant beyond your first bloom as the garden expands.'
                        : 'Keep tending one plant for free, or unlock your garden to begin planting beyond your first bloom.',
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    isPremiumUnlocked
                        ? 'One-time unlock saved'
                        : 'One-time unlock: £9.99',
                    style: theme.textTheme.bodyMedium,
                  ),
                  if (!isPremiumUnlocked) ...<Widget>[
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.cream,
                          foregroundColor: AppColors.deepLeaf,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                            side: BorderSide(
                              color: AppColors.deepLeaf.withValues(alpha: 0.12),
                            ),
                          ),
                        ),
                        onPressed: onUnlockGarden,
                        child: const Text('Unlock my garden'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _SettingsBlock(
              title: 'Plant style',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SegmentedButton<PlantType>(
                    style: ButtonStyle(
                      backgroundColor: WidgetStateProperty.resolveWith<Color?>(
                        (Set<WidgetState> states) {
                          return states.contains(WidgetState.selected)
                              ? AppColors.moss.withValues(alpha: 0.18)
                              : Colors.white;
                        },
                      ),
                      side: WidgetStateProperty.all(
                        BorderSide(
                          color: AppColors.deepLeaf.withValues(alpha: 0.18),
                        ),
                      ),
                    ),
                    segments: const <ButtonSegment<PlantType>>[
                      ButtonSegment<PlantType>(
                        value: PlantType.flower,
                        label: Text('Flower'),
                        icon: Icon(Icons.local_florist_rounded),
                      ),
                      ButtonSegment<PlantType>(
                        value: PlantType.tree,
                        label: Text('Tree'),
                        icon: Icon(Icons.park_rounded),
                      ),
                    ],
                    selected: <PlantType>{selectedPlant},
                    onSelectionChanged: (Set<PlantType> selection) {
                      onPlantChanged(selection.first);
                    },
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    'You can change your flower or tree anytime without losing your journal.',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }
}

class _SettingsBlock extends StatelessWidget {
  const _SettingsBlock({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: AppColors.deepLeaf.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: theme.textTheme.headlineSmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          child,
        ],
      ),
    );
  }
}
