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
  Size _designSize = defaultSize;
  bool _minTextAdapt = false;
  bool _splitScreenMode = false;
  double _compactWidth = defaultCompactWidth;
  bool _adaptOrientation = false;
  double? _minScale;
  double? _maxScale;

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
    );
  }

  /// Applies [data] and options. Returns `true` when a scale factor changed.
  static bool configure({
    required MediaQueryData data,
    Size? designSize,
    bool? splitScreenMode,
    bool? minTextAdapt,
    double? compactWidth,
    bool? adaptOrientation,
    double? minScale,
    double? maxScale,
  }) {
    final before = _instance._factors;
    _instance
      .._data = data
      .._designSize = designSize ?? _instance._designSize
      .._splitScreenMode = splitScreenMode ?? _instance._splitScreenMode
      .._minTextAdapt = minTextAdapt ?? _instance._minTextAdapt
      .._compactWidth = compactWidth ?? _instance._compactWidth
      .._adaptOrientation = adaptOrientation ?? _instance._adaptOrientation
      .._minScale = minScale ?? _instance._minScale
      .._maxScale = maxScale ?? _instance._maxScale;
    return _instance._factors != before;
  }

  /// Resets window data and options back to defaults (factors of 1).
  /// Intended for tests.
  @visibleForTesting
  static void reset() {
    _instance
      .._data = null
      .._designSize = defaultSize
      .._splitScreenMode = false
      .._minTextAdapt = false
      .._compactWidth = defaultCompactWidth
      .._adaptOrientation = false
      .._minScale = null
      .._maxScale = null;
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
    final targetDesign = designSize ?? _designSize;
    final useSplit = splitScreenMode ?? _splitScreenMode;
    final useMinText = minTextAdapt ?? _minTextAdapt;
    final limit = compactWidth ?? _compactWidth;
    final orient = adaptOrientation ?? _adaptOrientation;
    final lo = minScale ?? _minScale ?? 0.0;
    final hi = maxScale ?? _maxScale ?? double.infinity;

    final activeWidth = size.width;
    final activeHeight = size.height;
    final checkWidth =
        orient ? math.min(activeWidth, activeHeight) : activeWidth;
    final isScaling = checkWidth < limit;

    if (!isScaling) {
      return AdaptiveMetrics(
        screenSize: size,
        scaleWidth: 1,
        scaleHeight: 1,
        scaleText: 1,
        scales: false,
      );
    }

    final isLandscape = activeWidth > activeHeight;
    final designIsLandscape = targetDesign.width > targetDesign.height;
    final effectiveDesign = orient && (isLandscape != designIsLandscape)
        ? Size(targetDesign.height, targetDesign.width)
        : targetDesign;

    final rawW = activeWidth / effectiveDesign.width;
    final hSource = useSplit ? math.max(activeHeight, 700.0) : activeHeight;
    final rawH = hSource / effectiveDesign.height;

    final sw = rawW.clamp(lo, hi).toDouble();
    final sh = rawH.clamp(lo, hi).toDouble();
    final st = useMinText ? math.min(sw, sh) : sw;

    return AdaptiveMetrics(
      screenSize: size,
      scaleWidth: sw,
      scaleHeight: sh,
      scaleText: st,
      scales: true,
    );
  }

  (double, double, double) get _factors => (scaleWidth, scaleHeight, scaleText);

  /// Resolved metrics for the current window.
  AdaptiveMetrics get metrics {
    final data = _data;
    if (data == null) return AdaptiveMetrics.identity;
    return computeMetrics(data.size);
  }

  /// Design size sizes are written against.
  Size get designSize => _designSize;

  /// Window width below which sizes scale (`double.infinity`: always).
  double get compactWidth => _compactWidth;

  /// Whether [designSize] swaps width/height when orientation changes.
  bool get adaptOrientation => _adaptOrientation;

  /// Minimum scale factor clamp, if any.
  double? get minScale => _minScale;

  /// Maximum scale factor clamp, if any.
  double? get maxScale => _maxScale;

  /// True when scaling is active.
  bool get scales {
    final data = _data;
    if (data == null) return false;
    final checkWidth = _adaptOrientation
        ? math.min(data.size.width, data.size.height)
        : data.size.width;
    return checkWidth < _compactWidth;
  }

  /// Window width in logical pixels.
  double get screenWidth => _data?.size.width ?? _designSize.width;

  /// Window height in logical pixels.
  double get screenHeight => _data?.size.height ?? _designSize.height;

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

/// InheritedWidget providing [AdaptiveMetrics] to [AdaptiveUnits.of] and
/// `context.w` / `context.h` / `context.r` / `context.sp`.
class AdaptiveScope extends InheritedWidget {
  /// Creates an [AdaptiveScope] for [metrics].
  const AdaptiveScope({
    super.key,
    required this.metrics,
    required super.child,
  });

  /// Metrics active in this subtree.
  final AdaptiveMetrics metrics;

  /// Returns the nearest [AdaptiveMetrics] above [context], if any.
  static AdaptiveMetrics? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AdaptiveScope>()?.metrics;

  @override
  bool updateShouldNotify(AdaptiveScope oldWidget) =>
      metrics != oldWidget.metrics;
}
