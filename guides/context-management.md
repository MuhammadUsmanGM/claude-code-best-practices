# Managing the Context Window

Use `/context` to see what occupies the current session. Capacity depends on
the model and provider. Check again after loading a large tool result.

## How Context Works

Messages, instructions, file reads and tool output all share the window.

1. **Fresh context** — Early in a conversation, Claude has full access to everything discussed.
2. **Active window** — Keep the current task, constraints and relevant code together.
3. **Compression** — As the window fills, the system summarizes older messages to make room.
4. **Degradation** — After heavy compression, nuance from earlier exchanges may be lost.

## The /compact Command

Use `/compact` to summarize earlier work. Consider compacting at these points.

- You have finished one subtask and are moving to another (reduces cost of subsequent messages)
- The conversation has accumulated a lot of tool output you no longer need
- You notice responses slowing down or becoming less accurate
- You want to reduce token spend even though you have not hit the limit

You can also pass a prompt to `/compact` to guide what gets preserved:

```
/compact focus on the database migration work
```

This tells the compressor to prioritize retaining information about database migrations while aggressively summarizing everything else.

## Scoping Tasks Narrowly

The single most effective context management strategy is keeping tasks small. Instead of asking Claude to "refactor the entire authentication system," break it into focused requests:

- "Refactor the password hashing in `auth/hash.ts`"
- "Update the session middleware to use the new token format"
- "Add tests for the refreshToken endpoint"

Each focused task uses less context, produces better results, and is easier to review.

## Using Subagents to Protect Context

When you need to explore the codebase or research a question, subagents run in their own context window. The main conversation only receives a summary of their findings. This is valuable when:

- **Exploring unfamiliar code** — A subagent can read dozens of files without polluting your main context.
- **Running broad searches** — Grep and glob results from a subagent stay contained.
- **Parallel investigation** — Multiple subagents can research different aspects simultaneously.

Claude Code automatically uses subagents for deep exploration tasks. You can encourage this by framing requests as research:

```
Find all the places where we handle authentication errors
and summarize the patterns used.
```

## Budget for the next decision

Before opening another large file, name the decision it will inform. For example,
when a request returns 403, inspect route registration, policy evaluation and
the failing test first. Record which policy ran. Summarize the log in a few lines
and keep a reference to the original trace outside the conversation.

## When to Start Fresh

Start a new conversation when:

- You are switching to a completely unrelated task
- The conversation has gone through multiple rounds of compression
- Claude starts "forgetting" decisions made earlier in the conversation
- You want to reset cost accumulation (each message in a long session sends the full context)

There is no penalty for starting fresh. Claude reads your `CLAUDE.md` and project files at the start of every conversation, so project context is always available.

## Practical Tips

- **Front-load important information.** Put critical constraints and requirements in your first message or in `CLAUDE.md` so they survive compression.
- **Use CLAUDE.md for durable context.** Anything Claude needs to remember across conversations belongs in `CLAUDE.md`, not in chat.
- **Avoid pasting large files into chat.** Let Claude read files with tools instead — the content can be compressed more effectively than inline text.
- **Review what Claude remembers.** If you suspect context loss, ask "What do you remember about X?" to check before continuing.
- **One concern per conversation.** Mixing bug fixes, feature work, and refactoring in one session wastes context on task-switching overhead.

## How Context Compression Works

When the context window approaches its limit, the system automatically:

1. Identifies older message pairs (your message + Claude's response)
2. Summarizes them into compact representations
3. Replaces the originals with summaries
4. Preserves the most recent messages in full

The compression is lossy — specific code snippets, exact line numbers, and nuanced decisions may be simplified. This is why keeping tasks focused matters: less to compress means less information lost.

## See Also

- [Getting Started](getting-started.md) — Initial setup and configuration basics
- [CLAUDE.md Guide](claude-md-guide.md) — Storing durable project context
- [Multi-Agent](multi-agent.md) — Using subagents for context isolation
- [Prompt Tips](prompt-tips.md) — Writing effective prompts within context constraints
- [Agent View](agent-view.md) — Spot the session whose context is bloating
- [Memory and Rules](memory-and-rules.md) — Scope instructions by path and review learned project facts
- [Legacy Debugging](legacy-debugging.md) — Investigate a production retry incident using a sanitized fixture

<!-- Muhammad Usman | GitHub MuhammadUsmanGM | 0x4D756861 -->
<!-- MUGM-A2D9-73BE-C618 -->
