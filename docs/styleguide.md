# Three Seeds Style Guide

## Brand feeling

Soft, comforting, storybook, and a little magical.

The app should feel like caring for a living keepsake, not completing a task list.

## Product rules

- The user chooses either a `Flower` or a `Tree` during onboarding.
- The user can log `1` to `3` gratitudes per day.
- `1` gratitude keeps the plant healthy.
- `2` gratitudes gives it extra vitality.
- `3` gratitudes unlocks a soft glowing aura for that day.
- Missing around `7` days begins visible decline.
- Missing around `14` days introduces gnarling or stronger droop.
- Missing around `21` days reaches a withered state.
- Recovery should feel gradual and kind, not instant.

## Tone

- Rewarding over punitive
- Calm over gamified
- Nurturing over productive
- Delicate over sterile

## Color tokens

- `cream`: `#F7F3EA`
- `paper`: `#FFFCF7`
- `moss`: `#7A9B6F`
- `deepLeaf`: `#4F6B4E`
- `bark`: `#7A5C43`
- `petalPink`: `#EFA9B6`
- `petalRose`: `#D9869A`
- `butter`: `#F6D98E`
- `mist`: `#DCEAF4`
- `sky`: `#BED7EB`
- `glow`: `#F8E3A6`
- `fadedOlive`: `#9BA084`
- `wither`: `#877565`
- `ink`: `#293128`

## Typography

- Display: `DM Serif Display`
- Body/UI: `Nunito`
- Quote treatment: `Cormorant Garamond`, italic, light weight

## Shape language

- Large rounded cards
- Soft pill chips
- Plush, cloud-like silhouettes
- No sharp corners or hard outlines

## Spacing

- Tight: `4`, `8`
- Standard: `12`, `16`
- Spacious: `24`, `32`, `40`

## Motion

- Gentle sway or breathing motion
- Soft glow for the aura state
- Falling leaves or petals when neglected
- No bouncy, arcade-style motion

## Screen pattern

### Onboarding

- Warm gradient background
- Short emotional headline
- Two expressive selection cards: `Flower` and `Tree`

### Home

- Daily quote centered above the plant
- Plant is the single visual focal point
- Compact status card below with:
  - stage label
  - today count
  - wellness message
  - gratitude chips
  - primary action

### Gratitude entry

- Bottom sheet
- Gentle coaching copy
- Single multiline input
- No pressure to complete all three

## Component list

- `PlantIllustration`
- `GratitudeSheet`
- `StatusPill`
- `GratitudeChip`
- `PlantChoiceCard`

## Accessibility notes

- Keep text contrast readable even with soft palettes
- Never rely on color alone for plant health state
- Use clear labels for daily progress like `1/3 today`
- Keep tap targets large and friendly
