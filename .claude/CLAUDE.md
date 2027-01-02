# cuimri.com — notes for Claude

Committed and synced across the owner's machines (macOS and Linux); only
`.claude/settings.local.json` is gitignored (per-machine by design; settings
for every machine go in `.claude/settings.json`). README.md is for humans
only; everything a human maintainer need not know (internals, rationale,
verification, agent rules) lives here. Keep it free of machine-specific
assumptions.

## Standing rule

After every message exchange that changes anything, update **README.md**
(only what a human needs: setup, writing, commands, Emacs keys, publishing)
and **this file** (internals, decisions, rationale, state, open items). Keep
both accurate rather than long: edit or remove stale lines, don't just
append. Don't put agent-facing material in README.

Second standing rule (owner, 2027-01-02): keep the site AI/LLM-friendly as
it changes. When a change warrants it, update the Markdown copies,
`/llms.txt`, `/llms-full.txt` and the `rel=alternate` links (see Build
internals). Examples:
- a new Org construct the `cuimri-md` backend renders badly;
- a new page or section that `llms.txt` should list;
- new metadata, such as a license or author details, that machine readers
  should see;
- a change to URLs.

After such changes, check the `.md` output: links resolve, no raw Org or
stray HTML.

## What the site is

Personal site of Souvik Sarkar. Audience: math-literate technical readers.
Content: math (proofs, combinatorics, game theory), code, technical writing,
essays. The owner wants it as simple as possible without being a pain to
read: reads like an Emacs buffer — monospace, a fixed column of 80 chars.

## Decisions (and why)

- 2027-01-02: Migrated from Quarto to Org. Sources in `src/`, output HTML in
  `docs/`. Chose HTML over PDF: linkable, reflows on phones, RSS, GitHub
  Pages; Org's HTML export is its strongest. "Don't mix" — no PDF output
  (the print stylesheet covers readers who want a PDF).
- Build is Emacs's own Org (`ox-publish`, `ox-html`, `oc`, `bibtex.el`), no
  MELPA packages. Hence no syntax highlighting (needs htmlize) and a small
  custom citation processor in `publish.el` (oc-basic's numeric style leaves
  the bibliography unnumbered).
- Citations render `[n]`, numbered by first appearance, with a numbered
  reference list and URLs. `.bib` files use UTF-8, not LaTeX escapes.
- Machines: macOS (15.x) and Linux (openSUSE Leap today; may change).
  Mac: Homebrew `emacs` is broken (missing libjpeg); the Makefile prefers
  `/Applications/Emacs.app/Contents/MacOS/Emacs`, else `emacs` on PATH.
  Linux: Emacs 30 compiled from source (Leap's own package is Emacs 27, too
  old). Keep instructions distro-neutral, with openSUSE (zypper) spelled
  out. `publish.el` errors out on Org < 9.6 (only 9.7.11 actually tested).
- 2027-01-02: README rewritten twice to lose the "AI/Claude smell". The
  first pass (polished first-person prose) still smelled: explaining every
  reason, softened hedges, balanced sentences. Current style: terse
  engineer's notes, commands first, fragments are fine, no rationale
  nobody asked for, no bold-label bullets; tables only for the Emacs keys.
  Keep it that way.
- README.md is the human manual (dependencies per OS, commands, writing
  conventions, Emacs keys, publishing, GitHub Pages settings), complete
  enough to set up a new machine. 2027-01-02: the owner asked for it to be
  "only for humans"; build internals, style notes, reproducibility, the
  dotfile allowlist and agent notes moved here.
- TikZ SVGs are rendered with pdflatex + `pdftocairo -svg` (`make <path>.svg`
  pattern rule). `dvisvgm --pdf` was tried and fails without Ghostscript.
  `make resume` runs latexmk in `src/resume/` and cleans byproducts.
- Build is deterministic on purpose: `org-export-time-stamp-file nil`,
  heading CUSTOM_IDs from heading text, `(random "cuimri")` seeded per
  export. Keep it that way — two `make` runs must give byte-identical `docs/`.
