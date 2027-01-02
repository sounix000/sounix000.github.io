# Build cuimri.com from Org into docs/.  See README.md.
#   make              rebuild docs/ from scratch
#   make serve        rebuild, then serve docs/ at http://localhost:8000
#   make check        rebuild, check the output (check.py), rebuild, compare
#   make resume       rebuild src/resume/souvik_sarkar_resume.pdf (LaTeX)
#   make path/x.svg   re-render a TikZ figure from path/x.tex (LaTeX, Poppler)
#   make clean        remove build output

EMACS ?= $(firstword $(wildcard /Applications/Emacs.app/Contents/MacOS/Emacs) emacs)

.PHONY: build serve check resume clean

build:
	rm -rf docs .org-timestamps
	$(EMACS) --batch -Q -l publish.el -f cuimri-publish

serve: build
	python3 -m http.server -d docs 8000

# The output must pass check.py, and a second build must match the first
# byte for byte.  .check/ holds the first build for the comparison.
check: build
	python3 check.py docs
	rm -rf .check
	cp -R docs .check
	$(MAKE) --no-print-directory build >/dev/null 2>&1
	diff -r .check docs
	rm -rf .check
	@echo "check: build is reproducible"

resume:
	cd src/resume && latexmk -pdf -interaction=nonstopmode souvik_sarkar_resume.tex && latexmk -c

# A figure's .tex holds only the tikzpicture (and \usetikzlibrary lines);
# wrap it in a standalone document, typeset it, convert the PDF to SVG.
%.svg: %.tex
	d=$$(mktemp -d) && \
	printf '%s\n' '\documentclass[tikz,border=4pt]{standalone}' \
	  '\usepackage{amssymb}' '\begin{document}' '\input{$(abspath $<)}' \
	  '\end{document}' > $$d/fig.tex && \
	(cd $$d && pdflatex -interaction=nonstopmode -halt-on-error fig.tex >/dev/null) && \
	pdftocairo -svg $$d/fig.pdf $@ && rm -rf $$d

clean:
	rm -rf docs src/index.org src/topics.org src/topics .org-timestamps .check
