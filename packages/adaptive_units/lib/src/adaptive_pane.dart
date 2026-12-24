import 'package:flutter/widgets.dart';

import 'adaptive_metrics.dart';
import 'adaptive_units_core.dart';

/// Container-aware adaptive scope for split-panes, foldables, dual-screen
/// layouts, and sidebars.
///
/// Inside [AdaptivePane], `context.w(...)`, `context.h(...)`, `context.r(...)`,
/// `context.sp(...)`, and `AdaptiveUnits.of(context)` scale against the local
/// [BoxConstraints] rather than the full app window.
class AdaptivePane extends StatelessWidget {
  /// Creates a container-aware [AdaptivePane]. Give [builder], [child], or both.
  const AdaptivePane({
    super.key,
    this.builder,
    this.child,
    this.designSize,
    this.splitScreenMode,
    this.minTextAdapt,
    this.compactWidth,
    this.adaptOrientation,
    this.minScale,
    this.maxScale,
    this.clearMinScale = false,
    this.clearMaxScale = false,
    this.breakpoints,
  }) : assert(builder != null || child != null, 'Give builder or child.');

  /// Builds the subtree with a [BuildContext] scoped to this container's size.
  final Widget Function(BuildContext context, Widget? child)? builder;

  /// Child widget rendered inside the local [AdaptiveScope].
  final Widget? child;

  /// Optional override for the design size used in this container.
  final Size? designSize;

  /// Optional override for `splitScreenMode`.
  final bool? splitScreenMode;

  /// Optional override for `minTextAdapt`.
  final bool? minTextAdapt;

  /// Optional override for `compactWidth`.
  final double? compactWidth;

  /// Optional override for `adaptOrientation`.
  final bool? adaptOrientation;

  /// Optional override for `minScale`.
  final double? minScale;

  /// Optional override for `maxScale`.
  final double? maxScale;

  /// Clear the inherited lower clamp when no [minScale] is specified.
  final bool clearMinScale;

  /// Clear the inherited upper clamp when no [maxScale] is specified.
  final bool clearMaxScale;

  /// Optional replacement width bands for this pane and its descendants.
  final AdaptiveBreakpoints? breakpoints;

  @override
  Widget build(BuildContext context) {
    final inherited = AdaptiveScope.policyOf(context);
    final parentMetrics = AdaptiveScope.maybeOf(context);
    final policy = inherited.derive(
      designSize: designSize,
      splitScreenMode: splitScreenMode,
      minTextAdapt: minTextAdapt,
      compactWidth: compactWidth,
      adaptOrientation: adaptOrientation,
      minScale: minScale,
      maxScale: maxScale,
      clearMinScale: clearMinScale,
      clearMaxScale: clearMaxScale,
      breakpoints: breakpoints,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final fallback =
            parentMetrics?.screenSize ??
                MediaQuery.maybeSizeOf(context) ??
                AdaptiveUnits.defaultSize;
        final width =
            constraints.hasBoundedWidth ? constraints.maxWidth : fallback.width;
        final height = constraints.hasBoundedHeight
            ? constraints.maxHeight
            : fallback.height;

        final metrics = policy.metrics(Size(width, height));

        return AdaptiveScope(
          metrics: metrics,
          policy: policy,
          child: builder == null
              ? child!
              : Builder(builder: (inner) => builder!(inner, child)),
        );
      },
    );
  }
}

/// Convenience widget that provides the active [AdaptiveMetrics] (including
/// breakpoints and orientation) directly to a [builder].
class AdaptiveBuilder extends StatelessWidget {
  /// Creates an [AdaptiveBuilder].
  const AdaptiveBuilder({
    super.key,
    required this.builder,
  });

  /// Called with the active [BuildContext] and [AdaptiveMetrics].
  final Widget Function(BuildContext context, AdaptiveMetrics metrics) builder;

  @override
  Widget build(BuildContext context) =>
      builder(context, AdaptiveUnits.of(context));
}

/// Lays out [children] in a [Column] below [rowFrom] (default
/// [AdaptiveBreakpoint.medium], 600dp) and a [Row] from [rowFrom] up.
class AdaptiveRowColumn extends StatelessWidget {
  /// Creates an [AdaptiveRowColumn].
  const AdaptiveRowColumn({
    super.key,
    required this.children,
    this.rowFrom = AdaptiveBreakpoint.medium,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.crossAxisAlignment = CrossAxisAlignment.start,
    this.mainAxisSize = MainAxisSize.max,
    this.spacing = 0,
  });

  /// Child widgets rendered in the [Row] or [Column].
  final List<Widget> children;

  /// Breakpoint at which layout switches from [Column] to [Row].
  final AdaptiveBreakpoint rowFrom;

  /// Main-axis alignment passed to [Row] / [Column].
  final MainAxisAlignment mainAxisAlignment;

  /// Cross-axis alignment passed to [Row] / [Column].
  final CrossAxisAlignment crossAxisAlignment;

  /// Main-axis size passed to [Row] / [Column].
  final MainAxisSize mainAxisSize;

  /// Optional gap between [children] in logical pixels.
  final double spacing;

  @override
  Widget build(BuildContext context) {
    final metrics = AdaptiveUnits.of(context);
    final isRow = metrics.breakpoint.index >= rowFrom.index;
    final spaced = spacing <= 0 || children.length <= 1
        ? children
        : [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0)
                SizedBox(
                  width: isRow ? spacing : 0,
                  height: isRow ? 0 : spacing,
                ),
              children[i],
            ],
          ];

    return isRow
        ? Row(
            mainAxisAlignment: mainAxisAlignment,
            crossAxisAlignment: crossAxisAlignment,
            mainAxisSize: mainAxisSize,
            children: spaced,
          )
        : Column(
            mainAxisAlignment: mainAxisAlignment,
            crossAxisAlignment: crossAxisAlignment,
            mainAxisSize: mainAxisSize,
            children: spaced,
          );
  }
}

/// Centers [child] and constrains its maximum width to [maxWidth] on wide
/// screens (tablets, foldables, desktop).
class AdaptiveMaxWidth extends StatelessWidget {
  /// Creates an [AdaptiveMaxWidth] wrapper.
  const AdaptiveMaxWidth({
    super.key,
    this.maxWidth = 840,
    this.alignment = Alignment.topCenter,
    required this.child,
  });

  /// Maximum content width in logical pixels (defaults to 840dp).
  final double maxWidth;

  /// Alignment of the constrained box inside its parent.
  final AlignmentGeometry alignment;

  /// Content widget.
  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
        alignment: alignment,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      );
}
