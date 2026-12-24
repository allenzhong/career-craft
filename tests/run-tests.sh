#!/usr/bin/env bash
# Deterministic checks for the CareerCraft project.
#
# These test the things that can actually be wrong in a prompt-based project:
# malformed skill files, references to files that no longer exist, and drift
# between the README and the skills on disk. They do not test what Claude says
# when a command runs — see tests/run-behaviour.sh for that.
#
# Usage: bash tests/run-tests.sh
set -u

project_dir="$(cd "$(dirname "$0")/.." && pwd)"
cd "$project_dir"

pass_count=0
fail_count=0
current_group=""

group() {
  current_group="$1"
  printf '\n%s\n' "$current_group"
}

pass() {
  pass_count=$((pass_count + 1))
  printf '  ok   %s\n' "$1"
}

fail() {
  fail_count=$((fail_count + 1))
  printf '  FAIL %s\n' "$1"
  if [ "$#" -ge 2 ]; then
    printf '       %s\n' "$2"
  fi
}

skill_dirs() {
  find .claude/skills -mindepth 1 -maxdepth 1 -type d | sort
}

# Strip YAML frontmatter so body-only checks do not match the description field.
skill_body() {
  awk 'NR > 1 && /^---$/ { found = 1; next } found' "$1"
}

# ---------------------------------------------------------------------------
group "Project validation (scripts/validate.sh)"
# ---------------------------------------------------------------------------

if validate_output="$(bash scripts/validate.sh 2>&1)"; then
  pass "validate.sh passes"
else
  fail "validate.sh reports problems" "$validate_output"
fi

# ---------------------------------------------------------------------------
group "Skill frontmatter"
# ---------------------------------------------------------------------------

for dir in $(skill_dirs); do
  skill_name="$(basename "$dir")"
  file="$dir/SKILL.md"

  [ -f "$file" ] || continue

  declared_name="$(grep -m1 '^name:' "$file" | sed 's/^name:[[:space:]]*//')"
  if [ "$declared_name" = "$skill_name" ]; then
    pass "$skill_name: name matches directory"
  else
    fail "$skill_name: name does not match directory" "frontmatter says '$declared_name'"
  fi

  # The closing --- must exist or the whole file is read as frontmatter.
  if [ "$(grep -c '^---$' "$file")" -ge 2 ]; then
    pass "$skill_name: frontmatter is closed"
  else
    fail "$skill_name: frontmatter is not closed" "expected a second '---' line"
  fi

  if grep -q '^argument-hint:' "$file"; then
    pass "$skill_name: declares argument-hint"
  else
    fail "$skill_name: missing argument-hint" "users see this as the slash-command placeholder"
  fi

  if skill_body "$file" | grep -q '^# '; then
    pass "$skill_name: body has a heading"
  else
    fail "$skill_name: body has no H1 heading"
  fi

  if skill_body "$file" | grep -q '\$ARGUMENTS'; then
    pass "$skill_name: body uses \$ARGUMENTS"
  else
    fail "$skill_name: body never uses \$ARGUMENTS" "the command cannot receive input"
  fi
done

# ---------------------------------------------------------------------------
group "Cross-references resolve"
# ---------------------------------------------------------------------------

# Any project-relative path mentioned in a skill, CLAUDE.md, or the README must
# exist. This is what catches a deleted script or a renamed reference file.
referenced_paths="$(
  grep -ohE '(references|rules|templates|scripts|examples)/[A-Za-z0-9._-]+\.(md|sh|html)' \
    .claude/skills/*/SKILL.md CLAUDE.md README.md 2>/dev/null | sort -u
)"

if [ -z "$referenced_paths" ]; then
  fail "no cross-references found" "the grep pattern is probably wrong"
else
  for path in $referenced_paths; do
    if [ -e "$path" ]; then
      pass "$path exists"
    else
      fail "$path is referenced but missing" "$(grep -lE "$path" .claude/skills/*/SKILL.md CLAUDE.md README.md 2>/dev/null | tr '\n' ' ')"
    fi
  done
fi

# ---------------------------------------------------------------------------
group "README matches skills on disk"
# ---------------------------------------------------------------------------

