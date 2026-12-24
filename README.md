# Career Craft

A coaching-first project for helping job seekers understand, practise, and improve
CV/resume writing, as well as tailoring applications, auditing content, redesigning
sections, and producing print-ready A4 layouts. It works with Claude Code, Codex,
Cursor / Grok Build, GitHub Copilot, Gemini CLI, OpenCode, and other agents that
read `AGENTS.md` and `.agents/skills/`.

The same coaching foundation is intended to support later interview-prep and
workplace-English practice. Those pillars are not in this release; the shared
rules, optional candidate profile, and privacy defaults are.

The project does not normally jump straight to a finished rewrite. It diagnoses the
writing, explains the principle, asks focused evidence questions, gives the user a
structure to try, and then reviews and refines the user's draft.

## Quick start

1. Clone or unzip the project and open the `career-craft` folder in your agent.
2. Put source files and job descriptions anywhere inside the project (the suggested
   locations are `workspace/input/` and `workspace/job-descriptions/`).
3. Start the agent from the project root so it loads `AGENTS.md` and the skills.
4. Invoke a skill by name. In Claude Code and Cursor, type `/` to see the project
   skills as slash commands. In Codex, Copilot, Gemini CLI, and OpenCode, ask for
   the skill by name, for example `audit-resume` or `use the audit-resume skill`.

Shared instructions live in `AGENTS.md`. Canonical skills live in `.agents/skills/`.
Claude Code still loads the same instructions through the one-line `CLAUDE.md` shim
(`@AGENTS.md`) and still discovers the same skills through the `.claude/skills`
symlink, which points at `../.agents/skills`.

On Windows, Git may check that symlink out as a plain text file unless symlink
support is enabled. Turn on Developer Mode, or run
`git config --global core.symlinks true` before cloning. If `.claude/skills` is not
a directory after clone, recreate it with
`mklink /D .claude\skills ..\.agents\skills` from an elevated prompt, or copy
`.agents/skills` to `.claude/skills`.

## Commands

| Command | Purpose |
| --- | --- |
| `/import-resume` | Convert a resume PDF into an editable Markdown source file |
| `/build-profile` | Create or update an optional shared candidate profile |
| `/refine-personal-statement` | Teach the building blocks, gather evidence, then collaboratively refine the summary |
| `/coach-experience-writing` | Practise one or two Experience bullets interactively |
| `/refine-experience` | Diagnose Experience bullets, elicit evidence, and refine after user input |
| `/refine-full-resume` | Create a learning plan, practise key fixes, then refine the complete resume |
| `/tailor-to-jd` | Teach the positioning changes before aligning the resume to a JD |
| `/audit-resume` | Diagnose and score the resume, then teach the highest-impact writing lesson |
| `/restructure-resume` | Choose, order, merge, or remove CV sections |
| `/design-resume-layout` | Recommend layouts and palettes, then create an A4 specification and text wireframe |
| `/render-resume` | Produce print-ready HTML/CSS and a verified A4 PDF using a selected layout system |
| `/write-cover-letter` | Draft a targeted cover letter grounded in resume evidence |
| `/shorten-text` | Reduce content to a requested length while preserving meaning |

## Optional candidate profile

`/build-profile` can store reusable context in `workspace/profile/<name>.md`, using
`templates/candidate-profile.md` as the format. The profile may hold the resume
path, target role and level, target market or English variant, job-description
paths, confirmed evidence, unresolved `[VERIFY]` items, and brief communication
goals.

The profile is strictly optional. Every other skill reads it if present and works
normally if it is absent. Do not store street address, phone number, identity
numbers, or other sensitive PII in the profile.

```text
/build-profile @workspace/resumes/jane-cv.md
Target role: Senior Frontend Developer
Target market: New Zealand
```

## Starting from a PDF

Most people arrive with a PDF rather than Markdown. `/import-resume` converts it
into an editable source file that every other command can read:

```text
/import-resume @workspace/input/jane-cv.pdf
```

or type
```text
/import-resume 
```
then drag the file in.

The result is written to `workspace/resumes/jane-cv.md`. The import preserves the
candidate's exact wording — it converts format, not prose — and flags anything it
could not read cleanly with `[VERIFY: ...]` markers for the user to check against
the original.

The agent reads the PDF itself when the host tool can open PDF files. There is
nothing to install — no poppler, no Python, no conversion tool — and scanned or
image-only PDFs import the same way as ones with a text layer when the reader can
see the page.

Because the text is transcribed rather than copied, proofread the `[VERIFY: ...]`
markers against the original before using the file. Dates, metrics, and contact
details are the places worth a second look.

Example:

```text
/refine-personal-statement @workspace/input/jane-resume.md
Target role: Senior Frontend Developer
Tone: confident, concise
```

The first response will normally explain what is working, what is unclear, ask a few
questions, and give a drafting scaffold. After the user replies with evidence or a
new attempt, the agent provides feedback and a grounded refined version.

Experience practice:

