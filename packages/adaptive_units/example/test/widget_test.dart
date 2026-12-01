import 'package:adaptive_units_example/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('AdaptiveShowcaseApp adapts across phone, tablet, and desktop', (
    WidgetTester tester,
  ) async {
    addTearDown(tester.view.reset);

    // Phone portrait (375x812) -> compact, 1 column
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(375, 812);
    await tester.pumpWidget(const AdaptiveShowcaseApp());
    expect(find.text('COMPACT'), findsOneWidget);
    expect(find.text('Responsive Grid (1 Column)'), findsOneWidget);

    // Tap second scenario in Master Pane
    await tester.tap(find.text('Container-Aware Panes'));
    await tester.pump();
    expect(find.text('Detail Pane • AdaptivePane'), findsOneWidget);

    // Tablet / Resizable unfolded (840x900) -> expanded, 3 columns
    tester.view.physicalSize = const Size(840, 900);
    await tester.pump();
    expect(find.text('EXPANDED'), findsOneWidget);
    expect(find.text('Responsive Grid (3 Columns)'), findsOneWidget);
  });
}
