# Cost Management

Claude Code consumes tokens with every interaction. Understanding how token usage works and applying a few habits can significantly reduce your spend without sacrificing productivity.

## Understanding Token Usage

Subscription allowances and API bills are different. For API estimates, multiply
each token category by its own rate. Include cache writes, cache reads and any
tool charges. For subscription use, check the usage display for your plan.

### Example API rates

USD per million tokens, standard uncached traffic, checked 21 December 2026.
These named examples match the cost estimator. A moving alias may select another model.

| Model | Input | Output |
| --- | ---: | ---: |
| Haiku 4.5 | $1 | $5 |
| Sonnet 4.6 | $3 | $15 |
| Opus 4.8 | $5 | $25 |

For example, 20,000 input and 3,000 output tokens on Sonnet 4.6 cost
$0.060 + $0.045 = $0.105 before other charges. Check [current API prices](https://platform.claude.com/docs/en/about-claude/pricing)
and [provider model mappings](https://code.claude.com/docs/en/model-config) before budgeting.

## Track Your Actual Spend

Before optimizing, know what you are spending. Use these methods to get real numbers:

### Session-Level Tracking

Use `/cost` during a session to see how many tokens you have used and what it costs. Check this periodically to build intuition about which tasks are expensive.

### Dashboard Monitoring

Check the [Anthropic Console](https://console.anthropic.com/) for daily and monthly usage breakdowns. Look at:

- **Daily spend trend** — is it climbing or stable?
- **Per-model breakdown** — how much goes to Opus vs Sonnet vs Haiku?
- **Peak usage days** — what tasks drove the spikes?

### Setting Budget Alerts

Set spending limits in the Anthropic Console to avoid surprises. Start with a daily cap that matches your expected usage, then adjust after a week of real data.

## The Model Selection Rule of Thumb

Pick the cheapest model that gets the job done:

| Task Type | Recommended Model | Why |
|-----------|------------------|-----|
| Quick questions, boilerplate, renames | Haiku | Fast, cheap, good enough |
| Feature implementation, code review, tests | Sonnet | Best balance of quality and cost |
| Complex multi-file refactors, subtle bugs, architecture | Opus | Worth the premium for hard problems |

Check `/model` for the models available in your session. Compare the total
cost of a passing solution including retries.

## Compact between milestones

Record the last passing test and any unresolved decisions before compaction.

```text
/compact Keep the API contract, failing test names and outstanding migration risks.
```

Inspect `/context` afterwards. Actual savings depend on cache reuse and how much
information the next step has to reload.

## One Task Per Session

Start a new `claude` session for each distinct task. A session about "fix the login bug" should not continue into "now add the search feature." Each new topic inherits all the context from the previous one, inflating costs for no benefit.

```bash
# Task 1: fix the bug
claude "Fix the null check in auth.ts:42"
# Done. Exit.

# Task 2: new feature (fresh session, clean context)
claude "Add full-text search to the /products endpoint"
```

Use `--resume` only when you genuinely need to continue previous work.

## Scope Your Tasks

Smaller, focused tasks cost less than broad, open-ended ones. Instead of asking Claude to "refactor the entire codebase," break it into specific pieces.

```
# Expensive — broad scope, lots of exploration
"Refactor all the API endpoints to use the new middleware"

# Cheaper — focused, specific
"Refactor the /users endpoint in src/routes/users.ts to use the new auth middleware"
```

## Efficient Prompting Patterns

How you write prompts affects how many tokens Claude uses exploring and responding.

**Be specific about what you want:**
```
# Vague — Claude explores broadly
"Fix the bug in the login page"

# Specific — Claude goes straight to the issue
"Fix the null pointer error in src/auth/login.ts:42 where user.email is accessed before the null check"
```

**Point Claude to the right files:**
```
# Let Claude search (costs tokens for tool calls)
"Find and fix the rate limiter"

# Direct Claude (saves exploration tokens)
"Fix the rate limiter in src/middleware/rateLimit.ts"
```

**Use CLAUDE.md to avoid repeating context** — instructions in CLAUDE.md are loaded once rather than typed every session. See [CLAUDE.md Guide](claude-md-guide.md).

## Measure a representative week

Separate interactive work from automated jobs. Group API usage by workflow
and divide each total by accepted changes. Investigate expensive retries before
changing the default model for everyone.

## Cost Reduction Checklist

| Strategy | Impact | Effort |
|----------|--------|--------|
| Use `/compact` every 15-20 messages | High | Low |
| Start fresh sessions per task | High | Low |
| Scope tasks narrowly | High | Low |
| Use Haiku for simple work | Medium | Low |
| Be specific in prompts (include file paths) | Medium | Low |
| Use CLAUDE.md for persistent context | Medium | One-time |
| Set budget alerts in the Console | Medium | One-time |
| Check `/cost` periodically | Low | Low |

## See Also

- [Performance Tuning](performance-tuning.md) — Model selection and speed optimization in depth
- [CLAUDE.md Guide](claude-md-guide.md) — Reduce repeated context with project instructions
- [Context Management](context-management.md) — Deep dive into managing conversation context
- [Tips and Tricks](tips-and-tricks.md) — More slash commands and efficiency techniques
- [Common Mistakes](common-mistakes.md) — Anti-patterns that waste tokens
- [Goal Mode](goal-mode.md) — Watching token spend in unsupervised `/goal` loops
- [Agent View](agent-view.md) — Find the session that ate your budget

<!-- Muhammad Usman | GitHub MuhammadUsmanGM | 0x4D756861 -->
<!-- MUGM-A2D9-73BE-C618 -->
