<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-02-00-typesetting/">Typesetting</a></li>
  <li class="active">Mathematics in TeX's Notation</li>
</ol>

## Extra Credit Project 3.2.5

# Mathematics in TeX's Notation

<!-- Every transcript below was replayed on 2026-12-31, as in Project 3.2.2, against a snapshot of the fork and the report at the end of this Project, which builds on Extra Credit Project 3.2.4. -->

MathML is a fine format for a typesetter to read, and a poor one to write by hand: the report's second equation is seven elements deep, for a formula that most technical writers would type as `S = \frac{P}{1 + d / d_0}` without a second thought.  TeX's notation for mathematics is what they already know, from LaTeX, from the mathematics in Pandoc's Markdown, from MathJax and KaTeX on the Web, and from many other places, so in this Project, you'll write a reader for it, which turns TeX's notation into the MathML that Extra Credit Project 3.2.4 typesets, and accept it in the markup of Stage 9, between dollar signs, as Pandoc does.

There's a limit to how much of TeX's notation is worth reading.  In principle, TeX's notation is a program, since every control word is a macro that can be redefined, and the only complete reader for it is TeX itself; in practice, almost all of the mathematics in a technical report uses a few dozen control words that never change meaning.  So your reader will take the notation that MathJax and KaTeX take for granted, Greek letters, operators and relations, fractions, roots, scripts, sums and integrals, functions such as `\sin` and `\log`, spacing, and matrices, and treat everything else as an error, with a message that says what it couldn't read, rather than guess.

### Requirements

* Turns TeX's notation for mathematics into MathML Core: letters and symbols, operators and relations, `\frac`, `\sqrt`, subscripts and superscripts, sums, products and integrals with limits, functions, spacing, `\left` and `\right` fences, `\text`, and matrices
* Signals an error of its own, with a message, for notation it doesn't read
* Accepts `$...$` for mathematics in a line, and `$$...$$` for a displayed equation, in the markup, with `{#id}` after a displayed equation to number it and refer to it

### Tools

The same as Extra Credit Project 3.2.4's.

### Building It

#### A Reader for TeX's Notation

TeX's notation reads as a small grammar, which a *recursive descent* parser, one function for each rule, reads directly.  An *expression* is a sequence of *terms*, up to a closing brace, `\right` or the end; a term is an *atom*, followed by any subscript and superscript; and an atom is a group in braces, a number, a letter, an operator, or a control word, some of which, such as `\frac`, read the atoms after them as their arguments.  The parser keeps the tokens it hasn't read yet in a special variable, `*tokens*`, so that every function can take the next one without passing the list around.  The MathML it writes is a string, built up from the inside out, which `element` and `row` put together.

##### In the File

In `book/`, create `tex.lisp`:

```lisp
;;; Copyright (c) 2026 Your Name.  See license.txt for the details.

;;; Mathematics in TeX's notation: a reader for the part of it that
;;; technical writing uses most, which turns $...$ and $$...$$ in the
;;; markup into MathML for the typesetter and for e-readers.

(in-package :typeset-book)

;;; Tokens

(defun tex-tokens (string)
  "Split STRING, mathematics in TeX's notation, into tokens: control
words such as \"\\frac\", control symbols such as \"\\,\", runs of
digits, and single characters, leaving out spaces."
  (let ((tokens '()) (i 0) (length (length string)))
    (loop while (< i length)
          do (let ((char (char string i)))
               (cond ((member char '(#\Space #\Tab #\Newline))
                      (incf i))
                     ((char= char #\\)
                      (let ((end (or (position-if-not #'alpha-char-p string :start (1+ i)) length)))
                        (when (= end (1+ i))
                          (setf end (min length (+ i 2))))
                        (push (subseq string i end) tokens)
                        (setf i end)))
                     ((digit-char-p char)
                      (let ((end (or (position-if-not (lambda (c) (or (digit-char-p c) (char= c #\.)))
                                                      string :start i)
                                     length)))
                        (push (subseq string i end) tokens)
                        (setf i end)))
                     (t (push (string char) tokens)
                        (incf i)))))
    (nreverse tokens)))

;;; Symbols

(defparameter *tex-identifiers*
  '(("\\alpha" . "α") ("\\beta" . "β") ("\\gamma" . "γ") ("\\delta" . "δ")
    ("\\epsilon" . "ε") ("\\zeta" . "ζ") ("\\eta" . "η") ("\\theta" . "θ")
    ("\\iota" . "ι") ("\\kappa" . "κ") ("\\lambda" . "λ") ("\\mu" . "μ")
    ("\\nu" . "ν") ("\\xi" . "ξ") ("\\pi" . "π") ("\\rho" . "ρ") ("\\sigma" . "σ")
    ("\\tau" . "τ") ("\\phi" . "φ") ("\\chi" . "χ") ("\\psi" . "ψ") ("\\omega" . "ω")
    ("\\Gamma" . "Γ") ("\\Delta" . "Δ") ("\\Theta" . "Θ") ("\\Lambda" . "Λ")
    ("\\Pi" . "Π") ("\\Sigma" . "Σ") ("\\Phi" . "Φ") ("\\Psi" . "Ψ") ("\\Omega" . "Ω")
    ("\\infty" . "∞") ("\\partial" . "∂"))
  "TeX's control words for letters and symbols that MathML sets as identifiers.")

(defparameter *tex-operators*
  '(("\\cdot" . "·") ("\\times" . "×") ("\\pm" . "±") ("\\mp" . "∓")
    ("\\le" . "≤") ("\\leq" . "≤") ("\\ge" . "≥") ("\\geq" . "≥") ("\\ne" . "≠")
    ("\\neq" . "≠") ("\\approx" . "≈") ("\\sim" . "∼") ("\\to" . "→")
    ("\\rightarrow" . "→") ("\\leftarrow" . "←") ("\\in" . "∈") ("\\subset" . "⊂")
    ("\\cup" . "∪") ("\\cap" . "∩") ("\\sum" . "∑") ("\\prod" . "∏") ("\\int" . "∫")
    ("\\oint" . "∮") ("\\{" . "{") ("\\}" . "}") ("\\|" . "‖"))
  "TeX's control words for operators.")

(defparameter *tex-functions* '("\\sin" "\\cos" "\\tan" "\\log" "\\ln" "\\exp" "\\max" "\\min" "\\lim")
  "TeX's control words for functions, set upright as identifiers.")

(defparameter *tex-spaces* '(("\\," . "0.167em") ("\\:" . "0.222em") ("\\;" . "0.278em")
                             ("\\quad" . "1em") ("\\qquad" . "2em"))
  "TeX's spacing commands, and the widths of the spaces they make.")

(defparameter *limit-operators* '("∑" "∏" "lim" "max" "min")
  "The operators whose scripts are limits, set above and below them in display style.")

;;; Writing MathML

(defun escape (string)
  "STRING with the characters that XML reserves escaped."
  (plump:encode-entities string))

(defun element (tag &rest children)
  "A MathML element with TAG, holding CHILDREN, strings of MathML."
  (format nil "<~A>~{~A~}</~A>" tag children tag))

(defun row (children)
  "CHILDREN as one MathML element: itself if there's one, an mrow otherwise."
  (if (= (length children) 1) (first children) (apply #'element "mrow" children)))

;;; The parser

(defvar *tokens* '() "The tokens not yet read.")

(define-condition tex-error (error)
  ((message :initarg :message :reader tex-error-message))
  (:report (lambda (condition stream)
             (format stream "Can't read the TeX: ~A" (tex-error-message condition))))
  (:documentation "Signalled for mathematics that the reader can't read."))

(defun expect (token)
  "Read TOKEN, or signal an error if it isn't next."
  (unless (equal (first *tokens*) token)
    (error 'tex-error :message (format nil "expected ~A, found ~A" token
                                       (or (first *tokens*) "the end"))))
  (pop *tokens*))

(defun read-group ()
  "Read a group in braces, or a single atom, and return its MathML."
  (if (equal (first *tokens*) "{")
      (progn (pop *tokens*)
             (prog1 (row (read-expression '("}")))
               (expect "}")))
      (read-atom)))

(defun read-text-group ()
  "Read a group in braces as plain text, and return it."
  (expect "{")
  (with-output-to-string (stream)
    (loop until (equal (first *tokens*) "}")
          do (let ((token (pop *tokens*)))
               (unless token (error 'tex-error :message "a text group isn't closed"))
               (write-string token stream)
               (when (and (> (length token) 1) (char= (char token 0) #\\))
                 (write-char #\Space stream))))
    (pop *tokens*)))

(defun read-matrix (environment)
  "Read the rows of a matrix ENVIRONMENT, up to its \\end, as an mtable,
with the fences that a pmatrix or bmatrix puts around it."
  (let ((rows '()) (cells '()) (cell '()))
    (flet ((end-cell () (push (row (nreverse cell)) cells) (setf cell '()))
           (end-row () (push (apply #'element "mtr"
                                    (mapcar (lambda (c) (element "mtd" c)) (nreverse cells)))
                             rows)
             (setf cells '())))
      (loop
        (let ((token (first *tokens*)))
          (cond ((null token) (error 'tex-error :message "a matrix isn't ended"))
                ((equal token "\\end") (pop *tokens*) (read-text-group)
                 (end-cell) (end-row) (return))
                ((equal token "&") (pop *tokens*) (end-cell))
                ((equal token "\\\\") (pop *tokens*) (end-cell) (end-row))
                (t (push (read-term) cell))))))
    (let ((table (apply #'element "mtable" (nreverse rows))))
      (cond ((string= environment "pmatrix") (row (list (element "mo" "(") table (element "mo" ")"))))
            ((string= environment "bmatrix") (row (list (element "mo" "[") table (element "mo" "]"))))
            (t table)))))

(defun read-atom ()
  "Read one atom: a group, a command, a number, a letter or an operator."
  (let ((token (pop *tokens*)))
    (cond ((null token) (error 'tex-error :message "something is missing at the end"))
          ((equal token "{")
           (prog1 (row (read-expression '("}")))
             (expect "}")))
          ((equal token "\\frac")
           (element "mfrac" (read-group) (read-group)))
          ((equal token "\\sqrt")
           (if (equal (first *tokens*) "[")
               (progn (pop *tokens*)
                      (let ((index (row (read-expression '("]")))))
                        (expect "]")
                        (element "mroot" (read-group) index)))
               (element "msqrt" (read-group))))
          ((member token '("\\text" "\\mathrm") :test #'string=)
           (element "mtext" (escape (read-text-group))))
          ((equal token "\\left")
           (let* ((open (pop *tokens*))
                  (inner (read-expression '("\\right"))))
             (expect "\\right")
             (let ((close (pop *tokens*)))
               (row (append (unless (equal open ".") (list (element "mo" (escape (fence open)))))
                            inner
                            (unless (equal close ".") (list (element "mo" (escape (fence close))))))))))
          ((equal token "\\begin")
           (read-matrix (read-text-group)))
          ((assoc token *tex-spaces* :test #'string=)
           (format nil "<mspace width=\"~A\"/>" (cdr (assoc token *tex-spaces* :test #'string=))))
          ((assoc token *tex-identifiers* :test #'string=)
           (element "mi" (cdr (assoc token *tex-identifiers* :test #'string=))))
          ((assoc token *tex-operators* :test #'string=)
           (element "mo" (escape (cdr (assoc token *tex-operators* :test #'string=)))))
          ((member token *tex-functions* :test #'string=)
           (element "mi" (subseq token 1)))
          ((char= (char token 0) #\\)
           (error 'tex-error :message (format nil "~A isn't a command this reader knows" token)))
          ((digit-char-p (char token 0)) (element "mn" token))
          ((alpha-char-p (char token 0)) (element "mi" (escape token)))
          (t (element "mo" (escape token))))))

(defun fence (token)
  "The character a fence TOKEN stands for."
  (cond ((equal token "\\{") "{")
        ((equal token "\\}") "}")
        ((equal token "\\|") "‖")
        (t token)))

(defun base-text (mathml)
  "The text of MATHML, a single token element, or NIL."
  (let ((start (position #\> mathml))
        (end (position #\< mathml :from-end t)))
    (when (and start end (< start end) (= 1 (count #\< mathml :end end)))
      (plump:decode-entities (subseq mathml (1+ start) end)))))

(defun read-term ()
  "Read an atom with any subscript and superscript after it."
  (let ((base (read-atom)) (sub nil) (sup nil))
    (loop
      (cond ((equal (first *tokens*) "_") (pop *tokens*) (setf sub (read-group)))
            ((equal (first *tokens*) "^") (pop *tokens*) (setf sup (read-group)))
            (t (return))))
    (let ((limits (member (base-text base) *limit-operators* :test #'equal)))
      (cond ((and sub sup) (element (if limits "munderover" "msubsup") base sub sup))
            (sub (element (if limits "munder" "msub") base sub))
            (sup (element (if limits "mover" "msup") base sup))
            (t base)))))

(defun read-expression (stops)
  "Read terms until one of the tokens STOPS, or the end, and return their MathML."
  (loop until (or (null *tokens*) (member (first *tokens*) stops :test #'equal))
        collect (read-term)))

(defun tex-to-mathml (tex &key display)
  "Turn TEX, mathematics in TeX's notation, into a MathML math element,
set in display style if DISPLAY is true."
  (let ((*tokens* (tex-tokens tex)))
    (let ((terms (read-expression '())))
      (format nil "<math~:[~; display=\"block\"~]>~A</math>" display (row terms)))))
```