readme_commands="$(grep -oE '^\| `/[a-z-]+`' README.md | tr -d '|` /' | sort -u)"

for dir in $(skill_dirs); do
  skill_name="$(basename "$dir")"
  if printf '%s\n' "$readme_commands" | grep -qx "$skill_name"; then
    pass "/$skill_name is documented in the README table"
  else
    fail "/$skill_name is missing from the README commands table"
  fi
done

for command_name in $readme_commands; do
  if [ -d ".claude/skills/$command_name" ]; then
    pass "/$command_name in the README has a skill"
  else
    fail "/$command_name is documented but no skill exists" "stale README row"
  fi
done

# ---------------------------------------------------------------------------
group "Workspace layout"
# ---------------------------------------------------------------------------

for workspace_dir in workspace/input workspace/output workspace/job-descriptions workspace/resumes workspace/profile; do
  if [ -f "$workspace_dir/.gitkeep" ]; then
    pass "$workspace_dir/ is kept in git"
  else
    fail "$workspace_dir/.gitkeep is missing" "the folder will vanish on clone"
  fi
done

# Candidate material must never be committed by accident.
for ignored in \
  workspace/resumes/candidate.md \
  workspace/resumes/candidate.pdf \
  workspace/output/resume.pdf \
  workspace/output/resume.html \
  workspace/output/resume.md \
  workspace/input/candidate.pdf \
  workspace/input/candidate.md \
  workspace/job-descriptions/role.md \
  workspace/profile/jane.md
do
  if git check-ignore -q "$ignored" 2>/dev/null; then
    pass "$ignored is git-ignored"
  else
    fail "$ignored is NOT git-ignored" "candidate data could be committed"
  fi
done

# Keep-files must remain trackable so empty workspace folders survive a clone.
for keep in \
  workspace/input/.gitkeep \
  workspace/output/.gitkeep \
  workspace/job-descriptions/.gitkeep \
  workspace/resumes/.gitkeep \
  workspace/profile/.gitkeep
do
  if git check-ignore -q "$keep" 2>/dev/null; then
    fail "$keep is git-ignored" "the folder will vanish on clone"
  else
    pass "$keep remains trackable"
  fi
done

# ---------------------------------------------------------------------------
group "Shared foundation and CV split"
# ---------------------------------------------------------------------------

if grep -q 'Diagnose' CLAUDE.md && grep -q 'Demonstrate' CLAUDE.md; then
  pass "CLAUDE.md keeps the six-step coaching loop"
else
  fail "CLAUDE.md is missing the coaching loop"
fi

if grep -q '\[VERIFY:' CLAUDE.md && grep -q 'direct rewrite' CLAUDE.md; then
  pass "CLAUDE.md keeps VERIFY markers and the direct-rewrite escape hatch"
else
  fail "CLAUDE.md is missing VERIFY or direct-rewrite guidance"
fi

if grep -q 'references/coaching-method.md' CLAUDE.md && grep -q 'rules/truthfulness.md' CLAUDE.md; then
  pass "CLAUDE.md points at shared coaching and truthfulness files"
else
  fail "CLAUDE.md does not reference coaching-method.md and truthfulness.md"
fi

if grep -q 'rules/cv.md' CLAUDE.md; then
  pass "CLAUDE.md points CV tasks at rules/cv.md"
else
  fail "CLAUDE.md does not point CV tasks at rules/cv.md"
fi

if grep -q 'Default CV architecture' CLAUDE.md || grep -q 'ATS-friendly' CLAUDE.md; then
  fail "CLAUDE.md still contains CV-specific architecture or ATS rules"
else
  pass "CLAUDE.md no longer hardcodes CV architecture or ATS rules"
fi

if grep -q 'templates/candidate-profile.md' CLAUDE.md && grep -q 'workspace/profile/' CLAUDE.md; then
  pass "CLAUDE.md documents the optional candidate profile"
else
  fail "CLAUDE.md does not document the optional candidate profile"
fi

if [ -s rules/cv.md ] && grep -q 'references/section-architecture.md' rules/cv.md; then
  pass "rules/cv.md holds CV-specific rules and points at section architecture"
