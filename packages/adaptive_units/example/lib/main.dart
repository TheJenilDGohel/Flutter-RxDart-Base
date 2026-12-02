import 'package:adaptive_units/adaptive_units.dart';
import 'package:material_ui/material_ui.dart';

void main() => runApp(const AdaptiveShowcaseApp());

class AdaptiveShowcaseApp extends StatefulWidget {
  const AdaptiveShowcaseApp({super.key});

  @override
  State<AdaptiveShowcaseApp> createState() => _AdaptiveShowcaseAppState();
}

class _AdaptiveShowcaseAppState extends State<AdaptiveShowcaseApp> {
  bool _anyScreenMode = true;

  @override
  Widget build(BuildContext context) {
    final app = MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'adaptive_units Showcase',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2962FF),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: ShowcaseHomePage(
        anyScreenMode: _anyScreenMode,
        onToggleMode: (value) => setState(() => _anyScreenMode = value),
      ),
    );

    return _anyScreenMode
        ? AdaptiveUnitsApp.anyScreen(
            designSize: const Size(375, 812),
            child: app,
          )
        : AdaptiveUnitsApp(
            designSize: const Size(375, 812),
            minTextAdapt: true,
            child: app,
          );
  }
}

class ShowcaseHomePage extends StatefulWidget {
  const ShowcaseHomePage({
    super.key,
    required this.anyScreenMode,
    required this.onToggleMode,
  });

  final bool anyScreenMode;
  final ValueChanged<bool> onToggleMode;

  @override
  State<ShowcaseHomePage> createState() => _ShowcaseHomePageState();
}

class _ShowcaseHomePageState extends State<ShowcaseHomePage> {
  int _selectedScenario = 0;

