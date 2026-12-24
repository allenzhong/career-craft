---
name: render-resume
description: Convert a refined Markdown resume into semantic, print-ready A4 HTML/CSS and a verified PDF using ATS-clean, professional-accent, modern-two-column, or fixed-sidebar layout.
argument-hint: "[resume Markdown file] [layout mode] [palette or accent optional]"
---

# Render Resume

Render: $ARGUMENTS

Read `rules/cv.md`, `rules/ats-and-layout.md`, `rules/truthfulness.md`,
`references/layout-recipes.md`, and the source resume. Use the relevant starter in
`templates/` as a structural reference. If a file exists under `workspace/profile/`,
read it for target-market, tone, and palette context; if none exists, continue.

If layout or palette is unspecified, recommend two or three best-fit palettes from
the library in `references/layout-recipes.md`, then confirm before rendering
unless the user already chose. The user may browse the full library there.

## Required behaviour

1. Preserve the source content and claims; presentation changes must not create new
   content.
2. Generate a new `.html` file with embedded CSS and semantic headings/lists.
3. Use `@page { size: A4; }`, print-safe margins, predictable page breaks, and no
   remote font dependency.
4. If the layout uses any tint or fill, set `print-color-adjust: exact` on `html`.
   Chrome's print dialog disables background graphics by default, so the fill
   otherwise prints blank for the user even though it renders on screen.
5. Swap palettes only through the shared `:root` tokens in
   `references/layout-recipes.md`.
6. Ensure contact details, dates, and links remain selectable text. Use real
   `<a href>` links for email, LinkedIn, GitHub, portfolio, and project URLs.
7. Use restrained colour with sufficient contrast; body text stays dark.
8. Avoid essential content in page headers/footers, icons, pseudo-elements, tables,
   or background images. Page numbers in a continuing sidebar are allowed when they
   are real text.
9. Keep the refined Markdown source as the editable source of truth.

## Content-preservation and visual QA loop

Do not declare the PDF finished after writing HTML. Repeat this loop until it
passes:

1. **Zero-content-loss check** against the source Markdown. Every bullet, date,
   number, employer, qualification, and link must still be present. Do not silently
   drop a sidebar item or a wrapped line.
2. **Deterministic PDF generation** with
   `bash scripts/render-pdf.sh <html> <pdf>`.
3. **Automated checks** from that script: `pdfinfo` for A4 and page count,
   `pdftotext` for selectable text and reading order, and `pdftoppm -png -r 150`
   for every page. For Fixed Sidebar and Modern Two Column, the script also
   measures every `.page`, `.sidebar`, and `.main`/`.column` box and exits
   non-zero if any overflow. Read the named page and column, move content to the
   next `.page` or rebalance that sidebar, and re-render. Use `--allow-overflow`
   only to inspect a clipped draft.
4. **Visual inspection of every page PNG.** Check overlap, clipping, overflow,
   sidebar balance and continuation on every later page, heading spacing,
   alignment, hanging indents, and page balance. Revise the HTML and re-render
   until no visual defects remain.

## Long CVs (3+ pages)

- Keep the Modern Two Column and Fixed Sidebar split on every `.page`.
- Distribute secondary sidebar sections (certifications, languages,
  community/awards) onto page 2 and page 3 sidebars so page 1 is not cramped.
- Rebalance a sparse trailing page. Avoid `break-inside: avoid` on tall
  role or project cards.
- Keep compact credential groups together so a Certifications heading cannot sit
  alone at the foot of a page.
- If `scripts/render-pdf.sh` reports `.page` overflow, split or rebalance the
  named page before treating the PDF as finished.

If no renderer is installed, give the script's install instructions and still
deliver the HTML. Do not invent a PDF.

## Deliverables

- Print-ready HTML file
- Verified A4 PDF when a renderer is available
- Page PNG previews used for inspection, kept out of git
- Short export note: `bash scripts/render-pdf.sh`, or browser print to PDF, A4,
  scale 100%, headers/footers off
- Any unresolved overflow or layout warnings

