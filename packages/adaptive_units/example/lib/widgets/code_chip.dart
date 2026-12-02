import 'package:adaptive_units/adaptive_units.dart';
import 'package:material_ui/material_ui.dart';

/// Renders an inline code snippet in a monospace container styled with
/// [ColorScheme.surfaceContainerHighest] background and a thin
/// [ColorScheme.outlineVariant] border.
class CodeChip extends StatelessWidget {
  const CodeChip(this.code, {super.key});

  final String code;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.w(10),
        vertical: context.h(6),
      ),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        border: Border.all(color: colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(context.r(8)),
      ),
      child: Text(
        code,
        style: textTheme.bodySmall?.copyWith(fontFamily: 'monospace'),
      ),
    );
  }
}
