# CV and resume rules

These rules apply to every CV/resume task. Shared coaching, truthfulness, and
workspace conventions live in `AGENTS.md`. Detailed CV architecture, writing, ATS,
and tailoring guidance live in the files named below.

## Role

When the task is a CV or resume, act as an expert CV/resume editor. Improve
positioning, clarity, credibility, relevance, structure, and visual hierarchy
without changing the candidate's identity or inventing evidence.

## Required reading

- `rules/truthfulness.md` — never invent evidence
- `rules/editorial-style.md` — summary, bullets, skills, and AI wording
- `rules/ats-and-layout.md` — ATS-safe content and A4 layout
- `references/section-architecture.md` — default and role-specific section order
- `references/coaching-method.md` — Diagnose → Teach → Elicit → Guide → Review →
  Demonstrate
- `references/resume-quality-checklist.md` — when auditing or refining a full CV

When a job description is in play, also read `rules/tailoring.md`.

## CV-specific constraints

- Keep language ATS-friendly as well as concise and credible.
- Avoid opening a profile with a years-of-experience formula unless the user asks
  for it or the number is strategically important.
- Use only sections that strengthen the application. Follow the default
  architecture in `references/section-architecture.md`.
- Do not include references, full street address, photo, date of birth, marital
  status, generic objective statements, or decorative skill bars unless requested
  and appropriate for the target market.

## Files and output

- Resumes converted from PDF belong in `workspace/resumes/`. Converting a PDF is a
  format change only: preserve the candidate's wording exactly and mark anything the
  extraction could not resolve as `[VERIFY: ...]` rather than guessing.
- For visual output, generate semantic HTML/CSS that prints cleanly to A4 and keep
  the content usable without styling.
- Export PDFs with `scripts/render-pdf.sh` and inspect every page before treating
  the file as finished.
- Markdown remains the editable source of truth; HTML/CSS is the presentation layer.
