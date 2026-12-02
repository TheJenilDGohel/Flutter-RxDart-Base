import 'package:flutter_test/flutter_test.dart';
import 'package:snap_logger_example/main.dart';

void main() {
  testWidgets('SnapLogger demo UI renders and buttons are interactive', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    // Verify AppBar title renders
    expect(find.text('SnapLogger Package Demo'), findsOneWidget);

    // Verify buttons render
    expect(find.text('Demo Data Print'), findsOneWidget);
    expect(find.text('Info message'), findsOneWidget);
    expect(find.text('Debug message'), findsOneWidget);
    expect(find.text('Production message'), findsOneWidget);
    expect(find.text('Throw Custom Error'), findsOneWidget);

    // Tap demo log button
    await tester.tap(find.text('Demo Data Print'));
    await tester.pump();

    // Tap info log button
    await tester.tap(find.text('Info message'));
    await tester.pump();
  });
}
