"""Check the built site in docs/.  Run by `make check`; exits 1 on any problem.

- leftover Org markup in the HTML pages and Markdown copies
- internal links and llms.txt entries pointing at files that don't exist
  (exact case: GitHub Pages is case-sensitive, macOS is not)
- link-preview titles that differ from the page title
"""

import glob
import html
import os
import re
import sys

SITE = "https://cuimri.com"
docs = sys.argv[1] if len(sys.argv) > 1 else "docs"
os.chdir(docs)
problems = []

# Org syntax that should never reach the output.  [[ alone is not enough:
# shell code uses it.
LEAKS = re.compile(r"#\+begin_|#\+end_|\[\[(?:file|https?):|\[cite[:/]|@@html:")


def exists_exact(path):
    """True if PATH exists with exactly this case, on any filesystem."""
    parts = os.path.normpath(path).split(os.sep)
    here = "."
    for part in parts:
        if part in ("", "."):
            continue
        try:
            if part not in os.listdir(here):
                return False
        except (FileNotFoundError, NotADirectoryError):
            return False
        here = os.path.join(here, part)
    return True


def target(page_dir, href):
    """The file an internal href points at, relative to docs/."""
    href = href.split("#")[0].split("?")[0]
    path = href.lstrip("/") if href.startswith("/") else os.path.join(page_dir, href)
    path = os.path.normpath(path) if path else ""
    if path in ("", ".") or href.endswith("/"):
        path = os.path.join(path, "index.html")
    return path


pages = sorted(glob.glob("**/*.html", recursive=True))
copies = sorted(glob.glob("**/*.md", recursive=True))

for f in pages + copies:
    text = open(f, encoding="utf-8").read()
    for m in LEAKS.finditer(text):
        line = text.count("\n", 0, m.start()) + 1
        problems.append(f"{f}:{line}: leftover Org markup {m.group(0)!r}")

for f in pages:
    text = open(f, encoding="utf-8").read()
    for href in re.findall(r'(?:href|src)="([^"]+)"', text):
        if re.match(r"[a-z][a-z0-9+.-]*:", href) or href.startswith("#"):
            continue
        path = target(os.path.dirname(f), href)
        if not exists_exact(path):
            problems.append(f"{f}: broken link {href}")
    # Redirect stubs and the 404 page carry no link preview.
    if f == "404.html" or 'http-equiv="refresh"' in text:
        continue
    title = re.search(r"<title>(.*?)</title>", text, re.S)
    og = re.search(r'<meta property="og:title" content="([^"]*)"', text)
    if not og:
        problems.append(f"{f}: no og:title")
    elif not title or html.unescape(title.group(1).strip()) != html.unescape(og.group(1)):
        problems.append(f"{f}: og:title differs from <title>")

for url in re.findall(r"\]\((" + re.escape(SITE) + r"/[^)]*)\)",
                      open("llms.txt", encoding="utf-8").read()):
    path = url[len(SITE) + 1:]
    if not exists_exact(path or "index.html"):
        problems.append(f"llms.txt: {url} does not exist")

for p in problems:
    print(p)
print(f"check: {len(pages)} pages, {len(copies)} Markdown copies, "
      f"{len(problems)} problem(s)")
sys.exit(1 if problems else 0)
