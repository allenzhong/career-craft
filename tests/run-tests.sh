#!/usr/bin/env bash
# Deterministic checks for the CareerCraft project.
#
# These test the things that can actually be wrong in a prompt-based project:
# malformed skill files, references to files that no longer exist, and drift
# between the README and the skills on disk. They do not test what the agent says
# when a command runs — see tests/run-behaviour.sh for that.
#
# Usage: bash tests/run-tests.sh
set -u

project_dir="$(cd "$(dirname "$0")/.." && pwd)"
cd "$project_dir"

pass_count=0
fail_count=0
current_group=""
canonical_skills=".agents/skills"
compat_skills=".claude/skills"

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
  find "$canonical_skills" -mindepth 1 -maxdepth 1 -type d | sort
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
group "Tool-agnostic layout"
# ---------------------------------------------------------------------------

if [ -s AGENTS.md ]; then
  pass "AGENTS.md is the shared instruction source"
else
  fail "AGENTS.md is missing or empty"
fi

claude_shim="$(tr -d '\r' < CLAUDE.md | sed '/^[[:space:]]*$/d')"
if [ "$claude_shim" = "@AGENTS.md" ]; then
  pass "CLAUDE.md is the one-line @AGENTS.md shim"
else
  fail "CLAUDE.md is not the one-line @AGENTS.md shim" "found: $claude_shim"
fi

if grep -q 'Diagnose' CLAUDE.md || grep -q 'Demonstrate' CLAUDE.md; then
  fail "CLAUDE.md still duplicates the coaching foundation"
else
  pass "CLAUDE.md does not duplicate the coaching foundation"
fi

if [ -d "$canonical_skills" ]; then
  pass ".agents/skills is the canonical skills directory"
else
  fail ".agents/skills is missing"
fi

if [ -L "$compat_skills" ]; then
  pass ".claude/skills is a symlink"
else
  fail ".claude/skills is not a symlink" "Claude Code compatibility requires .claude/skills -> ../.agents/skills"
fi

if [ -L "$compat_skills" ]; then
  link_target="$(readlink "$compat_skills")"
  if [ "$link_target" = "../.agents/skills" ]; then
    pass ".claude/skills points to ../.agents/skills"
  else
    fail ".claude/skills points to an unexpected target" "found: $link_target"
  fi
fi

if [ -d "$compat_skills/" ] && [ -f "$compat_skills/audit-resume/SKILL.md" ]; then
  pass ".claude/skills resolves from the repo root"
else
  fail ".claude/skills does not resolve to skill files"
fi

canonical_count="$(find "$canonical_skills" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')"
compat_count="$(find "$compat_skills/" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')"
if [ "$canonical_count" = "$compat_count" ] && [ "$canonical_count" -gt 0 ]; then
  pass "canonical and compatibility skill counts match ($canonical_count)"
else
  fail "canonical and compatibility skill counts differ" ".agents/skills=$canonical_count .claude/skills=$compat_count"
fi

for dir in $(skill_dirs); do
  skill_name="$(basename "$dir")"
  canonical_file="$canonical_skills/$skill_name/SKILL.md"
  compat_file="$compat_skills/$skill_name/SKILL.md"
  if [ -f "$compat_file" ] && [ "$canonical_file" -ef "$compat_file" ]; then
    pass "$skill_name is the same file through both skill paths"
  else
    fail "$skill_name does not resolve identically through .claude/skills"
  fi
done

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

# Any project-relative path mentioned in a skill, AGENTS.md, or the README must
# exist. This is what catches a deleted script or a renamed reference file.
referenced_paths="$(
  grep -ohE '(references|rules|templates|scripts|examples)/[A-Za-z0-9._-]+\.(md|sh|html)' \
    "$canonical_skills"/*/SKILL.md AGENTS.md README.md 2>/dev/null | sort -u
)"

if [ -z "$referenced_paths" ]; then
  fail "no cross-references found" "the grep pattern is probably wrong"
else
  for path in $referenced_paths; do
    if [ -e "$path" ]; then
      pass "$path exists"
    else
      fail "$path is referenced but missing" "$(grep -lE "$path" "$canonical_skills"/*/SKILL.md AGENTS.md README.md 2>/dev/null | tr '\n' ' ')"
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
  if [ -d "$canonical_skills/$command_name" ]; then
    pass "/$command_name in the README has a skill"
  else
    fail "/$command_name is documented but no skill exists" "stale README row"
  fi
