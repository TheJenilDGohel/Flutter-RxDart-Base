import 'package:adaptive_units/adaptive_units.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/section_shell.dart';

// ---------------------------------------------------------------------------
// Band data
// ---------------------------------------------------------------------------

typedef _Band = ({
  String name,
  Color color,
  double start,
  double end,
});

const List<_Band> _bands = [
  (name: 'compact', color: Color(0xFF4CAF50), start: 0.0, end: 600.0),
  (name: 'medium', color: Color(0xFF2196F3), start: 600.0, end: 840.0),
  (name: 'expanded', color: Color(0xFF9C27B0), start: 840.0, end: 1200.0),
  (name: 'large', color: Color(0xFFFF9800), start: 1200.0, end: 1600.0),
  (name: 'extraLarge', color: Color(0xFFF44336), start: 1600.0, end: 2000.0),
];

// Total dp span represented by the ruler.
const double _rulerMax = 2000.0;

// ---------------------------------------------------------------------------
// S4BreakpointInspector
// ---------------------------------------------------------------------------

/// Section 4 — Breakpoint Inspector.
///
/// Shows all five Material 3 breakpoint bands on a colour-coded ruler and
/// tracks the current window width with an animated indicator arrow.
class S4BreakpointInspector extends StatelessWidget {
  const S4BreakpointInspector({super.key});

  @override
  Widget build(BuildContext context) {
    final bp = context.adaptive.breakpoint;
    final windowWidth = context.adaptive.screenWidth;
    final activeColor =
        _bands.firstWhere((b) => b.name == bp.name).color;

    return SectionShell(
      title: 'Breakpoint Inspector',
      subtitle:
          'The colored ruler shows all five Material 3 breakpoint bands. '
          'The arrow tracks the current window width.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Active breakpoint name ──────────────────────────────────────
          Text(
            bp.name.toUpperCase(),
            style: TextStyle(
              fontSize: context.sp(32),
              fontWeight: FontWeight.w900,
              color: activeColor,
              height: 1.1,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${windowWidth.toStringAsFixed(0)}dp',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          SizedBox(height: context.h(20)),

          // ── Ruler ───────────────────────────────────────────────────────
          LayoutBuilder(
            builder: (ctx, constraints) {
              final rulerWidth = constraints.maxWidth;
              final clampedWindow = windowWidth.clamp(0.0, _rulerMax);
              final indicatorLeft =
                  (clampedWindow / _rulerMax) * rulerWidth - 6;
              final barHeight = context.h(56);
              final totalHeight = barHeight + context.h(20);

              return SizedBox(
                width: rulerWidth,
                height: totalHeight,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    // Band row
                    SizedBox(
                      width: rulerWidth,
                      height: barHeight,
                      child: Row(
                        children: [
                          for (int i = 0; i < _bands.length; i++)
                            _BandTile(
                              band: _bands[i],
                              isFirst: i == 0,
                              isLast: i == _bands.length - 1,
                              rulerWidth: rulerWidth,
                            ),
                        ],
                      ),
                    ),

                    // Boundary labels (positioned below the bar)
                    for (final threshold in [0, 600, 840, 1200, 1600])
                      _ThresholdLabel(
                        threshold: threshold.toDouble(),
                        rulerWidth: rulerWidth,
                        barHeight: barHeight,
                      ),

                    // Animated indicator arrow
                    AnimatedPositioned(
                      duration: const Duration(milliseconds: 150),
                      curve: Curves.easeOut,
                      left: indicatorLeft.clamp(0.0, rulerWidth - 12),
                      top: barHeight - 14,
                      child: _IndicatorArrow(color: activeColor),
                    ),
                  ],
                ),
              );
            },
          ),

          SizedBox(height: context.h(24)),

          // ── Legend pills ────────────────────────────────────────────────
          Wrap(
            spacing: context.w(8),
            runSpacing: context.h(8),
            children: _bands
                .map((b) => _LegendPill(band: b, isActive: b.name == bp.name))
                .toList(),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _BandTile
// ---------------------------------------------------------------------------

class _BandTile extends StatelessWidget {
  const _BandTile({
    required this.band,
    required this.isFirst,
    required this.isLast,
    required this.rulerWidth,
  });

  final _Band band;
  final bool isFirst;
  final bool isLast;
  final double rulerWidth;

  @override
  Widget build(BuildContext context) {
    final bandSpan = band.end - band.start;
    final renderedWidth = (bandSpan / _rulerMax) * rulerWidth;
    final showLabel = renderedWidth >= 48;

    const radius = Radius.circular(6);
    final borderRadius = BorderRadius.only(
      topLeft: isFirst ? radius : Radius.zero,
      bottomLeft: isFirst ? radius : Radius.zero,
      topRight: isLast ? radius : Radius.zero,
      bottomRight: isLast ? radius : Radius.zero,
    );

    return Flexible(
      flex: bandSpan.round(),
      child: Container(
        decoration: BoxDecoration(
          color: band.color,
          borderRadius: borderRadius,
        ),
        alignment: Alignment.center,
        child: showLabel
            ? Text(
                band.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                  overflow: TextOverflow.ellipsis,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              )
            : null,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _ThresholdLabel
// ---------------------------------------------------------------------------

class _ThresholdLabel extends StatelessWidget {
  const _ThresholdLabel({
    required this.threshold,
    required this.rulerWidth,
    required this.barHeight,
  });

  final double threshold;
  final double rulerWidth;
  final double barHeight;

  @override
  Widget build(BuildContext context) {
    final left = (threshold / _rulerMax) * rulerWidth;

    return Positioned(
      left: left,
      top: barHeight + 2,
      child: Transform.translate(
        // Centre-align label over the boundary tick, except the leftmost.
        offset: threshold == 0 ? Offset.zero : const Offset(-16, 0),
        child: Text(
          threshold == 0 ? '0' : '${threshold.toInt()}',
          style: TextStyle(
            fontSize: 10,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _IndicatorArrow
// ---------------------------------------------------------------------------

class _IndicatorArrow extends StatelessWidget {
  const _IndicatorArrow({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    // A small downward-pointing triangle drawn as a rotated square.
    return Transform.rotate(
      angle: 0.785398, // 45 degrees in radians (π/4)
      child: Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _LegendPill
// ---------------------------------------------------------------------------

class _LegendPill extends StatelessWidget {
  const _LegendPill({required this.band, required this.isActive});

  final _Band band;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final start = band.start.toInt();
    final end = band.end.toInt();
    final rangeLabel = '$start–${end}dp';

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.w(10),
        vertical: context.h(5),
      ),
      decoration: BoxDecoration(
        color: isActive ? band.color : band.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(context.r(20)),
        border: isActive
            ? null
            : Border.all(color: band.color.withValues(alpha: 0.4)),
      ),
      child: Text(
        '${band.name}  $rangeLabel',
        style: TextStyle(
          fontSize: context.sp(11),
          fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
          color: isActive ? Colors.white : band.color,
        ),
      ),
    );
  }
}
