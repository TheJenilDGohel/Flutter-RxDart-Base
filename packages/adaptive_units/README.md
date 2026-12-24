<p align="center">
  <img src="https://raw.githubusercontent.com/TheJenilDGohel/Flutter-RxDart-Base/main/packages/adaptive_units/assets/adaptive_units_logo.png" width="340" alt="adaptive_units" />
</p>

<p align="center">
  <strong>Responsive sizing, container-aware panes, and Material 3 breakpoints for any Flutter screen — with zero external dependencies.</strong>
</p>

<p align="center">
  <a href="https://pub.dev/packages/adaptive_units"><img src="https://img.shields.io/badge/version-0.0.1-2962FF.svg" alt="adaptive_units 0.0.1"></a>
  <a href="https://opensource.org/licenses/MIT"><img src="https://img.shields.io/badge/license-MIT-purple.svg" alt="License: MIT"></a>
  <img src="https://img.shields.io/badge/dependencies-zero-brightgreen.svg" alt="Zero Dependencies">
  <img src="https://img.shields.io/badge/AI%20Skills-ready-00C3FF.svg" alt="AI Agent Skills Ready">
  <img src="https://img.shields.io/badge/platform-android%20%7C%20ios%20%7C%20web%20%7C%20macos%20%7C%20windows%20%7C%20linux-blue.svg" alt="Platforms">
</p>

---

**`adaptive_units`** unifies artboard pixel scaling (`.w`, `.h`, `.r`, `.sp`), screen percentages (`.sw`, `.sh`), container-aware panes (`AdaptivePane`), and Material 3 macro-layouts (`AdaptiveRowColumn`, `AdaptiveMaxWidth`, `context.responsive`) into a single `package:flutter/widgets.dart`-only package — engineered for **human developers and AI coding agents**.

---

## 📱 Live Multi-Screen Preview

Captured from the included [example app](example/lib/main.dart) across **Phone Portrait (`375×812 dp` · `COMPACT`)**, **Tablet (`768×1024 dp` · `MEDIUM`)**, and **Desktop (`1280×800 dp` · `LARGE`)**:

| Phone Portrait (`375×812 dp` · `COMPACT`) | Tablet (`768×1024 dp` · `MEDIUM`) |
| :---: | :---: |
| <img src="https://raw.githubusercontent.com/TheJenilDGohel/Flutter-RxDart-Base/main/packages/adaptive_units/assets/preview_compact.png" width="240" alt="compact phone" /> | <img src="https://raw.githubusercontent.com/TheJenilDGohel/Flutter-RxDart-Base/main/packages/adaptive_units/assets/preview_tablet.png" width="440" alt="tablet" /> |

<p align="center">
  <strong>Desktop Web (<code>1280×800 dp</code> · <code>LARGE</code>)</strong><br/><br/>
  <img src="https://raw.githubusercontent.com/TheJenilDGohel/Flutter-RxDart-Base/main/packages/adaptive_units/assets/preview_desktop.png" width="720" alt="desktop web" />
</p>

## 🎬 Live Demo

<p align="center">
  <img src="https://raw.githubusercontent.com/TheJenilDGohel/Flutter-RxDart-Base/main/packages/adaptive_units/assets/demo.gif" width="280" alt="adaptive_units live demo" />
</p>

### What the Showcase Demonstrates
- **Artboard Scaling & Live Sliders**: Simulate any screen width/height (`240–600dp` × `400–900dp`) and watch `.w`, `.h`, `.r`, and `.sp` scale factors update in real time.
- **Any-Screen vs Compact-Only**: Toggle between `AdaptiveUnitsApp.anyScreen` and `AdaptiveUnitsApp` at the root and inspect live scale pills.
- **Independent `AdaptivePane` Scopes**: On `MEDIUM`+ screens, `AdaptiveRowColumn` places two `AdaptivePane` columns side-by-side (`5:7` flex) with independent local scale factors.
- **Breakpoint Inspector & Responsive Grid**: Live Material 3 5-band ruler (`compact` → `extraLarge`) and a `context.responsive<T>` grid adapting across `1`, `2`, `3`, and `4` columns.
- **Keyboard-Safe Rebuilds & Migration Guide**: Proves `viewInsets` changes trigger `0` rebuilds, alongside a 1:1 `flutter_screenutil` symbol mapping table.