done

if grep -q 'resume-refiner' README.md; then
  fail "README still uses the old resume-refiner folder name"
else
  pass "README does not use the old resume-refiner folder name"
fi

# ---------------------------------------------------------------------------
group "Workspace layout"
# ---------------------------------------------------------------------------

for workspace_dir in workspace/input workspace/output workspace/job-descriptions workspace/resumes workspace/profile workspace/interview; do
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
  workspace/output/resume.png \
  workspace/output/resume.txt \
  workspace/output/resume-preview/page-1.png \
  workspace/input/candidate.pdf \
  workspace/input/candidate.md \
  workspace/job-descriptions/role.md \
  workspace/profile/jane.md \
  workspace/interview/stories.md \
  workspace/interview/frontend-engineer-prep.md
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
  workspace/profile/.gitkeep \
  workspace/interview/.gitkeep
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

if grep -q 'Diagnose' AGENTS.md && grep -q 'Demonstrate' AGENTS.md; then
  pass "AGENTS.md keeps the six-step coaching loop"
else
  fail "AGENTS.md is missing the coaching loop"
fi

if grep -q '\[VERIFY:' AGENTS.md && grep -q 'direct rewrite' AGENTS.md; then
  pass "AGENTS.md keeps VERIFY markers and the direct-rewrite escape hatch"
else
  fail "AGENTS.md is missing VERIFY or direct-rewrite guidance"
fi

if grep -q 'references/coaching-method.md' AGENTS.md && grep -q 'rules/truthfulness.md' AGENTS.md; then
  pass "AGENTS.md points at shared coaching and truthfulness files"
else
  fail "AGENTS.md does not reference coaching-method.md and truthfulness.md"
fi

if grep -q 'rules/cv.md' AGENTS.md; then
  pass "AGENTS.md points CV tasks at rules/cv.md"
else
  fail "AGENTS.md does not point CV tasks at rules/cv.md"
fi

if grep -q 'rules/interview.md' AGENTS.md; then
  pass "AGENTS.md points interview tasks at rules/interview.md"
else
  fail "AGENTS.md does not point interview tasks at rules/interview.md"
fi

if grep -q 'Default CV architecture' AGENTS.md || grep -q 'ATS-friendly' AGENTS.md; then
  fail "AGENTS.md still contains CV-specific architecture or ATS rules"
else
  pass "AGENTS.md no longer hardcodes CV architecture or ATS rules"
fi

if grep -q 'templates/candidate-profile.md' AGENTS.md && grep -q 'workspace/profile/' AGENTS.md; then
  pass "AGENTS.md documents the optional candidate profile"
else
  fail "AGENTS.md does not document the optional candidate profile"
fi

if [ -s rules/cv.md ] && grep -q 'references/section-architecture.md' rules/cv.md; then
  pass "rules/cv.md holds CV-specific rules and points at section architecture"
else
  fail "rules/cv.md is missing or does not reference section architecture"
fi

if grep -q 'AGENTS.md' rules/cv.md; then
  pass "rules/cv.md points shared conventions at AGENTS.md"
else
  fail "rules/cv.md does not point shared conventions at AGENTS.md"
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

for required_section in \
  '## Privacy' \
  '## Identity and targets' \
  '## Confirmed evidence and stories' \
  '## Unresolved verification items' \
  '## Communication and English goals' \
  '## Notes' \
  '## Who I am and what shaped me' \
  '## Signature strengths (evidence-backed)' \
  '## Working style and best-fit environment' \
  '## Authentic positioning'
do
  if grep -q "$required_section" templates/candidate-profile.md; then
    pass "candidate profile template keeps $required_section"
  else
    fail "candidate profile template is missing '$required_section'"
  fi
done

