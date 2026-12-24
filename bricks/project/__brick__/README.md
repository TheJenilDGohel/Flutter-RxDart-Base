# {{project_name.titleCase()}}

Generated with the **Flutter RxDart Base** architecture: Redux for session persistence, one RxDart BLoC per screen, Dio for networking, and custom analyzer lints.

---

## Day 1 Setup

```bash
# 1. Configure your environment (never commit .env — keep .env.example updated)
#    Edit .env and set BASE_URL to your API host.

# 2. Install dependencies & generate localizations
flutter pub get
flutter gen-l10n

# 3. Verify everything is green
dart scripts/agent/verify.dart

# 4. Run the app
flutter run
```

> **Note:** On projects using FVM (`.fvm/` or `.fvmrc`), `verify.dart` detects it automatically.

---

## Everyday Workflow

### With an AI coding agent
`AGENTS.md` is the **single source of truth** for architecture and rules. `.agents/skills/` loads task recipes on demand — no extra setup needed. Just ask:
- *"Add a profile screen for `GET /me`; the Postman collection is in `docs/`."*
- *"Add a widget test for the empty state on Orders."*
- *"Fix the failing test in `test/features/orders/`."*

Add your own team conventions and backend quirks under **`AGENTS.md` → §6 Project-Specific Rules**.

Want only your editor's dotfiles? Re-run anytime:
```bash
mason make harness --ai_tool universal   # AGENTS.md + .agents/skills + verify.dart only
mason make harness --ai_tool claude      # universal + .claude/ + CLAUDE.md + .mcp.json
mason make harness --ai_tool cursor      # universal + .cursor/
mason make harness --ai_tool all         # keep everything
```

### Without AI (manual CLI)
```bash
mason make bloc --feature_name profile   # BLoC, repo, model, page, widget + 7 tests
# Add the route in lib/utils/router/routes.dart and lib/utils/router/app_router.dart
dart scripts/agent/verify.dart           # env guard, l10n parity, format, analyze, tests
```

---

## Quality Gate & Testing

| Command | What it runs |
|---|---|
| `dart scripts/agent/verify.dart` | Env safety (`.env` untracked) → ARB l10n parity → `dart format` → `flutter analyze --fatal-infos` → `flutter test` |
| `dart scripts/agent/verify.dart --fast` | Same, skipping tests (fast check while iterating) |
| `dart scripts/agent/verify.dart --coverage` | Runs tests with `--coverage` and prints total line coverage |
| `flutter test test/features/<name>/` | Tests for one feature |

GitHub Actions CI is pre-configured in `.github/workflows/ci.yml` and runs the same quality gate on every push and pull request.

---

## Project Layout

```text
lib/
├── features/     # One folder per screen (bloc/, repo/, model/, widgets/, *_page.dart)
├── l10n/         # app_en.arb & app_hi.arb (run `flutter gen-l10n` after editing)
├── networking/   # Dio client, 4 interceptors, sealed ApiException / ApiResponse
├── redux/        # Global session ONLY (authToken, userData, locale)
├── resources/    # Design tokens (ResColors, AppTypography, breakpoints)
├── services/     # Cross-screen reactive services
├── utils/        # Router (go_router), UI primitives, helpers
└── main.dart     # App entry point (AdaptiveUnitsApp)
```

### Accessibility regression tests

Run `flutter test test/a11y_test.dart` in the generated REST app to exercise
accessible component configuration, mobile/tablet layouts at 200% text scaling,
password reveal/hide semantics, Hindi label translations and intentionally failing
guideline fixtures. These are focused regression tests, not whole-app WCAG
certification. The contrast fixture uses an explicit dark background and white
foreground, not the default palette. The component fixture uses a supported
non-shader InkRipple splash because the current harness omits test assets;
asset-inclusive verifier coverage remains a separate follow-up. The actual
button tap, contrast and semantics assertions remain active. An independent
Hindi showcase run exposed
a missing MaterialLocalizations delegate; whole-screen Hindi accessibility is
not verified here.
