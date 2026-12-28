# GraphQL-first Flutter RxDart Base

Use this contract for this generated application only.

## State ownership

- Redux is only global session token, profile and locale. Commit session atomically with SetSessionAction; LogoutAction clears both token and profile.
- One per-screen RxDart BLoC owns transient state. Expose plain Stream getters, close subjects and cancel requests in dispose, never put RxDart subjects in widgets.
- The screen owns its BLoC lifecycle. Use declarative streams, no setState for feature state. Recreate session-scoped screens on account switch.
- Shared non-session reactive data belongs to a domain service, not Redux.

## GraphQL boundary

- Every API operation goes through the injected GraphqlClient in lib/networking. Use one fixed HTTPS endpoint. Operations define named documents, separately bound variables, and typed decoders against the actual backend schema.
- Repository is transport only; call the client using an operation and return the typed result. Define decoding in the operation/model layer, not the repo or UI.
- Read current session token per protected operation. Public auth mutations explicitly opt out; never include old Bearer tokens or log secrets. No direct endpoint calls in UI or BLoCs.
- Handle all categorical GraphqlFailure values through localized safe copy. Reject partial data with errors by default; don't display raw server messages.
- Newest reads win; cancel stale reads. Mutations are single-flight with no automatic retry, including auth. Cancellation cannot reverse a committed mutation.
- The sample schema is illustrative; verify the actual backend contract and permissions before modifying operation documents.

## UI & layout

App-level composition of independent features belongs in lib/app (e.g. showcase_home_page.dart). Feature screens must not import other features directly; retain their owning BLoCs and repositories.

Use centralized go_router routes, resources/design tokens, adaptive units and AppScaffold. Use public responsive widgets, immutable models and typed state. Match the existing analyzer rules. The original network-specific generator is not compatible with this project.

**Accessibility is a UI acceptance contract, not a new analyzer lint.** Use native Material controls first; preserve their built-in semantics, focus and disabled behavior. Every distinct action has a localized accessible name, correct role/state and a separately reachable action; icon-only controls require a tooltip or meaningful semantic label. Do not merge a toggle with an independently actionable help/link, or nest interactive controls inside a single-action card/button. MergeSemantics is only for pieces of one logical action. ExcludeSemantics is only for decorative or explicitly represented duplicate content, never an option to silence a real control. Keep visual label and accessible field name associated, retain the button name while busy, expose purposeful loading/error status, preserve keyboard traversal and verify at phone/tablet size and enlarged text. Test real semantics node IDs, role/state/labels and semantic action dispatch; include a merged/disabled negative control. Native TalkBack/VoiceOver and keyboard checks still matter; widget tests are not certification.

## Quality gate

Run dart scripts/agent/verify.dart from the app root before handoff. Add operation/transport, BLoC and widget tests, including `flutter test test/semantics_regression_test.dart` for shared controls. Tests use local adapters, never send credentials or mutations to a real service.
