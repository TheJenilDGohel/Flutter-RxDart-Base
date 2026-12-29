# Contributing to Flutter RxDart Base

Welcome! Documentation, reproducible bugs and focused tests are valuable contributions. The project has two independent Flutter generators, REST and GraphQL. Please work on the matching one.

## Start here

1. Search [issues](https://github.com/TheJenilDGohel/Flutter-RxDart-Base/issues) and [pull requests](https://github.com/TheJenilDGohel/Flutter-RxDart-Base/pulls) before starting.
2. Look for an unassigned [good first issue](https://github.com/TheJenilDGohel/Flutter-RxDart-Base/issues?q=is%3Aissue+is%3Aopen+label%3A%22good+first+issue%22) or [help wanted](https://github.com/TheJenilDGohel/Flutter-RxDart-Base/issues?q=is%3Aissue+is%3Aopen+label%3A%22help+wanted%22). If neither is suitable, propose a scoped change. Comment with your approach and wait for coordination before doing a larger change. One task at a time, and let us know if you stop working on it.
3. Fork and clone the repository, create a descriptive branch off current main, and keep changes focused.
4. Run the matching checks below, open a PR and fill its checklist. Questions and draft PRs are welcome.

## Choose the right source

| Area | Location |
| --- | --- |
| REST project, screen and agent templates | [bricks/project](bricks/project/), [bricks/bloc](bricks/bloc/), [bricks/harness](bricks/harness/) |
| Independent GraphQL generator | [bricks/graphql](bricks/graphql/) |
| Packages | [snap_logger](packages/snap_logger/), [adaptive_units](packages/adaptive_units/), [redux_rxdart_lints](packages/redux_rxdart_lints/) |
| Documentation and smoke tools | [docs](docs/), [tool](tool/) |

Read [maintainer rules](docs/contributing.md) and the [architecture](docs/architecture.md) for versioning, dependency boundaries and compatibility. Do not edit generated app output and assume the brick is fixed; change the source template.

## Local checks

Use the repository-supported Flutter 3.47.8 (minimum) or 3.50.0 (CI), and install Mason CLI for template work.

```sh
flutter --version
dart pub global activate mason_cli
(cd tool && dart pub get)
```

For docs, run `dart run tool/docs_check.dart` and the documented strict MkDocs build. For changed templates, run `dart run tool/smoke.dart` or `dart run tool/graphql_smoke.dart` as appropriate. For Snap Logger or Adaptive Units, run in the affected package:

```sh
flutter pub get
dart format --output=none --set-exit-if-changed lib test
flutter analyze --fatal-infos
flutter test
```

The analyzer plugin has its own checks in [CI](.github/workflows/ci.yml). Use synthetic fixtures and local adapters; no real credentials, private payloads or production requests. Never weaken existing gates to make a PR pass. For generated-output changes, follow the documented version and changelog requirements; do not publish packages as part of a contribution.

## PR and review

Describe the behavior before and after, attach exact commands/results or mark unrun checks honestly, and link the issue if there is one. For changes to lints, include valid and invalid fixtures; for UI, test semantics, interaction and responsive layout. For Snap Logger, preserve transport behavior and redact fixtures. Keep review comments constructive and respect contributor time.

Do not post sensitive vulnerabilities, secrets or full production logs in issues. If a security concern cannot be safely discussed in public, contact the maintainer privately first. Contributions are governed by the repository's [MIT license](LICENSE). No program affiliation, reward or review-time guarantee is implied.
