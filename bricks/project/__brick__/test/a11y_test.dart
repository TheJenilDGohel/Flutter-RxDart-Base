import 'package:adaptive_units/adaptive_units.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:redux/redux.dart';
import 'package:{{project_name}}/l10n/generated/app_localizations.dart';
import 'package:{{project_name}}/main.dart';
import 'package:{{project_name}}/redux/app_state.dart';
import 'package:{{project_name}}/redux/reducers/app_reducer.dart';
import 'package:{{project_name}}/resources/app_breakpoints.dart';
import 'package:{{project_name}}/resources/res_colors.dart';
import 'package:{{project_name}}/utils/widgets/ui/app_scaffold.dart';
import 'package:{{project_name}}/utils/widgets/ui/common_button.dart';
import 'package:{{project_name}}/utils/widgets/view/app_textformfield/app_textformfield.dart';

void _configure(WidgetTester tester, Size size, double textScale) {
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
}

void main() {
  for (final size in [const Size(412, 915), const Size(900, 1200)]) {
    testWidgets('Generated components at 200% text scale, $size',
        (tester) async {
      _configure(tester, size, 2);
      final completed = ValueNotifier(false);
      addTearDown(completed.dispose);
      await tester.pumpWidget(
        AdaptiveUnitsApp(
          designSize: AppBreakpoints.phoneDesign,
          minTextAdapt: true,
          builder: (_, _) => MaterialApp(
            home: AppScaffold(
              body: Center(
                child: ValueListenableBuilder<bool>(
                  valueListenable: completed,
                  builder: (_, done, _) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(done ? 'Completed' : 'Ready'),
                      CommonButton(
                        text: 'Continue',
                        width: 240,
                        height: 64,
                        backgroundColor: ResColors.onBackground,
                        textColor: ResColors.white,
                        onPressed: () => completed.value = true,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Ready'), findsOneWidget);
      expect(find.text('Continue').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
      for (final guideline in [
        androidTapTargetGuideline,
        iOSTapTargetGuideline,
        labeledTapTargetGuideline,
        textContrastGuideline,
      ]) {
        // Keep the actual guideline failure visible in the harness's compact
        // reporter, including exceptions from screenshot capture.
        try {
          final evaluation = await guideline.evaluate(tester);
          expect(evaluation.passed, isTrue,
              reason: 'FAIL ${guideline.description}: ${evaluation.reason}');
        } catch (error) {
          fail('FAIL ${guideline.description}: $error');
        }
      }
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(find.text('Completed'), findsOneWidget);
      expect(find.text('Ready'), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  for (final (size, scale) in [
    (const Size(412, 915), 1.0),
    (const Size(900, 1200), 2.0),
  ]) {
    testWidgets('Showcase password control is accessible at $size',
        (tester) async {
      _configure(tester, size, scale);
      final store = Store<AppState>(
        appReducer,
        initialState: const AppState(),
      );
      await tester.pumpWidget(MyApp(store: store));
      await tester.pumpAndSettle();
      final password = find.byWidgetPredicate(
        (widget) => widget is AppTextFormField && widget.obscureText,
      );
      await tester.ensureVisible(password);
      await tester.pumpAndSettle();
      final editable = find.descendant(
        of: password,
        matching: find.byType(EditableText),
      );
      expect(tester.widget<EditableText>(editable).obscureText, isTrue);
      await tester.enterText(editable, 'fixture-password');
      await tester.pumpAndSettle();
      final show = find.byTooltip('Show password');
      expect(show, findsOneWidget);
      final semantics = tester.getSemantics(show).getSemanticsData();
      expect([semantics.label, semantics.tooltip], contains('Show password'));
      expect(semantics.hasAction(SemanticsAction.tap), isTrue);
      await tester.tap(show);
      await tester.pumpAndSettle();
      expect(tester.widget<EditableText>(editable).obscureText, isFalse);
      expect(tester.widget<EditableText>(editable).controller.text,
          'fixture-password');
      final hide = find.byTooltip('Hide password');
      expect(hide, findsOneWidget);
      await tester.tap(hide);
      await tester.pumpAndSettle();
      expect(tester.widget<EditableText>(editable).obscureText, isTrue);
      expect(tester.widget<EditableText>(editable).controller.text,
          'fixture-password');
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  test('Generated Hindi password translations are available', () async {
    final l10n = await AppLocalizations.delegate.load(const Locale('hi'));
    expect(l10n.showPassword, 'पासवर्ड दिखाएँ');
    expect(l10n.hidePassword, 'पासवर्ड छिपाएँ');
  });

  testWidgets('Guidelines reject intentionally inaccessible controls',
      (tester) async {
    _configure(tester, const Size(412, 915), 1);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: Colors.white,
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Semantics(
                  container: true,
                  label: 'Small',
                  button: true,
                  onTap: () {},
                  child: const SizedBox(
                    width: 24,
                    height: 24,
                    child: ColoredBox(color: Colors.black),
                  ),
                ),
                Semantics(
                  container: true,
                  button: true,
                  onTap: () {},
                  child: const SizedBox(
                    width: 56,
                    height: 56,
                    child: ColoredBox(color: Colors.black),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // Keep the negative controls away from viewport edges. The framework
    // intentionally skips targets touching a boundary (possible clipping).
    for (final (guideline, expectedReason) in [
      (androidTapTargetGuideline, 'expected tap target size'),
      (iOSTapTargetGuideline, 'expected tap target size'),
      (labeledTapTargetGuideline, 'expected tappable node to have semantic label'),
    ]) {
      final result = await guideline.evaluate(tester);
      expect(result.passed, isFalse, reason: guideline.description);
      expect(result.reason, contains(expectedReason));
    }
  });

  testWidgets('Rendered white text on white fails contrast guideline',
      (tester) async {
    _configure(tester, const Size(412, 915), 1);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Container(
              width: 200,
              height: 300,
              color: Colors.white,
              child: const Column(
                children: [
                  Text('Low contrast',
                      style: TextStyle(color: Colors.white, fontSize: 14)),
                  SizedBox(height: 50),
                  Text('Contrast control',
                      style: TextStyle(color: Colors.black, fontSize: 14)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Low contrast').hitTestable(), findsOneWidget);
    expect(tester.getSemantics(find.text('Low contrast')).getSemanticsData().label,
        'Low contrast');
    final result = await textContrastGuideline.evaluate(tester);
    expect(result.passed, isFalse);
    expect(result.reason, contains('Expected contrast ratio'));
  });
}
