# Example Hook Scripts

These examples require Bash and jq. Run them from the project root in a trusted checkout. These are hook configurations for `.claude/settings.json`. Each example includes the settings entry and any associated scripts. For background on how hooks work, see the [Hooks Guide](../guides/hooks.md).

## Auto-Format by File Type

A PostToolUse hook that runs the appropriate formatter whenever Claude edits a file.

`.claude/settings.json`:

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [{"type": "command", "command": "bash .claude/hooks/auto-format.sh"}]
      }
    ]
  }
}
```

`.claude/hooks/auto-format.sh`:

```bash
#!/usr/bin/env bash
set -euo pipefail

FILE=$(jq -er '.tool_input.file_path')
EXT="${FILE##*.}"

case "$EXT" in
  ts|tsx|js|jsx|json|css|md)
    ./node_modules/.bin/prettier --write "$FILE" 2>/dev/null
    ;;
  py)
    black --quiet "$FILE" 2>/dev/null
    ;;
  rs)
    rustfmt "$FILE" 2>/dev/null
    ;;
esac
```

## Pre-Commit Lint Gate

A PreToolUse hook that intercepts `git commit` commands and runs linting first. If the linter fails, the commit is blocked.

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [{"type": "command", "command": "bash .claude/hooks/pre-commit-lint.sh"}]
      }
    ]
  }
}
```

`.claude/hooks/pre-commit-lint.sh`:

```bash
#!/usr/bin/env bash
set -euo pipefail

COMMAND=$(jq -er '.tool_input.command')

if echo "$COMMAND" | grep -q "git commit"; then
  echo "Running lint check before commit..."
  # Non-zero exit here blocks the tool use when mapped to status 2.
  npm run lint >&2 || exit 2
fi
```

## Desktop notification

For a Linux desktop with notify-send installed, use a static message on Stop.
This avoids passing user-controlled text into a command.

```json
{
  "hooks": {
    "Stop": [
      {"hooks": [{"type": "command", "command": "notify-send 'Claude Code' 'Review the latest turn'"}]}
    ]
  }
}
```

On macOS or Windows, substitute a reviewed local notification program.
For a permission prompt, select the Notification event instead.

## Run Tests After Edits

A PostToolUse hook that runs the corresponding test file when a source file is edited.

```json
{
  "hooks": {
    "PostToolUse": [
      {
        "matcher": "Edit|Write",
        "hooks": [{"type": "command", "command": "bash .claude/hooks/run-related-test.sh"}]
      }
    ]
  }
}
```

`.claude/hooks/run-related-test.sh`:

```bash
#!/usr/bin/env bash
set -euo pipefail

FILE=$(jq -er '.tool_input.file_path')

# Skip if the edited file is itself a test
if echo "$FILE" | grep -qE '\.(test|spec)\.(ts|js|py)$'; then
  exit 0
fi

# Derive test file path (adjust pattern to match your project)
TEST_FILE=$(echo "$FILE" | sed 's|src/|tests/|' | sed 's/\.\(ts\|js\)$/.test.\1/')

if [ -f "$TEST_FILE" ]; then
  echo "Running related test: $TEST_FILE"
  ./node_modules/.bin/jest --runTestsByPath "$TEST_FILE" --no-coverage 2>&1 | tail -5
fi
```

## Audit Log

Save this handler as `.claude/hooks/audit.sh`. Register it on PostToolUse
using the same nested structure as the formatter. The sample retains only
time and tool name. Review access and retention before enabling logging.

```bash
#!/usr/bin/env bash
set -euo pipefail
umask 077
mkdir -p "$HOME/.claude"
jq -c '{time: now, tool: .tool_name}' >> "$HOME/.claude/audit-log.jsonl"
```

## Block Dangerous Commands

A heuristic for a few recognizable patterns. Shell syntax varies. Use independent isolation for untrusted code.

```json
{
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash",
        "hooks": [{"type": "command", "command": "bash .claude/hooks/block-dangerous.sh"}]
      }
    ]
  }
}
```

`.claude/hooks/block-dangerous.sh`:

```bash
#!/usr/bin/env bash
set -euo pipefail

COMMAND=$(jq -er '.tool_input.command')

BLOCKED_PATTERNS=(
  "rm -rf /"
  "DROP TABLE"
  "DROP DATABASE"
  "git push --force.*main"
  "git push --force.*master"
  "git push -f.*main"
  "git push -f.*master"
  ":[(][)]\{ :[|]:&[ ]*; \}"
)

for pattern in "${BLOCKED_PATTERNS[@]}"; do
  if echo "$COMMAND" | grep -qEi "$pattern"; then
    echo "BLOCKED: Command matches dangerous pattern: $pattern" >&2
    exit 2
  fi
done
```

## See Also

- [Hooks Guide](../guides/hooks.md) — how hooks work, lifecycle events, and JSON input
- [Security Practices](../guides/security-practices.md) — broader security guidance for Claude Code
- [Permission Modes](../guides/permission-modes.md) — controlling what Claude can do without approval

<!-- Muhammad Usman | GitHub MuhammadUsmanGM | 0x4D756861 -->
<!-- MUGM-A2D9-73BE-C618 -->
