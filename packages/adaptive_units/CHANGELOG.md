# Changelog

## 0.0.1

First stable release, consolidating the source-only `0.0.1-beta.1` prerelease and the following improvements.

- Fix retained scale clamps when switching root scaling policies; retain manual configure patch semantics with an explicit replace option.
- Isolate immutable root and nested pane policies; add opt-in independent roots and targeted rebuilds.
- Add custom width bands, reusable cascading values, height classes and a local-width responsive wrap grid.
- Preserve the existing context-free APIs for a single legacy root; no new runtime dependencies.

## 0.0.1-beta.1 — Hello, Scaled World! (source prerelease)

- **First beta**: `AdaptiveUnits`, `AdaptiveUnitsApp`, and `AdaptiveUnitsApp.anyScreen`
  with `.w` / `.h` / `.r` / `.sp` / `.dm` / `.dg` / `.sw` / `.sh` / `.spMin` / `.spMax` /
  `.verticalSpace` / `.horizontalSpace` extensions and `context.w` / `context.h` / `context.r` /
  `context.sp` / `context.adaptive` / `context.responsive<T>` helpers.
- **Any-screen scaling (`AdaptiveUnitsApp.anyScreen`)**: Orientation-aware `designSize` swapping
  and clamped scaling (`minScale: 0.85`, `maxScale: 1.25`) across phones, landscape, foldables,
  tablets, and desktop.
- **Compact-only policy (`AdaptiveUnitsApp`)**: Scales below `600dp` and stays `1:1` above.
- **Container-aware scoping (`AdaptivePane`)**: Scales split-panes and dual-screen columns to
  their local `BoxConstraints`.
- **Macro-layout widgets**: `AdaptiveBuilder`, `AdaptiveRowColumn`, `AdaptiveMaxWidth`, and
  `AdaptiveBreakpoint` (`compact`, `medium`, `expanded`, `large`, `extraLarge`).
- **Keyboard-safe & `const`-safe**: Ignores `MediaQuery.viewInsetsOf`, rebuilds `InheritedWidget`
  dependents and mounted `const` widgets when scale factors change.
- **Drop-in migration**: Includes `@Deprecated` `ScreenUtil`, `ScreenUtilInit`, and `LayoutScope`
  aliases.
- **Native AI Agent Skill**: Ships `skills/adaptive-units-responsive-layout/SKILL.md` (`skills@`).
- Depends on `package:flutter/widgets.dart` only.