for required_phrase in \
  'Individual craft' \
  'Team collaboration' \
  'Communication and coordination' \
  'Ownership and leadership' \
  'strong communicator' \
  'team player' \
  'passionate' \
  'fast learner' \
  'detail-oriented' \
  'self-starter' \
  'confirmed experience anchor' \
  'degrade gracefully'
do
  if grep -q "$required_phrase" templates/candidate-profile.md; then
    pass "candidate profile template mentions $required_phrase"
  else
    fail "candidate profile template is missing '$required_phrase'"
  fi
done

if grep -q 'templates/candidate-profile.md' "$canonical_skills/build-profile/SKILL.md"; then
  pass "/build-profile references the candidate profile template"
else
  fail "/build-profile does not reference templates/candidate-profile.md"
fi

if grep -q 'workspace/profile/' "$canonical_skills/build-profile/SKILL.md"; then
  pass "/build-profile writes to workspace/profile/"
else
  fail "/build-profile does not mention workspace/profile/"
fi

for required_phrase in \
  'quick mode' \
  'deep discovery mode' \
  '3–4 lightweight conversational rounds' \
  '2–3 sharp, concrete questions' \
  'What shapes you' \
  'Individual craft' \
  'Team collaboration' \
  'Communication and coordination' \
  'Energy and best-fit environment' \
  'strong communicator' \
  'team player' \
  'confirmed experience anchor' \
  'degrade gracefully' \
  'bank details'
do
  if grep -q "$required_phrase" "$canonical_skills/build-profile/SKILL.md"; then
    pass "/build-profile mentions $required_phrase"
  else
    fail "/build-profile is missing '$required_phrase'"
  fi
done

if grep -q 'templates/candidate-profile.md' README.md && grep -q 'workspace/profile/' README.md; then
  pass "README documents the profile template and runtime folder"
else
  fail "README is missing the candidate profile template or workspace/profile/"
fi

for skill_name in import-resume tailor-to-jd audit-resume refine-full-resume write-cover-letter story-bank interview-prep; do
  skill_file="$canonical_skills/$skill_name/SKILL.md"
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
  [ "$skill_name" = "story-bank" ] && continue
  [ "$skill_name" = "interview-prep" ] && continue
  skill_file="$dir/SKILL.md"
  if grep -q 'rules/cv.md' "$skill_file"; then
    pass "/$skill_name references rules/cv.md"
  else
    fail "/$skill_name does not reference rules/cv.md" "CV behaviour would depend on AGENTS.md alone"
  fi
done

# ---------------------------------------------------------------------------
group "Interview prep skills and rules"
# ---------------------------------------------------------------------------

if [ -s rules/interview.md ]; then
  pass "rules/interview.md exists and is not empty"
else
  fail "rules/interview.md is missing or empty"
fi

for required_phrase in 'Zero fabrication' 'VERIFY' 'Pre-interview practice only' 'Coaching-first loop' 'we' 'workspace/interview/'; do
  if grep -q "$required_phrase" rules/interview.md; then
    pass "rules/interview.md mentions $required_phrase"
  else
    fail "rules/interview.md is missing '$required_phrase'"
  fi
done

if grep -q 'AGENTS.md' rules/interview.md; then
  pass "rules/interview.md points shared conventions at AGENTS.md"
else
  fail "rules/interview.md does not point shared conventions at AGENTS.md"
fi

if [ -s templates/story-bank.md ]; then
  pass "templates/story-bank.md exists and is not empty"
else
  fail "templates/story-bank.md is missing or empty"
fi

for required_phrase in 'STAR-L' '90-second' '30-second' 'VERIFY' 'workspace/interview/stories.md' 'Follow-up probes' 'Framing pivots' 'Competency coverage matrix' '5-line cue card' 'Level signal check' 'incident-pressure' 'pushback-stakeholder' 'Learning'; do
  if grep -q "$required_phrase" templates/story-bank.md; then
    pass "story bank template mentions $required_phrase"
  else
    fail "story bank template is missing '$required_phrase'"
  fi
done

