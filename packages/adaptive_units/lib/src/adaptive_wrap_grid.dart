import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import 'adaptive_metrics.dart';
import 'adaptive_units_core.dart';

/// A non-scrolling responsive grid for a short collection of heterogeneous
/// tiles. It resolves columns from the actual parent width (not the screen),
/// allows children to keep their natural height, and avoids negative widths
/// even in extremely narrow panes. Use a sliver grid for long collections.
class AdaptiveWrapGrid extends StatelessWidget {
  /// Creates a locally sized grid of [children].
  const AdaptiveWrapGrid({
    super.key,
    required this.children,
    this.columns = const AdaptiveValues<int>(
      compact: 1,
      medium: 2,
      expanded: 3,
      large: 4,
    ),
    this.spacing = 12,
    this.runSpacing = 12,
    this.minItemWidth = 0,
  });

  /// Tiles in reading order.
  final List<Widget> children;

  /// Maximum columns for each width band; values must be positive.
  final AdaptiveValues<int> columns;

  /// Horizontal gap in logical pixels.
  final double spacing;

  /// Vertical gap in logical pixels.
  final double runSpacing;

  /// Reduce the column count as necessary to keep tiles at least this wide.
  /// A single tile may be narrower when its container is narrower.
  final double minItemWidth;

  @override
  Widget build(BuildContext context) {
    final metrics = AdaptiveUnits.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        if (!spacing.isFinite ||
            spacing < 0 ||
            !runSpacing.isFinite ||
            runSpacing < 0 ||
            !minItemWidth.isFinite ||
            minItemWidth < 0) {
          throw ArgumentError(
              'Grid spacing and minimum width must be finite and nonnegative.');
        }
        if (children.isEmpty) return const SizedBox.shrink();
        final width = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : math.max(metrics.screenWidth, constraints.minWidth);
        final requested = columns.resolve(metrics.breakpoints.resolve(width));
        if (requested <= 0) {
          throw ArgumentError('Grid columns must be positive.');
        }
        var count = requested;
        // Do not create zero-width columns separated by overflowing gaps.
        final denominator = minItemWidth + spacing;
        if (denominator > 0) {
          final affordable = (width + spacing) / denominator;
          if (affordable.isFinite) {
            count = math.min(count, math.max(1, affordable.floor()));
          }
        }
        final itemWidth =
            math.max(0.0, (width - spacing * (count - 1)) / count);
        return SizedBox(
          width: width,
          child: Wrap(
            spacing: spacing,
            runSpacing: runSpacing,
            children: [
              for (final child in children)
                SizedBox(width: itemWidth, child: child),
            ],
          ),
        );
      },
    );
  }
}