  static const _scenarios = [
    (
      title: 'Any-Screen Scaling',
      badge: 'AdaptiveUnitsApp.anyScreen',
      icon: Icons.devices_rounded,
      summary:
          'Swaps designSize automatically in landscape and clamps scale factors (0.85–1.25) so UI stays crisp on every screen.',
      code: 'AdaptiveUnitsApp.anyScreen(designSize: Size(375, 812))',
    ),
    (
      title: 'Container-Aware Panes',
      badge: 'AdaptivePane',
      icon: Icons.vertical_split_rounded,
      summary:
          'Each split-pane or foldable half measures its own BoxConstraints so context.w() and context.sp() scale to the pane, not the whole monitor.',
      code:
          'AdaptivePane(builder: (ctx, _) => Text(style: TextStyle(fontSize: ctx.sp(16))))',
    ),
    (
      title: 'Breakpoint Macro-Layout',
      badge: 'AdaptiveRowColumn',
      icon: Icons.view_quilt_rounded,
      summary:
          'Switches Column ↔ Row at 600dp, caps ultra-wide screens with AdaptiveMaxWidth, and selects values via context.responsive<T>().',
      code:
          'final cols = context.responsive(compact: 1, medium: 2, expanded: 3);',
    ),
    (
      title: 'Keyboard-Safe Rebuilds',
      badge: 'AdaptiveScope',
      icon: Icons.bolt_rounded,
      summary:
          'Ignores MediaQuery.viewInsetsOf so soft keyboard animations never rebuild the app, while refreshing both context.* and const widgets on resize.',
      code: 'EdgeInsets.all(context.w(16)) // zero Material coupling',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final metrics = context.adaptive;
    final theme = Theme.of(context);
    final columns = context.responsive(compact: 1, medium: 2, expanded: 3);

    return Scaffold(
      backgroundColor: theme.colorScheme.surfaceContainerLowest,
      appBar: AppBar(
        backgroundColor: theme.colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        title: Row(
          children: [
            Image.asset(
              'assets/au_logo.png',
              width: context.r(32),
              height: context.r(32),
            ),
            SizedBox(width: context.w(10)),
            Expanded(
              child: Text(
                'adaptive_units',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: context.sp(18),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: EdgeInsets.only(right: context.w(12)),
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: context.w(10),
                vertical: context.h(5),
              ),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(context.r(20)),
              ),
              child: Text(
                metrics.breakpoint.name.toUpperCase(),
                style: TextStyle(
                  fontSize: context.sp(11),
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(context.w(16)),
        child: AdaptiveMaxWidth(
          maxWidth: 1120,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _TelemetryHero(
                metrics: metrics,
                anyScreenMode: widget.anyScreenMode,
                onToggleMode: widget.onToggleMode,
              ),
              SizedBox(height: context.h(14)),

              // Interactive Master-Detail AdaptivePane Showcase
              AdaptiveRowColumn(
                spacing: context.w(14),
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: metrics.isCompact ? 0 : 5,
                    child: AdaptivePane(
                      builder: (paneCtx, _) => _InteractiveScenarioList(
                        scenarios: _scenarios,
                        selectedIndex: _selectedScenario,
                        paneMetrics: paneCtx.adaptive,
                        onSelect: (i) => setState(() => _selectedScenario = i),
                      ),
                    ),
                  ),
                  Expanded(
                    flex: metrics.isCompact ? 0 : 7,
                    child: AdaptivePane(
                      builder: (paneCtx, _) => _ScenarioDetailPane(
                        scenario: _scenarios[_selectedScenario],
                        windowMetrics: metrics,
                        paneMetrics: paneCtx.adaptive,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: context.h(16)),

              // Live Type & Unit Scale Ruler
              _LiveUnitScaleCard(metrics: metrics),
              SizedBox(height: context.h(16)),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      'Responsive Grid ($columns ${columns == 1 ? 'Column' : 'Columns'})',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: context.sp(15),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  SizedBox(width: context.w(8)),
                  Text(
                    'context.responsive',
                    style: TextStyle(
                      fontSize: context.sp(12),
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              SizedBox(height: context.h(10)),
              LayoutBuilder(
                builder: (ctx, constraints) {
                  final spacing = ctx.w(12);
                  final itemWidth =
                      (constraints.maxWidth - spacing * (columns - 1)) /
                          columns;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: ctx.h(12),
                    children: List.generate(
                      6,
                      (i) => _FeatureMetricTile(width: itemWidth, index: i),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TelemetryHero extends StatelessWidget {
  const _TelemetryHero({
    required this.metrics,
    required this.anyScreenMode,
    required this.onToggleMode,
  });

  final AdaptiveMetrics metrics;
  final bool anyScreenMode;
  final ValueChanged<bool> onToggleMode;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.all(context.w(14)),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primary.withValues(alpha: 0.12),
            const Color(0xFF7C4DFF).withValues(alpha: 0.08),
          ],
        ),
        borderRadius: BorderRadius.circular(context.r(16)),
        border: Border.all(
          color: theme.colorScheme.primary.withValues(alpha: 0.22),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${metrics.screenWidth.toStringAsFixed(0)} × ${metrics.screenHeight.toStringAsFixed(0)} dp • ${metrics.orientation.name}',
                      style: TextStyle(
                        fontSize: context.sp(16),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: context.h(2)),
                    Text(
                      anyScreenMode
                          ? 'AdaptiveUnitsApp.anyScreen (0.85–1.25 clamped)'
                          : 'AdaptiveUnitsApp (1:1 from 600dp up)',
                      style: TextStyle(
                        fontSize: context.sp(12),
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(value: anyScreenMode, onChanged: onToggleMode),
            ],
          ),
          SizedBox(height: context.h(10)),
          Wrap(
            spacing: context.w(8),
            runSpacing: context.h(8),
            children: [
              _Pill('W ×${metrics.scaleWidth.toStringAsFixed(2)}'),
              _Pill('H ×${metrics.scaleHeight.toStringAsFixed(2)}'),
              _Pill('Text ×${metrics.scaleText.toStringAsFixed(2)}'),
              _Pill(metrics.scales ? 'Scaling ON' : '1:1 Unscaled'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: context.w(10),
        vertical: context.h(4),
      ),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(context.r(20)),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: context.sp(11), fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _InteractiveScenarioList extends StatelessWidget {
  const _InteractiveScenarioList({
    required this.scenarios,
    required this.selectedIndex,
    required this.paneMetrics,
    required this.onSelect,
  });

  final List<
      ({
        String title,
        String badge,
        IconData icon,
        String summary,
        String code
      })> scenarios;
  final int selectedIndex;
  final AdaptiveMetrics paneMetrics;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.w(12)),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(context.r(14)),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Master Pane',
                style: TextStyle(
                  fontSize: context.sp(13),
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF2962FF),
                ),
              ),
              Text(
                '${paneMetrics.screenWidth.toStringAsFixed(0)}dp • ×${paneMetrics.scaleWidth.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: context.sp(11),
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          SizedBox(height: context.h(8)),
          for (var i = 0; i < scenarios.length; i++) ...[
            InkWell(
              onTap: () => onSelect(i),
              borderRadius: BorderRadius.circular(context.r(10)),
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.w(10),
                  vertical: context.h(8),
                ),
                decoration: BoxDecoration(
                  color: selectedIndex == i
                      ? theme.colorScheme.primaryContainer.withValues(
                          alpha: 0.6,
                        )
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(context.r(10)),
                ),
                child: Row(
                  children: [
                    Icon(
                      scenarios[i].icon,
                      size: context.r(18),
                      color: selectedIndex == i
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                    SizedBox(width: context.w(10)),
                    Expanded(
                      child: Text(
                        scenarios[i].title,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: context.sp(13),
                          fontWeight: selectedIndex == i
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (i < scenarios.length - 1) SizedBox(height: context.h(4)),
          ],
        ],
      ),
    );
  }
}

class _ScenarioDetailPane extends StatelessWidget {
  const _ScenarioDetailPane({
    required this.scenario,
    required this.windowMetrics,
    required this.paneMetrics,
  });

  final ({
    String title,
    String badge,
    IconData icon,
    String summary,
    String code,
  }) scenario;
  final AdaptiveMetrics windowMetrics;
  final AdaptiveMetrics paneMetrics;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(context.w(14)),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(context.r(14)),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Detail Pane • ${scenario.badge}',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: context.sp(13),
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF7C4DFF),
                  ),
                ),
              ),
              Text(
                '${paneMetrics.screenWidth.toStringAsFixed(0)}dp • ×${paneMetrics.scaleWidth.toStringAsFixed(2)}',
                style: TextStyle(
                  fontSize: context.sp(11),
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          SizedBox(height: context.h(8)),
          Text(
            scenario.title,
            style: TextStyle(
              fontSize: context.sp(16),
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: context.h(4)),
          Text(
            scenario.summary,
            style: TextStyle(
              fontSize: context.sp(12),
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          SizedBox(height: context.h(10)),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(context.w(10)),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(context.r(8)),
            ),
            child: Text(
              scenario.code,
              style: TextStyle(
                fontSize: context.sp(11),
                fontFamily: 'monospace',
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          SizedBox(height: context.h(10)),
          Text(
            'Window (${windowMetrics.screenWidth.toStringAsFixed(0)}dp, ×${windowMetrics.scaleWidth.toStringAsFixed(2)}) '
            'vs Detail Pane (${paneMetrics.screenWidth.toStringAsFixed(0)}dp, ×${paneMetrics.scaleWidth.toStringAsFixed(2)})',
            style: TextStyle(
              fontSize: context.sp(11),
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _LiveUnitScaleCard extends StatelessWidget {
  const _LiveUnitScaleCard({required this.metrics});

  final AdaptiveMetrics metrics;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.all(context.w(14)),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(context.r(14)),
        border: Border.all(color: theme.colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Live Unit Scale (.sp / .w / .r)',
            style: TextStyle(
              fontSize: context.sp(14),
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: context.h(10)),
          Wrap(
            spacing: context.w(12),
            runSpacing: context.h(8),
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '20.sp → ${20.sp.toStringAsFixed(1)}dp',
                style: TextStyle(
                  fontSize: context.sp(20),
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                '14.sp → ${14.sp.toStringAsFixed(1)}dp',
                style: TextStyle(
                  fontSize: context.sp(14),
                  fontWeight: FontWeight.w600,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: context.w(10),
                  vertical: context.h(4),
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(context.r(10)),
                ),
                child: Text(
                  '100.w → ${metrics.setWidth(100).toStringAsFixed(1)}dp',
                  style: TextStyle(
                    fontSize: context.sp(12),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FeatureMetricTile extends StatelessWidget {
  const _FeatureMetricTile({required this.width, required this.index});

  final double width;
  final int index;

  static const _items = [
    (Icons.phone_android_rounded, 'Phone Portrait', 'Scales < 600dp'),
    (Icons.screen_rotation_rounded, 'Landscape', 'Auto-swaps designSize'),
    (Icons.tablet_mac_rounded, 'Foldables & Duo', 'AdaptivePane scopes'),
    (Icons.view_column_rounded, 'AdaptiveRowColumn', 'Column ↔ Row'),
    (Icons.width_normal_rounded, 'AdaptiveMaxWidth', 'Caps ultra-wide UI'),
    (Icons.auto_awesome_rounded, 'AI Skills Ready', 'dart run skills@'),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final item = _items[index];
    return SizedBox(
      width: width,
      child: Container(
        padding: EdgeInsets.all(context.w(12)),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(context.r(12)),
          border: Border.all(color: theme.colorScheme.outlineVariant),
        ),
        child: Row(
          children: [
            Container(
              width: context.r(36),
              height: context.r(36),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(context.r(10)),
              ),
              child: Icon(
                item.$1,
                size: context.r(18),
                color: theme.colorScheme.primary,
              ),
            ),
            SizedBox(width: context.w(10)),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.$2,
                    style: TextStyle(
                      fontSize: context.sp(13),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    item.$3,
                    style: TextStyle(
                      fontSize: context.sp(11),
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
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
