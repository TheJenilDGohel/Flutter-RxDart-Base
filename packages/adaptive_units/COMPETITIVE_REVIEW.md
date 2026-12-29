# Adaptive units market and regression review

Reviewed public package documentation and the current package source. The goal
is responsive sizing and layout primitives, not a Material app framework.

| Package | Public capabilities reviewed | Decision |
|---|---|---|
| [flutter_screenutil](https://pub.dev/packages/flutter_screenutil) | Artboard units, orientation/scale control, selected widget rebuilds | Keep numeric migration API; use independent contexts and targeted rebuild option; verify accessibility and clamp switching. |
| [flutter_screenutil_plus](https://pub.dev/packages/flutter_screenutil_plus) | Nested LayoutScope, breakpoints, size classes, autoRebuild, adaptive grid | Match core container inheritance, reusable values, custom width bands, height classes, and grid via widgets-only primitives; no Material dependency. |
| [responsive_framework](https://pub.dev/packages/responsive_framework) | Responsive breakpoints, adaptive row/column and scaled box layouts | Existing row/column and max-width wrappers remain; custom thresholds make them useful beyond default M3 bands. |
| [sizer](https://pub.dev/packages/sizer) | Device/orientation and percentage sizing, safe-area sizing conventions | Keep existing fraction semantics and context-scoped orientation; don't reassign existing .sw/.sh meanings. Use Flutter SafeArea for insets. |
| [flutter_adaptive_scaffold](https://pub.dev/packages/flutter_adaptive_scaffold) | Navigation and slot-based adaptive shell | Leave navigation orchestration to application/Material libraries; preserve widgets-only focus. |

[Flutter's adaptive design guidance](https://docs.flutter.dev/ui/adaptive-responsive)
motivates measuring actual local constraints and leaving usable navigation,
input, and display-feature decisions to the app. This package does not claim
automatic hinge obstruction handling or replace native accessibility support.

Regression priorities: policy switches (including null clamping), nested and
sibling scopes, independent roots, unbounded axes, custom threshold boundaries,
small grid widths, context-only rebuilds, previous const-widget behavior, keyboard
and OS text scaling. Concurrent roots cannot share context-free numeric values:
the single legacy global remains for compatibility; independent roots use
`legacyGlobal: false` and context APIs.

Dart 4: do not change the upper SDK constraint or claim compatibility before an
official compatible Flutter/Dart 4 toolchain is released and tested. This
proposal uses existing Dart 3 language features, no deprecated JS interop and
no new runtime dependencies.

The consumer SDK floor remains Flutter 3.16 / Dart 3.2. The development-only
`flutter_lints` range permits 4.x on Dart 3.2 and 6.x on modern toolchains;
[official lint versions](https://pub.dev/packages/flutter_lints/versions) document
those SDK floors. The separate package-only CI workflow copies library, tests,
analysis settings and manifest without the newer design-system demo. It tests
Flutter 3.16.0 directly, while normal CI tests 3.47.8 and 3.50.0 including the
example analysis and publish dry-run. The dedicated workflow also runs the actual
example widget journey and compiles a web release on Flutter 3.50.0, without
deploying it. The existing golden fixture previously used lower-case filenames and failed
on Linux. The SDK asset listing confirmed the official capitalized Roboto and
MaterialIcons filenames; the fixture now loads those names with a lowercase
fallback and fails explicitly if no material fonts directory exists. The controlled pinned pre-change Linux render proved 21 of 24 actual images
byte-identical; only the three reviewed grid screens changed. Store a separate
canonical Linux/Flutter 3.50.0 set from the exact reviewed candidate artifact,
leaving all legacy goldens unchanged. The CI gate pins Ubuntu 26.04, Flutter
and engine revisions, resolved dependency graph and PNG SHA-256 values, then
compares all 24 golden pixels without tolerance. See
[canonical provenance](example/test/golden/goldens/linux-flutter-3.50.0/README.md).
The prerelease candidate passed the [minimum SDK, canonical golden and example gates](https://github.com/TheJenilDGohel/Flutter-RxDart-Base/actions/runs/51507995724)
and [normal package CI](https://github.com/TheJenilDGohel/Flutter-RxDart-Base/actions/runs/51507995715)
at commit `a56055fc6e97e12e72b18508a9e13c95575042d6`. These are historical
candidate results, not a substitute for fresh checks on the release commit.
