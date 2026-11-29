import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'data/daily_quotes.dart';
import 'models/app_settings.dart';
import 'models/garden_state.dart';
import 'models/life_type.dart';
import 'models/world_type.dart';
import 'screens/home_screen.dart';
import 'screens/garden_collection_screen.dart';
import 'screens/journal_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/settings_screen.dart';
import 'services/garden_storage.dart';
import 'services/notification_service.dart';
import 'theme/app_tokens.dart';
import 'theme/app_theme.dart';
import 'widgets/small_good_things_wordmark.dart';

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
    final gardenState = savedState.activateGarden(now: DateTime.now());
    await NotificationService.initialize();
    if (gardenState.selectedLife != null) {
      await NotificationService.ensureDailyReminderScheduled(savedSettings);
    }
    if (!mounted) {
      return;
    }

    setState(() {
      _gardenState = gardenState;
      _settings = savedSettings;
      _isLoading = false;
    });
    if (!identical(gardenState, savedState)) {
      await _persistGardenState(gardenState);
    }
  }

  Future<void> _persistGardenState(GardenState nextState) async {
    await GardenStorage.save(nextState);
  }

  Future<void> _persistSettings(AppSettings nextSettings) async {
    await GardenStorage.saveSettings(nextSettings);
  }

  Future<void> _beginGarden() async {
    final nextState = _gardenState.selectWorld(WorldType.land);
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
      final lifeLabel =
          nextState.selectedLife?.label.toLowerCase() ?? 'little life';
      _showMilestone(
          'Your $lifeLabel reached ${nextState.stageLabel(DateTime.now())}.');
    }

    if (previousStageIndex < 3 &&
        nextState.growthStageIndex >= 3 &&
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

  // Kept for the shelved ocean implementation; garden-only settings no longer call it.
  // ignore: unused_element
  void _changeWorldFromSettings(WorldType worldType) {
    final currentWorld = _gardenState.selectedWorld;
    if (currentWorld == worldType) {
      return;
    }

    final existingLifeInWorld = _gardenState.lives.where(
      (life) => life.type.worldType == worldType,
    );
    final targetLife =
        existingLifeInWorld.isEmpty ? null : existingLifeInWorld.first;

    final nextState = targetLife != null
        ? _gardenState.focusLife(targetLife.id)
        : _gardenState.selectWorld(worldType);
    setState(() {
      _gardenState = nextState;
    });
    unawaited(_persistGardenState(nextState));
    _showMilestone(
      targetLife != null
          ? 'Now focusing on your ${targetLife.type.label.toLowerCase()} in the ${worldType.sceneLabel}.'
          : 'Now tending a ${worldType.starterType.label.toLowerCase()} in ${worldType.label.toLowerCase()}.',
    );
  }

  Future<void> _unlockWorldPremium() async {
    final nextState = _gardenState.copyWith(
      isPremiumUnlocked: true,
      hasSeenFirstBloomPrompt: true,
    );
    setState(() {
      _gardenState = nextState;
    });
    await _persistGardenState(nextState);
    final world = nextState.selectedWorld;
    _showMilestone(
      world?.unlockReadyLine ?? 'Your world is ready to open.',
    );
    await _showChooseNextThingPrompt();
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

    final world = sourceState.selectedWorld ?? WorldType.land;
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
                      world.completionTitle,
                      style: theme.textTheme.headlineMedium,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      world.completionBody,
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
                        child: Text(world.unlockLabel),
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
      await _unlockWorldPremium();
    }
  }

  Future<void> _focusLife(String lifeId) async {
    final nextState = _gardenState.focusLife(lifeId);
    if (identical(nextState, _gardenState) ||
        nextState.activeLifeId == _gardenState.activeLifeId) {
      return;
    }

    setState(() {
      _gardenState = nextState;
    });
    await _persistGardenState(nextState);
  }

  void _showGardenCollection() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => GardenCollectionScreen(gardenState: _gardenState),
      ),
    );
  }

  Future<void> _showChooseNextThingPrompt() async {
    if (!mounted || !_gardenState.isPremiumUnlocked) {
      return;
    }

    final world = _gardenState.selectedWorld ?? WorldType.land;
    final availableTypes = _gardenState.availableNextTypesForWorld(world);

    if (availableTypes.isEmpty) {
      _showMilestone(
        world == WorldType.water
            ? 'Your ocean already holds everything in this first collection.'
            : 'Your garden already holds everything in this first collection.',
      );
      return;
    }

    final selectedType = await showDialog<LifeType>(
      context: context,
      builder: (BuildContext context) {
        final theme = Theme.of(context);
        final sceneTitle = world == WorldType.water ? 'OCEAN' : 'GARDEN';

        return Dialog(
          backgroundColor: AppColors.paper,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  sceneTitle,
                  style: theme.textTheme.labelMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  world.nextThingTitle,
                  style: theme.textTheme.headlineMedium,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  world.nextThingBody,
                  style: theme.textTheme.bodyLarge,
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: world == WorldType.water
                        ? AppColors.mist.withValues(alpha: 0.5)
                        : AppColors.cream,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Choose one new small good thing to begin next.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontFamily: GoogleFonts.cormorantGaramond().fontFamily,
                      fontStyle: FontStyle.italic,
                      color: AppColors.deepLeaf.withValues(alpha: 0.78),
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                for (final type in availableTypes) ...<Widget>[
                  _NextLifeCard(
                    type: type,
                    onTap: () => Navigator.of(context).pop(type),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
                Center(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Maybe later'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (selectedType != null) {
      final nextState = _gardenState.addLife(
        selectedType,
        now: DateTime.now(),
      );
      setState(() {
        _gardenState = nextState;
      });
      await _persistGardenState(nextState);
      _showMilestone(
          'A ${selectedType.label.toLowerCase()} has joined your ${world.sceneLabel}.');
    }
  }

  Widget _buildHome() {
    if (_gardenState.selectedLife == null) {
      return OnboardingScreen(
        onBegin: _beginGarden,
      );
    }

    final screens = <Widget>[
      HomeScreen(
        gardenState: _gardenState,
        currentDateTime: _currentDateTime,
        quote: quoteForDay(_currentDateTime),
        onAddGratitude: _addGratitude,
        onPlantSomethingNew: _showChooseNextThingPrompt,
        onUnlockWorld: _unlockWorldPremium,
        onFocusLife: _focusLife,
        onViewGarden: _showGardenCollection,
        milestoneMessage: _milestoneMessage,
      ),
      JournalScreen(
        gardenState: _gardenState,
        currentDateTime: _currentDateTime,
        onFocusLife: _focusLife,
        onUnlockWorld: _unlockWorldPremium,
      ),
      SettingsScreen(
        settings: _settings,
        selectedWorld: WorldType.land,
        isPremiumUnlocked: _gardenState.isPremiumUnlocked,
        onRemindersChanged: _updateReminderEnabled,
        onReminderTimeChanged: _updateReminderTime,
        onWorldChanged: (_) {},
        onUnlockWorld: _unlockWorldPremium,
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
            label: 'Grow',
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

class _NextLifeCard extends StatelessWidget {
  const _NextLifeCard({
    required this.type,
    required this.onTap,
  });

  final LifeType type;
  final VoidCallback onTap;

  Color _accentColor() {
    return switch (type) {
      LifeType.flower => AppColors.petalPink,
      LifeType.cherryBlossomTree => AppColors.moss,
      LifeType.dandelion => AppColors.glow,
      LifeType.tulip => AppColors.petalRose,
      LifeType.butterfly => AppColors.butter,
      LifeType.fish => AppColors.sky,
      LifeType.seahorse => AppColors.petalPink,
      LifeType.whaleShark => AppColors.deepLeaf,
      LifeType.turtle => AppColors.moss,
    };
  }

  IconData _icon() {
    return switch (type) {
      LifeType.flower => Icons.local_florist_rounded,
      LifeType.cherryBlossomTree => Icons.park_rounded,
      LifeType.dandelion => Icons.wb_sunny_outlined,
      LifeType.tulip => Icons.spa_rounded,
      LifeType.butterfly => Icons.flutter_dash_rounded,
      LifeType.fish => Icons.water_rounded,
      LifeType.seahorse => Icons.waves_rounded,
      LifeType.whaleShark => Icons.water_drop_outlined,
      LifeType.turtle => Icons.travel_explore_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accentColor = _accentColor();

    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.cream,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: AppColors.deepLeaf.withValues(alpha: 0.12),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                _icon(),
                color: accentColor == AppColors.glow
                    ? AppColors.deepLeaf
                    : accentColor,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    type.label,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontFamily: GoogleFonts.cormorantGaramond().fontFamily,
                      color: AppColors.deepLeaf,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    type.subtitle,
                    style: theme.textTheme.bodyMedium?.copyWith(height: 1.3),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    type.sceneLine,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontFamily: GoogleFonts.cormorantGaramond().fontFamily,
                      fontStyle: FontStyle.italic,
                      color: AppColors.deepLeaf.withValues(alpha: 0.72),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
