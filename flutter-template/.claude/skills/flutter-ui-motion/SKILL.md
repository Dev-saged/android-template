---
name: flutter-ui-motion
description: Use for any new Flutter screen, any UI/UX/animation/transition work, and whenever asked to improve, review or audit how an existing Flutter app looks or feels. Runs the audit, applies the motion kit, passes the UI gate. Load after design-system.
---
<!-- flutter-ui-motion-managed -->

# Flutter UI + motion gate

Goal: every screen ships with real motion, real states and a measured look on the first delivery, in new projects and old ones.

## 1. Mode
- **New screen/project:** `design-system` first, then steps 2, 4, 5.
- **Improve/review an existing project:** run the audit (step 3), report the 5 most important findings, then follow the Claude rules: more than 150 changed lines means propose a plan and wait; never remove or change an existing feature, only add motion, states and polish around it.

## 2. The kit (already in the template, `lib/ui/motion/`)
- `StaggeredEntrance(index:, child:)` — items arrive with fade + slide, 40 ms apart (cap 12).
- `PressScale(onTap:, child:)` — press feedback + ripple, 48 dp minimum target, semantics.
- `Skeleton(width:, height:)` — loading shape; colors come from the theme.
- `AnimatedNumber(value:)` — counting KPI, tabular figures, LTR isolate.
- `MotionSpecs`, `context.motionEnabled`, `Haptics.tick/confirm` — shared durations; everything honours "remove animations".
- If the kit is missing in an old project, copy `lib/ui/motion/` and `lib/ui/icons/` from the template and import with relative paths.

## 3. Audit an existing project
`python3 tools/ui_audit.py` lists flat screens (no motion signal), hard-coded colors, spinners where a skeleton belongs, fixed heights that break at 200% font, emoji, and animation code that ignores `motionEnabled`. Fix by impact, one screen at a time, re-run, and write before/after counts in `docs/repo-map.md`.

## 4. The gate (every screen)
1. Entrance: staggered, not all at once.
2. Press: every tappable surface uses `PressScale` or a ripple; haptic only on save, delete, success.
3. States: designed empty, loading (Skeleton, not a spinner), error with retry.
4. Navigation: list to detail uses `Hero`; `PageRouteBuilder` only for a signature transition.
5. KPI numbers use `AnimatedNumber`; one signature interaction per app, written in repo-map.
6. Look: contrast >= 4.5:1, targets >= 48 dp, font scale 200% without overlap (no fixed heights on text containers), RTL mirrored (directional icons flip), dark mode, "remove animations" honoured.
7. Proof: `flutter analyze` and `flutter test` green plus a widget or golden test of each new state; say exactly what was not verified (real device, iOS).
8. Performance: no work in `build()`, `const` constructors, `RepaintBoundary` around continuous animations, animate transform/opacity only, test on a mid-range Android profile build.

## 5. Choosing the animation API (smallest correct one)
- One implicit property: `AnimatedContainer`, `AnimatedOpacity`, `AnimatedScale`, `AnimatedSize`.
- Value that changes over time: `TweenAnimationBuilder`.
- Swap content: `AnimatedSwitcher`. Shared element: `Hero`.
- Orchestrated or repeating: `AnimationController` with `Interval` curves, disposed properly.
- Physics: `SpringSimulation` for drag-release. Rich pre-made motion: Rive (check each file's license is commercial-free) or Lottie only for assets Sajed approved.
- Nothing longer than 500 ms; default curve `easeOutCubic`.

## 6. Official helpers (install once per machine)
Flutter's agent skills (`flutter/agent-plugins`: flutter-animation, flutter-animating-apps). Check the current install command in its README before running. They complement this gate; they do not replace it.

## 7. Never
Emoji, icon packs in app UI, hard-coded colors outside `brand_config.dart`, `package:flutter/material.dart` (deprecated, use `package:material_ui/material_ui.dart`), animation that ignores `motionEnabled`, a screen with a single state.
