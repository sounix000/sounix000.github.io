# cuimri.com

This is the source of my website, [cuimri.com](https://cuimri.com). I write
posts in Org, Emacs turns them into plain HTML, and GitHub Pages serves the
result from the `docs/` folder on `main`.

## Setting up a new machine

The build needs Emacs 29 or newer (its bundled Org is recent enough), Make,
and Git with an SSH key on GitHub. Python 3 is handy for previewing the site
locally. LaTeX and Poppler are only for the resume PDF and for redrawing
TikZ figures. There are no Emacs packages to install, and no Node, Quarto or
Pandoc. MathJax draws the math in the reader's browser.

On macOS I use the Emacs.app cask, because Homebrew's `emacs` formula was
broken on my Mac. The Makefile picks up the app by itself.

```sh
brew install --cask emacs
xcode-select --install              # make and git, if missing
brew install python poppler         # optional
brew install --cask mactex-no-gui   # optional, for LaTeX
```

On openSUSE Leap:

```sh
sudo zypper install make git python3
# optional, for LaTeX and figures:
sudo zypper install texlive-latex-bin texlive-pgf texlive-standalone \
    texlive-amsfonts texlive-latexmk poppler-tools
```

Leap ships Emacs 27, which is too old, so I build Emacs 30 from source. If
it isn't the first `emacs` on the PATH, tell make where it is with
`make EMACS=/usr/local/bin/emacs`. The Flathub Emacs should work too, though
I haven't tried it: `make EMACS="flatpak run org.gnu.emacs"`.

Other distributions have the same tools under slightly different names:

```sh
sudo apt install emacs-nox make git python3 texlive-latex-extra \
    texlive-pictures latexmk poppler-utils                 # Debian, Ubuntu
sudo dnf install emacs-nox make git python3 texlive-scheme-medium \
    latexmk poppler-utils                                  # Fedora
```

Then clone, check the Org version, and build:

```sh
git clone git@github.com:sounix000/sounix000.github.io.git cuimri
cd cuimri
emacs --batch --eval '(progn (require (quote org)) (princ org-version))'
make
make serve    # preview at http://localhost:8000, Ctrl-C to stop
```

The version check has to print 9.6 or later. I last tested everything with
Emacs 30.2, Org 9.7.11 and TeX Live 2025.

## What's where

Everything I edit lives in `src/`. `docs/` is the built site, and I never
touch it by hand.

```
src/
  about.org, software.org, documentation.org   pages
  resume.org                                   the resume as a web page
  resume/                                      the resume as LaTeX, for the PDF
  posts/<slug>/index.org                       a post
  posts/<slug>/images/                         its images
  posts/<slug>/references.bib                  its bibliography, if it has one
  style.css                                    the stylesheet
docs/                                          the built site
Makefile, publish.el                           the build
```

A post at `src/posts/<slug>/index.org` ends up at
`https://cuimri.com/posts/<slug>/`. The list on the home page, the topics
page and each topic's own page are generated from the posts, along with the
RSS feed and the Markdown copies for AI tools (`llms.txt` and friends). None
of those are written by hand.

## Writing a post

Make a folder under `src/posts/` named the way the URL should read,
lowercase with hyphens, and put an `index.org` in it:

```org
#+title: Title of the post
#+date: 2027-01-31
#+filetags: :mathematics:
#+description: One line for the home page and the feed.

* First section

Prose, filled at 78 columns with M-q. Inline math \(a^2 + b^2 = c^2\),
and display math:

\[ \sum_{k=1}^{n} k = \frac{n(n+1)}{2} \]

#+begin_src python
print("code")
#+end_src
```

All four header lines are required. The date orders the home page. The tag
is the post's topic and has to be one of `:mathematics:`, `:software:`,
`:documentation:` or `:philosophy:`; the build stops on anything else. For a
table of contents on a long post, add `#+options: toc:2`. If the post cites
anything, add `#+bibliography: references.bib`.

A few conventions:

- Headings get their anchors from their text, so `* The file` becomes
  `#the-file`. Renaming a heading breaks links to it.
- Math goes in `\( \)` inline and `\[ \]` on its own line. An environment
  like `align*` stands alone, outside `\[ \]`.
- Inline code is `=this=` or `~this~`. Code blocks use `#+begin_src LANG`,
  and program output `#+begin_example`. There's no syntax highlighting.
- Callouts and theorems are Org blocks that open with a bold label. The
  block names I use are note, tip, important, warning, caution, theorem,
  lemma, claim, corollary, definition and proof.

  ```org
  #+begin_theorem
  *Theorem.* Let \(n > 1\). ...
  #+end_theorem
  ```

- Footnotes are `[fn:1]` in the text and `[fn:1] Text.` at the end.
- Citations look like `[cite:@key]` or `[cite:@a;@b]` and show up as [1] and
  [1, 2]. End the post with a `* References` heading and
  `#+print_bibliography:` under it. Keep `.bib` files in UTF-8: `Gödel`, not
  `G{\"o}del`.
- Images go in the post's `images/` folder and are linked as
  `[[file:images/name.png]]`. A `#+caption:` line above the link adds a
  caption, and `#+attr_html: :width 300` limits the width. Screenshots wider
  than the column link to their full-size file on their own.
- Links are `[[https://example.com][text]]`, or
  `[[file:../other-slug/index.org][text]]` for another post. Links to other
  sites open in a new tab.

### TikZ figures

I keep a figure's TikZ source next to it as `images/<name>.tex`, holding just
the `tikzpicture` and any `\usetikzlibrary` lines, and link the SVG from the
post. After changing the `.tex`, I redraw the SVG and commit it:

```sh
make src/posts/<slug>/images/<name>.svg
```

Building the site itself never needs LaTeX.

### Pages and the resume

Pages in `src/` work like posts without a date. Nothing lists them
automatically, so a new page needs a link from the About page.

The resume exists twice with the same text: `src/resume.org` is the web
page and `src/resume/souvik_sarkar_resume.tex` is the PDF. When it changes,
I edit both, run `make resume` for the PDF, then `make`.

## Commands

```sh
make                 # build the site into docs/
make serve           # build, then preview at http://localhost:8000
make resume          # rebuild the resume PDF from its LaTeX
make src/posts/<slug>/images/<name>.svg    # redraw one TikZ figure
make clean           # delete the build
./git_routine.sh     # build, commit everything as "Updates", push
```

`git_routine.sh` stops before committing if the build fails.

## Emacs keys

These are plain Org bindings, nothing custom. `C-` is Control and `M-` is
Meta, which is Option on a Mac and Alt on Linux.

| Keys | Does |
|---|---|
| `TAB`, `S-TAB` | fold the heading at point, or the whole file |
| `M-RET` | new heading or list item at the same level |
| `M-←`, `M-→` | promote or demote a heading or list item |
| `M-q` | refill the paragraph (set the width once with `C-u 78 C-x f`) |
| `C-c C-,` | insert a block: `src`, `quote`, `example`, or type `theorem`, `tip` |
| `C-c '` | edit the code block at point in its own mode, and again to return |
| `C-c C-l` | insert or edit a link |
| `C-c C-o` | follow the link at point |
| `C-c C-x f` | insert a footnote, or jump between it and its text |
| `C-c C-x @` | insert a citation from the post's bibliography |
| `C-c C-x C-l` | preview LaTeX in the buffer (needs LaTeX) |
| `C-c C-x C-v` | show or hide images inline |
| `C-c \|` | make a table |
| `C-c C-c` | realign the table at point |

Build with `make`, not with Org's export menu (`C-c C-e`). The site's
settings live in `publish.el`, and the menu doesn't load it.

## Publishing

GitHub Pages serves `docs/` from `main` as https://cuimri.com. My routine is
to edit in `src/`, run `make` and check it prints no errors, look at the
changed pages with `make serve`, then commit everything, `docs/` included,
and push:

```sh
git add -A
git commit -m "Describe the change"
git push origin main
```

`./git_routine.sh` does the build and all three steps in one go, with the
message "Updates". The site updates a minute or two after the push, and the
repository's Actions tab shows the progress under "pages build and
deployment".

A build with no source changes leaves `docs/` exactly as it was, so the
`docs/` part of a commit only ever shows real changes.

### If the repository ever has to be set up again

GitHub's settings for this are already done. For a new repository, go to
Settings, then Pages, then "Build and deployment": deploy from a branch,
branch `main`, folder `/docs`, custom domain `cuimri.com`, and tick "Enforce
HTTPS". The files `src/CNAME` (which holds `cuimri.com`) and `src/.nojekyll`
must stay, since the build copies them into `docs/`. At the registrar, the
domain's apex `A` records point at GitHub Pages: 185.199.108.153,
185.199.109.153, 185.199.110.153 and 185.199.111.153. GitHub's "Managing a
custom domain" page has the details.
