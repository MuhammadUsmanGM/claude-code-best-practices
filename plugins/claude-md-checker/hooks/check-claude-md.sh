#!/usr/bin/env bash
# PreToolUse hook for Edit/Write. Runs tools/lint-claude-md.sh against any
# target file whose basename is CLAUDE.md, and blocks the write if the lint
# reports errors (exit 2 from the linter).
#
# Hook input arrives on stdin as JSON; we read tool_input.file_path.
set -euo pipefail

input="$(cat)"

# Extract file_path from tool_input. jq if available; sed fallback.
if command -v jq >/dev/null 2>&1; then
  file_path="$(printf '%s' "$input" | jq -r '.tool_input.file_path // empty')"
else
  file_path="$(printf '%s' "$input" | sed -n 's/.*"file_path"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -1)"
fi

[ -z "$file_path" ] && exit 0

# Only guard CLAUDE.md edits. Match the basename so nested CLAUDE.md files
# (e.g. starters/react/CLAUDE.md) are also checked.
case "$(basename -- "$file_path")" in
  CLAUDE.md) ;;
  *) exit 0 ;;
esac

# Locate the linter. Prefer a reviewed plugin copy over target-repository scripts.
plugin_dir=${CLAUDE_PLUGIN_DIR:-$(cd "$(dirname "$0")/.." && pwd)}
linter="$plugin_dir/lint-claude-md.sh"
if [[ ! -f $linter ]] || ! command -v jq >/dev/null; then
  echo "claude-md-checker needs jq and its bundled linter" >&2
  exit 2
fi

# The linter expects a path on disk. On Edit, the file already exists. On
# Write, materialize the proposed content even when this is the first write.
candidate=$(mktemp)
trap 'rm -f "$candidate"' EXIT
if jq -e '.tool_input.content | type == "string"' <<< "$input" >/dev/null; then
  jq -j '.tool_input.content' <<< "$input" > "$candidate"
elif [[ -f $file_path ]]; then
  if ! jq -j --rawfile original "$file_path" '
    .tool_input as $e | $original | split($e.old_string) |
    if length == 2 or ($e.replace_all and length > 1)
    then join($e.new_string) else error("Ambiguous or missing edit target") end
  ' <<< "$input" > "$candidate"; then
    exit 2
  fi
else
  echo "Cannot preview this CLAUDE.md edit" >&2
  exit 2
fi

if output="$(bash "$linter" "$candidate" 2>&1)"; then
  exit 0
else
  rc=$?

  # Exit code 2 from the linter == errors. Anything else (1 = warnings) we
  # let through so the user isn't blocked on style nits.
  if [ "$rc" -ge 2 ]; then
    {
      echo "claude-md-checker: lint-claude-md.sh reported errors in $file_path"
      echo
      printf '%s\n' "$output"
      echo
      echo "Fix the errors above, then retry the write."
    } >&2
    exit 2
  fi
fi

exit 0

# Muhammad Usman | GitHub MuhammadUsmanGM | 0x4D756861
# MUGM-A2D9-73BE-C618
