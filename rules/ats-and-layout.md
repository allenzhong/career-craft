# ATS and layout rules

Keep CV language concise, credible, ATS-friendly, and confident without hype.

## Content and parsing

- Use standard headings such as Professional Summary, Skills, Experience,
  Education, Certifications, and Projects.
- Keep employer, title, location, and dates as real text.
- Avoid placing essential information in headers, footers, images, icons, charts,
  or text boxes.
- Avoid skill-rating bars, dot scales, star ratings, and logos.
- Spell out uncommon abbreviations on first use.
- Use exact JD terminology only when factually supported.
- Keep email, LinkedIn, GitHub, portfolio, and project URLs as real selectable
  links.

## A4 layout

- Page size: A4 (210 × 297 mm), unless the user or target market asks for US Letter.
- Default margins: 13–17 mm; never sacrifice readability merely to fit one page.
- Body text: approximately 9.5–11 pt on single-column CVs; Fixed Sidebar may use
  9–9.5 pt body and 8–8.5 pt sidebar. Headings 12–16 pt on single-column layouts;
  name 20–28 pt.
- Line height: approximately 1.25–1.45.
- Use one professional font family or a restrained two-font pairing.
- Use consistent vertical spacing and date alignment.
- Keep a heading with at least the first item that follows it.
- Avoid a single orphan bullet at the top of a page where practical.
- Wrapped bullets use a hanging indent so continuation lines align with the text.

## Length

- One page: early-career candidates or short, tightly relevant histories.
- Two pages: experienced candidates with relevant evidence.
- More than two pages only when the domain, seniority, academic record, or user
  requirement justifies it.

## Visual hierarchy

Colour, weight, spacing, and alignment should clarify information, not decorate it.
Maintain sufficient contrast. Use an accent colour sparingly for headings, rules,
or small labels, never for long body text.

Recommend two or three palettes from the library in `references/layout-recipes.md`
using the candidate profile and CV cues. The user may browse the full library.
Swap only the shared `:root` tokens.

## PDF export

HTML is not the finished CV. Export with `scripts/render-pdf.sh`, then check:

- zero content loss against the source Markdown
- A4 size, selectable text, and clickable links
- no `.page` overflow on Fixed Sidebar or Modern Two Column (`scripts/render-pdf.sh`
  fails by default; `--allow-overflow` is only for a clipped draft)
- every page PNG for overlap, clipping, overflow, and sidebar continuation on
  every later page

Revise and re-render until those checks pass.
