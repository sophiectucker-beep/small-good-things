import 'journal_entry.dart';
import 'life_instance.dart';
import 'life_type.dart';
import 'world_type.dart';

class GardenState {
  const GardenState({
    required this.lives,
    required this.activeLifeId,
    required this.journalEntries,
    this.preferredWorld,
    this.isPremiumUnlocked = false,
    this.hasSeenFirstBloomPrompt = false,
  });

  factory GardenState.initial() {
    return const GardenState(
      lives: <LifeInstance>[],
      activeLifeId: null,
      journalEntries: <JournalEntry>[],
    );
  }

  final List<LifeInstance> lives;
  final String? activeLifeId;
  final List<JournalEntry> journalEntries;
  final WorldType? preferredWorld;
  final bool isPremiumUnlocked;
  final bool hasSeenFirstBloomPrompt;

  int get lifeCount => lives.length;

  List<LifeInstance> get gardenLives => lives
      .where((LifeInstance life) => life.type.worldType == WorldType.land)
      .toList(growable: false);

  int get gardenLifeCount => gardenLives.length;

  LifeInstance? get activeLife {
    if (activeLifeId == null) {
      return lives.isEmpty ? null : lives.first;
    }

    for (final life in lives) {
      if (life.id == activeLifeId) {
        return life;
      }
    }

    return lives.isEmpty ? null : lives.first;
  }

  LifeType? get selectedLife => activeLife?.type;

  String get selectedLifeLabel => selectedLife?.label ?? 'Life';

  String get selectedLifeLabelLower => selectedLifeLabel.toLowerCase();

  WorldType? get selectedWorld => selectedLife?.worldType ?? preferredWorld;

  List<LifeType> availableNextTypesForWorld(WorldType worldType) {
    final ownedTypes = lives
        .where((LifeInstance life) => life.type.worldType == worldType)
        .map((LifeInstance life) => life.type)
        .toSet();

    return worldType.availableTypes
        .where((LifeType type) => !ownedTypes.contains(type))
        .toList(growable: false);
  }

  bool get hasAvailableNextTypes {
    final world = selectedWorld;
    if (world == null) {
      return false;
    }
    return availableNextTypesForWorld(world).isNotEmpty;
  }

  bool get canAddAnotherLife =>
      isPremiumUnlocked && growthStageIndex >= 3 && hasAvailableNextTypes;

  bool get canUnlockWorld => !isPremiumUnlocked && growthStageIndex >= 3;

  bool get currentWorldCollectionComplete {
    final world = selectedWorld;
    if (world == null) {
      return false;
    }

    return isPremiumUnlocked &&
        growthStageIndex >= 3 &&
        availableNextTypesForWorld(world).isEmpty;
  }

  DateTime? get lastGratitudeAt {
    final entries = _entriesForActiveLife();
    return entries.isEmpty ? null : entries.first.createdAt;
  }

  DateTime? lastGratitudeAtForLife(String lifeId) {
    final entries = entriesForLife(lifeId);
    return entries.isEmpty ? null : entries.first.createdAt;
  }

  int get totalGratitudesLogged => journalEntries.length;

  int daysSinceLastCare(DateTime now) {
    if (lastGratitudeAt == null) {
      return 0;
    }

    final last = DateTime(
      lastGratitudeAt!.year,
      lastGratitudeAt!.month,
      lastGratitudeAt!.day,
    );
    final current = DateTime(now.year, now.month, now.day);
    return current.difference(last).inDays;
  }

  int daysSinceLastCareForLife(String lifeId, DateTime now) {
    final last = lastGratitudeAtForLife(lifeId);
    if (last == null) {
      return 0;
    }

    final normalizedLast = DateTime(last.year, last.month, last.day);
    final current = DateTime(now.year, now.month, now.day);
    return current.difference(normalizedLast).inDays;
  }

  List<JournalEntry> entriesForLife(String lifeId) {
    return journalEntries
        .where((JournalEntry entry) => entry.lifeId == lifeId)
        .toList(growable: false)
      ..sort(
        (JournalEntry left, JournalEntry right) =>
            right.createdAt.compareTo(left.createdAt),
      );
  }

  List<JournalEntry> entriesForDay(DateTime day) {
    final activeId = activeLife?.id;
    return journalEntries
        .where(
          (JournalEntry entry) =>
              entry.lifeId == activeId && _isSameDay(entry.createdAt, day),
        )
        .toList(growable: false);
  }

