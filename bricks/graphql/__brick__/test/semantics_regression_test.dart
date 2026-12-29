import 'dart:async';
import 'dart:ui' show CheckedState, Tristate;

import 'package:adaptive_units/adaptive_units.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:{{project_name}}/l10n/generated/app_localizations.dart';
import 'package:{{project_name}}/networking/graphql_response.dart';
import 'package:{{project_name}}/utils/widgets/ui/ui_components.dart';

Widget _harness(Widget child, {Locale locale = const Locale('en')}) {
  return AdaptiveUnitsApp(
    designSize: const Size(375, 812),
    builder: (_, _) => MaterialApp(
      locale: locale,
      localizationsDelegates: const [
        // Prefer the standalone widget-library delegates on older SDKs.
        ...GlobalMaterialLocalizations.delegates,
        ...AppLocalizations.localizationsDelegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      home: AppScaffold(
        appBarTitle: 'Accessibility',
        body: AppContentWidth(child: Center(child: child)),
      ),
    ),
  );
}

void _enableSemantics(WidgetTester tester, {Size size = const Size(412, 915)}) {
  // testWidgets enables and disposes its own semantics handle by default.
  addTearDown(tester.view.reset);
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
}

SemanticsData _data(Pattern label) =>
    find.semantics.byLabel(label).evaluate().single.getSemanticsData();

void _expectTapAndDispatch(WidgetTester tester, Finder widget) {
  final node = tester.semantics.find(widget);
  expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
  node.owner!.performAction(node.id, SemanticsAction.tap);
}

void main() {
  for (final size in [const Size(412, 915), const Size(900, 1200)]) {
    testWidgets('CommonButton retains its name while loading at $size',
        (tester) async {
      _enableSemantics(tester, size: size);
      var calls = 0;
      Widget subject({bool loading = false, bool enabled = true}) => _harness(
            CommonButton(
              text: 'Save',
              onPressed: () => calls++,
              loading: loading,
              enabled: enabled,
              width: 230,
            ),
          );

      await tester.pumpWidget(subject());
      await tester.pump();
      expect(_data('Save').flagsCollection.isButton, isTrue);
      tester.semantics.tap(find.semantics.byLabel('Save'));
      await tester.pump();
      expect(calls, 1);

      await tester.pumpWidget(subject(loading: true));
      await tester.pump(const Duration(milliseconds: 100));
      final busy = _data('Save');
      expect(busy.flagsCollection.isButton, isTrue);
      expect(busy.flagsCollection.isEnabled, Tristate.isFalse);
      expect(busy.value, 'Loading');
      expect(busy.hasAction(SemanticsAction.tap), isFalse);
      await tester.tap(find.byType(CommonButton));
      expect(calls, 1);

      await tester.pumpWidget(subject(enabled: false));
      await tester.pump();
      final disabled = _data('Save');
      expect(disabled.flagsCollection.isEnabled, Tristate.isFalse);
      expect(disabled.hasAction(SemanticsAction.tap), isFalse);
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }

  testWidgets('Actionable AppCard exposes name, role and semantic dispatch',
      (tester) async {
    _enableSemantics(tester);
    var calls = 0;
    await tester.pumpWidget(_harness(AppCard(
      semanticLabel: 'Open details',
      onTap: () => calls++,
      child: const Icon(Icons.info_outline),
    )));
    await tester.pumpAndSettle();
    final data = _data('Open details');
    expect(data.flagsCollection.isButton, isTrue);
    expect(data.hasAction(SemanticsAction.tap), isTrue);
    tester.semantics.tap(find.semantics.byLabel('Open details'));
    await tester.pumpAndSettle();
    expect(calls, 1);
  });

  testWidgets('A single-action AppCard works with keyboard focus and activation',
      (tester) async {
    _enableSemantics(tester);
    var calls = 0;
    await tester.pumpWidget(_harness(AppCard(
      onTap: () => calls++,
      child: const Text('Open details'),
    )));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(calls, 1);
  });

  testWidgets('Plain AppCard preserves independent checkbox and help actions',
      (tester) async {
    _enableSemantics(tester);
    final checked = ValueNotifier(false);
    addTearDown(checked.dispose);
    var toggleCalls = 0;
    var helpCalls = 0;

    await tester.pumpWidget(_harness(AppCard(
      child: ValueListenableBuilder<bool>(
        valueListenable: checked,
        builder: (_, value, _) => Row(
          children: [
            Expanded(
              child: CheckboxListTile(
                title: const Text('Notifications'),
                value: value,
                onChanged: (next) {
                  toggleCalls++;
                  checked.value = next!;
                },
              ),
            ),
            IconButton(
              tooltip: 'Notification help',
              icon: const Icon(Icons.help_outline),
              onPressed: () => helpCalls++,
            ),
          ],
        ),
      ),
    )));
    await tester.pumpAndSettle();
    final checkbox = find.byType(CheckboxListTile);
    final help = find.byTooltip('Notification help');
    final first = tester.semantics.find(checkbox);
    final second = tester.semantics.find(help);
    expect(first.id, isNot(second.id));
    expect(first.getSemanticsData().label, contains('Notifications'));
    expect(first.getSemanticsData().flagsCollection.isChecked,
        CheckedState.isFalse);
    expect(second.getSemanticsData().flagsCollection.isButton, isTrue);

    _expectTapAndDispatch(tester, help);
    await tester.pumpAndSettle();
    expect(helpCalls, 1);
    expect(toggleCalls, 0);
    expect(checked.value, isFalse);

    _expectTapAndDispatch(tester, checkbox);
    await tester.pumpAndSettle();
    expect(helpCalls, 1);
    expect(toggleCalls, 1);
    expect(checked.value, isTrue);
    expect(tester.semantics.find(checkbox).getSemanticsData()
        .flagsCollection.isChecked, CheckedState.isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Negative control detects merged secondary action',
      (tester) async {
    _enableSemantics(tester);
    const firstKey = ValueKey('bad-toggle');
    const secondKey = ValueKey('bad-help');
    await tester.pumpWidget(_harness(MergeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            key: firstKey,
            container: true,
            label: 'Notifications',
            checked: false,
            onTap: () {},
            child: const SizedBox(width: 48, height: 48),
          ),
          Semantics(
            key: secondKey,
            container: true,
            label: 'Notification help',
            button: true,
            onTap: () {},
            child: const SizedBox(width: 48, height: 48),
          ),
        ],
      ),
    )));
    await tester.pumpAndSettle();
    final first = tester.semantics.find(find.byKey(firstKey));
    final second = tester.semantics.find(find.byKey(secondKey));
    // A test of the positive contract's detector, not an accessible widget.
    expect(first.id, second.id);
  });

  testWidgets('Text field name and password action remain separate',
      (tester) async {
    _enableSemantics(tester);
    final controller = TextEditingController(text: 'fixture');
    addTearDown(controller.dispose);

    Widget field(bool enabled) => _harness(AppTextFormField(
          labelText: 'Password',
          controller: controller,
          obscureText: true,
          enabled: enabled,
        ));
    await tester.pumpWidget(field(true));
    await tester.pumpAndSettle();
    final editable = find.byType(EditableText);
    final show = find.byTooltip('Show password');
    final inputNode = tester.semantics.find(editable);
    final showNode = tester.semantics.find(show);
    final input = inputNode.getSemanticsData();
    expect(input.flagsCollection.isTextField, isTrue);
    expect(input.flagsCollection.isObscured, isTrue);
    expect(input.label, contains('Password'));
    expect(input.value, isNot(contains('fixture')));
    expect(inputNode.id, isNot(showNode.id));
    expect(showNode.getSemanticsData().flagsCollection.isButton, isTrue);

    _expectTapAndDispatch(tester, show);
    await tester.pumpAndSettle();
    expect(tester.widget<EditableText>(editable).obscureText, isFalse);
    expect(controller.text, 'fixture');
    _expectTapAndDispatch(tester, find.byTooltip('Hide password'));
    await tester.pumpAndSettle();
    expect(tester.widget<EditableText>(editable).obscureText, isTrue);

    await tester.pumpWidget(field(false));
    await tester.pumpAndSettle();
    final disabled = tester.widget<IconButton>(
      find.descendant(of: find.byType(AppTextFormField),
          matching: find.byType(IconButton)),
    );
    expect(disabled.onPressed, isNull);
    final disabledSemantics =
        tester.semantics.find(find.byTooltip('Show password')).getSemanticsData();
    expect(disabledSemantics.hasAction(SemanticsAction.tap), isFalse);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Keyboard traverses labeled field and separate help button',
      (tester) async {
    _enableSemantics(tester);
    final fieldFocus = FocusNode();
    final helpFocus = FocusNode();
    addTearDown(fieldFocus.dispose);
    addTearDown(helpFocus.dispose);
    var calls = 0;
    await tester.pumpWidget(_harness(Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppTextFormField(labelText: 'Email', focusNode: fieldFocus),
        IconButton(
          focusNode: helpFocus,
          tooltip: 'Email help',
          icon: const Icon(Icons.help_outline),
          onPressed: () => calls++,
        ),
      ],
    )));
    fieldFocus.requestFocus();
    await tester.pumpAndSettle();
    expect(fieldFocus.hasFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    expect(helpFocus.hasFocus, isTrue);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(calls, 1);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Default response state names loading and yields readable empty state',
      (tester) async {
    _enableSemantics(tester);
    final stream = StreamController<GraphqlResponse<String>>();
    addTearDown(stream.close);
    await tester.pumpWidget(_harness(AppResponseBuilder<String>(
      stream: stream.stream,
      builder: (_, message) => AppEmptyState(message: message),
    )));
    await tester.pump(const Duration(milliseconds: 100));
    expect(_data('Loading').hasAction(SemanticsAction.tap), isFalse);
    stream.add(const SuccessResponse<String>('No notifications'));
    await tester.pumpAndSettle();
    expect(_data('No notifications').hasAction(SemanticsAction.tap), isFalse);
    expect(find.semantics.byLabel('Loading').evaluate(), isEmpty);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Error message announces status without swallowing retry',
      (tester) async {
    _enableSemantics(tester);
    var retries = 0;
    await tester.pumpWidget(_harness(AppErrorState(
      title: 'Request failed',
      message: 'Check connection',
      onRetry: () => retries++,
    )));
    await tester.pumpAndSettle();
    expect(_data('Request failed').flagsCollection.isHeader, isTrue);
    expect(_data('Check connection').flagsCollection.isLiveRegion, isTrue);
    expect(_data('Check connection').hasAction(SemanticsAction.tap), isFalse);
    tester.semantics.tap(find.semantics.byLabel('Retry'));
    await tester.pumpAndSettle();
    expect(retries, 1);
  });

  testWidgets('Async dialog retains confirm name, hides no content and disables actions',
      (tester) async {
    _enableSemantics(tester);
    final complete = Completer<bool>();
    var calls = 0;
    await tester.pumpWidget(_harness(Builder(
      builder: (context) => TextButton(
        onPressed: () => AppDialog.showAsyncConfirm(
          context: context,
          title: 'Save changes',
          message: 'Review before saving',
          onConfirmAsync: () {
            calls++;
            return complete.future;
          },
        ),
        child: const Text('Open dialog'),
      ),
    )));
    await tester.tap(find.text('Open dialog'));
    await tester.pumpAndSettle();
    expect(_data('Save changes').flagsCollection.isHeader, isTrue);
    expect(_data('Review before saving').hasAction(SemanticsAction.tap), isFalse);
    tester.semantics.tap(find.semantics.byLabel('Confirm'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(calls, 1);
    expect(_data('Confirm').flagsCollection.isEnabled, Tristate.isFalse);
    expect(_data('Confirm').value, 'Loading');
    expect(_data('Confirm').hasAction(SemanticsAction.tap), isFalse);
    expect(_data('Cancel').hasAction(SemanticsAction.tap), isFalse);
    complete.complete(false);
    await tester.pumpAndSettle();
    expect(_data('Confirm').hasAction(SemanticsAction.tap), isTrue);
    tester.semantics.tap(find.semantics.byLabel('Cancel'));
    await tester.pumpAndSettle();
    expect(find.byType(AppDialog), findsNothing);
  });

  testWidgets('Loading and password visibility labels localize in Hindi',
      (tester) async {
    _enableSemantics(tester);
    await tester.pumpWidget(_harness(
      const AppLoadingState(),
      locale: const Locale('hi'),
    ));
    await tester.pump(const Duration(milliseconds: 100));
    expect(_data('लोड हो रहा है').hasAction(SemanticsAction.tap), isFalse);

    await tester.pumpWidget(_harness(
      const AppTextFormField(labelText: 'पासवर्ड', obscureText: true),
      locale: const Locale('hi'),
    ));
    await tester.pumpAndSettle();
    _expectTapAndDispatch(tester, find.byTooltip('पासवर्ड दिखाएँ'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('पासवर्ड छिपाएँ'), findsOneWidget);
  });
}
