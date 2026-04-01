import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';
import '../models/garden_state.dart';
import '../models/journal_entry.dart';
import '../models/plant_instance.dart';
import '../models/plant_type.dart';

class GardenStorage {
  GardenStorage._();

  static const String _gardenStateKey = 'garden_state_v2';
  static const String _selectedPlantKey = 'selected_plant';
  static const String _journalEntriesKey = 'journal_entries';
  static const String _remindersEnabledKey = 'reminders_enabled';
  static const String _reminderHourKey = 'reminder_hour';
  static const String _reminderMinuteKey = 'reminder_minute';

  static final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  static Future<GardenState> load() async {
    final stateJson = await _prefs.getString(_gardenStateKey);
    if (stateJson != null && stateJson.isNotEmpty) {
      return _decodeGardenState(stateJson);
    }

    final selectedPlantValue = await _prefs.getString(_selectedPlantKey);
    final entriesJson = await _prefs.getString(_journalEntriesKey);
    final selectedPlant = _plantTypeFromValue(selectedPlantValue);
    final journalEntries = _decodeEntries(entriesJson);

    if (selectedPlant == null) {
      return GardenState(
        plants: const <PlantInstance>[],
        activePlantId: null,
        journalEntries: journalEntries,
      );
    }

    final firstPlant = PlantInstance(
      id: 'plant-legacy-0',
      type: selectedPlant,
      plantedAt: journalEntries.isEmpty
          ? DateTime.now()
          : journalEntries.last.createdAt,
      positionIndex: 0,
    );

    return GardenState(
      plants: <PlantInstance>[firstPlant],
      activePlantId: firstPlant.id,
      journalEntries: journalEntries
          .map((JournalEntry entry) => entry.copyWith(plantId: firstPlant.id))
          .toList(growable: false),
    );
  }

  static Future<void> save(GardenState state) async {
    final encodedState = jsonEncode(<String, dynamic>{
      'plants': state.plants
          .map((PlantInstance plant) => plant.toJson())
          .toList(growable: false),
      'activePlantId': state.activePlantId,
      'journalEntries': state.journalEntries
          .map((JournalEntry entry) => entry.toJson())
          .toList(growable: false),
      'isPremiumUnlocked': state.isPremiumUnlocked,
      'hasSeenFirstBloomPrompt': state.hasSeenFirstBloomPrompt,
    });

    await _prefs.setString(_gardenStateKey, encodedState);
    await _prefs.remove(_selectedPlantKey);
    await _prefs.remove(_journalEntriesKey);
  }

  static Future<AppSettings> loadSettings() async {
    final remindersEnabled =
        await _prefs.getBool(_remindersEnabledKey) ?? true;
    final reminderHour = await _prefs.getInt(_reminderHourKey) ?? 20;
    final reminderMinute = await _prefs.getInt(_reminderMinuteKey) ?? 0;

    return AppSettings(
      remindersEnabled: remindersEnabled,
      reminderHour: reminderHour,
      reminderMinute: reminderMinute,
    );
  }

  static Future<void> saveSettings(AppSettings settings) async {
    await _prefs.setBool(_remindersEnabledKey, settings.remindersEnabled);
    await _prefs.setInt(_reminderHourKey, settings.reminderHour);
    await _prefs.setInt(_reminderMinuteKey, settings.reminderMinute);
  }

  static PlantType? _plantTypeFromValue(String? value) {
    if (value == null) {
      return null;
    }

    for (final plantType in PlantType.values) {
      if (plantType.name == value) {
        return plantType;
      }
    }

    return null;
  }

  static List<JournalEntry> _decodeEntries(String? rawJson) {
    if (rawJson == null || rawJson.isEmpty) {
      return <JournalEntry>[];
    }

    final decoded = jsonDecode(rawJson) as List<dynamic>;
    return decoded
        .map(
          (dynamic item) =>
              JournalEntry.fromJson(item as Map<String, dynamic>),
        )
        .toList()
      ..sort(
        (JournalEntry left, JournalEntry right) =>
            right.createdAt.compareTo(left.createdAt),
      );
  }

  static GardenState _decodeGardenState(String rawJson) {
    final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
    final plants = (decoded['plants'] as List<dynamic>? ?? <dynamic>[])
        .map(
          (dynamic item) =>
              PlantInstance.fromJson(item as Map<String, dynamic>),
        )
        .toList(growable: false);
    final entries = (decoded['journalEntries'] as List<dynamic>? ?? <dynamic>[])
        .map(
          (dynamic item) =>
              JournalEntry.fromJson(item as Map<String, dynamic>),
        )
        .toList()
      ..sort(
        (JournalEntry left, JournalEntry right) =>
            right.createdAt.compareTo(left.createdAt),
      );

    return GardenState(
      plants: plants,
      activePlantId: decoded['activePlantId'] as String?,
      journalEntries: entries,
      isPremiumUnlocked: decoded['isPremiumUnlocked'] as bool? ?? false,
      hasSeenFirstBloomPrompt:
          decoded['hasSeenFirstBloomPrompt'] as bool? ?? false,
    );
  }
}
