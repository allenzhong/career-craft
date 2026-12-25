#!/usr/bin/env bash
set -eu

project_dir="$(cd "$(dirname "$0")/.." && pwd)"
status=0
canonical_skills="$project_dir/.agents/skills"
compat_skills="$project_dir/.claude/skills"

if [ ! -d "$canonical_skills" ]; then
  echo "Missing canonical skills directory: .agents/skills"
  status=1
fi

if [ ! -L "$compat_skills" ]; then
  echo ".claude/skills must be a symlink to ../.agents/skills"
  status=1
else
  link_target="$(readlink "$compat_skills")"
  if [ "$link_target" != "../.agents/skills" ]; then
    echo ".claude/skills points to '$link_target', expected '../.agents/skills'"
    status=1
  elif [ ! -d "$compat_skills/" ]; then
    echo ".claude/skills symlink does not resolve"
    status=1
  fi
fi

for skill_dir in "$canonical_skills"/*; do
  [ -d "$skill_dir" ] || continue
  skill_file="$skill_dir/SKILL.md"
  skill_name="$(basename "$skill_dir")"
  if [ ! -f "$skill_file" ]; then
    echo "Missing SKILL.md: $skill_dir"
    status=1
    continue
  fi
  if [ ! -f "$compat_skills/$skill_name/SKILL.md" ]; then
    echo "Skill not reachable through .claude/skills: $skill_name"
    status=1
  elif [ "$skill_file" -ef "$compat_skills/$skill_name/SKILL.md" ]; then
    :
  else
    echo "Skill path mismatch between .agents/skills and .claude/skills: $skill_name"
    status=1
  fi
  first_line="$(sed -n '1p' "$skill_file")"
  if [ "$first_line" != "---" ]; then
    echo "Missing frontmatter: $skill_file"
    status=1
  fi
  if ! grep -qE '^name: [a-z0-9-]+$' "$skill_file"; then
    echo "Invalid or missing name: $skill_file"
    status=1
  fi
  if ! grep -qE '^description: .+' "$skill_file"; then
    echo "Missing description: $skill_file"
    status=1
  fi
done

for required in AGENTS.md CLAUDE.md README.md rules/editorial-style.md rules/truthfulness.md rules/ats-and-layout.md rules/cv.md rules/interview.md templates/candidate-profile.md templates/story-bank.md templates/interview-prep.md templates/resume-source.md templates/ats-clean.html templates/professional-accent.html templates/modern-two-column.html templates/fixed-sidebar.html scripts/render-pdf.sh references/layout-recipes.md; do
  if [ ! -s "$project_dir/$required" ]; then
    echo "Missing required file: $required"
    status=1
  fi
done

if [ -s "$project_dir/CLAUDE.md" ]; then
  claude_shim="$(tr -d '\r' < "$project_dir/CLAUDE.md" | sed '/^[[:space:]]*$/d')"
  if [ "$claude_shim" != "@AGENTS.md" ]; then
    echo "CLAUDE.md must be the one-line shim '@AGENTS.md'"
    status=1
  fi
fi

if [ ! -x "$project_dir/scripts/render-pdf.sh" ]; then
  echo "scripts/render-pdf.sh must be executable"
  status=1
fi

story_bank_skill="$canonical_skills/story-bank/SKILL.md"
story_bank_template="$project_dir/templates/story-bank.md"
for required_phrase in 'STAR-L' 'Follow-up probes' 'Framing pivots' 'coverage audit' '5-line cue card' 'Level signal check' 'failure-learning' 'pushback-stakeholder'; do
  if [ -f "$story_bank_skill" ] && ! grep -q "$required_phrase" "$story_bank_skill"; then
    echo "story-bank skill is missing '$required_phrase'"
    status=1
  fi
done
for required_phrase in 'STAR-L' 'Follow-up probes' 'Framing pivots' 'Competency coverage matrix' '5-line cue card' 'Level signal check' 'incident-pressure' 'pushback-stakeholder'; do
  if [ -f "$story_bank_template" ] && ! grep -q "$required_phrase" "$story_bank_template"; then
    echo "story bank template is missing '$required_phrase'"
    status=1
  fi
done

if [ "$status" -eq 0 ]; then
  skill_count="$(find "$canonical_skills/" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')"
  compat_count="$(find "$compat_skills/" -mindepth 1 -maxdepth 1 -type d | wc -l | tr -d ' ')"
  if [ "$skill_count" != "$compat_count" ]; then
    echo "Skill count mismatch: .agents/skills=$skill_count .claude/skills=$compat_count"
    status=1
  else
    echo "Validation passed: $skill_count skills found."
  fi
fi

exit "$status"
