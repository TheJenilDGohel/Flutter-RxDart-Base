import 'package:adaptive_units/adaptive_units.dart';
import 'package:material_ui/material_ui.dart';

import 'widgets/breakpoint_badge.dart';

/// Navigation shell for the adaptive_units showcase app.
///
/// Uses [LayoutBuilder] to switch between a [BottomNavigationBar] (narrow) and
/// a [NavigationRail] (wide), proving the package's breakpoint detection
/// visually before the user opens any section.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.anyScreenMode,
    required this.onToggleMode,
    required this.sections,
  });

  /// Whether the root scope is [AdaptiveUnitsApp.anyScreen] or compact-only.
  final bool anyScreenMode;

  /// Called with the new value when the toggle in S2 is flipped.
  final ValueChanged<bool> onToggleMode;

  /// The seven section widgets to display, one per nav destination.
  final List<Widget> sections;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  // ---------------------------------------------------------------------------
  // Nav destination definitions (index order matches [widget.sections]).
  // ---------------------------------------------------------------------------
  static const _destinations = [
    _NavDestination(
      icon: Icons.straighten_rounded,
      label: 'Artboard Scaling',
    ),
    _NavDestination(
      icon: Icons.devices_rounded,
      label: 'Any-Screen Mode',
    ),
    _NavDestination(
      icon: Icons.vertical_split_rounded,
      label: 'AdaptivePane',
    ),
    _NavDestination(
      icon: Icons.bar_chart_rounded,
      label: 'Breakpoints',
    ),
    _NavDestination(
      icon: Icons.grid_view_rounded,
      label: 'Responsive Grid',
    ),
    _NavDestination(
      icon: Icons.keyboard_rounded,
      label: 'Keyboard-Safe',
    ),
    _NavDestination(
      icon: Icons.swap_horiz_rounded,
      label: 'Migration Guide',
    ),
  ];

  void _onDestinationSelected(int index) {
    setState(() => _selectedIndex = index);
  }

  // ---------------------------------------------------------------------------
  // AppBar shared across all layout variants.
  // ---------------------------------------------------------------------------
  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      leading: Padding(
        padding: const EdgeInsets.all(8),
        child: Image.asset(
          'assets/au_logo.png',
          width: context.r(28),
          height: context.r(28),
        ),
      ),
      title: const Text('adaptive_units'),
      actions: [
        Padding(
          padding: EdgeInsets.only(right: context.w(12)),
          child: const BreakpointBadge(),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Build helpers per layout variant.
  // ---------------------------------------------------------------------------

  /// Narrow layout: horizontally scrollable pill bar with zero label truncation.
  Widget _buildNarrow(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: SingleChildScrollView(
        child: widget.sections[_selectedIndex],
      ),
      bottomNavigationBar: _CompactBottomNav(
        key: const ValueKey('compact_bottom_nav'),
        destinations: _destinations,
        selectedIndex: _selectedIndex,
        onSelected: _onDestinationSelected,
      ),
    );
  }

  /// Wide layout: `NavigationRail` on the left; `extended` toggles at 1200dp.
  Widget _buildWide(BuildContext context, {required bool extended}) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          NavigationRail(
            extended: extended,
            selectedIndex: _selectedIndex,
            onDestinationSelected: _onDestinationSelected,
            destinations: _destinations.map((d) {
              return NavigationRailDestination(
                icon: Icon(d.icon),
                label: Text(d.label),
              );
            }).toList(),
          ),
          const VerticalDivider(thickness: 1, width: 1),
          Expanded(
            child: SingleChildScrollView(
              child: widget.sections[_selectedIndex],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Build.
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;

        if (maxWidth < 600) {
          return _buildNarrow(context);
        } else if (maxWidth < 1200) {
          return _buildWide(context, extended: false);
        } else {
          return _buildWide(context, extended: true);
        }
      },
    );
  }
}

// ---------------------------------------------------------------------------
// Private data class — avoids parallel lists.
// ---------------------------------------------------------------------------

class _CompactBottomNav extends StatelessWidget {
  const _CompactBottomNav({
    super.key,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<_NavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: colorScheme.surfaceContainerLow,
      child: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colorScheme.outlineVariant)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                for (var i = 0; i < destinations.length; i++) ...[
                  if (i > 0) const SizedBox(width: 6),
                  _NavPill(
                    destination: destinations[i],
                    selected: i == selectedIndex,
                    colorScheme: colorScheme,
                    textTheme: textTheme,
                    onTap: () => onSelected(i),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavPill extends StatelessWidget {
  const _NavPill({
    required this.destination,
    required this.selected,
    required this.colorScheme,
    required this.textTheme,
    required this.onTap,
  });

  final _NavDestination destination;
  final bool selected;
  final ColorScheme colorScheme;
  final TextTheme textTheme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bg = selected ? colorScheme.secondaryContainer : Colors.transparent;
    final fg = selected
        ? colorScheme.onSecondaryContainer
        : colorScheme.onSurfaceVariant;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(destination.icon, size: 18, color: fg),
            const SizedBox(width: 6),
            Text(
              destination.label,
              style: textTheme.labelMedium?.copyWith(
                color: fg,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavDestination {
  const _NavDestination({required this.icon, required this.label});

  final IconData icon;
  final String label;
}
