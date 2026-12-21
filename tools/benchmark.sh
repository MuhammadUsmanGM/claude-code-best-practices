#!/usr/bin/env bash
# benchmark.sh — reproducible Claude Code benchmark harness.
#
# Runs a fixed task set against one or more models in headless mode, captures
# token usage + wall time + cost, and emits a CSV. Designed to produce the kind
# of numbers reported in guides/benchmarks.md.
#
# Usage:
#   bash tools/benchmark.sh --repo /path/to/repo --models sonnet,haiku --out results.csv
#   bash tools/benchmark.sh --help
#
# Requires: a CLI with --bare, jq, tar, column. Optional: a git-clean target repo.

set -euo pipefail

# ----- defaults -----
REPO="$PWD"
MODELS="sonnet"
OUT="benchmark-$(date +%Y%m%d-%H%M%S).csv"
RUNS=3
PLAN_MODE=""
TASKS="T0"

# Prices per million tokens vary by provider. Use the CLI's reported total.
# Format: input,output is insufficient for cache writes, reads and tool charges.
CHECK_DIR=""

usage() {
  cat <<'EOF'
benchmark.sh — reproducible Claude Code benchmark harness

Flags:
  --repo PATH         Target repo to benchmark against (default: $PWD)
  --models LIST       Comma-separated: CLI aliases or IDs (default: sonnet)
  --tasks LIST        Comma-separated task IDs (default: T0). See --list-tasks.
  --runs N            Runs per (model,task) cell; median reported (default: 3)
  --checks DIR        Trusted executable T1..T6 checkers outside the target
  --plan-mode         Also run with plan mode on for each task
  --out FILE          Output CSV path (default: benchmark-<timestamp>.csv)
  --list-tasks        Print the task catalog and exit
  --help              This message

Output CSV columns:
  task,model,run,plan_mode,input_tokens,output_tokens,duration_s,cost_usd,outcome

Notes:
  * Runs use `claude -p "<prompt>" --output-format json --model <model>`.
  * Each run starts a fresh session (no carry-over context).
  * Only an independent check can award pass. Unchecked and plan responses
    are unverified. Review guides/benchmarks.md before using any custom target.
  * Use only sanitized inputs. --bare needs API credentials. Runs can incur cost.

EOF
}

# ----- task catalog -----
# Each task: id | description | prompt | postcheck-command (optional, evaluated in $REPO)
read -r -d '' TASK_CATALOG <<'EOF' || true
T0|Repair JSON configuration|Edit service.json to set retryLimit to the number 3. Preserve all other fields. Only edit this file.|
T1|Fix a known failing test|Find the single failing test in this repo, fix it, and confirm the suite passes. Do not touch unrelated files.|
T2|Add --dry-run flag|Add a --dry-run flag to the CLI entrypoint that prints what would happen without executing. Update help text and add a test.|
T3|Rename function repo-wide|Rename UserService.fetchProfile to getProfile across the entire repo. Update all call sites and tests.|
T4|Write unit tests|Write a thorough unit test file for the primary module in src/ (pick the most central one). Aim for ~80% branch coverage.|
T5|Explain and flag risks|Explain the authentication flow in this repo. Flag any security risks or code smells you find. No edits — answer only.|
T6|Framework migration|Migrate the main HTTP framework one major version forward (e.g. Express 4→5, Flask 2→3). Update all deprecated APIs.|
EOF

list_tasks() {
  printf "%-4s  %s\n" "ID" "Description"
  printf "%-4s  %s\n" "--" "-----------"
  while IFS='|' read -r id desc _ _; do
    [ -z "$id" ] && continue
    printf "%-4s  %s\n" "$id" "$desc"
  done <<< "$TASK_CATALOG"
}

