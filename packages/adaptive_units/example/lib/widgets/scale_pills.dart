import 'package:adaptive_units/adaptive_units.dart';
import 'package:material_ui/material_ui.dart';

/// A row of three scale-factor badges: W (width), H (height), and Text.
///
/// Each badge shows its factor to two decimal places and uses
/// [ColorScheme.primaryContainer] when the value is above 1.0, or
/// [ColorScheme.surfaceContainerHighest] when at or below 1.0.
class ScalePills extends StatelessWidget {
  const ScalePills({super.key, required this.metrics});

  final AdaptiveMetrics metrics;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        _ScalePill(label: 'W', value: metrics.scaleWidth),
        _ScalePill(label: 'H', value: metrics.scaleHeight),
        _ScalePill(label: 'Text', value: metrics.scaleText),
      ],
    );
  }
}

class _ScalePill extends StatelessWidget {
  const _ScalePill({required this.label, required this.value});

  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final backgroundColor = value > 1.0
        ? colorScheme.primaryContainer
        : colorScheme.surfaceContainerHighest;
    final foregroundColor = value > 1.0
        ? colorScheme.onPrimaryContainer
        : colorScheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$label ×${value.toStringAsFixed(2)}',
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: foregroundColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
      ),
    );
  }
}
