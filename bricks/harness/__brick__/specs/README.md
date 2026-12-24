# Feature Specs (`specs/`)

Short, Git-tracked task contracts so AI agents know **what is pending**, **what is in scope**, and **what done looks like** — without stale memory files.

## Template (`specs/<feature>.md`)

```markdown
# <Feature Name>
- **Endpoint / Contract**: `GET /...` (or Postman/OpenAPI link)
- **BLoC / State**: streams & actions needed
- **UI**: route `/...`, states (loading, empty, error, data)
- **Acceptance Criteria**:
  - [ ] AC1: ...
  - [ ] AC2: ...
```

Delete or archive completed specs once merged; Git history preserves them.

## Optional executable intent contract

For changes where wrong scope or green-but-wrong behavior matter, the reviewer
and implementer agree on a JSON file and acceptance tests **before** implementation.
Example `specs/profile.intent.json`:

```json
{
  "version": 1,
  "allow": ["lib/features/profile/", "lib/utils/router/routes.dart"],
  "deny": ["lib/features/profile/billing/"],
  "acceptance": [
    {"file": "test/features/profile/profile_test.dart", "name": "opens profile"}
  ]
}
```

Paths are exact relative paths or directory prefixes ending in a slash.
No wildcards; deny wins. The complete test name includes any group prefix.
The reviewer approves the contract and test sources in a baseline commit and
records its full SHA outside the implementer's control. Tests can be red before
implementation. Run:

```bash
dart scripts/agent/intent.dart --base APPROVED_SHA --contract specs/profile.intent.json
dart scripts/agent/verify.dart
```

The intent gate checks the baseline against committed, staged, unstaged, and
non-ignored untracked paths; it refuses modifications to the contract and its
acceptance test files. It runs the specified Flutter test files and requires
each named test to finish successfully, not merely a green process exit.
The optional `--scope-only` switch checks paths without running acceptance and
is **not completion evidence**. Do not amend the approved baseline or tests
without a new reviewer decision.

This is an engineering check, not a hostile-code sandbox or proof of human
intent. The reviewer must trust the baseline, test isolation/mocks/helpers,
the verifier itself, and the toolchain; ignored files and external state are
not covered by a Git path gate. A real automated policy should run a trusted
verifier in CI with the reviewer-pinned SHA.
