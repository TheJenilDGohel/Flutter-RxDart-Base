import 'package:adaptive_units/adaptive_units.dart';
import 'package:material_ui/material_ui.dart';

import 'app_shell.dart';
import 'sections/s1_artboard_scaling.dart';
import 'sections/s2_any_screen_mode.dart';
import 'sections/s3_adaptive_pane.dart';
import 'sections/s4_breakpoint_inspector.dart';
import 'sections/s5_responsive_grid.dart';
import 'sections/s6_keyboard_safe.dart';
import 'sections/s7_migration_guide.dart';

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
    final shell = AppShell(
      anyScreenMode: _anyScreenMode,
      onToggleMode: (v) => setState(() => _anyScreenMode = v),
      sections: [
        const S1ArtboardScaling(),
        S2AnyScreenMode(
          anyScreenMode: _anyScreenMode,
          onToggleMode: (v) => setState(() => _anyScreenMode = v),
        ),
        const S3AdaptivePane(),
        const S4BreakpointInspector(),
        const S5ResponsiveGrid(),
        const S6KeyboardSafe(),
        const S7MigrationGuide(),
      ],
    );

    final materialApp = MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'adaptive_units Showcase',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2962FF),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: shell,
    );

    return _anyScreenMode
        ? AdaptiveUnitsApp.anyScreen(
            designSize: const Size(375, 812),
            child: materialApp,
          )
        : AdaptiveUnitsApp(
            designSize: const Size(375, 812),
            minTextAdapt: true,
            child: materialApp,
          );
  }
}
