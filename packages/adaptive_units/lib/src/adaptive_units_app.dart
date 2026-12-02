import 'package:flutter/widgets.dart';

import 'adaptive_units_core.dart';

/// Builds [child] or [builder] with [AdaptiveUnits] configured for the window.
typedef AdaptiveUnitsBuilder = Widget Function(
    BuildContext context, Widget? child);

/// Root widget that keeps [AdaptiveUnits] synchronized with the window and
/// rebuilds descendants when scale factors change.
///
/// Place it above `MaterialApp` (or `WidgetsApp`):
/// ```dart
/// AdaptiveUnitsApp.anyScreen(
///   designSize: const Size(375, 812),
///   builder: (context, child) => MaterialApp(home: child),
///   child: const HomePage(),
/// )
/// ```
class AdaptiveUnitsApp extends StatefulWidget {
  /// Creates the root adaptive scope. Give [builder], [child], or both.
  const AdaptiveUnitsApp({
    super.key,
    this.builder,
    this.child,
    this.designSize = AdaptiveUnits.defaultSize,
    this.splitScreenMode = false,
    this.minTextAdapt = false,
    this.compactWidth = AdaptiveUnits.defaultCompactWidth,
    this.adaptOrientation = false,
    this.minScale,
    this.maxScale,
  }) : assert(builder != null || child != null, 'Give builder or child.');

  /// Scales smoothly across **any screen** (portrait phones, landscape phones,
  /// foldables, dual-screen, tablets, and desktop) with orientation-aware
  /// `designSize` and clamped scaling (`minScale`..`maxScale`).
  const AdaptiveUnitsApp.anyScreen({
    super.key,
    this.builder,
    this.child,
    this.designSize = AdaptiveUnits.defaultSize,
    this.splitScreenMode = false,
    this.minTextAdapt = true,
    this.compactWidth = double.infinity,
    this.adaptOrientation = true,
    double this.minScale = 0.85,
    double this.maxScale = 1.25,
  }) : assert(builder != null || child != null, 'Give builder or child.');

  /// Builds the app; receives [child].
  final AdaptiveUnitsBuilder? builder;

  /// Passed to [builder], or shown directly when there is no [builder].
  final Widget? child;

  /// The size the design was drawn at, in logical pixels.
  final Size designSize;

  /// Treat window heights under 700 as 700 (split screen, landscape phones).
  final bool splitScreenMode;

  /// Scale text by the smaller of the width and height factors.
  final bool minTextAdapt;

  /// Window width from which every factor is 1. `double.infinity` scales on
  /// every width.
  final double compactWidth;

  /// Swap [designSize] width and height automatically in landscape.
  final bool adaptOrientation;

  /// Optional lower bound for scale factors (e.g. `0.85`).
  final double? minScale;

  /// Optional upper bound for scale factors (e.g. `1.25`).
  final double? maxScale;

  @override
  State<AdaptiveUnitsApp> createState() => _AdaptiveUnitsAppState();
}

class _AdaptiveUnitsAppState extends State<AdaptiveUnitsApp> {
  bool _configured = false;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeSizeOf(context) == null) {
      return MediaQuery.fromView(
        view: View.of(context),
        child: Builder(builder: _scoped),
      );
    }
    return _scoped(context);
  }

  Widget _scoped(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final data = MediaQueryData(
      size: size,
      devicePixelRatio: MediaQuery.devicePixelRatioOf(context),
      padding: MediaQuery.paddingOf(context),
      textScaler: MediaQuery.textScalerOf(context),
    );
    final changed = AdaptiveUnits.configure(
      data: data,
      designSize: widget.designSize,
      splitScreenMode: widget.splitScreenMode,
      minTextAdapt: widget.minTextAdapt,
      compactWidth: widget.compactWidth,
      adaptOrientation: widget.adaptOrientation,
      minScale: widget.minScale,
      maxScale: widget.maxScale,
    );
    if (changed && _configured) _rebuildDescendants();
    _configured = true;

    final content =
        widget.builder?.call(context, widget.child) ?? widget.child!;
    return AdaptiveScope(
      metrics: AdaptiveUnits().metrics,
      child: content,
    );
  }

  void _rebuildDescendants() {
    void mark(Element element) {
      if (element.mounted && element is ComponentElement && !element.dirty) {
        element.markNeedsBuild();
      }
      element.visitChildren(mark);
    }

    (context as Element).visitChildren(mark);
  }
}
