# Career Craft

A coaching-first career toolkit that interviews you before it writes, never fabricates experience, and exports print-verified A4 PDFs.

[![Validate & Test](https://github.com/allenzhong/career-craft/actions/workflows/ci.yml/badge.svg)](https://github.com/allenzhong/career-craft/actions/workflows/ci.yml)
&nbsp;·&nbsp; Works with Claude Code, Codex, Cursor, and Gemini CLI

Career Craft helps you understand, practise, and improve how you present your experience. It diagnoses the writing, explains the principle, asks for the evidence that is actually yours, and only then helps refine the draft. Markdown stays the editable source of truth. HTML/CSS is the presentation layer.

Interview preparation now sits on the same coaching foundation: `/story-bank` turns confirmed experience into reusable STAR-L stories, and `/interview-prep` maps those stories to a target job description. Workplace-English practice is still later. The shared rules, optional candidate profile, and privacy defaults already cover all three.

![Four A4 CV layouts rendered from the same sample CV: ATS Clean, Professional Accent, Modern Two Column, and Fixed Sidebar](docs/assets/layouts-showcase.png)

The four layouts above are real `/render-resume` output from one fictional sample CV, using the Sage & Ink Green palette. No personal candidate data is stored in this repository.

## How it works

The coaching loop is short on purpose. Each step leaves you with a clearer draft you can explain and reuse.

1. **`/build-profile`** — optional shared candidate profile: target role, market, confirmed evidence, and unresolved `[VERIFY]` items. Later skills read it when present and continue normally when it is absent.
2. **Draft and review** — import a PDF if needed, then audit, practise, and refine. The default sequence is Diagnose → Teach → Elicit → Guide → Review → Demonstrate. A finished rewrite comes after the teaching step, or when you explicitly ask for `direct rewrite` or `text only`.
3. **`/design-resume-layout`** — recommends one or two layouts from the CV shape and target market, plus two or three print-safe palettes from the candidate profile, personality, and industry.
4. **`/render-resume`** — writes semantic A4 HTML/CSS, then a selectable PDF. `scripts/render-pdf.sh` checks page size, extracts text, measures `.page` / `.sidebar` / `.main` overflow, and exports a PNG per page for visual QA.

For an urgent application you can still ask for a direct rewrite. The no-fabrication rules still apply.

## Works with any AI coding tool

Shared instructions live in `AGENTS.md`. Canonical skills live in `.agents/skills/`. Claude Code loads the same instructions through the one-line `CLAUDE.md` shim (`@AGENTS.md`) and discovers the same skills through the `.claude/skills` symlink, which points at `../.agents/skills`.

1. Clone the repository and open the `career-craft` folder in your agent.
2. Start the agent from the project root so it loads `AGENTS.md` and the skills.
3. Put source files in `workspace/input/` and job descriptions in `workspace/job-descriptions/` if you want the suggested layout. Other paths inside the project also work.
4. Invoke a skill by name. In Claude Code and Cursor, type `/` to see the project skills as slash commands. In Codex, Gemini CLI, Copilot, and OpenCode, ask for the skill by name, for example `audit-resume` or `use the audit-resume skill`.

```text
/import-resume @workspace/input/mira-cv.pdf
/build-profile @workspace/resumes/mira-cv.md
/audit-resume @workspace/resumes/mira-cv.md
/design-resume-layout @workspace/output/mira-refined.md
/render-resume @workspace/output/mira-refined.md
```

On Windows, Git may check the `.claude/skills` symlink out as a plain text file unless symlink support is enabled. Turn on Developer Mode, or run `git config --global core.symlinks true` before cloning. If `.claude/skills` is not a directory after clone, recreate it with `mklink /D .claude\skills ..\.agents\skills` from an elevated prompt, or copy `.agents/skills` to `.claude/skills`.

## Layouts and colour palettes

`/design-resume-layout` inspects content shape and target market, then offers one or two best-fit layouts rather than the whole catalogue.

| Layout | Template | Best fit |
| --- | --- | --- |
| ATS Clean | `ats-clean` | Online applications, conservative organisations, unknown ATS pipelines, US / big-tech / finance portals. Usually one page for early-career or sparse histories. |
| Professional Accent | `professional-accent` | Technology, finance, product, operations, and professional services. Single column with restrained colour; suitable for most one- to two-page CVs. |
| Modern Two Column | `modern-two-column` | Direct human review where compact scanning matters. Sidebar continues on every page. Keep an ATS Clean companion when parsing risk is unknown. |
| Fixed Sidebar | `fixed-sidebar` | NZ / AU / UK technology CVs reviewed by a person. 26% sidebar continues on later pages. Best for denser histories with skills, links, and a two-page story. |

![Ten curated print-safe CV colour palettes rendered on the Fixed Sidebar layout](docs/assets/palettes-showcase.png)

`/design-resume-layout` infers two or three recommended palettes from the candidate profile and lets you customise the choice or browse all ten print-safe sets in `references/layout-recipes.md`. Every curated palette keeps body text, headings, accents, and sidebar text at or above 4.5:1 contrast against the surfaces they sit on. Swap colour only through the shared `:root` tokens so geometry stays unchanged.

## Skills

| Command | Purpose |
| --- | --- |
| `/import-resume` | Convert a resume PDF into an editable Markdown source file, preserving the original wording |
| `/build-profile` | Create or update an optional shared candidate profile |
| `/refine-personal-statement` | Teach the building blocks, gather evidence, then collaboratively refine the summary |
| `/coach-experience-writing` | Practise one or two Experience bullets interactively |
| `/refine-experience` | Diagnose Experience bullets, elicit evidence, and refine after user input |
| `/refine-full-resume` | Create a learning plan, practise key fixes, then refine the complete resume |
| `/tailor-to-jd` | Teach the positioning changes before aligning the resume to a job description |
| `/audit-resume` | Diagnose and score the resume, then teach the highest-impact writing lesson |
| `/restructure-resume` | Choose, order, merge, or remove CV sections |
| `/design-resume-layout` | Recommend layouts and palettes, then create an A4 specification and text wireframe |
| `/render-resume` | Produce print-ready HTML/CSS and a verified A4 PDF using a selected layout system |
| `/write-cover-letter` | Draft a targeted cover letter grounded in resume evidence |
| `/shorten-text` | Reduce content to a requested length while preserving meaning |
| `/story-bank` | Coach confirmed experience into a reusable bank of STAR-L interview stories |
| `/interview-prep` | Map a job description to confirmed stories and write a targeted prep plan |

A typical CV path is `/import-resume` → `/build-profile` → `/audit-resume` → `/coach-experience-writing` → `/refine-personal-statement` → `/tailor-to-jd` → `/refine-full-resume` → `/restructure-resume` → `/design-resume-layout` → `/render-resume`. Then run `bash scripts/render-pdf.sh` and inspect every page PNG before submission.

For interview practice, run `/story-bank` after the profile or CV is confirmed, then `/interview-prep` against a job description. Stories and prep plans stay in `workspace/interview/` and are git-ignored.

## Starting from a PDF

Most people arrive with a PDF rather than Markdown. `/import-resume` converts it into an editable source file that every other command can read:

```text
/import-resume @workspace/input/mira-cv.pdf
```

The result is written to `workspace/resumes/mira-cv.md`. The import preserves the candidate's exact wording — it converts format, not prose — and flags anything it could not read cleanly with `[VERIFY: ...]` markers. Proofread dates, metrics, and contact details against the original before using the file.

The agent reads the PDF itself when the host tool can open PDF files. There is nothing to install for import. Scanned or image-only PDFs import the same way as text-layer files when the reader can see the page.

## Optional candidate profile

`/build-profile` can store reusable context in `workspace/profile/<name>.md`, using `templates/candidate-profile.md` as the format. The profile may hold the resume path, target role and level, target market or English variant, job-description paths, confirmed evidence, unresolved `[VERIFY]` items, and brief communication goals.

The profile is strictly optional. Every other skill reads it if present and works normally if it is absent. Do not store street address, phone number, identity numbers, or other sensitive PII in the profile.

```text
/build-profile @workspace/resumes/mira-cv.md
Target role: Frontend Engineer
Target market: New Zealand
```

## Reliable PDF export

Do not stop at HTML. Export and inspect with:

```bash
bash scripts/render-pdf.sh workspace/output/mira-refined.html workspace/output/mira-refined.pdf
```

`scripts/render-pdf.sh` auto-detects Chrome, Chromium, Playwright, Puppeteer, or WeasyPrint. It writes a selectable A4 PDF, then — when Poppler is installed — confirms page size with `pdfinfo`, extracts reading order with `pdftotext`, and writes one PNG per page with `pdftoppm`.

Fixed-height `.page` layouts (Fixed Sidebar and Modern Two Column) are measured in the browser DOM before export. If a `.page`, `.sidebar`, or `.main` / `.column` overflows its box, the script exits non-zero so text is never silently clipped. Pass `--allow-overflow` only to inspect a clipped draft. Generated PDFs, PNGs, and preview folders stay git-ignored.

## Output principles

- No fabricated facts or numbers.
- No generic one-size-fits-all profile.
- No keyword stuffing.
- No automatic conversion of `assisted` or `participated` into unsupported leadership claims.
- No assumption that every bullet needs a numerical metric.
- No skill bars, rating dots, or charts that ATS tools cannot interpret.
- Content comes before visual decoration.

## Privacy

Candidate resumes, job descriptions, profiles, interview stories, prep plans, and generated drafts are private. `.gitignore` keeps `workspace/input/`, `workspace/resumes/`, `workspace/job-descriptions/`, `workspace/profile/`, `workspace/interview/`, and `workspace/output/` out of git, including generated HTML, PDFs, PNG previews, and text dumps. The keep-files remain so those folders survive a clone.

<details>
<summary>Repository layout</summary>

```text
AGENTS.md                   Shared coaching foundation for every supported agent
CLAUDE.md                   One-line Claude Code shim that loads AGENTS.md
.agents/skills/             Canonical skill workflows
.claude/skills              Compatibility symlink to ../.agents/skills
rules/                      Shared coaching rules and CV-specific editorial rules
references/                 Detailed checklists and layout recipes
templates/                  Starter resume, candidate profile, interview formats, and HTML/CSS templates
examples/                   Before-and-after examples
docs/assets/                README layout and palette showcases
scripts/                    Project validation and deterministic PDF export
tests/                      Structural and behavioural tests
workspace/input/            Source resumes and notes (git-ignored)
workspace/job-descriptions/ Target job descriptions (git-ignored)
workspace/resumes/          Imported Markdown resumes (git-ignored)
workspace/profile/          Optional candidate profiles (git-ignored)
workspace/interview/        STAR-L stories and role prep plans (git-ignored)
workspace/output/           Generated drafts, HTML, PDFs, and page previews (git-ignored)
```

</details>

<details>
<summary>Testing</summary>

The commands are prompts, so testing splits into two tiers. See [`tests/README.md`](tests/README.md) for the full explanation.

```bash
bash scripts/validate.sh             # required files, skill frontmatter, symlink layout
bash tests/run-tests.sh              # structural: fast, deterministic, free
bash tests/run-behaviour.sh --judge  # behavioural: runs the commands, grades them
```

`tests/run-tests.sh` checks skill frontmatter, that every referenced file exists, that the README commands table matches the skills on disk, that `AGENTS.md` stays the shared coaching foundation, that `.claude/skills` resolves to `.agents/skills`, and that candidate material stays git-ignored. It wraps `scripts/validate.sh`.

`tests/run-behaviour.sh` runs the coaching commands headlessly against `tests/fixtures/poor-resume.md` and grades the responses against `tests/fixtures/poor-resume-evaluation-guide.md`. It defaults to `claude -p`; set `CAREER_CRAFT_CLI` to use another headless agent command. It costs tokens, so it is not a per-commit check.

</details>
