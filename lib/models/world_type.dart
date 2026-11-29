import 'life_type.dart';

enum WorldType {
  land,
  water,
}

extension WorldTypeCopy on WorldType {
  String get label => switch (this) {
        WorldType.land => 'Land',
        WorldType.water => 'Water',
      };

  String get sceneLabel => switch (this) {
        WorldType.land => 'garden',
        WorldType.water => 'ocean',
      };

  String get unlockLabel => switch (this) {
        WorldType.land => 'Unlock my garden',
        WorldType.water => 'Unlock my ocean',
      };

  String get unlockReadyLine => switch (this) {
        WorldType.land => 'Your garden is ready to open.',
        WorldType.water => 'Your ocean is ready to open.',
      };

  String get unlockSettingsLine => switch (this) {
        WorldType.land =>
          'Keep tending one small thing for free, or open your garden and keep growing beyond it.',
        WorldType.water =>
          'Keep tending one small thing for free, or open your ocean and keep growing beyond it.',
      };

  String get unlockedSettingsLine => switch (this) {
        WorldType.land =>
          'Your garden is open. You can keep tending beyond your first little life.',
        WorldType.water =>
          'Your ocean is open. You can keep tending beyond your first little life.',
      };

  String get nextThingTitle => switch (this) {
        WorldType.land => 'What would you like to welcome into your garden?',
        WorldType.water => 'What would you like to welcome into your ocean?',
      };

  String get nextThingBody => switch (this) {
        WorldType.land =>
          'Your garden has room for a few more small good things.',
        WorldType.water =>
          'Your ocean has room for a few more small good things.',
      };

  String get completionTitle => switch (this) {
        WorldType.land => 'Your first bloom is complete.',
        WorldType.water => 'Your first little swimmer is complete.',
      };

  String get completionBody => switch (this) {
        WorldType.land =>
          'You’ve grown something beautiful. You can keep tending this little life as long as you like, or unlock the rest of your garden and begin growing something new.',
        WorldType.water =>
          'You’ve nurtured something lovely. You can keep tending this little life as long as you like, or unlock your ocean and begin growing something new.',
      };

  String get onboardingTitle => switch (this) {
        WorldType.land => 'Land',
        WorldType.water => 'Water',
      };

  String get onboardingSubtitle => switch (this) {
        WorldType.land => 'A quiet green patch where flowers and gentle life can grow.',
        WorldType.water => 'A small circle of water where tiny sea life can drift and grow.',
      };

  String get onboardingLine => switch (this) {
        WorldType.land => 'Begin with a flower, then slowly open into a garden.',
        WorldType.water => 'Begin with a fish, then slowly open into an ocean.',
      };

  LifeType get starterType => switch (this) {
        WorldType.land => LifeType.flower,
        WorldType.water => LifeType.fish,
      };

  List<LifeType> get availableTypes => switch (this) {
        WorldType.land => <LifeType>[
            LifeType.cherryBlossomTree,
            LifeType.dandelion,
            LifeType.tulip,
            LifeType.butterfly,
          ],
        WorldType.water => <LifeType>[
            LifeType.seahorse,
            LifeType.whaleShark,
            LifeType.turtle,
          ],
      };
}