---

## 🔬 R&D: How `adaptive_units` Compares

Flutter developers traditionally had to combine 2–3 separate packages (`flutter_screenutil` + `responsive_framework` + `sizer`) and still hit edge cases on foldables, landscape phones, and keyboard animations. `adaptive_units` solves all of them in one zero-dependency package:

| Capability | `flutter_screenutil` | `flutter_screenutil_plus` | `responsive_framework` | `sizer` | `adaptive_units` |
|---|---|---|---|---|---|
| **Dependencies / Coupling** | `material.dart` | `material.dart` | `material.dart` | `material.dart` | **`widgets.dart` only** |
| **Artboard Scaling (`.w/.h/.r/.sp`)** | ✅ Yes | ✅ Yes | ❌ Macro only | ❌ `%` only | **✅ Yes (`num` & `context`)** |
| **Screen Percentages (`.sw/.sh`)** | ✅ Yes | ✅ Yes | ❌ No | ✅ Yes | **✅ Yes (`num` & `context`)** |
| **Landscape & Clamped Scaling** | ❌ Stretches/blows up | ⚠️ Manual | ⚠️ Breakpoints | ❌ Stretches | **✅ Built-in (`anyScreen`)** |
| **`AdaptivePane` (Container-Aware Split-Pane Scope)** | ❌ Window only | ✅ `LayoutScope` | ❌ Window only | ❌ Window only | **✅ Built-in** |
| **`AdaptiveRowColumn` (Adaptive Navigation Shell)** | ❌ No | ⚠️ Basic | ✅ `ResponsiveRowColumn` | ❌ No | **✅ Built-in (+ `AdaptiveMaxWidth`)** |
| **Keyboard Inset Isolation** | ❌ Rebuilds on keyboard | ✅ Scoped | ✅ Yes | ❌ Rebuilds | **✅ Ignores `viewInsets`** |
| **Private `const` Widget Rebuilds** | ❌ Skips `_Private` | ⚠️ `context` only | N/A | ❌ Skips | **✅ Rebuilds both** |
| **Native AI Agent Skill (`skills@`)** | ❌ No | ❌ No | ❌ No | ❌ No | **✅ Built-in** |

---

## SDK compatibility

The declared runtime minimum is Flutter 3.16 / Dart 3.2. The package-only minimum-SDK CI fixture excludes the example app's separate, newer design-system dependencies. The CI matrix covers Flutter 3.16.0, 3.47.8 and 3.50.0; the modern toolchains also cover package publishing preflight and the example. Dart 4 is not claimed until an actual compatible Flutter toolchain can be tested.

## Scope isolation and responsive composition

Use context-scoped sizing for nested panes and multi-window apps. Each root
owns an immutable `AdaptiveScalePolicy`; descendant panes inherit the closest
policy, not values from the last root that happened to build. Existing
`16.w` / `16.sp` calls remain available for a single legacy root. When multiple
roots coexist, configure independent roots with `legacyGlobal: false` and use
`context.w(16)` / `context.sp(16)` rather than context-free extensions.

```dart
AdaptiveUnitsApp.anyScreen(
  legacyGlobal: false,
  breakpoints: const AdaptiveBreakpoints(
    medium: 480,
    expanded: 800,
    large: 1200,
    extraLarge: 1600,
  ),
  builder: (context, child) {
    final inset = context.adaptiveValue(
      const AdaptiveValues(compact: 12.0, expanded: 24.0),
    );
    return Padding(padding: EdgeInsets.all(inset), child: child);
  },
  child: const SizedBox.shrink(),
)
```

- `autoRebuild: false` opts a legacy root into targeted inherited dependencies;
  widgets using context-free numeric extensions are no longer force-refreshed.
- `AdaptivePane(clearMinScale: true, clearMaxScale: true)` can remove inherited
  scale clamps. Unbounded axes fall back to the nearest parent scope.
- `context.adaptive.heightClass` distinguishes compact (<480dp), medium
  (480–899dp), and expanded (≥900dp) heights independently of width.
- `AdaptiveBreakpoints` configures ordered width bands; the default remains
  Material 3. It is separate from the artboard scaling cutoff `compactWidth`.
