import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/garden_state.dart';
import '../models/life_instance.dart';
import '../models/life_type.dart';
import '../models/world_type.dart';
import '../theme/app_tokens.dart';
import '../widgets/life_illustration.dart';

class WorldSceneScreen extends StatefulWidget {
  const WorldSceneScreen({
    super.key,
    required this.gardenState,
    required this.currentDateTime,
    required this.onFocusLife,
  });

  final GardenState gardenState;
  final DateTime currentDateTime;
  final ValueChanged<String> onFocusLife;

  @override
  State<WorldSceneScreen> createState() => _WorldSceneScreenState();
}

class _WorldSceneScreenState extends State<WorldSceneScreen> {
  bool _focusedView = false;
  late String? _activeLifeId;

  @override
  void initState() {
    super.initState();
    _activeLifeId = widget.gardenState.activeLifeId;
  }

  @override
  void didUpdateWidget(covariant WorldSceneScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.gardenState.activeLifeId != oldWidget.gardenState.activeLifeId) {
      _activeLifeId = widget.gardenState.activeLifeId;
    }
  }

  String get _effectiveActiveLifeId {
    return _activeLifeId ??
        (widget.gardenState.gardenLives.isEmpty
            ? ''
            : widget.gardenState.gardenLives.first.id);
  }

  List<LifeInstance> get _orderedLives {
    final lives = <LifeInstance>[...widget.gardenState.gardenLives];
    lives.sort((left, right) {
      if (left.id == _effectiveActiveLifeId) {
        return -1;
      }
      if (right.id == _effectiveActiveLifeId) {
        return 1;
      }
      return left.positionIndex.compareTo(right.positionIndex);
    });
    return lives;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final world = widget.gardenState.selectedWorld ?? WorldType.land;
    final title = world == WorldType.water ? 'My ocean' : 'My garden';
    final orderedLives = _orderedLives;
    final activeLife = orderedLives.isEmpty
        ? null
        : orderedLives.firstWhere(
            (life) => life.id == _effectiveActiveLifeId,
            orElse: () => orderedLives.first,
          );
    final activeLifeLabel =
        activeLife?.type.label ?? widget.gardenState.selectedLifeLabel;
    final isCollectionComplete =
        widget.gardenState.currentWorldCollectionComplete;
    final description = world == WorldType.water
        ? 'A wider ocean view for the little lives you are tending beneath the surface.'
        : 'A wider garden view for all the little lives you are growing.';

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              AppColors.paper,
              world == WorldType.water
                  ? const Color(0xFFEAF5FB)
                  : const Color(0xFFF3EEE7),
              AppColors.cream,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.lg,
                  AppSpacing.md,
                ),
                child: Row(
                  children: <Widget>[
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            world == WorldType.water ? 'OCEAN' : 'GARDEN',
                            style: theme.textTheme.labelMedium,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(title, style: theme.textTheme.displayMedium),
                          const SizedBox(height: AppSpacing.xs),
                          Text(description, style: theme.textTheme.bodyLarge),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'Currently tending: $activeLifeLabel',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontFamily:
                                  GoogleFonts.cormorantGaramond().fontFamily,
                              fontStyle: FontStyle.italic,
                              color: AppColors.deepLeaf.withValues(alpha: 0.78),
                            ),
                          ),
                          if (isCollectionComplete) ...<Widget>[
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              world == WorldType.water
                                  ? 'Your first ocean collection is complete for now.'
                                  : 'Your first garden collection is complete for now.',
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontFamily:
                                    GoogleFonts.cormorantGaramond().fontFamily,
                                fontStyle: FontStyle.italic,
                                color:
                                    AppColors.deepLeaf.withValues(alpha: 0.68),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onDoubleTap: () {
                    setState(() {
                      _focusedView = !_focusedView;
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      0,
                      AppSpacing.lg,
                      AppSpacing.lg,
                    ),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 320),
                      curve: Curves.easeOutCubic,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: (world == WorldType.water
                                ? const Color(0xFFF2F8FB)
                                : const Color(0xFFF7F2E9))
                            .withValues(alpha: 0.84),
                        borderRadius: BorderRadius.circular(32),
                        border: Border.all(
                          color: AppColors.deepLeaf.withValues(alpha: 0.08),
                        ),
                      ),
                      child: LayoutBuilder(
                        builder:
                            (BuildContext context, BoxConstraints constraints) {
                          final slots = _focusedView
                              ? _focusedSlots(constraints)
                              : _worldSlots(
                                  constraints,
                                  widget.gardenState.gardenLifeCount,
                                );

                          return Stack(
                            clipBehavior: Clip.none,
                            children: <Widget>[
                              Positioned.fill(
                                child: _WorldBackdrop(
                                  world: world,
                                  focusedView: _focusedView,
                                ),
                              ),
                              Positioned(
                                left: 24,
                                right: 24,
                                bottom: 24,
                                child: Text(
                                  _focusedView
                                      ? 'Double tap to zoom back out'
                                      : world == WorldType.water
                                          ? 'Tap a swimmer to focus it. Double tap to zoom in.'
                                          : 'Tap a life to focus it. Double tap to zoom in.',
                                  textAlign: TextAlign.center,
                                  style: GoogleFonts.cormorantGaramond(
                                    fontSize: 18,
                                    fontStyle: FontStyle.italic,
                                    color: AppColors.deepLeaf
                                        .withValues(alpha: 0.72),
                                  ),
                                ),
                              ),
                              for (var index = 0;
                                  index < orderedLives.length &&
                                      index < slots.length;
                                  index++)
                                _SceneLife(
                                  slot: slots[index],
                                  gardenState: widget.gardenState,
                                  currentDateTime: widget.currentDateTime,
                                  lifeId: orderedLives[index].id,
                                  world: world,
                                  isActive: orderedLives[index].id ==
                                      _effectiveActiveLifeId,
                                  onTap: () {
                                    setState(() {
                                      _activeLifeId = orderedLives[index].id;
                                      _focusedView = true;
                                    });
                                    widget.onFocusLife(orderedLives[index].id);
                                  },
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<_SceneSlot> _focusedSlots(BoxConstraints constraints) {
    return <_SceneSlot>[
      _SceneSlot(
        dx: (constraints.maxWidth - 220) / 2,
        dy: constraints.maxHeight * 0.12,
        scale: 1.08,
      ),
      ...List<_SceneSlot>.generate(
        widget.gardenState.gardenLifeCount - 1,
        (int index) => _SceneSlot(
          dx: constraints.maxWidth * 0.08 + (index * 58),
          dy: constraints.maxHeight * 0.52,
          scale: 0.46,
        ),
      ),
    ];
  }

  List<_SceneSlot> _worldSlots(BoxConstraints constraints, int count) {
    final baseScale = switch (count) {
      <= 1 => 1.0,
      2 => 0.86,
      3 => 0.76,
      4 => 0.68,
      _ => 0.62,
    };

    return <_SceneSlot>[
      _SceneSlot(
          dx: constraints.maxWidth * 0.34,
          dy: constraints.maxHeight * 0.16,
          scale: baseScale),
      _SceneSlot(
          dx: constraints.maxWidth * 0.06,
          dy: constraints.maxHeight * 0.24,
          scale: baseScale * 0.9),
      _SceneSlot(
          dx: constraints.maxWidth * 0.58,
          dy: constraints.maxHeight * 0.22,
          scale: baseScale * 0.88),
      _SceneSlot(
          dx: constraints.maxWidth * 0.16,
          dy: constraints.maxHeight * 0.42,
          scale: baseScale * 0.8),
      _SceneSlot(
          dx: constraints.maxWidth * 0.54,
          dy: constraints.maxHeight * 0.44,
          scale: baseScale * 0.78),
    ];
  }
}

class _SceneLife extends StatefulWidget {
  const _SceneLife({
    required this.slot,
    required this.gardenState,
    required this.currentDateTime,
    required this.lifeId,
    required this.world,
    required this.isActive,
    required this.onTap,
  });

  final _SceneSlot slot;
  final GardenState gardenState;
  final DateTime currentDateTime;
  final String lifeId;
  final WorldType world;
  final bool isActive;
  final VoidCallback onTap;

  @override
  State<_SceneLife> createState() => _SceneLifeState();
}

class _SceneLifeState extends State<_SceneLife>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localState = widget.gardenState.copyWith(activeLifeId: widget.lifeId);

    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        final drift = widget.world == WorldType.water
            ? (0.5 - _controller.value) * 12
            : (0.5 - _controller.value) * 5;

        return Positioned(
          left: widget.slot.dx,
          top: widget.slot.dy + drift,
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: widget.onTap,
            child: Transform.scale(
              scale: widget.slot.scale,
              alignment: Alignment.bottomCenter,
              child: SizedBox(
                width: 220,
                height: 250,
                child: Stack(
                  alignment: Alignment.bottomCenter,
                  children: <Widget>[
                    if (widget.isActive)
                      Positioned(
                        bottom: 12,
                        child: Container(
                          width: 132,
                          height: 34,
                          decoration: BoxDecoration(
                            color: widget.world == WorldType.water
                                ? AppColors.sky.withValues(alpha: 0.18)
                                : const Color(0xFFE7D2BA)
                                    .withValues(alpha: 0.34),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                    Positioned(
                      bottom: 166,
                      child: AnimatedOpacity(
                        duration: const Duration(milliseconds: 240),
                        opacity: widget.isActive ? 1 : 0,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.paper.withValues(alpha: 0.9),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                              color: AppColors.deepLeaf.withValues(alpha: 0.08),
                            ),
                          ),
                          child: Text(
                            'Current',
                            style: GoogleFonts.cormorantGaramond(
                              fontSize: 15,
                              fontStyle: FontStyle.italic,
                              color: AppColors.deepLeaf,
                            ),
                          ),
                        ),
                      ),
                    ),
                    LifeIllustration(
                      gardenState: localState,
                      now: widget.currentDateTime,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _WorldBackdrop extends StatefulWidget {
  const _WorldBackdrop({
    required this.world,
    required this.focusedView,
  });

  final WorldType world;
  final bool focusedView;

  @override
  State<_WorldBackdrop> createState() => _WorldBackdropState();
}

class _WorldBackdropState extends State<_WorldBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        final drift = (_controller.value - 0.5) * 18;
        final petalDrift = (_controller.value - 0.5) * 22;

        return Stack(
          children: <Widget>[
            if (widget.world == WorldType.land) ...<Widget>[
              Positioned(
                left: 32,
                right: 32,
                top: 22,
                child: IgnorePointer(
                  child: Container(
                    height: 96,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: <Color>[
                          const Color(0xFFF7DFC7).withValues(alpha: 0.34),
                          Colors.transparent,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 30 + drift,
                top: 36,
                child: _SceneCloud(width: 88, opacity: 0.18),
              ),
              Positioned(
                right: 26 - drift * 0.6,
                top: 84,
                child: _SceneCloud(width: 64, opacity: 0.14),
              ),
              for (final petal
                  in <({double x, double y, double size, double rotation})>[
                (x: 70, y: 116, size: 10, rotation: -0.4),
                (x: 138, y: 146, size: 8, rotation: 0.8),
                (x: 274, y: 126, size: 9, rotation: -1.0),
                (x: 302, y: 172, size: 7, rotation: 0.4),
              ])
                Positioned(
                  left: petal.x + petalDrift * 0.5,
                  top: petal.y + drift * 0.2,
                  child: Transform.rotate(
                    angle: petal.rotation + (_controller.value - 0.5) * 0.22,
                    child: Container(
                      width: petal.size * 1.35,
                      height: petal.size,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8B8BE).withValues(alpha: 0.34),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                ),
              Positioned(
                left: 24,
                right: 24,
                bottom: 56,
                child: Container(
                  height: widget.focusedView ? 94 : 124,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        const Color(0xFFDCE8D7).withValues(alpha: 0.58),
                        const Color(0xFF9DB48E).withValues(alpha: 0.3),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              Positioned(
                left: 42,
                right: 42,
                bottom: 74,
                child: Container(
                  height: widget.focusedView ? 34 : 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9F0E1).withValues(alpha: 0.68),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
            ] else ...<Widget>[
              Positioned(
                left: 24,
                right: 24,
                top: 20,
                child: IgnorePointer(
                  child: Container(
                    height: 112,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: <Color>[
                          AppColors.sky.withValues(alpha: 0.22),
                          Colors.transparent,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 36,
                right: 36,
                top: 92,
                child: IgnorePointer(
                  child: Container(
                    height: 56,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 22,
                right: 22,
                bottom: 42,
                child: Container(
                  height: widget.focusedView ? 112 : 154,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        const Color(0xFFE5F4FB).withValues(alpha: 0.7),
                        const Color(0xFFC7E5F0).withValues(alpha: 0.5),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              Positioned(
                left: -4,
                right: -4,
                bottom: 100,
                child: IgnorePointer(
                  child: Container(
                    height: widget.focusedView ? 44 : 60,
                    decoration: BoxDecoration(
                      color: AppColors.sky.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 42,
                right: 42,
                bottom: 74,
                child: Container(
                  height: widget.focusedView ? 44 : 54,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[
                        Colors.white.withValues(alpha: 0.3),
                        AppColors.sky.withValues(alpha: 0.06),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              Positioned(
                left: 58,
                right: 58,
                bottom: 102,
                child: IgnorePointer(
                  child: Container(
                    height: widget.focusedView ? 16 : 22,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
              ),
              for (final bubble in <Offset>[
                Offset(42 + drift, 72),
                Offset(88 - drift * 0.4, 128),
                Offset(244 + drift * 0.7, 94),
                Offset(282 - drift * 0.5, 162),
                Offset(164 + drift * 0.35, 58),
                Offset(316 - drift * 0.3, 122),
                Offset(128 + drift * 0.25, 188),
                Offset(224 - drift * 0.4, 206),
              ])
                Positioned(
                  left: bubble.dx,
                  top: bubble.dy,
                  child: Container(
                    width: bubble.dy < 80 ? 10 : 8,
                    height: bubble.dy < 80 ? 10 : 8,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      border: Border.all(
                        color: AppColors.sky.withValues(alpha: 0.34),
                      ),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
            ],
          ],
        );
      },
    );
  }
}

class _SceneCloud extends StatelessWidget {
  const _SceneCloud({
    required this.width,
    required this.opacity,
  });

  final double width;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      height: width * 0.38,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          for (final bubble in <({double x, double y, double w, double h})>[
            (x: 0, y: 6, w: width * 0.55, h: width * 0.25),
            (x: -width * 0.18, y: 6, w: width * 0.34, h: width * 0.22),
            (x: width * 0.18, y: 8, w: width * 0.36, h: width * 0.2),
            (x: 0, y: -2, w: width * 0.32, h: width * 0.2),
          ])
            Transform.translate(
              offset: Offset(bubble.x, bubble.y),
              child: Container(
                width: bubble.w,
                height: bubble.h,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: opacity),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SceneSlot {
  const _SceneSlot({
    required this.dx,
    required this.dy,
    required this.scale,
  });

  final double dx;
  final double dy;
  final double scale;
}