`tex-tokens` splits the notation into control words, such as `\frac`, control symbols, such as `\,`, numbers, and single characters, and leaves out the spaces, which TeX ignores in mathematics.  A sum's limits are written as a subscript and a superscript in TeX's notation, so `read-term` makes them a `munderover`, which MathML Core sets above and below the sum in display style, and beside it in a line, just as TeX does.  `tex-error` is a condition of its own, from Chapter 1.19, whose report says what the reader couldn't read, so that a writer can find the mistake in their markup.

In `book/package.lisp`, add `#:tex-to-mathml` and `#:tex-error` to the first line of exports in the `defpackage`.

#### Mathematics in the Markup

In `book/markup.lisp`, add `expand-math` before `expand-extensions`, and replace `expand-extensions`, which expands the mathematics first, before anything else can mistake a brace or a bracket in it for one of the markup's own:

```lisp
(defun expand-math (text)
  "Turn the mathematics in TEXT, written in TeX's notation, into MathML:
$$...$$ in display style, in an equation div if {#id} follows it, so
that it can be numbered and cited, and $...$ in the text."
  (let ((text (cl-ppcre:regex-replace-all
               "(?s)\\$\\$(.+?)\\$\\$(?:[ \\t]*\\{#([\\w-]+)\\})?" text
               (lambda (match tex id)
                 (declare (ignore match))
                 (let ((mathml (tex-to-mathml tex :display t)))
                   (if id
                       (format nil "<div class=\"equation\" id=\"~A\">~A</div>" id mathml)
                       mathml)))
               :simple-calls t)))
    (cl-ppcre:regex-replace-all "\\$([^$\\n]+?)\\$" text
                                (lambda (match tex)
                                  (declare (ignore match))
                                  (tex-to-mathml tex))
                                :simple-calls t)))

(defun expand-extensions (text)
  "Turn the markup extensions in TEXT into HTML: its mathematics first,
and then the rest."
  (setf text (expand-math text))
  (loop for (regex . replacement) in *markup-extensions*
        do (setf text (cl-ppcre:regex-replace-all regex text replacement)))
  text)
```