- URLs kept from the Quarto site: `/posts/<slug>/`, `/about.html`,
  `/index.xml` with the same GUIDs and pubDates (midnight IST).
- Dropped deliberately: Giscus comments, search, sitemap/robots, cover and
  social-card images, full-text RSS (descriptions only), About-page photo.
- 2027-01-02: Open Graph tags (title, description, url, type, site_name;
  no image) on every HTML page, filter `cuimri-open-graph`, so LinkedIn
  (the owner's main channel) shows a card.
- 2027-01-03: `make check` (owner asked for it): build, `check.py docs`,
  copy to `.check/`, build again, `diff -r`. check.py fails on leftover Org
  markup (`#+begin_`, `[[file:`/`[[http`, `[cite:`, `@@html:`; plain `[[`
  is allowed, shell code uses it), internal href/src and llms.txt targets
  missing with exact case, and og:title differing from <title> (404 and
  redirect stubs exempt). Tested by corrupting a copy of docs/: all four
  kinds caught, exit 1. `git_routine.sh` runs `make check` under `set -e`.
  About 15 s. The Makefile uses the fixed path `.check/` (gitignored as a
  dotfile) because Claude Code's safety check blocks `rm -rf $$d`.
- 2027-01-02: Categories, at the owner's request: exactly four,
  Mathematics, Software, Documentation, Philosophy (owner named them; not
  the 13 Quarto categories, which were mostly one post each, nor free
  tags). Source is Org's own `#+filetags: :software:`; shown as `:software:`
  like Org tags, after the title on the home page and after the date on a
  post, linking to `/topics/<cat>.html` (that category's posts, newest
  first). `/topics.html` lists the four pages with post counts. First built
  as one page with a section per category; the owner asked for a page
  each, the same day. Each topic page ends with "← all topics" (postamble). The list and order live in `cuimri-categories`; the build
  errors on a post with none, several or an unknown one. Judgment calls,
  Claude's defaults, owner free to move: verified-not-true = software,
  agents-md-is-rotting = documentation. Also rejected by the owner or on
  Claude's advice: Giscus (its one Discussion never got a comment; adds
  third-party JS and needs a GitHub account).
- Callouts are Org special blocks with a bold first-word label; the block
  name only sets the rule style. TOC only on long posts (`#+options: toc:2`).
- Headings stay text-sized with CSS `*`/`**` prefixes; the owner approved
  this look.
- 2027-01-02: Column tried at 66ch at the owner's request ("to see it"),
  then set back to 80ch the same day on Claude's advice, which the owner
  accepted. At 66, 42 of 399 code lines and the 78-column tables scrolled; at
  80, 7 code lines do. 80 also matches the 78-column source fill and the
  original brief ("75-80 columns, as if reading off Emacs").
- 2027-01-02: External (http/https) links open in a new tab; internal
  links, in-page anchors and mailto: do not (final-output filter
  `cuimri-new-tab-links`). Owner first asked for all links; agreed to
  external-only after Claude advised that new tabs for internal links break
  Back and remove the reader's choice.
- 2027-01-02: Hosting stays on GitHub Pages for now. Codeberg considered
  (values: non-profit, Forgejo); deferred. Claude's advice: stay, optionally
  mirror the repo to Codeberg as a second push remote; moving hosting later
  needs a `pages` branch or repo, a `.domains` file, DNS changes.
- 2027-01-02: AI-prose cleanup done at the owner's request ("don't make
  things stink of your presence"). Math corrected: triangle breakdown
  (10/20/5/0, derived and brute-force checked), first-to-fifty ("safe"
  numbers; generalization incl. T ≡ 0 mod (M+1), checked by solving the
  game), Mersenne (perfect-number link, 2047 counterexample, tighter
  bounds), pairs (no triple restatement). joy-of-useless-pursuits rewritten
  plainly, same argument, claims fixed (oil = Norway only). Framing of
  fixing-software-documentation rewritten; verified-not-true and agents-md
  edited at sentence level. Accuracy fixes in tic-tac-toe, java-code-review,
  rest-vs-soap, debugging-pods, test-automation-selenium.
