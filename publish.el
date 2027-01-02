;;; publish.el --- Build cuimri.com from Org sources  -*- lexical-binding: t; -*-

;; Usage:  emacs --batch -Q -l publish.el -f cuimri-publish
;;   (or just `make')
;;
;; Sources:  everything published lives in src/.  src/index.org,
;;           src/topics.org and src/topics/*.org are generated;
;;           src/about.org etc. are pages; src/posts/<slug>/index.org are
;;           posts, with their images beside them.  Of src/resume/ only the
;;           PDF is published; src/images/ is kept as source, not published.
;; Output:   docs/ (served by GitHub Pages): HTML, a Markdown copy of each
;;           page, docs/index.xml (RSS), docs/llms.txt, docs/llms-full.txt.

(require 'ox-publish)
(require 'ox-html)
(require 'oc)
(require 'bibtex)
(require 'xml)
(require 'ox-md)
(require 'url-expand)

(when (version< org-version "9.6")
  (error "Org %s is too old for this build: need Org 9.6 or later (Emacs 29+)"
         org-version))

(defconst cuimri-root (file-name-directory (or load-file-name buffer-file-name)))
(defconst cuimri-src (expand-file-name "src/" cuimri-root))
(defconst cuimri-out (expand-file-name "docs/" cuimri-root))
(defconst cuimri-url "https://cuimri.com")
(defconst cuimri-title "Curiosity | Imagination | Rigor")
(defconst cuimri-description "Website of Souvik Sarkar")

;; Every post has exactly one of these, as Org file tags
;; (#+filetags: :software:).  Each has a page, /topics/<name>.html, listing
;; its posts; /topics.html lists the pages, in this order.
(defconst cuimri-categories
  '(("mathematics" . "Mathematics")
    ("software" . "Software")
    ("documentation" . "Documentation")
    ("philosophy" . "Philosophy")))

(defvar cuimri--post-category (make-hash-table :test #'equal)
  "Category of each post, keyed by its path relative to src/.")

(defun cuimri-category (info)
  "Category of the post being exported, or nil for a page."
  (gethash (file-relative-name (plist-get info :input-file) cuimri-src)
           cuimri--post-category))

(defun cuimri-tag-html (cat)
  (format "<a class=\"tag\" href=\"/topics/%s.html\">:%s:</a>" cat cat))

(setq user-full-name "Souvik Sarkar"
      system-time-locale "C"            ; English day/month names in RSS
      make-backup-files nil
      org-publish-use-timestamps-flag nil ; always rebuild everything
      org-publish-timestamp-directory
      (expand-file-name ".org-timestamps/" cuimri-root))

;;; Export settings

(setq org-export-with-toc nil
      org-export-with-section-numbers nil
      org-export-with-title nil            ; the preamble prints it
      org-export-with-author nil
      org-export-with-smart-quotes nil
      org-export-time-stamp-file nil       ; no build time in pages
      org-export-with-sub-superscripts '{} ; a_b stays a_b outside math
      org-cite-export-processors '((t cuimri)) ; see "Citations" below
      org-html-doctype "html5"
      org-html-html5-fancy t
      org-html-head-include-default-style nil
      org-html-head-include-scripts nil
      org-html-validation-link nil
      org-html-htmlize-output-type nil     ; plain code, no highlighting
      org-html-table-default-attributes nil
      org-html-postamble #'cuimri-postamble
      org-html-self-link-headlines t       ; a heading links to itself
      org-html-footnotes-section
      (concat "<div id=\"footnotes\">\n<h2 class=\"footnotes\">%s</h2>\n"
              "<div id=\"text-footnotes\">\n%s\n</div>\n</div>")
      org-html-preamble #'cuimri-preamble
      org-html-head
      (concat "<link rel=\"stylesheet\" href=\"/style.css\">\n"
              "<link rel=\"alternate\" type=\"application/rss+xml\" "
              "title=\"" cuimri-title "\" href=\"/index.xml\">"))

(defun cuimri-preamble (info)
  "Navigation line, title and date, in that order."
  (let ((title (org-export-data (plist-get info :title) info))
        (date (org-export-data (plist-get info :date) info)))
    (concat "<nav><a href=\"/\">cuimri.com</a> "
            "<a href=\"/topics.html\">topics</a> "
            "<a href=\"/about.html\">about</a> "
            "<a href=\"/index.xml\">rss</a></nav>\n"
            (format "<h1>%s</h1>\n" title)
            (if (string-empty-p date) ""
              (format "<p class=\"date\">%s%s</p>\n" date
                      (if-let* ((cat (cuimri-category info)))
                          (concat " " (cuimri-tag-html cat))
                        ""))))))

(defun cuimri-postamble (info)
  "A way back at the end of a post (to the post list) or a topic page (to
the topics).  Other pages are short and reached from the nav line."
  (let ((rel (file-relative-name (plist-get info :input-file) cuimri-src)))
    (cond ((string-prefix-p "posts/" rel)
           "<p><a href=\"/\">← all posts</a></p>")
          ((string-prefix-p "topics/" rel)
           "<p><a href=\"/topics.html\">← all topics</a></p>")
          (t ""))))

;;; Screenshots open at full size
;; A PNG wider than the column is shrunk to fit, which makes screenshots
;; unreadable; link each such image to its file.  The width comes from the
;; PNG header (bytes 16-19, big-endian), so no image library is needed.

(defconst cuimri-column-px 800
  "About the width of the 80ch column in pixels, at 16px monospace.")

(defun cuimri-png-width (file)
  (when (and (string-match-p "\\.png\\'" file) (file-exists-p file))
    (with-temp-buffer
      (set-buffer-multibyte nil)
      (insert-file-contents-literally file nil 16 20)
      (seq-reduce (lambda (acc b) (+ (* acc 256) b)) (buffer-string) 0))))

(defun cuimri-zoomable-images (html backend info)
  (if (not (cuimri-html-p backend)) html
    (let ((dir (file-name-directory (plist-get info :input-file))))
      (replace-regexp-in-string
       "<img src=\"\\([^\":]+\\)\"[^>]*>"
       (lambda (m)
         (let* ((src (match-string 1 m))
                (w (save-match-data
                     (cuimri-png-width (expand-file-name src dir)))))
           (if (and w (> w cuimri-column-px))
               (format "<a href=\"%s\">%s</a>" src m)
             m)))
       html t t))))

(add-to-list 'org-export-filter-final-output-functions #'cuimri-zoomable-images)

;;; Stable section anchors
;; Org names sections org1a2b3c4, at random on every export.  Give each
;; heading without a CUSTOM_ID one made from its text instead ("The file"
;; -> #the-file), so links to sections hold and rebuilds do not churn docs/.

(defun cuimri-slug (text)
  (string-trim (replace-regexp-in-string "[^a-z0-9]+" "-" (downcase text)) "-" "-"))

(defun cuimri-heading-ids (_backend)
  "Set a CUSTOM_ID on every heading in the export buffer that lacks one."
  (let ((seen (make-hash-table :test #'equal)))
    (org-map-entries
     (lambda ()
       (unless (org-entry-get nil "CUSTOM_ID")
         (let* ((base (cuimri-slug (org-get-heading t t t t)))
                (n (gethash base seen 0)))
           (puthash base (1+ n) seen)
           (org-entry-put nil "CUSTOM_ID"
                          (if (zerop n) base (format "%s-%d" base n)))))))))

(add-hook 'org-export-before-processing-functions #'cuimri-heading-ids)

;; Other elements (figures, example blocks) keep Org's random IDs; seed the
;; generator per file so they come out the same on every build.
(add-hook 'org-export-before-processing-functions
          (lambda (_backend) (random "cuimri")))

;;; External links open in a new tab
;; Links to other sites (http/https) open in a new tab.  Links within the
;; site, in-page jumps (footnotes, citations, contents, heading anchors) and
;; mailto: stay as they are.

(defun cuimri-html-p (backend)
  "Non-nil for the HTML pages, nil for the Markdown copies (ox-md derives
from ox-html, so a plain derived-backend test would match both)."
  (and (org-export-derived-backend-p backend 'html)
       (not (org-export-derived-backend-p backend 'md))))

(defun cuimri-new-tab-links (html backend _info)
  (if (not (cuimri-html-p backend)) html
    (replace-regexp-in-string
     "<a href=\"\\(https?://[^\"]*\\)\""
     "<a href=\"\\1\" target=\"_blank\" rel=\"noopener\"" html t)))

(add-to-list 'org-export-filter-final-output-functions #'cuimri-new-tab-links)

;;; Citations
;; [cite:@key] becomes [n], numbered by first appearance and linked to
;; entry n of the list that #+print_bibliography: writes.

(defun cuimri-bib-read (files)
  "Hash table mapping key to a (FIELD . VALUE) alist, from bibtex FILES."
  (let ((table (make-hash-table :test #'equal)))
    (dolist (file files)
      (with-temp-buffer
        (insert-file-contents file)
        (bibtex-mode)
        (bibtex-set-dialect 'biblatex t) ; allows @online
        (bibtex-map-entries
         (lambda (key beg _end)
           (goto-char beg)
           (puthash key
                    (mapcar (lambda (f)
                              (cons (downcase (car f))
                                    (replace-regexp-in-string
                                     "[{}]" "" (cdr f))))
                            (bibtex-parse-entry))
                    table)))))
    table))

(defun cuimri-bib-authors (authors)
  "\"Last, First and ...\" as \"First Last, ...\"; \"et al.\" past three."
  (let ((names (mapcar (lambda (name)
                         (pcase (split-string name ", *")
                           (`(,last ,first) (concat first " " last))
                           (_ name)))
                       (split-string authors "[ \n]+and[ \n]+" t "[ \n]+"))))
    (if (> (length names) 3)
        (concat (car names) " et al.")
      (string-join names ", "))))

