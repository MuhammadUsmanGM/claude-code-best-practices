# Benchmarking Claude Code

A model can finish a prompt successfully while leaving the bug in place.
Measure a property of the resulting project before calling a task successful.

## What the numbers mean

There are no checked reference results in this repository yet. Earlier tables
used inconsistent pricing and the original harness accepted nonempty answers.
Those tables cannot support model rankings or estimates of planning savings.

The [latest report](../benchmarks/latest.md) comes from local CSV history.
The [manual workflow](../.github/workflows/benchmarks.yml) uploads an artifact.
It has no schedule and does not update the branch. The repository guard also
skips forks unless their maintainers deliberately adapt it.

## Start with the built-in check

Run [the offline suite](../tools/test.sh) first. Its simulated CLI exercises
both correct and incorrect output without contacting a provider.

```bash
bash tools/test.sh
bash tools/benchmark.sh --list-tasks
```

A live run needs Bash, jq, tar, column and a Claude Code version with
[`--bare` support](https://code.claude.com/docs/en/cli-reference).
Use an isolated environment and supply API credentials through its secret
manager. Live runs can incur charges. Set a provider budget before starting.

```bash
bash tools/benchmark.sh --models sonnet --runs 1 --tasks T0 --out trial.csv
```

T0 starts with one file in an empty temporary directory.

```json
{"name":"queue","retryLimit":0,"enabled":true}
```

The task asks for a numeric retry limit of 3. The independent check parses
the final JSON, compares every field, and rejects a symlink, extra files,
additional documents or a string value of "3". JSON formatting is irrelevant.
This task tests a constrained edit. It says little about debugging ability.

## Interpret a row

| Outcome | Meaning |
| --- | --- |
| `pass` | The CLI returned successfully and an independent check passed |
| `fail` | A response arrived but the resulting work failed its check |
| `unverified` | A plan or response has no applicable completion check |
| `error` | The CLI failed or returned an unusable response |

Report all four counts. When comparing verified accuracy, divide passes by
passes plus failures and state the denominator. If there are no verified
outcomes, leave accuracy undefined. Report provider errors separately.

## Bring a representative task

Use a sanitized fixture containing only the necessary files. Each cell gets a
fresh extraction of one snapshot. The harness excludes Git metadata, common
environment files and node_modules, and rejects symlinks. Other files may
still contain secrets. A temporary directory alone cannot isolate untrusted code.

| Task | Fixture requirement | Suggested external check |
| --- | --- | --- |
| T1 | One failing test | Original regression plus adjacent cases |
| T2 | CLI with side effects | Dry-run output and unchanged filesystem |
| T3 | UserService callers | Typecheck and public API contract |
| T4 | Module under test | Hidden mutation caught by the new tests |
| T5 | Authentication flow | Reviewer rubric applied to the response |
| T6 | Framework migration | Compatibility suite on a fixed runtime |

Pass `--repo` and `--checks` explicitly. Place trusted executable checkers
named T1 through T6 outside the target. The working directory is the edited
copy. The first argument is the CLI response file. Return zero only when all
assertions hold. Run checkers in a disposable sandbox without privileged mounts.
Never evaluate generated text as a command.

For a T2 fixture where the only expected change is a known help file, a
reviewer can start with a comparison against a trusted golden file.

```bash
#!/usr/bin/env bash
set -eu
cmp -- help.txt "$(dirname "$0")/expected-help.txt"
```

This checks help output only. Add a separate behavior test for the actual flag
before treating this as a full T2 result. The model has file tools only.
The checker owns test execution. Plan-mode samples remain unverified.

## Reproduce and compare

1. Record the CLI version, resolved model ID, provider, fixture revision,
   checker version, task selection and date alongside each CSV.
2. Use the same starting fixture and checker for each model. Avoid combining
   results across changed prompts or providers under a single alias.
3. Store reviewed CSVs in `benchmarks/history/` with sortable date prefixes.
4. Run `bash tools/benchmark-summary.sh` and inspect the generated table.
5. Report sample size and failures alongside medians. Compare complete
   workflows when evaluating planning, including subsequent implementation.

Token columns are the CLI's input and output fields. Reported USD uses
`total_cost_usd` when present. Missing measurements are `NA`. Check the provider
bill for discounts, caching and other fees. Never infer a subscription charge
from an API estimate.

## See Also

- [Cost management](cost-management.md)
- [Decision trees](decision-trees.md)
- [Testing workflows](testing-workflows.md)
- [Performance tuning](performance-tuning.md)

<!-- Muhammad Usman | GitHub MuhammadUsmanGM | 0x4D756861 -->
<!-- MUGM-A2D9-73BE-C618 -->