- `AdaptiveWrapGrid` uses the available container width even if the viewport
  is much larger. Its optional minimum tile width reduces columns as needed;
  it preserves natural tile heights. Use a sliver grid for long collections.

```dart
AdaptiveWrapGrid(
  columns: const AdaptiveValues(compact: 1, medium: 2, expanded: 3),
  minItemWidth: 140,
  children: const [
    SizedBox(height: 80),
    SizedBox(height: 100),
    SizedBox(height: 60),
  ],
)
```

The `sp` scale adjusts design sizes, not accessibility settings. Flutter still
applies its own text scaler. Do not disable system text scaling to avoid layout
overflow. The package does not calculate display hinge geometry automatically:
use Flutter's display-feature APIs and wrap each usable pane.

## 🧠 Architecture & How It Works

`adaptive_units` is organized into four clean layers:

1. **Root Scope (`AdaptiveUnitsApp` & `AdaptiveUnitsApp.anyScreen`)**
   - Subscribes only to `MediaQuery.sizeOf`, `devicePixelRatioOf`, `paddingOf`, and `textScalerOf` — **never** `viewInsetsOf`, so opening the soft keyboard never triggers full-app rebuilds.
   - Wraps the subtree in an `AdaptiveScope` (`InheritedWidget`) for targeted `context.*` rebuilds, and safely refreshes mounted `const` `ComponentElement`s when scale factors change.
2. **Two Scaling Policies**
   - **`AdaptiveUnitsApp.anyScreen(...)`** *(recommended)*: Sets `compactWidth: double.infinity`, `adaptOrientation: true` (automatically swaps `designSize` width/height in landscape), and clamps scale factors (`minScale: 0.85`, `maxScale: 1.25`) so UI stays crisp on small phones, large phones, foldables, tablets, and desktop.
   - **`AdaptiveUnitsApp(...)`** *(compact-only)*: Scales below `compactWidth` (`600dp` by default) and locks all factors to `1.0` from `600dp` up when you prefer strict `1:1` tablet/desktop sizing.
3. **Container-Aware Panes (`AdaptivePane`)**
   - Uses `LayoutBuilder` to measure the local `BoxConstraints` of a sidebar, split-view column, or dual-screen half, and injects a nested `AdaptiveScope` so `context.w(...)` / `context.sp(...)` / `context.adaptive` scale to that pane instead of the full screen.
4. **Material 3 Breakpoints (`AdaptiveBreakpoint`)**
   - `compact` (`< 600dp`) · `medium` (`600–839dp`) · `expanded` (`840–1199dp`) · `large` (`1200–1599dp`) · `extraLarge` (`≥ 1600dp`).
   - `context.responsive<T>(compact: ..., medium: ..., expanded: ...)` cascades down to the nearest defined smaller breakpoint automatically.

---

## 🚀 Installation

```bash
flutter pub add adaptive_units
```

Or in `pubspec.yaml`:

```yaml
dependencies:
  adaptive_units: ^0.0.1
```

---

## 🛠️ Quick Start

