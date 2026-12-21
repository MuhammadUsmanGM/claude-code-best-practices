# Auto Mode

When available, auto mode uses a background classifier to review actions.
Check your session and organization policy before relying on it. See the
[permission reference](https://code.claude.com/docs/en/permissions).

## How it differs from the modes you know

| Mode | Who approves routine actions | Safety net |
|------|------------------------------|------------|
| Default | You for actions requiring approval | Review each prompt |
| Allowlisted tools | Pre-approved patterns run; rest prompts | Your allowlist |
| Auto mode | The safety classifier | Inspect decisions and verify results |
| `--dangerously-skip-permissions` | Nobody | None -- you are the safety net |

## Verify your session

1. Inspect `/permissions` for project, user and managed rules.
2. Check the mode selector for Auto. Availability varies by environment.
3. Try a bounded change in an isolated copy with a known test.
4. Inspect every file touched before accepting the result.

A classifier can misjudge intent. Keep deployment credentials out of the session.
Use explicit deny rules for operations that should never run. A rule granting
a tool permission may eliminate the prompt you expected to see.

## Check the scope of automation

Before enabling automatic approval, list the files the task should touch,
the test that proves completion and the actions that require human review.
For a UI fix, a local component test can be appropriate. A release to a shared
environment requires a separate decision.

Keep sandbox settings independent of the classifier. Test integration hooks
and custom commands separately because they can run under different controls.

## Where auto mode fits your workflow

- **Everyday feature work** works best with a focused diff and clear acceptance tests.
- **Large refactors** -- combine with plan mode first; auto mode does not review the plan, only the actions.
- **CI and unattended runs** use [bounded tools and independent tests](ci-and-automation.md).
- **Learning a new codebase** -- keep default mode. The prompts are a tour of what Claude is about to touch.

## When the classifier gets it wrong

If an operation is repeatedly denied, read the explanation and compare it
with the requested task. Check the actual script and dependencies before
adding any narrow allow rule. Revisit that rule when the script changes.

If a risky action passes, stop the session and inspect the effects. Remove
unnecessary grants and credentials. Switch back to manual review while
testing changes with harmless fixtures. Use an explicit deny for prohibited
operations and verify it independently.

## Review checklist

- Confirm the selected mode and tool inventory.
- Inspect inherited rules and any project-specific exceptions.
- Decide when to interrupt and who reviews the result.
- Check the resulting diff and independent test output.

## See Also

- [Permission Modes](permission-modes.md) -- The full mode landscape auto mode slots into
- [Security Practices](security-practices.md) -- Sandboxing, secrets, and safe default settings
- [CI and Automation](ci-and-automation.md) -- Unattended runs still want explicit allowlists
- [Hooks](hooks.md) -- Deterministic guards that complement the classifier

<!-- Muhammad Usman | GitHub MuhammadUsmanGM | 0x4D756861 -->
<!-- MUGM-A2D9-73BE-C618 -->
