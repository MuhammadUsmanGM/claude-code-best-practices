# Performance Tuning

Claude Code offers multiple models, modes, and settings that affect speed, quality, and cost. This guide covers how to choose the right configuration for each task and keep your sessions efficient.

## Model Selection

Run a small representative task with an acceptance test. Record elapsed time,
total cost and whether the solution passed on the first attempt.

| Starting alias | Example task | What to check |
| --- | --- | --- |
| `haiku` | Extract changed field names | Compare with the schema diff |
| `sonnet` | Implement a validated endpoint | Check success and rejection paths |
| `opus` | Trace a race across workers | Reproduce it under controlled concurrency |

Use `/model` to inspect your options. Aliases can resolve differently across providers.
For a reproducible comparison record the exact model ID and CLI version.

## Fast mode

Check [availability and pricing](https://code.claude.com/docs/en/fast-mode)
before enabling faster inference. Measure time spent waiting on the model separately
from build time. A ten-minute test suite still takes ten minutes.

## Context capacity

Check `/context` after a large read. Use a focused query before loading the
entire dependency tree. See [model configuration](https://code.claude.com/docs/en/model-config).

## Context Management for Performance

Long conversations slow Claude down and increase token costs. Opus's 1M limit gives you room to breathe, but keeping sessions lean still improves speed across all models:

### Use `/compact` Strategically

The `/compact` command compresses your conversation history while preserving key context. With Opus's 1M window, you no longer need to compact to survive -- but compact to **stay fast**. On Sonnet and Haiku, compacting also prevents hitting the smaller context ceiling:

- After finishing a subtask, before starting the next one
- When tool output dominates the active context
- When Claude seems to be losing track of earlier context
- When `/cost` shows spending climbing faster than expected

### Start Fresh for New Tasks

Use `/clear` or start a new `claude` session for unrelated tasks. A clean context means faster responses and more focused output.

### Write Good CLAUDE.md Files

Well-written CLAUDE.md files reduce the need for repeated explanations. Instead of telling Claude about your project structure every session, document it once:

```markdown
## Project Structure
- src/api/ — Express route handlers
- src/services/ — Business logic
- src/models/ — Sequelize models
- tests/ — Jest test files mirroring src/ structure
```

## Reducing Token Usage

Every token you send and receive costs money. These patterns reduce waste:

### Be Concise in Prompts

```bash
# Efficient: clear and brief
claude "Add input validation to the POST /users endpoint. Require email and name, both non-empty strings."

# Wasteful: verbose and repetitive
claude "I need you to please add some input validation to the users endpoint. The endpoint is POST /users and it should validate that the email field is present and is a non-empty string, and also that the name field is present and is a non-empty string as well."
```

### Avoid Re-reading Large Files

If Claude has already read a file in this session, it remembers the contents. Do not paste file contents that Claude can read with its tools.

### Scope Tasks Narrowly

```bash
# Efficient: targeted
claude "Fix the date parsing bug in src/utils/dates.ts line 42"

# Costly: broad
claude "Fix all the bugs in the project"
```

## Headless Mode Performance

In CI and automation, use headless mode (`-p` flag) for single-shot tasks:

```bash
# Fast: single prompt, no interactive overhead
claude -p "Generate TypeScript types from the OpenAPI spec at api/spec.yaml"

# Pipe input directly
cat error.log | claude -p "What caused this error?"
```

Headless mode skips the interactive session setup, saving time for automated workflows.

## Optimizing for Specific Workflows

### Code Review

For faster reviews, tell Claude what to focus on:

```bash
claude "Review this diff for security issues only. Skip style and formatting feedback."
```

### Batch Operations

Group related changes into one prompt instead of making many small requests:

```bash
# One prompt for all related changes
claude "Rename the User model to Account across the entire codebase: model, routes, tests, and types."

# Instead of separate prompts for each file
```

### Parallel Agents

For large tasks, Claude can spawn sub-agents that work in parallel. This is automatic for tasks like codebase exploration but you can encourage it:

```bash
claude "Search for all usages of the deprecated authenticate() function and update them to use verifySession() instead. Work on multiple files in parallel."
```

## Monitoring Performance

### Token Usage

Check your token consumption in the Claude Code dashboard or by watching the session output. If costs are high:

1. Use `/compact` more frequently
2. Switch to Haiku for simple tasks
3. Keep prompts focused and avoid restating context

### Response Time

If responses feel slow:

1. Toggle `/fast` mode
2. Check if your conversation is very long (use `/compact`)
3. Consider whether a lighter model would suffice
4. Ensure your network connection is stable

## See Also

- [Cost Management](cost-management.md) -- Detailed cost tracking and budgeting strategies
- [Context Management](context-management.md) -- Deep dive into managing conversation context
- [Tips and Tricks](tips-and-tricks.md) -- CLI flags and shortcuts for efficient workflows
- [CI and Automation](ci-and-automation.md) -- Performance considerations for headless and CI usage

<!-- Muhammad Usman | GitHub MuhammadUsmanGM | 0x4D756861 -->
<!-- MUGM-A2D9-73BE-C618 -->
