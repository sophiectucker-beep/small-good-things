enum PlantType {
  flower,
  tree,
}

extension PlantTypeCopy on PlantType {
  String get label => switch (this) {
        PlantType.flower => 'Flower',
        PlantType.tree => 'Tree',
      };

  String get nickname => switch (this) {
        PlantType.flower => 'Bloom',
        PlantType.tree => 'Tree',
      };

  String get subtitle => switch (this) {
        PlantType.flower => 'Soft petals, bright glow, tender little blooms.',
        PlantType.tree => 'Slow roots, leafy growth, and gentle blossom seasons.',
      };

  String get gardenLine => switch (this) {
        PlantType.flower => 'A tiny bloom to tend with soft attention.',
        PlantType.tree => 'A little tree learning to stretch toward the light.',
      };
}
