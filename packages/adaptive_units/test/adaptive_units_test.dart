import 'dart:math' as math;

import 'package:adaptive_units/adaptive_units.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _design = Size(375, 812);

MediaQueryData _window(
  double width,
  double height, {
  TextScaler textScaler = TextScaler.noScaling,
}) =>
    MediaQueryData(size: Size(width, height), textScaler: textScaler);

int _probeBuilds = 0;

/// Private and const: only AdaptiveUnitsApp's rebuild can refresh it.
class _Probe extends StatelessWidget {
  const _Probe();

  @override
  Widget build(BuildContext context) {
    _probeBuilds++;
    return Text(
      100.w.toStringAsFixed(1),
      textDirection: TextDirection.ltr,
    );
  }
}

void main() {
  setUp(() {
    AdaptiveUnits.reset();
    _probeBuilds = 0;
  });

  group('AdaptiveUnits', () {
    test('every factor is 1 before init', () {
      final au = AdaptiveUnits();
      expect(au.scales, isFalse);
      expect([au.scaleWidth, au.scaleHeight, au.scaleText], [1, 1, 1]);
      expect(16.w, 16);
      expect(14.sp, 14);
    });

    test('a compact window scales width, height, radius and text', () {
      AdaptiveUnits.configure(data: _window(412, 915), designSize: _design);
      final au = AdaptiveUnits();
      const sw = 412 / 375;
      const sh = 915 / 812;
      expect(au.scales, isTrue);
      expect(au.scaleWidth, closeTo(sw, 1e-9));
      expect(au.scaleHeight, closeTo(sh, 1e-9));
      expect(100.w, closeTo(100 * sw, 1e-9));
      expect(100.h, closeTo(100 * sh, 1e-9));
      expect(10.r, closeTo(10 * math.min(sw, sh), 1e-9));
      expect(10.dm, closeTo(10 * math.max(sw, sh), 1e-9));
      expect(10.dg, closeTo(10 * sw * sh, 1e-9));
      expect(14.sp, closeTo(14 * sw, 1e-9));
    });

    test('from compactWidth up every factor is 1', () {
      for (final size in [const Size(600, 960), const Size(1280, 800)]) {
        AdaptiveUnits.configure(
          data: _window(size.width, size.height),
          designSize: _design,
        );
        expect(AdaptiveUnits().scales, isFalse, reason: '$size');
        expect(100.w, 100, reason: '$size');
        expect(100.h, 100, reason: '$size');
        expect(14.sp, 14, reason: '$size');
      }
    });

    test('compactWidth infinity scales on every width', () {
      AdaptiveUnits.configure(
        data: _window(1280, 800),
        designSize: _design,
        compactWidth: double.infinity,
      );
      expect(100.w, closeTo(100 * 1280 / 375, 1e-9));
    });

    test('minTextAdapt scales text by the smaller factor', () {
      AdaptiveUnits.configure(data: _window(500, 400), designSize: _design);
      expect(14.sp, closeTo(14 * 500 / 375, 1e-9));

      AdaptiveUnits.configure(data: _window(500, 400), minTextAdapt: true);
      expect(14.sp, closeTo(14 * 400 / 812, 1e-9));
    });

    test('splitScreenMode treats heights under 700 as 700', () {
      AdaptiveUnits.configure(
        data: _window(400, 500),
        designSize: _design,
        splitScreenMode: true,
      );
      expect(AdaptiveUnits().scaleHeight, closeTo(700 / 812, 1e-9));
    });

    test('.sp leaves the OS text scaler to Text', () {
      AdaptiveUnits.configure(
        data: _window(412, 915, textScaler: const TextScaler.linear(2)),
        designSize: _design,
      );
      expect(14.sp, closeTo(14 * 412 / 375, 1e-9));
      expect(AdaptiveUnits().textScaler, const TextScaler.linear(2));
    });

    test('configure reports whether a factor changed', () {
      expect(
        AdaptiveUnits.configure(data: _window(412, 915), designSize: _design),
        isTrue,
      );
      expect(AdaptiveUnits.configure(data: _window(412, 915)), isFalse);
      expect(AdaptiveUnits.configure(data: _window(390, 844)), isTrue);
      expect(AdaptiveUnits.configure(data: _window(900, 1200)), isTrue);
      expect(AdaptiveUnits.configure(data: _window(1200, 900)), isFalse);
    });

    test('spMin, spMax, sw, sh and spaces', () {
      AdaptiveUnits.configure(data: _window(300, 650), designSize: _design);
      expect(14.spMin, closeTo(14 * 300 / 375, 1e-9));
      expect(14.spMax, 14);
      expect(0.5.sw, 150);
      expect(0.5.sh, 325);
      expect(10.verticalSpace.height, closeTo(10 * 650 / 812, 1e-9));
      expect(10.horizontalSpace.width, closeTo(10 * 300 / 375, 1e-9));
    });

    test('AdaptiveBreakpoint classifies window widths', () {
      expect(AdaptiveBreakpoint.fromWidth(375), AdaptiveBreakpoint.compact);
      expect(AdaptiveBreakpoint.fromWidth(600), AdaptiveBreakpoint.medium);
      expect(AdaptiveBreakpoint.fromWidth(840), AdaptiveBreakpoint.expanded);
      expect(AdaptiveBreakpoint.fromWidth(1200), AdaptiveBreakpoint.large);
      expect(AdaptiveBreakpoint.fromWidth(1600), AdaptiveBreakpoint.extraLarge);
    });
  });

  group('AdaptiveUnitsApp', () {
    void setWindow(WidgetTester tester, Size size) {
      tester.view
        ..devicePixelRatio = 1
        ..physicalSize = size;
    }

    testWidgets('rebuilds private const widgets when a factor changes', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      setWindow(tester, const Size(412, 915));
      await tester.pumpWidget(
        const AdaptiveUnitsApp(designSize: _design, child: _Probe()),
      );
      expect(find.text((100 * 412 / 375).toStringAsFixed(1)), findsOneWidget);

      setWindow(tester, const Size(360, 800));
      await tester.pump();
      expect(find.text((100 * 360 / 375).toStringAsFixed(1)), findsOneWidget);
    });

    testWidgets('resizing non-compact windows rebuilds nothing extra', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      setWindow(tester, const Size(900, 1200));
      await tester.pumpWidget(
        const AdaptiveUnitsApp(designSize: _design, child: _Probe()),
      );
      expect(_probeBuilds, 1);
      expect(find.text('100.0'), findsOneWidget);

      setWindow(tester, const Size(1100, 1300));
      await tester.pump();
      expect(_probeBuilds, 1, reason: 'factors stayed 1');

      setWindow(tester, const Size(412, 915));
      await tester.pump();
      expect(_probeBuilds, 2);
      expect(find.text((100 * 412 / 375).toStringAsFixed(1)), findsOneWidget);
    });

    testWidgets('reads a MediaQuery above it, and ignores keyboard insets', (
      tester,
    ) async {
      var appBuilds = 0;
      final init = AdaptiveUnitsApp(
        designSize: _design,
        minTextAdapt: true,
        builder: (context, child) {
          appBuilds++;
          return child!;
        },
        child: const _Probe(),
      );
      Widget app(EdgeInsets viewInsets) => MediaQuery(
            data: MediaQueryData(
              size: const Size(412, 915),
              viewInsets: viewInsets,
            ),
            child: init,
          );

      await tester.pumpWidget(app(EdgeInsets.zero));
      expect(appBuilds, 1);
      expect(AdaptiveUnits().scaleText, closeTo(412 / 375, 1e-9));

      await tester.pumpWidget(app(const EdgeInsets.only(bottom: 300)));
      expect(appBuilds, 1, reason: 'the keyboard does not resize the design');
    });

    testWidgets('builder receives child', (tester) async {
      await tester.pumpWidget(
        AdaptiveUnitsApp(
          builder: (context, child) => Directionality(
            textDirection: TextDirection.ltr,
            child: child!,
          ),
          child: const Text('child'),
        ),
      );
      expect(find.text('child'), findsOneWidget);
    });

    testWidgets('anyScreen works on portrait, landscape, foldables & tablets',
        (tester) async {
      addTearDown(tester.view.reset);

      // 1. Portrait phone (412x915)
      setWindow(tester, const Size(412, 915));
      await tester.pumpWidget(
        const AdaptiveUnitsApp.anyScreen(
          designSize: _design,
          child: _Probe(),
        ),
      );
      expect(AdaptiveUnits().scales, isTrue);
      expect(AdaptiveUnits().scaleWidth, closeTo(412 / 375, 1e-9));

      // 2. Landscape phone (844x390): designSize swaps to 812x375
      setWindow(tester, const Size(844, 390));
      await tester.pump();
      expect(AdaptiveUnits().scales, isTrue);
      expect(AdaptiveUnits().scaleWidth, closeTo(844 / 812, 1e-9));
      expect(AdaptiveUnits().scaleHeight, closeTo(390 / 375, 1e-9));

      // 3. Large tablet (1280x800): clamped to maxScale (1.25)
      setWindow(tester, const Size(1280, 800));
      await tester.pump();
      expect(AdaptiveUnits().scales, isTrue);
      expect(AdaptiveUnits().scaleWidth, 1.25);
      expect(AdaptiveUnits().scaleHeight, 1.25);
      expect(AdaptiveUnits().scaleText, 1.25);

      // 4. Very small window (240x500): clamped to minScale (0.85)
      setWindow(tester, const Size(240, 500));
      await tester.pump();
      expect(AdaptiveUnits().scaleWidth, 0.85);
      expect(AdaptiveUnits().scaleHeight, 0.85);
    });

    testWidgets('AdaptivePane & AdaptiveBuilder scope to container width',
        (tester) async {
      addTearDown(tester.view.reset);
      setWindow(tester, const Size(1000, 800));

      double? paneW;
      bool? windowCompact;
      bool? paneCompact;

      await tester.pumpWidget(
        AdaptiveUnitsApp(
          designSize: _design,
          builder: (context, _) => AdaptiveBuilder(
            builder: (ctx, metrics) {
              windowCompact = metrics.isCompact;
              return Center(
                child: SizedBox(
                  width: 300,
                  height: 600,
                  child: AdaptivePane(
                    builder: (paneContext, _) {
                      paneW = paneContext.w(100);
                      paneCompact = paneContext.adaptive.isCompact;
                      return const SizedBox.shrink();
                    },
                  ),
                ),
              );
            },
          ),
        ),
      );

      expect(windowCompact, isFalse);
      expect(paneCompact, isTrue);
      expect(AdaptiveUnits().scaleWidth, 1.0);
      expect(paneW, closeTo(100 * 300 / 375, 1e-9));
    });

    testWidgets(
        'context.responsive, AdaptiveRowColumn & AdaptiveMaxWidth adapt by breakpoint',
        (tester) async {
      addTearDown(tester.view.reset);

      int? cols;
      Widget buildTree() => AdaptiveUnitsApp.anyScreen(
            designSize: _design,
            builder: (context, _) => Directionality(
              textDirection: TextDirection.ltr,
              child: Builder(
                builder: (ctx) {
                  cols = ctx.responsive(compact: 1, medium: 2, expanded: 4);
                  return const AdaptiveMaxWidth(
                    maxWidth: 840,
                    child: AdaptiveRowColumn(
                      spacing: 12,
                      children: [Text('A'), Text('B')],
                    ),
                  );
                },
              ),
            ),
          );

      // Compact (375dp) -> Column + 1 column
      setWindow(tester, const Size(375, 812));
      await tester.pumpWidget(buildTree());
      expect(cols, 1);
      expect(find.byType(Column), findsOneWidget);
      expect(find.byType(Row), findsNothing);

      // Medium (700dp) -> Row + 2 columns
      setWindow(tester, const Size(700, 900));
      await tester.pump();
      expect(cols, 2);
      expect(find.byType(Row), findsOneWidget);
      expect(find.byType(Column), findsNothing);

      // Expanded (1000dp) -> Row + 4 columns, constrained to maxWidth 840
      setWindow(tester, const Size(1000, 800));
      await tester.pump();
      expect(cols, 4);
      final rowBox = tester.renderObject<RenderBox>(find.byType(Row));
      expect(rowBox.constraints.maxWidth, 840);
    });
  });
}

