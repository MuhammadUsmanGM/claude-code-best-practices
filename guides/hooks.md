# Pre/Post Tool Hooks

Hooks let you run shell commands automatically when Claude Code performs certain actions. They are useful for enforcing code quality, triggering builds, sending notifications, and integrating with your existing development workflow.

## How a command hook works

Choose an event, narrow it with a matcher and provide a list of handlers.
A command handler receives a JSON event on standard input. The event determines
which fields and decisions are available. Check the [hook reference](https://code.claude.com/docs/en/hooks)
when moving a script between events.

| Event | Example use | Important limit |
| --- | --- | --- |
| `PreToolUse` | Inspect proposed Edit content | A decision can block the call |
| `PostToolUse` | Format the written file | The edit already happened |
| `UserPromptSubmit` | Check a submitted prompt | Avoid logging raw prompts |
| `Notification` | Signal that attention is needed | The event may include sensitive text |
| `Stop` | Report verification status | Guard against repeated continuation |

## Configure project settings

Review hook scripts before trusting a workspace. Copy the scripts from
[the hook directory](../tools/hooks/README.md) into `.claude/hooks/` and
merge these entries into `.claude/settings.json`.

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Write|Edit",
        "hooks": [
          {"type": "command", "command": "bash .claude/hooks/block-secrets.sh"}
        ]
      }
    ],
    "PostToolUse": [
      {
        "matcher": "Write|Edit",
        "hooks": [
          {"type": "command", "command": "bash .claude/hooks/format-on-write.sh"}
        ]
      }
    ]
  }
}
```

These relative paths assume the project root is the working directory.
Inspect `/hooks` in the project and test with a disposable file. Check for
duplicate handlers in user, plugin and project settings.

## Read the event

A Write contains the proposed file content. An Edit contains the replacement
string. A check that reads only one field misses the other operation.

```json
{
  "tool_name": "Edit",
  "tool_input": {
    "file_path": "src/answer.ts",
    "old_string": "return 41",
    "new_string": "return 42"
  }
}
```

Read the payload once and quote paths passed to external processes.
For a related-test hook, use a project-local runner after reviewing the suite.

```bash
#!/usr/bin/env bash
# .claude/hooks/auto-test.sh
set -euo pipefail
FILE=$(jq -er '.tool_input.file_path')
# Skip if editing a test file itself
[[ $FILE =~ \.(test|spec)\. ]] && exit 0
# Skip non-source files
[[ $FILE =~ \.(ts|tsx|js|jsx)$ ]] || exit 0
# Derive test path and run if it exists
TEST="${FILE%.*}.test.${FILE##*.}"
if [[ -f $TEST ]]; then
  ./node_modules/.bin/jest --runTestsByPath "$TEST" --no-coverage
fi
```

## Test the behavior

1. Run a safe Write event through the script. Expect exit zero.
2. Repeat with a fake sensitive path. Expect exit two for the preflight guard.
3. Try an Edit containing a dummy key in `new_string`.
4. Exercise a large payload and a filename containing spaces.
5. Verify the script never prints the matched value.
6. Confirm a formatter failure is visible and the edit remains on disk.

## Diagnose an unexpected result

A blocking `PreToolUse` command should exit 2 with a short explanation on
stderr. A generic failure such as exit 1 can leave the tool free to proceed.
Check the event-specific contract before depending on a hook as a safeguard.

Keep secrets out of the workspace. A write hook cannot prevent exposure
through a shell command, existing file, log or external service. Use independent
checks in CI and restrict access at the environment level.

For completion notifications, prefer a local static message. If the project
needs audit logs, retain only approved fields and define a deletion policy.

## See Also

- [MCP Servers](mcp-servers.md) — Another extensibility mechanism for adding tools
- [CLAUDE.md Guide](claude-md-guide.md) — Documenting hook behavior for your team
- [Getting Started](getting-started.md) — Initial project configuration
- [IDE Integration](ide-integration.md) — Hooks alongside editor workflows
- [Hook Script Examples](../examples/hook-scripts.md) -- Ready-to-use hook configurations
- [Security Practices](security-practices.md) -- Security-focused hooks
- [Auto Mode](auto-mode.md) -- Deterministic hook guards alongside the safety classifier

<!-- Muhammad Usman | GitHub MuhammadUsmanGM | 0x4D756861 -->
<!-- MUGM-A2D9-73BE-C618 -->