`cl-ppcre:regex-replace-all` can take a function instead of a replacement string, which it calls with the text of the whole match and of each group, when its `:simple-calls` argument is true, so the TeX inside each pair of dollar signs is read by `tex-to-mathml` as the regular expression finds it.  The `(?s)` at the start of the first expression lets `.` match a line break, so that a displayed equation can run over several lines.

In `cl-typesetting.asd`, add `(:file "tex")` to the components of `cl-typesetting/book`, after `package`, and `(:file "tex")` to those of `cl-typesetting/tests`, after `mathml`.  In `tests/`, create `tex.lisp`:

```lisp
;;; Copyright (c) 2026 Your Name.  See license.txt for the details.

(in-package :typeset-tests)

(in-suite typesetting)

(test tex-tokens
  "TeX's notation splits into control words, numbers and characters."
  (is (equal '("\\frac" "{" "a" "}" "{" "12.5" "}" "^" "2" "\\," "x")
             (typeset-book::tex-tokens "\\frac{a}{12.5}^2 \\, x"))))

(test tex-to-mathml
  "TeX's notation becomes MathML."
  (is (string= "<math><mrow><mi>x</mi><mo>=</mo><mfrac><mi>a</mi><mi>b</mi></mfrac></mrow></math>"
               (typeset-book:tex-to-mathml "x = \\frac{a}{b}")))
  (is (string= "<math><msubsup><mi>x</mi><mi>i</mi><mn>2</mn></msubsup></math>"
               (typeset-book:tex-to-mathml "x_i^2")))
  (is (string= "<math display=\"block\"><munderover><mo>∑</mo><mrow><mi>i</mi><mo>=</mo><mn>1</mn></mrow><mi>n</mi></munderover></math>"
               (typeset-book:tex-to-mathml "\\sum_{i=1}^{n}" :display t)))
  (is (string= "<math><msqrt><mi>α</mi></msqrt></math>"
               (typeset-book:tex-to-mathml "\\sqrt{\\alpha}")))
  (is (search "<mtable><mtr><mtd><mn>1</mn></mtd><mtd><mn>0</mn></mtd></mtr>"
              (typeset-book:tex-to-mathml "\\begin{pmatrix} 1 & 0 \\\\ 0 & 1 \\end{pmatrix}"))))

(test tex-errors
  "Notation the reader doesn't know is an error, not a guess."
  (signals typeset-book:tex-error (typeset-book:tex-to-mathml "\\frac{a}"))
  (signals typeset-book:tex-error (typeset-book:tex-to-mathml "\\newcommand{x}")))

(test math-in-markup
  "$$...$$ {#id} makes a numbered equation, and $...$ inline mathematics."
  (let ((html (typeset-book:markup-to-html
               (format nil "If $P$ is the power,~%~%$$ S = P $$ {#eq-s}~%"))))
    (is (search "<math><mi>P</mi></math>" html))
    (is (search "<div class=\"equation\" id=\"eq-s\"><math display=\"block\">" html))))
```