# ----- parse args -----
while [ $# -gt 0 ]; do
  case "$1" in
    --checks)      CHECK_DIR="$2"; shift 2;;
    --repo)        REPO="$2"; shift 2;;
    --models)      MODELS="$2"; shift 2;;
    --tasks)       TASKS="$2"; shift 2;;
    --runs)        RUNS="$2"; shift 2;;
    --plan-mode)   PLAN_MODE="1"; shift;;
    --out)         OUT="$2"; shift 2;;
    --list-tasks)  list_tasks; exit 0;;
    --help|-h)     usage; exit 0;;
    *) echo "unknown flag: $1" >&2; usage; exit 1;;
  esac
done

# ----- preflight -----
for tool in claude jq tar column; do
  if ! command -v "$tool" >/dev/null 2>&1; then
    echo "benchmark: missing required tool: $tool" >&2
    exit 1
  fi
done

if [ ! -d "$REPO" ]; then
  echo "benchmark: --repo is not a directory: $REPO" >&2
  exit 1
fi

# ----- helpers -----
median() {
  # median of stdin (one number per line). Simple sort + mid.
  sort -n | awk '
    { a[NR]=$1 }
    END {
      if (NR==0) { print 0; exit }
      if (NR%2==1) print a[(NR+1)/2]
      else print (a[NR/2] + a[NR/2+1]) / 2
    }'
}

# Label prices by source. Never substitute a zero for an unknown amount.
validate_inputs() {
  [[ $RUNS =~ ^[1-9][0-9]{0,2}$ ]] || { echo "Expected 1-999 runs" >&2; exit 1; }
  [[ $MODELS =~ ^[a-zA-Z0-9][a-zA-Z0-9._:-]*(,[a-zA-Z0-9][a-zA-Z0-9._:-]*)*$ ]] || exit 1
  [[ $TASKS =~ ^T[0-6](,T[0-6])*$ ]] || exit 1
  if [[ -n $CHECK_DIR ]]; then
    CHECK_DIR=$(cd "$CHECK_DIR" && pwd -P) || exit 1
  fi
  REPO=$(cd "$REPO" && pwd -P) || exit 1
}

get_task_prompt() {
  local want="$1"
  while IFS='|' read -r id _ prompt _; do
    [ "$id" = "$want" ] && { echo "$prompt"; return; }
  done <<< "$TASK_CATALOG"
  echo ""
}

