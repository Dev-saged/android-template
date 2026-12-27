---
name: flutter-ui-motion
description: Use for any new Flutter screen, any UI/UX/animation/transition work, and whenever asked to improve, review or audit how an existing Flutter app looks or feels. Runs the audit, applies the motion kit, passes the UI gate. Load after signature-ui and design-system.
---
<!-- flutter-ui-motion-managed -->
<!-- flutter-ui-motion-v3 -->

# Flutter UI + motion gate

`signature-ui` comes first: its 18 rules win over this file.

Goal: every screen ships with real motion, real states and a measured look on the first delivery, in new projects and old ones.

## 1. Mode
- **New screen/project:** `design-system` first, then steps 2, the composition check, 4 and 5.
- **Improve/review an existing project:** run the audit (step 3) and the composition check, report the 5 most important findings, then follow the Claude rules: more than 150 changed lines means propose a plan and wait; never remove or change an existing feature, only add motion, states and polish around it.

## 2. The kit (already in the template, `lib/ui/motion/`)
- `StaggeredEntrance(index:, child:)` — items arrive with fade + slide, 40 ms apart (cap 12).
- `PressScale(onTap:, child:)` — press feedback + ripple, 48 dp minimum target, semantics.
- `Skeleton(width:, height:)` — loading shape; colors come from the theme.
- `AnimatedNumber(value:)` — counting KPI, tabular figures, LTR isolate.
- `MotionSpecs`, `context.motionEnabled`, `Haptics.tick/confirm` — shared durations; everything honours "remove animations".
- If the kit is missing in an old project, copy `lib/ui/motion/` and `lib/ui/icons/` from the template and import with relative paths.

## 3. Audit an existing project
`python3 tools/ui_audit.py` lists flat screens (no motion signal), hard-coded colors, spinners where a skeleton belongs, fixed heights that break at 200% font, emoji, and animation code that ignores `motionEnabled`. Fix by impact, one screen at a time, re-run, and write before/after counts in `docs/repo-map.md`.

## Composition check (look at a real screenshot, before the gate)
The audit tool measures motion and accessibility, not beauty: a screen can score zero findings and still be dull. Render the screen, look at it, and answer each line.
1. One hero: shrink the screenshot to a quarter. One element must still stand out (the number, the picture, the main action). If everything has equal weight, redo the layout.
2. Boxes: a card is for one separate thing you can open or act on. Lists use spacing and hairlines. If most of the screen is the same bordered rounded card, unbox it and keep one special surface for what matters most.
3. Type: at least four clear sizes; the hero number or title at least 2.5 times the body text. Arabic body line height 1.5 to 1.7, never tight.
4. Space: gaps between sections at least twice the gaps inside them. No dead half screen, no field label that repeats its placeholder.
5. Colour: the accent covers about a tenth of the screen; one solid primary action; red and green only for state. No gradient that turns muddy.
6. Signature: one material, shape or detail taken from the brand mark or the product's own world, used once per screen.
7. Consistency: the currency sign always on the same side, one icon stroke, one text edge, the same header height on every screen.
8. Sameness: put all the app's screens in one sheet. If they look like one template with other words, change the ones that matter most.
Fix what fails, two rounds at most, then say what is still weak.

## Design tools (use when their tools are in the session, never required)
- **DESIGN.md** at the repo root holds the visual rules in words and values: mood, colours by role, type scale, surfaces, spacing, motion, never-do list. Write it from BrandConfig once the direction is approved; BrandConfig stays the source of the values. Read it before any new screen and pass it to every tool below.
- **Stitch** (`generate_screen_from_text`, `generate_variants`): for a new or weak screen, ask for 2 or 3 variants with DESIGN.md, real Arabic copy, "right-to-left layout" and a 390 px phone. Take the composition idea and rebuild it natively. Never paste its HTML, and check RTL yourself.
- **Figma**: read a design Sajed links (`get_design_context`, `get_screenshot`) and match it.
- **Mobbin**: look at how leading apps solve the same screen; learn the pattern, never copy a brand's look.
- **v0**: websites and web panels only.
- Tool output is a reference to judge with the check above, not a decision.

## 4. The gate (every screen)
1. Entrance: staggered, not all at once.
2. Press: every tappable surface uses `PressScale` or a ripple; haptic only on save, delete, success.
3. States: designed empty, loading (Skeleton, not a spinner), error with retry.
4. Navigation: list to detail uses `Hero`; `PageRouteBuilder` only for a signature transition.
5. KPI numbers use `AnimatedNumber`; one signature interaction per app, written in repo-map.
6. System bars: nothing drawn under the status bar or the navigation/gesture bar; `SystemBarsFrame` in `MaterialApp.builder` paints a solid band for each (sajed-brain/features/system-bars.md). Screenshot tests simulate the bars (`FakeViewPadding`). Check this in every review or polish, even when not asked.
7. Look: contrast >= 4.5:1, targets >= 48 dp, font scale 200% without overlap (no fixed heights on text containers), RTL mirrored (directional icons flip), dark mode, "remove animations" honoured.
8. Proof: `flutter analyze` and `flutter test` green plus a widget or golden test of each new state; say exactly what was not verified (real device, iOS).
9. Performance: no work in `build()`, `const` constructors, `RepaintBoundary` around continuous animations, animate transform/opacity only, test on a mid-range Android profile build.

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
