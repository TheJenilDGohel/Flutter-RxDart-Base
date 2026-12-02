import 'package:flutter_test/flutter_test.dart';
import 'package:snap_logger_example/main.dart';

void main() {
  testWidgets('SnapLogger demo UI renders and logs interactively', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const SnapLoggerExampleApp());

    expect(find.text('snap_logger Demo'), findsOneWidget);
    expect(find.text('Debug Log'), findsOneWidget);
    expect(find.text('Info Log'), findsOneWidget);
    expect(find.text('Production Log'), findsOneWidget);
    expect(find.text('Error + Trace'), findsOneWidget);
    expect(find.text('GET /posts/1'), findsOneWidget);
    expect(find.text('POST /posts'), findsOneWidget);

    await tester.tap(find.text('Debug Log'));
    await tester.pump();
    expect(find.textContaining('Logged [DEBUG]'), findsOneWidget);

    await tester.tap(find.text('Error + Trace'));
    await tester.pump();
    expect(find.textContaining('Logged [ERROR]'), findsOneWidget);
  });
}