#### The Report in TeX's Notation

##### In the File

In `report.md`, replace the MathML in the second paragraph of Focusing and Control, and the paragraphs around it:

```markdown
The answer came from an old idea: the field can be shaped by the arrangement of the coils that produce it, much as a beam of light can be shaped by a lens.  A pair of {{coils}} set at the right angle to each other produces a field that is strong along one line and weak everywhere else [@calhoun-coils].  With more coils, their fields simply add, so that the field of $n$ coils is

$$ F = \sum_{i=1}^{n} F_i $$ {#eq-coils}

where $F_i$ is the field of the $i$th coil alone.  With a third coil, the line can be moved without moving the apparatus.  The present apparatus can direct the field at a point some distance away, choose the form it takes there, and change either in less time than it takes to describe.
```

And in the Measurements section:

```markdown
The figures fit a simple formula closely.  If $P$ is the fraction of full power, and $d$ the distance, the strength is

$$ S = \frac{P}{1 + d / d_0} $$ {#eq-strength}

where $d_0$, the distance at which the strength halves, is about 120 feet for the focused field.
```

##### In the REPL

```lisp
(load "publish.lisp")

(setf tt-book:*epubcheck-command*
      (list "java" "-jar" (namestring (merge-pathnames "epubcheck-5.4.0/epubcheck.jar"
                                                       (user-homedir-pathname)))))

(tt-book:tex-to-mathml "S = \\frac{P}{1 + d / d_0}" :display t)

(tt-book:tex-to-mathml "\\sum_{i=1}^{n} F_i")

(tt-book:tex-to-mathml "\\frac{a}")
```

##### What You Should See

```lisp
* (load "publish.lisp")
To load "cl-typesetting/book":
  Load 1 ASDF system:
    cl-typesetting/book
; Loading "cl-typesetting/book"
..................................................
[package iterate-conditions]......................
[package iterate].................................
[package zpb-ttf].................................
[package pdf].....................................
[package typeset].................................
[package cl-typesetting-hyphen]...................
[package array-utils].............................
[package trivial-indent]..........................
[package documentation-utils].....................
[package plump-lexer].............................
[package plump-dom]...............................
[package plump-parser]............................
[package plump]...................................
[package clss]....................................
[package typeset-css].............................
[package alexandria]..............................
[package alexandria-2]............................
[package trivial-with-current-source-form]........
[package esrap]...................................
[package split-sequence]..........................
[package 3bmd-grammar]............................
[package 3bmd-ext]................................
[package 3bmd]....................................
..................................................
[package cl-ppcre]................................
..................................................
[package babel-encodings].........................
[package babel]...................................
..................................................
[package cffi-sys]................................
[package cffi-features]...........................
[package cffi]....................................
..................................................
[package org.shirakumo.file-attributes]...........
[package pathname-utils]..........................
[package org.shirakumo.filesystem-utils]..........
[package nibbles].................................
[package mmap]....................................
[package 3bz].....................................
..................................................
[package impl-specific-gray]......................
[package trivial-gray-streams]....................
[package salza2]..................................
[package org.shirakumo.zippy].....................
..................................................
[package typeset-book]....
T

* (setf tt-book:*epubcheck-command*
        (list "java" "-jar" (namestring (merge-pathnames "epubcheck-5.4.0/epubcheck.jar"
                                                         (user-homedir-pathname)))))
("java" "-jar" "/home/you/epubcheck-5.4.0/epubcheck.jar")

* (tt-book:tex-to-mathml "S = \\frac{P}{1 + d / d_0}" :display t)
"<math display=\"block\"><mrow><mi>S</mi><mo>=</mo><mfrac><mi>P</mi><mrow><mn>1</mn><mo>+</mo><mi>d</mi><mo>/</mo><msub><mi>d</mi><mn>0</mn></msub></mrow></mfrac></mrow></math>"

* (tt-book:tex-to-mathml "\\sum_{i=1}^{n} F_i")
"<math><mrow><munderover><mo>∑</mo><mrow><mi>i</mi><mo>=</mo><mn>1</mn></mrow><mi>n</mi></munderover><msub><mi>F</mi><mi>i</mi></msub></mrow></math>"

* (tt-book:tex-to-mathml "\\frac{a}")
;; Error (TEX-ERROR): Can't read the TeX: something is missing at the end
```

