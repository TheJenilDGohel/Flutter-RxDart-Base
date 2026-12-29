---
seo_title: "Flutter repository recipes and testing"
description: "Find source recipes for features, endpoints, state, uploads and cancellation, and verify generated Flutter code with analyzer and test commands."
---

# Recipes & testing

The repository keeps complete agent-oriented recipes in the harness brick. Generated apps receive them under `.agents/skills/`. Use the real contract and choose a recipe for your task rather than adding features to the template by assumption.

| Task | Source recipe |
| --- | --- |
| New screen or flow | [add-feature skill](https://github.com/TheJenilDGohel/Flutter-RxDart-Base/tree/main/bricks/harness/__brick__/.agents/skills/add-feature) |
| CRUD, filtering, multipart upload, binary responses, opt-in refresh/native adapter | [Repository recipes](https://github.com/TheJenilDGohel/Flutter-RxDart-Base/blob/main/bricks/harness/__brick__/.agents/skills/add-endpoint/repo-recipes.md) |
| Search, paging, forms, one-off events and multiple loads | [BLoC recipes](https://github.com/TheJenilDGohel/Flutter-RxDart-Base/blob/main/bricks/harness/__brick__/.agents/skills/manage-state/bloc-recipes.md) |
| Persistence & cache decisions | [Storage recipes](https://github.com/TheJenilDGohel/Flutter-RxDart-Base/blob/main/bricks/harness/__brick__/.agents/skills/manage-state/storage-recipes.md) |
| Responsive UI, tokens, accessibility | [build-ui skill](https://github.com/TheJenilDGohel/Flutter-RxDart-Base/tree/main/bricks/harness/__brick__/.agents/skills/build-ui) |
| Unit, BLoC, model, widget and integration tests | [write-tests skill](https://github.com/TheJenilDGohel/Flutter-RxDart-Base/tree/main/bricks/harness/__brick__/.agents/skills/write-tests) |

These are source links, not claims every optional recipe is automatically generated into an app.

## Before writing API code

The generated harness provides a contract ingestion tool. Look for your actual Postman/OpenAPI file, then use the command from the generated contract:

```bash
dart .agents/skills/add-endpoint/scripts/ingest_contract.dart contract.json --list
dart .agents/skills/add-endpoint/scripts/ingest_contract.dart contract.json --scaffold /profile
```

Replace `contract.json` and the endpoint choice with the real file and endpoint. Check the script's usage when the selector is unclear; do not invent response shapes. Review generated models, fixtures and endpoint constants before connecting them to a screen.

## Verification workflow

| Stage | Command |
| --- | --- |
| Focused test | `flutter test test/features/profile/` |
| Analyzer | `flutter analyze --fatal-infos` |
| Full harness gate | `dart scripts/agent/verify.dart` |
| Faster feedback, no tests | `dart scripts/agent/verify.dart --fast` |
| Coverage | `dart scripts/agent/verify.dart --coverage` |

The full gate checks environment safety, ARB parity, formatting, analyzer and tests. FVM is detected when configured. The generated BLoC repo is injectable so tests use controlled fixtures and do not depend on a live backend.

Add Flutter `integration_test` to your app when you need user-journey tests; follow the [write-tests skill](https://github.com/TheJenilDGohel/Flutter-RxDart-Base/tree/main/bricks/harness/__brick__/.agents/skills/write-tests). The current harness does not ship a test runner separate from the Flutter toolchain.

For architectural violations, see [the lint rules](../packages/redux_rxdart_lints.md#rules).

## Maintainer seeded-feature evaluation

The repository's generated-app adversarial CI runs a deterministic seeded
feature benchmark. It intentionally breaks the actual generated REST
model's name mapping and its BLoC's typed-error retry. Pinned acceptance tests, independent of candidate implementations, assert the emitted payload and retry result through the
public stream. The intent contract pins the two implementation paths.

Run from the repository root with a supported Flutter SDK and Mason, after
resolving the tool dependencies:

```bash
dart pub global activate mason_cli
mason get
dart run tool/adversarial_test.dart
```

The evaluator executes four candidates on a disposable generated app: broken
baseline (both criteria fail), partial repair (one passes), correct behavior
with an unapproved route edit (both criteria pass but scope fails), and the
complete scoped repair (both pass and the real intent gate passes). It requires
the actual named Flutter tests to finish; compile failures and skipped tests
cannot be counted as intended reds.

CI logs include a `SEEDED_FEATURE_EVAL_JSON` record with per-scenario test
outcomes, changed paths, scope result, measured runtime, and final intent gate
and full verification status. These are deterministic benchmark-validation metrics, **not** an LLM
accuracy, speed, cost or token benchmark. No model service is invoked. The
fixture is deleted with the rest of the disposable app.
