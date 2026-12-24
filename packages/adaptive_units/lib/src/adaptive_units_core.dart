import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'adaptive_metrics.dart';

/// Scales sizes written against a design artboard to any window or
/// [AdaptivePane].
///
/// Use [AdaptiveUnitsApp] (or [AdaptiveUnitsApp.anyScreen]) at the root of
/// your app, then size UI with either:
/// - `num` extensions (`16.w`, `24.h`, `12.r`, `14.sp`, `16.horizontalSpace`)
/// - `BuildContext` extensions (`context.w(16)`, `context.sp(14)`,
///   `context.adaptive`) for targeted `InheritedWidget` rebuilds and
///   container-aware [AdaptivePane] scaling.
final class AdaptiveUnits {
  /// The singleton instance read by `.w` / `.h` / `.r` / `.sp` extensions.
  factory AdaptiveUnits() => _instance;

  AdaptiveUnits._();

  static final AdaptiveUnits _instance = AdaptiveUnits._();

  /// Design size used when none is given.
  static const Size defaultSize = Size(360, 690);

  /// Material 3 compact limit: sizes scale below this width by default.
  static const double defaultCompactWidth = 600;

  MediaQueryData? _data;
  AdaptiveScalePolicy _policy = const AdaptiveScalePolicy();

  /// Current legacy global configuration. Scoped widgets do not inherit this
  /// when a nearer [AdaptiveScope] supplies its own policy.
  AdaptiveScalePolicy get policy => _policy;

  /// Resolves [AdaptiveMetrics] from the nearest [AdaptiveUnitsApp] or
  /// [AdaptivePane] above [context], falling back to the global
  /// [AdaptiveUnits] instance if none is found.
  static AdaptiveMetrics of(BuildContext context) =>
      AdaptiveScope.maybeOf(context) ?? _instance.metrics;

  /// Sets window [data] and options manually from [context]. Prefer
  /// [AdaptiveUnitsApp], which also rebuilds the tree when the scale changes.
  static void init(
    BuildContext context, {
    Size designSize = defaultSize,
    bool splitScreenMode = false,
    bool minTextAdapt = false,
    double compactWidth = defaultCompactWidth,
    bool adaptOrientation = false,
    double? minScale,
    double? maxScale,
  }) {
    configure(
      data: MediaQuery.of(context),
      designSize: designSize,
      splitScreenMode: splitScreenMode,
      minTextAdapt: minTextAdapt,
      compactWidth: compactWidth,
      adaptOrientation: adaptOrientation,
      minScale: minScale,
      maxScale: maxScale,
      replacePolicy: true,
    );
  }

  /// Applies [data] and options. Returns `true` when a scale factor changed.
  ///
  /// Omitted options retain legacy values unless [replacePolicy] is true,
  /// which starts from defaults (including clearing omitted scale clamps).
  static bool configure({
    required MediaQueryData data,
    Size? designSize,
    bool? splitScreenMode,
    bool? minTextAdapt,
    double? compactWidth,
    bool? adaptOrientation,
    double? minScale,
    double? maxScale,
    AdaptiveBreakpoints? breakpoints,
    bool replacePolicy = false,
  }) {
    final policy = (replacePolicy
            ? const AdaptiveScalePolicy()
            : _instance._policy)
        .derive(
      designSize: designSize,
      splitScreenMode: splitScreenMode,
      minTextAdapt: minTextAdapt,
      compactWidth: compactWidth,
      adaptOrientation: adaptOrientation,
      minScale: minScale,
      maxScale: maxScale,
      breakpoints: breakpoints,
    );
    return configurePolicy(data: data, policy: policy);
  }

  /// Replaces the entire legacy global configuration.
  static bool configurePolicy({
    required MediaQueryData data,
    required AdaptiveScalePolicy policy,
  }) {
    // Validate before mutating the global state.
    policy.metrics(data.size);
    final before = _instance._factors;
    _instance
      .._data = data
      .._policy = policy;
    return _instance._factors != before;
  }

  /// Resets window data and options back to defaults (factors of 1).
  /// Intended for tests.
  @visibleForTesting
  static void reset() {
    _instance
      .._data = null
      .._policy = const AdaptiveScalePolicy();
  }

  /// Computes [AdaptiveMetrics] for an arbitrary [size] using the given
  /// options (or the current [AdaptiveUnits] defaults).
  AdaptiveMetrics computeMetrics(
    Size size, {
    Size? designSize,
    bool? splitScreenMode,
    bool? minTextAdapt,
    double? compactWidth,
    bool? adaptOrientation,
    double? minScale,
    double? maxScale,
  }) {
    return _policy
        .derive(
          designSize: designSize,
          splitScreenMode: splitScreenMode,
          minTextAdapt: minTextAdapt,
          compactWidth: compactWidth,
          adaptOrientation: adaptOrientation,
          minScale: minScale,
          maxScale: maxScale,
        )
        .metrics(size);
  }