(defun cuimri-bib-format (n entry &optional md)
  "Entry number N of the reference list, as HTML, or Markdown if MD."
  (let* ((get (lambda (f) (cdr (assoc f entry))))
         (enc (if md #'identity #'org-html-encode-plain-text))
         (pages (when-let* ((p (funcall get "pages")))
                  (replace-regexp-in-string "-+" "–" p)))
         (venue (when-let* ((v (or (funcall get "journal")
                                   (funcall get "booktitle"))))
                  (concat v
                          (when-let* ((vol (funcall get "volume"))) (concat " " vol))
                          (when-let* ((num (funcall get "number"))) (format "(%s)" num))
                          (when pages (concat ", " pages)))))
         (url (funcall get "url"))
         (text (cuimri-sentences
                (delq nil
                      (list (when-let* ((a (funcall get "author")))
                              (funcall enc (cuimri-bib-authors a)))
                            (format (if md "*%s*" "<i>%s</i>")
                                    (funcall enc (funcall get "title")))
                            (when venue (funcall enc venue))
                            (when-let* ((p (funcall get "publisher")))
                              (funcall enc p))
                            (funcall get "year")
                            (when url
                              (if md (format "<%s>" url)
                                (format "<a href=\"%s\">%s</a>" url url))))))))
    (if md (format "[%d] %s\n\n" n text)
      (format "<p id=\"cite-%s\">[%d] %s</p>\n" (funcall get "=key=") n text))))

(defun cuimri-sentences (parts)
  "Join PARTS with spaces, ending each with a period unless it has one."
  (mapconcat (lambda (s)
               (if (string-match-p "[.?!]\\(</i>\\|\\*\\|>\\)?\\'" s) s (concat s ".")))
             parts " "))

(defun cuimri-cite-citation (citation _style backend info)
  (let ((order (org-cite-list-keys info))
        (md (org-export-derived-backend-p backend 'md)))
    (format "[%s]"
            (mapconcat (lambda (key)
                         (let ((n (1+ (seq-position order key))))
                           (if md (number-to-string n)
                             (format "<a href=\"#cite-%s\">%d</a>" key n))))
                       (org-cite-get-references citation t)
                       ", "))))

(defun cuimri-cite-bibliography (_keys files _style _props backend info)
  (let ((entries (cuimri-bib-read files))
        (md (org-export-derived-backend-p backend 'md)))
    (apply #'concat
           (seq-map-indexed
            (lambda (key i)
              (if-let* ((entry (gethash key entries)))
                  (cuimri-bib-format (1+ i) entry md)
                (error "Citation key %s not in %s" key files)))
            (org-cite-list-keys info)))))

(org-cite-register-processor 'cuimri
  :export-citation #'cuimri-cite-citation
  :export-bibliography #'cuimri-cite-bibliography)

;;; Markdown copies, for LLMs and other programs
;; Every page is also published as Markdown beside its HTML
;; (posts/<slug>/index.md, about.md), is linked from the page's <head>, and
;; is listed in /llms.txt; /llms-full.txt holds all posts in one file.
;; The backend is ox-md with the parts it leaves as HTML done in Markdown:
;; tables as pipe tables, callouts as plain paragraphs (they start with a
;; bold label), fenced code with its language, [^n] footnotes, image alt
;; text from the caption, and absolute URLs so that each file stands alone.

(defun cuimri-rel (info)
  "Path of the file being exported, relative to src/."
  (file-relative-name (plist-get info :input-file) cuimri-src))

(defun cuimri-page-url (rel)
  "URL of the HTML page made from REL, a path relative to src/."
  (let ((stem (file-name-sans-extension rel)))
    (concat cuimri-url "/"
            (cond ((equal stem "index") "")
                  ((string-suffix-p "/index" stem) (substring stem 0 -5))
                  (t (concat stem ".html"))))))

(defun cuimri-md-url (rel)
  "URL of the Markdown copy made from REL."
  (concat cuimri-url "/" (file-name-sans-extension rel) ".md"))

(defun cuimri-md-template (contents info)
  (let ((title (org-export-data (plist-get info :title) info))
        (date (org-export-data (plist-get info :date) info))
        (desc (plist-get info :description)))
    (concat "# " title "\n\n"
            "Author: " user-full-name "  \n"
            (if (string-empty-p date) "" (concat "Date: " date "  \n"))
            (if-let* ((cat (cuimri-category info)))
                (concat "Topic: " (cdr (assoc cat cuimri-categories)) "  \n")
              "")
            "URL: " (cuimri-page-url (cuimri-rel info)) "\n\n"
            (if (org-string-nw-p desc) (concat "> " desc "\n\n") "")
            contents)))

(defun cuimri-md-inner-template (contents info)
  "CONTENTS and footnotes; no table of contents."
  (let ((defs (org-export-collect-footnote-definitions info)))
    (concat
     (org-trim contents) "\n"
     (when defs
       (concat
        "\n"
        (mapconcat
         (lambda (d)
           (format "[^%d]: %s" (car d)
                   (replace-regexp-in-string
                    "\n\\(.\\)" "\n    \\1"
                    (org-trim (org-export-data (nth 2 d) info)))))
         defs "\n\n")
        "\n")))))

(defun cuimri-md-footnote-reference (ref _contents info)
  (format "[^%d]" (org-export-get-footnote-number ref info)))

(defun cuimri-md-special-block (_block contents _info)
  contents)

(defun cuimri-md-fence (code lang)
  (concat "```" (or lang "") "\n"
          (org-remove-indentation code)
          (if (string-suffix-p "\n" code) "" "\n")
          "```\n"))

(defun cuimri-md-src-block (block _contents info)
  (cuimri-md-fence (org-export-format-code-default block info)
                   (org-element-property :language block)))

(defun cuimri-md-example-block (block _contents info)
  (cuimri-md-fence (org-export-format-code-default block info) nil))

(defun cuimri-md-table (table _contents info)
  "TABLE as a pipe table; its first row is the header."
  (let (lines)
    (dolist (row (org-element-contents table))
      (unless (or (eq (org-element-property :type row) 'rule)
                  (org-export-table-row-is-special-p row info))
        (let ((cells (mapcar
                      (lambda (cell)
                        (replace-regexp-in-string
                         "|" "\\\\|"
                         (org-trim (org-export-data
                                    (org-element-contents cell) info))))
                      (org-element-contents row))))
          (push (concat "| " (string-join cells " | ") " |") lines)
          (when (= (length lines) 1)
            (push (concat "|" (mapconcat (lambda (_) "---|") cells "")) lines)))))
    (concat (string-join (nreverse lines) "\n") "\n")))

(defun cuimri-md-link (link desc info)
  "Images take their caption as alt text; other links as in ox-md."
  (if (org-export-inline-image-p link org-html-inline-image-rules)
      (format "![%s](%s)"
              (org-export-data
               (org-export-get-caption (org-element-parent-element link)) info)
              (org-element-property :path link))
    (org-md-link link desc info)))

(defun cuimri-md-absolute-links (text _backend info)
  "Make relative link targets in TEXT absolute URLs; drop heading anchors."
  (let ((base (file-name-directory (cuimri-md-url (cuimri-rel info))))
        (text (replace-regexp-in-string "<a id=\"[^\"]*\"></a>" "" text t t)))
    (replace-regexp-in-string
     "\\](\\([^)#][^) ]*\\))"
     (lambda (m)
       (let ((target (match-string 1 m)))
         (if (string-match-p "\\`[a-z]+:" target) m
           ;; url-expand-file-name matches regexps of its own.
           (format "](%s)" (save-match-data
                             (url-expand-file-name target base))))))
     text t t)))

(org-export-define-derived-backend 'cuimri-md 'md
  :translate-alist '((template . cuimri-md-template)
                     (inner-template . cuimri-md-inner-template)
                     (footnote-reference . cuimri-md-footnote-reference)
                     (special-block . cuimri-md-special-block)
                     (src-block . cuimri-md-src-block)
                     (example-block . cuimri-md-example-block)
                     (fixed-width . cuimri-md-example-block)
                     (table . cuimri-md-table)
                     (link . cuimri-md-link))
  :filters-alist '((:filter-final-output . cuimri-md-absolute-links)))

(setq org-md-headline-style 'atx
      org-md-toplevel-hlevel 2)           ; "# Title" is the page's own

(defun cuimri-md-publish (plist filename pub-dir)
  (org-publish-org-to 'cuimri-md filename ".md" plist pub-dir))

(defun cuimri-md-alternate (html backend info)
  "Point each HTML page's <head> at its Markdown copy."
  (if (not (cuimri-html-p backend)) html
    (replace-regexp-in-string
     "</head>"
     (format "<link rel=\"alternate\" type=\"text/markdown\" href=\"%s\">\n</head>"
             (cuimri-md-url (cuimri-rel info)))
     html t t)))

(add-to-list 'org-export-filter-final-output-functions #'cuimri-md-alternate)

;;; Link previews
;; Open Graph tags, so a link shared on LinkedIn and similar sites shows a
;; card with the page's title and description.  No image: the site has none.

(defun cuimri-attr (s)
  "S escaped for a double-quoted HTML attribute."
  (replace-regexp-in-string "\"" "&quot;" (org-html-encode-plain-text s) t t))

(defun cuimri-open-graph (html backend info)
  (if (not (cuimri-html-p backend)) html
    (let* ((rel (cuimri-rel info))
           (desc (plist-get info :description))
           (tags
            (concat
             (format "<meta property=\"og:title\" content=\"%s\">\n"
                     (cuimri-attr (org-export-data-with-backend
                                   (plist-get info :title) 'ascii info)))
             (if (org-string-nw-p desc)
                 (format "<meta property=\"og:description\" content=\"%s\">\n"
                         (cuimri-attr desc))
               "")
             (format "<meta property=\"og:url\" content=\"%s\">\n"
                     (cuimri-page-url rel))
             (format "<meta property=\"og:type\" content=\"%s\">\n"
                     (if (string-prefix-p "posts/" rel) "article" "website"))
             (format "<meta property=\"og:site_name\" content=\"%s\">\n"
                     (cuimri-attr cuimri-title)))))
      (replace-regexp-in-string "</head>" (concat tags "</head>") html t t))))

(add-to-list 'org-export-filter-final-output-functions #'cuimri-open-graph)

(defun cuimri-pages ()
  "Pages other than the index, as (FILE . TITLE), by file name."
  (mapcar (lambda (file)
            (with-temp-buffer
              (insert-file-contents file)
              (org-mode)
              (cons (file-name-nondirectory file)
                    (cadr (assoc "TITLE" (org-collect-keywords '("TITLE")))))))
          (seq-remove (lambda (f) (equal (file-name-nondirectory f) "index.org"))
                      (sort (file-expand-wildcards
                             (expand-file-name "*.org" cuimri-src))
                            #'string<))))

(defun cuimri-write-llms (posts)
  "Write docs/llms.txt (an index, per llmstxt.org) and docs/llms-full.txt."
  (with-temp-file (expand-file-name "llms.txt" cuimri-out)
    (insert "# cuimri.com\n\n"
            "> Website of " user-full-name ": posts on mathematics (proofs, "
            "combinatorics, game theory), software, documentation and "
            "philosophy.\n\n"
            "Every page has a Markdown copy: the page's URL with `index.md` "
            "in place of the trailing `/`, or `.md` in place of `.html`. "
            "Math is LaTeX between `$` or `$$`.\n\n"
            "## Posts\n\n")
    (dolist (p posts)
      (insert (format "- [%s](%s/posts/%s/index.md): %s (%s; %s)\n"
                      (plist-get p :title) cuimri-url (plist-get p :slug)
                      (plist-get p :description) (plist-get p :date)
                      (cdr (assoc (plist-get p :category) cuimri-categories)))))
    (insert "\n## Pages\n\n")
    (dolist (page (cuimri-pages))
      (insert (format "- [%s](%s)\n"
                      (pcase (car page)
                        ("about.org" "About")
                        ("resume.org" "Resume")
                        ("topics.org" "Topics (posts by category)")
                        (_ (cdr page)))
                      (cuimri-md-url (car page)))))
    (dolist (c cuimri-categories)
      (insert (format "- [Topic: %s](%s)\n" (cdr c)
                      (cuimri-md-url (format "topics/%s.org" (car c))))))
    (insert "\n## Optional\n\n"
            (format "- [All posts in one file](%s/llms-full.txt)\n" cuimri-url)
            (format "- [RSS feed](%s/index.xml)\n" cuimri-url)
            (format "- [Resume (PDF)](%s/resume/souvik_sarkar_resume.pdf)\n"
                    cuimri-url)))
  (with-temp-file (expand-file-name "llms-full.txt" cuimri-out)
    (insert (mapconcat
             (lambda (p)
               (with-temp-buffer
                 (insert-file-contents
                  (expand-file-name (format "posts/%s/index.md" (plist-get p :slug))
                                    cuimri-out))
                 (string-trim (buffer-string))))
             posts "\n\n---\n\n")
            "\n")))

;;; Index page and RSS feed

(defun cuimri-posts ()
  "Posts as plists (:slug :title :date :description :category), newest
first.  Stops the build if a post lacks exactly one known category."
  (let (posts)
    (dolist (file (file-expand-wildcards
                   (expand-file-name "posts/*/index.org" cuimri-src)))
      (with-temp-buffer
        (insert-file-contents file)
        (org-mode)
        (let* ((kw (org-collect-keywords '("TITLE" "DATE" "DESCRIPTION"
                                           "FILETAGS")))
               (tags (split-string (or (cadr (assoc "FILETAGS" kw)) "") ":" t
                                   "[ \t]+")))
          (unless (and (= (length tags) 1) (assoc (car tags) cuimri-categories))
            (error "%s: need #+filetags: with exactly one of :%s:, not %S"
                   file (mapconcat #'car cuimri-categories ": :") tags))
          (push (list :slug (file-name-nondirectory
                             (directory-file-name (file-name-directory file)))
                      :title (cadr (assoc "TITLE" kw))
                      :date (cadr (assoc "DATE" kw))
                      :description (or (cadr (assoc "DESCRIPTION" kw)) "")
                      :category (car tags))
                posts))))
    (sort posts (lambda (a b) (string> (plist-get a :date)
                                       (plist-get b :date))))))

(defun cuimri-write-index (posts)
  "Write src/index.org, the list of POSTS."
  (with-temp-file (expand-file-name "index.org" cuimri-src)
    (insert "# Generated by publish.el; edit that, not this.\n"
            "#+title: " cuimri-title "\n"
            "#+description: " cuimri-description "\n\n"
            "#+attr_html: :class posts\n")
    (dolist (p posts)
      (insert (cuimri-index-entry p t)))))

(defun cuimri-index-entry (p with-tag &optional up)
  "Post P as an item of a post list; WITH-TAG adds its category.  UP is
the path from the list's file to src/ (\"../\" from src/topics/)."
  (let ((up (or up "")))
    (format "- %s :: %s%s \\\\\n  %s\n"
            (plist-get p :date)
            (org-link-make-string
             (format "file:%sposts/%s/index.org" up (plist-get p :slug))
             (plist-get p :title))
            (if with-tag
                (let ((cat (plist-get p :category)))
                  (concat " " (org-link-make-string
                               (format "file:%stopics/%s.org" up cat)
                               (format ":%s:" cat))))
              "")
            (plist-get p :description))))

(defun cuimri-write-topics (posts)
  "Write src/topics.org, the list of categories, and src/topics/<cat>.org,
the POSTS of each, newest first."
  (let ((dir (expand-file-name "topics/" cuimri-src)))
    (make-directory dir t)
    (with-temp-file (expand-file-name "topics.org" cuimri-src)
      (insert "# Generated by publish.el; edit that, not this.\n"
              "#+title: Topics\n"
              "#+description: Posts on " cuimri-url " by category\n\n")
      (dolist (c cuimri-categories)
        (insert (format "- %s (%d)\n"
                        (org-link-make-string
                         (format "file:topics/%s.org" (car c)) (cdr c))
                        (seq-count (lambda (p) (equal (plist-get p :category)
                                                      (car c)))
                                   posts)))))
    (dolist (c cuimri-categories)
      (with-temp-file (expand-file-name (concat (car c) ".org") dir)
        (insert "# Generated by publish.el; edit that, not this.\n"
                "#+title: " (cdr c) "\n"
                "#+description: Posts on " cuimri-url " about "
                (downcase (cdr c)) "\n\n"
                "#+attr_html: :class posts\n")
        (dolist (p posts)
          (when (equal (plist-get p :category) (car c))
            (insert (cuimri-index-entry p nil "../"))))))))

(defun cuimri-write-rss (posts)
  "Write docs/index.xml for POSTS."
  (with-temp-file (expand-file-name "index.xml" cuimri-out)
    (insert "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n"
            "<rss version=\"2.0\" xmlns:atom=\"http://www.w3.org/2005/Atom\">\n"
            "<channel>\n"
            (format "<title>%s</title>\n" (xml-escape-string cuimri-title))
            (format "<link>%s/</link>\n" cuimri-url)
            (format "<description>%s</description>\n" cuimri-description)
            (format "<atom:link href=\"%s/index.xml\" rel=\"self\" type=\"application/rss+xml\"/>\n"
                    cuimri-url))
    (dolist (p posts)
      (let ((link (format "%s/posts/%s/" cuimri-url (plist-get p :slug)))
            (time (date-to-time (concat (plist-get p :date) " 00:00:00 +0530"))))
        (insert "<item>\n"
                (format "<title>%s</title>\n" (xml-escape-string (plist-get p :title)))
                (format "<link>%s</link>\n<guid>%s</guid>\n" link link)
                (format "<pubDate>%s</pubDate>\n"
                        (format-time-string "%a, %d %b %Y %H:%M:%S GMT" time t))
                (format "<category>%s</category>\n"
                        (cdr (assoc (plist-get p :category) cuimri-categories)))
                (format "<description>%s</description>\n"
                        (xml-escape-string (plist-get p :description)))
                "</item>\n")))
    (insert "</channel>\n</rss>\n")))

;;; Projects

(setq org-publish-project-alist
      `(("pages"
         :base-directory ,cuimri-src
         :base-extension "org"
         :publishing-directory ,cuimri-out
         :publishing-function org-html-publish-to-html)
        ("posts"
         :base-directory ,(expand-file-name "posts/" cuimri-src)
         :base-extension "org"
         :recursive t
         :publishing-directory ,(expand-file-name "posts/" cuimri-out)
         :publishing-function org-html-publish-to-html)
        ("topic-pages"
         :base-directory ,(expand-file-name "topics/" cuimri-src)
         :base-extension "org"
         :publishing-directory ,(expand-file-name "topics/" cuimri-out)
         :publishing-function org-html-publish-to-html)
        ("topic-pages-md"
         :base-directory ,(expand-file-name "topics/" cuimri-src)
         :base-extension "org"
         :publishing-directory ,(expand-file-name "topics/" cuimri-out)
         :publishing-function cuimri-md-publish)
        ("post-files"
         :base-directory ,(expand-file-name "posts/" cuimri-src)
         :base-extension "png\\|jpe?g\\|gif\\|svg"
         :recursive t
         :publishing-directory ,(expand-file-name "posts/" cuimri-out)
         :publishing-function org-publish-attachment)
        ("root-files"
         :base-directory ,cuimri-src
         :base-extension "css\\|ico"
         :include ("CNAME" ".nojekyll" "404.html"
                    ;; Redirect from the page's old address.
                    "technical-documentation.html")
         :publishing-directory ,cuimri-out
         :publishing-function org-publish-attachment)
        ("resume"
         :base-directory ,(expand-file-name "resume/" cuimri-src)
         :base-extension "pdf"
         :publishing-directory ,(expand-file-name "resume/" cuimri-out)
         :publishing-function org-publish-attachment)
        ("pages-md"
         :base-directory ,cuimri-src
         :base-extension "org"
         :publishing-directory ,cuimri-out
         :publishing-function cuimri-md-publish)
        ("posts-md"
         :base-directory ,(expand-file-name "posts/" cuimri-src)
         :base-extension "org"
         :recursive t
         :publishing-directory ,(expand-file-name "posts/" cuimri-out)
         :publishing-function cuimri-md-publish)
        ("site" :components ("pages" "posts" "topic-pages" "pages-md"
                             "posts-md" "topic-pages-md" "post-files"
                             "root-files" "resume"))))

(defun cuimri-publish ()
  "Build the whole site into docs/."
  (let ((posts (cuimri-posts)))
    (clrhash cuimri--post-category)
    (dolist (p posts)
      (puthash (format "posts/%s/index.org" (plist-get p :slug))
               (plist-get p :category) cuimri--post-category))
    (cuimri-write-index posts)
    (cuimri-write-topics posts)
    (org-publish "site" t)
    (cuimri-write-rss posts)
    (cuimri-write-llms posts)))

;;; publish.el ends here
