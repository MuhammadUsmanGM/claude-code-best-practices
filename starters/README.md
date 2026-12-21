# Starter Kits

Full, copyable `.claude/` directories plus a matching `CLAUDE.md` for common
stacks. Drop one into a fresh (or existing) project and Claude Code comes up
pre-configured with sensible permissions, formatters on write, secret blocking,
and a couple of opinionated skills that match the stack's idioms.

## Available kits

| Kit | Stack assumption | What you get |
|-----|------------------|--------------|
| [react](react/) | Vite or Next.js app, TypeScript, ESLint + Prettier | `CLAUDE.md`, `.claude/settings.json`, skills: `/component-new`, `/test-component`, shared hooks |
| [nextjs](nextjs/) | Next.js 15 App Router, TypeScript, RSC defaults | `CLAUDE.md` with server-vs-client conventions, shared hooks and `/add-route` |
| [python](python/) | FastAPI or Django, `ruff` + `pytest`, `pyproject.toml` | `CLAUDE.md`, `.claude/settings.json`, skill: `/api-endpoint`, shared hooks |
| [go](go/)       | Go modules, standard `go test`, optional `golangci-lint` | `CLAUDE.md`, `.claude/settings.json`, skill: `/add-handler`, shared hooks |
| [rust](rust/)   | Axum or Actix services, `cargo test` + `clippy`, optional SQLx | `CLAUDE.md`, `.claude/settings.json`, skill: `/add-endpoint`, shared hooks |
| [django](django/) | Django REST Framework | Instructions, settings, shared hooks and `/add-view` |
| [laravel](laravel/) | Laravel with PHPUnit or Pest | Instructions, settings, shared hooks and `/add-resource` |
| [spring-boot](spring-boot/) | Spring MVC with Maven and JUnit | Instructions, settings, shared hooks and `/add-controller` |

## Install into your project

1. Review the chosen kit, including hidden files, before starting a session.
2. In an empty project, copy the contents of the kit, including `.claude/`.
   For an existing project, merge the settings and instructions by hand.
   Avoid nesting a second `.claude/` directory.
3. Adapt the commands to your package manager and test environment. Install
   Bash and jq for hook support. Keep personal overrides in ignored local settings.
4. Inspect `/permissions` and `/hooks`. Verify one harmless edit on a scratch file.
5. Test a denial using a dummy `.env` in a throwaway folder. Never use live credentials.

## Conventions used across all kits

- **Hooks live in `.claude/hooks/`**, not vendored from this repo. Each kit
  ships a copy of `block-secrets.sh` and `format-on-write.sh` so the starter
  is self-contained — no outside dependency.
- **Permissions** combine narrow grants with explicit file restrictions.
  Review project scripts before allowing automatic execution.

- **`git push` is denied** in every kit. Review the deny rules before changing them.
- **No emojis** in the `CLAUDE.md` files — matches the repo-wide convention
  in [CONTRIBUTING.md](../CONTRIBUTING.md).
- **Skills are lean.** Two skills max per kit. Add more as you discover
  workflows your team repeats.

## Adding a new starter

1. Create `starters/<stack>/` with a `CLAUDE.md`, `.claude/settings.json`,
   `.claude/hooks/` (copy from `starters/react/.claude/hooks/`), and one or
   two `.claude/skills/<skill>/SKILL.md` files.
2. Keep the total to under ~300 lines across all files. The point of a
   starter is to be read, not to be exhaustive.
3. Add a row to the table above.
4. Run `bash tools/lint-claude-md.sh starters/<stack>/CLAUDE.md` — should
   pass with zero errors.
5. Run `shellcheck` over any shell scripts you touched — CI blocks on
   warnings.

## See also

- [examples/](../examples/) — stack-specific `CLAUDE.md` templates (no `.claude/`)
- [guides/claude-md-guide.md](../guides/claude-md-guide.md) — how to write a `CLAUDE.md`
- [guides/hooks.md](../guides/hooks.md) — the hook events and exit-code contract
- [.claude/](../.claude/) — how this repo dogfoods the same pattern on itself

<!-- Muhammad Usman | GitHub MuhammadUsmanGM | 0x4D756861 -->
<!-- MUGM-A2D9-73BE-C618 -->
