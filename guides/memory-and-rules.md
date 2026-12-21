# Project memory and path-specific rules

A checkout service and a web client share a repository. Both need the same
test policy, but only the service needs database transaction rules. Put each
instruction where a future maintainer can find and verify it.

## Choose where information belongs

| Information | Location | How to check it |
| --- | --- | --- |
| Shared commands and constraints | Root `CLAUDE.md` | Compare with build scripts |
| Service-only conventions | `.claude/rules/payments.md` | Load a matching service file |
| A personal preference | User instructions | Inspect `/memory` |
| A learned local observation | Auto memory, when enabled | Recheck against the repo |
| A required invariant | Tests or enforced tooling | Exercise a failing case |
| A secret | Secret manager | Inspect access policy outside the chat |

See [Anthropic's memory reference](https://code.claude.com/docs/en/memory)
for supported locations and settings.

## Keep the root small

A root file should help someone decide where to start and how to verify work.
Avoid copying the full service manual into every session.

```markdown
# Storefront

## Commands

- Run the web checks with `npm run test:web`.
- Run payment checks with `npm run test:payments`.

## Architecture

- Web routes live in apps/web.
- Payment writes go through services/payments.
- Shared request types live in packages/contracts.

## Guardrails

- Keep persisted amounts in minor currency units.
- Do not run a migration against a shared database.
```

Check each command against your own scripts. These names belong to the example.

## Scope one rule to a service

Copy [the payments rule](../examples/payments-rule.md) into
`.claude/rules/payments.md`. Its frontmatter selects the service files.
Rules without a path filter apply more broadly.

```yaml
---
paths:
  - "services/payments/**/*.ts"
---
```

The body should explain a decision. For example, a second request with the
same idempotency key must return the original receipt without charging again.
A regression test should count payment attempts and compare receipt IDs.

### Verify the scope

1. Start a fresh session at the repository root.
2. Inspect `/memory` for the instructions available in this workspace.
3. Open a matching payment handler and ask which retry invariant applies.
4. In a separate fresh session inspect a web component alone.
5. If both sessions load the rule, check for an unscoped copy, an import in
   the root file or overlapping patterns.

A model repeating the rule only demonstrates awareness. Verify enforcement
with a test that deliberately submits the same key twice.

## Review automatic memory

Use `/memory` to check whether auto memory is enabled and inspect saved notes.
Treat learned observations as local hints. Never assume a teammate or CI runner
has the same notes.

### Example of a stale observation

A previous session learned that tests need a database on port 5433. A newer
test harness chooses an ephemeral port. If a fresh run fails, inspect the
current fixture before hardcoding the old value.

1. Confirm the port selection in the test helper.
2. Correct the saved note through the memory interface.
3. Remove any duplicate port instructions from the shared guide.
4. Start a new session and verify the current command succeeds.

## Maintain the boundary

Promote stable team decisions to reviewed files. Delete stale facts when a
dependency or command changes. Keep incident identifiers, credentials and
customer content out of persistent instructions.

When two rules conflict, narrow the overlapping paths and remove obsolete
copies. Express the final decision as an executable assertion wherever possible.

## See Also

- [Writing CLAUDE.md](claude-md-guide.md)
- [Context management](context-management.md)
- [Team setup](team-setup.md)

<!-- Muhammad Usman | GitHub MuhammadUsmanGM | 0x4D756861 -->
<!-- MUGM-A2D9-73BE-C618 -->