if [ -s templates/interview-prep.md ]; then
  pass "templates/interview-prep.md exists and is not empty"
else
  fail "templates/interview-prep.md is missing or empty"
fi

for required_phrase in 'strong' 'partial' 'not evidenced' 'VERIFY' 'workspace/interview/'; do
  if grep -q "$required_phrase" templates/interview-prep.md; then
    pass "interview prep template mentions $required_phrase"
  else
    fail "interview prep template is missing '$required_phrase'"
  fi
done

for skill_name in story-bank interview-prep; do
  skill_file="$canonical_skills/$skill_name/SKILL.md"
  if [ -s "$skill_file" ]; then
    pass "/$skill_name skill file exists"
  else
    fail "/$skill_name skill file is missing or empty"
  fi
  if grep -q 'rules/interview.md' "$skill_file"; then
    pass "/$skill_name references rules/interview.md"
  else
    fail "/$skill_name does not reference rules/interview.md"
  fi
  if grep -q 'workspace/interview/' "$skill_file"; then
    pass "/$skill_name writes under workspace/interview/"
  else
    fail "/$skill_name does not mention workspace/interview/"
  fi
  if grep -q 'rules/cv.md' "$skill_file"; then
    fail "/$skill_name references rules/cv.md" "interview sessions should stay on rules/interview.md"
  else
    pass "/$skill_name stays off CV-only rules"
  fi
done

if grep -q 'templates/story-bank.md' "$canonical_skills/story-bank/SKILL.md"; then
  pass "/story-bank references the story bank template"
else
  fail "/story-bank does not reference templates/story-bank.md"
fi

for required_phrase in 'STAR-L' 'Follow-up probes' 'Framing pivots' 'coverage audit' '5-line cue card' 'Level signal check' 'failure-learning' 'pushback-stakeholder' 'incident-pressure' 'Do not write'; do
  if grep -q "$required_phrase" "$canonical_skills/story-bank/SKILL.md"; then
    pass "/story-bank mentions $required_phrase"
  else
    fail "/story-bank is missing '$required_phrase'"
  fi
done

if grep -q 'templates/interview-prep.md' "$canonical_skills/interview-prep/SKILL.md"; then
  pass "/interview-prep references the interview prep template"
else
  fail "/interview-prep does not reference templates/interview-prep.md"
fi

if grep -q '/story-bank' README.md && grep -q '/interview-prep' README.md && grep -q 'workspace/interview/' README.md; then
  pass "README documents the interview skills and private interview folder"
else
  fail "README is missing interview skills or workspace/interview/"
fi

if grep -q 'workspace/interview/' .gitignore; then
  pass ".gitignore covers workspace/interview/"
else
  fail ".gitignore does not cover workspace/interview/"
fi

# ---------------------------------------------------------------------------
group "PDF export pipeline"
# ---------------------------------------------------------------------------

if [ -x scripts/render-pdf.sh ]; then
  pass "scripts/render-pdf.sh is executable"
else
  fail "scripts/render-pdf.sh is missing or not executable"
fi

if grep -q 'print-to-pdf' scripts/render-pdf.sh && grep -q 'pdftoppm' scripts/render-pdf.sh; then
  pass "render-pdf.sh detects a renderer and exports page PNGs"
else
  fail "render-pdf.sh is missing print-to-pdf or pdftoppm QA"
fi

if grep -q -- '--allow-overflow' scripts/render-pdf.sh && grep -q 'scrollHeight' scripts/render-pdf.sh; then
  pass "render-pdf.sh measures .page overflow and documents --allow-overflow"
else
  fail "render-pdf.sh is missing the .page overflow guard or --allow-overflow"
fi

for template in templates/ats-clean.html templates/professional-accent.html templates/modern-two-column.html templates/fixed-sidebar.html; do
  if [ -s "$template" ]; then
    pass "$template exists and is not empty"
  else
    fail "$template is missing or empty"
  fi
  if grep -q -- '--accent:' "$template" && grep -q -- '--heading:' "$template" && grep -q -- '--card-tint:' "$template" && grep -q -- '--sidebar-tint:' "$template"; then
    pass "$template exposes shared palette tokens"
  else
    fail "$template is missing shared :root palette tokens"
  fi
