# A4 layout recipes

## Shared palette tokens

Every HTML template exposes the same `:root` tokens so a palette swap does not
change geometry:

- `--accent` — rules, bars, and small labels
- `--heading` — name and section titles
- `--accent-deep` — links and darker heading contrast
- `--card-tint` — pale metadata or skills cards
- `--sidebar-tint` — sidebar or quiet panel fill
- `--ink` / `--muted` — body and secondary text

Keep body text dark and tints pale. After a swap, check the page in colour and in
black and white: headings must stay readable when the accent prints as grey.

Recommend two or three palettes from the candidate profile and CV cues, then let
the user choose. Do not lock every CV to one house colour.

### Sage and ink green

Best for: calm, modern NZ/AU technology CVs.

- `--accent: #5f7460`
- `--heading: #1b3328`
- `--accent-deep: #2c4336`
- `--card-tint: #f4efe6`
- `--sidebar-tint: #eef3ec`

### Deep slate and warm charcoal

Best for: senior, enterprise, finance, and conservative professional services.

- `--accent: #3d4c5c`
- `--heading: #1f2933`
- `--accent-deep: #243140`
- `--card-tint: #f3f1ec`
- `--sidebar-tint: #eef1f4`

### Muted teal

Best for: product, platform, and startup engineering.

- `--accent: #3d6f73`
- `--heading: #1d3336`
- `--accent-deep: #24484c`
- `--card-tint: #f3eee6`
- `--sidebar-tint: #eaf2f2`

### Warm terracotta

Best for: design, research, and product roles that can carry a warmer accent.

- `--accent: #a15c45`
- `--heading: #3a2a26`
- `--accent-deep: #7a4334`
- `--card-tint: #f6efe8`
- `--sidebar-tint: #f4eee9`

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

Confine this older two-column split to page one. Grid and float layouts both fail
at the page boundary — a grid row spans both tracks, so a flowing sidebar follows
the main column onto page two and paints an empty tinted block down the whole
page. Inside a fixed page box the split never crosses a break. Later pages in this
recipe are single column at the full 182 mm.

Make page one a flex column: header at natural height, then the split with
`flex: 1 1 auto`. The sidebar then stretches to the foot of the page by itself.
Never hand-tune a `min-height` for this — it is a magic number that silently breaks
when the header grows by a line.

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

After any content edit, render with `scripts/render-pdf.sh` and confirm the ink in
each column stops before the bottom margin. Move material between `.page` elements
by hand until it does. Real candidate content will not fall where the template's
placeholder content did.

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

- `break-inside: avoid` for role headings and short entries.
- Do not force a long role to remain unbroken if it creates excessive blank space.
- `break-after: avoid` for section headings, and on the date/location line so a
  heading is never separated from the entry it introduces.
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
