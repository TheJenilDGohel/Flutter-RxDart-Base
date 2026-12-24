# Canonical Linux / Flutter 3.50.0 example goldens

These 24 PNG files are exact, unmodified `*_testImage.png` renders from
the reviewed candidate in GitHub Actions run [51499677095](https://github.com/TheJenilDGohel/Flutter-RxDart-Base/actions/runs/51499677095),
head `e90692ca9fadc26e8d89c200ab0072149daa9f4f`, artifact
[17733705767](https://github.com/TheJenilDGohel/Flutter-RxDart-Base/actions/runs/51499677095/artifacts/17733705767).
The source ZIP SHA-256 was
`0c8f85b672360a80a7ca03c781a855468840186df475fc69701fc3d9711fa63e`.
The CI job used Ubuntu 26.04.1 LTS (runner label `ubuntu-26.04`,
image version `20261214.36.1`), x64, Flutter stable 3.50.0
(framework `ab2912035e160d9cad6306df307576da6128ebdb`, engine
`371f77202a73e8dff57a8b3bff75bca55c090aee`) and the SDK's Linux
`flutter_tester` renderer with official Material fonts. The Flutter release
pins the font archive at
`flutter_infra_release/flutter/fonts/3012db47f3130e62f7cc0beabff968a33cbec8d8/fonts.zip`.
`resolved_versions.json` records the exact resolved dependency graph from
that candidate job, excluding the example/application package and its local
adaptive_units dependency. `SHA256SUMS` records the exact approved PNGs.

## Controlled visual evidence

The same-run pre-change main control, pinned at
`d33948abd63b2840cd4a2cb41f5f2da0b1f37f8c` with only the SDK font filename
capitalization fixed, is artifact
[17733485264](https://github.com/TheJenilDGohel/Flutter-RxDart-Base/actions/runs/51499677095/artifacts/17733485264).
Both runs failed the old platform-specific PNG expectations on Linux. Comparing
their actual PNG bytes showed **21 of 24 screens identical** (zero pixel
differences). Only the intended grid example changed:

| Screen | Actual candidate vs pre-change pixel differences | Reviewed change |
| --- | ---: | --- |
| 375 × 812 compact | 4,477 / 304,500 (1.4703%) | Same one-column layout; clarified sizing copy |
| 768 × 1024 tablet | 4,651 / 786,432 (0.5914%) | Same two-column layout; clarified copy |
| 1280 × 800 desktop | 54,081 / 1,024,000 (5.2813%) | Three locally sized columns instead of cramped viewport-based four; full headings visible |

All six actual grid renders were inspected. No new visual clipping or
overflow was observed. The original 24 legacy PNG files in the parent folder
are unchanged. No blanket `--update-goldens` or tolerance change was used.

## Running the correct set

On Ubuntu 26.04 x64 with the exact pinned Flutter 3.50.0 engine and
dependency graph, run from the example directory:

```sh
flutter pub get
ADAPTIVE_UNITS_GOLDEN_SET=linux-flutter-3.50.0 flutter test --no-pub test/golden/golden_test.dart
```

Without the environment variable, the original developer golden workflow
and legacy paths remain unchanged. An unknown environment selector or
canonical selector on non-Linux fails clearly. The CI canonical gate checks
the SDK, dependency graph and PNG hashes; compares actual pixels without
tolerance; and retains diff artifacts on failure. Renderer, font, dependency,
or platform rendering drift must be investigated before any baseline change.
Use the manual workflow input `legacy_control` to reproduce the historic
pre-change Linux comparison without modifying either golden set.
