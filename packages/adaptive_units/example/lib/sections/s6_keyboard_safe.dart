import 'package:adaptive_units/adaptive_units.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/section_shell.dart';

// ---------------------------------------------------------------------------
// S6KeyboardSafe
// ---------------------------------------------------------------------------

/// Section 6 — Keyboard-Safe Rebuilds.
///
/// Demonstrates that opening the soft keyboard does **not** trigger a rebuild
/// of this widget. [AdaptiveUnitsApp] subscribes only to
/// [MediaQuery.sizeOf], so changes to `viewInsets` (caused by the keyboard)
/// never reach the [AdaptiveScope] and therefore never reach this section.
///
/// [_buildCount] is incremented unconditionally at the top of [build], so it
/// is a reliable proxy for "how many times did Flutter call build on this
/// widget?". On keyboard open/close the count stays frozen; on window resize
/// it increments by exactly 1.
class S6KeyboardSafe extends StatefulWidget {
  const S6KeyboardSafe({super.key});

  @override
  State<S6KeyboardSafe> createState() => _S6KeyboardSafeState();
}

class _S6KeyboardSafeState extends State<S6KeyboardSafe> {
  int _buildCount = 0;

  @override
  Widget build(BuildContext context) {
    // Unconditional increment — proves the build method itself ran.
    // Not wrapped in setState intentionally: if build is never called, this
    // number never changes.
    _buildCount++;

    // Subscribe only to size changes — matching what AdaptiveUnitsApp does
    // internally. Keyboard open/close mutates viewInsets, not size.
    MediaQuery.sizeOf(context);

    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SectionShell(
      title: 'Keyboard-Safe Rebuilds',
      subtitle:
          'Open the keyboard below. The build counter will NOT increment — '
          'proving AdaptiveUnitsApp ignores viewInsetsOf.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── Build counter display ─────────────────────────────────────
          _CounterDisplay(count: _buildCount),
          SizedBox(height: context.h(16)),

          // ── Text field that opens the keyboard ────────────────────────
          TextField(
            decoration: InputDecoration(
              hintText: 'Tap to open keyboard',
              labelText: 'Text Field',
              border: const OutlineInputBorder(),
            ),
          ),
          SizedBox(height: context.h(12)),

          // ── Explanation card ──────────────────────────────────────────
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: context.w(14),
              vertical: context.h(12),
            ),
            decoration: BoxDecoration(
              color: colorScheme.tertiaryContainer,
              borderRadius: BorderRadius.circular(context.r(12)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '✓ 0 rebuilds triggered by keyboard',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onTertiaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: context.h(6)),
                Text(
                  'Opening the soft keyboard changes viewInsets, not size. '
                  'AdaptiveUnitsApp subscribes only to MediaQuery.sizeOf, so '
                  'the build counter stays frozen until you resize the window.',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.onTertiaryContainer,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// _CounterDisplay
// ---------------------------------------------------------------------------

/// Displays a large build-count number inside a [Card] styled with
/// [ColorScheme.primaryContainer].
class _CounterDisplay extends StatelessWidget {
  const _CounterDisplay({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      color: colorScheme.primaryContainer,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(context.r(16)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          vertical: context.h(24),
          horizontal: context.w(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$count',
              style: TextStyle(
                fontSize: context.sp(48),
                fontWeight: FontWeight.w900,
                color: colorScheme.onPrimaryContainer,
                height: 1.0,
              ),
            ),
            SizedBox(height: context.h(4)),
            Text(
              'widget builds',
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