else
  fail "rules/cv.md is missing or does not reference section architecture"
fi

if grep -q '## Default architecture' references/section-architecture.md; then
  pass "section architecture keeps the default CV section list"
else
  fail "references/section-architecture.md is missing the default CV architecture"
fi

# ---------------------------------------------------------------------------
group "Candidate profile skill and template"
# ---------------------------------------------------------------------------

if [ -s templates/candidate-profile.md ]; then
  pass "templates/candidate-profile.md exists and is not empty"
else
  fail "templates/candidate-profile.md is missing or empty"
fi

for required_phrase in 'Resume file path' 'Target role' 'English variant' 'VERIFY' 'street address' 'optional'; do
  if grep -qi "$required_phrase" templates/candidate-profile.md; then
    pass "candidate profile template mentions $required_phrase"
  else
    fail "candidate profile template is missing '$required_phrase'"
  fi
done

if grep -q 'templates/candidate-profile.md' .claude/skills/build-profile/SKILL.md; then
  pass "/build-profile references the candidate profile template"
else
  fail "/build-profile does not reference templates/candidate-profile.md"
fi

if grep -q 'workspace/profile/' .claude/skills/build-profile/SKILL.md; then
  pass "/build-profile writes to workspace/profile/"
else
  fail "/build-profile does not mention workspace/profile/"
fi

if grep -q 'templates/candidate-profile.md' README.md && grep -q 'workspace/profile/' README.md; then
  pass "README documents the profile template and runtime folder"
else
  fail "README is missing the candidate profile template or workspace/profile/"
fi

for skill_name in import-resume tailor-to-jd audit-resume refine-full-resume write-cover-letter; do
  skill_file=".claude/skills/$skill_name/SKILL.md"
  if grep -q 'templates/candidate-profile.md' "$skill_file"; then
    pass "/$skill_name offers a candidate profile update"
  else
    fail "/$skill_name does not offer a candidate profile update"
  fi
done

# ---------------------------------------------------------------------------
group "CV skills reference CV rules"
# ---------------------------------------------------------------------------

for dir in $(skill_dirs); do
  skill_name="$(basename "$dir")"
  [ "$skill_name" = "build-profile" ] && continue
  skill_file="$dir/SKILL.md"
  if grep -q 'rules/cv.md' "$skill_file"; then
    pass "/$skill_name references rules/cv.md"
  else
    fail "/$skill_name does not reference rules/cv.md" "CV behaviour would depend on CLAUDE.md alone"
  fi
done

# ---------------------------------------------------------------------------
group "Test fixtures"
# ---------------------------------------------------------------------------

for fixture in tests/fixtures/poor-resume.md tests/fixtures/poor-resume-evaluation-guide.md; do
  if [ -s "$fixture" ]; then
    pass "$(basename "$fixture") exists and is not empty"
  else
    fail "$fixture is missing or empty"
  fi
done

# The evaluation guide suggests commands; each must still exist.
guide_commands="$(grep -oE '^/[a-z-]+' tests/fixtures/poor-resume-evaluation-guide.md | tr -d '/' | sort -u)"
for command_name in $guide_commands; do
  if [ -d ".claude/skills/$command_name" ]; then
    pass "evaluation guide references /$command_name"
  else
    fail "evaluation guide references /$command_name, which no longer exists"
  fi
done

guide_fixtures="$(grep -oE '@tests/fixtures/[A-Za-z0-9._-]+' tests/fixtures/poor-resume-evaluation-guide.md | tr -d '@' | sort -u)"
for path in $guide_fixtures; do
  if [ -e "$path" ]; then
    pass "evaluation guide fixture path $path resolves"
  else
    fail "evaluation guide points at missing fixture $path"
  fi
done

# ---------------------------------------------------------------------------
printf '\n%s\n' "----------------------------------------"
if [ "$fail_count" -eq 0 ]; then
  printf 'All %s checks passed.\n' "$pass_count"
  exit 0
fi

printf '%s passed, %s failed.\n' "$pass_count" "$fail_count"
exit 1
