# claude-md-checker

A Claude Code plugin that runs `tools/lint-claude-md.sh` automatically on every
`Edit` or `Write` to a `CLAUDE.md` file. If the linter reports errors (exit 2),
the write is blocked and the lint output surfaces in Claude's transcript so the
problems can be fixed in the same turn.

Useful for repos that maintain multiple `CLAUDE.md` files (monorepos, starter
kits, examples) where structure and content-quality drift quietly.

## Install for a session

Review the hook before loading the plugin from a trusted directory.
Run from the handbook root or substitute an absolute path.

```bash
claude --plugin-dir ./plugins/claude-md-checker
```

## Verify

Open `/plugin` and check for `claude-md-checker`. Start a fresh session without the flag to unload it.

The checker requires Bash and jq. It builds a temporary candidate from a Write
or an unambiguous Edit, then runs the bundled linter. Errors block the request.
Warnings pass through. The hook leaves the original file untouched.
Use `bash tools/lint-claude-md.sh CLAUDE.md` to inspect diagnostics manually.

## Files

- `.claude-plugin/plugin.json` — manifest
- `hooks/check-claude-md.sh` — `PreToolUse` guard

## License

MIT

<!-- Muhammad Usman | GitHub MuhammadUsmanGM | 0x4D756861 -->
<!-- MUGM-A2D9-73BE-C618 -->
