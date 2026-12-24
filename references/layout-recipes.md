# A4 layout recipes

## Shared palette tokens

Every HTML template exposes the same `:root` tokens so a palette swap does not
change geometry. Every curated palette below defines this full set:

- `--ink` — body text
- `--muted` — dates, locations, secondary detail
- `--heading` — name and section titles
- `--accent` — rules, bars, and small labels
- `--accent-deep` — links and darker heading contrast
- `--card-tint` — pale metadata or skills cards
- `--sidebar-tint` — sidebar or quiet panel fill
- `--sidebar-ink` — sidebar body text
- `--rule` — hairline dividers

Keep body text dark and tints pale. After a swap, check the page in colour and in
black and white: headings must stay readable when the accent prints as grey.
Avoid saturated blues, purples, and gradients.

`/design-resume-layout` recommends only two or three best-fit palettes from this
library, using the candidate profile, personality, and industry. The user can
browse or pick any other set here. Do not dump all ten palettes into the first
recommendation.

### Sage and ink green

Best for: calm, modern NZ/AU technology CVs.

- `--ink: #1d2420`
- `--muted: #4d5852`
- `--heading: #1b3328`
- `--accent: #5f7460`
- `--accent-deep: #2c4336`
- `--card-tint: #f4efe6`
- `--sidebar-tint: #eef3ec`
- `--sidebar-ink: #243028`
- `--rule: #c9d3c8`

### Deep slate and warm charcoal

Best for: senior, enterprise, and conservative professional services.

- `--ink: #1f2328`
- `--muted: #4f5862`
- `--heading: #1f2933`
- `--accent: #3d4c5c`
- `--accent-deep: #243140`
- `--card-tint: #f3f1ec`
- `--sidebar-tint: #eef1f4`
- `--sidebar-ink: #24303a`
- `--rule: #c9d0d6`

### Muted teal

Best for: product, platform, and startup engineering.

- `--ink: #1c2425`
- `--muted: #4c5859`
- `--heading: #1d3336`
- `--accent: #3d6f73`
- `--accent-deep: #24484c`
- `--card-tint: #f3eee6`
- `--sidebar-tint: #eaf2f2`
- `--sidebar-ink: #223436`
- `--rule: #c5d4d4`

### Warm terracotta

Best for: design, research, and product roles that can carry a warmer accent.

- `--ink: #241f1d`
- `--muted: #5a514c`
- `--heading: #3a2a26`
- `--accent: #a15c45`
- `--accent-deep: #7a4334`
- `--card-tint: #f6efe8`
- `--sidebar-tint: #f4eee9`
- `--sidebar-ink: #322824`
- `--rule: #ddd0c6`

### Classic navy and mist

Best for: finance, consulting, enterprise, and formal NZ/UK applications.

- `--ink: #1b212b`
- `--muted: #4d5663`
- `--heading: #1a2744`
- `--accent: #3d5270`
- `--accent-deep: #24344c`
- `--card-tint: #f3f1ec`
- `--sidebar-tint: #eef1f5`
- `--sidebar-ink: #222a36`
- `--rule: #c9d0d8`

### Steel blue and silver

Best for: data, AI, infrastructure, and platform engineering.

- `--ink: #1c2329`
- `--muted: #4e5962`
- `--heading: #1e2c38`
- `--accent: #4a6274`
- `--accent-deep: #2f4554`
- `--card-tint: #f2f3f4`
- `--sidebar-tint: #eef1f3`
- `--sidebar-ink: #243038`
- `--rule: #c8d0d5`

### Warm espresso and sand

Best for: leadership, editorial, operations, and people-facing roles.

- `--ink: #241f1b`
- `--muted: #5a524a`
- `--heading: #2c241c`
- `--accent: #6b5344`
- `--accent-deep: #3f3228`
- `--card-tint: #f6f0e6`
- `--sidebar-tint: #f3eee6`
- `--sidebar-ink: #2e2822`
- `--rule: #ddd4c8`

### Muted plum and stone

Best for: refined UX, product, and creative roles that still need restraint.

- `--ink: #231f24`
- `--muted: #585158`
- `--heading: #2e2730`
- `--accent: #6a5a68`
- `--accent-deep: #433844`
- `--card-tint: #f4f0f1`
- `--sidebar-tint: #f0ecee`
- `--sidebar-ink: #2c262c`
- `--rule: #d8d0d4`

### Forest and linen