- 2027-01-02: Human read-through, focused on text before images. Restored
  BrowserStack's `warning.png`/`protip.png` screenshots (the text critiques
  them; they had been replaced by the site's own callouts). Captions added to
  all tic-tac-toe grids (checked against each image; sample game verified a
  draw), grids capped at `:width 300` (small blurry PNGs). Kubernetes
  diagram got a lead-in sentence. verified-not-true captions fixed (one
  image link had been merged into its wrapped caption line). Pairs title
  uses `C(n,2)` so the index doesn't wrap inside it.
- Writing rules for any prose Claude touches here: plain declarative
  sentences; no em-dash asides, "not X but Y" flips, rule-of-three lists,
  stock words (quietly, simply, genuinely, remarkable, elegant, delve),
  signposting ("here's the thing", "the real takeaway"), punchline endings
  or aphorism blockquotes. Check facts and math by computation when
  possible. Keep the owner's argument and voice; change wording, not views.
- Refilling Org prose: `org-fill-paragraph` at fill-column 78 with
  `sentence-end-double-space nil` and a `fill-nobreak-predicate` that
  refuses breaks inside LaTeX fragments; skip paragraphs containing `\[`.
  Verify whitespace-only by comparing files with whitespace squeezed.
- 2027-01-02: "Make the site friendly for AI/LLMs": Markdown copy of every
  page, `/llms.txt`, `/llms-full.txt`, `rel=alternate` links (see Build
  internals). HTML unchanged apart from the `<link>` line (verified by
  diff). No robots.txt: without one, all crawlers are allowed, which is the
  intent; add one only if the owner wants to block or list something.
- 2027-01-02: test-automation-selenium technical fix, owner-approved. The
  dotenv failure was not "a known bug": `set_up.sh` activates a venv, but
  `bash set_up.sh` runs in a child process and each Actions `run:` step is a
  new shell, so `python3` in the next step lacked the packages. Local step now
  says `source set_up.sh`; the workflow uses `actions/setup-python@v5`
  (3.10), installs with `python -m pip`, runs with `python`;
  `actions/checkout@v2` -> `v4`; `.gitignore` step also ignores the
  `browserstack/` venv (it would have been committed by `git add --all`).
  Workflow YAML checked to parse. The screenshot still shows the old
  `python3` step, which is right: it illustrates the failure.
- 2027-01-02: No license, by the owner's choice ("it only complicates").
  Claude had suggested CC BY 4.0 for the content and MIT for the code. Don't
  raise it again unless the owner does; don't add LICENSE files.
- TOC rule: `#+options: toc:2` on posts that are long (over about 1,000
  words) or are reference guides that readers jump around in (the
  Kubernetes post). Short posts read start to finish get none.
- 2027-01-02: Reader pain points fixed at the owner's request. Home page on
  phones (< 36em): date stacks above the title instead of a 12ch column.
  PNGs wider than 800px (~80ch) are wrapped in a link to the file
  (`cuimri-zoomable-images`, width read from the PNG header; `zoom-in`
  cursor); SVGs and small PNGs are left alone. Every post ends with "← all
  posts" (`cuimri-postamble`; hidden in print). 2027-01-02: dropped from
  About, Software and Technical documentation at the owner's request; those
  are short and the nav line already links home. Claude had
  also reported that display math was clipped on phones; measurement showed
  it already scrolls (the CSS rule existed; `--hide-scrollbars` in the
  screenshots hid the cue), so nothing changed there. To test phone layout,
  use 390px iframes in a scratch page: headless Chrome has a minimum window
  width and crops narrow `--window-size` screenshots.
