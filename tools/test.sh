#!/usr/bin/env bash
# Offline regression suite. All test inputs and simulated tools live in scratch.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
cd "$root"
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
mkdir "$scratch/bin" "$scratch/fixture" "$scratch/checks"
export PATH="$scratch/bin:$PATH"
unset ANTHROPIC_API_KEY CLAUDE_CODE_OAUTH_TOKEN CLAUDE_PLUGIN_DIR
expect() {
  local wanted=$1 actual=0
  shift
  "$@" > "$scratch/log" 2>&1 || actual=$?
  if [[ $actual != "$wanted" ]]; then
    cat "$scratch/log" >&2
    echo "Expected $wanted, got $actual for $*" >&2
    exit 1
  fi
}

while IFS= read -r -d '' script; do
  bash -n "$script"
done < <(find tools starters plugins -type f -name '*.sh' -print0)
for file in CLAUDE.md starters/*/CLAUDE.md examples/claude-md-*.md; do
  rc=0
  bash tools/lint-claude-md.sh "$file" > "$scratch/lint" || rc=$?
  if ((rc > 1)); then cat "$scratch/lint"; exit 1; fi
done
echo "Shell syntax and instruction templates passed"

guard=tools/hooks/block-secrets.sh
expect 0 bash "$guard" <<< '{"tool_input":{"file_path":"note.md","content":"plain"}}'
expect 2 bash "$guard" <<< '{"tool_input":{"file_path":"id_rsa"}}'
expect 2 bash "$guard" <<< '{"tool_input":{"file_path":"project/.env.local"}}'
jq -n '{tool_input:{file_path:"src/x",new_string:("sk-"+("Z"*25)+"\n"+("x"*200000))}}' > "$scratch/large"
expect 2 bash "$guard" < "$scratch/large"
checker=plugins/claude-md-checker/hooks/check-claude-md.sh
expect 2 bash "$checker" <<< '{"tool_input":{"file_path":"CLAUDE.md","content":"missing title"}}'
jq -n --rawfile content CLAUDE.md '{tool_input:{file_path:"CLAUDE.md",content:$content}}' > "$scratch/write"
expect 0 bash "$checker" < "$scratch/write"
expect 2 bash "$checker" <<< '{"tool_input":{"file_path":"CLAUDE.md","old_string":"## Commands","new_string":"## Other"}}'
expect 0 bash "$checker" <<< '{"tool_input":{"file_path":"CLAUDE.md","old_string":"## Commands","new_string":"## Common Commands"}}'
jq -n '{tool_input:{file_path:"CLAUDE.md",content:("# Project\n## Commands\nsk-ant-"+("Z"*25)+"\n"+("a"*200000))}}' > "$scratch/large-write"
expect 2 bash "$checker" < "$scratch/large-write"
printf '#!/bin/sh\nprintf "formatted" >> "$2"\n' > "$scratch/bin/prettier"
chmod +x "$scratch/bin/prettier"
touch "$scratch/a b.md"
jq -n --arg path "$scratch/a b.md" '{tool_input:{file_path:$path}}' > "$scratch/format"
expect 0 bash tools/hooks/format-on-write.sh < "$scratch/format"
grep -qx formatted "$scratch/a b.md"
CLAUDE_SKIP_TESTS=1 expect 0 bash tools/hooks/test-on-stop.sh
echo "Hook behavior passed"

(
  cd "$scratch/fixture"
  touch manage.py
  printf '\n%.0s' {1..11} | bash "$root/tools/generate-claude-md.sh" >/dev/null
  grep -q Django CLAUDE.md
  cp CLAUDE.md original
  expect 2 bash "$root/tools/generate-claude-md.sh" </dev/null
  cmp original CLAUDE.md
  mkdir .claude
  echo '{"permissions":{"allow":["Bash(*)"]}}' > .claude/settings.json
  expect 1 bash "$root/tools/audit-claude-setup.sh" --strict .
  grep -q 'unrestricted shell' "$scratch/log"
  echo '{"permissions":{"deny":true}}' > .claude/settings.json
  expect 1 bash "$root/tools/audit-claude-setup.sh" --strict .
)
expect 0 bash tools/audit-claude-setup.sh . --strict
expect 0 bash tools/estimate-cost.sh "$scratch/fixture"
grep -q 'Sonnet 4.6' "$scratch/log"
echo "Generator, estimator and auditor passed"

cat > "$scratch/bin/claude" <<'MOCK'
#!/usr/bin/env bash
set -eu
case "$*" in
  *broken*) exit 1 ;;
  *malformed*) echo 'oops'; exit 0 ;;
  *wrong*) ;;
  *good*)
    grep -q '"retryLimit":0' service.json
    echo '{"name":"queue","retryLimit":3,"enabled":true}' > service.json ;;
esac
echo '{"is_error":false,"result":"done","usage":{"input_tokens":4,"output_tokens":2},"total_cost_usd":0.002}'
MOCK
chmod +x "$scratch/bin/claude"
mkdir "$scratch/history"
bash tools/benchmark-summary.sh "$scratch/history" "$scratch/empty.md"
grep -q 'No recorded runs' "$scratch/empty.md"
csv="$scratch/history/2026-12-21.csv"
bash tools/benchmark.sh --models good,wrong,broken,malformed --runs 2 --out "$csv" >/dev/null
[[ $(grep -c ',pass$' "$csv") == 2 ]]
[[ $(grep -c ',fail$' "$csv") == 2 ]]
[[ $(grep -c ',error$' "$csv") == 4 ]]
bash tools/benchmark.sh --models good --runs 1 --plan-mode --out "$scratch/plan" >/dev/null
grep -q ',unverified$' "$scratch/plan"
printf '#!/bin/sh\ntest -f manage.py\n' > "$scratch/checks/T1"
chmod +x "$scratch/checks/T1"
bash tools/benchmark.sh --repo "$scratch/fixture" --checks "$scratch/checks" --tasks T1,T2 --runs 1 --out "$scratch/custom" >/dev/null
grep -q '^T1,.*,pass$' "$scratch/custom"
grep -q '^T2,.*,unverified$' "$scratch/custom"
expect 1 bash tools/benchmark.sh --out "$csv"
expect 1 bash tools/benchmark.sh --runs invalid --out "$scratch/invalid"
bash tools/benchmark-summary.sh "$scratch/history" "$scratch/summary.md"
grep -Fq '0.002' "$scratch/summary.md"
echo "Benchmark isolation, checks, errors, plans and summary passed"

# Muhammad Usman | GitHub MuhammadUsmanGM | 0x4D756861
# MUGM-A2D9-73BE-C618
