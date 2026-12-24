---
name: design-resume-layout
description: Design the page layout, sections, typography, spacing, hierarchy, colour, and page-break plan for an A4 CV while protecting ATS readability and content priority.
argument-hint: "[resume file/text] [layout mode] [target market optional]"
---

# Design Resume Layout

Design for: $ARGUMENTS

Read `rules/cv.md`, `rules/ats-and-layout.md`, `references/layout-recipes.md`, and
`references/section-architecture.md`. If a file exists under `workspace/profile/`,
read it for target role, level, market, English variant, and tone; if none exists,
continue from the CV and the user's prompt.

## Workflow

1. Inspect content shape: experience depth, bullet density, skill count, project or
   portfolio links, and career stage.
2. Inspect target region and market style from the profile or prompt. NZ/AU/UK A4
   two-page norms can carry a tasteful sidebar; US, big-tech, and finance pipelines
   usually want a tighter ATS-first single column.
3. Recommend one or two best-fit layouts from ATS Clean, Professional Accent,
   Modern Two Column, and Fixed Sidebar. Explain in one sentence why each matches
   the content and region.
4. Recommend two or three best-fit print-safe palettes from the library in
   `references/layout-recipes.md`, using profile, personality, industry, and
   region. Give a short rationale for each. Mention that the user can browse or
   pick any other set from that full library. Do not list every palette unless
   asked.
5. List only the useful knobs: palette, density/spacing, sidebar versus single
   column, and subtle card styling.
6. Define page count, grid, margins, typography, spacing, colour, section hierarchy,
   date alignment, bullet style, and page-break strategy.
7. Map each resume section to its page region.
8. Flag content that must be shortened before design can work cleanly.
9. Do not use icons, photos, charts, or skill bars for essential information.
10. For a long CV (3+ pages), plan page-by-page sidebar fill and trailing-page
    balance before rendering. See **Long CVs** below.

Stay coaching-first: diagnose the fit, teach the trade-off, then let the user
choose. Do not jump straight to a rendered file unless asked.

## Long CVs (3+ pages)

- Modern Two Column and Fixed Sidebar keep the sidebar on every `.page`. Do not
  collapse later pages to a single column.
- Put contact, skills, and education on the page 1 sidebar. Move secondary
  sidebar sections — certifications, languages, community, awards, speaking —
  onto page 2 and page 3 sidebars so page 1 does not get cramped.
- Rebalance a sparse trailing page by moving a whole role, project, or compact
  section rather than leaving a heading or two leftover lines.
- Use `break-inside: avoid` on short credential rows and compact section groups.
  Do not put `break-inside: avoid` on tall multi-bullet role or project cards;
  that leaves large blank gaps at the foot of a page.
- Keep a section heading with the first item that follows it.
- `scripts/render-pdf.sh` fails by default when a fixed-height `.page`,
  `.sidebar`, or `.main`/`.column` overflows. If it names a page and column,
  move content to the next `.page` or shorten that column, then re-render.
  `--allow-overflow` is only for inspecting a clipped draft.

## Output

1. `Content and market read`
2. `Recommended layouts` — one or two options, with why
3. `Palette options` — two or three curated choices, plus a pointer to the full
   library in `references/layout-recipes.md`
4. `Adjustable options`
5. `A4 design specification` with exact dimensions and type sizes
6. `Section map` by page and region
7. `Low-fidelity wireframe` as nested Markdown headings/lists, not ASCII art
8. `Risks and adjustments`

If the user asks for a usable visual file, continue with `/render-resume` or create
semantic HTML/CSS directly.

