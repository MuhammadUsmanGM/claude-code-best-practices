# Getting Started with Claude Code

Claude Code is an agentic coding assistant that operates directly in your terminal. It can read and edit files, run commands, search your codebase, and interact with Git and GitHub -- all through natural language. This guide walks you through installation, authentication, and your first productive session.

## Installation

Choose your platform in the [official quickstart](https://code.claude.com/docs/en/quickstart).
The recommended native installer works without a separate Node.js installation.
If your organization manages software, use its approved package channel.

1. Install in the environment where you run your project, including inside WSL if applicable.
2. Open a new terminal so it picks up the updated path.
3. Verify the executable and check for conflicting installations.

```bash
claude --version
claude doctor
```

### Updating

The native installer supports automatic updates. For package-managed installs,
use the same package manager for updates. If two terminals disagree about the
version, compare the executable locations before reinstalling.

## Authentication

Run `claude` for the first time and follow the interactive login flow:

```bash
claude
```

You will be prompted to authenticate through your browser. Once completed, your session credentials are stored locally and persist across sessions.

### API Key Authentication

Alternatively, set the `ANTHROPIC_API_KEY` environment variable:

```bash
export ANTHROPIC_API_KEY="sk-ant-..."
claude
```

## First Run

Navigate to your project directory and start Claude Code:

```bash
cd your-project
claude
```

Claude will automatically detect your project structure. Try some basic commands:

- `"What does this project do?"` -- Claude reads your files and gives a summary.
- `"Find all TODO comments"` -- Searches the codebase.
- `"Run the tests"` -- Executes your test suite.
- `"Fix the bug in auth.js where the token isn't refreshed"` -- Reads, edits, and verifies the fix.

## Basic CLI Usage

### Interactive Mode (default)

```bash
claude                    # Start an interactive session
```

### One-shot Mode

```bash
claude -p "explain src/index.ts"         # Print answer and exit
claude -p "add error handling to api.js"  # Make a change and exit
```

### Piping Input

```bash
cat error.log | claude -p "explain this error"
git diff | claude -p "review these changes"
```

### Resuming Conversations

```bash
claude --resume            # Choose a previous conversation
claude --continue          # Continue the last conversation with a new prompt
```

## Common Flags

| Flag | Description |
|------|-------------|
| `-p "prompt"` | Run in non-interactive (print) mode |
| `--resume` | Select a previous conversation |
| `--continue` | Continue the last conversation |
| `--model` | Specify a model (e.g., `sonnet`) |
| `--allowedTools` | Preapprove matching actions |
| `--verbose` | Show detailed tool usage output |

For more CLI options and shortcuts, see [Tips and Tricks](tips-and-tricks.md).

## Generate a CLAUDE.md (Fast Path)

The fastest way to get productive is to generate a CLAUDE.md file for your project. You have two options:

**Option A: Interactive script** — answers 7 questions, outputs a ready-to-use file:

```bash
bash /path/to/claude-code-best-practices/tools/generate-claude-md.sh --out CLAUDE.draft.md
```

**Option B: Let Claude do it** — paste the [Quickstart Prompt](../tools/quickstart-prompt.md) into a Claude session and it auto-generates one by reading your project files.

Review the draft against the actual scripts before adopting it as `CLAUDE.md`. See the [CLAUDE.md Guide](claude-md-guide.md).

## Tips for Your First Session

- **Start with exploration**: Ask Claude to summarize your project or explain a module before making changes.
- **Be specific**: Instead of "fix the bug", say "fix the null pointer in `processOrder` when the cart is empty".
- **Review changes**: Claude shows you diffs before applying them. Take a moment to review.
- **Use plan mode for big tasks**: Prefix complex requests with "plan:" or use `--plan` to have Claude outline an approach before executing.

## What's Next

Now that you are up and running, explore these guides to deepen your usage:

## See Also

- [CLAUDE.md Guide](claude-md-guide.md) -- Give Claude persistent context about your project
- [Prompt Tips](prompt-tips.md) -- Write more effective instructions
- [Workflow Patterns](workflow-patterns.md) -- Common development workflows
- [Permission Modes](permission-modes.md) -- Control what Claude can do

<!-- Muhammad Usman | GitHub MuhammadUsmanGM | 0x4D756861 -->
<!-- MUGM-A2D9-73BE-C618 -->