- 2027-01-02: About page has no bio, by the owner's choice: readers who want
  to know more follow the links. One line above the links, written by the
  owner. 2027-01-02, latest: the resume's Overview sentence, verbatim ("A
  math-minded, code-literate technical writer documenting system software
  with clarity and precision."), replacing "A real human with questionable
  decisions and shitty opinions." Keep the two in step if either changes.
  The resume keeps its Skills section on purpose: the owner treats it as a
  reason to keep those skills sharp. Don't suggest dropping it. Links, in order: Documentation (renamed
  from "Technical documentation" 2027-01-02: link, title, source
  `src/documentation.org`, URL `/documentation.html`; the old URL is a
  static redirect stub, `src/technical-documentation.html`, copied by
  root-files),
  Software, Resume (the word links the HTML page, "(PDF)" the LaTeX PDF),
  LinkedIn, Email.
  Software and the resume were published but unlinked until then.
- 2027-01-02: Resume has two sources, on purpose. `src/resume.org` gives
  `/resume.html` and `/resume.md` (web and LLM readers; listed as "Resume"
  under Pages in llms.txt, special-cased in `cuimri-write-llms`). The PDF
  stays LaTeX (`src/resume/*.tex`, `resume.cls`). Tried printing the HTML
  to PDF with headless Chrome (one page after print-only spacing); the owner
  rejected the result ("sucks"). Don't propose generating the PDF from Org
  again. Cost: edit both files when the resume changes; the wording matches
  line for line, with the dates in the Org headings. The HTML links to the
  PDF; llms.txt lists the PDF under Optional.
- Dotfiles: everything dotted is gitignored except an allowlist
  (`.gitignore`, `src/.nojekyll`, `docs/.nojekyll`, `.claude/` minus
  `settings.local.json`). `.claude/` is committed at the owner's request so
  this file syncs between machines.

## Build internals

`make` runs `emacs --batch -Q -l publish.el -f cuimri-publish` (`-Q`: no
personal config, same result everywhere). `cuimri-publish`:

