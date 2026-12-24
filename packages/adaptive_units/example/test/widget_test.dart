import 'package:adaptive_units/adaptive_units.dart';
import 'package:adaptive_units_example/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('AdaptiveShowcaseApp adapts across phone, tablet, and desktop', (
    WidgetTester tester,
  ) async {
    addTearDown(tester.view.reset);

    // Phone portrait (375x812) -> compact, BottomNavigationBar
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(375, 812);
    await tester.pumpWidget(const AdaptiveShowcaseApp());
    await tester.pumpAndSettle();
    expect(find.text('COMPACT'), findsOneWidget);
    expect(find.byKey(const ValueKey('compact_bottom_nav')), findsOneWidget);
    expect(find.text('Artboard Scaling'), findsAtLeastNWidgets(1));

    // Navigate to Responsive Grid
    final gridIcon = find.descendant(
      of: find.byKey(const ValueKey('compact_bottom_nav')),
      matching: find.byIcon(Icons.grid_view_rounded),
    );
    await tester.ensureVisible(gridIcon);
    await tester.tap(gridIcon);
    await tester.pumpAndSettle();
    expect(find.text('Viewport maximum: 1 column · COMPACT'), findsOneWidget);
    expect(find.byType(AdaptiveWrapGrid), findsOneWidget);

    // Tablet (768x1024) -> medium, NavigationRail, 2 columns
    tester.view.physicalSize = const Size(768, 1024);
    await tester.pumpAndSettle();
    expect(find.text('MEDIUM'), findsOneWidget);
    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.text('Viewport maximum: 2 columns · MEDIUM'), findsOneWidget);

    // Desktop (1280x800) -> large, extended NavigationRail, 4 columns
    tester.view.physicalSize = const Size(1280, 800);
    await tester.pumpAndSettle();
    expect(find.text('LARGE'), findsOneWidget);
    expect(find.text('Viewport maximum: 4 columns · LARGE'), findsOneWidget);
  });
}

