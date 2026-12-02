import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'adaptive_metrics.dart';
import 'adaptive_units_core.dart';

/// Design-space sizes: `16.w`, `48.h`, `12.r`, `14.sp`.
extension AdaptiveNumExtension on num {
  /// Width, scaled by [AdaptiveUnits.scaleWidth].
  double get w => AdaptiveUnits().setWidth(this);

  /// Height, scaled by [AdaptiveUnits.scaleHeight].
  double get h => AdaptiveUnits().setHeight(this);

  /// Radius or square side, scaled by the smaller factor.
  double get r => AdaptiveUnits().radius(this);

  /// Scaled by the larger factor.
  double get dm => AdaptiveUnits().diameter(this);

  /// Scaled by both factors.
  double get dg => AdaptiveUnits().diagonal(this);

  /// Font size, scaled by [AdaptiveUnits.scaleText]. `Text` still applies the
  /// OS text-size setting on top.
  double get sp => AdaptiveUnits().setSp(this);

  /// The smaller of this and [sp].
  double get spMin => math.min(toDouble(), sp);

  /// The larger of this and [sp].
  double get spMax => math.max(toDouble(), sp);

  /// This fraction of the window width (`0.5.sw` is half).
  double get sw => AdaptiveUnits().screenWidth * this;

  /// This fraction of the window height.
  double get sh => AdaptiveUnits().screenHeight * this;

  /// A vertical gap of [h].
  SizedBox get verticalSpace => SizedBox(height: h);

  /// A horizontal gap of [w].
  SizedBox get horizontalSpace => SizedBox(width: w);
}

/// Context-scoped responsive sizes (`context.w(16)`, `context.sp(14)`) backed
/// by [AdaptiveScope] / [AdaptivePane] for targeted `InheritedWidget` rebuilds
/// and container-aware scaling.
extension AdaptiveContextExtension on BuildContext {
  /// The active [AdaptiveMetrics] for this [BuildContext].
  AdaptiveMetrics get adaptive => AdaptiveUnits.of(this);

  /// [width] scaled by the active scope's width factor.
  double w(num width) => adaptive.setWidth(width);

  /// [height] scaled by the active scope's height factor.
  double h(num height) => adaptive.setHeight(height);

  /// [radius] scaled by the smaller factor in the active scope.
  double r(num radius) => adaptive.radius(radius);

  /// [d] scaled by the larger factor in the active scope.
  double dm(num d) => adaptive.diameter(d);

  /// [d] scaled by both factors in the active scope.
  double dg(num d) => adaptive.diagonal(d);

  /// [fontSize] scaled by the active scope's text factor.
  double sp(num fontSize) => adaptive.setSp(fontSize);

  /// The smaller of [fontSize] and [sp].
  double spMin(num fontSize) => math.min(fontSize.toDouble(), sp(fontSize));

  /// The larger of [fontSize] and [sp].
  double spMax(num fontSize) => math.max(fontSize.toDouble(), sp(fontSize));

  /// [fraction] of the active scope's width (`context.sw(0.5)` is half).
  double sw(num fraction) => adaptive.screenWidth * fraction;

  /// [fraction] of the active scope's height.
  double sh(num fraction) => adaptive.screenHeight * fraction;

  /// Selects a value for the active [AdaptiveBreakpoint], cascading down to
  /// smaller breakpoints when a larger one is omitted.
  T responsive<T>({
    required T compact,
    T? medium,
    T? expanded,
    T? large,
    T? extraLarge,
  }) =>
      switch (adaptive.breakpoint) {
        AdaptiveBreakpoint.compact => compact,
        AdaptiveBreakpoint.medium => medium ?? compact,
        AdaptiveBreakpoint.expanded => expanded ?? medium ?? compact,
        AdaptiveBreakpoint.large => large ?? expanded ?? medium ?? compact,
        AdaptiveBreakpoint.extraLarge =>
          extraLarge ?? large ?? expanded ?? medium ?? compact,
      };
}