  (double, double, double) get _factors => (scaleWidth, scaleHeight, scaleText);

  /// Resolved metrics for the current window.
  AdaptiveMetrics get metrics {
    final data = _data;
    if (data == null) return AdaptiveMetrics.identity;
    return computeMetrics(data.size);
  }

  /// Design size sizes are written against.
  Size get designSize => _policy.designSize;

  /// Window width below which sizes scale (`double.infinity`: always).
  double get compactWidth => _policy.compactWidth;

  /// Whether [designSize] swaps width/height when orientation changes.
  bool get adaptOrientation => _policy.adaptOrientation;

  /// Minimum scale factor clamp, if any.
  double? get minScale => _policy.minScale;

  /// Maximum scale factor clamp, if any.
  double? get maxScale => _policy.maxScale;

  /// True when scaling is active.
  bool get scales {
    return _data != null && metrics.scales;
  }

  /// Window width in logical pixels.
  double get screenWidth => _data?.size.width ?? _policy.designSize.width;

  /// Window height in logical pixels.
  double get screenHeight => _data?.size.height ?? _policy.designSize.height;

  /// Physical pixels per logical pixel.
  double get pixelRatio => _data?.devicePixelRatio ?? 1;

  /// Top system inset (status bar) in logical pixels.
  double get statusBarHeight => _data?.padding.top ?? 0;

  /// Bottom system inset (navigation bar) in logical pixels.
  double get bottomBarHeight => _data?.padding.bottom ?? 0;

  /// OS text-size setting (`Text` applies it on top of `.sp`).
  TextScaler get textScaler => _data?.textScaler ?? TextScaler.noScaling;

  /// Portrait or landscape, from the window size.
  Orientation get orientation =>
      screenWidth > screenHeight ? Orientation.landscape : Orientation.portrait;

  /// Width scale factor.
  double get scaleWidth => metrics.scaleWidth;

  /// Height scale factor.
  double get scaleHeight => metrics.scaleHeight;

  /// Text scale factor.
  double get scaleText => metrics.scaleText;

  /// [width] scaled by [scaleWidth].
  double setWidth(num width) => metrics.setWidth(width);

  /// [height] scaled by [scaleHeight].
  double setHeight(num height) => metrics.setHeight(height);

  /// [r] scaled by the smaller factor (radii, square sizes, icons).
  double radius(num r) => metrics.radius(r);

  /// [d] scaled by the larger factor.
  double diameter(num d) => metrics.diameter(d);

  /// [d] scaled by both factors.
  double diagonal(num d) => metrics.diagonal(d);

  /// Font size [fontSize] scaled by [scaleText].
  double setSp(num fontSize) => metrics.setSp(fontSize);
}

/// Immutable scaling policy, inherited by nested panes instead of mutating a
/// process-wide singleton. A new policy can be created for each Flutter view.
@immutable
final class AdaptiveScalePolicy {
  /// Creates an immutable scale policy.
  const AdaptiveScalePolicy({
    this.designSize = AdaptiveUnits.defaultSize,
    this.splitScreenMode = false,
    this.minTextAdapt = false,
    this.compactWidth = AdaptiveUnits.defaultCompactWidth,
    this.adaptOrientation = false,
    this.minScale,
    this.maxScale,
    this.breakpoints = const AdaptiveBreakpoints(),
  });

  /// Design artboard dimensions.
  final Size designSize;

  /// Apply the legacy minimum height of 700 logical pixels.
  final bool splitScreenMode;

  /// Use the smaller width/height factor for typography.
  final bool minTextAdapt;

  /// Width at which scaling stops (infinity scales all widths).
  final double compactWidth;

  /// Swap artboard orientation on landscape/portrait changes.
  final bool adaptOrientation;

  /// Optional lower bound on the scale factors.
  final double? minScale;

  /// Optional upper bound on the scale factors.
  final double? maxScale;

  /// Width bands inherited by descendant panes.
  final AdaptiveBreakpoints breakpoints;

