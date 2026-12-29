import 'package:adaptive_units/adaptive_units.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _window(Size size, Widget child) => MediaQuery(
      data: MediaQueryData(size: size),
      child: Directionality(textDirection: TextDirection.ltr, child: child),
    );

class _StaticProbe extends StatelessWidget {
  const _StaticProbe(this.onBuild);
  final VoidCallback onBuild;

  @override
  Widget build(BuildContext context) {
    onBuild();
    return const SizedBox.shrink();
  }
}

void main() {
  setUp(AdaptiveUnits.reset);

  test('legacy patch configure keeps options; replace clears old clamps', () {
    const data = MediaQueryData(size: Size(200, 400));
    AdaptiveUnits.configure(
      data: data,
      designSize: const Size(400, 800),
      minScale: 0.85,
      maxScale: 1.25,
    );
    expect(AdaptiveUnits().scaleWidth, 0.85);
    AdaptiveUnits.configure(data: data);
    expect(AdaptiveUnits().scaleWidth, 0.85);
    AdaptiveUnits.configure(
      data: data,
      designSize: const Size(400, 800),
      replacePolicy: true,
    );
    expect(AdaptiveUnits().scaleWidth, 0.5);
    expect(AdaptiveUnits().minScale, isNull);
    expect(AdaptiveUnits().maxScale, isNull);
  });

  test('invalid configuration does not poison the legacy singleton', () {
    const data = MediaQueryData(size: Size(200, 400));
    AdaptiveUnits.configure(data: data, designSize: const Size(400, 800));
    expect(
      () => AdaptiveUnits.configure(data: data, designSize: Size.zero),
      throwsArgumentError,
    );
    expect(AdaptiveUnits().scaleWidth, 0.5);
    expect(
      () => const AdaptiveScalePolicy(minScale: 2, maxScale: 1)
          .metrics(const Size(300, 500)),
      throwsArgumentError,
    );
  });

  test('custom thresholds and reusable values are boundary precise', () {
    const bands = AdaptiveBreakpoints(
      medium: 400,
      expanded: 700,
      large: 1000,
      extraLarge: 1300,
    );
    const values = AdaptiveValues(compact: 'one', expanded: 'three');
    expect(bands.resolve(399.9), AdaptiveBreakpoint.compact);
    expect(bands.resolve(400), AdaptiveBreakpoint.medium);
    expect(bands.resolve(700), AdaptiveBreakpoint.expanded);
    expect(bands.resolve(1000), AdaptiveBreakpoint.large);
    expect(bands.resolve(1300), AdaptiveBreakpoint.extraLarge);
    expect(values.resolve(AdaptiveBreakpoint.medium), 'one');
    expect(values.resolve(AdaptiveBreakpoint.extraLarge), 'three');
    final metrics = const AdaptiveScalePolicy(breakpoints: bands)
        .metrics(const Size(450, 479));
    expect(metrics.breakpoint, AdaptiveBreakpoint.medium);
    expect(metrics.heightClass, AdaptiveHeightClass.compact);
    expect(AdaptiveHeightClass.fromHeight(480), AdaptiveHeightClass.medium);
    expect(AdaptiveHeightClass.fromHeight(900), AdaptiveHeightClass.expanded);
  });

  testWidgets('switch root between anyScreen and compact without stale clamps',
      (tester) async {
    const size = Size(200, 400);
    const design = Size(400, 800);
    await tester.pumpWidget(_window(
      size,
      const AdaptiveUnitsApp.anyScreen(
        designSize: design,
        child: SizedBox.shrink(),
      ),
    ));
    expect(AdaptiveUnits().scaleWidth, 0.85);
    await tester.pumpWidget(_window(
      size,
      const AdaptiveUnitsApp(
        designSize: design,
        child: SizedBox.shrink(),
      ),
    ));
    expect(AdaptiveUnits().scaleWidth, 0.5);
    expect(AdaptiveUnits().minScale, isNull);
  });

  testWidgets('builder is scoped and independent roots preserve legacy global',
      (tester) async {
    late AdaptiveMetrics outer;
    late AdaptiveMetrics inner;
    late AdaptiveMetrics after;
    await tester.pumpWidget(_window(
      const Size(400, 800),
      AdaptiveUnitsApp(
        designSize: const Size(400, 800),
        builder: (context, child) {
          outer = context.adaptive;
          return Column(
            children: [
              AdaptiveUnitsApp(
                legacyGlobal: false,
                designSize: const Size(800, 800),
                builder: (innerContext, child) {
                  inner = innerContext.adaptive;
                  return const SizedBox.shrink();
                },
              ),
              Builder(builder: (context) {
                after = context.adaptive;
                return const SizedBox.shrink();
              }),
            ],
          );
        },
      ),
    ));
    expect(outer.scaleWidth, 1);
    expect(inner.scaleWidth, 0.5);
    expect(after.scaleWidth, 1);
    expect(AdaptiveUnits().scaleWidth, 1);
  });

  testWidgets('nested pane inherits nearest policy and unbounded height',
      (tester) async {
    late AdaptiveMetrics first;
    late AdaptiveMetrics nested;
    late AdaptiveMetrics sibling;
    await tester.pumpWidget(_window(
      const Size(800, 600),
      AdaptiveUnitsApp(
        designSize: const Size(400, 400),
        child: Row(
          children: [
            SizedBox(
              width: 300,
              height: 200,
              child: AdaptivePane(
                designSize: const Size(600, 400),
                minScale: 0.7,
                breakpoints: const AdaptiveBreakpoints(
                  medium: 200,
                  expanded: 400,
                  large: 600,
                  extraLarge: 800,
                ),
                builder: (context, child) {
                  first = context.adaptive;
                  return Column(
                    children: [
                      SizedBox(
                        width: 120,
                        child: AdaptivePane(
                          clearMinScale: true,
                          builder: (context, child) {
                            nested = context.adaptive;
                            return const SizedBox.shrink();
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            SizedBox(
              width: 200,
              height: 150,
              child: AdaptivePane(builder: (context, child) {
                sibling = context.adaptive;
                return const SizedBox.shrink();
              }),
            ),
          ],
        ),
      ),
    ));
    expect(first.scaleWidth, 0.7);
    expect(first.breakpoint, AdaptiveBreakpoint.medium);
    expect(nested.screenSize, const Size(120, 200));
    expect(nested.scaleWidth, 0.2);
    expect(nested.scaleHeight, 0.5);
    expect(nested.breakpoints.medium, 200);
    expect(sibling.scaleWidth, 0.5);
    expect(sibling.breakpoints.medium, 600);
  });

  testWidgets('autoRebuild false only notifies inherited dependencies',
      (tester) async {
    var staticBuilds = 0;
    final staticProbe = _StaticProbe(() => staticBuilds++);
    late double scaled;
    final app = AdaptiveUnitsApp(
      autoRebuild: false,
      designSize: const Size(400, 800),
      child: Column(
        children: [
          staticProbe,
          Builder(builder: (context) {
            scaled = context.w(100);
            return const SizedBox.shrink();
          }),
        ],
      ),
    );
    await tester.pumpWidget(_window(const Size(400, 800), app));
    expect(staticBuilds, 1);
    expect(scaled, 100);
    await tester.pumpWidget(_window(const Size(200, 400), app));
    expect(staticBuilds, 1);
    expect(scaled, 50);
  });

  testWidgets('grid uses parent width, supports narrow widths and keeps order',
      (tester) async {
    final tiles = List.generate(
      3,
      (index) => SizedBox(key: ValueKey(index), height: 30),
    );
    Widget grid(double width) => _window(
          const Size(1200, 800),
          AdaptiveUnitsApp(
            child: Center(
              child: SizedBox(
                width: width,
                child: AdaptiveWrapGrid(
                  columns: const AdaptiveValues(compact: 2, medium: 4),
                  spacing: 12,
                  minItemWidth: 100,
                  children: tiles,
                ),
              ),
            ),
          ),
        );
    await tester.pumpWidget(grid(300));
    expect(tester.getSize(find.byKey(const ValueKey(0))).width, 144);
    expect(
      tester.getTopLeft(find.byKey(const ValueKey(0))).dy,
      tester.getTopLeft(find.byKey(const ValueKey(1))).dy,
    );
    expect(
      tester.getTopLeft(find.byKey(const ValueKey(2))).dy,
      greaterThan(tester.getTopLeft(find.byKey(const ValueKey(1))).dy),
    );
    await tester.pumpWidget(grid(6));
    expect(tester.getSize(find.byKey(const ValueKey(0))).width, 6);
    expect(tester.takeException(), isNull);
  });
}
