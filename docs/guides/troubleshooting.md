---
seo_title: "Troubleshoot Flutter RxDart Base and Mason"
description: "Diagnose Mason CLI setup, SDK and dependency resolution, scaffold generation, routing, networking and analyzer failures using the actual project checks."
---

# Troubleshooting

Start with the error that actually appeared. Do not bypass analyzer checks to make an unfinished scaffold look green.

| Symptom | Check |
| --- | --- |
| `mason: command not found` | Activate Mason CLI; put Dart's global executable directory on PATH |
| `mason make project` cannot resolve dependencies | Confirm Flutter/Dart floors and Git access; read the hook's failed command and output |
| `mason make bloc` fails app-name lookup | Run it in a Flutter app root containing `pubspec.yaml` |
| Harness folder missing | Register the harness brick and run it separately with your actual project variables |
| First screen always opens showcase | Add your feature's path constant and `GoRoute` in the router |
| API call fails on new feature | The generated endpoint is a placeholder; set `BASE_URL` and align with the backend contract |
| Analyzer passes but no golden-rule diagnostics | Check SDK and plugin resolution, top-level `plugins:` config, and restart analysis server |
| Unauthorized request signs out | Expected default error mapping on a held token; refresh is not installed by default |
| `verify.dart` fails formatting | Run `dart format lib test`, inspect the changes, then re-run the gate |
| Localization parity fails | Keep the same translation keys in generated ARB files |
| `upgrade.dart` or `wire_route.dart` not found | This source tree does not ship them; [manual route and upgrade guidance](../compatibility.md) |

## Recover from a failed project hook

Generated files are kept when the hook stops. Read the exact error; after resolving it, re-run the indicated command rather than re-running the entire project brick over a partially changed app.

```bash
flutter pub get
flutter gen-l10n
flutter analyze --fatal-infos
```

Android and iOS identifiers are configured only when the corresponding project directory exists. Inspect the generated application and check its identifiers before shipping.

## Still stuck?

When filing a [GitHub issue](https://github.com/TheJenilDGohel/Flutter-RxDart-Base/issues), include Flutter/Dart and Mason versions, the brick version, the exact failing command, a minimal reproduction and sanitized output. Do not share tokens, signing keys or private environment values.
