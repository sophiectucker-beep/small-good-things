# Shelved: Small Good Things Ocean

## Status

On 21 September 2026, the active product direction returned to **Three Seeds**:
a garden-only gratitude app with a pixel-art visual language.

The ocean concept is deliberately paused, not deleted. It can return as a later
expansion once the garden version is established.

## Product idea to preserve

Users could choose Land or Water. Water began with a fish egg cluster and could
expand into a small ocean with a fish, seahorse, whale shark, and turtle. The
world would gradually zoom out as more lives joined it. A completed first life
could be tended for free, while a one-time £9.99 unlock opened the wider ocean.

## Existing implementation to reuse later

- `lib/models/world_type.dart` holds Land and Water world copy and unlock text.
- `lib/models/life_type.dart` defines `fish`, `seahorse`, `whaleShark`, and
  `turtle`, including their labels and descriptions.
- `lib/widgets/life_illustration.dart` contains placeholder water growth
  silhouettes and stage behaviour.
- `lib/screens/world_scene_screen.dart` contains the wider garden/ocean scene,
  including tap-to-focus and double-tap zoom behaviour.
- `lib/screens/settings_screen.dart` contains the original Land/Water switch.
- `lib/services/garden_storage.dart` persists worlds and multi-life data.

## Reintroduction notes

When reviving this idea, keep the model and stored data migration-friendly, but
design a separate pixel-art ocean asset set rather than restoring the older
Flutter-drawn water shapes. The garden should remain the default, standalone
experience until the ocean has its own equally compelling visual language.
