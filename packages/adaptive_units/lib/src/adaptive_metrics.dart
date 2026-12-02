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
    if (width < 600) return compact;
    if (width < 840) return medium;
    if (width < 1200) return expanded;
    if (width < 1600) return large;
    return extraLarge;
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

  /// Material 3 breakpoint for [screenWidth].
  AdaptiveBreakpoint get breakpoint =>
      AdaptiveBreakpoint.fromWidth(screenWidth);

  /// True when [screenWidth] < 600dp.
  bool get isCompact => breakpoint == AdaptiveBreakpoint.compact;

  /// True when [screenWidth] is 600–839dp.
  bool get isMedium => breakpoint == AdaptiveBreakpoint.medium;

  /// True when [screenWidth] >= 840dp (expanded, large, or extraLarge).
  bool get isExpanded => screenWidth >= 840;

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
          scales == other.scales;

  @override
  int get hashCode =>
      Object.hash(screenSize, scaleWidth, scaleHeight, scaleText, scales);
}
