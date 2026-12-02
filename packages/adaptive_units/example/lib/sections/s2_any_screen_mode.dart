import 'package:adaptive_units/adaptive_units.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/scale_pills.dart';
import '../widgets/section_shell.dart';

/// Section 2 — Any-Screen vs Compact-Only Mode.
///
/// Lets the user toggle between [AdaptiveUnitsApp.anyScreen] and
/// [AdaptiveUnitsApp] at the root and observes the resulting scale factors
/// via [ScalePills].
class S2AnyScreenMode extends StatelessWidget {
  const S2AnyScreenMode({
    super.key,
    required this.anyScreenMode,
    required this.onToggleMode,
  });

  final bool anyScreenMode;
  final ValueChanged<bool> onToggleMode;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SectionShell(
      title: 'Any-Screen vs Compact-Only',
      subtitle:
          'Toggle between the two root scope variants and watch the scale factors update live.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ScalePills(metrics: context.adaptive),
          const SizedBox(height: 16),
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'anyScreen mode',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(width: 12),
                Switch.adaptive(
                  value: anyScreenMode,
                  onChanged: onToggleMode,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AdaptiveRowColumn(
            spacing: context.w(12),
            children: [
              Expanded(
                flex: context.adaptive.isCompact ? 0 : 1,
                child: _ModeCard(
                  title: 'anyScreen',
                  description:
                      'Scales on all device classes (phone, tablet, desktop). '
                      'Clamps scale factors to 0.85–1.25 and swaps designSize in landscape.',
                  isActive: anyScreenMode,
                  onTap: () => onToggleMode(true),
                ),
              ),
              Expanded(
                flex: context.adaptive.isCompact ? 0 : 1,
                child: _ModeCard(
                  title: 'Compact-Only',
                  description:
                      'Scales only on the design artboard size (phone portrait). '
                      'On larger screens the layout expands naturally without clamping.',
                  isActive: !anyScreenMode,
                  onTap: () => onToggleMode(false),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Use anyScreen when you want consistent density across all screen sizes. '
            'Use Compact-Only when your UI is designed for a single phone artboard and '
            'you want it to expand freely on larger screens.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
          ),
        ],
      ),
    );
  }
}

/// A tappable card that highlights when [isActive] is true.
class _ModeCard extends StatelessWidget {
  const _ModeCard({
    required this.title,
    required this.description,
    required this.isActive,
    required this.onTap,
  });

  final String title;
  final String description;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final backgroundColor =
        isActive ? colorScheme.primaryContainer : colorScheme.surface;
    final borderColor =
        isActive ? colorScheme.primary : colorScheme.outlineVariant;
    final titleWeight = isActive ? FontWeight.w700 : FontWeight.w500;
    final titleColor =
        isActive ? colorScheme.onPrimaryContainer : colorScheme.onSurface;
    final descriptionColor = isActive
        ? colorScheme.onPrimaryContainer.withValues(alpha: 0.8)
        : colorScheme.onSurfaceVariant;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(context.r(12)),
      child: Container(
        padding: EdgeInsets.all(context.w(16)),
        decoration: BoxDecoration(
          color: backgroundColor,
          border: Border.all(color: borderColor, width: isActive ? 2 : 1),
          borderRadius: BorderRadius.circular(context.r(12)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: titleWeight,
                      color: titleColor,
                    ),
                  ),
                ),
                if (isActive)
                  Icon(
                    Icons.check_circle_rounded,
                    color: colorScheme.primary,
                    size: context.r(20),
                  ),
              ],
            ),
            SizedBox(height: context.h(8)),
            Text(
              description,
              style: textTheme.bodySmall?.copyWith(color: descriptionColor),
            ),
          ],
        ),
      ),
    );
  }
}
