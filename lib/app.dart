import 'dart:async';

import 'package:flutter/material.dart';

import 'data/daily_quotes.dart';
import 'models/app_settings.dart';
import 'models/garden_state.dart';
import 'models/plant_type.dart';
import 'screens/home_screen.dart';
import 'screens/journal_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/settings_screen.dart';
import 'services/garden_storage.dart';
import 'services/notification_service.dart';
import 'theme/app_tokens.dart';
import 'theme/app_theme.dart';
import 'widgets/three_seeds_wordmark.dart';

class ThreeSeedsApp extends StatefulWidget {
  const ThreeSeedsApp({super.key});

  @override
  State<ThreeSeedsApp> createState() => _ThreeSeedsAppState();
}

class _ThreeSeedsAppState extends State<ThreeSeedsApp> {
  GardenState _gardenState = GardenState.initial();
  AppSettings _settings = AppSettings.defaults();
  bool _isLoading = true;
  int _currentTabIndex = 0;
  String? _milestoneMessage;
  int _milestoneToken = 0;
  DateTime _currentDateTime = DateTime.now();
  Timer? _clockTimer;

  @override
  void initState() {
    super.initState();
    _startClock();
    _loadGardenState();
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    super.dispose();
  }

  void _startClock() {
    _clockTimer?.cancel();
    _clockTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _currentDateTime = DateTime.now();
      });
    });
  }

  Future<void> _loadGardenState() async {
    final savedState = await GardenStorage.load();
    final savedSettings = await GardenStorage.loadSettings();
    await NotificationService.initialize();
    if (savedState.selectedPlant != null) {
      await NotificationService.ensureDailyReminderScheduled(savedSettings);
    }
    if (!mounted) {
      return;
    }

    setState(() {
      _gardenState = savedState;
      _settings = savedSettings;
      _isLoading = false;
    });
  }

  Future<void> _persistGardenState(GardenState nextState) async {
    await GardenStorage.save(nextState);
  }

  Future<void> _persistSettings(AppSettings nextSettings) async {
    await GardenStorage.saveSettings(nextSettings);
  }

  Future<void> _selectPlant(PlantType plantType) async {
    final nextState = _gardenState.selectPlant(plantType);
    setState(() {
      _gardenState = nextState;
    });
    await _persistGardenState(nextState);
    await NotificationService.requestPermissions();
    await NotificationService.ensureDailyReminderScheduled(_settings);
  }

  Future<void> _addGratitude(String gratitude) async {
    final previousStageIndex = _gardenState.growthStageIndex;
    final nextState = _gardenState.addGratitude(
      gratitude,
      now: DateTime.now(),
    );
    setState(() {
      _gardenState = nextState;
    });
    await _persistGardenState(nextState);
    await NotificationService.ensureDailyReminderScheduled(_settings);

    if (nextState.growthStageIndex > previousStageIndex) {
      _showMilestone('Your plant reached ${nextState.stageLabel(DateTime.now())}.');
    }

    if (previousStageIndex < 5 &&
        nextState.growthStageIndex >= 5 &&
        !nextState.hasSeenFirstBloomPrompt &&
        !nextState.isPremiumUnlocked) {
      await _showFirstBloomPrompt(nextState);
    }
  }

  void _showMilestone(String message) {
    final token = ++_milestoneToken;
    setState(() {
      _milestoneMessage = message;
    });

    Future<void>.delayed(const Duration(milliseconds: 2200), () {
      if (!mounted || token != _milestoneToken) {
        return;
      }
      setState(() {
        _milestoneMessage = null;
      });
    });
  }

  Future<void> _updateReminderEnabled(bool enabled) async {
    final nextSettings = _settings.copyWith(remindersEnabled: enabled);
    setState(() {
      _settings = nextSettings;
    });
    await _persistSettings(nextSettings);
    if (enabled) {
      await NotificationService.requestPermissions();
      await NotificationService.ensureDailyReminderScheduled(nextSettings);
    } else {
      await NotificationService.cancelDailyReminder();
    }
  }

  Future<void> _updateReminderTime(TimeOfDay time) async {
    final nextSettings = _settings.copyWith(
      reminderHour: time.hour,
      reminderMinute: time.minute,
    );
    setState(() {
      _settings = nextSettings;
    });
    await _persistSettings(nextSettings);
    await NotificationService.ensureDailyReminderScheduled(nextSettings);
  }

  Future<void> _changePlantFromSettings(PlantType plantType) async {
    final nextState = _gardenState.selectPlant(plantType);
    setState(() {
      _gardenState = nextState;
    });
    await _persistGardenState(nextState);
  }

  Future<void> _unlockGardenPremium() async {
    final nextState = _gardenState.copyWith(
      isPremiumUnlocked: true,
      hasSeenFirstBloomPrompt: true,
    );
    setState(() {
      _gardenState = nextState;
    });
    await _persistGardenState(nextState);
    _showMilestone('Your garden unlock is ready.');
    await _showChooseNextPlantPrompt();
  }

  Future<void> _showFirstBloomPrompt(GardenState sourceState) async {
    final acknowledgedState = sourceState.copyWith(
      hasSeenFirstBloomPrompt: true,
    );
    setState(() {
      _gardenState = acknowledgedState;
    });
    await _persistGardenState(acknowledgedState);

    if (!mounted) {
      return;
    }

    final shouldUnlock = await showDialog<bool>(
          context: context,
          barrierDismissible: false,
          builder: (BuildContext context) {
            final theme = Theme.of(context);

            return Dialog(
              backgroundColor: AppColors.paper,
              surfaceTintColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Your first bloom is complete.',
                      style: theme.textTheme.headlineMedium,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      'You’ve grown something beautiful. You can keep tending this plant as long as you like, or unlock the rest of your garden and begin planting something new.',
                      style: theme.textTheme.bodyLarge,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'One-time unlock: £9.99',
                      style: theme.textTheme.bodyMedium,
                    ),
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
                        onPressed: () => Navigator.of(context).pop(false),
                        child: const Text('Keep tending this one'),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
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
                        onPressed: () => Navigator.of(context).pop(true),
                        child: const Text('Unlock my garden'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ) ??
        false;

    if (shouldUnlock) {
      await _unlockGardenPremium();
    }
  }

  Future<void> _showChooseNextPlantPrompt() async {
    if (!mounted || !_gardenState.isPremiumUnlocked) {
      return;
    }

    final selectedType = await showDialog<PlantType>(
      context: context,
      builder: (BuildContext context) {
        final theme = Theme.of(context);

        return Dialog(
          backgroundColor: AppColors.paper,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'What would you like to plant next?',
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  'Your garden has room to grow.',
                  style: theme.textTheme.bodyLarge,
                ),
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
                    onPressed: () => Navigator.of(context).pop(PlantType.flower),
                    child: const Text('Flower'),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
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
                    onPressed: () => Navigator.of(context).pop(PlantType.tree),
                    child: const Text('Tree'),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Not now'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (selectedType != null) {
      final nextState = _gardenState.addPlant(
        selectedType,
        now: DateTime.now(),
      );
      setState(() {
        _gardenState = nextState;
      });
      await _persistGardenState(nextState);
      _showMilestone('A new ${selectedType.label.toLowerCase()} has been planted.');
    }
  }

  Widget _buildHome() {
    if (_gardenState.selectedPlant == null) {
      return OnboardingScreen(
        onPlantSelected: _selectPlant,
      );
    }

    final screens = <Widget>[
      HomeScreen(
        gardenState: _gardenState,
        currentDateTime: _currentDateTime,
        quote: quoteForDay(_currentDateTime),
        onAddGratitude: _addGratitude,
        onPlantSomethingNew: _showChooseNextPlantPrompt,
        milestoneMessage: _milestoneMessage,
      ),
      JournalScreen(
        entries: _gardenState.journalEntries,
        currentDateTime: _currentDateTime,
      ),
      SettingsScreen(
        settings: _settings,
        selectedPlant: _gardenState.selectedPlant!,
        isPremiumUnlocked: _gardenState.isPremiumUnlocked,
        onRemindersChanged: _updateReminderEnabled,
        onReminderTimeChanged: _updateReminderTime,
        onPlantChanged: _changePlantFromSettings,
        onUnlockGarden: _unlockGardenPremium,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentTabIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentTabIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _currentTabIndex = index;
          });
        },
        destinations: const <Widget>[
          NavigationDestination(
            icon: Icon(Icons.local_florist_rounded),
            label: 'Garden',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_rounded),
            label: 'Journal',
          ),
          NavigationDestination(
            icon: Icon(Icons.tune_rounded),
            label: 'Settings',
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Three Seeds',
      theme: AppTheme.lightTheme,
      home: _isLoading
          ? const Scaffold(
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    ThreeSeedsWordmark(),
                    SizedBox(height: AppSpacing.lg),
                    SizedBox(
                      width: 28,
                      height: 28,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : _buildHome(),
    );
  }
}
