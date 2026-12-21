# Permission Modes

Claude Code operates within a permission system that controls which tools and actions it can take without asking for approval. Understanding these modes lets you balance safety with speed depending on your task and comfort level.

## Overview

By default, Claude Code asks for your approval before performing actions that modify files, run commands, or interact with external services. You can adjust these permissions to be more restrictive (plan mode) or more permissive (allowlisted tools, or the fully autonomous mode).

## Default Mode

In the default interactive mode, Claude Code will:

- **Automatically allow**: Reading files, searching code, listing directories
- **Ask permission for**: Writing/editing files, running shell commands, making Git operations

Each time Claude wants to perform a restricted action, you see a prompt:

```
Claude wants to edit src/services/auth.ts
[Allow] [Deny] [Allow All]
```

- **Allow**: Approve this single action.
- **Deny**: Reject the action. Claude will adjust its approach.
- **Allow All**: Allow this type of action for the rest of the session.

### When to use

Default mode is ideal for most development tasks. It gives you full visibility into what Claude is doing while still being efficient for standard workflows.

## Plan Mode

Plan mode lets Claude explore a project and propose a change. Use the mode
selector or start a session with the following flag.

```bash
claude --permission-mode plan
```

Review the plan before switching modes. Exploration can include permitted
shell commands. For a strictly text-only review, supply a sanitized artifact
and disable built-in tools with `--tools ""`.

### When to use

- **Large refactors**: Review the plan before Claude touches dozens of files.
- **Unfamiliar codebases**: Explore and understand before making changes.
- **Architecture decisions**: Have Claude analyze trade-offs without committing to an approach.
- **Risky operations**: Database migrations, dependency changes, or security-sensitive code.
- **Learning**: Understand how Claude would approach a problem without modifying anything.

## Allowlisted Tools

You can pre-approve specific tools so Claude doesn't ask permission each time.

### Via CLI flags

```bash
claude --allowedTools "Edit,Write,Bash(npm test)"
```

This allows Claude to edit files, write new files, and run `npm test` without asking, while still requiring permission for other commands.

### Via project settings

Store permission rules in `.claude/settings.json`. Instructions in `CLAUDE.md`
describe a preference. They cannot grant or enforce tool access. Review test
scripts before preapproving them. Use `--tools` to limit available built-ins.

```json
{
  "permissions": {
    "allow": [
      "Edit",
      "Write",
      "Bash(npm test)",
      "Bash(npm run lint)"
    ]
  }
}
```

### Common allowlist patterns

| Pattern | Effect |
|---------|--------|
| `Edit` | Allow all file edits |
| `Write` | Allow creating new files |
| `Bash(npm test)` | Allow running `npm test` only |
| `Bash(git status)` | Allow checking git status |
| `Bash(npx prettier --write *)` | Allow formatting |

### When to use

Allowlisting is ideal when you trust Claude with routine operations but want guardrails on potentially destructive actions. It removes friction for common tasks while keeping you in control.

## Bypass permissions

Bypassing approvals can allow destructive edits and arbitrary commands.
For unattended review, start with a redacted artifact and disabled built-in
tools. For changes, use explicit tools in a disposable runner. Check the
[official permissions guide](https://code.claude.com/docs/en/permissions)
for managed restrictions.

## Choosing the Right Mode

| Scenario | Recommended Mode |
|----------|-----------------|
| Day-to-day development | Default, or auto mode when available |
| Exploring a new codebase | Plan mode |
| Routine tasks you've done before | Allowlisted tools |
| Planning a large refactor | Plan mode, then switch to default |
| CI/CD automation | Scoped tools in an isolated runner |
| Pair programming with Claude | Default with selective allows |
| Reviewing someone else's PR | Plan mode |

Auto mode deserves its own treatment -- it replaces per-action prompts with a classifier and changes several adjacent behaviors (inline `!` commands, subagent hand-backs, Monitor deadlines). See [Auto Mode](auto-mode.md) for the full picture.

## Combining Modes in a Session

A typical session might use multiple modes:

1. **Start in plan mode** to understand the scope of a task.
2. **Switch to default mode** to implement the changes with review.
3. **Allowlist `Bash(npm test)`** so Claude can run tests freely while you review edits.

This layered approach gives you maximum safety without sacrificing productivity.

## See Also

- [Getting Started](getting-started.md) -- Basic setup and CLI usage
- [Workflow Patterns](workflow-patterns.md) -- Workflows that benefit from mode switching
- [Tips and Tricks](tips-and-tricks.md) -- CLI flags and shortcuts
- [CI and Automation](ci-and-automation.md) -- Restricting tools in pipelines and containers
- [Security Practices](security-practices.md) -- Secrets management and safe patterns
- [Goal Mode](goal-mode.md) -- Long-running loops; permission interactions across turns
- [Auto Mode](auto-mode.md) -- The classifier-driven mode; what it approves, what it escalates
- [Sandboxing](sandboxing.md) — Verify filesystem limits using harmless markers

<!-- Muhammad Usman | GitHub MuhammadUsmanGM | 0x4D756861 -->
<!-- MUGM-A2D9-73BE-C618 -->
