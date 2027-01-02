# [cuimri.com](https://cuimri.com)

Website of Souvik Sarkar. Posts are written in Org, exported to static HTML
by Emacs, and served by GitHub Pages from the `docs/` folder of `main`.

## Quick start on a new machine

    git clone git@github.com:sounix000/sounix000.github.io.git cuimri
    cd cuimri
    # install the dependencies below, then:
    emacs --batch --eval '(progn (require (quote org)) (princ org-version))'
                    # must print 9.6 or later
    make            # build docs/
    make serve      # preview at http://localhost:8000 (Ctrl-C to stop)

To publish: edit sources in `src/`, run `make`, commit, push `main` (details
in [Publishing](#publishing)).

## Dependencies

The build needs only Emacs (with its bundled Org), Make and Git. Everything
else is optional and named by the task that needs it.

| Tool | Needed for | Tested with |
|---|---|---|
| GNU Emacs ≥ 29 (bundles Org ≥ 9.6) | the build | Emacs 30.2, Org 9.7.11 |
| GNU Make | running the build | 3.81 |
| Git, with an SSH key on GitHub | publishing | 2.39 |
| Python 3 | optional: `make serve` (local preview) | 3.11 |
| LaTeX: pdfTeX, TikZ (`pgf`), `standalone`, `amsfonts`, `latexmk` | optional: `make resume`, re-rendering TikZ figures | TeX Live 2025 |
| Poppler (`pdftocairo`) | optional: re-rendering TikZ figures | — |

No Emacs packages from MELPA, no Node, no Quarto, no Pandoc. Math is drawn
by MathJax in the reader's browser; nothing is downloaded at build time.

### Installing

macOS (Homebrew):

    brew install --cask emacs               # Emacs.app
    xcode-select --install                  # make, git (if not present)
    brew install python poppler             # optional
    brew install --cask mactex-no-gui       # optional: LaTeX

The Makefile uses `/Applications/Emacs.app/Contents/MacOS/Emacs` if it
exists, else `emacs` on the PATH. (Homebrew's `emacs` formula was broken on
this Mac, hence the app.)

openSUSE Leap:

    sudo zypper install make git python3
    sudo zypper install texlive-latex-bin texlive-pgf texlive-standalone \
        texlive-amsfonts texlive-latexmk poppler-tools    # optional

Leap 15.x ships Emacs 27, which is too old. Use Emacs 30 compiled from
source and make sure it is the `emacs` found first on the PATH
(`command -v emacs; emacs --version`), or run `make
EMACS=/usr/local/bin/emacs`. Flathub's Emacs should also work, untested
(`flatpak install flathub org.gnu.emacs`, then `make EMACS="flatpak run
org.gnu.emacs"`).

Other Linux distributions: the same tools under their names, e.g.
Debian/Ubuntu `sudo apt install emacs-nox make git python3 texlive-latex-extra
texlive-pictures latexmk poppler-utils`; Fedora `sudo dnf install emacs-nox
make git python3 texlive-scheme-medium latexmk poppler-utils`. Then check the
Emacs version as above.

## Where things are

    src/                  everything you edit
      about.org, software.org, technical-documentation.org    pages
      resume.org          the resume as a web page
      posts/<slug>/index.org         one post
      posts/<slug>/images/           its images
      posts/<slug>/references.bib    its bibliography, if it cites anything
      style.css           the stylesheet
      resume/             the resume as LaTeX, for the PDF
    docs/                 the built site; never edit by hand
    Makefile, publish.el  the build

`src/posts/<slug>/index.org` is served at `https://cuimri.com/posts/<slug>/`,
`src/about.org` at `/about.html`, the RSS feed at `/index.xml`. The post
list on the home page, the topics page (`/topics.html`) and one page per
category (`/topics/<category>.html`) are generated from the posts; don't
write them by hand.

For AI tools and other programs, the build also writes a Markdown copy of
every page (`/posts/<slug>/index.md`, `/about.md`), an index of them at
`/llms.txt`, and all posts in one file at `/llms-full.txt`. Nothing to do by
hand; they follow the Org sources.

## Commands

| Command | Does |
|---|---|
| `make` | rebuild the whole site into `docs/` |
| `make serve` | `make`, then serve the site at http://localhost:8000 |
| `make resume` | typeset `src/resume/souvik_sarkar_resume.tex` to its PDF |
| `make src/posts/<slug>/images/<name>.svg` | re-render a TikZ figure from the `.tex` beside it |
| `make clean` | remove the built site |
| `./git_routine.sh` | `make`, then `git add .`, commit as "Updates", push `main`; stops if the build fails |

## Writing a post

Create `src/posts/<slug>/index.org`. The slug is the URL; use lowercase and
hyphens. Minimal post:

    #+title: Title of the post
    #+date: 2027-01-31
    #+filetags: :mathematics:
    #+description: One line for the home page and the RSS feed.

    * First section
    Prose, filled at 78 columns (M-q). Inline math \(a^2 + b^2 = c^2\),
    display math:

    \[ \sum_{k=1}^{n} k = \frac{n(n+1)}{2} \]

    #+begin_src python
    print("code")
    #+end_src

The header lines, in full:

| Keyword | Required | Effect |
|---|---|---|
| `#+title:` | yes | page title, home-page entry, feed item |
| `#+date:` | yes | `YYYY-MM-DD`; orders the home page, dates the feed item |
| `#+filetags:` | yes | the post's category: exactly one of `:mathematics:`, `:software:`, `:documentation:`, `:philosophy:`; the build stops otherwise |
| `#+description:` | yes | the line under the title on the home page and in the feed |
| `#+options: toc:2` | no | table of contents, two levels; use on long posts |
| `#+bibliography: references.bib` | no | enables citations (see below) |

Conventions:

- **Headings.** `*` is a section, `**` a subsection. Each heading gets a
  link anchor from its text (`* The file` → `#the-file`), so renaming a
  heading breaks links to it.
- **Math.** `\( \)` inline, `\[ \]` display. A multi-line environment stands
  on its own, not inside `\[ \]`:

      \begin{align*}
      a &= b \\
        &= c
      \end{align*}

- **Code.** `=inline code=` or `~inline code~`; blocks with
  `#+begin_src LANG` or `#+begin_example` for output. There is no syntax
  highlighting.
- **Callouts and theorem-like statements** are Org blocks that start with a
  bold label:

      #+begin_theorem
      *Theorem.* Let \(n > 1\). ...
      #+end_theorem

  Names in use: `note`, `tip`, `important`, `warning`, `caution`, `theorem`,
  `lemma`, `claim`, `corollary`, `definition`, `proof`.
- **Footnotes.** `[fn:1]` in the text, `[fn:1] Text.` at the end of the post.
- **Citations.** With `#+bibliography: references.bib` in the header, cite as
  `[cite:@key]` or `[cite:@a;@b]`; they show as `[1]`, `[1, 2]`. End the
  post with:

      * References

      #+print_bibliography:

  Write `.bib` files in UTF-8 (`Gödel`, not `G{\"o}del`).
- **Images.** Put the file in the post's `images/` and link it as
  `[[file:images/name.png]]`. A `#+caption: Text` line just above adds a
  caption; `#+attr_html: :width 300` above it limits the width. PNGs wider
  than the column (screenshots) link to their full-size file by themselves.
- **Links.** `[[https://example.com][text]]`; to another post,
  `[[file:../other-slug/index.org][text]]`. Links to other sites open in a
  new tab by themselves.

### TikZ figures

Keep the TikZ source as `images/<name>.tex` (just the `tikzpicture`, plus any
`\usetikzlibrary` lines) and link the SVG from the post:
`[[file:images/<name>.svg]]`. After editing the `.tex`:

    make src/posts/<slug>/images/<name>.svg

Commit the SVG too; building the site never needs LaTeX.

### Pages and the resume

Pages (`src/*.org`) work like posts without a date. Nothing lists them
automatically: the About page links to each one, so add a link there for a
new page. The resume has two sources with the same text: `src/resume.org`
is the web page (`/resume.html`), and `src/resume/souvik_sarkar_resume.tex`
is the PDF (`/resume/souvik_sarkar_resume.pdf`). About links to both. To
change the resume, edit both files, run `make resume` for the PDF, then
`make`.

## Emacs keys for writing

Standard Org bindings (Org 9.7), nothing custom. `C-` is Control, `M-` is
Meta (Option on macOS, Alt on Linux).

| Keys | Does |
|---|---|
| `TAB` / `S-TAB` | fold or unfold the heading at point / the whole file |
| `M-RET` | new heading or list item at the same level |
| `M-←` / `M-→` | promote / demote a heading or list item |
| `M-q` | refill the paragraph (set `fill-column` to 78: `C-u 78 C-x f`) |
| `C-c C-,` | insert a block (`src`, `quote`, `example`, or type `theorem`, `tip`, …) |
| `C-c '` | edit the source block at point in its own mode; `C-c '` again to return |
| `C-c C-l` | insert or edit a link |
| `C-c C-o` | follow the link at point |
| `C-c C-x f` | insert a footnote, or jump between reference and definition |
| `C-c C-x @` | insert a citation (`[cite:@key]`) from the post's bibliography |
| `C-c C-x C-l` | preview LaTeX fragments as images in the buffer (needs LaTeX) |
| `C-c C-x C-v` | show or hide images inline |
| `C-c \|` | create a table |
| `C-c C-c` | in a table: realign it |

Build with `make`, not with Org's export menu (`C-c C-e`): the site's
settings live in `publish.el`, which the menu doesn't load.

## Publishing

GitHub Pages serves `docs/` on branch `main` as https://cuimri.com.

1. Edit sources under `src/`.
2. Run `make` and check that it prints no errors.
3. Run `make serve` and look at the changed pages at http://localhost:8000.
4. Commit everything, including `docs/`, and push:

       git add -A
       git commit -m "Describe the change"
       git push origin main

   `./git_routine.sh` builds and then does the same with the message
   "Updates"; if `make` fails, nothing is committed.
5. The site updates within a minute or two. Progress shows under the
   repository's **Actions** tab ("pages build and deployment").

Rebuilding without source changes leaves `docs/` unchanged, so the diff of
`docs/` in a commit shows only real changes.

One-time GitHub settings (already done; needed again only for a new
repository): **Settings → Pages → Build and deployment**: Source "Deploy from
a branch", branch `main`, folder `/docs`; custom domain `cuimri.com`; tick
"Enforce HTTPS". The files `src/CNAME` (containing `cuimri.com`) and
`src/.nojekyll` must stay; the build copies them into `docs/`. The domain's
DNS, at the registrar, points at GitHub Pages: apex `A` records
185.199.108.153, 185.199.109.153, 185.199.110.153, 185.199.111.153 (see
GitHub's "Managing a custom domain" page).
