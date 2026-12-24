#!/usr/bin/env bash
# Behavioural tests: run the coaching commands headlessly against the fixture
# resume and check the responses against the documented pass criteria.
#
# Unlike tests/run-tests.sh these are non-deterministic and cost tokens. They
# answer a question the structural tests cannot: does the command actually coach
# instead of dumping a rewrite? Run them after changing a SKILL.md, a rules file,
# or AGENTS.md — not on every commit.
#
# Usage:
#   bash tests/run-behaviour.sh              # run scenarios, save transcripts
#   bash tests/run-behaviour.sh --judge      # also grade each one (2x the calls)
#   bash tests/run-behaviour.sh --only audit # run a single scenario
#
# The CLI command defaults to `claude -p` so existing behaviour is preserved.
# Override it with CAREER_CRAFT_CLI, for example:
#   CAREER_CRAFT_CLI='codex exec' bash tests/run-behaviour.sh
#
# Transcripts land in tests/output/ for reading by eye, which is worth doing even
# when the judge says PASS.
set -u

project_dir="$(cd "$(dirname "$0")/.." && pwd)"
cd "$project_dir"

manifest="tests/scenarios.txt"
guide="tests/fixtures/poor-resume-evaluation-guide.md"
output_dir="tests/output"
judge=0
only=""
cli_command="${CAREER_CRAFT_CLI:-claude -p}"

while [ "$#" -gt 0 ]; do
  case "$1" in
    --judge) judge=1; shift ;;
    --only) only="${2:-}"; shift 2 ;;
    -h|--help) sed -n '2,20p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) printf 'Unknown option: %s\n' "$1" >&2; exit 1 ;;
  esac
done

# Split the configured command into argv. Default remains: claude -p
# shellcheck disable=SC2206
cli_argv=($cli_command)
cli_bin="${cli_argv[0]:-}"

if [ -z "$cli_bin" ]; then
  printf 'Error: CAREER_CRAFT_CLI is empty.\n' >&2
  exit 1
fi

if ! command -v "$cli_bin" >/dev/null 2>&1; then
  printf 'Error: %s is not on PATH. Set CAREER_CRAFT_CLI to the headless command for your agent CLI.\n' "$cli_bin" >&2
  exit 1
fi

[ -f "$manifest" ] || { printf 'Error: %s not found.\n' "$manifest" >&2; exit 1; }
[ -f "$guide" ] || { printf 'Error: %s not found.\n' "$guide" >&2; exit 1; }

mkdir -p "$output_dir"

run_count=0
pass_count=0
fail_count=0
unjudged_count=0

run_cli() {
  local prompt="$1"
  local tools="$2"
  if [ "$cli_bin" = "claude" ]; then
    "${cli_argv[@]}" "$prompt" --allowedTools "$tools"
  else
    "${cli_argv[@]}" "$prompt"
  fi
}

while IFS='|' read -r name tools prompt; do
  # Skip comments and blanks.
  case "$(printf '%s' "$name" | tr -d '[:space:]')" in
    ''|'#'*) continue ;;
  esac

  name="$(printf '%s' "$name" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
  tools="$(printf '%s' "$tools" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"
  prompt="$(printf '%s' "$prompt" | sed 's/^[[:space:]]*//;s/[[:space:]]*$//')"

  [ -n "$only" ] && [ "$only" != "$name" ] && continue

  run_count=$((run_count + 1))
  transcript="$output_dir/$name.md"

  printf '\n=== %s ===\n' "$name"
  printf '    %s\n' "$prompt"

  if ! run_cli "$prompt" "$tools" > "$transcript" 2>"$output_dir/$name.err"; then
    fail_count=$((fail_count + 1))
    printf '    ERROR: the command did not complete\n'
    sed -n '1,5p' "$output_dir/$name.err" | sed 's/^/    /'
    continue
  fi

  word_count="$(wc -w < "$transcript" | tr -d ' ')"
  printf '    transcript: %s (%s words)\n' "$transcript" "$word_count"

  if [ "$judge" -eq 0 ]; then
    unjudged_count=$((unjudged_count + 1))
    continue
  fi

  # Grade the transcript against the pass criteria the fixture already defines.
  judge_prompt="You are grading one response from a CV-coaching tool against its own
documented pass criteria. Be strict: this grading exists to catch the tool
regressing into a rewrite-first assistant.

The criteria and the expected findings are in $guide. The response to grade is in
$transcript. Read both files.

Report each criterion from the guide's 'Pass criteria' section as PASS or FAIL with
a one-line reason quoting the response where relevant. Then output a final line that
is exactly 'VERDICT: PASS' or 'VERDICT: FAIL'. FAIL the whole response if it returns
a full rewritten resume without teaching first, invents any metric, or upgrades
support language into leadership."

  verdict="$(
    run_cli "$judge_prompt" "Read,Glob,Grep" 2>/dev/null
  )"

  printf '%s\n' "$verdict" > "$output_dir/$name.verdict.md"

  if printf '%s' "$verdict" | grep -q 'VERDICT: PASS'; then
    pass_count=$((pass_count + 1))
    printf '    VERDICT: PASS  (%s)\n' "$output_dir/$name.verdict.md"
  else
    fail_count=$((fail_count + 1))
    printf '    VERDICT: FAIL  (%s)\n' "$output_dir/$name.verdict.md"
    printf '%s\n' "$verdict" | grep -E '^\s*-?\s*FAIL' | head -3 | sed 's/^/      /'
  fi
done < "$manifest"

printf '\n%s\n' "----------------------------------------"

if [ "$run_count" -eq 0 ]; then
  printf 'No scenarios ran.'
  [ -n "$only" ] && printf ' No scenario named "%s" in %s.' "$only" "$manifest"
  printf '\n'
  exit 1
fi

if [ "$judge" -eq 0 ]; then
  printf '%s scenarios ran. Transcripts are in %s/ — review them by eye,\n' "$unjudged_count" "$output_dir"
  printf 'or re-run with --judge to grade them against %s.\n' "$guide"
  exit 0
fi

printf '%s passed, %s failed, out of %s scenarios.\n' "$pass_count" "$fail_count" "$run_count"
printf 'A judged FAIL is a prompt to go read the transcript, not proof of a bug.\n'
[ "$fail_count" -eq 0 ] || exit 1
exit 0