  int todaysCount(DateTime now) => entriesForDay(now).length;

  bool hasAura(DateTime now) => todaysCount(now) >= 3;

  int remainingGratitudes(DateTime now) => 3 - todaysCount(now);

  bool canAddMoreToday(DateTime now) => todaysCount(now) < 3;

  int get daysNourished {
    final uniqueDays = <String>{};
    for (final entry in _entriesForActiveLife()) {
      final dayKey =
          '${entry.createdAt.year}-${entry.createdAt.month}-${entry.createdAt.day}';
      uniqueDays.add(dayKey);
    }
    return uniqueDays.length;
  }

  int daysNourishedForLife(String lifeId) {
    final uniqueDays = <String>{};
    for (final entry in entriesForLife(lifeId)) {
      final dayKey =
          '${entry.createdAt.year}-${entry.createdAt.month}-${entry.createdAt.day}';
      uniqueDays.add(dayKey);
    }
    return uniqueDays.length;
  }

  int get growthStageIndex {
    final baseStage = daysNourished ~/ 4;
    return baseStage.clamp(0, 3);
  }

  int growthStageIndexForLife(String lifeId) {
    final baseStage = daysNourishedForLife(lifeId) ~/ 4;
    return baseStage.clamp(0, 3);
  }

  int get daysUntilNextGrowthStage {
    if (growthStageIndex >= 3) {
      return 0;
    }

    final nextThreshold = (growthStageIndex + 1) * 4;
    final remaining = nextThreshold - daysNourished;
    return remaining.clamp(0, 4);
  }

  double get stageProgress {
    if (growthStageIndex >= 3) {
      return 1;
    }

    final progressInStage = daysNourished % 4;
    return progressInStage / 4;
  }