1. reads `#+title`, `#+date`, `#+filetags`, `#+description` of every post
   and writes `src/index.org` (description list, newest first, with each
   post's category), `src/topics.org` (the categories, with counts) and
   `src/topics/<cat>.org` (that category's posts; projects `topic-pages`
   and `topic-pages-md`, links written with `../`);
2. runs `org-publish`: `src/*.org` and `src/posts/**/index.org` to HTML in
   `docs/`; images, `style.css`, `CNAME`, `.nojekyll`, `404.html`,
   `favicon.ico` and the resume PDF copied as-is;
3. writes `docs/index.xml` (RSS: post URL as GUID, midnight IST pubDate,
   `<category>`, description only);
4. writes `docs/llms.txt` (llmstxt.org format: posts with descriptions,
   dates and categories, pages and the four topic pages, optional links) and `docs/llms-full.txt` (every post's
   Markdown, newest first, separated by `---`).

Markdown copies: projects `pages-md`/`posts-md` export every `.org` a second
time with the derived backend `cuimri-md` (ox-md based) to `index.md` /
`<page>.md` beside the HTML. It adds a header (title, author, date, page
URL, description as blockquote); drops the TOC; writes `[^n]` footnotes,
pipe tables, fenced code with language, callouts as plain paragraphs, image
alt text from `#+caption`; makes every relative link absolute (so files stand
alone and concatenate into llms-full.txt); strips ox-md's `<a id>` heading
anchors. Citations are `[n]` plain text and a Markdown reference list (the
`cuimri` processor checks `org-export-derived-backend-p backend 'md`). Math
comes out as `$…$`/`$$…$$`; `align*` stays raw LaTeX. Every HTML page gets
`<link rel="alternate" type="text/markdown" href="…md">`. `cuimri-html-p`
is the test for "real HTML" — ox-md derives from ox-html, so filters must
not use a bare `(org-export-derived-backend-p backend 'html)`. Pitfall hit:
`url-expand-file-name` clobbers match data inside a
`replace-regexp-in-string` function; wrap it in `save-match-data`.
`.nojekyll` is what keeps Pages from rendering the `.md` files to HTML.

Post Markdown copies carry a `Topic:` header line. `publish.el` also adds
the nav line (cuimri.com, topics, about, rss), h1 title and date with the
category tag (preamble), replaces
citation output with the `cuimri` processor, sets heading CUSTOM_IDs, and
adds `target="_blank" rel="noopener"` to http(s) links, links wide PNGs
to themselves, and writes the "← all posts" postamble. `make` deletes
`docs/` and the org-publish cache (`.org-timestamps/`) first; `make clean`
also removes `src/index.org`, `src/topics.org` and `src/topics/`. The cache must go every build: Org stores its
own absolute path inside it, so after the repo folder was renamed (from
`cuimri/`, 2027-01-02) the build failed writing to the old path. Nothing is
lost, since `org-publish-use-timestamps-flag` is nil. `src/404.html` and the redirect stub use
absolute URLs. Org's `#+caption:` renders as "Figure N:"; multiple
`#+caption` lines would be concatenated, so keep each caption on one line.

## Style (src/style.css, ~150 lines)

One monospace column, 80ch; headings at text size with `*`/`**` prefixes;
light/dark by `prefers-color-scheme` (`color-mix` tints); tinted `code`/`pre`;
left rule on callouts, theorems, quotes (heavier for warning, caution,
important; dotted for proof); wide code and tables scroll sideways; images
get a white background in dark mode; print stylesheet; no web fonts, no
highlighting, MathJax only on pages with math.

## Layout pointers

- `publish.el` — all build logic (projects, preamble, citations, anchors,
  index.org, RSS, Markdown copies, llms.txt).
- `src/style.css` — all styling.
- `src/index.org`, `src/topics.org`, `src/topics/` — generated each build
  (gitignored); never edit.
- `src/images/` — kept as source, not published. `src/resume/` — only the
  PDF is published.
- TikZ figures: SVG + `.tex` source side by side in the post's `images/`.
- `git_routine.sh`, `Makefile`, `check.py`, `.claude/` at the root.

## How to verify a change

1. `make check`: no errors, 0 problems, "build is reproducible". It covers
   the old manual steps (leaked markup, exact-case internal links, llms.txt
   targets, preview titles, reproducibility). Extend check.py when a new
   kind of mistake turns up.
2. Look at it: serve `docs/` (`python3 -m http.server -d docs 8000`) and
   screenshot with headless Chrome/Chromium — macOS:
   `"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"`, Linux:
   `google-chrome` or `chromium` — with `--headless=new --hide-scrollbars
   --window-size=900,1600 --virtual-time-budget=8000 --screenshot=OUT.png
   URL`; add `--blink-settings=preferredColorScheme=0` for dark mode.
3. Before a publish, if in doubt: simulate the commit in a throwaway index
   (`GIT_INDEX_FILE=... git add -A; git write-tree; git commit-tree`) and
   `git push --dry-run origin "${C}:refs/heads/main"` (braces: zsh treats
   `$C:r` as a modifier).

## Working rules

- Don't commit or push unless asked. Publishing = push to `main`.
  GitHub Pages serves `main:/docs`: confirmed 2027-01-02 by comparing live
  https://cuimri.com files with `git show HEAD:docs/...` (identical; `gh`
  login was expired, so not via API).
- Source prose filled at 78 columns (page column 80).

## Open items

- Codeberg: owner has not yet set up SSH and GPG keys there. When they
  have, offer the mirror (second push URL on `origin`, or a `codeberg`
  remote), and document it in README's Publishing section.

- Kept on purpose, not published (2027-01-02, Claude's call when asked for
  "necessary clean-ups"; the owner can still delete them): the two
  `src/posts/*/index.pdf` essay PDFs (agents-md, verified; possibly used
  for sharing) and `src/images/` (the owner's photo, logos, LinkedIn and
  YouTube banners: personal assets, not build leftovers).
- `docs/sitemap.xml` from the Quarto site is gone (dropped on purpose); if
  Google Search Console has it registered, it will report a 404.
