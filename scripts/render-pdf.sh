#!/usr/bin/env bash
# Deterministic HTML → A4 PDF render with optional ATS/visual QA.
#
# Zero repo dependencies: uses a local headless Chrome/Chromium, Playwright,
# Puppeteer, or WeasyPrint when present. Does not install packages.
#
# Usage:
#   bash scripts/render-pdf.sh path/to/resume.html [path/to/resume.pdf]
#
# Environment:
#   CHROME_PATH     Explicit Chrome/Chromium binary
#   RENDER_PDF_QA   Set to 0 to skip pdfinfo/pdftotext/pdftoppm checks
#   RENDER_PDF_DIR  Preview directory (default: <pdf-basename>-preview beside the PDF)
set -eu

usage() {
  cat <<'EOF'
Usage: bash scripts/render-pdf.sh <resume.html> [resume.pdf]

Renders a print-ready A4 PDF with selectable text, then (when tools exist):
  pdfinfo     A4 page size and page count
  pdftotext   selectable text and reading-order dump
  pdftoppm    one PNG per page at 150 dpi for visual inspection
EOF
}

if [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ]; then
  usage
  exit 0
fi

if [ "$#" -lt 1 ]; then
  usage >&2
  exit 2
fi

html_path="$1"
if [ ! -f "$html_path" ]; then
  echo "HTML file not found: $html_path" >&2
  exit 1
fi

html_path="$(cd "$(dirname "$html_path")" && pwd)/$(basename "$html_path")"
pdf_path="${2:-${html_path%.html}.pdf}"
pdf_dir="$(dirname "$pdf_path")"
mkdir -p "$pdf_dir"
pdf_path="$(cd "$pdf_dir" && pwd)/$(basename "$pdf_path")"

preview_dir="${RENDER_PDF_DIR:-${pdf_path%.pdf}-preview}"
qa_enabled="${RENDER_PDF_QA:-1}"

file_url() {
  python3 - "$1" <<'PY'
import pathlib, sys
print(pathlib.Path(sys.argv[1]).resolve().as_uri())
PY
}

have() { command -v "$1" >/dev/null 2>&1; }

is_executable() {
  [ -n "${1:-}" ] && [ -x "$1" ]
}

# Prefer real browser binaries over PATH wrappers that pin a shared profile.
find_chrome() {
  local candidate
  if is_executable "${CHROME_PATH:-}"; then
    printf '%s\n' "$CHROME_PATH"
    return 0
  fi
  for candidate in \
    /usr/bin/google-chrome-stable \
    /usr/bin/google-chrome \
    /usr/bin/chromium \
    /usr/bin/chromium-browser \
    /usr/bin/microsoft-edge \
    /usr/bin/microsoft-edge-stable \
    "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
    "/Applications/Chromium.app/Contents/MacOS/Chromium" \
    "/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge" \
    "/mnt/c/Program Files/Google/Chrome/Application/chrome.exe" \
    "/mnt/c/Program Files (x86)/Google/Chrome/Application/chrome.exe"
  do
    if is_executable "$candidate"; then
      printf '%s\n' "$candidate"
      return 0
    fi
  done
  for candidate in google-chrome-stable google-chrome chromium chromium-browser microsoft-edge; do
    if have "$candidate"; then
      command -v "$candidate"
      return 0
    fi
  done
  return 1
}

print_install_help() {
  cat <<'EOF' >&2
No headless PDF renderer found.

Install one of the following, then re-run this script:
  • Google Chrome or Chromium (preferred)
      Debian/Ubuntu:  sudo apt-get install -y chromium-browser
      macOS:          install Google Chrome
  • Playwright Chromium
      npx playwright install chromium
  • WeasyPrint
      pip install weasyprint

Optional QA tools (recommended):
  Debian/Ubuntu:  sudo apt-get install -y poppler-utils
  macOS:          brew install poppler
EOF
}

render_with_chrome() {
  local chrome="$1"
  local html_uri="$2"
  local tmp_profile
  tmp_profile="$(mktemp -d "${TMPDIR:-/tmp}/career-craft-chrome-XXXXXX")"
  # Isolated profile: PATH wrappers sometimes pin a shared user-data-dir, which
  # makes --print-to-pdf attach to an existing browser and hang.
  if ! "$chrome" \
    --headless=new \
    --disable-gpu \
    --no-sandbox \
    --disable-dev-shm-usage \
    --no-first-run \
    --no-default-browser-check \
    --user-data-dir="$tmp_profile" \
    --no-pdf-header-footer \
    --disable-logging \
    --log-level=3 \
    --print-to-pdf="$pdf_path" \
    "$html_uri"
  then
    rm -rf "$tmp_profile"
    return 1
  fi
  rm -rf "$tmp_profile"
  [ -s "$pdf_path" ]
}

render_with_playwright() {
  local html_uri="$1"
  if have playwright; then
    playwright pdf --paper-format A4 "$html_uri" "$pdf_path"
    return
  fi
  if python3 -c "import playwright" >/dev/null 2>&1; then
    python3 - "$html_uri" "$pdf_path" <<'PY'
import sys
from playwright.sync_api import sync_playwright
uri, pdf = sys.argv[1], sys.argv[2]
with sync_playwright() as p:
    browser = p.chromium.launch()
    page = browser.new_page()
    page.goto(uri, wait_until="networkidle")
    page.pdf(path=pdf, format="A4", print_background=True, prefer_css_page_size=True)
    browser.close()
PY
    return
  fi
  return 1
}