  int currentCareStreak(DateTime now) {
    final activeEntries = _entriesForActiveLife();
    if (activeEntries.isEmpty) {
      return 0;
    }

    final caredDays = <DateTime>{};
    for (final entry in activeEntries) {
      caredDays.add(
        DateTime(
          entry.createdAt.year,
          entry.createdAt.month,
          entry.createdAt.day,
        ),
      );
    }

    var cursor = DateTime(now.year, now.month, now.day);
    var streak = 0;

    while (caredDays.contains(cursor)) {
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    return streak;
  }

  String stageLabel(DateTime now) {
    final daysMissed = daysSinceLastCare(now);
    return _stageLabel(growthStageIndex, daysMissed);
  }

  String stageLabelForLife(String lifeId, DateTime now) {
    final daysMissed = daysSinceLastCareForLife(lifeId, now);
    final stage = growthStageIndexForLife(lifeId);
    return _stageLabel(stage, daysMissed);
  }

  String _stageLabel(int stage, int daysMissed) {
    if (daysMissed >= 21) {
      return 'Withering';
    }
    if (daysMissed >= 14) {
      return 'Gnarled';
    }
    if (daysMissed >= 7) {
      return 'Drooping';
    }

    return switch (stage) {
      0 => 'Seed',
      1 => 'Sprout',
      2 => 'Bud',
      _ => 'Blooming',
    };
  }

  String wellnessMessage(DateTime now) {
    final count = todaysCount(now);
    final daysMissed = daysSinceLastCare(now);

    if (daysMissed >= 14) {
      return 'A little care will help it slowly come back to life.';
    }
    if (daysMissed >= 7) {
      return 'Some petals and leaves have started to fall.';
    }
    if (count == 3) {
      return 'Your little life is glowing today.';
    }
    if (count == 2) {
      return 'It feels extra nourished today.';
    }
    if (count == 1) {
      return selectedWorld == WorldType.water
          ? 'Your ocean is gently cared for today.'
          : 'Your garden is gently cared for today.';
    }

    return selectedWorld == WorldType.water
        ? 'Add at least one gratitude today to keep it gently thriving.'
        : 'Add at least one gratitude today to keep it gently thriving.';
  }

  GardenState selectWorld(WorldType worldType) {
    return selectLife(worldType.starterType);
  }

  GardenState activateGarden({required DateTime now}) {
    final existingGardenLife = gardenLives.isEmpty ? null : gardenLives.first;
    if (existingGardenLife != null) {
      return focusLife(existingGardenLife.id);
    }
    if (lives.isEmpty) {
      return this;
    }
    return addLife(LifeType.flower, now: now);
  }

  GardenState selectLife(LifeType lifeType) {
    if (lives.isEmpty) {
      final life = LifeInstance(
        id: 'life-${DateTime.now().microsecondsSinceEpoch}',
        type: lifeType,
        plantedAt: DateTime.now(),
        positionIndex: 0,
      );
      return GardenState(
        lives: <LifeInstance>[life],
        activeLifeId: life.id,
        journalEntries: journalEntries,
        preferredWorld: lifeType.worldType,
        isPremiumUnlocked: isPremiumUnlocked,
        hasSeenFirstBloomPrompt: hasSeenFirstBloomPrompt,
      );
    }

    final currentActive = activeLife;
    if (currentActive == null) {
      return this;
    }

    final nextLives = lives
        .map(
          (LifeInstance life) => life.id == currentActive.id
              ? life.copyWith(type: lifeType)
              : life,
        )
        .toList(growable: false);

    return GardenState(
      lives: nextLives,
      activeLifeId: currentActive.id,
      journalEntries: journalEntries,
      preferredWorld: lifeType.worldType,
      isPremiumUnlocked: isPremiumUnlocked,
      hasSeenFirstBloomPrompt: hasSeenFirstBloomPrompt,
    );
  }

  GardenState addGratitude(String gratitude, {required DateTime now}) {
    final trimmed = gratitude.trim();
    final activeId = activeLife?.id;
    if (trimmed.isEmpty || !canAddMoreToday(now) || activeId == null) {
      return this;
    }

    final entry = JournalEntry(
      id: now.microsecondsSinceEpoch.toString(),
      text: trimmed,
      createdAt: now,
      lifeId: activeId,
    );

    return GardenState(
      lives: lives,
      activeLifeId: activeLifeId,
      journalEntries: <JournalEntry>[entry, ...journalEntries]..sort(
          (JournalEntry left, JournalEntry right) =>
              right.createdAt.compareTo(left.createdAt),
        ),
      preferredWorld: preferredWorld,
      isPremiumUnlocked: isPremiumUnlocked,
      hasSeenFirstBloomPrompt: hasSeenFirstBloomPrompt,
    );
  }

  GardenState addLife(LifeType lifeType, {required DateTime now}) {
    final newLife = LifeInstance(
      id: 'life-${now.microsecondsSinceEpoch}',
      type: lifeType,
      plantedAt: now,
      positionIndex: lives.length,
    );

    return GardenState(
      lives: <LifeInstance>[...lives, newLife],
      activeLifeId: newLife.id,
      journalEntries: journalEntries,
      preferredWorld: lifeType.worldType,
      isPremiumUnlocked: isPremiumUnlocked,
      hasSeenFirstBloomPrompt: hasSeenFirstBloomPrompt,
    );
  }

  GardenState focusLife(String lifeId) {
    final exists = lives.any((LifeInstance life) => life.id == lifeId);
    if (!exists) {
      return this;
    }

    final nextLife = lives.firstWhere((LifeInstance life) => life.id == lifeId);
    return copyWith(
      activeLifeId: lifeId,
      preferredWorld: nextLife.type.worldType,
    );
  }

  GardenState copyWith({
    List<LifeInstance>? lives,
    String? activeLifeId,
    bool clearActiveLifeId = false,
    List<JournalEntry>? journalEntries,
    WorldType? preferredWorld,
    bool clearPreferredWorld = false,
    bool? isPremiumUnlocked,
    bool? hasSeenFirstBloomPrompt,
  }) {
    return GardenState(
      lives: lives ?? this.lives,
      activeLifeId:
          clearActiveLifeId ? null : (activeLifeId ?? this.activeLifeId),
      journalEntries: journalEntries ?? this.journalEntries,
      preferredWorld:
          clearPreferredWorld ? null : (preferredWorld ?? this.preferredWorld),
      isPremiumUnlocked: isPremiumUnlocked ?? this.isPremiumUnlocked,
      hasSeenFirstBloomPrompt:
          hasSeenFirstBloomPrompt ?? this.hasSeenFirstBloomPrompt,
    );
  }

  List<JournalEntry> _entriesForActiveLife() {
    final activeId = activeLife?.id;
    if (activeId == null) {
      return const <JournalEntry>[];
    }

    return entriesForLife(activeId);
  }

  static bool _isSameDay(DateTime? left, DateTime right) {
    if (left == null) {
      return false;
    }
    return left.year == right.year &&
        left.month == right.month &&
        left.day == right.day;
  }
}
