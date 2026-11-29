import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../models/app_settings.dart';
import '../models/world_type.dart';
import '../theme/app_tokens.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.settings,
    required this.selectedWorld,
    required this.isPremiumUnlocked,
    required this.onRemindersChanged,
    required this.onReminderTimeChanged,
    required this.onWorldChanged,
    required this.onUnlockWorld,
  });

  final AppSettings settings;
  final WorldType selectedWorld;
  final bool isPremiumUnlocked;
  final ValueChanged<bool> onRemindersChanged;
  final ValueChanged<TimeOfDay> onReminderTimeChanged;
  final ValueChanged<WorldType> onWorldChanged;
  final VoidCallback onUnlockWorld;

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
            Text('PREFERENCES', style: theme.textTheme.labelMedium),
            const SizedBox(height: AppSpacing.xs),
            Text('Settings', style: theme.textTheme.displayMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'A few gentle controls for your daily rhythm.',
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
                    subtitle: const Text(
                        'A soft nudge to add at least one gratitude.'),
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
                            final picked = await _showReminderPicker(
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
              title: selectedWorld == WorldType.water
                  ? 'Ocean access'
                  : 'Garden access',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    isPremiumUnlocked
                        ? selectedWorld.unlockedSettingsLine
                        : selectedWorld.unlockSettingsLine,
                    style: theme.textTheme.bodyLarge,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    isPremiumUnlocked
                        ? 'One-time unlock saved'
                        : 'Founding unlock: £9.99',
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
                        onPressed: onUnlockWorld,
                        child: Text(selectedWorld.unlockLabel),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            _SettingsBlock(
              title: 'Your garden',
              child: Text(
                'Three Seeds is a small place to return to: one gratitude at a time, one garden growing slowly.',
                style: theme.textTheme.bodyLarge,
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

  Future<TimeOfDay?> _showReminderPicker({
    required BuildContext context,
    required TimeOfDay initialTime,
  }) async {
    final initialDateTime = DateTime(
      2026,
      1,
      1,
      initialTime.hour,
      initialTime.minute,
    );
    var selectedDateTime = initialDateTime;

    return showModalBottomSheet<TimeOfDay>(
      context: context,
      backgroundColor: AppColors.paper,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (BuildContext context) {
        final theme = Theme.of(context);

        return SizedBox(
          height: 320,
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.md,
                  AppSpacing.lg,
                  AppSpacing.sm,
                ),
                child: Row(
                  children: <Widget>[
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                    Expanded(
                      child: Text(
                        'Reminder time',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop(
                          TimeOfDay(
                            hour: selectedDateTime.hour,
                            minute: selectedDateTime.minute,
                          ),
                        );
                      },
                      child: const Text('Done'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.time,
                  initialDateTime: initialDateTime,
                  use24hFormat: false,
                  onDateTimeChanged: (DateTime value) {
                    selectedDateTime = value;
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// Kept with the shelved Land/Water settings implementation.
// ignore: unused_element
class _WorldToggleButton extends StatelessWidget {
  const _WorldToggleButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      height: 44,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          foregroundColor: AppColors.deepLeaf,
          backgroundColor: selected
              ? AppColors.moss.withValues(alpha: 0.18)
              : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.xs,
            vertical: AppSpacing.sm,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(
              icon,
              size: 18,
              color: AppColors.deepLeaf,
            ),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: AppColors.deepLeaf,
                ),
              ),
            ),
          ],
        ),
      ),
    );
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
          Text(title, style: theme.textTheme.headlineSmall),
          const SizedBox(height: AppSpacing.sm),
          child,
        ],
      ),
    );
  }
}
