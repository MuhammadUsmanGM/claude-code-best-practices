# commit-helper

A working Claude Code plugin that ships:

1. A `conventional-commit` skill — Claude writes Conventional Commits-style messages from the current diff.
2. A `PreToolUse` hook — blocks `git commit` when staged files contain obvious secrets (AWS keys, private keys, `.env` files).

## Install for a session

Review the hook before loading the plugin from a trusted directory.
Run from the handbook root or substitute an absolute path.

```bash
claude --plugin-dir ./plugins/commit-helper
```

## Verify

Open `/plugin` and check for `commit-helper`. Start a fresh session without the flag to unload it.

Use `/commit-helper:conventional-commit` to draft a message.
The staged diff check is a heuristic. Review staged changes independently.

## Files

- `.claude-plugin/plugin.json` — manifest
- `skills/conventional-commit/SKILL.md` — the skill
- `hooks/block-secret-commits.sh` — PreToolUse guard

## License

MIT

<!-- Muhammad Usman | GitHub MuhammadUsmanGM | 0x4D756861 -->
<!-- MUGM-A2D9-73BE-C618 -->