```text
/coach-experience-writing
Responsible for onboarding new team members.
```

The coach will ask what the user actually created, the scale, who was affected, and
what changed. It will not silently turn the sentence into an invented achievement.

```text
/tailor-to-jd @workspace/input/jane-resume.md @workspace/job-descriptions/frontend.md
```

```text
/design-resume-layout @workspace/output/jane-refined.md
Target market: New Zealand
Maximum length: 2 pages
```

```text
/render-resume @workspace/output/jane-refined.md
Layout: fixed sidebar
Palette: sage and ink green
```

Export a verified PDF with:

```bash
bash scripts/render-pdf.sh workspace/output/jane-refined.html workspace/output/jane-refined.pdf
```

The script writes the PDF, checks A4 size and selectable text when Poppler is
installed, and exports one PNG per page for visual inspection. Fixed-height
`.page` layouts also fail if a page or column overflows, unless you pass
`--allow-overflow` to inspect a clipped draft. Generated PDFs, PNGs, and preview
folders stay git-ignored.

Arguments may also be pasted directly after the command. When no file or text is
provided, the command asks for the minimum information required.

## Recommended learning workflow

1. `/import-resume` if the starting point is a PDF
2. `/build-profile` if you want reusable context for later sessions
3. `/audit-resume`
4. `/coach-experience-writing` on one or two representative bullets
5. `/refine-personal-statement`
6. `/tailor-to-jd`
7. `/refine-full-resume`
8. `/restructure-resume`
9. `/design-resume-layout`
10. `/render-resume`
11. Run `bash scripts/render-pdf.sh` and inspect every page PNG before submission

For an urgent application, the user can explicitly request `direct rewrite` or
`text only`. The no-fabrication rules still apply.

## Layout modes

- **ATS Clean** — single column, minimal styling, safest for automated parsing.
- **Professional Accent** — single column with restrained colour and stronger
  hierarchy; suitable for most technology, finance, product, and corporate roles.
- **Modern Two Column** — compact sidebar plus main experience column on every
  page; best when a human-readable version is appropriate. Create a separate ATS
  version when unsure.
- **Fixed Sidebar** — 26% sage sidebar that continues on every later page; best
  for NZ/AU/UK technology CVs reviewed by a person. Keep an ATS Clean companion
  when unsure.

`/design-resume-layout` recommends one or two of these from the CV shape and target
market, plus two or three print-safe palettes from the library in
`references/layout-recipes.md`. The full catalog currently holds ten curated sets.

## Output principles

- No fabricated facts or numbers.
- No generic one-size-fits-all profile.
- No keyword stuffing.
- No automatic conversion of `assisted` or `participated` into unsupported
  leadership claims.
- No assumption that every bullet needs a numerical metric.
- No skill bars, rating dots, or charts that ATS tools cannot interpret.
- Content comes before visual decoration.
- Markdown remains the editable source of truth; HTML/CSS is the presentation layer.

## Project map

```text
AGENTS.md                  Shared coaching foundation for every supported agent
CLAUDE.md                  One-line Claude Code shim that loads AGENTS.md
.agents/skills/            Canonical skill workflows
.claude/skills             Compatibility symlink to ../.agents/skills
rules/                     Shared coaching rules and CV-specific editorial rules
references/                Detailed checklists and layout recipes
templates/                 Starter resume, candidate profile, and HTML/CSS templates
examples/                  Before-and-after examples
scripts/                   Project validation and deterministic PDF export
tests/                     Structural and behavioural tests
workspace/input/           Source resumes and notes (git-ignored)
workspace/job-descriptions/ Target job descriptions (git-ignored)
workspace/resumes/         Imported Markdown resumes (git-ignored)
workspace/profile/         Optional candidate profiles (git-ignored)
workspace/output/          Generated drafts, HTML, PDFs, and page previews (git-ignored)
```

## Testing

The commands are prompts, so testing splits into two tiers — see
[`tests/README.md`](tests/README.md) for the full explanation.

```bash
bash tests/run-tests.sh              # structural: fast, deterministic, free
bash tests/run-behaviour.sh --judge  # behavioural: runs the commands, grades them
```

`tests/run-tests.sh` checks skill frontmatter, that every referenced file exists,
that the README commands table matches the skills on disk, that `AGENTS.md` stays
the shared coaching foundation, that `.claude/skills` resolves to `.agents/skills`,
and that candidate material stays git-ignored. Run it after editing the project; it
wraps `scripts/validate.sh`, so there is no need to run that separately.

`tests/run-behaviour.sh` runs the coaching commands headlessly against
`tests/fixtures/poor-resume.md` and grades the responses against the pass criteria
in `tests/fixtures/poor-resume-evaluation-guide.md` — mainly to catch the tool
regressing into a rewrite-first assistant. It defaults to `claude -p`; set
`CAREER_CRAFT_CLI` to use another headless agent command. It costs tokens and takes
about a minute per scenario, so it is not a per-commit check.