The first two turn into the same MathML you wrote by hand in Extra Credit Project 3.2.4, and the third, a fraction with one argument, is an error, which names what's wrong with it.

```lisp
(tt-book:publish *report*)

(asdf:test-system "cl-typesetting")
```

##### What You Should See

```lisp
* (tt-book:publish *report*)
NIL
T
"Validating using EPUB version 3.4 rules.
No errors or warnings detected.
Messages: 0 fatals / 0 errors / 0 warnings / 0 infos

EPUBCheck completed
"

* (asdf:test-system "cl-typesetting")

Running test suite TYPESETTING
 Running test NO-TEXT-IS-LOST .
 Running test FIRST-FIT-BREAKS .
 Running test OPTIMAL-KEEPS-TEXT .
 Running test OPTIMAL-IS-MORE-EVEN .
 Running test TOKENS ...
 Running test COMMENTS-AND-LINE-ENDINGS ..
 Running test DECLARATIONS ..
 Running test SPECIFICITY ..
 Running test CASCADE ...
 Running test INHERITANCE-AND-UNITS ....
 Running test BLOCKS ..
 Running test HYPHENATION-MODES ...
 Running test HYPHENATION-EXCEPTIONS .
 Running test LANGUAGES-BY-TAG ....
 Running test HYPHENATE-LIMIT-LINES ..
 Running test LIGATURES ...
 Running test NO-LIGATURE-ACROSS-A-HYPHENATION-POINT .
 Running test FONT-FACES ..
 Running test SMALL-CAPS .
 Running test TRUETYPE-DESCENDERS .
 Running test PAGE-SIZES .....
 Running test PAGE-SELECTORS ....
 Running test MARGIN-BOXES .
 Running test COUNTER-STYLES .
 Running test NAMED-PAGES-AND-PAGE-NUMBERS ...
 Running test NAMED-STRINGS .
 Running test GENERATED-CONTENT .
 Running test WIDOWS-AND-ORPHANS ...
 Running test FORCED-BREAKS ...
 Running test HEADINGS-STAY-WITH-WHAT-FOLLOWS ......
 Running test FOOTNOTES ...
 Running test TOP-FLOATS ..
 Running test BALANCED-COLUMNS .
 Running test PREFORMATTED-TEXT ..
 Running test TARGET-COUNTER-AND-LEADERS ...
 Running test PAGE-RANGES .
 Running test CONTENTS .
 Running test CITATIONS ..
 Running test INDEX-TERMS .
 Running test REFERENCES-SETTLE ..
 Running test MEDIA-QUERIES .
 Running test MARKUP-EXTENSIONS ....
 Running test FENCED-DIVS ..
 Running test FILL-TEMPLATE ..
 Running test EPUB-CONTAINER .....
 Running test PRINT-CHECKS ..
 Running test MARGIN-BOX-FONTS-ARE-CHECKED .
 Running test EPUB-CHECK-WITHOUT-EPUBCHECK ..
 Running test MATH-CONSTANTS ..
 Running test FRACTIONS ...
 Running test SCRIPTS ..
 Running test LIMITS ...
 Running test TABLES .
 Running test EQUATION-REFERENCES .
 Running test TEX-TOKENS .
 Running test TEX-TO-MATHML .....
 Running test TEX-ERRORS ..
 Running test MATH-IN-MARKUP ..
 Did 127 checks.
    Pass: 127 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

The report is the same as before, in both formats, from a source that's much easier to write.

<ul class="pager">
  <li class="previous"><a href="/book/3-02-04-mathml-core/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-03-00-literate-programming/">Next &raquo;</a><li>
</ul>