done

if grep -q '54.6mm' templates/fixed-sidebar.html && grep -q 'Page 2 of 2' templates/fixed-sidebar.html; then
  pass "fixed-sidebar template keeps a continuing sidebar and page-2 marker"
else
  fail "fixed-sidebar template is missing sidebar geometry or page-2 continuation"
fi

if grep -A8 '\.team-card {' templates/fixed-sidebar.html | grep -q 'display: flex' \
  && grep -A8 '\.team-card {' templates/fixed-sidebar.html | grep -q 'justify-content: space-between' \
  && grep -A8 '\.team-card {' templates/fixed-sidebar.html | grep -q 'align-items: baseline'; then
  pass "fixed-sidebar team cards separate titles from dates"
else
  fail "fixed-sidebar .team-card is missing flex title/date alignment"
fi

if grep -q 'PAGE 2: same sidebar + main split' templates/modern-two-column.html \
  && grep -q 'class="column main"' templates/modern-two-column.html \
  && ! grep -q 'single column at the full 182mm' templates/modern-two-column.html; then
  pass "modern-two-column keeps the sidebar split on later pages"
else
  fail "modern-two-column still collapses later pages to a single column"
fi

for template in templates/ats-clean.html templates/professional-accent.html; do
  if grep -q 'page-break-after: avoid' "$template" \
    && grep -q 'break-inside: avoid' "$template" \
    && grep -q 'section-compact' "$template"; then
    pass "$template keeps compact credential groups with their headings"
  else
    fail "$template is missing credential or heading page-break guards"
  fi
done

if grep -q 'scripts/render-pdf.sh' "$canonical_skills/render-resume/SKILL.md" && grep -q 'pdftoppm' "$canonical_skills/render-resume/SKILL.md"; then
  pass "/render-resume requires the PDF render and visual QA loop"
else
  fail "/render-resume does not require scripts/render-pdf.sh and PNG inspection"
fi

if grep -q 'Long CVs' "$canonical_skills/render-resume/SKILL.md" \
  && grep -q -- '--allow-overflow' "$canonical_skills/render-resume/SKILL.md" \
  && grep -q 'page 2 and page 3 sidebars' "$canonical_skills/render-resume/SKILL.md"; then
  pass "/render-resume documents long-CV overflow recovery and sidebar distribution"
else
  fail "/render-resume is missing long-CV overflow or sidebar guidance"
fi

if grep -q 'Long CVs' "$canonical_skills/design-resume-layout/SKILL.md" \
  && grep -q 'break-inside: avoid' "$canonical_skills/design-resume-layout/SKILL.md" \
  && grep -q 'scripts/render-pdf.sh' "$canonical_skills/design-resume-layout/SKILL.md"; then
  pass "/design-resume-layout documents long-CV pagination and overflow recovery"
else
  fail "/design-resume-layout is missing long-CV pagination guidance"
fi

if grep -q 'palette' "$canonical_skills/design-resume-layout/SKILL.md" && grep -q 'workspace/profile/' "$canonical_skills/design-resume-layout/SKILL.md"; then
  pass "/design-resume-layout recommends palettes from the candidate profile"
else
  fail "/design-resume-layout does not recommend profile-aware palettes"
fi

if grep -q 'two or three' "$canonical_skills/design-resume-layout/SKILL.md" && grep -q 'full library' "$canonical_skills/design-resume-layout/SKILL.md"; then
  pass "/design-resume-layout keeps palette recommendations to two or three choices"
else
  fail "/design-resume-layout does not keep palette recommendations concise"
fi

if grep -q 'Fixed Sidebar' references/layout-recipes.md && grep -q 'Sage and ink green' references/layout-recipes.md; then
  pass "layout recipes document Fixed Sidebar and curated palettes"
else
  fail "layout recipes are missing Fixed Sidebar or curated palettes"
fi

palette_count="$(grep -c -- '--sidebar-ink:' references/layout-recipes.md)"
if [ "$palette_count" -ge 8 ] && [ "$palette_count" -le 10 ]; then
  pass "layout recipes define $palette_count curated palettes"
