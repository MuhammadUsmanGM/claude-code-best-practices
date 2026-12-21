# Skills and Slash Commands

Skills extend Claude Code with specialized capabilities. Slash commands give you quick access to common actions without typing full prompts. Together, they make Claude Code more powerful and efficient.

## Built-in commands and project skills

Type `/` to inspect what this session offers. Built-in commands, installed
plugins and project skills can differ between machines. Use the
[command reference](https://code.claude.com/docs/en/commands) when a command is missing.

| Command | Purpose |
| --- | --- |
| `/help` | Discover available commands |
| `/memory` | Inspect persistent instructions |
| `/compact` | Summarize a long conversation |
| `/model` | Inspect or change the selected model |
| `/permissions` | Review active permission rules |

## Install a reviewed skill

1. Read the instructions and any scripts that they call.
2. Choose `.claude/skills/` for team workflows or `~/.claude/skills/` for personal workflows.
3. Put the definition in a named directory containing `SKILL.md`.
4. Start a new session and check the command picker.
5. Test in a scratch project with a harmless prompt.

## Create a release checklist

Save the following as `.claude/skills/release-check/SKILL.md`.
The caller chooses when to invoke this skill.

```markdown
---
name: release-check
description: Prepare a release readiness report for the supplied version.
disable-model-invocation: true
allowed-tools: Read, Grep, Glob
---

# Review the proposed release

Inspect the changelog and release checklist for $ARGUMENTS.
List missing migration notes and any undocumented configuration changes.
Give file references for each finding. Do not edit files or publish anything.
```

Invoke it with `/release-check 1.2.0`. The version is an example.
The allowed-tools field grants actions without routine prompts. Use independent
tool restrictions when you need enforced read-only access.

### Tips for Writing Skills

- **Be specific in the description** so the skill triggers at the right time and not for unrelated requests
- **Include guard rails** like "ask for confirmation before deploying"
- **Keep skills focused** on one workflow rather than combining multiple concerns
- **Test your skill** by invoking it directly with the slash command before relying on auto-triggering

## Evaluate the workflow

| Test | Expected result |
| --- | --- |
| Run against a fixture missing migration notes | Report the missing entry with a path |
| Run against a complete fixture | Return no unsupported findings |
| Ask for an unrelated feature | The manual skill stays inactive |
| Supply an unknown version | Explain which evidence is missing |

Keep the fixtures alongside the team workflow. After updating a script,
repeat these checks and inspect which files were touched.

## Manage installed skills

Check the source directory and plugin ownership before disabling a skill.
For a project skill, coordinate removal with teammates who invoke it from
scripts. For a personal skill, move the directory outside the discovery path
and start a new session. Review upstream changes before upgrading.

See [Anthropic's skills documentation](https://code.claude.com/docs/en/skills)
for additional frontmatter and invocation controls.

## Best Practices

- **Start with built-in skills** before writing custom ones — they cover most common workflows
- **Check installed skills first.** Reuse a reviewed workflow when it already covers the task.
- **Version control project skills** so your whole team benefits from the same automation
- **Write clear trigger descriptions** to avoid skills firing unexpectedly
- **Keep skill prompts under 500 words** for faster execution and better focus

## See Also

- [Tips and Tricks](tips-and-tricks.md) -- Keyboard shortcuts and other CLI features
- [Workflow Patterns](workflow-patterns.md) -- Common development workflows that skills can automate
- [Hooks](hooks.md) -- Another automation mechanism that complements skills
- [Team Setup](team-setup.md) -- Sharing skills across your team

<!-- Muhammad Usman | GitHub MuhammadUsmanGM | 0x4D756861 -->
<!-- MUGM-A2D9-73BE-C618 -->
