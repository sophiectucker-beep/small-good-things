import 'journal_entry.dart';
import 'plant_instance.dart';
import 'plant_type.dart';

class GardenState {
  const GardenState({
    required this.plants,
    required this.activePlantId,
    required this.journalEntries,
    this.isPremiumUnlocked = false,
    this.hasSeenFirstBloomPrompt = false,
  });

  factory GardenState.initial() {
    return const GardenState(
      plants: <PlantInstance>[],
      activePlantId: null,
      journalEntries: <JournalEntry>[],
    );
  }

  final List<PlantInstance> plants;
  final String? activePlantId;
  final List<JournalEntry> journalEntries;
  final bool isPremiumUnlocked;
  final bool hasSeenFirstBloomPrompt;

  int get plantCount => plants.length;

  bool get canPlantAnother => isPremiumUnlocked && growthStageIndex >= 5;

  PlantInstance? get activePlant {
    if (activePlantId == null) {
      return plants.isEmpty ? null : plants.first;
    }

    for (final plant in plants) {
      if (plant.id == activePlantId) {
        return plant;
      }
    }

    return plants.isEmpty ? null : plants.first;
  }

  PlantType? get selectedPlant => activePlant?.type;

  DateTime? get lastGratitudeAt {
    final entries = _entriesForActivePlant();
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

  List<JournalEntry> entriesForDay(DateTime day) {
    final activeId = activePlant?.id;
    return journalEntries
        .where(
          (JournalEntry entry) =>
              entry.plantId == activeId && _isSameDay(entry.createdAt, day),
        )
        .toList(growable: false);
  }

  int todaysCount(DateTime now) => entriesForDay(now).length;

  bool hasAura(DateTime now) => todaysCount(now) >= 3;

  int remainingGratitudes(DateTime now) => 3 - todaysCount(now);

  bool canAddMoreToday(DateTime now) => todaysCount(now) < 3;

  int get daysNourished {
    final uniqueDays = <String>{};
    for (final entry in _entriesForActivePlant()) {
      final dayKey = '${entry.createdAt.year}-${entry.createdAt.month}-${entry.createdAt.day}';
      uniqueDays.add(dayKey);
    }
    return uniqueDays.length;
  }

  int get growthStageIndex {
    final baseStage = daysNourished ~/ 4;
    return baseStage.clamp(0, 5);
  }

  int get daysUntilNextGrowthStage {
    if (growthStageIndex >= 5) {
      return 0;
    }

    final nextThreshold = (growthStageIndex + 1) * 4;
    final remaining = nextThreshold - daysNourished;
    return remaining.clamp(0, 4);
  }

  double get stageProgress {
    if (growthStageIndex >= 5) {
      return 1;
    }

    final progressInStage = daysNourished % 4;
    return progressInStage / 4;
  }

  int currentCareStreak(DateTime now) {
    final activeEntries = _entriesForActivePlant();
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
    if (daysMissed >= 21) {
      return 'Withering';
    }
    if (daysMissed >= 14) {
      return 'Gnarled';
    }
    if (daysMissed >= 7) {
      return 'Drooping';
    }

    return switch (growthStageIndex) {
      0 => 'Seedling',
      1 => 'Sprouting',
      2 => 'Growing',
      3 => 'Established',
      4 => 'Mature',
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
      return 'Your plant is glowing today.';
    }
    if (count == 2) {
      return 'It feels extra nourished today.';
    }
    if (count == 1) {
      return 'Your garden is gently cared for today.';
    }

    return 'Plant at least one gratitude today to keep it thriving.';
  }

  GardenState selectPlant(PlantType plantType) {
    if (plants.isEmpty) {
      final plant = PlantInstance(
        id: 'plant-${DateTime.now().microsecondsSinceEpoch}',
        type: plantType,
        plantedAt: DateTime.now(),
        positionIndex: 0,
      );
      return GardenState(
        plants: <PlantInstance>[plant],
        activePlantId: plant.id,
        journalEntries: journalEntries,
        isPremiumUnlocked: isPremiumUnlocked,
        hasSeenFirstBloomPrompt: hasSeenFirstBloomPrompt,
      );
    }

    final currentActive = activePlant;
    if (currentActive == null) {
      return this;
    }

    final nextPlants = plants
        .map(
          (PlantInstance plant) => plant.id == currentActive.id
              ? plant.copyWith(type: plantType)
              : plant,
        )
        .toList(growable: false);

    return GardenState(
      plants: nextPlants,
      activePlantId: currentActive.id,
      journalEntries: journalEntries,
      isPremiumUnlocked: isPremiumUnlocked,
      hasSeenFirstBloomPrompt: hasSeenFirstBloomPrompt,
    );
  }

  GardenState addGratitude(String gratitude, {required DateTime now}) {
    final trimmed = gratitude.trim();
    final activeId = activePlant?.id;
    if (trimmed.isEmpty || !canAddMoreToday(now) || activeId == null) {
      return this;
    }

    final entry = JournalEntry(
      id: now.microsecondsSinceEpoch.toString(),
      text: trimmed,
      createdAt: now,
      plantId: activeId,
    );

    return GardenState(
      plants: plants,
      activePlantId: activePlantId,
      journalEntries: <JournalEntry>[entry, ...journalEntries]
        ..sort(
          (JournalEntry left, JournalEntry right) =>
              right.createdAt.compareTo(left.createdAt),
        ),
      isPremiumUnlocked: isPremiumUnlocked,
      hasSeenFirstBloomPrompt: hasSeenFirstBloomPrompt,
    );
  }

  GardenState addPlant(PlantType plantType, {required DateTime now}) {
    final newPlant = PlantInstance(
      id: 'plant-${now.microsecondsSinceEpoch}',
      type: plantType,
      plantedAt: now,
      positionIndex: plants.length,
    );

    return GardenState(
      plants: <PlantInstance>[...plants, newPlant],
      activePlantId: newPlant.id,
      journalEntries: journalEntries,
      isPremiumUnlocked: isPremiumUnlocked,
      hasSeenFirstBloomPrompt: hasSeenFirstBloomPrompt,
    );
  }

  GardenState focusPlant(String plantId) {
    final exists = plants.any((PlantInstance plant) => plant.id == plantId);
    if (!exists) {
      return this;
    }

    return copyWith(activePlantId: plantId);
  }

  GardenState copyWith({
    List<PlantInstance>? plants,
    String? activePlantId,
    bool clearActivePlantId = false,
    List<JournalEntry>? journalEntries,
    bool? isPremiumUnlocked,
    bool? hasSeenFirstBloomPrompt,
  }) {
    return GardenState(
      plants: plants ?? this.plants,
      activePlantId: clearActivePlantId
          ? null
          : (activePlantId ?? this.activePlantId),
      journalEntries: journalEntries ?? this.journalEntries,
      isPremiumUnlocked: isPremiumUnlocked ?? this.isPremiumUnlocked,
      hasSeenFirstBloomPrompt:
          hasSeenFirstBloomPrompt ?? this.hasSeenFirstBloomPrompt,
    );
  }

  List<JournalEntry> _entriesForActivePlant() {
    final activeId = activePlant?.id;
    if (activeId == null) {
      return const <JournalEntry>[];
    }

    return journalEntries
        .where((JournalEntry entry) => entry.plantId == activeId)
        .toList(growable: false);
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
