import 'package:flutter/widgets.dart';

import 'adaptive_metrics.dart';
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
    this.breakpoints = const AdaptiveBreakpoints(),
    this.legacyGlobal = true,
    this.autoRebuild = true,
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
    this.breakpoints = const AdaptiveBreakpoints(),
    this.legacyGlobal = true,
    this.autoRebuild = true,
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

  /// Window width thresholds; inherited by panes unless a pane overrides them.
  final AdaptiveBreakpoints breakpoints;

  /// Keep the context-free numeric extensions synchronized (legacy behavior).
  /// Set false on independent/nested roots and use context-aware extensions.
  final bool legacyGlobal;

  /// Also refresh legacy numeric-extension widgets when factors change.
  /// Set false for targeted inherited dependencies only. Has no effect when
  /// [legacyGlobal] is false.
  final bool autoRebuild;

  @override
  State<AdaptiveUnitsApp> createState() => _AdaptiveUnitsAppState();
}

class _AdaptiveUnitsAppState extends State<AdaptiveUnitsApp> {
  AdaptiveMetrics? _previous;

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
    final policy = AdaptiveScalePolicy(
      designSize: widget.designSize,
      splitScreenMode: widget.splitScreenMode,
      minTextAdapt: widget.minTextAdapt,
      compactWidth: widget.compactWidth,
      adaptOrientation: widget.adaptOrientation,
      minScale: widget.minScale,
      maxScale: widget.maxScale,
      breakpoints: widget.breakpoints,
    );
    final metrics = policy.metrics(data.size);
    final previous = _previous;
    if (widget.legacyGlobal) {
      AdaptiveUnits.configurePolicy(data: data, policy: policy);
      if (widget.autoRebuild &&
          previous != null &&
          (previous.scaleWidth != metrics.scaleWidth ||
              previous.scaleHeight != metrics.scaleHeight ||
              previous.scaleText != metrics.scaleText)) {
        _rebuildDescendants();
      }
    }
    _previous = metrics;

    return AdaptiveScope(
      metrics: metrics,
      policy: policy,
      child: widget.builder == null
          ? widget.child!
          : Builder(
              builder: (innerContext) =>
                  widget.builder!(innerContext, widget.child),
            ),
    );
  }

  void _rebuildDescendants() {
    void mark(Element element) {
      // An independent nested root owns its rebuild policy.
      if (element.widget is AdaptiveUnitsApp) return;
      if (element.mounted && element is ComponentElement && !element.dirty) {
        element.markNeedsBuild();
      }
      element.visitChildren(mark);
    }

    (context as Element).visitChildren(mark);
  }
}