else
  fail "layout recipes should define 8–10 curated palettes" "found $palette_count --sidebar-ink tokens"
fi

for palette_name in \
  'Sage and ink green' \
  'Deep slate and warm charcoal' \
  'Muted teal' \
  'Warm terracotta' \
  'Classic navy and mist' \
  'Steel blue and silver' \
  'Warm espresso and sand' \
  'Muted plum and stone' \
  'Forest and linen' \
  'Monochrome ink and paper'
do
  if grep -q "$palette_name" references/layout-recipes.md; then
    pass "palette library includes $palette_name"
  else
    fail "palette library is missing $palette_name"
  fi
done

for token in '--ink:' '--muted:' '--heading:' '--accent:' '--accent-deep:' '--card-tint:' '--sidebar-tint:' '--sidebar-ink:' '--rule:'; do
  token_count="$(grep -c -- "$token" references/layout-recipes.md)"
  if [ "$token_count" -ge 10 ]; then
    pass "every curated palette defines $token"
  else
    fail "palette token $token is incomplete" "found $token_count definitions"
  fi
done

# ---------------------------------------------------------------------------
group "Page overflow guard"
# ---------------------------------------------------------------------------

for fixture in tests/fixtures/overflow-balanced.html tests/fixtures/overflow-overfull.html; do
  if [ -s "$fixture" ]; then
    pass "$(basename "$fixture") exists and is not empty"
  else
    fail "$fixture is missing or empty"
  fi
done

chrome_available=0
if [ -x /usr/bin/google-chrome-stable ] || [ -x /usr/bin/google-chrome ] \
  || [ -x /usr/bin/chromium ] || [ -x /usr/bin/chromium-browser ] \
  || command -v google-chrome-stable >/dev/null 2>&1 \
  || command -v chromium >/dev/null 2>&1; then
  chrome_available=1
fi

if [ "$chrome_available" -eq 1 ]; then
  overflow_tmp="$(mktemp -d "${TMPDIR:-/tmp}/career-craft-overflow-test-XXXXXX")"
  if RENDER_PDF_QA=0 bash scripts/render-pdf.sh \
    tests/fixtures/overflow-balanced.html "$overflow_tmp/balanced.pdf" >/dev/null; then
    pass "balanced .page fixture passes the overflow guard"
  else
    fail "balanced .page fixture failed the overflow guard"
  fi

  if RENDER_PDF_QA=0 bash scripts/render-pdf.sh \
    tests/fixtures/overflow-overfull.html "$overflow_tmp/overfull.pdf" \
    >"$overflow_tmp/overfull.out" 2>"$overflow_tmp/overfull.err"; then
    fail "overfull .page fixture did not fail the overflow guard"
  else
    if grep -q 'OVERFLOW: page 1' "$overflow_tmp/overfull.err" \
      && grep -q 'overflows by' "$overflow_tmp/overfull.err"; then
      pass "overfull .page fixture fails loudly with page and pixel overflow"
    else
      fail "overfull .page fixture failed without a named overflow message" "$(cat "$overflow_tmp/overfull.err")"
    fi
  fi

  if RENDER_PDF_QA=0 bash scripts/render-pdf.sh --allow-overflow \
    tests/fixtures/overflow-overfull.html "$overflow_tmp/overfull-allow.pdf" \
    >"$overflow_tmp/allow.out" 2>"$overflow_tmp/allow.err"; then
    if grep -q -- '--allow-overflow' "$overflow_tmp/allow.err"; then
      pass "--allow-overflow renders an overfull draft after warning"
    else
      fail "--allow-overflow rendered without reporting the overflow"
    fi
  else
    fail "--allow-overflow did not render the overfull fixture" "$(cat "$overflow_tmp/allow.err")"
  fi
  rm -rf "$overflow_tmp"
else
  pass "overflow runtime checks skipped (no Chrome/Chromium on PATH)"
fi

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
  if [ -d "$canonical_skills/$command_name" ]; then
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