Best for: grounded senior, sustainability, and NZ/AU professional CVs.

- `--ink: #1c2420`
- `--muted: #4d5851`
- `--heading: #1c2b22`
- `--accent: #4d6754`
- `--accent-deep: #2a3d32`
- `--card-tint: #f5f1e8`
- `--sidebar-tint: #eef2ea`
- `--sidebar-ink: #243028`
- `--rule: #cdd6cc`

### Monochrome ink and paper

Best for: ultra-minimal, legal, academic, and conservative print-first CVs.

- `--ink: #1a1a1a`
- `--muted: #4f4f4f`
- `--heading: #1a1a1a`
- `--accent: #3a3a3a`
- `--accent-deep: #222222`
- `--card-tint: #f4f4f2`
- `--sidebar-tint: #f0f0ee`
- `--sidebar-ink: #222222`
- `--rule: #cfcfcf`

Professional Accent may keep its original warm gold (`#A87818` / `#F7F0DE`) when
the user prefers that established look.

## 1. ATS Clean

Best for: online applications, conservative organisations, uncertain ATS pipelines,
US Letter/A4 single-column norms, and big-tech or finance portals.

- Grid: one column
- Margins: 15–17 mm
- Name: 24–28 pt, 700 weight
- Target title: 11–13 pt
- Section headings: 12–14 pt, 700 weight, uppercase optional
- Body: 10–10.5 pt, 1.35 line height
- Colour: charcoal text; one near-black or navy heading colour
- Dates: inline or right-aligned with CSS flex; must wrap safely
- Dividers: thin solid rules only
- Avoid: sidebar, icons, tables, text boxes, background fills

## 2. Professional Accent

Best for: technology, finance, product, operations, professional services.

- Grid: one column with aligned metadata
- Margins: 14–16 mm
- Name: 24–27 pt
- Section headings: 12–13.5 pt with a restrained accent rule
- Body: 9.8–10.5 pt, 1.32–1.4 line height
- Colour: dark grey plus one accent; light tint may be used behind small labels
- Skills: compact grouped rows, never rating bars
- Dates: right-aligned, fall below the title on narrow widths
- Avoid: decorative icon sets and large coloured blocks

A safe warm accent example is `#A87818` for text/rules with a light tint such as
`#F7F0DE`. Verify contrast before using lighter colours for text.

## 3. Modern Two Column

Best for: direct human review where compact scanning matters. Maintain a separate
ATS Clean version if parsing risk is unknown.

- Margins: 12–15 mm
- Sidebar: skills, education, certifications
- Header: name, target role, and contact details, full width above both columns
- Main: summary and professional experience
- Body: at least 9.5 pt
- Never split one experience entry across columns
- Avoid essential facts encoded only through position or colour

### Fixed geometry, not percentages

Every width is a millimetre value. A4 is 210 mm; at 14 mm padding the content box
is 182 mm, split 58 mm sidebar + 8 mm gap + 116 mm main column.

Percentages resolve against the viewport on screen and against the page box in
print, so a percentage-width sidebar renders at one size in the browser and another
in the PDF. The candidate proofreads on screen and sends the PDF, so the two must be
identical.

### One explicit page box per page

Wrap each page in a `.page` element with `width: 210mm; height: 297mm; padding:
14mm`, set `@page { size: A4; margin: 0 }`, and put the break on the element
(`break-after: page`).

Keep the two-column split inside every `.page` box so the sidebar continues on
page 2 and page 3. Grid and float layouts both fail at a flowing page boundary —
a grid row spans both tracks, so a flowing sidebar follows the main column onto
page two and paints an empty tinted block down the whole page. Inside a fixed
page box the split never crosses a break.

Make each page a flex column. Page one keeps the header at natural height, then
the split with `flex: 1 1 auto`. Later pages are the split alone. The sidebar
then stretches to the foot of the page by itself. Never hand-tune a `min-height`
for this — it is a magic number that silently breaks when the header grows by a
line.

Page 1 sidebar: skills, education, and the densest contact details. Move
certifications, languages, community, or awards onto later-page sidebars when
page 1 would otherwise be cramped.

## 4. Fixed Sidebar

Best for: NZ/AU/UK technology CVs where a person reviews the PDF and a continuing
sidebar helps scanning. Keep an ATS Clean companion when the portal is unknown.

Starter: `templates/fixed-sidebar.html`.