### 1. Wrap Your Root App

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
```

### 2. Choose `context.*` or `num.*` Ergonomics

- **Prefer `context.w(16)` / `context.sp(14)`** inside `AdaptivePane` split-views or when you want targeted `InheritedWidget` rebuilds.
- **Use `16.w` / `14.sp`** for ultra-concise window-level sizing in widgets or design tokens.

```dart
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final cols = context.responsive(compact: 1, medium: 2, expanded: 3);

    return AdaptiveMaxWidth(
      maxWidth: 840,
      child: Padding(
        padding: EdgeInsets.all(context.w(16)), // or 16.w
        child: Column(
          children: [
            Text(
              'Columns: $cols',
              style: TextStyle(fontSize: context.sp(18)), // or 18.sp
            ),
            12.verticalSpace,
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(context.r(12)), // or 12.r
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

### 3. Split-Screen, Foldables & Auto Row/Column

```dart
AdaptiveRowColumn(
  spacing: context.w(16),
  children: [
    Expanded(
      flex: context.adaptive.isCompact ? 0 : 1,
      child: AdaptivePane(
        builder: (paneContext, _) => MasterList(
          padding: paneContext.w(16), // scales to pane width!
        ),
      ),
    ),
    Expanded(
      flex: context.adaptive.isCompact ? 0 : 1,
      child: AdaptivePane(
        builder: (paneContext, _) => DetailView(
          titleSize: paneContext.sp(20),
        ),
      ),
    ),
  ],
)
```

---

## 📖 Complete API Reference

| API | Description |
|---|---|
| `AdaptiveUnitsApp` / `.anyScreen` | Root scope widget configuring `designSize`, `compactWidth`, `adaptOrientation`, `minScale`, `maxScale`, `minTextAdapt`, and `splitScreenMode` |
| `AdaptivePane` | Container-aware scope using `LayoutBuilder` + `AdaptiveScope` for split-panes and foldables |
| `AdaptiveBuilder` | Convenience builder passing `(BuildContext, AdaptiveMetrics)` |
| `AdaptiveRowColumn` | Switches `Column` ↔ `Row` automatically at `rowFrom` (default `AdaptiveBreakpoint.medium`, `600dp`) |
| `AdaptiveMaxWidth` | Centers and caps content width on wide screens (default `840dp`) |
| `.w` / `context.w(n)` | Scaled by active `scaleWidth` |
| `.h` / `context.h(n)` | Scaled by active `scaleHeight` (`splitScreenMode` clamps heights `< 700` to `700`) |
| `.r` / `context.r(n)` | Scaled by `min(scaleWidth, scaleHeight)` (radii, icons, square boxes) |
| `.sp` / `context.sp(n)` | Scaled by `scaleText` (`Text` applies OS `TextScaler` on top) |
| `.spMin` / `.spMax` | `.sp` clamped to never exceed / drop below design size |
| `.dm` / `.dg` | Scaled by `max(scaleWidth, scaleHeight)` / `scaleWidth * scaleHeight` |
| `.sw` / `.sh` | Fraction of active window or `AdaptivePane` width / height (`0.5.sw`) |
| `.verticalSpace` / `.horizontalSpace` | `SizedBox` with `.h` / `.w` |
| `context.adaptive` | Active `AdaptiveMetrics` (`screenWidth`, `screenHeight`, `orientation`, `isCompact`, `isMedium`, `isExpanded`, `breakpoint`, `scaleWidth`, `scaleHeight`, `scaleText`) |
| `context.responsive<T>(...)` | Cascading value selector by `AdaptiveBreakpoint` (`compact`, `medium`, `expanded`, `large`, `extraLarge`) |
| `AdaptiveUnits.configure(...)` / `reset()` | Headless/unit-test configuration without needing a widget tree |

---

## 🧪 Running the Example & Tests

```bash
cd example
flutter pub get
flutter test
flutter run
```

---

## 🤖 AI Agent Skill Support

`adaptive_units` ships a native Dart/Flutter package skill (`skills/adaptive-units-responsive-layout/SKILL.md`). Install it directly into your AI coding agent (Antigravity, Claude Code, Cursor, Copilot, Cline, Codex):

```bash
dart run skills@ get --all
```

---

## 🔄 Migrating from `flutter_screenutil`

1. Replace `flutter_screenutil` with `adaptive_units` in `pubspec.yaml`.
2. Replace `package:flutter_screenutil/flutter_screenutil.dart` with `package:adaptive_units/adaptive_units.dart`.
3. Swap `ScreenUtilInit` → `AdaptiveUnitsApp` (or `AdaptiveUnitsApp.anyScreen`) and `ScreenUtil()` → `AdaptiveUnits()`.
4. `@Deprecated` aliases (`ScreenUtil`, `ScreenUtilInit`, `LayoutScope`) are included for zero-breakage gradual migration.

---

## 📄 License

<p align="center">
  <img src="https://raw.githubusercontent.com/TheJenilDGohel/Flutter-RxDart-Base/main/packages/adaptive_units/assets/au_logo.png" width="52" alt="adaptive_units icon" />
</p>

<p align="center">
  Licensed under the <a href="LICENSE">MIT License</a> · Built for the <a href="https://github.com/TheJenilDGohel/Flutter-RxDart-Base">Flutter-RxDart-Base</a> ecosystem.
</p>
