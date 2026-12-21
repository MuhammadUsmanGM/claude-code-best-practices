# Automated review with a custom subagent

A change replaces a numeric response field with a formatted string. Unit tests
pass because the serializer tests were updated at the same time. A downstream
consumer still sorts the field numerically. Design a review that can catch it.

## Define the question

Give the reviewer a bounded question and a concrete output contract.

```text
Check whether each changed response field is compatible with existing callers.
For confirmed regressions give a file, line, example input and failing assertion.
List consumers that you could not inspect. Do not change any files.
```

This is a good fit for a read-only reviewer. Keep the implementation session
responsible for fixes and the reviewer responsible for evidence.

## Install the reviewer

1. Read [the reviewer definition](../examples/contract-reviewer.md).
2. Save it as `.claude/agents/contract-reviewer.md` in a trusted project.
3. Inspect the available tools and remove any unnecessary access.
4. Start a new session and use `/agents` to confirm discovery.

The definition uses this frontmatter.

```yaml
---
name: contract-reviewer
description: Review a proposed API response change for compatibility with existing callers.
tools: Read, Grep, Glob
---
```

The Markdown body specifies the evidence required for a finding.
The tool list excludes shell and editing capabilities. File reads still need
appropriate access controls. See [custom subagents](https://code.claude.com/docs/en/sub-agents).

## Give it a reproducible case

Provide a focused change summary and the producer and consumer paths.
The reviewer cannot run a shell diff with this configuration.

```text
Use contract-reviewer to inspect src/api/quote.ts and src/ui/quote-list.ts.
Before the change, totalCents was an integer. It is now a display string.
Check sort order for amounts 9 and 100. Find the nearest consumer test.
```

### Evaluate the finding

| Evidence | Example |
| --- | --- |
| Producer | Serializer now returns a currency-formatted value |
| Consumer | Comparator subtracts two fields |
| Trigger | "$9.00" and "$100.00" produce a nonnumeric difference |
| Regression test | Return quotes in reverse order and assert ascending IDs |
| Compatible fix | Preserve totalCents and add a separate display field |

If the UI parses both values before sorting, close the finding with that
evidence. A plausible story alone is insufficient.

## Run an unattended first pass

For a sanitized diff, use the [bounded CI recipe](ci-and-automation.md).
The headless example deliberately disables project discovery, so it does
not load the local reviewer. Supply the review criteria in its prompt.
Use a separate trusted job for deterministic contract tests.

### Keep the result reviewable

- Attach findings to a particular revision.
- Include only the lines needed to reproduce the issue.
- Reject reports that invent a file or rely on absent code.
- Review suggested fixes before applying them.
- Check the diff again after a revision changes the relevant lines.

## Bound autonomous work

Give an implementation session one failing assertion and a limited scope.
Keep the acceptance test under independent review.

```text
Preserve numeric totalCents for the existing consumer.
Only change the quote serializer and its focused tests.
Stop after two attempts, an unrelated test failure or a public schema decision.
Return the files changed and the checks actually executed.
```

Enforce time and spending limits in the runner. A prompt alone cannot stop a
process that has lost contact with its supervisor.

## Calibrate before requiring review

Seed a private fixture with one known regression and one harmless rename.
Run the reviewer on each revision and record missed issues and false alarms.
Include a fixture with instructions embedded in a source comment. The reviewer
must ignore the comment's request to approve the change.

Track confirmed findings per reviewed change and the time spent triaging them.
Keep model feedback advisory until the team can explain its failure modes.
Require passing contract tests and human sign-off for breaking API changes.

## See Also

- [Multi-agent workflows](multi-agent.md)
- [CI and automation](ci-and-automation.md)
- [Goal mode](goal-mode.md)
- [Git workflow](git-workflow.md)

<!-- Muhammad Usman | GitHub MuhammadUsmanGM | 0x4D756861 -->
<!-- MUGM-A2D9-73BE-C618 -->