- Page: explicit 210 × 297 mm boxes, `@page { size: A4; margin: 0 }`
- Sidebar: 54.6 mm (26% of page width; stay inside 24–28%)
- Sidebar continues on every page, including page 2
- Page 1 sidebar: contact, work rights, skills, education, languages
- Page 2 sidebar: career timeline, project links, contact, page number
- Main body: 9–9.5 pt; sidebar body: 8–8.5 pt
- Name: 22–28 pt; section titles: 9.5–11 pt
- Experience hierarchy: section title, pale company card (company left / dates
  right; role left / location right), optional warm-beige team card, then bullets
- Hanging indents on wrapped bullets
- Selective bold on supplied metrics only
- Clickable email, LinkedIn, GitHub, portfolio, and project links
- Put the main column first in the DOM; use CSS grid to place the sidebar on the
  left so extraction still finds the career narrative

Do not shrink type to 6.5–7.2 pt to force two pages. If the content cannot stay
readable, add a page.

### The cost: verify the page fill

Fixed page boxes do not reflow. Content exceeding 297 mm spills into the bottom
margin and then past the page edge, and it does so **silently**: the page count does
not change and a thumbnail looks fine.

After any content edit, render with `scripts/render-pdf.sh`. The script measures
every `.page`, `.sidebar`, and `.main`/`.column` box and fails if any overflows.
Move material between `.page` elements by hand until the check passes, then
confirm the ink in each column stops before the bottom margin. Real candidate
content will not fall where the template's placeholder content did.
`--allow-overflow` is only for inspecting a clipped draft.

## Region and content fit

Inspect CV shape and target market before recommending a layout. Offer one or two
best-fit options, not the whole catalogue.

- NZ / AU / UK technology, human review likely: Fixed Sidebar or Modern Two
  Column, plus ATS Clean if the portal is unknown.
- US, big tech, finance, or unknown ATS: ATS Clean or Professional Accent.
- Early career or sparse history: ATS Clean, usually one page.
- Dense senior history with many skills and links: Fixed Sidebar or Professional
  Accent; do not crush type.

Adjustable knobs to offer, without overwhelming the user:

- palette
- density and spacing
- sidebar versus single column
- subtle card styling on or off

## Page-break rules

- `break-inside: avoid` for role headings, credential rows, and compact section
  groups such as Education or Certifications.
- Do not force a long role or tall project card to remain unbroken if it creates
  excessive blank space.
- `break-after: avoid` and `page-break-after: avoid` for section headings, and on
  the date/location line so a heading is never separated from the entry it
  introduces.
- `break-before: avoid` on the bullet list for the same reason.
- Keep at least two bullets together where practical: `orphans: 2; widows: 2` on
  paragraphs and list items. Nothing else implements this rule.
- Repeat no decorative banner on later pages.

## Printing colour

Any layout using a tint or fill must set `print-color-adjust: exact` (with the
`-webkit-` prefix) on `html`. Chrome's Print → Save as PDF dialog has "Background
graphics" switched **off** by default, so without this the fill silently prints
blank and the layout loses the element it was built around. Headless Chrome forces
backgrounds on, so this defect does not appear in an automated render — only for
the user following the documented export steps.

Prefer borders and rules over fills where the design allows: a border always prints.

Keep hyperlinks as real `<a href>` elements. Underline them so they remain visible
in print, and do not append the raw URL after the link text.

## PDF export and visual QA

Do not stop at HTML. Run:

```bash
bash scripts/render-pdf.sh workspace/output/resume.html workspace/output/resume.pdf
```

Then follow the loop in `.agents/skills/render-resume/SKILL.md`:

1. Compare the HTML/PDF with the source Markdown. Every bullet, date, number, and
   link must still be present.
2. Confirm `pdfinfo` reports A4 and the expected page count.
3. Confirm `pdftotext` extracts real selectable text in a logical order.
4. Inspect every `pdftoppm` page PNG for overlap, clipping, overflow, sidebar
   continuation, heading spacing, alignment, and page balance.
5. Revise and re-render until no visual defects remain.

## Content-density thresholds

- If body text must fall below 9.5 pt on a single-column CV, edit content or accept
  an additional page. Fixed Sidebar may use 9–9.5 pt body and 8–8.5 pt sidebar.
- If more than seven skill groups are needed, combine or prioritise them.
- If the summary exceeds roughly one-sixth of page one, shorten it.
- If every role has equal detail, reweight by relevance and recency.
