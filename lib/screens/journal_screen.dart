import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/garden_state.dart';
import '../models/journal_entry.dart';
import '../models/life_type.dart';
import '../models/world_type.dart';
import 'world_scene_screen.dart';
import '../theme/app_tokens.dart';

enum _JournalViewMode {
  list,
  calendar,
}

class JournalScreen extends StatefulWidget {
  const JournalScreen({
    super.key,
    required this.gardenState,
    required this.currentDateTime,
    required this.onFocusLife,
    required this.onUnlockWorld,
  });

  final GardenState gardenState;
  final DateTime currentDateTime;
  final ValueChanged<String> onFocusLife;
  final VoidCallback onUnlockWorld;

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  _JournalViewMode _viewMode = _JournalViewMode.list;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeLife = widget.gardenState.activeLife;
    final entries = activeLife == null
        ? widget.gardenState.journalEntries
        : widget.gardenState.entriesForLife(activeLife.id);
    final groupedEntries = _groupEntriesByDay(entries);
    final world = widget.gardenState.selectedWorld ?? WorldType.land;
    final activeLifeLabel = widget.gardenState.selectedLifeLabel;
    final activeLifeLower = widget.gardenState.selectedLifeLabelLower;
    final gardenLives = widget.gardenState.gardenLives;
    final isCollectionComplete =
        widget.gardenState.currentWorldCollectionComplete;
    final canUnlockWorld = widget.gardenState.canUnlockWorld;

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
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.lg,
            AppSpacing.lg,
            0,
          ),
          child: entries.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Text(
                        'MEMORY',
                        style: theme.textTheme.labelMedium,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Journal',
                        style: theme.textTheme.displayMedium,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        'Your notes for this $activeLifeLower will collect here over time.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge,
                      ),
                    ],
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'MEMORY',
                      style: theme.textTheme.labelMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Journal',
                      style: theme.textTheme.displayMedium,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'A quiet place for the $activeLifeLower you are tending right now.',
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    if (widget.gardenState.gardenLifeCount > 1) ...<Widget>[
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
                                life.id == widget.gardenState.activeLifeId;

                            return ChoiceChip(
                              label: Text(life.type.label),
                              selected: isSelected,
                              onSelected: (_) => widget.onFocusLife(life.id),
                              labelStyle: theme.textTheme.bodyMedium?.copyWith(
                                color: isSelected
                                    ? AppColors.paper
                                    : AppColors.deepLeaf,
                                fontFamily:
                                    GoogleFonts.cormorantGaramond().fontFamily,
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
                      const SizedBox(height: AppSpacing.sm),
                    ],
                    Text(
                      activeLifeLabel,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontFamily: GoogleFonts.cormorantGaramond().fontFamily,
                        fontStyle: FontStyle.italic,
                        color: AppColors.deepLeaf,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      '${entries.length} gratitude${entries.length == 1 ? '' : 's'} across ${groupedEntries.length} day${groupedEntries.length == 1 ? '' : 's'}',
                      style: theme.textTheme.bodyMedium,
                    ),
                    if (isCollectionComplete) ...<Widget>[
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        world == WorldType.water
                            ? 'Your first ocean collection is complete for now.'
                            : 'Your first garden collection is complete for now.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontFamily:
                              GoogleFonts.cormorantGaramond().fontFamily,
                          fontStyle: FontStyle.italic,
                          color: AppColors.deepLeaf.withValues(alpha: 0.72),
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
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
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => WorldSceneScreen(
                                gardenState: widget.gardenState,
                                currentDateTime: widget.currentDateTime,
                                onFocusLife: widget.onFocusLife,
                              ),
                            ),
                          );
                        },
                        child: Text(
                          world == WorldType.water
                              ? 'View my ocean'
                              : 'View my garden',
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontFamily:
                                GoogleFonts.cormorantGaramond().fontFamily,
                            fontWeight: FontWeight.w600,
                            color: AppColors.deepLeaf,
                          ),
                        ),
                      ),
                    ),
                    if (canUnlockWorld) ...<Widget>[
                      const SizedBox(height: AppSpacing.md),
                      _JournalUnlockCard(
                        world: world,
                        onUnlockWorld: widget.onUnlockWorld,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    _JournalViewToggle(
                      viewMode: _viewMode,
                      onChanged: (_JournalViewMode mode) {
                        setState(() {
                          _viewMode = mode;
                        });
                      },
                    ),
                    if (_viewMode == _JournalViewMode.calendar) ...<Widget>[
                      const SizedBox(height: AppSpacing.lg),
                      _RhythmStrip(
                        entries: entries,
                        currentDateTime: widget.currentDateTime,
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    Expanded(
                      child: ListView.separated(
                        itemCount: groupedEntries.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: AppSpacing.md),
                        itemBuilder: (BuildContext context, int index) {
                          final dayGroup = groupedEntries[index];
                          return Card(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    _formatDate(
                                        dayGroup.date, widget.currentDateTime),
                                    style:
                                        theme.textTheme.headlineSmall?.copyWith(
                                      fontFamily:
                                          GoogleFonts.cormorantGaramond()
                                              .fontFamily,
                                      fontStyle: FontStyle.italic,
                                      color: AppColors.deepLeaf,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  for (var itemIndex = 0;
                                      itemIndex < dayGroup.entries.length;
                                      itemIndex++) ...<Widget>[
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: 5,
                                            right: AppSpacing.sm,
                                          ),
                                          child: Container(
                                            width: 7,
                                            height: 7,
                                            decoration: const BoxDecoration(
                                              color: AppColors.petalRose,
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: Text(
                                            dayGroup.entries[itemIndex].text,
                                            style: theme.textTheme.bodyLarge,
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (itemIndex !=
                                        dayGroup.entries.length - 1)
                                      const SizedBox(height: AppSpacing.sm),
                                  ],
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  List<_JournalDayGroup> _groupEntriesByDay(List<JournalEntry> sourceEntries) {
    final Map<String, List<JournalEntry>> grouped =
        <String, List<JournalEntry>>{};

    for (final entry in sourceEntries) {
      final date = DateTime(
        entry.createdAt.year,
        entry.createdAt.month,
        entry.createdAt.day,
      );
      final key = date.toIso8601String();
      grouped.putIfAbsent(key, () => <JournalEntry>[]).add(entry);
    }

    return grouped.entries.map((MapEntry<String, List<JournalEntry>> item) {
      final dayEntries = <JournalEntry>[...item.value]..sort(
          (JournalEntry left, JournalEntry right) =>
              left.createdAt.compareTo(right.createdAt),
        );

      return _JournalDayGroup(
        date: DateTime.parse(item.key),
        entries: dayEntries,
      );
    }).toList()
      ..sort(
        (_JournalDayGroup left, _JournalDayGroup right) =>
            right.date.compareTo(left.date),
      );
  }

  String _formatDate(DateTime date, DateTime now) {
    final normalizedDate = DateTime(date.year, date.month, date.day);
    final normalizedNow = DateTime(now.year, now.month, now.day);
    final difference = normalizedNow.difference(normalizedDate).inDays;

    if (difference == 0) {
      return 'Today';
    }
    if (difference == 1) {
      return 'Yesterday';
    }
    if (difference > 1 && difference < 7) {
      const weekdays = <String>[
        'Monday',
        'Tuesday',
        'Wednesday',
        'Thursday',
        'Friday',
        'Saturday',
        'Sunday',
      ];
      return weekdays[date.weekday - 1];
    }

    const months = <String>[
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }
}

class _JournalUnlockCard extends StatelessWidget {
  const _JournalUnlockCard({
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
            world == WorldType.water
                ? 'Your ocean can open here.'
                : 'Your garden can open here.',
            style: theme.textTheme.titleLarge?.copyWith(
              fontFamily: GoogleFonts.cormorantGaramond().fontFamily,
              color: AppColors.deepLeaf,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            world == WorldType.water
                ? 'You can keep tending this one swimmer for free, or unlock your ocean and begin growing something new beside it.'
                : 'You can keep tending this one bloom for free, or unlock your garden and begin growing something new beside it.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            'Founding unlock: £9.99',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontFamily: GoogleFonts.cormorantGaramond().fontFamily,
              fontStyle: FontStyle.italic,
              color: AppColors.deepLeaf.withValues(alpha: 0.72),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: onUnlockWorld,
              style: TextButton.styleFrom(
                foregroundColor: AppColors.deepLeaf,
                padding: EdgeInsets.zero,
              ),
              child: Text(
                world.unlockLabel,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontFamily: GoogleFonts.cormorantGaramond().fontFamily,
                  fontStyle: FontStyle.italic,
                  color: AppColors.deepLeaf,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _JournalViewToggle extends StatelessWidget {
  const _JournalViewToggle({
    required this.viewMode,
    required this.onChanged,
  });

  final _JournalViewMode viewMode;
  final ValueChanged<_JournalViewMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.paper,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: AppColors.deepLeaf.withValues(alpha: 0.08),
        ),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: _JournalToggleChip(
              label: 'List',
              selected: viewMode == _JournalViewMode.list,
              onTap: () => onChanged(_JournalViewMode.list),
            ),
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: _JournalToggleChip(
              label: 'Calendar',
              selected: viewMode == _JournalViewMode.calendar,
              onTap: () => onChanged(_JournalViewMode.calendar),
            ),
          ),
        ],
      ),
    );
  }
}

class _JournalToggleChip extends StatelessWidget {
  const _JournalToggleChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.cream.withValues(alpha: 0.96)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Center(
            child: Text(
              label,
              style: selected
                  ? theme.textTheme.titleMedium?.copyWith(
                      fontFamily: GoogleFonts.cormorantGaramond().fontFamily,
                      color: AppColors.deepLeaf,
                    )
                  : theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.ink.withValues(alpha: 0.68),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RhythmStrip extends StatelessWidget {
  const _RhythmStrip({
    required this.entries,
    required this.currentDateTime,
  });

  final List<JournalEntry> entries;
  final DateTime currentDateTime;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dayCounts = <String, int>{};

    for (final entry in entries) {
      final day = DateTime(
        entry.createdAt.year,
        entry.createdAt.month,
        entry.createdAt.day,
      );
      final key = day.toIso8601String();
      dayCounts[key] = (dayCounts[key] ?? 0) + 1;
    }

    final days = List<DateTime>.generate(28, (int index) {
      final day = currentDateTime.subtract(Duration(days: 27 - index));
      return DateTime(day.year, day.month, day.day);
    });
    const weekdayLabels = <String>['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.md,
      ),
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
            'Rhythm',
            style: theme.textTheme.titleLarge?.copyWith(
              fontFamily: GoogleFonts.cormorantGaramond().fontFamily,
              fontStyle: FontStyle.italic,
              color: AppColors.deepLeaf,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'A soft view of the last four weeks.',
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: weekdayLabels
                .map(
                  (String label) => Expanded(
                    child: Center(
                      child: Text(
                        label,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: AppColors.ink.withValues(alpha: 0.42),
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: AppSpacing.sm),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: days.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: AppSpacing.sm,
              crossAxisSpacing: AppSpacing.sm,
              childAspectRatio: 0.76,
            ),
            itemBuilder: (BuildContext context, int index) {
              final day = days[index];
              final count = dayCounts[day.toIso8601String()] ?? 0;
              return _RhythmDay(
                day: day,
                count: count,
                isToday: _isSameDay(day, currentDateTime),
              );
            },
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Less',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              for (final level in <int>[0, 1, 2, 3]) ...<Widget>[
                _RhythmLegendDot(count: level),
                if (level != 3) const SizedBox(width: AppSpacing.xs),
              ],
              const SizedBox(width: AppSpacing.sm),
              Text(
                'More',
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        ],
      ),
    );
  }

  bool _isSameDay(DateTime left, DateTime right) {
    return left.year == right.year &&
        left.month == right.month &&
        left.day == right.day;
  }
}

class _RhythmDay extends StatelessWidget {
  const _RhythmDay({
    required this.day,
    required this.count,
    required this.isToday,
  });

  final DateTime day;
  final int count;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final fill = switch (count) {
      0 => AppColors.deepLeaf.withValues(alpha: 0.06),
      1 => AppColors.moss.withValues(alpha: 0.22),
      2 => AppColors.deepLeaf.withValues(alpha: 0.34),
      _ => AppColors.glow.withValues(alpha: 0.72),
    };

    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: isToday
            ? AppColors.cream.withValues(alpha: 0.95)
            : AppColors.cream.withValues(alpha: 0.48),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isToday
              ? AppColors.deepLeaf.withValues(alpha: 0.3)
              : AppColors.deepLeaf.withValues(alpha: 0.08),
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: fill,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            '${day.day}',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: isToday ? FontWeight.w800 : FontWeight.w700,
              color: isToday
                  ? AppColors.deepLeaf
                  : AppColors.ink.withValues(alpha: 0.76),
            ),
          ),
        ],
      ),
    );
  }
}

class _RhythmLegendDot extends StatelessWidget {
  const _RhythmLegendDot({
    required this.count,
  });

  final int count;

  @override
  Widget build(BuildContext context) {
    final fill = switch (count) {
      0 => AppColors.deepLeaf.withValues(alpha: 0.06),
      1 => AppColors.moss.withValues(alpha: 0.22),
      2 => AppColors.deepLeaf.withValues(alpha: 0.34),
      _ => AppColors.glow.withValues(alpha: 0.72),
    };

    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        color: fill,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _JournalDayGroup {
  const _JournalDayGroup({
    required this.date,
    required this.entries,
  });

  final DateTime date;
  final List<JournalEntry> entries;
}
