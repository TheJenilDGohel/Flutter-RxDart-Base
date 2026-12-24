import 'dart:io';

import 'package:adaptive_units_example/main.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _compact = Size(375, 812);
const _tablet = Size(768, 1024);
const _desktop = Size(1280, 800);

const _sizes = <(String name, Size size)>[
  ('compact', _compact),
  ('tablet', _tablet),
  ('desktop', _desktop),
];

const _sections = <(String slug, IconData? icon)>[
  ('s1_artboard_scaling', null),
  ('s2_any_screen_mode', Icons.devices_rounded),
  ('s3_adaptive_pane', Icons.vertical_split_rounded),
  ('s4_breakpoint_inspector', Icons.bar_chart_rounded),
  ('s5_responsive_grid', Icons.grid_view_rounded),
  ('s6_keyboard_safe', Icons.keyboard_rounded),
  ('s7_migration_guide', Icons.swap_horiz_rounded),
];

String? _findMaterialFontsDir() {
  final envRoot = Platform.environment['FLUTTER_ROOT'];
  if (envRoot != null) {
    final dir = Directory(
      '$envRoot${Platform.pathSeparator}bin${Platform.pathSeparator}cache'
      '${Platform.pathSeparator}artifacts${Platform.pathSeparator}material_fonts',
    );
    if (dir.existsSync()) return dir.path;
  }

  var current = File(Platform.resolvedExecutable).parent;
  for (var i = 0; i < 8; i++) {
    final candidate = Directory(
      '${current.path}${Platform.pathSeparator}artifacts'
      '${Platform.pathSeparator}material_fonts',
    );
    if (candidate.existsSync()) return candidate.path;
    final parent = current.parent;
    if (parent.path == current.path) break;
    current = parent;
  }
  return null;
}

Future<void> _loadAppFonts() async {
  final fontsDir = _findMaterialFontsDir();
  if (fontsDir == null) {
    throw StateError(
      'Flutter SDK material_fonts directory was not found. '
      'Run Flutter with its material font artifacts available.',
    );
  }

  Future<ByteData> readFont(String fileName) async {
    final exactFile = File('$fontsDir${Platform.pathSeparator}$fileName');
    final file = exactFile.existsSync()
        ? exactFile
        : File('$fontsDir${Platform.pathSeparator}${fileName.toLowerCase()}');
    final bytes = await file.readAsBytes();
    return ByteData.view(bytes.buffer);
  }

  final roboto = FontLoader('Roboto')
    ..addFont(readFont('Roboto-Regular.ttf'))
    ..addFont(readFont('Roboto-Medium.ttf'))
    ..addFont(readFont('Roboto-Bold.ttf'));
  await roboto.load();

  final mono = FontLoader('monospace')..addFont(readFont('Roboto-Regular.ttf'));
  await mono.load();

  final icons = FontLoader('MaterialIcons')
    ..addFont(readFont('MaterialIcons-Regular.otf'));
  await icons.load();
}

Future<void> _pumpAtSize(WidgetTester tester, Size size) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const AdaptiveShowcaseApp());
  await tester.runAsync(() async {
    final ctx = tester.element(find.byType(MaterialApp));
    await precacheImage(const AssetImage('assets/au_logo.png'), ctx);
  });
  await tester.pumpAndSettle();
}

Future<void> _navigateTo(WidgetTester tester, IconData icon) async {
  final compactNav = find.byKey(const ValueKey('compact_bottom_nav'));
  final navFinder = compactNav.evaluate().isNotEmpty
      ? compactNav
      : find.byType(NavigationRail);
  final target = find.descendant(of: navFinder, matching: find.byIcon(icon));
  await tester.ensureVisible(target);
  await tester.tap(target);
  await tester.pumpAndSettle();
}

String _goldenDirectory() {
  final goldenSet = Platform.environment['ADAPTIVE_UNITS_GOLDEN_SET'];
  if (goldenSet == null) return 'goldens';
  if (goldenSet != 'linux-flutter-3.50.0') {
    throw StateError('Unknown ADAPTIVE_UNITS_GOLDEN_SET: $goldenSet');
  }
  if (!Platform.isLinux) {
    throw StateError('linux-flutter-3.50.0 golden set requires Linux.');
  }
  return 'goldens/linux-flutter-3.50.0';
}

void main() {
  final goldenDirectory = _goldenDirectory();
  setUpAll(_loadAppFonts);

  for (final (sizeName, size) in _sizes) {
    testWidgets('composite $sizeName golden', (tester) async {
      await _pumpAtSize(tester, size);
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('$goldenDirectory/composite_$sizeName.png'),
      );
    });

    for (final (slug, icon) in _sections) {
      testWidgets('$slug $sizeName golden', (tester) async {
        await _pumpAtSize(tester, size);
        if (icon != null) {
          await _navigateTo(tester, icon);
        }
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('$goldenDirectory/${slug}_$sizeName.png'),
        );
      });
    }
  }
}
