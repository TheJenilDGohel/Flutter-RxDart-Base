import 'package:adaptive_units/adaptive_units.dart';
import 'package:material_ui/material_ui.dart';

import 'code_chip.dart';

/// A consistent section wrapper providing a title, subtitle, optional inline
/// code snippet, and the section's main content.
class SectionShell extends StatelessWidget {
  const SectionShell({
    super.key,
    required this.title,
    required this.subtitle,
    this.codeSnippet,
    required this.child,
  });

  final String title;
  final String subtitle;
  final String? codeSnippet;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.all(context.w(20)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: context.h(4)),
          Text(
            subtitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          if (codeSnippet != null) ...[
            const SizedBox(height: 8),
            CodeChip(codeSnippet!),
          ],
          SizedBox(height: context.h(16)),
          child,
        ],
      ),
    );
  }
}
