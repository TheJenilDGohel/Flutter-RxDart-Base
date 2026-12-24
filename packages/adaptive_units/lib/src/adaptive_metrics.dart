import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Material 3 / adaptive window size classes by logical width in dp.
enum AdaptiveBreakpoint {
  /// Phones in portrait (< 600dp).
  compact,

  /// Small tablets, foldables unfolded, phones in landscape (600-839dp).
  medium,

  /// Tablets in landscape, desktop windows (840-1199dp).
  expanded,

  /// Large tablets and desktop (1200-1599dp).
  large,

  /// Ultra-wide desktop (>= 1600dp).
  extraLarge;

  /// Resolves the breakpoint for [width] in logical pixels (dp).
  static AdaptiveBreakpoint fromWidth(double width) {
    return const AdaptiveBreakpoints().resolve(width);
  }
}

/// Width thresholds in logical pixels. Defaults follow Material 3.
@immutable
final class AdaptiveBreakpoints {
  /// Creates a strictly increasing set of width thresholds.
  const AdaptiveBreakpoints({
    this.medium = 600,
    this.expanded = 840,
    this.large = 1200,
    this.extraLarge = 1600,
  })  : assert(medium > 0),
        assert(expanded > medium),
        assert(large > expanded),
        assert(extraLarge > large),
        assert(extraLarge < double.infinity);

  /// Start of the medium band.
  final double medium;

  /// Start of the expanded band.
  final double expanded;

  /// Start of the large band.
  final double large;

  /// Start of the extra-large band.
  final double extraLarge;

  /// Resolves the band at [width].
  AdaptiveBreakpoint resolve(double width) {
    if (width < medium) return AdaptiveBreakpoint.compact;
    if (width < expanded) return AdaptiveBreakpoint.medium;
    if (width < large) return AdaptiveBreakpoint.expanded;
    if (width < extraLarge) return AdaptiveBreakpoint.large;
    return AdaptiveBreakpoint.extraLarge;
  }

  @override
  bool operator ==(Object other) =>
      other is AdaptiveBreakpoints &&
      medium == other.medium &&
      expanded == other.expanded &&
      large == other.large &&
      extraLarge == other.extraLarge;

  @override
  int get hashCode => Object.hash(medium, expanded, large, extraLarge);
}

/// Reusable breakpoint values, cascading to the nearest smaller band.
@immutable
final class AdaptiveValues<T> {
  /// Creates values for the five width bands.
  const AdaptiveValues({
    required this.compact,
    this.medium,
    this.expanded,
    this.large,
    this.extraLarge,
  });

  /// Required fallback for the compact band.
  final T compact;

  /// Value for the medium band, if specified.
  final T? medium;

  /// Value for the expanded band, if specified.
  final T? expanded;

  /// Value for the large band, if specified.
  final T? large;

  /// Value for the extra-large band, if specified.
  final T? extraLarge;

  /// Resolves the nearest available value for [breakpoint].
  T resolve(AdaptiveBreakpoint breakpoint) => switch (breakpoint) {
        AdaptiveBreakpoint.compact => compact,
        AdaptiveBreakpoint.medium => medium ?? compact,
        AdaptiveBreakpoint.expanded => expanded ?? medium ?? compact,
        AdaptiveBreakpoint.large => large ?? expanded ?? medium ?? compact,
        AdaptiveBreakpoint.extraLarge =>
          extraLarge ?? large ?? expanded ?? medium ?? compact,
      };
}

/// Material window height classes (independent of the width band).
enum AdaptiveHeightClass {
  /// Limited vertical space, under 480 logical pixels.
  compact,

  /// Between 480 and 899 logical pixels.
  medium,

  /// At least 900 logical pixels.
  expanded;

  /// Resolves the height class for [height].
  static AdaptiveHeightClass fromHeight(double height) {
    if (height < 480) return compact;
    if (height < 900) return medium;
    return expanded;
  }
}

/// Immutable scaling & breakpoint metrics for the current window or
/// [AdaptivePane].
@immutable
final class AdaptiveMetrics {
  /// Creates resolved scaling metrics for [screenSize].
  const AdaptiveMetrics({
    required this.screenSize,
    required this.scaleWidth,
    required this.scaleHeight,
    required this.scaleText,
    required this.scales,
    this.breakpoints = const AdaptiveBreakpoints(),
  });

  /// Unscaled 1:1 fallback metrics.
  static const AdaptiveMetrics identity = AdaptiveMetrics(
    screenSize: Size(360, 690),
    scaleWidth: 1,
    scaleHeight: 1,
    scaleText: 1,
    scales: false,
  );

  /// Width and height of the active window or container in logical pixels.
  final Size screenSize;

  /// Horizontal scale factor.
  final double scaleWidth;

  /// Vertical scale factor.
  final double scaleHeight;

  /// Font scale factor.
  final double scaleText;

  /// Whether scaling is active in this scope.
  final bool scales;

  /// Width bands used by this scope.
  final AdaptiveBreakpoints breakpoints;

  /// Active width in logical pixels.
  double get screenWidth => screenSize.width;

  /// Active height in logical pixels.
  double get screenHeight => screenSize.height;

  /// Shortest side of the active window or container.
  double get shortestSide => math.min(screenSize.width, screenSize.height);

  /// Longest side of the active window or container.
  double get longestSide => math.max(screenSize.width, screenSize.height);

  /// Orientation derived from [screenSize].
  Orientation get orientation =>
      screenWidth > screenHeight ? Orientation.landscape : Orientation.portrait;

  /// True when [orientation] is [Orientation.landscape].
  bool get isLandscape => orientation == Orientation.landscape;

  /// True when [orientation] is [Orientation.portrait].
  bool get isPortrait => orientation == Orientation.portrait;

  /// Height class for this window or container.
  AdaptiveHeightClass get heightClass =>
      AdaptiveHeightClass.fromHeight(screenHeight);

  /// Width breakpoint for [screenWidth].
  AdaptiveBreakpoint get breakpoint => breakpoints.resolve(screenWidth);

  /// True when the active width band is compact.
  bool get isCompact => breakpoint == AdaptiveBreakpoint.compact;

  /// True when the active width band is medium.
  bool get isMedium => breakpoint == AdaptiveBreakpoint.medium;

  /// True for the expanded, large, and extra-large width bands.
  bool get isExpanded => breakpoint.index >= AdaptiveBreakpoint.expanded.index;

  /// [width] scaled by [scaleWidth].
  double setWidth(num width) => width * scaleWidth;

  /// [height] scaled by [scaleHeight].
  double setHeight(num height) => height * scaleHeight;

  /// [r] scaled by the smaller factor (radii, square sizes, icons).
  double radius(num r) => r * math.min(scaleWidth, scaleHeight);

  /// [d] scaled by the larger factor.
  double diameter(num d) => d * math.max(scaleWidth, scaleHeight);

  /// [d] scaled by both factors.
  double diagonal(num d) => d * scaleHeight * scaleWidth;

  /// [fontSize] scaled by [scaleText].
  double setSp(num fontSize) => fontSize * scaleText;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AdaptiveMetrics &&
          screenSize == other.screenSize &&
          scaleWidth == other.scaleWidth &&
          scaleHeight == other.scaleHeight &&
          scaleText == other.scaleText &&
          scales == other.scales &&
          breakpoints == other.breakpoints;

  @override
  int get hashCode => Object.hash(
      screenSize, scaleWidth, scaleHeight, scaleText, scales, breakpoints);
}
