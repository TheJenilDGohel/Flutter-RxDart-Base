import 'package:adaptive_units/adaptive_units.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/section_shell.dart';

// ---------------------------------------------------------------------------
// Feature data
// ---------------------------------------------------------------------------

typedef _Feature = ({IconData icon, String title, String subtitle});

const List<_Feature> _features = [
  (
    icon: Icons.phone_android_rounded,
    title: '.w / .h / .r / .sp',
    subtitle: 'Artboard pixel scaling extensions',
  ),
  (
    icon: Icons.devices_rounded,
    title: 'anyScreen mode',
    subtitle: 'Clamps scale 0.85–1.25 on all screens',
  ),
  (
    icon: Icons.vertical_split_rounded,
    title: 'AdaptivePane',
    subtitle: 'Container-aware LayoutBuilder scope',
  ),
  (
    icon: Icons.bar_chart_rounded,
    title: 'AdaptiveBreakpoint',
    subtitle: 'Material 3 five-band system',
  ),
  (
    icon: Icons.grid_view_rounded,
    title: 'context.responsive()',
    subtitle: 'Cascading breakpoint value selector',
  ),
  (
    icon: Icons.keyboard_rounded,
    title: 'Keyboard-safe',
    subtitle: 'viewInsets ignored, zero rebuilds',
  ),
  (
    icon: Icons.swap_horiz_rounded,
    title: 'Zero deps',
    subtitle: 'package:flutter/widgets.dart only',
  ),
  (
    icon: Icons.auto_awesome_rounded,
    title: 'AI Skills',
    subtitle: 'dart run skills@ get --all',
  ),
];

// ---------------------------------------------------------------------------
// S5ResponsiveGrid
// ---------------------------------------------------------------------------

/// Section 5 — Responsive Grid.
///
/// Demonstrates [BuildContext.responsive] by rendering a grid of feature cards
/// whose column count changes automatically at each breakpoint.
class S5ResponsiveGrid extends StatelessWidget {
  const S5ResponsiveGrid({super.key});

  @override
  Widget build(BuildContext context) {
    final cols =
        context.responsive(compact: 1, medium: 2, expanded: 3, large: 4);
    final bpName = context.adaptive.breakpoint.name.toUpperCase();
    final theme = Theme.of(context);

    return SectionShell(
      title: 'Responsive Grid',
      subtitle: 'Column count adapts automatically at each breakpoint.',
      codeSnippet:
          'context.responsive(compact: 1, medium: 2, expanded: 3, large: 4)',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Currently: $cols ${cols == 1 ? "column" : "columns"} · $bpName',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: context.h(16)),
          LayoutBuilder(
            builder: (ctx, constraints) {
              final spacing = ctx.w(12);
              final itemWidth =
                  (constraints.maxWidth - spacing * (cols - 1)) / cols;
              return Wrap(
                spacing: spacing,
                runSpacing: ctx.h(12),
                children: List.generate(
                  _features.length,
                  (i) => _GridFeatureCard(
                    width: itemWidth,
                    feature: _features[i],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _GridFeatureCard
// ---------------------------------------------------------------------------

class _GridFeatureCard extends StatelessWidget {
  const _GridFeatureCard({
    required this.width,
    required this.feature,
  });

  final double width;
  final _Feature feature;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SizedBox(
      width: width,
      child: Container(
        padding: EdgeInsets.all(context.w(12)),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          border: Border.all(color: colorScheme.outlineVariant),
          borderRadius: BorderRadius.circular(context.r(12)),
        ),
        child: Row(
          children: [
            // Icon badge
            Container(
              width: context.r(32),
              height: context.r(32),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(context.r(10)),
              ),
              child: Icon(
                feature.icon,
                size: context.r(18),
                color: colorScheme.onPrimaryContainer,
              ),
            ),
            SizedBox(width: context.w(10)),
            // Text
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    feature.title,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: context.sp(13),
                      fontWeight: FontWeight.w700,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    feature.subtitle,
                    style: textTheme.bodySmall?.copyWith(
                      fontSize: context.sp(11),
                      color: colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
