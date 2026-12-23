---
seo_title: "adaptive_units: responsive sizing for Flutter"
description: "Explore adaptive sizing for Flutter phones, foldables, tablets and desktops, with unit helpers and no external dependencies."
---

![adaptive_units icon](../assets/adaptive-units-icon.png){ width="64" }

# adaptive_units

Responsive and adaptive sizing for **any Flutter screen** — portrait phones, landscape phones, foldables, dual-screen, tablets, and desktop — with **zero external dependencies** (`package:flutter/widgets.dart` only).

**Repository version:** 0.0.1-beta.1. The template currently resolves this package from Git. Package SDK floor: Flutter 3.16+ / Dart 3.2+; the generated project's higher floor still applies.

## Features

- **Any-Screen Scaling (`AdaptiveUnitsApp.anyScreen`)**: Automatically adapts `designSize` for landscape orientation and clamps scale factors (`0.85`–`1.25` by default) so UI scales smoothly across every screen size without stretching or blowing up.
- **Compact-Only Policy (`AdaptiveUnitsApp`)**: Scales below `600dp` and runs `1:1` from `600dp` up when pairing with `WindowSize` / `AppContentWidth`.
- **Container-Aware (`AdaptivePane`)**: Scope split-panes, sidebars, and dual-screen columns so `context.w(...)` and `context.sp(...)` scale relative to the pane's `BoxConstraints`.
- **Targeted Rebuilds + Breakpoints**: `context.w(...)`, `context.sp(...)`, `context.adaptive`, and `AdaptiveBuilder` use `InheritedWidget` (`AdaptiveScope`) and expose `isCompact`, `isMedium`, `isExpanded`, `isLandscape`, and `AdaptiveBreakpoint`.
- **Drop-In Migration**: Includes `@Deprecated` aliases (`ScreenUtil`, `ScreenUtilInit`, `LayoutScope`) for gradual migration.

## Usage

```dart
import 'package:adaptive_units/adaptive_units.dart';
import 'package:flutter/widgets.dart';

void main() => runApp(
  AdaptiveUnitsApp.anyScreen(
    designSize: const Size(375, 812),
    builder: (context, child) => WidgetsApp(
      color: const Color(0xFF2962FF),
      builder: (context, _) => child!,
    ),
    child: const HomePage(),
  ),
);

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.all(context.w(16)),
    child: Text('Hello', style: TextStyle(fontSize: context.sp(18))),
  );
}
```
