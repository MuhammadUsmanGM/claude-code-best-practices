# Agent View

Use `claude agents` in an interactive terminal to monitor background sessions.
See [the CLI reference](https://code.claude.com/docs/en/cli-reference) for
supported filters and output options.

## What it shows

```bash
claude agents
claude agents --cwd "$PWD"
claude agents --json
claude agents --json --all
```

The JSON view lists active sessions by default. Include completed background
sessions with `--all`. Inspect fields locally before building filters and
keep session output private.

## When to use it vs. tmux or worktrees

`claude agents` is not a replacement for tmux or git worktrees. It is a discovery layer on top of whatever you already use to run multiple sessions.

| You want to... | Use |
|----------------|-----|
| Run two sessions on the same repo without conflicts | Git worktrees -- see [Multi-Agent](multi-agent.md) |
| Keep long-running sessions alive across SSH disconnects | tmux or screen, with `claude` inside a pane |
| Find which of your 6 open sessions is waiting on a permission prompt | `claude agents` |
| Coordinate several teammates | [Agent teams](multi-agent.md) |
| Resume a previous conversation | `claude --resume` |

## Triage a session

1. Confirm the working directory and task before attaching.
2. Review the last action for stalled commands or permission requests.
3. If the session is repeating work, interrupt it and narrow the goal.
4. Inspect modified files and run independent checks before integrating work.

## Recover interrupted work

Closing a terminal can end a foreground process. Check background sessions
first, then inspect saved conversations with `claude --resume`. Resuming a
conversation cannot restore a terminated process or undo filesystem changes.

## Keep ownership explicit

Use one writer per shared file. Agree on who owns integration and test data.
Inspect your local environment and remote development machine separately.
Avoid sharing an operating system account to collaborate on a session.

## See Also

- [Multi-Agent](multi-agent.md) -- Teams, worktrees, and coordinated sub-agents
- [Goal Mode](goal-mode.md) -- Long-running `/goal` sessions are common candidates for the dashboard
- [Cost Management](cost-management.md) -- Use the dashboard to spot expensive sessions
- [Context Management](context-management.md) -- What to do once you find the session eating tokens

<!-- Muhammad Usman | GitHub MuhammadUsmanGM | 0x4D756861 -->
<!-- MUGM-A2D9-73BE-C618 -->
