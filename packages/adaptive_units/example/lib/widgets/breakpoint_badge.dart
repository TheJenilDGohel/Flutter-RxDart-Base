import 'package:adaptive_units/adaptive_units.dart';
import 'package:material_ui/material_ui.dart';

/// A small pill displayed in the [AppBar] that shows the current
/// [AdaptiveBreakpoint] name in uppercase.
///
/// Rebuilds whenever [AdaptiveScope] changes (via [context.adaptive]).
class BreakpointBadge extends StatelessWidget {
  const BreakpointBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final breakpoint = context.adaptive.breakpoint;
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      margin: EdgeInsets.only(right: context.w(8)),
      padding: EdgeInsets.symmetric(
        horizontal: context.w(10),
        vertical: context.h(4),
      ),
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(context.r(20)),
      ),
      child: Text(
        breakpoint.name.toUpperCase(),
        style: TextStyle(
          color: colorScheme.onPrimaryContainer,
          fontSize: context.sp(11),
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
