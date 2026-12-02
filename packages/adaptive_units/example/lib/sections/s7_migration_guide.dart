import 'package:adaptive_units/adaptive_units.dart';
import 'package:material_ui/material_ui.dart';

import '../widgets/section_shell.dart';

// ---------------------------------------------------------------------------
// Migration row data
// ---------------------------------------------------------------------------

typedef _MigrationRow = ({String before, String after});

const List<_MigrationRow> _rows = [
  (
    before: 'ScreenUtilInit(...)',
    after: 'AdaptiveUnitsApp(...) / .anyScreen(...)',
  ),
  (before: 'ScreenUtil()', after: 'AdaptiveUnits()'),
  (before: 'LayoutScope(...)', after: 'AdaptivePane(...)'),
  (before: 'ScreenUtil().setWidth(n)', after: 'n.w  or  context.w(n)'),
  (before: 'ScreenUtil().setHeight(n)', after: 'n.h  or  context.h(n)'),
  (before: 'ScreenUtil().radius(n)', after: 'n.r  or  context.r(n)'),
  (before: 'ScreenUtil().setSp(n)', after: 'n.sp  or  context.sp(n)'),
];

// ---------------------------------------------------------------------------
// S7MigrationGuide
// ---------------------------------------------------------------------------

/// Section 7 — Migration Guide.
///
/// Shows a 1:1 API mapping table from `flutter_screenutil` to
/// `adaptive_units` so developers can migrate at a glance.
class S7MigrationGuide extends StatelessWidget {
  const S7MigrationGuide({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SectionShell(
      title: 'Migration Guide',
      subtitle:
          'Switching from flutter_screenutil? Every symbol maps 1:1.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ── API mapping table ─────────────────────────────────────────
          Table(
            border: TableBorder.symmetric(
              inside: BorderSide(color: colorScheme.outlineVariant),
            ),
            columnWidths: const {
              0: FlexColumnWidth(),
              1: FlexColumnWidth(),
            },
            children: [
              // Header row
              TableRow(
                children: [
                  _HeaderCell(
                    label: 'flutter_screenutil',
                    background: colorScheme.errorContainer,
                    foreground: colorScheme.onErrorContainer,
                    context: context,
                  ),
                  _HeaderCell(
                    label: 'adaptive_units (after)',
                    background: colorScheme.primaryContainer,
                    foreground: colorScheme.onPrimaryContainer,
                    context: context,
                  ),
                ],
              ),

              // Data rows
              for (final row in _rows)
                TableRow(
                  children: [
                    _DataCell(
                      text: row.before,
                      colorScheme: colorScheme,
                      context: context,
                    ),
                    _DataCell(
                      text: row.after,
                      colorScheme: colorScheme,
                      context: context,
                    ),
                  ],
                ),
            ],
          ),

          SizedBox(height: context.h(16)),

          // ── Legacy alias note ─────────────────────────────────────────
          Text(
            'The deprecated aliases (ScreenUtil, ScreenUtilInit, LayoutScope) '
            'are still included in adaptive_units for zero-breakage migration '
            'and will be removed in a future major version.',
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Private table cell helpers
// ---------------------------------------------------------------------------

class _HeaderCell extends StatelessWidget {
  const _HeaderCell({
    required this.label,
    required this.background,
    required this.foreground,
    required this.context,
  });

  final String label;
  final Color background;
  final Color foreground;
  // ignore: avoid_field_initializers_in_const_classes
  final BuildContext context;

  @override
  Widget build(BuildContext _) {
    return TableCell(
      child: Container(
        color: background,
        padding: EdgeInsets.symmetric(
          horizontal: context.w(12),
          vertical: context.h(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: context.sp(13),
            color: foreground,
          ),
        ),
      ),
    );
  }
}

class _DataCell extends StatelessWidget {
  const _DataCell({
    required this.text,
    required this.colorScheme,
    required this.context,
  });

  final String text;
  final ColorScheme colorScheme;
  // ignore: avoid_field_initializers_in_const_classes
  final BuildContext context;

  @override
  Widget build(BuildContext _) {
    return TableCell(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: context.w(12),
          vertical: context.h(8),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontFamily: 'monospace',
            fontSize: context.sp(12),
            color: colorScheme.onSurface,
          ),
        ),
      ),
    );
  }
}