  /// Derives a child policy with only the supplied overrides. Clear inherited
  /// clamps explicitly when creating a pane with an unrestricted scale.
  AdaptiveScalePolicy derive({
    Size? designSize,
    bool? splitScreenMode,
    bool? minTextAdapt,
    double? compactWidth,
    bool? adaptOrientation,
    double? minScale,
    double? maxScale,
    bool clearMinScale = false,
    bool clearMaxScale = false,
    AdaptiveBreakpoints? breakpoints,
  }) =>
      AdaptiveScalePolicy(
        designSize: designSize ?? this.designSize,
        splitScreenMode: splitScreenMode ?? this.splitScreenMode,
        minTextAdapt: minTextAdapt ?? this.minTextAdapt,
        compactWidth: compactWidth ?? this.compactWidth,
        adaptOrientation: adaptOrientation ?? this.adaptOrientation,
        minScale: clearMinScale ? minScale : minScale ?? this.minScale,
        maxScale: clearMaxScale ? maxScale : maxScale ?? this.maxScale,
        breakpoints: breakpoints ?? this.breakpoints,
      );

  /// Resolves finite, nonnegative layout constraints independently of
  /// the legacy singleton.
  AdaptiveMetrics metrics(Size size) {
    final lo = minScale ?? 0.0;
    final hi = maxScale ?? double.infinity;
    if (!designSize.width.isFinite ||
        !designSize.height.isFinite ||
        designSize.width <= 0 ||
        designSize.height <= 0 ||
        compactWidth.isNaN ||
        compactWidth < 0 ||
        !lo.isFinite ||
        lo < 0 ||
        hi.isNaN ||
        hi < lo ||
        !size.width.isFinite ||
        !size.height.isFinite ||
        size.width < 0 ||
        size.height < 0 ||
        !breakpoints.medium.isFinite ||
        !breakpoints.expanded.isFinite ||
        !breakpoints.large.isFinite ||
        !breakpoints.extraLarge.isFinite ||
        breakpoints.medium <= 0 ||
        breakpoints.expanded <= breakpoints.medium ||
        breakpoints.large <= breakpoints.expanded ||
        breakpoints.extraLarge <= breakpoints.large) {
      throw ArgumentError('Invalid adaptive size, scale or breakpoint policy');
    }
    final width = size.width;
    final height = size.height;
    final checkWidth = adaptOrientation ? math.min(width, height) : width;
    if (checkWidth >= compactWidth) {
      return AdaptiveMetrics(
        screenSize: size,
        scaleWidth: 1,
        scaleHeight: 1,
        scaleText: 1,
        scales: false,
        breakpoints: breakpoints,
      );
    }

    final swap = adaptOrientation &&
        ((width > height) != (designSize.width > designSize.height));
    final effectiveDesign =
        swap ? Size(designSize.height, designSize.width) : designSize;
    final rawW = width / effectiveDesign.width;
    final rawH =
        (splitScreenMode ? math.max(height, 700.0) : height) /
            effectiveDesign.height;
    if (!rawW.isFinite || !rawH.isFinite) {
      throw ArgumentError('Adaptive scale overflow');
    }
    final sw = rawW.clamp(lo, hi).toDouble();
    final sh = rawH.clamp(lo, hi).toDouble();
    return AdaptiveMetrics(
      screenSize: size,
      scaleWidth: sw,
      scaleHeight: sh,
      scaleText: minTextAdapt ? math.min(sw, sh) : sw,
      scales: true,
      breakpoints: breakpoints,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AdaptiveScalePolicy &&
      designSize == other.designSize &&
      splitScreenMode == other.splitScreenMode &&
      minTextAdapt == other.minTextAdapt &&
      compactWidth == other.compactWidth &&
      adaptOrientation == other.adaptOrientation &&
      minScale == other.minScale &&
      maxScale == other.maxScale &&
      breakpoints == other.breakpoints;

  @override
  int get hashCode => Object.hash(designSize, splitScreenMode, minTextAdapt,
      compactWidth, adaptOrientation, minScale, maxScale, breakpoints);
}

/// InheritedWidget providing [AdaptiveMetrics] to [AdaptiveUnits.of] and
/// `context.w` / `context.h` / `context.r` / `context.sp`.
class AdaptiveScope extends InheritedWidget {
  /// Creates an [AdaptiveScope] for [metrics].
  const AdaptiveScope({
    super.key,
    required this.metrics,
    this.policy,
    required super.child,
  });

  /// Metrics active in this subtree.
  final AdaptiveMetrics metrics;

  /// Scope-local policy, if provided. Custom scopes that only supply metrics
  /// continue to work and fall back to the legacy global policy for panes.
  final AdaptiveScalePolicy? policy;

  /// Nearest policy, or the legacy fallback outside an adaptive app.
  static AdaptiveScalePolicy policyOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AdaptiveScope>()?.policy ??
      AdaptiveUnits().policy;

  /// Returns the nearest [AdaptiveMetrics] above [context], if any.
  static AdaptiveMetrics? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AdaptiveScope>()?.metrics;

  @override
  bool updateShouldNotify(AdaptiveScope oldWidget) =>
      metrics != oldWidget.metrics || policy != oldWidget.policy;
}