# ----- run one cell -----
run_one() {
  local task="$1" model="$2" run="$3" plan="$4"
  local prompt; prompt="$(get_task_prompt "$task")"
  [ -z "$prompt" ] && { echo "unknown task: $task" >&2; return 1; }

  local work="$scratch/cell" start end duration out outcome cost in_tokens out_tokens selected
  local -a flags=(--bare --tools "Read,Edit,Write,Glob,Grep" --permission-mode acceptEdits)
  if [[ $plan == 1 ]]; then
    flags=(--bare --tools "Read,Glob,Grep" --permission-mode plan)
  fi
  if [[ $task == T5 ]]; then
    flags=(--bare --tools "Read,Glob,Grep" --permission-mode plan)
  fi
  mkdir "$work" || return 1
  if [[ $task == T0 ]]; then
    printf '%s\n' '{"name":"queue","retryLimit":0,"enabled":true}' > "$work/service.json"
  else
    tar -xf "$scratch/target.tar" -C "$work" || return 1
  fi
  selected=$model
  case "$model" in
    opus-4.8) selected=claude-opus-4-8 ;;
    sonnet-4.6) selected=claude-sonnet-4-6 ;;
    haiku-4.5) selected=claude-haiku-4-5-20251001 ;;
  esac
  start=$(date +%s)
  # Run headless. --output-format json surfaces token usage in the result.
  outcome=error
  if (cd "$work" && claude -p "$prompt" --output-format json --model "$selected" "${flags[@]}") > "$scratch/result"; then
    if jq -es 'length == 1 and (.[0] | .is_error == false and (.result | type == "string" and length > 0))' "$scratch/result" >/dev/null 2>&1; then
      outcome=unverified
    fi
  fi
  end=$(date +%s)
  duration=$((end - start))
  out=$(jq -sc 'if length == 1 and (.[0]|type)=="object" then .[0] else {} end' "$scratch/result" 2>/dev/null || echo '{}')
  IFS=, read -r in_tokens out_tokens cost < <(jq -r '
    def amount: if type=="number" and . >= 0 then tostring else "NA" end;
    [(.usage.input_tokens // null), (.usage.output_tokens // null), .total_cost_usd] | map(amount) | join(",")' <<< "$out")
  if [[ $outcome == unverified && $plan == 0 ]]; then
    if [[ $task == T0 ]]; then
      outcome=fail
      if [[ -f "$work/service.json" && ! -L "$work/service.json" ]] &&
         [[ $(find "$work" -mindepth 1 | wc -l) == 1 ]] &&
         jq -es '. == [{"name":"queue","retryLimit":3,"enabled":true}]' "$work/service.json" >/dev/null; then
        outcome=pass
      fi
    elif [[ -n $CHECK_DIR && -x "$CHECK_DIR/$task" ]]; then
      outcome=fail
      if (cd "$work" && env -u ANTHROPIC_API_KEY -u CLAUDE_CODE_OAUTH_TOKEN "$CHECK_DIR/$task" "$scratch/result") >&2; then
        outcome=pass
      fi
    fi
  fi
  rm -rf "$work"
  echo "$task,$model,$run,$plan,$in_tokens,$out_tokens,$duration,$cost,$outcome"
}

# ----- main loop -----
validate_inputs
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
if [[ $TASKS != T0 ]]; then
  case "$scratch/" in "$REPO/"*) echo "Choose TMPDIR outside target" >&2; exit 1;; esac
  if find "$REPO" -type l -print -quit | grep -q .; then
    echo "Use a sanitized fixture without symlinks" >&2
    exit 1
  fi
  tar --exclude=.git --exclude=.env --exclude='.env.*' --exclude=node_modules -cf "$scratch/target.tar" -C "$REPO" .
fi
if [[ -e $OUT || -L $OUT ]]; then echo "Choose a new output file" >&2; exit 1; fi
set -C
echo "task,model,run,plan_mode,input_tokens,output_tokens,duration_s,cost_usd,outcome" > "$OUT"
set +C

IFS=',' read -ra task_list  <<< "$TASKS"
IFS=',' read -ra model_list <<< "$MODELS"

plan_modes=("0")
[ "$PLAN_MODE" = "1" ] && plan_modes=("0" "1")

total_cells=$(( ${#task_list[@]} * ${#model_list[@]} * ${#plan_modes[@]} * RUNS ))
cell=0

for task in "${task_list[@]}"; do
  for model in "${model_list[@]}"; do
    for plan in "${plan_modes[@]}"; do
      for run in $(seq 1 "$RUNS"); do
        cell=$((cell + 1))
        echo "[$cell/$total_cells] task=$task model=$model plan=$plan run=$run" >&2
        line="$(run_one "$task" "$model" "$run" "$plan")"
        echo "$line" | tee -a "$OUT"
      done
    done
  done
done

echo
echo "=== Summary (median per cell) ==="
echo

# Group by (task, model, plan) and print medians.
{
  echo "task|model|plan|duration_s|reported_USD|pass|fail|unverified|error"
  tail -n +2 "$OUT" | cut -d, -f1,2,4 | sort -u | while IFS=, read -r task model plan; do
    awk -F, -v t="$task" -v m="$model" -v p="$plan" '$1==t && $2==m && $4==p' "$OUT" > "$scratch/group"
    duration=$(cut -d, -f7 "$scratch/group" | median)
    cost=NA
    if ! grep -q ",NA,[^,]*$" "$scratch/group"; then
      cost=$(cut -d, -f8 "$scratch/group" | median)
    fi
    counts=$(awk -F, '{n[$9]++} END {printf "%d|%d|%d|%d",n["pass"],n["fail"],n["unverified"],n["error"]}' "$scratch/group")
    echo "$task|$model|$plan|$duration|$cost|$counts"
  done
} | column -t -s '|'
echo

echo "Wrote raw results to: $OUT"

# Muhammad Usman | GitHub MuhammadUsmanGM | 0x4D756861
# MUGM-A2D9-73BE-C618
