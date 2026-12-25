# Changelog

## 1.6 — Interview story bank and role prep

- Added `rules/interview.md` for pre-interview coaching, zero fabrication, and
  spoken-answer practice aimed at non-native English speakers.
- Added `/story-bank` to turn confirmed profile or CV evidence into 6–8 STAR-L
  stories saved privately under `workspace/interview/`, with coverage audit,
  follow-up probes, framing pivots, cue cards, and level-signal checks.
- Added `/interview-prep` to map a job description to confirmed stories, coach
  gaps honestly, and write a role-specific prep plan.
- Git-ignored candidate interview stories and prep plans in `workspace/interview/`.

## 1.5 — Long-CV pagination and overflow guard

- Made `scripts/render-pdf.sh` measure fixed-height `.page` boxes and fail when a
  page, sidebar, or main column overflows. `--allow-overflow` remains available
  for clipped-draft inspection.
- Kept the Modern Two Column sidebar on every page instead of collapsing later
  pages to a single column.
- Separated Fixed Sidebar team-card titles from their date ranges.
- Kept ATS Clean and Professional Accent certification groups with their headings
  so a lone credential cannot drop onto the next page.
- Documented long-CV (3+ pages) sidebar distribution, trailing-page rebalancing,
  and overflow recovery in the layout and render skills.

## 1.4 — Verified PDF export and fixed-sidebar layout

- Added `scripts/render-pdf.sh` for deterministic A4 PDF export across Chrome,
  Chromium, Playwright, Puppeteer, or WeasyPrint, with optional Poppler QA.
- Added a Fixed Sidebar A4 template whose sidebar continues on page 2, using
  readable 9–9.5 pt body type and shared palette tokens.
- Required a content-preservation and visual QA loop in `/render-resume`: compare
  with the source Markdown, render, extract text, inspect every page PNG, revise.
- Made `/design-resume-layout` recommend one or two layouts and two or three
  print-safe palettes from the candidate profile, CV shape, and target market.
- Expanded the curated palette library to ten print-safe sets, each defining the
  same `:root` tokens, while keeping the first recommendation to two or three
  best-fit choices.
- Fixed print CSS on the existing templates: hanging indents, clickable links,
  heading letter-spacing isolation, and shared `:root` colour tokens.
- Git-ignored generated PNG previews and text dumps in `workspace/output/`.

## 1.3 — Tool-agnostic agent layout

- Moved the shared coaching foundation from `CLAUDE.md` into `AGENTS.md`.
- Replaced `CLAUDE.md` with a one-line `@AGENTS.md` shim so Claude Code still
  loads the same instructions.
- Moved canonical skills from `.claude/skills/` to `.agents/skills/` and added a
  `.claude/skills` compatibility symlink.
- Updated validation, structural tests, and docs so Claude Code, Codex, Cursor,
  GitHub Copilot, Gemini CLI, OpenCode, and similar agents share one source of
  truth.
- Made `tests/run-behaviour.sh` honour `CAREER_CRAFT_CLI`, defaulting to
  `claude -p`.

## 1.2 — Shared coaching foundation and optional candidate profile

- Split `CLAUDE.md` into cross-pillar coaching principles, truthfulness rules, and
  shared workspace conventions.
- Moved CV-specific architecture, ATS/A4 defaults, and editorial constraints into
  `rules/cv.md` and the existing CV rules and references.
- Required every CV skill to name the CV rules and references it relies on.
- Added an optional candidate profile format in `templates/candidate-profile.md`
  and the `/build-profile` skill.
- Updated import, tailoring, audit, and related skills to offer a non-blocking
  profile update after gathering reusable context.
- Git-ignored candidate files in `workspace/input/`, `workspace/job-descriptions/`,
  `workspace/profile/`, and Markdown drafts in `workspace/output/`.

## 1.1 — Coaching-first update

- Changed refinement workflows from immediate rewriting to Diagnose → Teach →
  Elicit → Guide → Review → Demonstrate.
- Added `/coach-experience-writing` for interactive bullet practice.
- Added the Action + Scope + Impact + Evidence framework and contribution ladder.
- Added Experience questions, assessment rubric, and truthful verb guidance.
- Added a coaching framework for Personal Statements.
- Updated audit, full-resume, JD-tailoring, and cover-letter workflows to teach the
  user before producing a final draft.
- Clarified that metrics are valuable when verified but are not mandatory for every
  bullet.
- Prevented mechanical upgrades from support language to unsupported leadership.

## 1.0 — Initial release

- Added ten CV refinement, audit, tailoring, layout, and rendering skills.
- Added three A4 HTML/CSS layout templates.
- Added shared editorial, truthfulness, ATS, and tailoring rules.
