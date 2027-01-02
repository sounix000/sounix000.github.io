# cuimri.com

Source for https://cuimri.com. Org files in `src/`, built by Emacs into
`docs/`, served by GitHub Pages from `main`.

## Setup

Needs Emacs 29+ (for Org 9.6+), make, git and Python 3 (for `make check`
and `make serve`).
LaTeX and poppler only for the resume PDF and TikZ figures.

macOS:

```sh
brew install --cask emacs        # the Homebrew formula is broken; the Makefile finds Emacs.app
xcode-select --install
brew install python poppler
brew install --cask mactex-no-gui
```

openSUSE Leap ships Emacs 27, too old. Build Emacs 30 from source, then:

```sh
sudo zypper install make git python3 texlive-latex-bin texlive-pgf \
    texlive-standalone texlive-amsfonts texlive-latexmk poppler-tools
```

Debian/Ubuntu, Fedora:

```sh
sudo apt install emacs-nox make git python3 texlive-latex-extra \
    texlive-pictures latexmk poppler-utils
sudo dnf install emacs-nox make git python3 texlive-scheme-medium \
    latexmk poppler-utils
```

If the right Emacs isn't first on PATH: `make EMACS=/usr/local/bin/emacs`.

```sh
git clone git@github.com:sounix000/sounix000.github.io.git cuimri
cd cuimri
emacs --batch --eval '(progn (require (quote org)) (princ org-version))'  # 9.6+
make serve                                                                # localhost:8000
```

Last tested with Emacs 30.2, Org 9.7.11, TeX Live 2025.

## Layout

```
src/
  about.org, software.org, documentation.org
  resume.org                     resume, web version
  resume/                        resume, LaTeX version (PDF)
  posts/<slug>/index.org
  posts/<slug>/images/
  posts/<slug>/references.bib
  style.css
docs/                            built site, don't edit
Makefile, publish.el, check.py   the build and its checks
```

The home page, topic pages, RSS feed, `llms.txt` and the `.md` copies are
all generated.

## Commands

```sh
make                 # build into docs/
make serve           # build and serve at localhost:8000
make resume          # resume PDF from LaTeX
make src/posts/<slug>/images/<name>.svg    # redraw a TikZ figure
make check           # build, check links and output, rebuild, compare
make clean
./git_routine.sh     # make check, commit everything as "Updates", push
```

## Posts

`src/posts/<slug>/index.org`, slug in lowercase-with-hyphens.

```org
#+title: Title of the post
#+date: 2027-01-31
#+filetags: :mathematics:
#+description: One line for the home page and the feed.

* First section

Inline math \(a^2 + b^2 = c^2\), display math:

\[ \sum_{k=1}^{n} k = \frac{n(n+1)}{2} \]

#+begin_src python
print("code")
#+end_src
```

All four header lines are required. The tag is one of `:mathematics:`,
`:software:`, `:documentation:`, `:philosophy:`, or the build fails.
Optional: `#+options: toc:2` for long posts, `#+bibliography: references.bib`.

Fill prose at 78 columns.

- Heading anchors come from the heading text (`* The file` is `#the-file`),
  so renaming a heading breaks links to it.
- `\( \)` inline, `\[ \]` display. `align*` goes outside `\[ \]`.
- `=code=` inline, `#+begin_src LANG` for blocks, `#+begin_example` for
  output. No syntax highlighting.
- Callouts: `#+begin_tip`, then a bold label: `*Tip.* ...`. Same for note,
  important, warning, caution, theorem, lemma, claim, corollary,
  definition, proof.
- Footnotes: `[fn:1]`.
- Citations: `[cite:@key]`, `[cite:@a;@b]`, shown as [1], [1, 2]. End with
  `* References` and `#+print_bibliography:`. `.bib` files in UTF-8.
- Images in `images/`, linked as `[[file:images/name.png]]`. `#+caption:`
  and `#+attr_html: :width 300` go on the lines above.
- Links: `[[https://example.com][text]]`, and
  `[[file:../other-slug/index.org][text]]` for another post.

TikZ figures: source in `images/<name>.tex` (only the `tikzpicture`), link
the `.svg`, redraw with `make src/posts/<slug>/images/<name>.svg`, commit
the SVG.

Pages are `src/*.org` without a date. Link new ones from About.

The resume text lives in both `src/resume.org` and
`src/resume/souvik_sarkar_resume.tex`. Edit both, `make resume`, `make`.

## Emacs keys

Stock Org bindings.

| Keys | |
|---|---|
| `TAB`, `S-TAB` | fold heading, fold file |
| `M-RET` | new heading or item |
| `M-←`, `M-→` | promote, demote |
| `M-q` | refill paragraph (`C-u 78 C-x f` sets the width) |
| `C-c C-,` | insert block |
| `C-c '` | edit code block in its own mode, and back |
| `C-c C-l` | insert or edit link |
| `C-c C-o` | open link |
| `C-c C-x f` | footnote |
| `C-c C-x @` | citation |
| `C-c C-x C-l` | preview LaTeX (needs LaTeX) |
| `C-c C-x C-v` | toggle inline images |
| `C-c \|` | new table |
| `C-c C-c` | realign table |

Build with `make`, not `C-c C-e`. The export menu doesn't load
`publish.el`.

## Publishing

`make check`, look with `make serve`, then commit everything including
`docs/` and push to `main`. Or run `./git_routine.sh`, which stops if the
check fails. Pages picks it up in a minute or two (Actions tab).

Same sources build the same `docs/`, byte for byte, so `docs/` diffs are
real changes.

GitHub Pages settings, for a fresh repo: Settings → Pages, deploy from
branch `main`, folder `/docs`, custom domain `cuimri.com`, enforce HTTPS.
Keep `src/CNAME` and `src/.nojekyll`. DNS: apex `A` records
185.199.108.153, 185.199.109.153, 185.199.110.153, 185.199.111.153.
