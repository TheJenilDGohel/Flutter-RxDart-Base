import 'package:adaptive_units/adaptive_units.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/scale_pills.dart';
import '../widgets/section_shell.dart';

/// Section 3 — AdaptivePane Split View.
///
/// Demonstrates that each [AdaptivePane] measures its own [BoxConstraints]
/// independently. The Master and Detail panes carry different flex weights
/// (5 and 7), so their scale factors diverge even though they share the same
/// window. [ScalePills] and the [_SampleBar] inside each [_PaneCard] make the
/// difference visible at a glance.
class S3AdaptivePane extends StatelessWidget {
  const S3AdaptivePane({super.key});

  @override
  Widget build(BuildContext context) {
    return SectionShell(
      title: 'AdaptivePane Split View',
      subtitle:
          'Each pane measures its own BoxConstraints — scale factors are '
          'independent of the full window.',
      child: AdaptiveRowColumn(
        rowFrom: AdaptiveBreakpoint.medium,
        spacing: context.w(12),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: context.adaptive.isCompact ? 0 : 5,
            child: AdaptivePane(
              builder: (paneCtx, _) => _PaneCard(
                label: 'Master',
                accentColor: const Color(0xFF2962FF),
                paneMetrics: paneCtx.adaptive,
              ),
            ),
          ),
          Expanded(
            flex: context.adaptive.isCompact ? 0 : 7,
            child: AdaptivePane(
              builder: (paneCtx, _) => _PaneCard(
                label: 'Detail',
                accentColor: const Color(0xFF7C4DFF),
                paneMetrics: paneCtx.adaptive,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _PaneCard
// ---------------------------------------------------------------------------

class _PaneCard extends StatelessWidget {
  const _PaneCard({
    required this.label,
    required this.accentColor,
    required this.paneMetrics,
  });

  final String label;
  final Color accentColor;
  final AdaptiveMetrics paneMetrics;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(paneMetrics.setWidth(14)),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border.all(color: colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(paneMetrics.radius(14)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Label + dimension / scale badge
          Row(
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: accentColor,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${paneMetrics.screenWidth.toStringAsFixed(0)}dp'
                    ' • ×${paneMetrics.scaleWidth.toStringAsFixed(2)}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Scale pills — visual proof of container-aware scaling
          ScalePills(metrics: paneMetrics),
          const SizedBox(height: 12),
          // Sample bar — width driven by pane scale, not window scale
          _SampleBar(paneMetrics: paneMetrics, accentColor: accentColor),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _SampleBar
// ---------------------------------------------------------------------------

class _SampleBar extends StatelessWidget {
  const _SampleBar({
    required this.paneMetrics,
    required this.accentColor,
  });

  final AdaptiveMetrics paneMetrics;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final barWidth = paneMetrics.setWidth(100);
    final label = '${barWidth.toStringAsFixed(1)}dp';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'setWidth(100) → $label',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
        const SizedBox(height: 4),
        Container(
          width: barWidth,
          height: 10,
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.75),
            borderRadius: BorderRadius.circular(5),
          ),
        ),
      ],
    );
  }
}
