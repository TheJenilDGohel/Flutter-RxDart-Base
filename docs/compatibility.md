---
seo_title: "Flutter SDK compatibility and upgrade guide"
description: "Check supported Flutter and Dart versions, Mason brick and package releases, dependency sources and safe upgrade checks for the generated app."
---

# Compatibility & upgrades

The documentation describes the current source tree on `main`. Brick versions, package versions and SDK floors are different things.

## Supported SDKs

The generated project manifest declares Flutter `>=3.47.8` and Dart `>=3.13.7 <4.0.0`. CI covers Flutter 3.47.8 and 3.50.0, and `.fvmrc` pins Flutter 3.50.0 for workspace development. The documented minimum includes the Dart SDK TLS fix ([official advisory](https://github.com/dart-lang/sdk/security/advisories/GHSA-frr6-h895-5pxp)) and the Git-sourced analyzer plugin.

Do not infer that the standalone package SDK minimum is the generated app's minimum.

| Component | Repository version | Source / distribution |
| --- | --- | --- |
| `project` | 2.3.1 | Mason brick from Git |
| `bloc` | 1.3.1 | Mason brick from Git |
| `harness` | 3.4.1 | Mason brick from Git |
| `snap_logger` | 0.0.3 | [Published package](https://pub.dev/packages/snap_logger); template currently uses Git |
| `adaptive_units` | 0.0.1-beta.1 | Git dependency in template |
| `redux_rxdart_lints` | 0.7.0 | Analyzer plugin from Git/path; manifest is non-publishable in this checkout |

The package versions above are read from the checked-out manifests; a previously generated app may use older versions or a different commit resolved into its lockfile.

## Upgrade safely

Treat generation as scaffolding, not an application upgrade engine.

1. Commit or back up your app's current working changes.
2. Review relevant [brick changelogs](https://github.com/TheJenilDGohel/Flutter-RxDart-Base/tree/main/bricks) and [package changelogs](https://github.com/TheJenilDGohel/Flutter-RxDart-Base/tree/main/packages).
3. Create a throwaway Flutter app and scaffold the desired current brick there.
4. Compare source files and selectively adopt changes in your app's branch; preserve team-specific configuration, identifiers, routes and state.
5. Update dependencies deliberately, inspect the lockfile, and run analyzer and tests.

## Earlier harness releases

Old research and app templates may mention `wire_route.dart`, `upgrade.dart`, or a learning loop. The harness in this source tree currently ships `scripts/agent/verify.dart` and `scripts/agent/intent.dart` under that folder. Do not run an absent utility. Use [manual routing](bricks/bloc.md#wiring-the-route) and compare generated harness files on a scratch project.

For older SDKs, see the [lint plugin usage notes](packages/redux_rxdart_lints.md#usage). Changing plugin versions or SDK constraints is a separate task from generating a feature.