render_with_puppeteer() {
  local html_uri="$1"
  if ! have node; then
    return 1
  fi
  node - "$html_uri" "$pdf_path" <<'JS'
const uri = process.argv[2];
const pdf = process.argv[3];
let puppeteer;
try { puppeteer = require("puppeteer"); }
catch (err) {
  try { puppeteer = require("puppeteer-core"); }
  catch (err2) { process.exit(2); }
}
(async () => {
  const browser = await puppeteer.launch({
    headless: "new",
    args: ["--no-sandbox", "--disable-dev-shm-usage"],
  });
  const page = await browser.newPage();
  await page.goto(uri, { waitUntil: "networkidle0" });
  await page.pdf({
    path: pdf,
    format: "A4",
    printBackground: true,
    preferCSSPageSize: true,
  });
  await browser.close();
})().catch((err) => {
  console.error(err);
  process.exit(1);
});
JS
}

render_with_weasyprint() {
  local html="$1"
  if have weasyprint; then
    weasyprint "$html" "$pdf_path"
    return
  fi
  if python3 -c "import weasyprint" >/dev/null 2>&1; then
    python3 - "$html" "$pdf_path" <<'PY'
import sys
from weasyprint import HTML
HTML(filename=sys.argv[1]).write_pdf(sys.argv[2])
PY
    return
  fi
  return 1
}

html_uri="$(file_url "$html_path")"
renderer=""

if chrome_bin="$(find_chrome)"; then
  echo "Renderer: Chrome/Chromium ($chrome_bin)"
  render_with_chrome "$chrome_bin" "$html_uri"
  renderer="chrome"
elif render_with_playwright "$html_uri"; then
  echo "Renderer: Playwright"
  renderer="playwright"
elif render_with_puppeteer "$html_uri"; then
  echo "Renderer: Puppeteer"
  renderer="puppeteer"
elif render_with_weasyprint "$html_path"; then
  echo "Renderer: WeasyPrint"
  renderer="weasyprint"
else
  print_install_help
  exit 1
fi

if [ ! -s "$pdf_path" ]; then
  echo "Renderer produced no PDF: $pdf_path" >&2
  exit 1
fi

echo "Wrote $pdf_path"

if [ "$qa_enabled" = "0" ]; then
  exit 0
fi

qa_status=0

if have pdfinfo; then
  echo
  echo "pdfinfo"
  pdfinfo "$pdf_path"
  page_size="$(pdfinfo "$pdf_path" | awk -F: '/^Page size:/ { print $2 }')"
  pages="$(pdfinfo "$pdf_path" | awk -F: '/^Pages:/ { gsub(/ /,"",$2); print $2 }')"
  # Chrome reports A4 as ~594.96 x 841.92 pts. Allow a small rounding band.
  if ! printf '%s\n' "$page_size" | grep -Eq '59[0-9](\.[0-9]+)? x 84[0-9](\.[0-9]+)? pts'; then
    echo "QA FAIL: expected A4 page size, got:$page_size" >&2
    qa_status=1
  else
    echo "QA: A4 page size confirmed"
  fi
  if [ -z "$pages" ] || [ "$pages" -lt 1 ]; then
    echo "QA FAIL: PDF has no pages" >&2
    qa_status=1
  else
    echo "QA: $pages page(s)"
  fi
else
  echo "QA skip: pdfinfo not found (install poppler-utils)"
fi

text_dump="${pdf_path%.pdf}.txt"
if have pdftotext; then
  echo
  echo "pdftotext"
  pdftotext -layout "$pdf_path" "$text_dump"
  if [ ! -s "$text_dump" ]; then
    echo "QA FAIL: pdftotext extracted no selectable text (PDF may be rasterized)" >&2
    qa_status=1
  else
    chars="$(wc -m < "$text_dump" | tr -d ' ')"
    echo "QA: selectable text extracted ($chars characters) → $text_dump"
    echo "----- reading order (first 40 lines) -----"
    sed -n '1,40p' "$text_dump"
    echo "----- end excerpt -----"
  fi
else
  echo "QA skip: pdftotext not found (install poppler-utils)"
fi

if have pdftoppm; then
  echo
  echo "pdftoppm"
  mkdir -p "$preview_dir"
  rm -f "$preview_dir"/page-*.png
  pdftoppm -png -r 150 "$pdf_path" "$preview_dir/page"
  png_count="$(find "$preview_dir" -maxdepth 1 -name 'page-*.png' | wc -l | tr -d ' ')"
  if [ "$png_count" -lt 1 ]; then
    echo "QA FAIL: pdftoppm wrote no PNG pages" >&2
    qa_status=1
  else
    echo "QA: wrote $png_count page PNG(s) to $preview_dir"
    find "$preview_dir" -maxdepth 1 -name 'page-*.png' | sort
    echo "Inspect every PNG for overlap, clipping, overflow, sidebar continuation, and spacing."
  fi
else
  echo "QA skip: pdftoppm not found (install poppler-utils)"
fi

# Hyperlinks stay clickable only when the renderer emits URI annotations.
if have python3; then
  uri_count="$(python3 - "$pdf_path" <<'PY'
import pathlib, sys
data = pathlib.Path(sys.argv[1]).read_bytes()
print(data.count(b"/URI"))
PY
)"
  html_links="$(grep -c 'href="http\|href="mailto:' "$html_path" || true)"
  if [ "${html_links:-0}" -gt 0 ] && [ "${uri_count:-0}" -eq 0 ]; then
    echo "QA WARN: HTML contains links but the PDF has no URI annotations" >&2
  elif [ "${uri_count:-0}" -gt 0 ]; then
    echo "QA: PDF contains $uri_count hyperlink annotation(s)"
  fi
fi

exit "$qa_status"
