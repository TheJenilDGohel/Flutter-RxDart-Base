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
