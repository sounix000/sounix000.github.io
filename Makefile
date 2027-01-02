# Build cuimri.com from Org into docs/.  See README.md.
#   make              rebuild docs/ from scratch
#   make serve        rebuild, then serve docs/ at http://localhost:8000
#   make resume       rebuild src/resume/souvik_sarkar_resume.pdf (LaTeX)
#   make path/x.svg   re-render a TikZ figure from path/x.tex (LaTeX, Poppler)
#   make clean        remove build output

EMACS ?= $(firstword $(wildcard /Applications/Emacs.app/Contents/MacOS/Emacs) emacs)

.PHONY: build serve resume clean

build:
	rm -rf docs .org-timestamps
	$(EMACS) --batch -Q -l publish.el -f cuimri-publish

serve: build
	python3 -m http.server -d docs 8000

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
	rm -rf docs src/index.org src/topics.org src/topics .org-timestamps
