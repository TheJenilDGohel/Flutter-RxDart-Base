import 'package:adaptive_units/adaptive_units.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/scale_pills.dart';
import '../widgets/section_shell.dart';

/// Section 1 — Artboard Scaling.
///
/// Renders two sliders that drive [AdaptiveUnits.computeMetrics] with
/// simulated screen dimensions. The [ScalePills] and [_SampleCard] update
/// live as the sliders move, demonstrating `.w`, `.h`, `.r`, and `.sp`.
class S1ArtboardScaling extends StatefulWidget {
  const S1ArtboardScaling({super.key});

  @override
  State<S1ArtboardScaling> createState() => _S1ArtboardScalingState();
}

class _S1ArtboardScalingState extends State<S1ArtboardScaling> {
  double _simWidth = 375.0;
  double _simHeight = 812.0;

  @override
  Widget build(BuildContext context) {
    final metrics =
        AdaptiveUnits().computeMetrics(Size(_simWidth, _simHeight));

    return SectionShell(
      title: 'Artboard Scaling',
      subtitle:
          'Simulate any screen size with the sliders below. The sample card '
          'and scale factors update in real time.',
      codeSnippet: 'EdgeInsets.all(context.w(16))',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ScalePills(metrics: metrics),
          const SizedBox(height: 16),
          _SliderRow(
            label: 'Width',
            value: _simWidth,
            min: 240,
            max: 600,
            onChanged: (v) => setState(() => _simWidth = v),
          ),
          _SliderRow(
            label: 'Height',
            value: _simHeight,
            min: 400,
            max: 900,
            onChanged: (v) => setState(() => _simHeight = v),
          ),
          const SizedBox(height: 24),
          Center(child: _SampleCard(metrics: metrics)),
        ],
      ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 110,
          child: Text(
            '$label: ${value.toStringAsFixed(0)}dp',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        Expanded(
          child: Slider(
            value: value,
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

class _SampleCard extends StatelessWidget {
  const _SampleCard({required this.metrics});

  final AdaptiveMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: metrics.setWidth(200),
      height: metrics.setHeight(80),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(metrics.radius(12)),
      ),
      child: Center(
        child: Text(
          'Sample Card',
          style: TextStyle(
            fontSize: metrics.setSp(14),
            fontWeight: FontWeight.w600,
            color: colorScheme.onPrimaryContainer,
          ),
        ),
      ),
    );
  }
}
