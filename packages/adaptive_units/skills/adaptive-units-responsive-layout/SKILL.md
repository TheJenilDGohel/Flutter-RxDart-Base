---
name: adaptive-units-responsive-layout
description: "Guidelines and rules for using adaptive_units to build responsive UI across any screen (phones, landscape, foldables, tablets, desktop) with AdaptiveUnitsApp, AdaptivePane, AdaptiveBuilder, and context/num extensions"
---

# adaptive_units — Responsive Layout & Scaling

`adaptive_units` provides clean, zero-dependency responsive sizing (`.w`, `.h`, `.r`, `.sp`, `context.w(...)`, `context.sp(...)`) and container-aware panes (`AdaptivePane`, `AdaptiveBuilder`) for Flutter.

## Setup in `main.dart`

### Universal Any-Screen Scaling (Recommended)
Scales across portrait phones, landscape phones, foldables, tablets, and desktop with orientation-aware `designSize` and clamped scaling (`0.85`..`1.25`):

```dart
import 'package:adaptive_units/adaptive_units.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(
  AdaptiveUnitsApp.anyScreen(
    designSize: const Size(375, 812),
    builder: (context, child) => MaterialApp(home: child),
    child: const HomePage(),
  ),
);
```

### Compact-Only Scaling (1:1 from 600dp up)
```dart
AdaptiveUnitsApp(
  designSize: const Size(375, 812),
  minTextAdapt: true,
  builder: (context, child) => MaterialApp(home: child),
  child: const HomePage(),
)
```

## Extensions Cheat Sheet

| API | Purpose | Behavior |
|---|---|---|
| `16.w` / `context.w(16)` | Widths & horizontal spacing | Scales by active `scaleWidth` |
| `24.h` / `context.h(24)` | Heights & vertical spacing | Scales by active `scaleHeight` |
| `12.r` / `context.r(12)` | Radii, square icons, avatars | Scales by `min(scaleWidth, scaleHeight)` |
| `16.sp` / `context.sp(16)` | Font sizes | Scales by `scaleText`; OS `TextScaler` applies on top |
| `0.5.sw` / `context.sw(0.5)` | Scope width fraction | 50% of active window or `AdaptivePane` width |
| `context.adaptive` | Breakpoint & metrics | `isCompact`, `isMedium`, `isExpanded`, `isLandscape`, `breakpoint` |
| `context.responsive(...)` | Breakpoint value | Cascading `compact`, `medium`, `expanded`, `large`, `extraLarge` |
| `AdaptiveRowColumn` | Auto Row / Column | Switches `Column` ↔ `Row` at `rowFrom` (default `medium`) |
| `AdaptiveMaxWidth` | Readable width cap | Centers and caps width on tablets/desktop (default `840dp`) |

## Split-Screen & Foldables (`AdaptiveBuilder` + `AdaptivePane`)

Wrap each pane of a split-screen or dual-column layout in `AdaptivePane` so `context.w(...)` / `context.sp(...)` scale to the pane's `BoxConstraints`:

```dart
AdaptiveBuilder(
  builder: (context, metrics) => metrics.isCompact
      ? const SingleColumnView()
      : const Row(
          children: [
            Expanded(child: AdaptivePane(child: MasterList())),
            Expanded(child: AdaptivePane(child: DetailView())),
          ],
        ),
)
```

## Good vs Bad Patterns

```dart
// ❌ BAD: Hardcoded pixel sizes that break on smaller phones or overflow
Padding(
  padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
  child: Text('Title', style: TextStyle(fontSize: 22.0)),
);

// ✅ GOOD: Adaptive units (either num or context-scoped)
Padding(
  padding: EdgeInsets.symmetric(horizontal: context.w(24), vertical: context.h(32)),
  child: Text('Title', style: TextStyle(fontSize: context.sp(22))),
);

// ❌ BAD: Using .w for border radius (distorts corners into ovals)
BorderRadius.circular(16.w);

// ✅ GOOD: Use .r / context.r for circular symmetry
BorderRadius.circular(context.r(16));
```
