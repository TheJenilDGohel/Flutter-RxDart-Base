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
