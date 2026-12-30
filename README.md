# Claude Code Best Practices

A community handbook for developers using Claude Code on real projects.
Choose a starter, try a focused workflow, or check a configuration before sharing it.

If this helps you, a star helps other developers find it.

[Read the handbook](https://MuhammadUsmanGM.github.io/claude-code-best-practices/) · [v2.0.0 release notes](CHANGELOG.md) · [Contribute](CONTRIBUTING.md)

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![PRs Welcome](https://img.shields.io/badge/PRs-welcome-brightgreen.svg)](CONTRIBUTING.md)
[![Made with Claude Code](https://img.shields.io/badge/made%20with-Claude%20Code-8b7cff.svg)](https://docs.anthropic.com/en/docs/claude-code)
[![Conventional Commits](https://img.shields.io/badge/conventional%20commits-1.0.0-fa6673.svg)](https://www.conventionalcommits.org)
[![Awesome list](https://img.shields.io/badge/awesome-list-ff69b4.svg)](awesome.md)

## Start here

| I want to | Start with | Check the result |
| --- | --- | --- |
| Try Claude Code | [Install and sign in](guides/getting-started.md) | Check the detected version and run `claude doctor` |
| Configure a new repo | [Choose a starter](starters/README.md) | Inspect local hooks and permissions |
| Improve an existing repo | [Audit the setup](tools/audit-claude-setup.md) | Review each finding before adopting changes |
| Work in a large project | [Scope instructions](guides/memory-and-rules.md) | Load a matching file in a fresh session |
| Review a PR | [Trace an API change](guides/automated-review.md) | Reproduce a finding in a regression test |
| Handle unfamiliar code | [Check isolation](guides/sandboxing.md) | Try the harmless marker test |

## Choose your stack

| Kit | Description |
|-----|-------------|
| [Django](starters/django/) | Django REST Framework, queryset isolation and `/add-view` |
| [Laravel](starters/laravel/) | Policies, request validation and `/add-resource` |
| [Spring Boot](starters/spring-boot/) | Spring MVC, MockMvc and `/add-controller` |
| [React](starters/react/) | React + TypeScript, ESLint+Prettier, `/component-new` and `/test-component` skills |
| [Next.js](starters/nextjs/) | Next.js 15 App Router, TypeScript, RSC + server-action conventions |
| [Python](starters/python/) | FastAPI/Django, ruff+pytest+mypy, `/api-endpoint` skill |
| [Go](starters/go/) | Go services, gofmt+golangci-lint, `/add-handler` skill |
| [Rust](starters/rust/) | Rust services (Axum/Actix) with SQLx, clippy-gated, `/add-endpoint` skill |
| [Starters overview](starters/README.md) | How to install a kit and conventions for adding new ones |

For instructions alone, browse the [template collection](#claudemd-templates).
The [starter guide](starters/README.md) explains how to merge settings safely.

## Improve your workflow

### Fundamentals

| Guide | Description |
|-------|-------------|
| [Getting Started](guides/getting-started.md) | Installation, authentication, first run, and basic CLI usage |
| [CLAUDE.md Guide](guides/claude-md-guide.md) | Writing effective CLAUDE.md files to give Claude project context |
| [Prompt Tips](guides/prompt-tips.md) | Crafting clear instructions and iterating on prompts |
| [Memory and Rules](guides/memory-and-rules.md) | Organize shared instructions and personal memory |

### Workflows and Permissions

| Guide | Description |
|-------|-------------|
| [Workflow Patterns](guides/workflow-patterns.md) | Common workflows for bug fixing, features, refactoring, and PR review |
| [Goal Mode](guides/goal-mode.md) | `/goal` completion conditions, when it beats plan mode + manual loops, headless and Remote Control |
| [Permission Modes](guides/permission-modes.md) | Understanding and configuring permission levels |
| [Auto Mode](guides/auto-mode.md) | The classifier-driven mode: what it approves, what it escalates, per-command sandboxing |
| [Debugging](guides/debugging.md) | Debugging strategies, stack traces, and fix-and-verify workflows |
| [Testing Workflows](guides/testing-workflows.md) | Writing tests, TDD with Claude, fixing flaky tests, and coverage |
| [Migration Guide](guides/migration-guide.md) | Migrating frameworks, languages, dependencies, and databases |
| [Legacy Debugging](guides/legacy-debugging.md) | Reproduce duplicate writes from a sanitized incident timeline |
| [Automated Review](guides/automated-review.md) | Build a read-only reviewer and validate its findings |

## Advanced usage

| Guide | Description |
|-------|-------------|
| [Custom Instructions](guides/custom-instructions.md) | Advanced CLAUDE.md patterns for personas and role-based behavior |
| [Skills and Slash Commands](guides/skills-and-slash-commands.md) | Discovering, installing, and creating custom skills |
| [Context Management](guides/context-management.md) | Managing conversation length and keeping context focused |
| [MCP Servers](guides/mcp-servers.md) | Setting up and using Model Context Protocol servers |
| [Hooks](guides/hooks.md) | Pre/post tool hooks for automation |
| [Multi-Agent](guides/multi-agent.md) | Teams, agent swarms, and worktrees |
| [Agent View](guides/agent-view.md) | The `claude agents` dashboard for triaging sessions across teams and worktrees |
| [IDE Integration](guides/ide-integration.md) | VS Code, JetBrains setup and tips |
| [CI and Automation](guides/ci-and-automation.md) | Headless mode, piping, scripting, CI pipelines, containers |
| [Team Setup](guides/team-setup.md) | Sharing configs, settings hierarchy, onboarding teammates |
| [Building Custom MCP Servers](guides/building-custom-mcp-servers.md) | Designing, building, testing, and deploying your own MCP servers |
| [Advanced Architecture](guides/advanced-architecture.md) | System design, plan mode for architecture, and trade-off evaluation |
| [Enterprise Patterns](guides/enterprise-patterns.md) | Governance, shared configs at scale, access control across large teams |
| [Cloud Integration](guides/cloud-integration.md) | Using Claude Code with AWS, GCP, Azure, serverless, Docker, and Kubernetes |
| [Case Studies](guides/case-studies.md) | Illustrative walkthroughs of migrations, refactors, and feature builds |

### Cost and Efficiency

| Guide | Description |
|-------|-------------|
| [Performance Tuning](guides/performance-tuning.md) | Model selection, fast mode, and optimizing speed and cost |
| [Cost Management](guides/cost-management.md) | Monitoring usage, reducing token consumption, and budgeting |
| [Benchmarks](guides/benchmarks.md) | Verify an edit, isolate each run and report unknown outcomes |
| [Decision Trees](guides/decision-trees.md) | Mermaid flowcharts: which model to pick, when to use plan mode |
| [Git Workflow](guides/git-workflow.md) | Commits, PRs, branch management with Claude Code |
| [Tips and Tricks](guides/tips-and-tricks.md) | Keyboard shortcuts, slash commands, headless mode, CLI flags |

### Reference

| Guide | Description |
|-------|-------------|
| [Troubleshooting](guides/troubleshooting.md) | Common issues and how to resolve them |
| [Common Mistakes](guides/common-mistakes.md) | Anti-patterns to avoid |
| [Anti-Patterns Gallery](guides/anti-patterns.md) | Annotated bad/fixed pairs: CLAUDE.md, hooks, prompts |

## Tools and examples

### CLAUDE.md Templates

| Example | Description |
|---------|-------------|
| [React Project](examples/claude-md-react.md) | CLAUDE.md for a React + TypeScript frontend |
| [Python Project](examples/claude-md-python.md) | CLAUDE.md for a FastAPI backend service |
| [Monorepo](examples/claude-md-monorepo.md) | CLAUDE.md for a multi-package monorepo |
| [Next.js/Prisma](examples/claude-md-nextjs.md) | CLAUDE.md for a Next.js App Router + Prisma full-stack app |
| [Go Microservice](examples/claude-md-go.md) | CLAUDE.md for a Go HTTP service with sqlc and Docker |
| [Ruby on Rails](examples/claude-md-rails.md) | CLAUDE.md for a Rails 8 + Hotwire application |
| [Rust](examples/claude-md-rust.md) | CLAUDE.md for a Rust Axum service with SQLx |
| [Java/Spring Boot](examples/claude-md-spring-boot.md) | CLAUDE.md for a Spring Boot 3 REST API with JPA |
| [Flutter/Dart](examples/claude-md-flutter.md) | CLAUDE.md for a Flutter mobile app with Riverpod |
| [Django](examples/claude-md-django.md) | CLAUDE.md for a Django + DRF application with Celery |
| [Minimal](examples/claude-md-minimal.md) | Minimal but effective CLAUDE.md |

### Toolbox

| Tool | Description |
|------|-------------|
| [CLAUDE.md Generator](tools/generate-claude-md.sh) | Interactive shell script that generates a CLAUDE.md without overwriting existing files |
| [CLAUDE.md Linter](tools/lint-claude-md.sh) | Validates CLAUDE.md structure, catches common mistakes and secrets |
| [Cost Estimator](tools/estimate-cost.sh) | Counts source files and estimates fixed example workloads |
| [Benchmark Harness](tools/benchmark.sh) | Reproducible headless harness — run the benchmarks in your own repo |
| [Benchmark Summary](tools/benchmark-summary.sh) | Aggregates `benchmarks/history/*.csv` into a living `benchmarks/latest.md` on demand |
| [Setup Auditor](tools/audit-claude-setup.md) | Scores a project's Claude Code setup out of 100: CLAUDE.md, settings, permissions, hooks |
| [Hook Scripts](tools/hooks/README.md) | Drop-in `block-secrets`, `format-on-write`, `test-on-stop` |
| [Quickstart Prompt](tools/quickstart-prompt.md) | Copy-paste prompt that makes Claude auto-generate a CLAUDE.md |

### Plugins and Skills

| Item | Description |
|------|-------------|
| [commit-helper plugin](plugins/commit-helper/README.md) | Working plugin: Conventional Commits skill + secret-blocking hook |
| [claude-md-checker plugin](plugins/claude-md-checker/README.md) | PreToolUse guard that runs `lint-claude-md.sh` on every CLAUDE.md edit |
| [Example Skills](examples/skills/README.md) | Drop-in `/changelog`, `/pr-describe`, `/test-triage` |

### Configuration References

| Example | Description |
|---------|-------------|
| [Hook Scripts](examples/hook-scripts.md) | Ready-to-use hook configurations for common tasks |
| [Payments rule](examples/payments-rule.md) | Path-specific rules for retries and duplicate charges |
| [Contract reviewer](examples/contract-reviewer.md) | A read-only subagent for API compatibility |
| [MCP Configs](examples/mcp-configs.md) | HTTP and local stdio registration patterns |

## Security

- [Security practices](guides/security-practices.md) covers file restrictions and credentials.
- [Security playbook](guides/security-playbook.md) covers prompt injection and plugin review.
- [Sandboxing](guides/sandboxing.md) walks through a positive and negative test.

## Community

- **[Awesome list](awesome.md)** — curated plugins, skills, posts, and tools that pair well with Claude Code.
- **[Discussions](https://github.com/MuhammadUsmanGM/claude-code-best-practices/discussions)** — open-ended questions, ideas, show-and-tell.
- **[Issues](https://github.com/MuhammadUsmanGM/claude-code-best-practices/issues)** — concrete bugs and tool/guide requests. Templates under [`.github/ISSUE_TEMPLATE/`](.github/ISSUE_TEMPLATE/).

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for style conventions and the PR process. CI selects checks according to the changed paths.

| Check | What it catches |
|-------|-----------------|
| [shellcheck](.github/workflows/shellcheck.yml) | Shell bugs in any `.sh` under the repo |
| [markdownlint](.github/workflows/markdownlint.yml) | Markdown structure issues (headings, lists, code fences) |
| [links](.github/workflows/links.yml) | Broken internal and external links |
| [lint-claude-md](.github/workflows/lint-claude-md.yml) | CLAUDE.md structure issues in every template |
| [docs](.github/workflows/docs.yml) | mkdocs-material site build — catches broken nav and missing files |

The [maintenance checks](.github/workflows/maintenance.yml) run the offline
[test suite](tools/test.sh) and [repository validator](tools/validate.py).
The [site staging tool](tools/prepare-docs.py) builds a clean documentation tree.
The [benchmark workflow](.github/workflows/benchmarks.yml) runs manually on the
upstream repository and uses billable API credentials. Results are artifacts.
See the [baseline audit](maintenance/audit-2026-12-21.md) for the original findings.

## Changelog and versioning

- [`CHANGELOG.md`](CHANGELOG.md) follows [Keep a Changelog](https://keepachangelog.com/).
- Versions are semver. Current release is **v2.0.0**.
- Breaking changes to starter kits, plugins, or hook scripts bump the major version.

## License

MIT — see [LICENSE](LICENSE).

<!-- Muhammad Usman | GitHub MuhammadUsmanGM | 0x4D756861 -->
<!-- MUGM-A2D9-73BE-C618 -->

## Author

Maintained by Muhammad Usman. [LinkedIn](https://www.linkedin.com/in/muhammadusmangm) | [Portfolio](https://www.muhammadusmangm.dev/)

Related: [code-stick](https://github.com/MuhammadUsmanGM/code-stick), an offline AI coding agent on a USB.
