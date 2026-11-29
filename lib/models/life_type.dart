import 'world_type.dart';

enum LifeType {
  flower,
  cherryBlossomTree,
  dandelion,
  tulip,
  butterfly,
  fish,
  seahorse,
  whaleShark,
  turtle,
}

extension LifeTypeCopy on LifeType {
  String get label => switch (this) {
        LifeType.flower => 'Blue cornflower',
        LifeType.cherryBlossomTree => 'Cherry Blossom Tree',
        LifeType.dandelion => 'Dandelion',
        LifeType.tulip => 'Tulip',
        LifeType.butterfly => 'Butterfly',
        LifeType.fish => 'Fish',
        LifeType.seahorse => 'Seahorse',
        LifeType.whaleShark => 'Whale Shark',
        LifeType.turtle => 'Turtle',
      };

  WorldType get worldType => switch (this) {
        LifeType.flower => WorldType.land,
        LifeType.cherryBlossomTree => WorldType.land,
        LifeType.dandelion => WorldType.land,
        LifeType.tulip => WorldType.land,
        LifeType.butterfly => WorldType.land,
        LifeType.fish => WorldType.water,
        LifeType.seahorse => WorldType.water,
        LifeType.whaleShark => WorldType.water,
        LifeType.turtle => WorldType.water,
      };

  String get subtitle => switch (this) {
        LifeType.flower => 'A quiet blue bloom with pointed, starry petals.',
        LifeType.cherryBlossomTree =>
          'A graceful little tree with blossoms that can drift and fall.',
        LifeType.dandelion =>
          'A bright little burst that can soften into drifting wishes.',
        LifeType.tulip =>
          'A clean, upright bloom with a gentle sway in the garden air.',
        LifeType.butterfly =>
          'A delicate fluttering life to bring movement into the garden.',
        LifeType.fish => 'A tiny swimmer growing from a cluster of fish eggs.',
        LifeType.seahorse =>
          'A delicate little sea creature that bobs and curls gently.',
        LifeType.whaleShark =>
          'A calm, spotted giant that will drift slowly through your ocean.',
        LifeType.turtle =>
          'A steady little swimmer with a peaceful shell and quiet rhythm.',
      };

  String get sceneLine => switch (this) {
        LifeType.flower => 'A blue cornflower waiting inside a speckled seed.',
        LifeType.cherryBlossomTree =>
          'A little tree learning to branch, bloom, and scatter petals.',
        LifeType.dandelion =>
          'A bright garden life that will one day feather into the breeze.',
        LifeType.tulip =>
          'A simple elegant bloom, growing upward with quiet confidence.',
        LifeType.butterfly =>
          'A light garden companion that will eventually flutter across the scene.',
        LifeType.fish => 'A small life in the water, growing with quiet care.',
        LifeType.seahorse =>
          'A tiny sea companion learning to drift with the tide.',
        LifeType.whaleShark =>
          'A wide, gentle swimmer that brings calm scale to your ocean.',
        LifeType.turtle =>
          'A peaceful swimmer gliding through the water with gentle ease.',
      };
}
