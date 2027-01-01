<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-02-00-typesetting/">Typesetting</a></li>
  <li class="active">Finishing cl-typesetting</li>
</ol>

## Project 3.2.2

# Finishing cl-typesetting

<!-- Every transcript below was replayed on 2026-12-31 with SBCL 2.7.0, the 2026-12-26 Quicklisp dist, the DejaVu fonts from their 2.37 release, EPUBCheck 5.4.0 on OpenJDK, and poppler-utils from Ubuntu 24.04's packages, for pdftotext, pdffonts and pdfinfo; each stage against a snapshot of the fork and of the report as they stand at the end of that stage, with an empty ASDF cache.  The fork starts from cl-typesetting's commit 86eba98, the latest on 2026-12-31.  Object numbers, timestamps and the dots that Quicklisp prints while it loads will be different on your computer. -->

The Ledbetter Report is a technical report from the research laboratory of the Citadel, written by its director of research, Colonel Lowell Calhoun, for Major Whitey Ardmore, who has to decide what to do with what the laboratory has found.  It has a title page, a colophon, a contents page, numbered sections, footnotes, a table, a glossary in two columns, citations, a bibliography and an index, and before the Extra Credit Projects are over, numbered equations too.  In this Project, you'll finish cl-typesetting until it can typeset the report from HTML and CSS, as a PDF ready for a printer, and package the same report as an EPUB ready for an e-reader, in ten stages, each of which ends with the report, or a page of it, set a little better than before.

You'll work on two folders side by side: your fork of cl-typesetting, in `~/quicklisp/local-projects/cl-typesetting/`, which is a library other people can use, and the report itself, in `~/ledbetter/`, which is one document that uses it.  Every stage changes the library first, with tests that check the layout it makes, and then shows the change on the report.

### Requirements

* Reads HTML and CSS, and typesets them following the CSS specifications for paged media: pages and margin boxes, page breaks, running headers, page counters, footnotes, floats, multiple columns, generated contents pages and cross-references, and hyphenation
* Typesets a book-length document with quality comparable to LaTeX: optimal line breaking, hyphenation, ligatures and kerning, widows and orphans kept out, an index, citations and a bibliography
* Adds each feature that cl-typesetting lacks, as listed in the comparison in the Case Study
* Produces two outputs from one source: a PDF that a print-on-demand service accepts, with every font embedded, and an EPUB 3.3 file that EPUBCheck accepts
* Reads a plain markup syntax as well, by turning it into HTML first
* Has tests for each new feature that check the layout itself, not just that a file was written
* Published as your own fork of cl-typesetting, keeping its BSD-style licence, and Marc Battyani's copyright notice beside your own, in the source files and documentation

### Tools

* SBCL with Quicklisp, ocicl or Ultralisp.  The library is portable Common Lisp; nothing in this Project is implementation-specific.
* Open source: **cl-typesetting** and **cl-pdf** (BSD-style), forked; **Plump** (zlib), for reading HTML; **CLSS** (zlib), for matching CSS selectors; **Zippy** (zlib), for writing EPUB's ZIP container; **3bmd** (MIT), for the markup, with **cl-ppcre** (BSD) for its extensions; **babel** (MIT); **FiveAM** (BSD); the **DejaVu** fonts (a free licence based on Bitstream Vera's), for the report; **EPUBCheck** (BSD 3-Clause), which needs Java, for checking your EPUBs; **poppler-utils** (GPL), for the `pdftotext`, `pdffonts` and `pdfinfo` commands that look inside your PDFs; any PDF viewer and any e-reader, to look at your output; and optionally **WeasyPrint** (BSD 3-Clause), to compare your pages against another engine's.
* Commercial: none needed.  Prince's free non-commercial licence is optional, to compare against a commercial engine.  A print-on-demand service, and an e-book retailer, if you publish the report in Stage 10 (any provider).

Every library is in Quicklisp, and Stage 1 tells you where to put your fork so that Quicklisp loads it instead of the dist's copy.  You'll need the DejaVu fonts from Stage 5 on, and EPUBCheck from Stage 9 on; both stages say where to get them.

### Building It

#### Stage 1: Your Fork, and the Box-and-Glue Model

Start on GitHub, by forking [cl-typesetting](https://github.com/mbattyani/cl-typesetting) into your own account, and clone your fork into `~/quicklisp/local-projects/`, where Quicklisp looks for your own projects, as you saw in Chapter 1.12.  Quicklisp prefers a system it finds there to the one in its dist, so from now on, `(ql:quickload "cl-typesetting")` loads your copy.

##### On the Command Line

```
$ git clone https://github.com/you/cl-typesetting.git ~/quicklisp/local-projects/cl-typesetting
```

Use your own GitHub account's name in place of `you`.  Then make a folder called `ledbetter` in your home folder, for the report, and start your Lisp there, so that the files you load and write are found in it.

Before you change anything, see what the library does as it stands, by typesetting the report's first page with it.  cl-typesetting describes a document with macros, from Chapter 1.11, which together make a small domain-specific language, like those of Chapter 1.29; underneath them, every box is an instance of a CLOS class, from Chapter 2.5, starting with `box`, which has a width, a height and a baseline.  `compile-text` collects everything inside it into a `text-content`, a list of *boxes*, and `paragraph` starts a new style for the text inside it and ends it with a line break.  `put-string` turns a string into boxes, one `char-box` for each character, and between words, a `white-char-box`, which is a kind of *glue*: a box whose width can stretch and shrink, within limits, so that a line can be justified.  None of this is drawn yet; `draw-pages` cuts the boxes into lines, and the lines into pages, and only `write-document` turns them into a PDF.

##### In the File

In `~/ledbetter/`, create `page-one.lisp`:

```lisp
;;; The first page of the Ledbetter Report, set with cl-typesetting as it stands.

(ql:quickload "cl-typesetting")

(defparameter *opening*
  "The effect that bears Dr. Ledbetter's name was found by accident, in the last week of the laboratory's old programme, when a routine measurement of the magnetic field near the main apparatus gave a reading that no instrument should have given.  The reading was repeated, and then repeated again under conditions that ruled out every fault in the instruments that anyone at the Citadel could suggest.  What remained was an effect, not an error."
  "The first paragraph of the report.")

(defparameter *purpose*
  "This report sets out what the laboratory has learned about the effect since then: how it is produced, how it can be focused and controlled, and what it can and cannot do.  It is written for Major Ardmore, who will have to decide what use to make of it, and so it assumes no knowledge of the laboratory's earlier work."
  "The second paragraph of the report.")

(defun page-one (file)
  "Typeset the first page of the Ledbetter Report into FILE, a PDF."
  (tt:with-document ()
    (let ((content (tt:compile-text (:font "Times-Roman" :font-size 11)
                     (tt:paragraph (:font "Times-Bold" :font-size 18 :h-align :center)
                       "The Ledbetter Effect")
                     (tt:paragraph (:font "Times-Italic" :h-align :center)
                       "A report from the research laboratory of the Citadel")
                     (tt:vspace 18)
                     (tt:paragraph (:h-align :justified)
                       (tt:put-string *opening*))
                     (tt:vspace 6)
                     (tt:paragraph (:h-align :justified)
                       (tt:put-string *purpose*)))))
      (tt:draw-pages content :size :A5 :margins '(54 54 54 54))
      (when pdf:*page*
        (tt:finalize-page pdf:*page*))
      (tt:write-document file))))
```

##### In the REPL

```lisp
(load "page-one.lisp")

(page-one "page-one.pdf")
```

##### What You Should See

```lisp
* (load "page-one.lisp")
To load "cl-typesetting":
  Load 1 ASDF system:
    cl-typesetting
; Loading "cl-typesetting"
[package iterate-conditions]......................
[package iterate].................................
[package zpb-ttf].................................
[package pdf].....................................
[package typeset].................................
[package cl-typesetting-hyphen]............
T

* (page-one "page-one.pdf")
;; Error (UNDEFINED-FUNCTION): The function PDF::EXTENDED-ASCII-P is undefined.
```

cl-typesetting loaded, but `page-one` failed before it wrote anything.  The function it couldn't find isn't in cl-typesetting at all: it's in cl-pdf, which cl-typesetting draws with.  In cl-pdf's last commit, `pdf.lisp` calls `extended-ascii-p`, but the function is defined in `pdf-parser.lisp`, which belongs to a separate system, `cl-pdf-parser`, for reading PDFs rather than writing them.  If you happen to have loaded `cl-pdf-parser` already, you'll never see this error, which is how it went unnoticed.

The fix that's quickest to make is to load `cl-pdf-parser` too.  The fix that's right is in cl-pdf, and you can propose it there, but until it's accepted, your fork has to work with cl-pdf as it is in Quicklisp.  So make the quick fix, and write down why you made it, right where you made it: a dependency that nothing in your own code calls looks like a mistake to the next person who reads it, and without a comment, they'll take it out, and get the error back.

While you're in the system definition, add a system for your tests.  Every stage in this Project adds a feature to the library, and every feature needs a test that checks the layout it makes, without anyone having to open a PDF and look at it.  FiveAM, from Exercise 1.20.15, works on the boxes as well as on anything else, and ASDF's `test-op`, from Chapter 2.29, lets anyone run your tests with `asdf:test-system`.

##### In the File

In `~/quicklisp/local-projects/cl-typesetting/`, open `cl-typesetting.asd`.  Change its `:depends-on`, at the end of the `defsystem` for `:cl-typesetting`, and add an `:in-order-to` option after its `:perform` option, so that testing `cl-typesetting` runs the tests of `cl-typesetting/tests`:

```lisp
    :in-order-to ((test-op (test-op :cl-typesetting/tests)))
```

```lisp
    ;; cl-pdf calls EXTENDED-ASCII-P in pdf.lisp, but defines it only in
    ;; pdf-parser.lisp, which belongs to the separate cl-pdf-parser system.
    ;; Until cl-pdf defines it itself, load cl-pdf-parser too.
    :depends-on (:cl-pdf :cl-pdf-parser))
```

Then add the system for the tests, at the end of the file:

```lisp
(defsystem :cl-typesetting/tests
  :author "Your Name"
  :licence "BSD like licence"
  :description "Tests that check the layout cl-typesetting makes."
  :depends-on (:cl-typesetting :fiveam)
  :pathname "tests/"
  :serial t
  :components ((:file "package")
               (:file "harness")
               (:file "lines"))
  :perform (test-op (op c)
             (uiop:symbol-call :typeset-tests :run-tests)))
```

Make a folder called `tests`, and in it, create `package.lisp`:

```lisp
;;; Copyright (c) 2026 Your Name.  See license.txt for the details.

(in-package :cl-user)

(defpackage :typeset-tests
  (:use :common-lisp :fiveam)
  (:export #:run-tests))
```

And `harness.lisp`, with the functions that every test file uses:

```lisp
;;; Copyright (c) 2026 Your Name.  See license.txt for the details.

(in-package :typeset-tests)

(def-suite typesetting
  :description "Every test of the cl-typesetting fork.")

(defun run-tests ()
  "Run every test of the cl-typesetting fork, and return true if they all pass."
  (run! 'typesetting))

(defun line-string (line)
  "Return the text of LINE, a text line, as a string, with one space
wherever the line has white space."
  (with-output-to-string (stream)
    (let ((space-pending nil))
      (dolist (box (typeset::boxes line))
        (cond ((typeset::char-box-p box)
               (when space-pending
                 (write-char #\Space stream)
                 (setf space-pending nil))
               (write-char (typeset::boxed-char box) stream))
              ((typep box 'typeset::white-char-box)
               (setf space-pending t)))))))

(defun content-lines (content width)
  "Break CONTENT into lines WIDTH points wide, on a page too tall to
fill, and return the text of each line that isn't empty."
  (let ((boxes (typeset:with-text-content (content)
                 (typeset::fit-lines content width 100000 :top))))
    (remove ""
            (mapcar #'line-string
                    (remove-if-not (lambda (box) (typep box 'typeset::text-line))
                                   boxes))
            :test #'string=)))
```

And `lines.lisp`, the first of the tests:

```lisp
;;; Copyright (c) 2026 Your Name.  See license.txt for the details.

(in-package :typeset-tests)

(in-suite typesetting)

(defparameter *calhoun*
  "Colonel Calhoun's laboratory had found that the Ledbetter Effect could be focused, controlled and repeated, which nobody outside the Citadel would believe."
  "A sentence to break into lines.")

(defun calhoun-lines (width)
  "The lines that *CALHOUN* breaks into, set justified in 11-point
Times Roman, WIDTH points wide."
  (content-lines (typeset:compile-text (:font "Times-Roman" :font-size 11)
                   (typeset:paragraph (:h-align :justified)
                     (typeset:put-string *calhoun*)))
                 width))

(defun rejoin-lines (lines)
  "Join LINES back into one string, joining a word that was hyphenated
at the end of a line without its hyphen."
  (with-output-to-string (stream)
    (loop for (line . more) on lines
          do (if (and more (char= (char line (1- (length line))) #\-))
                 (write-string line stream :end (1- (length line)))
                 (progn (write-string line stream)
                        (when more (write-char #\Space stream)))))))

(test no-text-is-lost
  "Breaking a paragraph into lines keeps every word of it."
  (is (string= *calhoun* (rejoin-lines (calhoun-lines 200)))))

(test first-fit-breaks
  "The library as it stands puts as much as it can on each line."
  (is (equal '("Colonel Calhoun's laboratory had found that"
               "the Ledbetter Effect could be focused,"
               "controlled and repeated, which nobody out-"
               "side the Citadel would believe.")
             (calhoun-lines 200))))
```

Each of your files has a copyright notice of its own, with your name in it, and says where the licence is.  The files you'll change keep Marc Battyani's notice, which is his, as they are, and in Stage 10, you'll add your name to `license.txt` beside his.  cl-typesetting's licence is a BSD-style one, and asks only that its notice stay in the source and its documentation; it asks nothing at all of the documents that the library typesets.

`content-lines` uses `fit-lines` to break a `text-content` into lines, as `draw-pages` would, on a page so tall that every line fits on it, and `line-string` turns each line back into text, so that a test can compare the lines with a list of strings.  Neither function is exported from `typeset`, so the tests call them with two colons; a test is the one place where reaching into a package's internals is the point.

##### In the REPL

```lisp
(load "page-one.lisp")

(page-one "page-one.pdf")
```

##### What You Should See

```lisp
* (load "page-one.lisp")
To load "cl-typesetting":
  Load 1 ASDF system:
    cl-typesetting
; Loading "cl-typesetting"
[package iterate-conditions]......................
[package iterate].................................
[package zpb-ttf].................................
[package pdf].....................................
[package typeset].................................
[package cl-typesetting-hyphen].............
T

* (page-one "page-one.pdf")
NIL
```

This time, `page-one` wrote `page-one.pdf`.  Open it in your PDF viewer, and look at the lines.

##### On the Command Line

`pdftotext`, from poppler-utils, prints the text of a PDF, and with its `-layout` option, keeps each line where it is on the page, so that you can check your output in a terminal, or in a test of your own:

```
$ pdftotext -layout page-one.pdf - | head -8
```

##### What You Should See

```
$ pdftotext -layout page-one.pdf - | head -8
                 The Ledbetter Effect
         A report from the research laboratory of the Citadel

The effect that bears Dr. Ledbetter's name was found by accident, in
the last week of the laboratory's old programme, when a routine mea-
surement of the magnetic field near the main apparatus gave a reading
that no instrument should have given. The reading was repeated, and
then repeated again under conditions that ruled out every fault in the in-
```

The paragraph broke "measurement" and "instruments" across lines, so cl-typesetting can already hyphenate, and the lines are justified.  But look at the PDF, and you'll see that some lines are much looser than others, with wide gaps between their words.  That's what the rest of this Project is for.

##### In the REPL

```lisp
(asdf:test-system "cl-typesetting")
```

##### What You Should See

```lisp
* (asdf:test-system "cl-typesetting")

Running test suite TYPESETTING
 Running test NO-TEXT-IS-LOST .
 Running test FIRST-FIT-BREAKS .
 Did 2 checks.
    Pass: 2 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

`first-fit-breaks` records how the library breaks the sentence now, so that when you change the line breaking, in Stage 3, you'll see exactly what changed.

#### Stage 2: Reading HTML and CSS

A browser turns HTML and CSS into a page in four steps, and your typesetter will take the same four.  First, it reads the HTML into a tree of nodes, the *document object model*.  Second, it reads the CSS into rules, each of which pairs a *selector*, which says which elements it applies to, with a list of *declarations*, each of which sets one *property*, such as `font-size`, to a value.  Third, for each element, the *cascade* decides which of the declarations that apply to it wins, and works out the *computed value* of every property: a font size in points, rather than `1.5em`.  Fourth, *layout* turns the styled tree into boxes, lines and pages.

You don't have to write all of it.  Plump, by Yukari Hafner, reads HTML into a tree of nodes, even HTML that isn't well formed, and CLSS, by the same author, matches CSS selectors against Plump's nodes.  But no library in Quicklisp reads CSS itself.  There are libraries that write CSS, such as LASS and css-lite, and libraries that match selectors, such as CLSS and css-selectors, but none that turns a style sheet into rules and declarations.  So you'll write that part, following the CSS Syntax Module Level 3 specification, which describes the parser that every browser uses, step by step.

CSS Syntax reads a style sheet in two passes, as most parsers do.  The *tokenizer* turns the text into tokens: identifiers, numbers, dimensions such as `1.2em`, strings, delimiters, and the brackets around blocks and function arguments.  Before it starts, it turns every carriage return, every carriage return followed by a line feed, and every form feed into a plain line feed, so that a style sheet saved on Windows reads exactly like one saved on Linux.  Then the *parser* gathers the tokens into *component values*, a token or a whole block or function with everything inside it, and the component values into rules.  A rule that starts with `@`, such as `@page`, is an *at-rule*; any other rule is a *qualified rule*, whose prelude, everything before its block, is read as a list of selectors.  Wherever the specification says what to do with a mistake, such as a declaration without a colon, your parser does what it says, which is almost always to skip the mistake and go on, so that one bad rule doesn't lose the rest of the style sheet.

##### In the File

In `cl-typesetting.asd`, add `:cl-typesetting/css` to the `:depends-on` of `cl-typesetting/tests`, and `(:file "css")` after `(:file "lines")` in its components.  Then add a new system at the end of the file, for typesetting HTML and CSS:

```lisp
(defsystem :cl-typesetting/css
  :author "Your Name"
  :licence "BSD like licence"
  :description "Typesetting HTML and CSS with cl-typesetting."
  :depends-on (:cl-typesetting :plump :clss)
  :pathname "css/"
  :serial t
  :components ((:file "package")
               (:file "syntax")
               (:file "cascade")
               (:file "flow")
               (:file "pages")))
```

It's a separate system so that anyone who uses cl-typesetting as it was, through its macros, doesn't have to load Plump and CLSS.  Make a folder called `css`, and in it, create `package.lisp`:

```lisp
;;; Copyright (c) 2026 Your Name.  See license.txt for the details.

(in-package :cl-user)

(defpackage :typeset-css
  (:nicknames :tt-css)
  (:use :common-lisp)
  (:export #:tokenize #:parse-stylesheet #:parse-declarations
           #:stylesheet #:rules #:at-rules
           #:style-rule #:rule-selector #:rule-specificity #:rule-declarations
           #:at-rule #:at-rule-name #:at-rule-prelude #:at-rule-block
           #:css-declaration #:declaration-name #:declaration-value #:declaration-important-p
           #:computed-style #:style-value
           #:typeset-html #:typeset-html-file))
```

And `syntax.lisp`, the tokenizer and the parser:

```lisp
;;; Copyright (c) 2026 Your Name.  See license.txt for the details.

;;; Reading CSS, following CSS Syntax Module Level 3: a tokenizer that
;;; turns a style sheet into tokens, and a parser that turns the tokens
;;; into rules and declarations.

(in-package :typeset-css)

;;; Tokens

(defstruct (token (:constructor make-token (type &optional value unit)))
  "One CSS token.  TYPE is a keyword, such as :IDENT, :NUMBER or
:WHITESPACE; VALUE is its text or number, and UNIT the unit of a
dimension."
  type value unit)

(defmethod print-object ((token token) stream)
  (print-unreadable-object (token stream)
    (format stream "~A~@[ ~S~]~@[ ~A~]" (token-type token) (token-value token) (token-unit token))))

(defun preprocess (text)
  "Return TEXT with every CR LF pair, lone CR and form feed turned into
a line feed, as CSS Syntax requires before tokenizing, so that a style
sheet reads the same whichever line endings it was saved with."
  (with-output-to-string (stream)
    (loop with i = 0
          while (< i (length text))
          do (let ((char (char text i)))
               (cond ((char= char #\Return)
                      (write-char #\Newline stream)
                      (when (and (< (1+ i) (length text))
                                 (char= (char text (1+ i)) #\Newline))
                        (incf i)))
                     ((char= char #\Page) (write-char #\Newline stream))
                     (t (write-char char stream))))
             (incf i))))

(defun css-whitespace-p (char)
  "True if CHAR is white space in CSS."
  (member char '(#\Space #\Tab #\Newline)))

(defun name-start-char-p (char)
  "True if CHAR can start a CSS name."
  (or (alpha-char-p char) (char= char #\_) (> (char-code char) 127)))

(defun name-char-p (char)
  "True if CHAR can appear in a CSS name."
  (or (name-start-char-p char) (digit-char-p char) (char= char #\-)))

(defclass tokenizer ()
  ((text :initarg :text :reader text
         :documentation "The style sheet, preprocessed.")
   (position :initform 0 :accessor position-of
             :documentation "The index of the next character to read."))
  (:documentation "The state of a tokenizer reading one style sheet."))

(defun peek (tokenizer &optional (ahead 0))
  "Return the character AHEAD characters past TOKENIZER's position, or
NIL at the end of its text."
  (let ((index (+ (position-of tokenizer) ahead)))
    (when (< index (length (text tokenizer)))
      (char (text tokenizer) index))))

(defun next-char (tokenizer)
  "Return the next character of TOKENIZER's text, and move past it."
  (prog1 (peek tokenizer)
    (incf (position-of tokenizer))))

(defun valid-escape-p (first second)
  "True if FIRST and SECOND start an escape: a backslash not followed by
a newline."
  (and first (char= first #\\) second (char/= second #\Newline)))

(defun starts-identifier-p (tokenizer &optional (ahead 0))
  "True if the next three characters of TOKENIZER would start an
identifier."
  (let ((first (peek tokenizer ahead))
        (second (peek tokenizer (+ ahead 1)))
        (third (peek tokenizer (+ ahead 2))))
    (cond ((null first) nil)
          ((char= first #\-)
           (or (and second (or (name-start-char-p second) (char= second #\-)))
               (valid-escape-p second third)))
          ((name-start-char-p first) t)
          ((char= first #\\) (valid-escape-p first second)))))

(defun starts-number-p (tokenizer)
  "True if the next characters of TOKENIZER would start a number."
  (let ((first (peek tokenizer))
        (second (peek tokenizer 1))
        (third (peek tokenizer 2)))
    (cond ((null first) nil)
          ((member first '(#\+ #\-))
           (or (and second (digit-char-p second))
               (and second (char= second #\.) third (digit-char-p third))))
          ((char= first #\.) (and second (digit-char-p second)))
          (t (digit-char-p first)))))

(defun consume-escape (tokenizer)
  "Read an escape, after its backslash, and return the character it
stands for."
  (let ((char (next-char tokenizer)))
    (cond ((null char) (code-char #xFFFD))
          ((digit-char-p char 16)
           (let ((digits (list char)))
             (loop repeat 5
                   while (and (peek tokenizer) (digit-char-p (peek tokenizer) 16))
                   do (push (next-char tokenizer) digits))
             (when (and (peek tokenizer) (css-whitespace-p (peek tokenizer)))
               (next-char tokenizer))
             (let ((code (parse-integer (coerce (nreverse digits) 'string) :radix 16)))
               (if (or (zerop code) (> code #x10FFFF) (<= #xD800 code #xDFFF))
                   (code-char #xFFFD)
                   (code-char code)))))
          (t char))))

(defun consume-name (tokenizer)
  "Read a CSS name and return it as a string."
  (with-output-to-string (stream)
    (loop for char = (peek tokenizer)
          do (cond ((and char (name-char-p char))
                    (write-char (next-char tokenizer) stream))
                   ((valid-escape-p char (peek tokenizer 1))
                    (next-char tokenizer)
                    (write-char (consume-escape tokenizer) stream))
                   (t (return))))))

(defun consume-number (tokenizer)
  "Read a number and return its value."
  (let ((start (position-of tokenizer)))
    (when (member (peek tokenizer) '(#\+ #\-))
      (next-char tokenizer))
    (flet ((digits ()
             (loop while (and (peek tokenizer) (digit-char-p (peek tokenizer)))
                   do (next-char tokenizer))))
      (digits)
      (let ((float nil))
        (when (and (eql (peek tokenizer) #\.)
                   (peek tokenizer 1) (digit-char-p (peek tokenizer 1)))
          (setf float t)
          (next-char tokenizer)
          (digits))
        (when (and (member (peek tokenizer) '(#\e #\E))
                   (or (and (peek tokenizer 1) (digit-char-p (peek tokenizer 1)))
                       (and (member (peek tokenizer 1) '(#\+ #\-))
                            (peek tokenizer 2) (digit-char-p (peek tokenizer 2)))))
          (setf float t)
          (next-char tokenizer)
          (when (member (peek tokenizer) '(#\+ #\-))
            (next-char tokenizer))
          (digits))
        (let ((string (subseq (text tokenizer) start (position-of tokenizer))))
          (if float
              (let ((*read-default-float-format* 'double-float))
                (coerce (let ((*read-eval* nil))
                          (read-from-string (substitute #\d #\e (string-downcase string))))
                        'single-float))
              (parse-integer string)))))))

(defun consume-numeric (tokenizer)
  "Read a number, percentage or dimension token."
  (let ((number (consume-number tokenizer)))
    (cond ((starts-identifier-p tokenizer)
           (make-token :dimension number (string-downcase (consume-name tokenizer))))
          ((eql (peek tokenizer) #\%)
           (next-char tokenizer)
           (make-token :percentage number))
          (t (make-token :number number)))))

(defun consume-string (tokenizer quote)
  "Read a string up to its closing QUOTE, and return a string token."
  (make-token
   :string
   (with-output-to-string (stream)
     (loop for char = (next-char tokenizer)
           do (cond ((or (null char) (char= char quote)) (return))
                    ((char= char #\Newline)
                     (decf (position-of tokenizer))
                     (return))
                    ((char= char #\\)
                     (cond ((null (peek tokenizer)))
                           ((char= (peek tokenizer) #\Newline) (next-char tokenizer))
                           (t (write-char (consume-escape tokenizer) stream))))
                    (t (write-char char stream)))))))

(defun consume-url (tokenizer)
  "Read the rest of an unquoted url( token."
  (loop while (and (peek tokenizer) (css-whitespace-p (peek tokenizer)))
        do (next-char tokenizer))
  (make-token
   :url
   (with-output-to-string (stream)
     (loop for char = (next-char tokenizer)
           do (cond ((or (null char) (char= char #\))) (return))
                    ((css-whitespace-p char)
                     (loop while (and (peek tokenizer) (css-whitespace-p (peek tokenizer)))
                           do (next-char tokenizer))
                     (when (eql (peek tokenizer) #\)) (next-char tokenizer))
                     (return))
                    ((char= char #\\) (write-char (consume-escape tokenizer) stream))
                    (t (write-char char stream)))))))

(defun consume-ident-like (tokenizer)
  "Read an identifier, function or url token."
  (let ((name (consume-name tokenizer)))
    (cond ((and (string-equal name "url") (eql (peek tokenizer) #\())
           (next-char tokenizer)
           (let ((ahead (loop for i from 0
                              while (and (peek tokenizer i) (css-whitespace-p (peek tokenizer i)))
                              finally (return (peek tokenizer i)))))
             (if (member ahead '(#\" #\'))
                 (make-token :function "url")
                 (consume-url tokenizer))))
          ((eql (peek tokenizer) #\()
           (next-char tokenizer)
           (make-token :function (string-downcase name)))
          (t (make-token :ident name)))))

(defun consume-comments (tokenizer)
  "Skip any comments at TOKENIZER's position."
  (loop while (and (eql (peek tokenizer) #\/) (eql (peek tokenizer 1) #\*))
        do (let ((end (search "*/" (text tokenizer) :start2 (+ 2 (position-of tokenizer)))))
             (setf (position-of tokenizer)
                   (if end (+ end 2) (length (text tokenizer)))))))

(defun consume-token (tokenizer)
  "Read the next token from TOKENIZER, or return NIL at the end."
  (consume-comments tokenizer)
  (let ((char (peek tokenizer)))
    (cond ((null char) nil)
          ((css-whitespace-p char)
           (loop while (and (peek tokenizer) (css-whitespace-p (peek tokenizer)))
                 do (next-char tokenizer))
           (make-token :whitespace))
          ((member char '(#\" #\'))
           (next-char tokenizer)
           (consume-string tokenizer char))
          ((char= char #\#)
           (next-char tokenizer)
           (if (or (and (peek tokenizer) (name-char-p (peek tokenizer)))
                   (valid-escape-p (peek tokenizer) (peek tokenizer 1)))
               (make-token :hash (consume-name tokenizer))
               (make-token :delim #\#)))
          ((starts-number-p tokenizer) (consume-numeric tokenizer))
          ((and (char= char #\-) (eql (peek tokenizer 1) #\-) (eql (peek tokenizer 2) #\>))
           (incf (position-of tokenizer) 3)
           (make-token :cdc))
          ((starts-identifier-p tokenizer) (consume-ident-like tokenizer))
          ((char= char #\@)
           (next-char tokenizer)
           (if (starts-identifier-p tokenizer)
               (make-token :at-keyword (string-downcase (consume-name tokenizer)))
               (make-token :delim #\@)))
          ((and (char= char #\<) (eql (peek tokenizer 1) #\!)
                (eql (peek tokenizer 2) #\-) (eql (peek tokenizer 3) #\-))
           (incf (position-of tokenizer) 4)
           (make-token :cdo))
          (t
           (next-char tokenizer)
           (case char
             (#\: (make-token :colon))
             (#\; (make-token :semicolon))
             (#\, (make-token :comma))
             (#\[ (make-token :open-square))
             (#\] (make-token :close-square))
             (#\( (make-token :open-paren))
             (#\) (make-token :close-paren))
             (#\{ (make-token :open-curly))
             (#\} (make-token :close-curly))
             (t (make-token :delim char)))))))

(defun tokenize (text)
  "Return the list of CSS tokens in TEXT, a string."
  (let ((tokenizer (make-instance 'tokenizer :text (preprocess text))))
    (loop for token = (consume-token tokenizer)
          while token
          collect token)))

;;; Component values: tokens, with blocks and functions gathered up

(defstruct (css-function (:constructor make-css-function (name arguments)))
  "A function in a CSS value, such as counter(page): its NAME and the
component values of its ARGUMENTS."
  name arguments)

(defstruct (simple-block (:constructor make-simple-block (opener contents)))
  "A block in brackets: its OPENER, :OPEN-CURLY, :OPEN-SQUARE or
:OPEN-PAREN, and its CONTENTS."
  opener contents)

(defun closer-of (opener)
  "The token type that closes a block opened by OPENER."
  (ecase opener
    (:open-curly :close-curly)
    (:open-square :close-square)
    (:open-paren :close-paren)
    (:function :close-paren)))

(defun consume-component-value (tokens)
  "Read one component value from the head of TOKENS.  Return it, and
the tokens after it."
  (let ((token (first tokens)))
    (case (token-type token)
      ((:open-curly :open-square :open-paren)
       (multiple-value-bind (contents rest)
           (consume-until (rest tokens) (closer-of (token-type token)))
         (values (make-simple-block (token-type token) contents) rest)))
      (:function
       (multiple-value-bind (contents rest)
           (consume-until (rest tokens) :close-paren)
         (values (make-css-function (token-value token) contents) rest)))
      (t (values token (rest tokens))))))

(defun consume-until (tokens closer)
  "Read component values from TOKENS until a token of type CLOSER.
Return them, and the tokens after the closer."
  (let ((values '()))
    (loop
      (cond ((null tokens) (return (values (nreverse values) nil)))
            ((eq (token-type (first tokens)) closer)
             (return (values (nreverse values) (rest tokens))))
            (t (multiple-value-bind (value rest) (consume-component-value tokens)
                 (push value values)
                 (setf tokens rest)))))))

(defun component-values (tokens)
  "Turn TOKENS into a list of component values."
  (nth-value 0 (consume-until tokens :end-of-input)))

;;; Rules and declarations

(defclass css-declaration ()
  ((name :initarg :name :reader declaration-name
         :documentation "The property's name, in lower case.")
   (value :initarg :value :reader declaration-value
          :documentation "The component values of the value, trimmed.")
   (important :initarg :important :initform nil :reader declaration-important-p
              :documentation "True if the declaration ended in !important."))
  (:documentation "One CSS declaration, such as font-size: 12pt."))

(defmethod print-object ((object css-declaration) stream)
  (print-unreadable-object (object stream :type t)
    (format stream "~A" (declaration-name object))))

(defclass at-rule ()
  ((name :initarg :name :reader at-rule-name
         :documentation "The at-rule's name, without its @.")
   (prelude :initarg :prelude :reader at-rule-prelude
            :documentation "The component values before its block.")
   (block :initarg :block :initform nil :reader at-rule-block
          :documentation "The component values in its block, if it has one."))
  (:documentation "An at-rule, such as @page or @font-face."))

(defmethod print-object ((object at-rule) stream)
  (print-unreadable-object (object stream :type t)
    (format stream "@~A" (at-rule-name object))))

(defclass qualified-rule ()
  ((prelude :initarg :prelude :reader rule-prelude
            :documentation "The component values before its block: the selectors.")
   (block :initarg :block :reader rule-block
          :documentation "The component values in its block: the declarations."))
  (:documentation "A rule with a prelude and a block, before its prelude is read as selectors."))

(defun whitespace-token-p (value)
  "True if VALUE is a whitespace token."
  (and (token-p value) (eq (token-type value) :whitespace)))

(defun trim-whitespace (values)
  "Remove whitespace tokens from both ends of VALUES."
  (let ((start (position-if-not #'whitespace-token-p values))
        (end (position-if-not #'whitespace-token-p values :from-end t)))
    (if start (subseq values start (1+ end)) '())))

(defun consume-rules (values &key top-level)
  "Read a list of rules from VALUES, a list of component values."
  (let ((rules '()))
    (loop
      (let ((value (first values)))
        (cond ((null values) (return (nreverse rules)))
              ((whitespace-token-p value) (pop values))
              ((and (token-p value) (member (token-type value) '(:cdo :cdc)))
               (pop values)
               (unless top-level
                 (push (make-instance 'qualified-rule :prelude '() :block '()) rules)))
              ((and (token-p value) (eq (token-type value) :at-keyword))
               (pop values)
               (let ((prelude '()))
                 (loop
                   (let ((next (pop values)))
                     (cond ((null next)
                            (push (make-instance 'at-rule :name (token-value value)
                                                          :prelude (trim-whitespace (nreverse prelude)))
                                  rules)
                            (return))
                           ((and (token-p next) (eq (token-type next) :semicolon))
                            (push (make-instance 'at-rule :name (token-value value)
                                                          :prelude (trim-whitespace (nreverse prelude)))
                                  rules)
                            (return))
                           ((and (simple-block-p next) (eq (simple-block-opener next) :open-curly))
                            (push (make-instance 'at-rule :name (token-value value)
                                                          :prelude (trim-whitespace (nreverse prelude))
                                                          :block (simple-block-contents next))
                                  rules)
                            (return))
                           (t (push next prelude)))))))
              (t
               (let ((prelude '()))
                 (loop
                   (let ((next (pop values)))
                     (cond ((null next) (return))
                           ((and (simple-block-p next) (eq (simple-block-opener next) :open-curly))
                            (push (make-instance 'qualified-rule
                                                 :prelude (trim-whitespace (nreverse prelude))
                                                 :block (simple-block-contents next))
                                  rules)
                            (return))
                           (t (push next prelude))))))))))))

(defun split-on (values type)
  "Split VALUES, a list of component values, at each token of TYPE."
  (let ((parts '()) (part '()))
    (dolist (value values)
      (if (and (token-p value) (eq (token-type value) type))
          (progn (push (nreverse part) parts) (setf part '()))
          (push value part)))
    (push (nreverse part) parts)
    (nreverse parts)))

(defun important-suffix-p (values)
  "True if VALUES end in !important, with optional white space."
  (let* ((trimmed (trim-whitespace values))
         (last (car (last trimmed)))
         (before (trim-whitespace (butlast trimmed))))
    (and last (token-p last) (eq (token-type last) :ident)
         (string-equal (token-value last) "important")
         before
         (let ((bang (car (last before))))
           (and (token-p bang) (eq (token-type bang) :delim) (eql (token-value bang) #\!))))))

(defun parse-declaration (values)
  "Read one declaration from VALUES, or return NIL if they don't make one."
  (let ((values (trim-whitespace values)))
    (when (and values (token-p (first values)) (eq (token-type (first values)) :ident))
      (let ((name (string-downcase (token-value (first values))))
            (rest (trim-whitespace (rest values))))
        (when (and rest (token-p (first rest)) (eq (token-type (first rest)) :colon))
          (let* ((value (trim-whitespace (rest rest)))
                 (important (important-suffix-p value)))
            (when important
              (setf value (trim-whitespace (butlast (trim-whitespace (butlast (trim-whitespace value)))))))
            (make-instance 'css-declaration :name name :value value :important important)))))))

(defun parse-declarations (values)
  "Read the declarations in VALUES, the contents of a block, skipping
any that are malformed, as CSS requires.  VALUES may also be a string."
  (let ((values (if (stringp values) (component-values (tokenize values)) values)))
    (remove nil (mapcar #'parse-declaration (split-on values :semicolon)))))

;;; Turning component values back into text

(defun serialize (values)
  "Write VALUES, a list of component values, back out as CSS text."
  (with-output-to-string (stream)
    (dolist (value values)
      (serialize-value value stream))))

(defun serialize-value (value stream)
  "Write one component VALUE to STREAM as CSS text."
  (cond ((css-function-p value)
         (format stream "~A(~A)" (css-function-name value)
                 (serialize (css-function-arguments value))))
        ((simple-block-p value)
         (destructuring-bind (open close)
             (ecase (simple-block-opener value)
               (:open-curly '("{" "}"))
               (:open-square '("[" "]"))
               (:open-paren '("(" ")")))
           (format stream "~A~A~A" open (serialize (simple-block-contents value)) close)))
        (t
         (let ((v (token-value value)))
           (ecase (token-type value)
             (:ident (write-string v stream))
             (:at-keyword (format stream "@~A" v))
             (:hash (format stream "#~A" v))
             (:string (format stream "\"~A\"" v))
             (:url (format stream "url(~A)" v))
             (:number (format stream "~A" v))
             (:percentage (format stream "~A%" v))
             (:dimension (format stream "~A~A" v (token-unit value)))
             (:whitespace (write-char #\Space stream))
             (:delim (write-char v stream))
             (:colon (write-char #\: stream))
             (:semicolon (write-char #\; stream))
             (:comma (write-char #\, stream))
             ((:cdo :cdc :open-square :close-square :open-paren :close-paren
               :open-curly :close-curly) nil))))))

;;; Selectors and specificity

(defclass style-rule ()
  ((selector :initarg :selector :reader rule-selector
             :documentation "One selector, as a string that CLSS can match.")
   (specificity :initarg :specificity :reader rule-specificity
                :documentation "The selector's specificity, a list (IDS CLASSES TYPES).")
   (order :initarg :order :reader rule-order
          :documentation "The rule's position among all the rules of its style sheets.")
   (declarations :initarg :declarations :reader rule-declarations
                 :documentation "The rule's declarations."))
  (:documentation "A style rule with a single selector, ready for the cascade."))

(defmethod print-object ((object style-rule) stream)
  (print-unreadable-object (object stream :type t)
    (format stream "~S ~S" (rule-selector object) (rule-specificity object))))

(defun selector-specificity (selector)
  "Return the specificity of SELECTOR, a string holding one selector,
as a list (IDS CLASSES TYPES): the number of ID selectors; of class,
attribute and pseudo-class selectors; and of type selectors."
  (let ((ids 0) (classes 0) (types 0))
    (labels ((walk (form)
               (when (consp form)
                 (case (first form)
                   (:c-id (incf ids))
                   ((:c-class :c-attr-exists :c-attr-equal :c-pseudo) (incf classes))
                   (:c-tag (unless (equal (second form) "*") (incf types)))
                   (t (mapc #'walk (rest form)))))))
      (walk (clss:parse-selector selector)))
    (list ids classes types)))

(defun specificity> (a b)
  "True if specificity A outranks specificity B."
  (loop for x in a
        for y in b
        do (cond ((> x y) (return t))
                 ((< x y) (return nil)))))

(defclass stylesheet ()
  ((rules :initarg :rules :initform '() :accessor rules
          :documentation "The style rules, one for each selector, in order.")
   (at-rules :initarg :at-rules :initform '() :accessor at-rules
             :documentation "The at-rules, in order."))
  (:documentation "A parsed style sheet."))

(defun parse-stylesheet (text &key (start 0))
  "Parse TEXT, a string of CSS, into a stylesheet.  Each rule's ORDER
counts from START, so that rules from several style sheets can be
ordered together."
  (let ((style-rules '()) (at-rules '()) (order start))
    (dolist (rule (consume-rules (component-values (tokenize text)) :top-level t))
      (etypecase rule
        (at-rule (push rule at-rules))
        (qualified-rule
         (let ((declarations (parse-declarations (rule-block rule))))
           (dolist (part (split-on (rule-prelude rule) :comma))
             (let ((selector (string-trim " " (serialize (trim-whitespace part)))))
               (when (plusp (length selector))
                 (push (make-instance 'style-rule
                                      :selector selector
                                      :specificity (selector-specificity selector)
                                      :order (incf order)
                                      :declarations declarations)
                       style-rules))))))))
    (make-instance 'stylesheet :rules (nreverse style-rules) :at-rules (nreverse at-rules))))
```

You could write much of the tokenizer with the regular expressions of Chapter 1.21, but the specification describes it one character at a time, and following it exactly is the surest way to read CSS as browsers do.  So the tokenizer is a small class with a position in its text, `peek` and `next-char` are all it needs to read it, and each `consume-` function is one section of the specification, under the same name.  A number with a decimal point or an exponent is read as a float with the Lisp reader, which is safe only because `*read-eval*` is bound to `nil` and the string has already been checked to hold nothing but digits, signs, a point and an exponent.

Once a rule's prelude has been split at its commas, `parse-stylesheet` makes one `style-rule` for each selector, since each one has its own *specificity*: how many ID selectors it has, then how many class, attribute and pseudo-class selectors, then how many type selectors.  Rather than parse selectors a second time, `selector-specificity` asks CLSS to parse each one, and counts the parts of the list that CLSS returns.  Each rule also gets an `order`, its position among all the rules that apply to the document, since when two rules are equally specific, the one that comes later wins.

Next, the cascade.  Each property your typesetter understands is an instance of `property`, with its initial value, whether it's *inherited*, which means an element that doesn't declare it takes its parent's value, as `font-size` does, and a function that turns a declared value into a computed one.  Some properties are *shorthands*, such as `margin`, which sets all four of `margin-top`, `margin-right`, `margin-bottom` and `margin-left` at once; the cascade expands each shorthand into its longhands before it compares them.  Every document starts from the *user agent's style sheet*, the defaults that make an `h1` big and bold and a `p` a block with space around it, which the HTML standard describes for browsers, and which you'll cut down to what a typesetter needs.

Create `cascade.lisp`:

```lisp
;;; Copyright (c) 2026 Your Name.  See license.txt for the details.

;;; The cascade: which declarations apply to an element, which of them
;;; wins, and what each property's computed value is.

(in-package :typeset-css)

;;; Properties

(defclass property ()
  ((name :initarg :name :reader property-name
         :documentation "The property's name, such as \"font-size\".")
   (initial :initarg :initial :reader property-initial
            :documentation "The property's initial value, as CSS text.")
   (inherited :initarg :inherited :reader property-inherited-p
              :documentation "True if the property is inherited.")
   (compute :initarg :compute :reader property-compute
            :documentation "A function of a declared value, the computed style
of the element so far and that of its parent, which returns the computed value."))
  (:documentation "A CSS property that this typesetter understands."))

(defvar *properties* (make-hash-table :test 'equal)
  "Every property the typesetter understands, by name, in the order they
were added, so that a property can be computed from those before it.")

(defvar *property-order* '()
  "The names of the properties, in the order they're computed.")

(defvar *shorthands* (make-hash-table :test 'equal)
  "Functions that expand a shorthand property's value into a list of
(NAME . VALUE) pairs of longhands, by the shorthand's name.")

(defun add-property (name initial inherited compute)
  "Add a property called NAME, with an INITIAL value given as CSS text.
INHERITED is true if it inherits.  COMPUTE is a function of three
arguments: the declared value, the element's computed style and its
parent's.  Properties are computed in the order they were added."
  (setf (gethash name *properties*)
        (make-instance 'property :name name :initial initial
                                 :inherited inherited :compute compute))
  (unless (member name *property-order* :test #'string=)
    (setf *property-order* (append *property-order* (list name))))
  name)

(defun add-shorthand (name expander)
  "Add a shorthand property called NAME.  EXPANDER is a function of the
declared value that returns a list of (LONGHAND . VALUE) pairs."
  (setf (gethash name *shorthands*) expander)
  name)

;;; Reading values

(defun value-tokens (values)
  "VALUES, without white space."
  (remove-if #'whitespace-token-p values))

(defun ident-value (values)
  "If VALUES is a single identifier, return it as a keyword."
  (let ((values (value-tokens values)))
    (when (and (= (length values) 1) (token-p (first values))
               (eq (token-type (first values)) :ident))
      (intern (string-upcase (token-value (first values))) :keyword))))

(defun keyword-value (values allowed)
  "If VALUES is a single identifier among ALLOWED, a list of keywords,
return it; otherwise return NIL."
  (let ((ident (ident-value values)))
    (when (member ident allowed) ident)))

(defparameter *points-per-unit*
  '(("pt" . 1) ("px" . 3/4) ("in" . 72) ("cm" . 72/2.54) ("mm" . 72/25.4)
    ("pc" . 12) ("q" . 72/101.6))
  "How many points there are in each absolute unit of length.")

(defun length-points (value font-size &optional (percent-of nil))
  "Return VALUE, one component value holding a length, in points.
FONT-SIZE is the size that em units are relative to, and PERCENT-OF
the length that a percentage is a percentage of.  Return NIL if VALUE
isn't a length."
  (when (token-p value)
    (case (token-type value)
      (:dimension
       (let ((unit (token-unit value))
             (number (token-value value)))
         (cond ((string= unit "em") (* number font-size))
               ((string= unit "rem") (* number 12))
               ((string= unit "ex") (* number font-size 1/2))
               (t (let ((factor (cdr (assoc unit *points-per-unit* :test #'string=))))
                    (when factor (float (* number factor))))))))
      (:number (when (zerop (token-value value)) 0))
      (:percentage (when percent-of (* (token-value value) percent-of 1/100))))))

(defun single-length (values font-size &optional percent-of)
  "If VALUES is a single length, return it in points."
  (let ((values (value-tokens values)))
    (when (= (length values) 1)
      (length-points (first values) font-size percent-of))))

;;; Computed styles

(defclass computed-style ()
  ((values :initform (make-hash-table :test 'equal) :reader style-values
           :documentation "The computed value of each property, by name.")
   (node :initarg :node :initform nil :reader style-node
         :documentation "The element this is the style of."))
  (:documentation "The computed values of every property, for one element."))

(defun style-value (style name)
  "Return the computed value of the property called NAME in STYLE."
  (multiple-value-bind (value found) (gethash name (style-values style))
    (unless found
      (error "There is no property called ~S." name))
    value))

(defun (setf style-value) (value style name)
  "Set the computed value of the property called NAME in STYLE."
  (setf (gethash name (style-values style)) value))

;;; The user agent's style sheet

(defparameter *user-agent-css*
  "html, body, div, p, h1, h2, h3, h4, h5, h6, ul, ol, li, blockquote, pre,
   section, article, header, footer, nav, aside, figure, figcaption, table,
   dl, dt, dd, address, hr, main { display: block }
   li { display: list-item }
   head, script, style, title, meta, link { display: none }
   p { margin-top: 1em; margin-bottom: 1em }
   h1 { font-size: 2em; margin-top: 0.67em; margin-bottom: 0.67em; font-weight: bold }
   h2 { font-size: 1.5em; margin-top: 0.83em; margin-bottom: 0.83em; font-weight: bold }
   h3 { font-size: 1.17em; margin-top: 1em; margin-bottom: 1em; font-weight: bold }
   h4, h5, h6 { margin-top: 1.33em; margin-bottom: 1.33em; font-weight: bold }
   b, strong { font-weight: bold }
   i, em, cite, var, dfn { font-style: italic }
   code, kbd, samp, pre { font-family: monospace }
   blockquote, figure { margin-left: 40px; margin-right: 40px; margin-top: 1em; margin-bottom: 1em }
   ul, ol { margin-top: 1em; margin-bottom: 1em; padding-left: 40px }"
  "The defaults that every document starts from, following the HTML
standard's rendering section, cut down to what this typesetter needs.")

;;; Collecting and sorting declarations

(defun expand-declaration (declaration)
  "Return a list of (NAME VALUE IMPORTANT) for DECLARATION, expanding a
shorthand into its longhands."
  (let ((name (declaration-name declaration))
        (value (declaration-value declaration))
        (important (declaration-important-p declaration)))
    (let ((expander (gethash name *shorthands*)))
      (if expander
          (loop for (longhand . longhand-value) in (funcall expander value)
                collect (list longhand longhand-value important))
          (list (list name value important))))))

(defun matching-declarations (node stylesheets)
  "Return the declarations from STYLESHEETS that apply to NODE, as a
list of (NAME VALUE IMPORTANT) from lowest priority to highest.
STYLESHEETS is a list of (ORIGIN . STYLESHEET), ORIGIN being :USER-AGENT
or :AUTHOR."
  (let ((entries '()))
    (loop for (origin . stylesheet) in stylesheets
          do (dolist (rule (rules stylesheet))
               (when (ignore-errors (clss:node-matches-p (rule-selector rule) node))
                 (dolist (declaration (rule-declarations rule))
                   (dolist (expanded (expand-declaration declaration))
                     (push (list expanded origin (rule-specificity rule) (rule-order rule))
                           entries))))))
    (let ((inline (plump:attribute node "style")))
      (when inline
        (dolist (declaration (parse-declarations inline))
          (dolist (expanded (expand-declaration declaration))
            (push (list expanded :author '(1000 0 0) most-positive-fixnum) entries)))))
    (flet ((rank (entry)
             (destructuring-bind ((name value important) origin specificity order) entry
               (declare (ignore name value))
               (list (cond ((and important (eq origin :author)) 2)
                           ((eq origin :author) 1)
                           (t 0))
                     specificity order))))
      (mapcar #'first
              (sort entries
                    (lambda (a b)
                      (destructuring-bind (rank-a spec-a order-a) (rank a)
                        (destructuring-bind (rank-b spec-b order-b) (rank b)
                          (cond ((/= rank-a rank-b) (< rank-a rank-b))
                                ((specificity> spec-b spec-a) t)
                                ((specificity> spec-a spec-b) nil)
                                (t (< order-a order-b)))))))))))

(defun compute-style (node parent-style stylesheets)
  "Return the computed style of NODE, an element, whose parent has
PARENT-STYLE (or NIL at the root), with the rules of STYLESHEETS."
  (let ((declared (make-hash-table :test 'equal))
        (style (make-instance 'computed-style :node node)))
    (dolist (entry (matching-declarations node stylesheets))
      (destructuring-bind (name value important) entry
        (declare (ignore important))
        (setf (gethash name declared) value)))
    (dolist (name *property-order*)
      (let* ((property (gethash name *properties*))
             (declared-value (gethash name declared))
             (keyword (and declared-value (ident-value declared-value))))
        (setf (style-value style name)
              (cond ((and parent-style
                          (or (eq keyword :inherit)
                              (and (null declared-value) (property-inherited-p property))))
                     (style-value parent-style name))
                    (t
                     (let ((value (if (and declared-value (not (member keyword '(:initial :inherit))))
                                      declared-value
                                      (component-values (tokenize (property-initial property))))))
                       (or (ignore-errors
                            (funcall (property-compute property) value style parent-style))
                           (funcall (property-compute property)
                                    (component-values (tokenize (property-initial property)))
                                    style parent-style))))))))
    style))

(defun parent-font-size (parent-style)
  "The font size that relative font sizes are relative to: the parent's,
or 12 points at the root."
  (if parent-style (style-value parent-style "font-size") 12))

;;; The properties, in the order they're computed

(add-property "display" "inline" nil
  (lambda (value style parent)
    (declare (ignore style parent))
    (keyword-value value '(:block :inline :none :list-item))))

(add-property "font-size" "medium" t
  (lambda (value style parent)
    (declare (ignore style))
    (let ((base (parent-font-size parent)))
      (case (ident-value value)
        (:medium 12) (:small 10) (:large 14.4) (:x-large 18) (:xx-large 24) (:x-small 9)
        (:smaller (* base 5/6)) (:larger (* base 1.2))
        (t (single-length value base base))))))

(add-property "font-family" "serif" t
  (lambda (value style parent)
    (declare (ignore style parent))
    (loop for part in (split-on value :comma)
          for tokens = (value-tokens part)
          when tokens
            collect (if (eq (token-type (first tokens)) :string)
                        (token-value (first tokens))
                        (format nil "~{~A~^ ~}" (mapcar #'token-value tokens))))))

(add-property "font-weight" "normal" t
  (lambda (value style parent)
    (declare (ignore style parent))
    (let ((values (value-tokens value)))
      (if (and values (eq (token-type (first values)) :number))
          (if (>= (token-value (first values)) 600) :bold :normal)
          (keyword-value value '(:normal :bold))))))

(add-property "font-style" "normal" t
  (lambda (value style parent)
    (declare (ignore style parent))
    (let ((keyword (keyword-value value '(:normal :italic :oblique))))
      (if (eq keyword :oblique) :italic keyword))))

(add-property "line-height" "1.2" t
  (lambda (value style parent)
    (declare (ignore parent))
    (let ((values (value-tokens value))
          (font-size (style-value style "font-size")))
      (cond ((eq (ident-value value) :normal) 1.2)
            ((eq (token-type (first values)) :number) (token-value (first values)))
            (t (/ (single-length value font-size font-size) font-size))))))

(add-property "text-align" "start" t
  (lambda (value style parent)
    (declare (ignore style parent))
    (let ((keyword (keyword-value value '(:start :left :right :center :justify :end))))
      (case keyword (:start :left) (:end :right) (t keyword)))))

(add-property "text-indent" "0" t
  (lambda (value style parent)
    (declare (ignore parent))
    (single-length value (style-value style "font-size") 0)))

(dolist (side '("top" "right" "bottom" "left"))
  (dolist (box '("margin" "padding"))
    (add-property (format nil "~A-~A" box side) "0" nil
      (lambda (value style parent)
        (declare (ignore parent))
        (if (eq (ident-value value) :auto)
            0
            (single-length value (style-value style "font-size") 0))))))

(defun box-shorthand (box)
  "Return an expander for the BOX shorthand, margin or padding, which
takes one to four values for the top, right, bottom and left sides."
  (lambda (value)
    (let* ((parts (value-tokens value))
           (parts (mapcar #'list parts)))
      (destructuring-bind (top &optional (right top) (bottom top) (left right)) parts
        (loop for side in '("top" "right" "bottom" "left")
              for part in (list top right bottom left)
              collect (cons (format nil "~A-~A" box side) part))))))

(add-shorthand "margin" (box-shorthand "margin"))
(add-shorthand "padding" (box-shorthand "padding"))
```

`matching-declarations` sorts every declaration that applies to an element by the three things that decide the cascade, in order: its origin and importance, so that an author's `!important` beats the author's other declarations, which beat the user agent's; its selector's specificity; and its order.  Then `compute-style` keeps the last value declared for each property, and computes the properties in the order they were added, so that a property such as `line-height` can use the computed `font-size` that comes before it.  If a computation fails, because a value is one your typesetter doesn't understand, the property falls back to its initial value, just as a browser ignores a declaration it can't use.

Now turn the styled tree into boxes.  Each element whose `display` is `block` or `list-item` becomes a *block*, a `block-item` that holds a cl-typesetting `text-content` with the boxes of its text, and inline elements, such as `em`, change the text style inside it.  An element that holds blocks of its own, such as `body` or `section`, doesn't make a block itself; instead, it puts a `(:start style)` marker before its children's blocks and an `(:end style)` marker after them, so that its margins and padding can be applied around them.  For now, the fonts come from the 14 that every PDF reader has, Times, Helvetica and Courier among them, which CSS's generic families, `serif`, `sans-serif` and `monospace`, map to.

Create `flow.lisp`:

```lisp
;;; Copyright (c) 2026 Your Name.  See license.txt for the details.

;;; Turning styled HTML into cl-typesetting's boxes: one block for each
;;; block-level element, holding the boxes of its text.

(in-package :typeset-css)

;;; Fonts

(defparameter *generic-families*
  '(("serif" . "Times") ("sans-serif" . "Helvetica") ("monospace" . "Courier"))
  "The PDF standard fonts that CSS's generic font families map to.")

(defun standard-font-name (family weight style)
  "The name of the PDF standard font for FAMILY, one of Times,
Helvetica and Courier, in WEIGHT and STYLE."
  (let ((bold (eq weight :bold))
        (italic (eq style :italic)))
    (if (string= family "Times")
        (cond ((and bold italic) "Times-BoldItalic")
              (bold "Times-Bold")
              (italic "Times-Italic")
              (t "Times-Roman"))
        (cond ((and bold italic) (format nil "~A-BoldOblique" family))
              (bold (format nil "~A-Bold" family))
              (italic (format nil "~A-Oblique" family))
              (t family)))))

(defun resolve-font (style)
  "Return the cl-pdf font for the computed STYLE's font-family,
font-weight and font-style: the first family in its list that's
available."
  (let ((weight (style-value style "font-weight"))
        (slant (style-value style "font-style")))
    (loop for family in (style-value style "font-family")
          for standard = (cdr (assoc family *generic-families* :test #'string-equal))
          when standard
            do (return (pdf:get-font (standard-font-name standard weight slant)))
          finally (return (pdf:get-font (standard-font-name "Times" weight slant))))))

(defun text-style-for (style)
  "Return a cl-typesetting text style that sets the font, size and
leading of the computed STYLE."
  (make-instance 'typeset::text-style
                 :font (resolve-font style)
                 :font-size (float (style-value style "font-size"))
                 :leading-ratio (float (style-value style "line-height"))))

(defun use-text-style (text-style)
  "Make TEXT-STYLE current for the boxes made next, and put it in the
content, so that it's current again when the boxes are drawn."
  (typeset::use-style text-style)
  (typeset::add-box text-style))

;;; Blocks

(defclass block-item ()
  ((style :initarg :style :reader block-style
          :documentation "The computed style of the block's element.")
   (content :initarg :content :reader block-content
            :documentation "The cl-typesetting text content of the block's text.")
   (first-text-style :initarg :first-text-style :reader block-first-text-style
                     :documentation "The text style in effect at the start of the block."))
  (:documentation "A block of text, such as a paragraph or a heading, made from one element."))

(defun element-p (node)
  "True if NODE is an element."
  (typep node 'plump:element))

(defun block-level-p (style)
  "True if the computed STYLE makes its element a block."
  (member (style-value style "display") '(:block :list-item)))

(defvar *stylesheets* '()
  "The style sheets for the document being typeset, as a list of
(ORIGIN . STYLESHEET).")

(defvar *pending-space* nil
  "True if white space has been seen in the current block since its
last word, but not yet added to it.")

(defun add-text (string)
  "Add STRING, the text of a text node, to the current content,
collapsing every run of white space into one space, as CSS's
white-space: normal does, even across elements."
  (let ((start 0) (length (length string)))
    (loop while (< start length)
          do (let ((space-start (position-if #'css-whitespace-p string :start start)))
               (when (> (or space-start length) start)
                 (when *pending-space*
                   (typeset:put-string " ")
                   (setf *pending-space* nil))
                 (typeset:put-string (subseq string start (or space-start length))))
               (if space-start
                   (progn (setf *pending-space* t)
                          (setf start (or (position-if-not #'css-whitespace-p string
                                                           :start space-start)
                                          length)))
                   (setf start length))))))

(defun add-inline (node style)
  "Add the text of NODE, an inline element or text node inside a
block, whose parent has the computed STYLE."
  (cond ((plump:text-node-p node)
         (add-text (plump:text node)))
        ((element-p node)
         (let ((own-style (compute-style node style *stylesheets*)))
           (unless (eq (style-value own-style "display") :none)
             (use-text-style (text-style-for own-style))
             (loop for child across (plump:children node)
                   do (add-inline child own-style))
             (use-text-style (text-style-for style)))))))

(defun make-block (style nodes)
  "Make a block with the computed STYLE from NODES, the inline
elements and text nodes that make up its text."
  (let ((content (make-instance 'typeset::text-content))
        (first-style (text-style-for style)))
    (typeset:with-text-content (content)
      (let ((*pending-space* nil))
        (use-text-style first-style)
        (unless (zerop (style-value style "text-indent"))
          (typeset::add-box (make-instance 'typeset::h-spacing
                                           :dx (style-value style "text-indent"))))
        (dolist (node nodes)
          (add-inline node style))
        (typeset:new-line)))
    (make-instance 'block-item :style style :content content
                               :first-text-style first-style)))

(defun inline-content-p (nodes)
  "True if NODES hold any text that isn't just white space."
  (some (lambda (node)
          (if (plump:text-node-p node)
              (find-if-not #'css-whitespace-p (plump:text node))
              (element-p node)))
        nodes))

(defun collect-blocks (node style)
  "Return the list of blocks made from the children of NODE, a block
element with the computed STYLE.  Runs of inline children between block
children become anonymous blocks with NODE's style."
  (let ((blocks '()) (run '()))
    (flet ((end-run ()
             (when (inline-content-p run)
               (push (list (make-block style (reverse run))) blocks))
             (setf run '())))
      (loop for child across (plump:children node)
            do (if (element-p child)
                   (let ((child-style (compute-style child style *stylesheets*)))
                     (cond ((eq (style-value child-style "display") :none))
                           ((block-level-p child-style)
                            (end-run)
                            (push (block-children child child-style) blocks))
                           (t (push child run))))
                   (push child run)))
      (end-run))
    (reduce #'append (nreverse blocks))))

(defun has-block-children-p (node style)
  "True if any child of NODE, an element with STYLE, is a block."
  (loop for child across (plump:children node)
        thereis (and (element-p child)
                     (block-level-p (compute-style child style *stylesheets*)))))

(defun block-children (node style)
  "Return the blocks that NODE, a block element with STYLE, makes: one
block of its own if it holds only inline content, or the blocks of its
children, wrapped in its margins."
  (if (has-block-children-p node style)
      (append (list (list :start style))
              (collect-blocks node style)
              (list (list :end style)))
      (list (make-block style (coerce (plump:children node) 'list)))))

(defun document-blocks (document)
  "Return the blocks of DOCUMENT, a Plump root, in order, with markers
(:START STYLE) and (:END STYLE) around the children of each block
element that holds other blocks."
  (let* ((html (or (find-if (lambda (child) (and (element-p child)
                                                  (string-equal (plump:tag-name child) "html")))
                            (plump:children document))
                   document))
         (style (compute-style html nil *stylesheets*)))
    (block-children html style)))
```

`add-text` collapses every run of white space to a single space, as CSS's `white-space: normal` does, and keeps a space that's pending across the end of an element, so that `One <em>two</em>` doesn't lose the space before `two`.

Last, cut the blocks into lines and the lines into pages.  For each block, `block-line-items` uses cl-typesetting's own `fit-lines`, and puts each line in a `line-item` with its horizontal position and width.  `vertical-list` stacks the lines of every block, with a `space-item` for the margins between blocks, *collapsing* adjoining margins, as CSS does, so that the space between two paragraphs is the larger of their margins, not the sum.  `paginate` fills each page with items until the next one doesn't fit, and drops space at the top of a page, and `write-pages` draws the pages with cl-pdf.  You'll replace almost every part of this file in later stages, so keep it as simple as this for now.

Create `pages.lisp`:

```lisp
;;; Copyright (c) 2026 Your Name.  See license.txt for the details.

;;; Breaking blocks into lines, stacking the lines into pages, and
;;; drawing the pages into a PDF.

(in-package :typeset-css)

(defparameter *page-width* 420 "The width of a page in points: A5.")
(defparameter *page-height* 595 "The height of a page in points: A5.")
(defparameter *page-margins* '(54 54 54 54)
  "The margins of a page in points: top, right, bottom and left.")

;;; The vertical list

(defclass line-item ()
  ((line :initarg :line :reader item-line
         :documentation "The cl-typesetting text line.")
   (x :initarg :x :reader item-x
      :documentation "How far the line starts from the left edge of the text area.")
   (width :initarg :width :reader item-width
          :documentation "The width the line is set to.")
   (text-style :initarg :text-style :reader item-text-style
               :documentation "The text style in effect where the line starts."))
  (:documentation "One line of text in the vertical list."))

(defclass space-item ()
  ((dy :initarg :dy :reader item-dy
       :documentation "The height of the space, in points."))
  (:documentation "Vertical space between blocks, which disappears at the top of a page."))

(defgeneric item-height (item)
  (:documentation "The height that ITEM takes up on a page.")
  (:method ((item line-item)) (typeset::dy (item-line item)))
  (:method ((item space-item)) (item-dy item)))

(defun text-lines (boxes)
  "The text lines among BOXES, which fit-lines returns."
  (remove-if-not (lambda (box) (typep box 'typeset::text-line)) boxes))

(defun first-fit-lines (block width)
  "Break BLOCK's content into lines WIDTH points wide with cl-typesetting's
own first-fit fit-lines, which puts as much as it can on each line."
  (let ((content (block-content block)))
    (text-lines (typeset:with-text-content (content)
                  (typeset::fit-lines content width typeset::+huge-number+ :top)))))

(defun alignment-keyword (style)
  "The cl-typesetting alignment for the computed STYLE's text-align."
  (ecase (style-value style "text-align")
    (:left :left) (:right :right) (:center :center) (:justify :justified)))

(defun last-text-style (boxes start)
  "Return the last text style among BOXES, or START if there's none."
  (let ((found (find-if (lambda (box) (typep box 'typeset::text-style)) boxes :from-end t)))
    (or found start)))

(defun block-line-items (block x width)
  "Return the line items for BLOCK, set WIDTH points wide, starting X
points from the left of the text area."
  (let ((typeset::*default-h-align* (alignment-keyword (block-style block)))
        (text-style (block-first-text-style block)))
    (setf (typeset::h-align text-style) typeset::*default-h-align*)
    (loop for line in (break-lines block width)
          collect (make-instance 'line-item :line line :x x :width width
                                            :text-style text-style)
          do (setf text-style (last-text-style (typeset::boxes line) text-style)))))

(defun break-lines (block width)
  "Break BLOCK into lines WIDTH points wide."
  (first-fit-lines block width))

(defun vertical-list (blocks width)
  "Return the vertical list for BLOCKS, laid out in a text area WIDTH
points wide: line items, with space items for the margins between
blocks.  Adjoining vertical margins collapse into the largest of them."
  (let ((items '()) (margin 0) (left 0) (right 0) (indents '()))
    (flet ((side (style name)
             (+ (style-value style (format nil "margin-~A" name))
                (style-value style (format nil "padding-~A" name))))
           (flush-margin ()
             (when (plusp margin)
               (push (make-instance 'space-item :dy margin) items))
             (setf margin 0)))
      (dolist (block blocks)
        (if (consp block)
            (destructuring-bind (marker style) block
              (ecase marker
                (:start
                 (setf margin (max margin (style-value style "margin-top")))
                 (push (list left right) indents)
                 (incf left (side style "left"))
                 (incf right (side style "right")))
                (:end
                 (destructuring-bind (old-left old-right) (pop indents)
                   (setf left old-left right old-right))
                 (setf margin (max margin (style-value style "margin-bottom"))))))
            (let* ((style (block-style block))
                   (x (+ left (side style "left")))
                   (line-width (- width x right (side style "right"))))
              (setf margin (max margin (style-value style "margin-top")))
              (flush-margin)
              (dolist (item (block-line-items block x line-width))
                (push item items))
              (setf margin (max margin (style-value style "margin-bottom"))))))
      (nreverse items))))

;;; Pages

(defclass page-layout ()
  ((items :initarg :items :initform '() :accessor page-items
          :documentation "The items on the page, in order from the top."))
  (:documentation "One page of the document, before it's drawn."))

(defun text-area-height ()
  "The height of a page's text area."
  (destructuring-bind (top right bottom left) *page-margins*
    (declare (ignore right left))
    (- *page-height* top bottom)))

(defun text-area-width ()
  "The width of a page's text area."
  (destructuring-bind (top right bottom left) *page-margins*
    (declare (ignore top bottom))
    (- *page-width* left right)))

(defun paginate (items)
  "Stack ITEMS onto pages, starting a new page whenever the next line
doesn't fit.  Space at the top of a page is dropped.  Return the pages."
  (let ((pages '()) (page-items '()) (room (text-area-height)))
    (flet ((new-page ()
             (push (make-instance 'page-layout :items (nreverse page-items)) pages)
             (setf page-items '() room (text-area-height))))
      (dolist (item items)
        (cond ((and (typep item 'space-item) (null page-items)))
              ((<= (item-height item) room)
               (push item page-items)
               (decf room (item-height item)))
              ((typep item 'space-item) (new-page))
              (t (new-page)
                 (push item page-items)
                 (decf room (item-height item)))))
      (when page-items (new-page)))
    (nreverse pages)))

(defgeneric draw-item (item x y)
  (:documentation "Draw ITEM with its top left corner at X and Y on the current page.")
  (:method ((item space-item) x y)
    (declare (ignore x y)))
  (:method ((item line-item) x y)
    (let ((line (item-line item)))
      (typeset::stroke (item-text-style item) 0 0)
      (setf (typeset::dx line) (item-width item))
      (typeset::do-layout line)
      (typeset::stroke line (+ x (item-x item)) y))))

(defun draw-page (page)
  "Draw PAGE as a new page of the current PDF document."
  (destructuring-bind (top right bottom left) *page-margins*
    (declare (ignore right bottom))
    (pdf:with-page (:bounds (vector 0 0 *page-width* *page-height*))
      (let ((y (- *page-height* top)))
        (dolist (item (page-items page))
          (draw-item item left y)
          (decf y (item-height item)))))))

(defun write-pages (pages file)
  "Write PAGES to FILE as a PDF."
  (pdf:with-document ()
    (dolist (page pages)
      (draw-page page))
    (pdf:write-document file)))

;;; Typesetting a document

(defun load-stylesheets (css-texts)
  "Return the style sheets for a document: the user agent's, then the
author's CSS-TEXTS, each a string, in order."
  (let ((start 0) (sheets '()))
    (flet ((add (origin text)
             (let ((sheet (parse-stylesheet text :start start)))
               (incf start (length (rules sheet)))
               (push (cons origin sheet) sheets))))
      (add :user-agent *user-agent-css*)
      (dolist (text css-texts)
        (add :author text)))
    (nreverse sheets)))

(defun typeset-html (html css-texts file)
  "Typeset HTML, a string, styled with CSS-TEXTS, a list of strings of
CSS, into FILE as a PDF.  Return the number of pages."
  (let* ((*stylesheets* (load-stylesheets css-texts))
         (document (plump:parse html))
         (blocks (document-blocks document))
         (pages (paginate (vertical-list blocks (text-area-width)))))
    (write-pages pages file)
    (length pages)))

(defun read-file (pathname)
  "Return the contents of the file at PATHNAME as a string of UTF-8 text."
  (uiop:read-file-string pathname :external-format :utf-8))

(defun typeset-html-file (html-file css-files pdf-file)
  "Typeset HTML-FILE, styled with CSS-FILES, into PDF-FILE.  Return the
number of pages."
  (typeset-html (read-file html-file) (mapcar #'read-file css-files) pdf-file))
```

A line's boxes don't carry their own font: cl-typesetting draws a run of characters in whatever text style was last drawn, so `draw-item` draws the style that was in effect where the line starts, and `block-line-items` keeps track of it from one line to the next.  `draw-item` also sets each line's width before calling `do-layout`, which is what spreads the glue in a justified line; a `text-line` works out its natural width when its boxes are set, and justifies to whatever width it has when `do-layout` is called.

Add the tests for this stage.  In `tests/`, create `css.lisp`:

```lisp
;;; Copyright (c) 2026 Your Name.  See license.txt for the details.

(in-package :typeset-tests)

(in-suite typesetting)

(defun token-types (css)
  "The types of the tokens in CSS, without white space."
  (remove :whitespace (mapcar #'typeset-css::token-type (typeset-css:tokenize css))))

(test tokens
  "The tokenizer recognizes each kind of token."
  (is (equal '(:ident :delim :ident :open-curly :ident :colon :dimension
               :delim :ident :close-curly)
             (token-types "p.note { font-size: 1.2em !important }")))
  (is (equal '(:at-keyword :colon :ident :open-curly :ident :colon :percentage :close-curly)
             (token-types "@page :first { margin: 10% }")))
  (is (equal '(:function :ident :close-paren :semicolon)
             (token-types "counter(page);"))))

(test comments-and-line-endings
  "Comments are skipped, and CR LF, CR and LF all read the same."
  (is (equal (token-types (format nil "a {~%  b: c; /* d */~%}"))
             (token-types (format nil "a {~C~C  b: c; /* d */~C~C}"
                                  #\Return #\Newline #\Return #\Newline))))
  (is (equal (token-types (format nil "a {~%  b: c;~%}"))
             (token-types (format nil "a {~C  b: c;~C}" #\Return #\Return)))))

(test declarations
  "Declarations are read with their importance, and malformed ones are skipped."
  (let ((declarations (typeset-css:parse-declarations
                       "font-size: 12pt; color red; margin: 0 !important")))
    (is (equal '("font-size" "margin")
               (mapcar #'typeset-css:declaration-name declarations)))
    (is (equal '(nil t) (mapcar #'typeset-css:declaration-important-p declarations)))))

(test specificity
  "Each selector in a rule gets its own specificity."
  (let ((rules (typeset-css:rules
                (typeset-css:parse-stylesheet "h1, p.note, #title em { margin: 0 }"))))
    (is (equal '("h1" "p.note" "#title em") (mapcar #'typeset-css:rule-selector rules)))
    (is (equal '((0 0 1) (0 1 1) (1 0 1)) (mapcar #'typeset-css:rule-specificity rules)))))

(defun style-of (html css selector)
  "The computed style of the first element matching SELECTOR in HTML,
styled with CSS."
  (let* ((typeset-css::*stylesheets* (typeset-css::load-stylesheets (list css)))
         (document (plump:parse html))
         (path (loop for node = (aref (clss:select selector document) 0)
                       then (plump:parent node)
                     while (typep node 'plump:element)
                     collect node)))
    (let ((style nil))
      (dolist (node (reverse path) style)
        (setf style (typeset-css::compute-style node style typeset-css::*stylesheets*))))))

(test cascade
  "The cascade picks the most specific declaration, then the last, and
important declarations win over the rest."
  (let ((html "<html><body><p class='note' id='x'>Hi</p></body></html>"))
    (is (= 14 (typeset-css:style-value
               (style-of html "p.note { font-size: 14pt } p { font-size: 9pt }" "p")
               "font-size")))
    (is (= 9 (typeset-css:style-value
              (style-of html "p { font-size: 14pt } p { font-size: 9pt }" "p")
              "font-size")))
    (is (= 14 (typeset-css:style-value
               (style-of html "p { font-size: 14pt !important } #x { font-size: 9pt }" "p")
               "font-size")))))

(test inheritance-and-units
  "Inherited properties come from the parent, and em units are relative
to the font size."
  (let ((style (style-of "<html><body><p><em>Hi</em></p></body></html>"
                         "body { font-size: 10pt } p { font-size: 1.5em; margin-left: 2em }"
                         "em")))
    (is (= 15 (typeset-css:style-value style "font-size")))
    (is (eq :italic (typeset-css:style-value style "font-style")))
    (is (= 0 (typeset-css:style-value style "margin-left"))))
  (is (= 30 (typeset-css:style-value
             (style-of "<html><body><p>Hi</p></body></html>"
                       "body { font-size: 10pt } p { font-size: 1.5em; margin-left: 2em }"
                       "p")
             "margin-left"))))

(test blocks
  "Each paragraph becomes a block, and white space collapses."
  (let* ((typeset-css::*stylesheets* (typeset-css::load-stylesheets '()))
         (blocks (remove-if #'consp
                            (typeset-css::document-blocks
                             (plump:parse "<html><body><h1>Title</h1>
                                           <p>One   <em>two</em>
                                           three</p></body></html>")))))
    (is (= 2 (length blocks)))
    (is (equal '("One two three")
               (content-lines (typeset-css::block-content (second blocks)) 1000)))))
```

`comments-and-line-endings` tokenizes the same style sheet with each of the three line endings and checks that the tokens are the same, which is a test that would be easy to forget, and a bug that would only appear on someone else's computer.

##### In the REPL

```lisp
(ql:quickload "cl-typesetting/css")

(tt-css:tokenize "p.note > em { font-size: 1.2em !important }")

(tt-css:rules (tt-css:parse-stylesheet "h1, p.note, #title em { margin: 0 }"))
```

##### What You Should See

```lisp
* (ql:quickload "cl-typesetting/css")
To load "cl-typesetting/css":
  Load 1 ASDF system:
    cl-typesetting/css
; Loading "cl-typesetting/css"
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
[package typeset-css].........
("cl-typesetting/css")

* (tt-css:tokenize "p.note > em { font-size: 1.2em !important }")
(#<IDENT "p"> #<DELIM #\.> #<IDENT "note"> #<WHITESPACE> #<DELIM #\>>
 #<WHITESPACE> #<IDENT "em"> #<WHITESPACE> #<OPEN-CURLY> #<WHITESPACE>
 #<IDENT "font-size"> #<COLON> #<WHITESPACE> #<DIMENSION 1.2 em> #<WHITESPACE>
 #<DELIM #\!> #<IDENT "important"> #<WHITESPACE> #<CLOSE-CURLY>)

* (tt-css:rules (tt-css:parse-stylesheet "h1, p.note, #title em { margin: 0 }"))
(#<TYPESET-CSS:STYLE-RULE "h1" (0 0 1)>
 #<TYPESET-CSS:STYLE-RULE "p.note" (0 1 1)>
 #<TYPESET-CSS:STYLE-RULE "#title em" (1 0 1)>)
```

Each token prints with its type, and its value or unit if it has one, and each selector of a rule becomes a rule of its own, with its specificity: the `#title em` rule has one ID and one type selector, and beats the other two, whatever order they come in.

Now write the report in HTML.  It's an ordinary HTML document, which a browser can show as well, with a `header` for the title page and a `section` for each part of the report; and it uses no styles of its own, so that everything about how it looks comes from its style sheet.

##### In the File

In `~/ledbetter/`, create `report.html`:

```html
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<title>The Ledbetter Effect</title>
<link rel="stylesheet" href="report.css">
</head>
<body>

<header class="title-page">
<h1>The Ledbetter Effect</h1>
<p class="subtitle">A report from the research laboratory of the Citadel</p>
<p class="author">Colonel Lowell Calhoun, Director of Research</p>
<p class="recipient">Prepared for Major Whitey Ardmore</p>
</header>

<section>
<h2>How the Effect Was Found</h2>

<p>The effect that bears Dr. Ledbetter's name was found by accident, in the last week of the laboratory's old programme, when a routine measurement of the magnetic field near the main apparatus gave a reading that no instrument should have given.  The reading was repeated, and then repeated again under conditions that ruled out every fault in the instruments that anyone at the Citadel could suggest.  What remained was an effect, not an error.</p>

<p>This report sets out what the laboratory has learned about the effect since then: how it is produced, how it can be focused and controlled, and what it can and cannot do.  It is written for Major Ardmore, who will have to decide what use to make of it, and so it assumes no knowledge of the laboratory's earlier work.</p>

<p>Dr. Ledbetter's first notes describe the reading as a disturbance of the field, and nothing more.  He was careful not to call it anything else until he could produce it on purpose.  That took eleven days, most of which were spent rebuilding the apparatus to the state it had been in when the reading was first taken, since nobody had written down every change that had been made to it in the week before.  The lesson was not lost on the laboratory: every change to the apparatus has been recorded since, however small it seemed at the time.</p>
</section>

<section>
<h2>What the Effect Is</h2>

<p>At its simplest, the effect is a field that the apparatus produces alongside the ordinary magnetic field, and which acts on matter in a way that the ordinary field does not.  It is not a stronger magnetic field.  It acts on materials that no magnet will move, and it passes through shielding that stops a magnetic field entirely.</p>

<p>The field has two forms, which the laboratory has come to call the attracting and the repelling form, for want of better names.  Which form the apparatus produces depends on the relative phase of its two driving circuits, and can be changed in a fraction of a second.  Between the two forms there is a narrow band of settings at which the field vanishes altogether, and it was by working outward from that band that the laboratory first learned to predict what a given setting would do.</p>

<p>What the field acts on, and how strongly, depends on the material.  Some materials are hardly affected at all.  Others respond strongly at one setting and not at another, so that the apparatus can be tuned to act on one material while leaving its neighbours alone.  The laboratory does not yet understand why, and this report does not pretend to.  It records what has been measured, and leaves the explanation to a time when there are more people to look for it.</p>
</section>

<section>
<h2>Focusing and Control</h2>

<p>An unfocused field is of little use.  It spreads out from the apparatus in every direction, and its strength falls off quickly with distance, so that it acts on everything nearby and on nothing farther away.  The laboratory's first task, once the effect could be produced at will, was to learn to direct it.</p>

<p>The answer came from an old idea: the field can be shaped by the arrangement of the coils that produce it, much as a beam of light can be shaped by a lens.  A pair of coils set at the right angle to each other produces a field that is strong along one line and weak everywhere else.  With a third coil, the line can be moved without moving the apparatus.  The present apparatus can direct the field at a point some distance away, choose the form it takes there, and change either in less time than it takes to describe.</p>

<p>Control has proved harder than focusing.  The field is sensitive to the temperature of the coils, and drifts as they warm, so that a setting that acts on a material at the start of a day's work may not act on it an hour later.  The laboratory now measures the temperature of every coil continuously, and corrects the settings as it changes.  With that correction, a setting can be repeated to within the accuracy of the instruments.</p>
</section>

<section>
<h2>Measurements</h2>

<p>The measurements in this section were all made with the present apparatus, at the laboratory's standard distance, with the coils held at their working temperature.  Each figure is the mean of at least ten runs, and none of the runs differed from the mean by more than the instruments could resolve.</p>

<p>The strength of the field at a given distance depends on the power supplied to the apparatus, and rises with it almost exactly in proportion, up to the limit of the present supply.  Doubling the power doubles the strength of the field at every distance the laboratory has measured.  How far that proportion holds beyond the present supply is not known, and the laboratory has no way of finding out without a larger supply than the Citadel can provide.</p>

<p>The strength of the field falls off with distance more slowly when it is focused than when it is not.  An unfocused field loses half its strength within a few feet of the apparatus; a focused field keeps half its strength over a distance many times as great.  The laboratory has not yet found the limit of focusing, and suspects that it is set by the accuracy with which the coils can be placed, rather than by anything in the effect itself.</p>
</section>

<section>
<h2>What the Effect Cannot Do</h2>

<p>It would be easy, after a report like this one, to expect too much of the effect, and so the laboratory sets down here what it has tried and failed to do.  The effect cannot be produced without the apparatus, and the apparatus cannot be made small: the present one fills a room, and none of the laboratory's attempts to build a smaller one has produced a field strong enough to measure.  The effect needs a steady supply of power, and stops the instant the supply fails.  And it cannot be hidden from instruments of the kind the laboratory itself uses to measure it, although no such instruments are known to exist outside the Citadel.</p>

<p>None of these limits is absolute.  Each of them is a limit of the present apparatus and the present understanding of the effect, and each of them may give way to further work.  But they are the limits within which any use of the effect must be planned today.</p>
</section>

<section>
<h2>Recommendations</h2>

<p>The laboratory recommends that work on the effect continue, and that it be given first call on the Citadel's power supply and on the time of its remaining staff.  It recommends that a second apparatus be built, both to guard against the loss of the first and to allow two lines of work to go forward at once.  And it recommends that knowledge of the effect be kept within the Citadel until Major Ardmore has decided what use is to be made of it.</p>
</section>

</body>
</html>
```

And `report.css`, its style sheet:

```css
/* The Ledbetter Report's style sheet. */

body {
  font-family: serif;
  font-size: 10.5pt;
  line-height: 1.3;
}

h1, h2 {
  font-family: sans-serif;
}

h1 {
  font-size: 20pt;
  text-align: center;
  margin-top: 0;
}

h2 {
  font-size: 13pt;
  margin-top: 1.5em;
  margin-bottom: 0.5em;
}

.title-page p {
  text-align: center;
  margin: 0.3em 0;
}

.subtitle {
  font-style: italic;
}

section p {
  text-align: justify;
  margin: 0;
  text-indent: 1.5em;
}

section h2 + p {
  text-indent: 0;
}
```

And `build.lisp`, which typesets the report:

```lisp
;;; Typeset the Ledbetter Report from its HTML and CSS.

(ql:quickload "cl-typesetting/css")

(defparameter *here*
  (make-pathname :name nil :type nil :defaults (or *load-truename* *default-pathname-defaults*))
  "The folder that holds the report.")

(defun build ()
  "Typeset report.html, styled with report.css, into report.pdf."
  (tt-css:typeset-html-file (merge-pathnames "report.html" *here*)
                            (list (merge-pathnames "report.css" *here*))
                            (merge-pathnames "report.pdf" *here*)))
```

`*here*` is the folder that `build.lisp` was loaded from, so that `build` finds the report's files wherever you put them, even if your REPL is running somewhere else.

##### In the REPL

```lisp
(load "build.lisp")

(build)
```

##### What You Should See

```lisp
* (load "build.lisp")
To load "cl-typesetting/css":
  Load 1 ASDF system:
    cl-typesetting/css
; Loading "cl-typesetting/css"

T

* (build)
4
```

##### On the Command Line

```
$ pdftotext -layout report.pdf - | head -12
```

##### What You Should See

```
$ pdftotext -layout report.pdf - | head -12
              The Ledbetter Effect
           A report from the research laboratory of the Citadel
              Colonel Lowell Calhoun, Director of Research
                   Prepared for Major Whitey Ardmore


How the Effect Was Found
The effect that bears Dr. Ledbetter's name was found by accident, in the
last week of the laboratory's old programme, when a routine measurement
of the magnetic field near the main apparatus gave a reading that no
instrument should have given. The reading was repeated, and then
repeated again under conditions that ruled out every fault in the
```

`build` returns the number of pages, and the report's title page and first section came out as its HTML and CSS describe them: the title centred, the headings in Helvetica, and the paragraphs justified, with every paragraph after the first one in a section indented.  But the lines are still broken by `fit-lines`, and they're as uneven as they were in Stage 1.

##### In the REPL

```lisp
(asdf:test-system "cl-typesetting")
```

##### What You Should See

```lisp
* (asdf:test-system "cl-typesetting")

Running test suite TYPESETTING
 Running test NO-TEXT-IS-LOST .
 Running test FIRST-FIT-BREAKS .
 Running test TOKENS ...
 Running test COMMENTS-AND-LINE-ENDINGS ..
 Running test DECLARATIONS ..
 Running test SPECIFICITY ..
 Running test CASCADE ...
 Running test INHERITANCE-AND-UNITS ....
 Running test BLOCKS ..
 Did 20 checks.
    Pass: 20 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

#### Stage 3: Knuth-Plass Line Breaking

Open `layout.lisp` in your fork, and find `fit-lines`.  Above it is a comment that says it would need a complete rewrite, and it's right.  `fit-lines` puts as much as it can on each line, then moves on to the next, and never looks back; this is called *first fit*.  It's simple and fast, but it makes loose lines, because a line that it fills as tightly as it can often leaves the next one with too little to fill it.

In 1981, Donald Knuth and Michael Plass published "Breaking Paragraphs into Lines", the algorithm that TeX uses, which chooses the breaks for a whole paragraph at once.  It measures how bad each possible line would be, and finds the set of breaks whose lines are, in total, the least bad.  Their paper is long, but its ideas are few, and you need only these:

* A paragraph is a list of *boxes*, which have a fixed width, *glue*, which has a natural width but can stretch or shrink, and *penalties*, which mark places where a line may break, and what it costs to break there.  cl-typesetting already has boxes and glue; a `hyphen-box`, which it puts at every place where a word may be hyphenated, serves as a penalty.
* A line can break at glue, if the item before the glue is a box, at a penalty, and at the end of the paragraph, where it must.
* The *adjustment ratio* of a line says how far its glue has to stretch or shrink to fill the line, as a fraction of how far it can: 0 when the line is exactly the right width, 1 when its glue stretches as far as it's allowed to, and -1 when it shrinks as far as it's allowed to.  A line that would have to shrink further than -1 can't be set at all.
* The *badness* of a line is 100 times the cube of its adjustment ratio, so a line that stretches by half of what it can has a badness of about 13, and one that stretches by all it can has a badness of 100.  Badness above 10,000 is treated as 10,000.
* The *demerits* of a line are the square of its badness plus a small *line penalty*, plus the square of the penalty it breaks at, so that a hyphen costs something; and extra demerits for a line whose spacing is very different from the line before it, such as a very loose line after a tight one, since the difference shows.  The algorithm finds the breaks whose lines have the smallest total demerits.
* The *tolerance* is the worst badness that a line may have.  Breaks with a line that's worse are never considered, which keeps the search small; if no set of breaks keeps every line within the tolerance, the algorithm tries again with a larger one.

Work through the arithmetic for the sentence in `tests/lines.lisp`, in 11-point Times, on lines 200 points wide, as `optimal-calhoun-lines` will set it.  A space in 11-point Times is 2.75 points wide, and in this Project it may stretch by half its width, as TeX's spaces do, and shrink by a third.  The first line can end in three places.  Ending it after "found", with four spaces, gives a line 176.13 points wide at its natural width, which has to stretch by 23.87 points, while its four spaces can stretch by only 5.50 together: an adjustment ratio of 4.34, and a badness of 100 × 4.34³, or 8,173.  Ending it after "that", with five spaces, gives a line 195.38 points wide, with a ratio of 0.67 and a badness of 30.  Ending it after "the" makes a line 211.57 points wide, which its spaces can't shrink enough to fit.

First fit chooses "that", which is the best first line, but leaves "the Ledbetter Effect could be focused," for the second, which is only 167.73 points wide, with a ratio of 4.69: so loose that its badness is the maximum of 10,000, and its demerits, (10 + 10,000)², are about 100 million.  Knuth and Plass's algorithm sees that ending the first line after "found" instead, with demerits of (10 + 8,173)², about 67 million, lets the second line start with "that", making it 186.98 points wide, with a badness of only 393.  Over the whole sentence, first fit's breaks cost about 100.23 million demerits, and Knuth and Plass's about 67.15 million.  On lines this narrow, no set of breaks keeps every line within a tolerance of 200, so it's the second try, with a larger tolerance, that finds them; the wider the lines, the less often that happens, since each line has more spaces to share the stretch.

Finding the best set of breaks looks expensive, since a paragraph of a hundred words has more ways to break than you could ever try.  But the best way to break a paragraph up to some breakpoint doesn't depend on what comes after it, so you can keep, for each breakpoint, only the best way to reach it, and build the best way to reach the next breakpoints from those.  That's *dynamic programming*, and it's memoization turned inside out, as in Exercises 2.4.20 and 2.13.5: instead of remembering the answer to each subproblem when you first need it, you work out every subproblem's answer in order, before anything needs it.  Knuth and Plass add one more idea, the *active list*: a breakpoint stays on it only as long as a line from it could still reach the next breakpoint without shrinking too much, so each breakpoint is compared with a handful of earlier ones, not all of them.

##### In the File

In your fork, create `knuth-plass.lisp`:

```lisp
;;; Copyright (c) 2026 Your Name.  See license.txt for the details.

;;; Optimal line breaking, after Donald E. Knuth and Michael F. Plass,
;;; "Breaking Paragraphs into Lines", Software: Practice and Experience
;;; 11 (1981), 1119-1184.  Instead of putting as much as it can on each
;;; line, as fit-lines does, the algorithm chooses the breaks for the
;;; whole paragraph at once, so that the sum of the lines' demerits is
;;; as small as it can be.

(in-package #:typeset)

(defconstant +infinite-badness+ 10000
  "The badness of a line that can't be stretched or shrunk enough.")

(defparameter *tolerance* 200
  "The largest badness a line may have, if the paragraph can be broken
without any worse.")

(defparameter *emergency-tolerance* +infinite-badness+
  "The largest badness allowed on a second try, when no set of breaks
keeps every line within *TOLERANCE*.  By default it allows any line that
isn't too long, so that the second try fails only if a word is wider
than the line.")

(defparameter *line-penalty* 10
  "Demerits added to every line, so that fewer lines are preferred.")

(defparameter *hyphen-penalty* 50
  "The penalty for breaking a line at a hyphenation point.")

(defparameter *explicit-hyphen-penalty* 50
  "The penalty for breaking a line after a hyphen in the text.")

(defparameter *adjacent-demerits* 10000
  "Demerits for two adjacent lines whose spacing differs by more than
one fitness class, such as a tight line after a loose one.")

(defparameter *space-stretch-ratio* 1/2
  "How much a space may stretch, for the purpose of choosing breaks, as
a fraction of its width.")

(defparameter *space-shrink-ratio* 1/3
  "How much a space may shrink, for the purpose of choosing breaks, as
a fraction of its width.")

;;; Classifying the boxes

(defun inter-char-glue-p (box)
  "True if BOX is the zero-width glue that cl-typesetting puts between
characters, which this algorithm leaves out."
  (and (typep box 'hglue) (not (typep box 'white-char-box)) (zerop (dx box))))

(defun explicit-hyphen-p (box)
  "True if BOX is a hyphen typed in the text, after which a line may break."
  (and (char-box-p box) (char= (boxed-char box) #\-)))

(defun discardable-p (item)
  "True if ITEM disappears at the start of a line: spaces and unused
hyphenation points."
  (or (typep item 'white-char-box) (typep item 'hyphen-box)))

(defun item-width (item)
  "The natural width of ITEM, or 0 for anything that isn't a box."
  (if (typep item 'box) (dx item) 0))

(defun item-stretch (item)
  "How far ITEM may stretch when choosing breaks."
  (if (typep item 'white-char-box) (* (dx item) *space-stretch-ratio*) 0))

(defun item-shrink (item)
  "How far ITEM may shrink when choosing breaks."
  (if (typep item 'white-char-box) (* (dx item) *space-shrink-ratio*) 0))

(defun hyphen-width (item)
  "The width of the hyphen that a break at ITEM, a hyphenation point, adds."
  (dx (char-box item)))

(defstruct (breakpoint (:constructor make-breakpoint (index end extra penalty kind)))
  "A place where a line may end.  The line holds the items before END,
plus EXTRA width for a hyphen.  KIND is :GLUE, :HYPHEN or :FORCED."
  index end extra penalty kind)

(defun breakpoints (items)
  "Return the legal breakpoints in ITEMS, a vector, in order."
  (loop for i from 0 below (length items)
        for item = (aref items i)
        for previous = (when (plusp i) (aref items (1- i)))
        when (eq item :eol)
          collect (make-breakpoint i i 0 most-negative-fixnum :forced)
        else when (and (typep item 'white-char-box) previous
                       (not (discardable-p previous)))
          collect (make-breakpoint i i 0 0 :glue)
        else when (typep item 'hyphen-box)
          collect (make-breakpoint i i (hyphen-width item) *hyphen-penalty* :hyphen)
        else when (and (explicit-hyphen-p item) (< (1+ i) (length items)))
          collect (make-breakpoint i (1+ i) 0 *explicit-hyphen-penalty* :hyphen)))

(defun prefix-sums (items key)
  "Return a vector whose Ith element is the sum of KEY over the first I ITEMS."
  (let ((sums (make-array (1+ (length items)) :initial-element 0)))
    (loop for i from 0 below (length items)
          do (setf (aref sums (1+ i)) (+ (aref sums i) (funcall key (aref items i)))))
    sums))

(defun line-start (items index)
  "The index where a line starts after a break at INDEX: past the
spaces and hyphenation points that a break throws away."
  (loop for i from (1+ index) below (length items)
        while (discardable-p (aref items i))
        finally (return i)))

;;; Badness and demerits

(defun adjustment-ratio (natural stretch shrink width)
  "How far a line of NATURAL width, which can STRETCH and SHRINK, has to
be stretched (positive) or shrunk (negative) to be WIDTH wide, as a
fraction of what it can do."
  (cond ((< natural width)
         (if (plusp stretch) (/ (- width natural) stretch) most-positive-fixnum))
        ((> natural width)
         (if (plusp shrink) (/ (- width natural) shrink) most-negative-fixnum))
        (t 0)))

(defun badness (ratio)
  "The badness of a line set with adjustment RATIO: 100 times the cube
of the ratio, up to +INFINITE-BADNESS+."
  (if (> (abs ratio) 10)
      +infinite-badness+
      (min +infinite-badness+ (round (* 100 (expt (abs ratio) 3))))))

(defun fitness-class (ratio)
  "Which of four classes a line's spacing falls in: 0 tight, 1 decent,
2 loose, 3 very loose."
  (cond ((< ratio -1/2) 0)
        ((<= ratio 1/2) 1)
        ((<= ratio 1) 2)
        (t 3)))

(defun demerits (badness breakpoint)
  "The demerits of a line with BADNESS that ends at BREAKPOINT."
  (let ((base (expt (+ *line-penalty* badness) 2))
        (penalty (breakpoint-penalty breakpoint)))
    (cond ((eq (breakpoint-kind breakpoint) :forced) base)
          ((>= penalty 0) (+ base (expt penalty 2)))
          (t (- base (expt penalty 2))))))

;;; The algorithm

(defstruct (active-node (:constructor make-active-node (index start line fitness demerits previous breakpoint)))
  "A feasible break: the INDEX of its item, the START of the line after
it, the LINE number it ends, its FITNESS class, the total DEMERITS of
the best way to reach it, the PREVIOUS node on that way, and its BREAKPOINT."
  index start line fitness demerits previous breakpoint)

(defun choose-breaks (items width tolerance)
  "Return the breakpoints for the best way to break ITEMS into lines
WIDTH points wide, each with badness no worse than TOLERANCE, or NIL
if there's no such way."
  (let* ((widths (prefix-sums items #'item-width))
         (stretches (prefix-sums items #'item-stretch))
         (shrinks (prefix-sums items #'item-shrink))
         (active (list (make-active-node -1 (line-start items -1) 0 1 0 nil nil))))
    (dolist (breakpoint (breakpoints items))
      (let ((end (breakpoint-end breakpoint))
            (forced (eq (breakpoint-kind breakpoint) :forced))
            (candidates '()))
        (dolist (node active)
          (let* ((start (active-node-start node))
                 (natural (+ (- (aref widths end) (aref widths start))
                             (breakpoint-extra breakpoint)))
                 (stretch (if forced
                              most-positive-fixnum
                              (- (aref stretches end) (aref stretches start))))
                 (shrink (- (aref shrinks end) (aref shrinks start)))
                 (ratio (adjustment-ratio natural stretch shrink width)))
            (when (or (< ratio -1) forced)
              (setf active (remove node active)))
            (when (and (>= ratio -1) (<= (badness ratio) tolerance))
              (let* ((fitness (fitness-class ratio))
                     (demerits (+ (active-node-demerits node)
                                  (demerits (badness ratio) breakpoint)
                                  (if (> (abs (- fitness (active-node-fitness node))) 1)
                                      *adjacent-demerits*
                                      0))))
                (push (make-active-node (breakpoint-index breakpoint)
                                        (line-start items (breakpoint-index breakpoint))
                                        (1+ (active-node-line node))
                                        fitness demerits node breakpoint)
                      candidates)))))
        (loop for fitness from 0 to 3
              for best = (let ((same (remove fitness candidates
                                             :key #'active-node-fitness :test #'/=)))
                           (when same
                             (reduce (lambda (a b)
                                       (if (<= (active-node-demerits a) (active-node-demerits b)) a b))
                                     same)))
              when best
                do (push best active))
        (when (and forced (null active))
          (return-from choose-breaks nil))))
    (let ((best (when active
                  (reduce (lambda (a b)
                            (if (<= (active-node-demerits a) (active-node-demerits b)) a b))
                          active))))
      (loop for node = best then (active-node-previous node)
            while (and node (active-node-breakpoint node))
            collect (active-node-breakpoint node) into breaks
            finally (return (nreverse breaks))))))

;;; Making the lines

(defun line-boxes (items start breakpoint)
  "The boxes of the line from START to BREAKPOINT, with the hyphen of a
hyphenated break, and without the spaces at either end or the glue
between characters."
  (let ((boxes (loop for i from start below (breakpoint-end breakpoint)
                     for item = (aref items i)
                     unless (or (inter-char-glue-p item) (typep item 'hyphen-box)
                                (keywordp item))
                       collect item)))
    (when (and (eq (breakpoint-kind breakpoint) :hyphen)
               (typep (aref items (breakpoint-index breakpoint)) 'hyphen-box))
      (setf boxes (append boxes (list (char-box (aref items (breakpoint-index breakpoint)))))))
    (boxes-right-trim (boxes-left-trim boxes))))

(defun make-line (boxes width h-align last-line-p)
  "Make a text line WIDTH points wide from BOXES, with glue to align it
as H-ALIGN says."
  (let ((boxes (case h-align
                 (:left (append boxes (list (make-hfill-glue))))
                 (:right (cons (make-hfill-glue) boxes))
                 (:center (append (list (make-hfill-glue)) boxes (list (make-hfill-glue))))
                 (t (if last-line-p (append boxes (list (make-hfill-glue))) boxes))))
        (line (make-instance 'text-line :dx width :adjustable-p t)))
    (setf (boxes line) boxes)
    line))

(defun optimal-lines (boxes width &key (h-align :justified) (tolerance *tolerance*))
  "Break BOXES, the boxes of a paragraph, into text lines WIDTH points
wide, choosing the breaks with the Knuth-Plass algorithm.  Return NIL
if no set of breaks keeps every line within TOLERANCE, or within
*EMERGENCY-TOLERANCE* on a second try."
  (let* ((items (coerce (remove :start boxes) 'vector))
         (breaks (or (choose-breaks items width tolerance)
                     (choose-breaks items width *emergency-tolerance*))))
    (when breaks
      (loop for breakpoint in breaks
            for start = (line-start items -1) then (line-start items (breakpoint-index previous))
            for previous = breakpoint
            collect (make-line (line-boxes items start breakpoint) width h-align
                               (eq (breakpoint-kind breakpoint) :forced))))))
```

`choose-breaks` keeps three *prefix sums*, of the widths, stretches and shrinks of the items, so that it can find the width of any line, from one item to another, with one subtraction instead of a loop.  For each breakpoint, it measures a line to it from each active node, drops the nodes that are now too far back to reach it, and keeps the best new node in each of four *fitness classes*, tight, decent, loose and very loose, so that the extra demerits for a change of spacing between lines can be worked out later.  At the end, it follows the `previous` links back from the best node to the start of the paragraph.

`optimal-lines` doesn't replace `fit-lines`: it's a new function, exported from `typeset`, so that the library can still set a paragraph the old way.  The stretch and shrink it uses to choose breaks are its own, a half and a third of each space, since cl-typesetting's own glue is set up for first fit, and stretches as far as it must; once the breaks are chosen, `make-line` makes each line, and cl-typesetting's own justification spreads it to its width, as before.

In `cl-typesetting.asd`, add `knuth-plass` to the components of `cl-typesetting`, after `layout`, on which it depends:

```lisp
		 (:file "knuth-plass" :depends-on ("layout"))
```

In `defpackage.lisp`, export it, by adding `#:optimal-lines` beside `#:cannot-fit` at the start of the `:export` list.

Now choose between the two in CSS.  CSS Text Level 4 gives you the property you need: `text-wrap-style`, whose value `pretty` asks the browser to break lines for the best layout, even if that's slower, which is exactly the difference between Knuth and Plass's algorithm and first fit.  In `css/cascade.lisp`, add it at the end:

```lisp
(add-property "text-wrap-style" "auto" t
  (lambda (value style parent)
    (declare (ignore style parent))
    (keyword-value value '(:auto :balance :stable :pretty))))
```

In `css/pages.lisp`, replace `break-lines`:

```lisp
(defun break-lines (block width)
  "Break BLOCK into lines WIDTH points wide: with the Knuth-Plass
algorithm if its text-wrap-style is pretty, and with cl-typesetting's
first-fit algorithm otherwise, or if Knuth-Plass finds no way to break
it within its tolerance."
  (or (when (eq (style-value (block-style block) "text-wrap-style") :pretty)
        (typeset:optimal-lines (typeset::boxes (block-content block)) width
                               :h-align (alignment-keyword (block-style block))))
      (first-fit-lines block width)))
```

Every paragraph whose `text-wrap-style` is `pretty` is now set with Knuth and Plass's algorithm, unless it can't be, and every other one is set as it was.

Last, add the tests.  At the end of `tests/lines.lisp`, add:

```lisp
(defun optimal-calhoun-lines (width)
  "The lines that *CALHOUN* breaks into with the Knuth-Plass algorithm."
  (let ((content (typeset:compile-text (:font "Times-Roman" :font-size 11)
                   (typeset:paragraph (:h-align :justified)
                     (typeset:put-string *calhoun*)))))
    (remove ""
            (mapcar #'line-string
                    (typeset:optimal-lines (typeset::boxes content) width))
            :test #'string=)))

(test optimal-keeps-text
  "Knuth-Plass breaks keep every word, too."
  (is (string= *calhoun* (rejoin-lines (optimal-calhoun-lines 200)))))

(defun line-slack (line width)
  "How much narrower than WIDTH LINE's boxes are at their natural widths."
  (- width (typeset::compute-boxes-natural-size (typeset::boxes line) #'typeset::dx)))

(defun worst-slack (lines width)
  "The largest slack among LINES, leaving out the last, which may be short."
  (reduce #'max (mapcar (lambda (line) (line-slack line width)) (butlast lines))))

(test optimal-is-more-even
  "Knuth-Plass leaves no line of the paragraph as loose as the loosest
line that first fit makes."
  (let* ((content (typeset:compile-text (:font "Times-Roman" :font-size 11)
                    (typeset:paragraph (:h-align :justified)
                      (typeset:put-string *calhoun*))))
         (boxes (typeset::boxes content))
         (first-fit (remove-if-not (lambda (box) (typep box 'typeset::text-line))
                                   (typeset:with-text-content (content)
                                     (typeset::fit-lines content 200 100000 :top))))
         (optimal (typeset:optimal-lines boxes 200)))
    (setf first-fit (remove "" first-fit :key #'line-string :test #'string=)
          optimal (remove "" optimal :key #'line-string :test #'string=))
    (is (< (worst-slack optimal 200) (worst-slack first-fit 200)))))
```

`optimal-is-more-even` checks what the algorithm is for: that the loosest line it makes, leaving out the last line of the paragraph, which is allowed to be short, is less loose than the loosest line first fit makes.

##### In the REPL

```lisp
(ql:quickload "cl-typesetting/tests")

(typeset-tests::calhoun-lines 200)

(typeset-tests::optimal-calhoun-lines 200)
```

##### What You Should See

```lisp
* (ql:quickload "cl-typesetting/tests")
To load "cl-typesetting/tests":
  Load 1 ASDF system:
    cl-typesetting/tests
; Loading "cl-typesetting/tests"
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
[package net.didierverna.asdf-flv]................
[package trivial-backtrace].......................
[package it.bese.fiveam]..........................
[package typeset-tests].
("cl-typesetting/tests")

* (typeset-tests::calhoun-lines 200)
("Colonel Calhoun's laboratory had found that"
 "the Ledbetter Effect could be focused,"
 "controlled and repeated, which nobody out-" "side the Citadel would believe.")

* (typeset-tests::optimal-calhoun-lines 200)
("Colonel Calhoun's laboratory had found"
 "that the Ledbetter Effect could be focused,"
 "controlled and repeated, which nobody out-" "side the Citadel would believe.")
```

The two differ only in their first two lines, and exactly as you worked out by hand: Knuth and Plass's algorithm moved "that" down to the second line, which first fit had left loose.

Now ask for it in the report.

##### In the File

In `report.css`, add `text-wrap-style: pretty` to the `body` rule, so that every paragraph inherits it:

```css
body {
  font-family: serif;
  font-size: 10.5pt;
  line-height: 1.3;
  text-wrap-style: pretty;
}
```

##### In the REPL

```lisp
(load "build.lisp")

(build)
```

##### What You Should See

```lisp
* (load "build.lisp")
To load "cl-typesetting/css":
  Load 1 ASDF system:
    cl-typesetting/css
; Loading "cl-typesetting/css"

T

* (build)
4
```

##### On the Command Line

```
$ pdftotext -layout report.pdf - | sed -n '5,12p'
```

##### What You Should See

```
$ pdftotext -layout report.pdf - | sed -n '5,12p'


How the Effect Was Found
The effect that bears Dr. Ledbetter's name was found by accident, in the last
week of the laboratory's old programme, when a routine measurement of
the magnetic field near the main apparatus gave a reading that no instrument
should have given. The reading was repeated, and then repeated again under
conditions that ruled out every fault in the instruments that anyone at the
```

Compare these lines with Stage 2's.  Every line of the first paragraph breaks in a different place, starting with the first, which now ends with "last", a word that first fit left for the second line, and the lines after it are better for it.  Open the PDF, and you'll see that its lines are much more even than before.  There's a limit to what any algorithm can do with a line this narrow, though, which is where hyphenation comes in.

##### In the REPL

```lisp
(asdf:test-system "cl-typesetting")
```

##### What You Should See

```lisp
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
 Did 22 checks.
    Pass: 22 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

#### Stage 4: Hyphenation, Revisited

Knuth and Plass's algorithm can only choose among the breaks it's offered, and on a narrow page, spaces alone don't offer enough.  Hyphenation offers more, one in the middle of almost every long word, but only if the typesetter knows where a word may be broken, which, in English, depends on how it's pronounced and where it came from, not on its spelling alone.

TeX's answer, which cl-typesetting already has, came from Frank Liang, Knuth's student, in his 1983 thesis, "Word Hy-phen-a-tion by Com-put-er".  Instead of a dictionary, which would never be complete, Liang generated *patterns* from one: short strings of letters with digits between them, such as `1tio` or `o2n`, each of which matches part of a word.  To hyphenate a word, you find every pattern that matches anywhere in it, and at each place between two letters, take the largest digit that any pattern puts there.  An odd number means a hyphen may go there, and an even number means it mustn't, so a later, more specific pattern with a larger even number can forbid a hyphen that an earlier one allowed.  Liang's patterns for American English, a few thousand of them, find about 89 per cent of the hyphens in the dictionary they came from, while almost never putting one where the dictionary doesn't.

cl-typesetting's patterns were ported from TeX by Fabrice Popineau, in `hyphenation-fp.lisp`, and the pattern files themselves are in the `hyphen-patterns` folder: British and American English, French, and two sets for German.  There's a file of Spanish patterns there too, `sphyph.txt`, which the library never mentions, so Spanish can't be hyphenated yet.  `put-string` already puts a `hyphen-box` at every point that the patterns find, as you saw in Stage 1, and Knuth and Plass's algorithm already treats them as breakpoints, with a penalty, so the work of this stage is in controlling them.

CSS Text Level 4 does that with three properties.  `hyphens` is `manual` by default, which means a word is broken only where its text has a *soft hyphen*, the invisible character U+00AD, which an author puts where a break is allowed; `auto` lets the typesetter use its patterns too; and `none` doesn't hyphenate at all.  `hyphenate-limit-chars` sets the length of the shortest word that may be hyphenated, and the fewest letters allowed before and after a hyphen.  And `hyphenate-limit-lines` sets the most hyphenated lines in a row, which cl-typesetting's `to-do.txt` lists among the things it still needs, under "multi-lines hyphenation"; TeX discourages them with extra demerits, and lets you forbid them by limiting how many there may be.  Which patterns to use comes from HTML's `lang` attribute, which the typesetter reads from each element, or from its nearest ancestor that has one.

##### In the File

In `hyphenation.lisp`, which keeps Marc Battyani's notice at its top, add these after `*default-hyphen-language*`, under a comment that marks them as your own:

```lisp
;;; Added for CSS's hyphens property.  Copyright (c) 2026 Your Name.

(defparameter *hyphenation* :auto
  "How put-string hyphenates: :AUTO at the points the patterns find and
at soft hyphens, :MANUAL only at soft hyphens, and :NONE not at all.")

(defparameter *minimum-word-length* 5
  "The shortest word that may be hyphenated.")

(defvar *hyphenation-exceptions* (make-hash-table :test 'equal)
  "Words that the patterns hyphenate wrongly, by (LANGUAGE . WORD), each
with the list of its hyphenation points.")

(defun add-hyphenation-exception (hyphenated-word &optional (language *default-hyphen-language*))
  "Hyphenate a word as HYPHENATED-WORD shows, such as \"Led-bet-ter\",
instead of as the patterns for LANGUAGE would."
  (let ((points '()) (count 0))
    (loop for char across hyphenated-word
          do (if (char= char #\-)
                 (push count points)
                 (incf count)))
    (setf (gethash (cons language (string-downcase (remove #\- hyphenated-word)))
                   *hyphenation-exceptions*)
          (nreverse points))))

(defun word-hyphen-points (word language)
  "The hyphenation points of WORD in LANGUAGE: its exception if it has
one, or the points that the patterns find."
  (multiple-value-bind (points found)
      (gethash (cons language (string-downcase word)) *hyphenation-exceptions*)
    (if found
        points
        (cl-tt-hyph::hyphen-find-hyphen-points (cl-tt-hyph:language-hyphenation language)
                                               (string-downcase word)))))
```

Replace `hyphenate-string`:

```lisp
(defun hyphenate-string (string &optional (language *default-hyphen-language*))
  "Return the hyphenation points of STRING, as indices, following
*HYPHENATION*: at soft hyphens unless it's :NONE, and also wherever the
patterns or exceptions for LANGUAGE allow if it's :AUTO."
  (let ((soft (unless (eq *hyphenation* :none)
                (loop for char across string
                      for i from 0
                      when (char= char (code-char #xAD))
                        collect i)))
        (automatic
          (when (eq *hyphenation* :auto)
            (unless (cl-tt-hyph:language-loaded-p language)
              (cl-tt-hyph:load-language language))
            (loop for prev-word-end = 0 then word-end
                  for word-start = (position-if #'alpha-char-p string :start prev-word-end)
                  for word-end = (when word-start
                                   (or (position-if-not #'alpha-char-p string :start word-start)
                                       (length string)))
                  while word-start
                  when (>= (- word-end word-start)
                           (max *minimum-word-length*
                                (+ cl-tt-hyph::*left-hyphen-minimum*
                                   cl-tt-hyph::*right-hyphen-minimum*)))
                    nconc (mapcar (lambda (n) (+ word-start n))
                                  (word-hyphen-points (subseq string word-start word-end)
                                                      language))))))
    (sort (remove-duplicates (append soft automatic)) #'<)))
```

And at the end of the file, define Spanish, from the pattern file that's already there:

```lisp
(cl-tt-hyph:define-language :spanish "sphyph")
```

`hyphenate-string` now follows `*hyphenation*`, which CSS's `hyphens` will set, and looks for each word in a table of *exceptions* before it uses the patterns.  Every typesetter needs exceptions, for the words its patterns get wrong, which are most often names: TeX has its `\hyphenation` command for them, and `add-hyphenation-exception` takes a word written the same way, with hyphens wherever it may be broken.  The old version had a bug, too: when a string ended with a letter, `word-end` was `nil`, and the loop stopped before it hyphenated the last word.  The new one treats the end of the string as the end of a word.

In `typo.lisp`, a soft hyphen in the text has to mark a hyphenation point without being drawn.  In `put-string`, add a clause at the start of the `cond` that turns each character into a box:

```lisp
	     ((char= char (code-char #xAD)) nil) ; a soft hyphen is only a hyphenation point
```

In `defpackage.lisp`, export `#:add-hyphenation-exception`, after `#:optimal-lines`.

Now limit hyphens in a row.  In `knuth-plass.lisp`, add two parameters after `*adjacent-demerits*`:

```lisp
(defparameter *double-hyphen-demerits* 10000
  "Demerits for two hyphenated lines in a row.")

(defparameter *hyphenate-limit-lines* nil
  "The most hyphenated lines there may be in a row, or NIL for no limit.")
```

Each active node has to know how many hyphenated lines in a row lead up to it, so replace `active-node` and `choose-breaks`:

```lisp
(defstruct (active-node (:constructor make-active-node (index start line fitness hyphens demerits previous breakpoint)))
  "A feasible break: the INDEX of its item, the START of the line after
it, the LINE number it ends, its FITNESS class, the number of HYPHENS
ending lines in a row up to it, the total DEMERITS of the best way to
reach it, the PREVIOUS node on that way, and its BREAKPOINT."
  index start line fitness hyphens demerits previous breakpoint)

(defun choose-breaks (items width tolerance)
  "Return the breakpoints for the best way to break ITEMS into lines
WIDTH points wide, each with badness no worse than TOLERANCE, or NIL
if there's no such way."
  (let* ((widths (prefix-sums items #'item-width))
         (stretches (prefix-sums items #'item-stretch))
         (shrinks (prefix-sums items #'item-shrink))
         (active (list (make-active-node -1 (line-start items -1) 0 1 0 0 nil nil))))
    (dolist (breakpoint (breakpoints items))
      (let ((end (breakpoint-end breakpoint))
            (forced (eq (breakpoint-kind breakpoint) :forced))
            (candidates '()))
        (dolist (node active)
          (let* ((start (active-node-start node))
                 (natural (+ (- (aref widths end) (aref widths start))
                             (breakpoint-extra breakpoint)))
                 (stretch (if forced
                              most-positive-fixnum
                              (- (aref stretches end) (aref stretches start))))
                 (shrink (- (aref shrinks end) (aref shrinks start)))
                 (ratio (adjustment-ratio natural stretch shrink width)))
            (when (or (< ratio -1) forced)
              (setf active (remove node active)))
            (let* ((hyphenated (eq (breakpoint-kind breakpoint) :hyphen))
                   (hyphens (if hyphenated (1+ (active-node-hyphens node)) 0)))
              (when (and (>= ratio -1) (<= (badness ratio) tolerance)
                         (or (null *hyphenate-limit-lines*) (<= hyphens *hyphenate-limit-lines*)))
                (let* ((fitness (fitness-class ratio))
                       (demerits (+ (active-node-demerits node)
                                    (demerits (badness ratio) breakpoint)
                                    (if (> (abs (- fitness (active-node-fitness node))) 1)
                                        *adjacent-demerits*
                                        0)
                                    (if (and hyphenated (plusp (active-node-hyphens node)))
                                        *double-hyphen-demerits*
                                        0))))
                  (push (make-active-node (breakpoint-index breakpoint)
                                          (line-start items (breakpoint-index breakpoint))
                                          (1+ (active-node-line node))
                                          fitness hyphens demerits node breakpoint)
                        candidates))))))
        ;; Keep the best candidate of each fitness class, and of each
        ;; separately for lines that end hyphenated and lines that don't.
        (loop for fitness from 0 to 3
              do (dolist (hyphenated '(nil t))
                   (let ((same (remove-if-not
                                (lambda (node)
                                  (and (= (active-node-fitness node) fitness)
                                       (eq hyphenated (plusp (active-node-hyphens node)))))
                                candidates)))
                     (when same
                       (push (reduce (lambda (a b)
                                       (if (<= (active-node-demerits a) (active-node-demerits b)) a b))
                                     same)
                             active)))))
        (when (and forced (null active))
          (return-from choose-breaks nil))))
    (let ((best (when active
                  (reduce (lambda (a b)
                            (if (<= (active-node-demerits a) (active-node-demerits b)) a b))
                          active))))
      (loop for node = best then (active-node-previous node)
            while (and node (active-node-breakpoint node))
            collect (active-node-breakpoint node) into breaks
            finally (return (nreverse breaks))))))
```

A candidate that would make more hyphenated lines in a row than `*hyphenate-limit-lines*` allows is never made at all, and a hyphenated line after another costs `*double-hyphen-demerits*` more, as TeX's `\doublehyphendemerits` does.  There's one more change, which is easy to miss.  Before, `choose-breaks` kept the best candidate in each fitness class; now, the best one that ends with a hyphen and the best one that doesn't are different candidates, since a hyphenated one that looks better now may be forbidden later, when the limit is reached.  Keep only the better of the two, and the algorithm can lose the only way through.

In the CSS module, each element's computed style needs to know its language.  In `css/cascade.lisp`, replace `computed-style`, which gets a `language` slot, and `compute-style`, which fills it in:

```lisp
(defclass computed-style ()
  ((values :initform (make-hash-table :test 'equal) :reader style-values
           :documentation "The computed value of each property, by name.")
   (node :initarg :node :initform nil :reader style-node
         :documentation "The element this is the style of.")
   (language :initarg :language :initform "en" :reader style-language
             :documentation "The element's language tag, from its lang attribute or its parent's."))
  (:documentation "The computed values of every property, for one element."))

(defun compute-style (node parent-style stylesheets)
  "Return the computed style of NODE, an element, whose parent has
PARENT-STYLE (or NIL at the root), with the rules of STYLESHEETS."
  (let ((declared (make-hash-table :test 'equal))
        (style (make-instance 'computed-style
                              :node node
                              :language (or (plump:attribute node "lang")
                                            (if parent-style (style-language parent-style) "en")))))
    (dolist (entry (matching-declarations node stylesheets))
      (destructuring-bind (name value important) entry
        (declare (ignore important))
        (setf (gethash name declared) value)))
    (dolist (name *property-order*)
      (let* ((property (gethash name *properties*))
             (declared-value (gethash name declared))
             (keyword (and declared-value (ident-value declared-value))))
        (setf (style-value style name)
              (cond ((and parent-style
                          (or (eq keyword :inherit)
                              (and (null declared-value) (property-inherited-p property))))
                     (style-value parent-style name))
                    (t
                     (let ((value (if (and declared-value (not (member keyword '(:initial :inherit))))
                                      declared-value
                                      (component-values (tokenize (property-initial property))))))
                       (or (ignore-errors
                            (funcall (property-compute property) value style parent-style))
                           (funcall (property-compute property)
                                    (component-values (tokenize (property-initial property)))
                                    style parent-style))))))))
    style))
```

In `css/`, create `hyphens.lisp`, with the three properties, the table of language tags, and `call-with-hyphenation`, which binds the library's specials as an element's style says:

```lisp
;;; Copyright (c) 2026 Your Name.  See license.txt for the details.

;;; Hyphenation, as CSS Text Level 4 controls it: the hyphens property,
;;; the hyphenate-limit-chars and hyphenate-limit-lines properties, and
;;; the lang attribute, which chooses the patterns.

(in-package :typeset-css)

(add-property "hyphens" "manual" t
  (lambda (value style parent)
    (declare (ignore style parent))
    (keyword-value value '(:none :manual :auto))))

(add-property "hyphenate-limit-chars" "auto" t
  (lambda (value style parent)
    (declare (ignore style parent))
    (let ((numbers (mapcar (lambda (token)
                             (if (eq (token-type token) :number) (token-value token) :auto))
                           (value-tokens value))))
      (destructuring-bind (word &optional (before :auto) (after before)) numbers
        (list (if (eq word :auto) 5 word)
              (if (eq before :auto) 2 before)
              (if (eq after :auto) 3 after))))))

(add-property "hyphenate-limit-lines" "no-limit" t
  (lambda (value style parent)
    (declare (ignore style parent))
    (let ((values (value-tokens value)))
      (if (eq (ident-value value) :no-limit)
          nil
          (token-value (first values))))))

(defparameter *languages*
  '(("en-gb" . :british) ("en" . :american)
    ("de" . :german-new) ("fr" . :french) ("es" . :spanish))
  "The hyphenation patterns for each language tag, matched by prefix,
so that \"en-US\" finds \"en\".")

(defun language-patterns (tag)
  "The cl-typesetting language whose patterns hyphenate the language
TAG, such as \"en-GB\", or :AMERICAN if there are none."
  (or (cdr (find-if (lambda (entry)
                      (let ((prefix (car entry)))
                        (and (>= (length tag) (length prefix))
                             (string-equal prefix tag :end2 (length prefix))
                             (or (= (length tag) (length prefix))
                                 (char= (char tag (length prefix)) #\-)))))
                    *languages*))
      :american))

(defun call-with-hyphenation (style function)
  "Call FUNCTION with put-string set to hyphenate as the computed STYLE says."
  (destructuring-bind (word before after) (style-value style "hyphenate-limit-chars")
    (let ((typeset::*hyphenation* (style-value style "hyphens"))
          (typeset::*default-hyphen-language* (language-patterns (style-language style)))
          (typeset::*minimum-word-length* word)
          (cl-tt-hyph::*left-hyphen-minimum* before)
          (cl-tt-hyph::*right-hyphen-minimum* after))
      (funcall function))))
```

A language tag such as `en-GB` matches the longest prefix in `*languages*`, so `en-GB` finds the British patterns and `en-US` the American ones, and a language with no patterns falls back to American English, since the typesetter has to use some patterns if it's asked to hyphenate.

In `css/flow.lisp`, replace `add-inline`, so that every text node is added with its element's hyphenation:

```lisp
(defun add-inline (node style)
  "Add the text of NODE, an inline element or text node inside a
block, whose parent has the computed STYLE."
  (cond ((plump:text-node-p node)
         (call-with-hyphenation style (lambda () (add-text (plump:text node)))))
        ((element-p node)
         (let ((own-style (compute-style node style *stylesheets*)))
           (unless (eq (style-value own-style "display") :none)
             (use-text-style (text-style-for own-style))
             (loop for child across (plump:children node)
                   do (add-inline child own-style))
             (use-text-style (text-style-for style)))))))
```

And in `css/pages.lisp`, replace `break-lines`, so that `hyphenate-limit-lines` reaches Knuth and Plass:

```lisp
(defun break-lines (block width)
  "Break BLOCK into lines WIDTH points wide: with the Knuth-Plass
algorithm if its text-wrap-style is pretty, and with cl-typesetting's
first-fit algorithm otherwise, or if Knuth-Plass finds no way to break
it within its tolerance."
  (or (when (eq (style-value (block-style block) "text-wrap-style") :pretty)
        (let ((typeset::*hyphenate-limit-lines*
                (style-value (block-style block) "hyphenate-limit-lines")))
          (typeset:optimal-lines (typeset::boxes (block-content block)) width
                                 :h-align (alignment-keyword (block-style block)))))
      (first-fit-lines block width)))
```

In `cl-typesetting.asd`, add `(:file "hyphens")` to the components of `cl-typesetting/css`, after `cascade`, and to those of `cl-typesetting/tests`, after `css`.  Then, in `tests/`, create `hyphens.lisp`:

```lisp
;;; Copyright (c) 2026 Your Name.  See license.txt for the details.

(in-package :typeset-tests)

(in-suite typesetting)

(defun hyphen-points (string &key (hyphenation :auto) (language :american))
  "The hyphenation points that put-string would use in STRING."
  (let ((typeset::*hyphenation* hyphenation))
    (typeset::hyphenate-string string language)))

(test hyphenation-modes
  "Auto hyphenation uses the patterns and soft hyphens, manual only soft
hyphens, and none neither."
  (let ((word (format nil "labo~Cratory" (code-char #xAD))))
    (is (< 1 (length (hyphen-points word :hyphenation :auto))))
    (is (equal '(4) (hyphen-points word :hyphenation :manual)))
    (is (null (hyphen-points word :hyphenation :none)))))

(test hyphenation-exceptions
  "An exception overrides the patterns."
  (typeset:add-hyphenation-exception "Led-bet-ter" :american)
  (is (equal '(3 6) (hyphen-points "Ledbetter"))))

(test languages-by-tag
  "A language tag chooses the patterns, by its prefix."
  (is (eq :british (typeset-css::language-patterns "en-GB")))
  (is (eq :american (typeset-css::language-patterns "en-US")))
  (is (eq :french (typeset-css::language-patterns "fr")))
  (is (eq :american (typeset-css::language-patterns "ja"))))

(defun hyphenated-lines-in-a-row (lines)
  "The most lines in a row among LINES that end with a hyphen."
  (let ((run 0) (most 0))
    (dolist (line lines most)
      (if (and (plusp (length line)) (char= #\- (char line (1- (length line)))))
          (setf most (max most (incf run)))
          (setf run 0)))))

(test hyphenate-limit-lines
  "hyphenate-limit-lines keeps hyphens from ending too many lines in a row."
  (let ((text (format nil "~{~A~^ ~}" (make-list 12 :initial-element
                                                  "Extraordinarily unconventional implementations"))))
    (flet ((lines (limit)
             (let ((typeset::*hyphenate-limit-lines* limit)
                   (typeset::*hyphen-penalty* -50))
               (mapcar #'line-string
                       (typeset:optimal-lines
                        (typeset::boxes (typeset:compile-text (:font "Times-Roman" :font-size 11)
                                          (typeset:paragraph (:h-align :justified)
                                            (typeset:put-string text))))
                        150)))))
      (is (< 1 (hyphenated-lines-in-a-row (lines nil))))
      (is (<= (hyphenated-lines-in-a-row (lines 1)) 1)))))
```

`hyphenate-limit-lines` sets a paragraph whose words all hyphenate easily, with a negative hyphen penalty, which makes every hyphen a bonus rather than a cost, so that without a limit, the algorithm hyphenates as many lines in a row as it can.  Then it checks that with a limit of 1, no two hyphenated lines are next to each other.

##### In the REPL

```lisp
(ql:quickload "cl-typesetting/css")

(let ((typeset::*hyphenation* :auto))
  (typeset::hyphenate-string "laboratory" :british))

(let ((typeset::*hyphenation* :auto))
  (typeset::hyphenate-string "laboratory" :american))
```

##### What You Should See

```lisp
* (ql:quickload "cl-typesetting/css")
To load "cl-typesetting/css":
  Load 1 ASDF system:
    cl-typesetting/css
; Loading "cl-typesetting/css"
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
[package typeset-css].........
("cl-typesetting/css")

* (let ((typeset::*hyphenation* :auto))
    (typeset::hyphenate-string "laboratory" :british))
(5 7)

* (let ((typeset::*hyphenation* :auto))
    (typeset::hyphenate-string "laboratory" :american))
(6)
```

British and American dictionaries disagree about "laboratory", and so do their patterns: the British ones allow "labor-at-ory", from its Latin roots, and the American one "labora-tory", from how it's said.  The report is written in British English, with "programme" and "neighbours", so its `lang` attribute needs to say so.

##### In the File

In `report.html`, change the `html` element's `lang` attribute to `en-GB`:

```html
<html lang="en-GB">
```

In `report.css`, add `hyphens: auto` and a limit of two hyphenated lines in a row to the `body` rule:

```css
body {
  font-family: serif;
  font-size: 10.5pt;
  line-height: 1.3;
  text-wrap-style: pretty;
  hyphens: auto;
  hyphenate-limit-lines: 2;
}
```

And in `build.lisp`, after `*here*`, add an exception for Dr. Ledbetter's name, which the British patterns don't know:

```lisp
(typeset:add-hyphenation-exception "Led-bet-ter" :british)
```

##### In the REPL

```lisp
(load "build.lisp")

(build)
```

##### What You Should See

```lisp
* (load "build.lisp")
To load "cl-typesetting/css":
  Load 1 ASDF system:
    cl-typesetting/css
; Loading "cl-typesetting/css"

T

* (build)
4
```

##### On the Command Line

`grep` with the pattern `-$` prints every line that ends with a hyphen; the `--` before it tells `grep` that the pattern isn't an option, even though it starts with a dash:

```
$ pdftotext -layout report.pdf - | grep -- '-$'
```

##### What You Should See

```
$ pdftotext -layout report.pdf - | grep -- '-$'
of the magnetic field near the main apparatus gave a reading that no instru-
    The field has two forms, which the laboratory has come to call the at-
    The answer came from an old idea: the field can be shaped by the ar-
    The strength of the field at a given distance depends on the power sup-
the field at every distance the laboratory has measured. How far that propor-
It would be easy, after a report like this one, to expect too much of the ef-
cannot be made small: the present one fills a room, and none of the laborat-
be given first call on the Citadel's power supply and on the time of its re-
```

Every hyphen in the report follows the British patterns, including "laborat-ory", and no more than two lines in a row end with one.

##### In the REPL

```lisp
(asdf:test-system "cl-typesetting")
```

##### What You Should See

```lisp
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
 Did 32 checks.
    Pass: 32 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

#### Stage 5: Fonts and Typography

So far, the report has been set in Times and Helvetica, two of the 14 *standard fonts* that every PDF reader must have.  Because every reader has them, cl-pdf doesn't put them in the PDF at all; it names them, and the reader uses whatever fonts it has under those names.  That's fine on your own screen, but a print-on-demand service won't accept it, since it can't be sure what the printer's own copy of Times looks like, and PDF/A, the standard for documents that have to be readable in fifty years, forbids it.  Every font has to be *embedded*.

cl-pdf can embed TrueType fonts: `pdf:load-ttf-font` reads one, with Zach Beane's zpb-ttf, and embeds the whole font file in the PDF, with its kerning pairs, which `put-string` already uses to move pairs such as "AV" closer together.  CSS chooses fonts with `@font-face` rules, each of which gives a font file a family name, a weight and a style, so that `font-family: "DejaVu Serif"` can find the bold italic face of the family when an element is bold and italic.  The fonts for the report are DejaVu Serif and DejaVu Sans, which are free, have the characters of most European languages, and come in every weight and style the report needs.

##### On the Command Line

Download `dejavu-fonts-ttf-2.37.tar.bz2` from the [DejaVu fonts' releases](https://github.com/dejavu-fonts/dejavu-fonts/releases) on GitHub, unpack it, and copy the fonts the report uses into a folder called `fonts` in `~/ledbetter/`:

```
$ tar -xjf dejavu-fonts-ttf-2.37.tar.bz2
$ mkdir ~/ledbetter/fonts
$ cp dejavu-fonts-ttf-2.37/ttf/DejaVuSerif*.ttf dejavu-fonts-ttf-2.37/ttf/DejaVuSans-Bold.ttf ~/ledbetter/fonts/
$ rm ~/ledbetter/fonts/DejaVuSerifCondensed*.ttf
```

Make a folder called `fonts` in your fork's `tests` folder too, and copy `DejaVuSerif.ttf` into it, for the tests that need a TrueType font.

There's a bug in cl-pdf waiting for you here, which you'll only see on the page.  A TrueType font measures its glyphs in *font units*, of which there are usually 1,000 or 2,048 to the em, and says how many in its header.  cl-pdf's `load-ttf-font` divides most measurements by the font's own units, but divides the *descender*, how far below the baseline its letters go, by 1,000.  For DejaVu Serif, which has 2,048 units to the em, that makes the descender about twice as deep as it is, and since cl-typesetting places every line's baseline above its descender, every line sits too high in its box, and the lines are spread further apart than their `line-height` says.  The right fix is in cl-pdf, and that's where to propose it; until it's accepted, your fork works around it by reading the descender again, with zpb-ttf, whenever it loads a font, which will do no harm once cl-pdf is fixed, since it reads the same value cl-pdf would.

*Ligatures* are single characters that stand for two or three: "fi", "fl", "ff", "ffi" and "ffl", in which the dot of the "i" or the top of the "l" would otherwise collide with the hood of the "f".  A good serif font has them, and readers notice when they're missing, even if they can't say why.  Most fonts keep their ligatures in OpenType's GSUB table, which neither cl-pdf nor zpb-ttf reads; but Unicode also has a character for each of the five, from U+FB00 to U+FB04, and many fonts, DejaVu Serif among them, have glyphs for those characters.  So `put-string` will set the Unicode ligature wherever the letters appear and the font has the character.

A ligature has to be made before line breaking, not after, because it changes the width of the word, and a line is broken by widths.  But it can't be made where a word may be hyphenated in the middle of it, since "shelf-ful" can't be broken if its "ff" has become one character.  So `put-string` makes the hyphenation points first, and leaves out any ligature that one of them falls inside.

##### In the File

In `typo.lisp`, add these before `put-string`:

```lisp
(defparameter *ligatures* '()
  "The ligatures that put-string makes, as a list of (LETTERS . LIGATURE):
wherever LETTERS appear in a string, and no hyphenation point falls
inside them, put-string sets the single character LIGATURE in their
place.  Longer sequences come first, so that ffi wins over ff and fi.")

(defparameter *common-ligatures*
  (list (cons "ffi" (code-char #xFB03))
        (cons "ffl" (code-char #xFB04))
        (cons "ff" (code-char #xFB00))
        (cons "fi" (code-char #xFB01))
        (cons "fl" (code-char #xFB02)))
  "The common Latin ligatures, as Unicode encodes them.")

(defun font-has-char-p (font char)
  "True if FONT has a glyph for CHAR."
  (let* ((metrics (pdf::font-metrics font))
         (encoding (pdf::encoding-vector metrics))
         (code (char-code char)))
    (and (typep metrics 'pdf::ttu-font-metrics)
         (< code (length encoding))
         (aref encoding code)
         (string/= (pdf::name (aref encoding code)) "VoidChar"))))

(defun ligature-at (string index hyphen-points)
  "Return the ligature that starts at INDEX in STRING and its length, if
the current font has it and no hyphenation point falls inside it."
  (loop for (letters . ligature) in *ligatures*
        for end = (+ index (length letters))
        when (and (<= end (length string))
                  (string= letters string :start2 index :end2 end)
                  (notany (lambda (point) (< index point end)) hyphen-points)
                  (font-has-char-p *font* ligature))
          do (return (values ligature (length letters)))))
```

And replace `put-string`, which had no docstring, with one that walks through its string by index, so that it can step over all the letters of a ligature at once:

```lisp
(defun put-string (string)
  "Add the boxes for STRING to the current content: a character box for
each character, with kerning, glue for each run of white space, a
hyphenation point wherever hyphenate-string allows one, and the
ligatures in *LIGATURES* that the current font has."
  (when (stringp string)
    (let* ((all-hyphen-points (hyphenate-string string))
           (hyphen-points all-hyphen-points)
           (prev-char #\I))
      (loop with hyphen-point = (pop hyphen-points)
            with i = 0
            while (< i (length string))
            do (multiple-value-bind (ligature length)
                   (ligature-at string i all-hyphen-points)
                 (let* ((char (or ligature (char string i)))
                        (kerning (* (pdf:get-kerning prev-char char *font* *font-size*)
                                    *text-x-scale*)))
                   (when (and hyphen-point (= i hyphen-point))
                     (setf hyphen-point (pop hyphen-points))
                     (add-box (make-instance 'hyphen-box :char-box (make-char-box #\-))))
                   (cond
                     ((char= char (code-char #xAD)) nil) ; a soft hyphen is only a hyphenation point
                     ((white-char-p char)
                      (cond
                        ((white-char-p prev-char) nil)
                        ((punctuation-mark-p prev-char)(add-box (make-punctuation-space-box prev-char)))
                        (t (add-box (make-white-char-box #\Space)))))
                     (t (unless (zerop kerning)
                          (add-box (make-kerning-space kerning)))
                        (add-box (make-char-box char))
                        (add-box (make-inter-char-glue))))
                   (setf prev-char char)
                   (incf i (or length 1))))))))
```

`*ligatures*` is empty by default, so that anyone who uses cl-typesetting through its macros sees no change.  The CSS module will bind it, from `font-variant-ligatures`, whose default, `normal`, turns the common ligatures on, as a browser does.

`font-has-char-p` only answers for TrueType fonts, whose `encoding-vector` cl-pdf builds from the font's own table of characters.  That vector stops at U+FFFF, the end of Unicode's *Basic Multilingual Plane*, which is the most a TrueType font in cl-pdf can hold.  The standard fonts have no ligatures in their encoding at all.

Now the CSS module.  Small capitals, which `font-variant-caps: small-caps` asks for, are capital letters drawn at the height of lower-case ones, for names and abbreviations that would otherwise shout.  A font with real small capitals keeps them in its GSUB table too, so your typesetter will *synthesize* them, as browsers do when a font has none: each run of lower-case letters is set in capitals, at 80 per cent of the size.  Synthesized small capitals are lighter than real ones, since their strokes shrink with them, which is why designers prefer fonts that have real ones; and old-style figures, the digits that rise and fall like lower-case letters, can't be synthesized at all.

In `css/`, create `fonts.lisp`:

```lisp
;;; Copyright (c) 2026 Your Name.  See license.txt for the details.

;;; Fonts: loading TrueType fonts named by @font-face rules, choosing
;;; among them by family, weight and style, and the font-variant
;;; properties for ligatures and small capitals.

(in-package :typeset-css)

(add-property "font-variant-ligatures" "normal" t
  (lambda (value style parent)
    (declare (ignore style parent))
    (let ((keyword (ident-value value)))
      (case keyword
        ((:normal :common-ligatures) :normal)
        ((:none :no-common-ligatures) :none)))))

(add-property "font-variant-caps" "normal" t
  (lambda (value style parent)
    (declare (ignore style parent))
    (keyword-value value '(:normal :small-caps))))

(defclass font-face ()
  ((family :initarg :family :reader face-family
           :documentation "The family name that font-family uses to find the face.")
   (weight :initarg :weight :reader face-weight
           :documentation "The face's weight, :NORMAL or :BOLD.")
   (slant :initarg :slant :reader face-slant
          :documentation "The face's style, :NORMAL or :ITALIC.")
   (font :initarg :font :reader face-font
         :documentation "The cl-pdf font."))
  (:documentation "One font that an @font-face rule makes available."))

(defvar *font-faces* '()
  "The font faces that the document's @font-face rules make available.")

(defvar *loaded-fonts* (make-hash-table :test 'equal)
  "The cl-pdf fonts loaded so far, by the truename of their file, so
that each file is read once.")

(defun font-file-descender (pathname)
  "The descender of the TrueType font at PATHNAME, as a fraction of the
em, read with zpb-ttf.  cl-pdf's load-ttf-font divides the font's
descender by 1000 instead of by its units per em, so for a font with
2048 units to the em, it comes out about twice as deep as it is, and
cl-typesetting sets every line's baseline too high."
  (zpb-ttf:with-font-loader (loader pathname)
    (/ (zpb-ttf:descender loader) (zpb-ttf:units/em loader))))

(defun load-font-file (pathname)
  "Load the TrueType font at PATHNAME, once, correct its descender, and
return its cl-pdf font."
  (let ((key (namestring (truename pathname))))
    (or (gethash key *loaded-fonts*)
        (setf (gethash key *loaded-fonts*)
              (let ((metrics (pdf:load-ttf-font pathname)))
                (setf (pdf::descender metrics) (float (font-file-descender pathname)))
                (pdf:get-font (pdf:font-name metrics)))))))

(defun font-face-source (values base)
  "The pathname of the first url() in VALUES, the value of an
@font-face rule's src descriptor, relative to BASE."
  (dolist (value values)
    (cond ((and (token-p value) (eq (token-type value) :url))
           (return (merge-pathnames (token-value value) base)))
          ((and (css-function-p value) (string= (css-function-name value) "url"))
           (let ((string (find :string (css-function-arguments value)
                               :key (lambda (v) (and (token-p v) (token-type v))))))
             (return (merge-pathnames (token-value string) base)))))))

(defun read-font-face (at-rule base)
  "Make a font face from AT-RULE, an @font-face rule in a style sheet
whose url()s are relative to BASE."
  (let ((descriptors (parse-declarations (at-rule-block at-rule))))
    (flet ((descriptor (name)
             (let ((found (find name descriptors :key #'declaration-name :test #'string=)))
               (when found (declaration-value found)))))
      (let ((family (descriptor "font-family"))
            (source (font-face-source (descriptor "src") base))
            (weight (descriptor "font-weight"))
            (slant (descriptor "font-style")))
        (when (and family source)
          (make-instance 'font-face
                         :family (let ((token (first (value-tokens family))))
                                   (if (eq (token-type token) :string)
                                       (token-value token)
                                       (format nil "~{~A~^ ~}"
                                               (mapcar #'token-value (value-tokens family)))))
                         :weight (if (and weight
                                          (let ((token (first (value-tokens weight))))
                                            (or (eq (ident-value weight) :bold)
                                                (and (eq (token-type token) :number)
                                                     (>= (token-value token) 600)))))
                                     :bold :normal)
                         :slant (if (member (ident-value slant) '(:italic :oblique)) :italic :normal)
                         :font (load-font-file source)))))))

(defun document-font-faces (stylesheets)
  "The font faces that the @font-face rules in STYLESHEETS make available."
  (loop for (origin . stylesheet) in stylesheets
        nconc (loop for rule in (at-rules stylesheet)
                    when (string= (at-rule-name rule) "font-face")
                      when (read-font-face rule (stylesheet-base stylesheet))
                        collect it)))

(defun find-font-face (family weight slant)
  "The loaded font for FAMILY in WEIGHT and SLANT: the face that matches
all three, or else the family's face that matches WEIGHT, or SLANT, or
any face of the family."
  (let ((faces (remove family *font-faces* :key #'face-family :test-not #'string-equal)))
    (flet ((find-face (test) (let ((face (find-if test faces))) (when face (face-font face)))))
      (or (find-face (lambda (face) (and (eq (face-weight face) weight)
                                         (eq (face-slant face) slant))))
          (find-face (lambda (face) (eq (face-weight face) weight)))
          (find-face (lambda (face) (eq (face-slant face) slant)))
          (find-face #'identity)))))

(defun ligatures-for (style)
  "The ligatures that put-string should make in text with the computed STYLE."
  (if (eq (style-value style "font-variant-ligatures") :normal)
      typeset::*common-ligatures*
      '()))

(defun small-caps-runs (string)
  "Split STRING into runs of lower-case letters and runs of everything
else, as a list of (LOWER-CASE-P . RUN)."
  (let ((runs '()) (start 0))
    (loop for i from 1 to (length string)
          when (or (= i (length string))
                   (not (eq (lower-case-p (char string i))
                            (lower-case-p (char string start)))))
            do (push (cons (lower-case-p (char string start)) (subseq string start i)) runs)
               (setf start i))
    (nreverse runs)))

(defparameter *small-caps-scale* 0.8
  "The size of a synthesized small capital, relative to a capital.")

(defun put-small-caps (string style)
  "Add STRING to the current content in small capitals synthesized from
the computed STYLE's font: lower-case letters become capitals at
*SMALL-CAPS-SCALE* of the size."
  (let ((normal (text-style-for style))
        (small (text-style-for style)))
    (setf (typeset::font-size small) (* *small-caps-scale* (typeset::font-size normal)))
    (dolist (run (small-caps-runs string))
      (if (car run)
          (progn (use-text-style small)
                 (typeset:put-string (string-upcase (cdr run)))
                 (use-text-style normal))
          (typeset:put-string (cdr run))))))
```

`load-font-file` keeps every font it loads in `*loaded-fonts*`, by the full name of its file, since loading a font reads the whole file, and a document asks for the same faces over and over.  `find-font-face` matches a family's faces the way a browser does, more or less: the face with the right weight and style if there is one, and otherwise the closest one the family has.

A `url()` in an `@font-face` rule is relative to the style sheet it's in, not to wherever your Lisp is running, so every style sheet now needs to know where it came from.  In `css/syntax.lisp`, replace `stylesheet` and `parse-stylesheet`:

```lisp
(defclass stylesheet ()
  ((rules :initarg :rules :initform '() :accessor rules
          :documentation "The style rules, one for each selector, in order.")
   (at-rules :initarg :at-rules :initform '() :accessor at-rules
             :documentation "The at-rules, in order.")
   (base :initarg :base :initform *default-pathname-defaults* :reader stylesheet-base
         :documentation "The pathname that url()s in the style sheet are relative to."))
  (:documentation "A parsed style sheet."))

(defun parse-stylesheet (text &key (start 0) (base *default-pathname-defaults*))
  "Parse TEXT, a string of CSS, into a stylesheet whose url()s are
relative to BASE.  Each rule's ORDER counts from START, so that rules
from several style sheets can be ordered together."
  (let ((style-rules '()) (at-rules '()) (order start))
    (dolist (rule (consume-rules (component-values (tokenize text)) :top-level t))
      (etypecase rule
        (at-rule (push rule at-rules))
        (qualified-rule
         (let ((declarations (parse-declarations (rule-block rule))))
           (dolist (part (split-on (rule-prelude rule) :comma))
             (let ((selector (string-trim " " (serialize (trim-whitespace part)))))
               (when (plusp (length selector))
                 (push (make-instance 'style-rule
                                      :selector selector
                                      :specificity (selector-specificity selector)
                                      :order (incf order)
                                      :declarations declarations)
                       style-rules))))))))
    (make-instance 'stylesheet :rules (nreverse style-rules) :at-rules (nreverse at-rules)
                                :base base)))
```

In `css/flow.lisp`, replace `resolve-font`, which looks among the document's own faces first:

```lisp
(defun resolve-font (style)
  "Return the cl-pdf font for the computed STYLE's font-family,
font-weight and font-style: the first family in its list that's
available, from the document's @font-face rules or among the PDF
standard fonts."
  (let ((weight (style-value style "font-weight"))
        (slant (style-value style "font-style")))
    (loop for family in (style-value style "font-family")
          for face = (find-font-face family weight slant)
          for standard = (cdr (assoc family *generic-families* :test #'string-equal))
          when face
            do (return face)
          when standard
            do (return (pdf:get-font (standard-font-name standard weight slant)))
          finally (return (pdf:get-font (standard-font-name "Times" weight slant))))))
```

Add `put-text`, before `add-text`, and replace `add-text` and `add-inline`, so that every run of text is set with its element's ligatures and capitals:

```lisp
(defun put-text (string style)
  "Add STRING to the current content in the computed STYLE, with the
ligatures it allows, in small capitals if it asks for them."
  (let ((typeset::*ligatures* (ligatures-for style)))
    (if (eq (style-value style "font-variant-caps") :small-caps)
        (put-small-caps string style)
        (typeset:put-string string))))

(defun add-text (string style)
  "Add STRING, the text of a text node, to the current content in the
computed STYLE, collapsing every run of white space into one space, as
CSS's white-space: normal does, even across elements."
  (let ((start 0) (length (length string)))
    (loop while (< start length)
          do (let ((space-start (position-if #'css-whitespace-p string :start start)))
               (when (> (or space-start length) start)
                 (when *pending-space*
                   (typeset:put-string " ")
                   (setf *pending-space* nil))
                 (put-text (subseq string start (or space-start length)) style))
               (if space-start
                   (progn (setf *pending-space* t)
                          (setf start (or (position-if-not #'css-whitespace-p string
                                                           :start space-start)
                                          length)))
                   (setf start length))))))

(defun add-inline (node style)
  "Add the text of NODE, an inline element or text node inside a
block, whose parent has the computed STYLE."
  (cond ((plump:text-node-p node)
         (call-with-hyphenation style (lambda () (add-text (plump:text node) style))))
        ((element-p node)
         (let ((own-style (compute-style node style *stylesheets*)))
           (unless (eq (style-value own-style "display") :none)
             (use-text-style (text-style-for own-style))
             (loop for child across (plump:children node)
                   do (add-inline child own-style))
             (use-text-style (text-style-for style)))))))
```

In `css/pages.lisp`, replace `load-stylesheets`, `typeset-html` and `typeset-html-file`, so that each style sheet is read with the folder it's in, and the document's font faces are loaded before anything is typeset:

```lisp
(defun load-stylesheets (css)
  "Return the style sheets for a document: the user agent's, then the
author's CSS, in order.  Each element of CSS is a string of CSS, or a
cons of a string and the pathname its url()s are relative to."
  (let ((start 0) (sheets '()))
    (flet ((add (origin text base)
             (let ((sheet (parse-stylesheet text :start start :base base)))
               (incf start (length (rules sheet)))
               (push (cons origin sheet) sheets))))
      (add :user-agent *user-agent-css* *default-pathname-defaults*)
      (dolist (entry css)
        (if (consp entry)
            (add :author (car entry) (cdr entry))
            (add :author entry *default-pathname-defaults*))))
    (nreverse sheets)))

(defun typeset-html (html css file)
  "Typeset HTML, a string, styled with CSS, a list of strings of CSS or
of conses of a string and the pathname its url()s are relative to, into
FILE as a PDF.  Return the number of pages."
  (let* ((*stylesheets* (load-stylesheets css))
         (*font-faces* (document-font-faces *stylesheets*))
         (document (plump:parse html))
         (blocks (document-blocks document))
         (pages (paginate (vertical-list blocks (text-area-width)))))
    (write-pages pages file)
    (length pages)))

(defun typeset-html-file (html-file css-files pdf-file)
  "Typeset HTML-FILE, styled with CSS-FILES, into PDF-FILE.  Return the
number of pages."
  (typeset-html (read-file html-file)
                (mapcar (lambda (css-file)
                          (cons (read-file css-file)
                                (make-pathname :name nil :type nil :defaults css-file)))
                        css-files)
                pdf-file))
```

In `cl-typesetting.asd`, add `:zpb-ttf` to the `:depends-on` of `cl-typesetting/css`, and `(:file "fonts")` to its components after `hyphens`; then add `(:file "fonts")` to the components of `cl-typesetting/tests`, after `hyphens`.  In `tests/`, create `fonts.lisp`:

```lisp
;;; Copyright (c) 2026 Your Name.  See license.txt for the details.

(in-package :typeset-tests)

(in-suite typesetting)

(defparameter *test-font-file*
  (asdf:system-relative-pathname "cl-typesetting" "tests/fonts/DejaVuSerif.ttf")
  "A TrueType font with ligatures, for the tests that need one.")

(defun test-font ()
  "The cl-pdf font loaded from *TEST-FONT-FILE*."
  (typeset-css::load-font-file *test-font-file*))

(defun boxed-chars (string &key (ligatures typeset::*common-ligatures*)
                                (hyphenation :none))
  "The characters that put-string boxes for STRING in the test font."
  (let ((content (make-instance 'typeset::text-content)))
    (typeset:with-text-content (content)
      (let ((typeset::*font* (test-font))
            (typeset::*ligatures* ligatures)
            (typeset::*hyphenation* hyphenation))
        (typeset:put-string string)))
    (coerce (mapcar #'typeset::boxed-char
                    (remove-if-not #'typeset::char-box-p (typeset::boxes content)))
            'string)))

(test ligatures
  "put-string sets the ligatures the font has, longest first, and none
when it's told not to."
  (if (probe-file *test-font-file*)
      (progn
        (is (string= (format nil "o~Cce" (code-char #xFB03)) (boxed-chars "office")))
        (is (string= "office" (boxed-chars "office" :ligatures '())))
        (is (string= (format nil "~Celd" (code-char #xFB01)) (boxed-chars "field"))))
      (skip "Copy DejaVuSerif.ttf into tests/fonts/ to run this test.")))

(test no-ligature-across-a-hyphenation-point
  "A ligature isn't set where a hyphenation point falls inside it."
  (if (probe-file *test-font-file*)
      (is (string= "shelfful"
                   (let ((typeset::*hyphenation-exceptions* (make-hash-table :test 'equal)))
                     (typeset:add-hyphenation-exception "shelf-ful" :american)
                     (boxed-chars "shelfful" :hyphenation :auto))))
      (skip "Copy DejaVuSerif.ttf into tests/fonts/ to run this test.")))

(test font-faces
  "@font-face rules load fonts, and font-family finds them."
  (if (probe-file *test-font-file*)
      (let* ((css (format nil "@font-face { font-family: \"Test Serif\"; src: url(\"~A\") }
                               p { font-family: \"Test Serif\", serif }"
                          (namestring *test-font-file*)))
             (typeset-css::*stylesheets* (typeset-css::load-stylesheets (list css)))
             (typeset-css::*font-faces* (typeset-css::document-font-faces
                                         typeset-css::*stylesheets*)))
        (is (= 1 (length typeset-css::*font-faces*)))
        (is (eq (test-font)
                (typeset-css::resolve-font
                 (style-of "<html><body><p>Hi</p></body></html>" css "p")))))
      (skip "Copy DejaVuSerif.ttf into tests/fonts/ to run this test.")))

(test small-caps
  "Small capitals split text into runs of lower-case letters and the rest."
  (is (equal '((nil . "C") (t . "olonel") (nil . " L") (t . "owell"))
             (typeset-css::small-caps-runs "Colonel Lowell"))))

(test truetype-descenders
  "A TrueType font's descender is read as a fraction of its em."
  (if (probe-file *test-font-file*)
      (is (< -0.25 (pdf::descender (pdf::font-metrics (test-font))) -0.2))
      (skip "Copy DejaVuSerif.ttf into tests/fonts/ to run this test.")))
```

The tests that need a TrueType font skip themselves, and say why, if it isn't there, rather than failing, since a missing font file says nothing about whether your code works.

Now set the report in DejaVu.

##### In the File

At the start of `report.css`, after its first comment, add an `@font-face` rule for each face:

```css
@font-face {
  font-family: "DejaVu Serif";
  src: url("fonts/DejaVuSerif.ttf");
}

@font-face {
  font-family: "DejaVu Serif";
  font-weight: bold;
  src: url("fonts/DejaVuSerif-Bold.ttf");
}

@font-face {
  font-family: "DejaVu Serif";
  font-style: italic;
  src: url("fonts/DejaVuSerif-Italic.ttf");
}

@font-face {
  font-family: "DejaVu Serif";
  font-weight: bold;
  font-style: italic;
  src: url("fonts/DejaVuSerif-BoldItalic.ttf");
}

@font-face {
  font-family: "DejaVu Sans";
  font-weight: bold;
  src: url("fonts/DejaVuSans-Bold.ttf");
}
```

Replace the `body` rule with an `html` rule, and replace the `h1, h2` rule, so that they use the new faces, and set the type a size smaller, since DejaVu Serif is a large face for its size.  The fonts go on `html`, the root element, rather than on `body`, because in Stage 6, the page numbers and running headers in the margins of each page will take their styles from the root element, which `body` is inside, and anything that isn't set there will fall back to the user agent's Times:

```css
html {
  font-family: "DejaVu Serif", serif;
  font-size: 9.5pt;
  line-height: 1.3;
  text-wrap-style: pretty;
  hyphens: auto;
  hyphenate-limit-lines: 2;
}

h1, h2 {
  font-family: "DejaVu Sans", sans-serif;
}
```

And at the end, set the author's name in small capitals:

```css
.author {
  font-variant-caps: small-caps;
}
```

##### In the REPL

```lisp
(load "build.lisp")

(build)
```

##### What You Should See

```lisp
* (load "build.lisp")
To load "cl-typesetting/css":
  Load 1 ASDF system:
    cl-typesetting/css
; Loading "cl-typesetting/css"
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
[package typeset-css].........
T

* (build)
4
```

##### On the Command Line

`pdffonts`, from poppler-utils, lists the fonts in a PDF, and whether each one is embedded:

```
$ pdffonts report.pdf
```

##### What You Should See

```
$ pdffonts report.pdf
name                                 type              encoding         emb sub uni object ID
------------------------------------ ----------------- ---------------- --- --- --- ---------
DejaVuSerif-UCS                      CID TrueType      Identity-H       yes no  no      17  0
DejaVuSerif-Italic-UCS               CID TrueType      Identity-H       yes no  no      12  0
DejaVuSans-Bold-UCS                  CID TrueType      Identity-H       yes no  no       7  0
```

All three fonts the report uses are embedded, which the `yes` in the `emb` column says, as *CID fonts*, the kind of PDF font that can hold more than 256 characters.  The `no` in the `sub` column says that each is embedded whole, not as a subset of only the characters the report uses, which makes the PDF larger than it needs to be; subsetting is on the list of improvements in Example Implementation 3.2.3.

`pdftotext` writes a ligature as its Unicode character, so you can count them.  The `-o` option of `grep` prints only the part of each line that matched, and `sort | uniq -c | sort -rn` counts each of them, most frequent first:

```
$ pdftotext report.pdf - | grep -o 'ﬁ[a-z]*\|ﬂ[a-z]*\|ﬀ[a-z]*\|ﬃ[a-z]*\|ﬄ[a-z]*' | sort | uniq -c | sort -rn | head -6
```

##### What You Should See

```
$ pdftotext report.pdf - | grep -o 'ﬁ[a-z]*\|ﬂ[a-z]*\|ﬀ[a-z]*\|ﬃ[a-z]*\|ﬄ[a-z]*' | sort | uniq -c | sort -rn | head -6
     21 ﬁeld
      6 ﬁrst
      3 ﬀ
      1 ﬁnding
      1 ﬁlls
      1 ﬁgure
```

"Field", "first" and "figure" each begin with a ligature now, and the three that `grep` prints on their own are the ends of "off", twice, and "staff".  But "effect", which the report uses eighteen times, never has one, and nor do "affected" and "differed": the patterns hyphenate each of them between its two f's, as in "ef-fect", so `put-string` leaves them apart.  That's the rule working as it should, but it's a compromise: TeX does better, by keeping both the ligature and the hyphenated letters as alternatives, and choosing between them only when it breaks the lines.  Open the PDF and look closely at them, and at Colonel Calhoun's name on the title page, in small capitals.

##### In the REPL

```lisp
(asdf:test-system "cl-typesetting")
```

##### What You Should See

```lisp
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
 Did 40 checks.
    Pass: 40 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

#### Stage 6: Pages

Every page your typesetter has made so far has been the same: A5, with 54 points of margin on every side, set by three parameters at the top of `css/pages.lisp`.  A book's pages aren't all the same.  The pages of a printed book come in pairs, a *recto* on the right and a *verso* on the left, and their inner margins, beside the spine, are usually narrower than their outer ones, so that the two pages of a spread sit together as one.  The front matter, such as the title page and the contents, is numbered in lower-case Roman numerals, and the body starts again at 1.  And a *running header*, at the top of each page, tells the reader where they are: the title of the book on the left, and the title of the chapter on the right.

CSS Paged Media Level 3 describes all of this.  An `@page` rule sets the size and margins of pages, and its *page selector* says which pages: `@page :left` and `@page :right` for versos and rectos, `@page :first` for the first page, and `@page front` for every page whose elements have `page: front`, a *named page*.  When several `@page` rules apply to a page, they cascade, the same way style rules do: a named page is more specific than `:first`, which is more specific than `:left` and `:right`.  Inside an `@page` rule, *margin box* rules, such as `@top-right` and `@bottom-center`, put content in the margins, and their `content` can use two kinds of value that only make sense on a page: `counter(page)`, the page number, and `string(chapter)`, a *named string*, which an element sets with `string-set`, as in `h2 { string-set: chapter content(text) }`, and which the page reports.  These two come from a second specification, CSS Generated Content for Paged Media.

The same `content` property is what CSS uses to *generate* text that isn't in the HTML, before or after an element, with the `::before` and `::after` *pseudo-elements*: `h2::before { content: counter(section) ". " }` numbers every heading.  *Counters* are what make numbering work: `counter-reset` sets one, `counter-increment` adds to it, and `counter()` writes it out, in decimal, or in Roman numerals, or as letters.  A list item is numbered the same way, by the `list-item` counter, which every `li` increments, and its marker, the number or bullet before it, is the `::marker` pseudo-element.  cl-typesetting has lists of its own, in the `enumerate` macro in `typo.lisp` and the `itemize` macro in `kw-extensions.lisp`, but in a typesetter that reads CSS, lists come from CSS, so you'll build them from counters and markers instead.

##### In the File

`@page` rules hold margin box rules, which are at-rules, among their declarations, so the parser has to read a block that holds both.  CSS Syntax calls that a *list of declarations*.  In `css/syntax.lisp`, add `consume-declaration-list` before `parse-declarations`, and replace `parse-declarations`, which uses it:

```lisp
(defun consume-declaration-list (values)
  "Read VALUES, the contents of a block, as CSS Syntax's list of
declarations, which may also hold at-rules, as @page's block holds its
margin boxes.  Return the declarations and the at-rules."
  (let ((declarations '()) (at-rules '()) (current '()))
    (flet ((end-declaration ()
             (let ((declaration (parse-declaration (nreverse current))))
               (when declaration (push declaration declarations)))
             (setf current '())))
      (loop while values
            do (let ((value (pop values)))
                 (cond ((and (token-p value) (eq (token-type value) :semicolon))
                        (end-declaration))
                       ((and (token-p value) (eq (token-type value) :at-keyword)
                             (null (trim-whitespace current)))
                        (let ((prelude '()))
                          (loop
                            (let ((next (pop values)))
                              (cond ((or (null next)
                                         (and (token-p next) (eq (token-type next) :semicolon)))
                                     (push (make-instance 'at-rule :name (token-value value)
                                                                   :prelude (trim-whitespace (nreverse prelude)))
                                           at-rules)
                                     (return))
                                    ((and (simple-block-p next)
                                          (eq (simple-block-opener next) :open-curly))
                                     (push (make-instance 'at-rule :name (token-value value)
                                                                   :prelude (trim-whitespace (nreverse prelude))
                                                                   :block (simple-block-contents next))
                                           at-rules)
                                     (return))
                                    (t (push next prelude)))))
                          (setf current '())))
                       (t (push value current)))))
      (end-declaration))
    (values (nreverse declarations) (nreverse at-rules))))

(defun parse-declarations (values)
  "Read the declarations in VALUES, the contents of a block, skipping
any that are malformed, as CSS requires, and any at-rules among them.
VALUES may also be a string."
  (let ((values (if (stringp values) (component-values (tokenize values)) values)))
    (values (consume-declaration-list values))))
```

A style rule's selector can now end in a pseudo-element, which CLSS can't match, since a pseudo-element isn't a node in the tree.  So `parse-stylesheet` takes it off the end of the selector, and keeps it in the rule, and a pseudo-element counts as one more type selector in the rule's specificity, as CSS says it should.  Replace `style-rule`, add `*pseudo-elements*` and `split-pseudo-element` after `specificity>`, and replace `parse-stylesheet`:

```lisp
(defclass style-rule ()
  ((selector :initarg :selector :reader rule-selector
             :documentation "One selector, as a string that CLSS can match.")
   (specificity :initarg :specificity :reader rule-specificity
                :documentation "The selector's specificity, a list (IDS CLASSES TYPES).")
   (pseudo-element :initarg :pseudo-element :initform nil :reader rule-pseudo-element
                   :documentation "The pseudo-element the rule styles, such as :BEFORE, or NIL.")
   (order :initarg :order :reader rule-order
          :documentation "The rule's position among all the rules of its style sheets.")
   (declarations :initarg :declarations :reader rule-declarations
                 :documentation "The rule's declarations."))
  (:documentation "A style rule with a single selector, ready for the cascade."))

(defparameter *pseudo-elements*
  '(("::before" . :before) ("::after" . :after) ("::marker" . :marker)
    (":before" . :before) (":after" . :after))
  "The pseudo-elements a selector may end in, and their keywords.")

(defun split-pseudo-element (selector)
  "Return SELECTOR without the pseudo-element it ends in, and the
pseudo-element's keyword, or SELECTOR and NIL if it has none."
  (loop for (suffix . keyword) in *pseudo-elements*
        when (and (> (length selector) (length suffix))
                  (string-equal suffix selector :start2 (- (length selector) (length suffix))))
          do (return (values (subseq selector 0 (- (length selector) (length suffix))) keyword))
        finally (return (values selector nil))))

(defun parse-stylesheet (text &key (start 0) (base *default-pathname-defaults*))
  "Parse TEXT, a string of CSS, into a stylesheet whose url()s are
relative to BASE.  Each rule's ORDER counts from START, so that rules
from several style sheets can be ordered together."
  (let ((style-rules '()) (at-rules '()) (order start))
    (dolist (rule (consume-rules (component-values (tokenize text)) :top-level t))
      (etypecase rule
        (at-rule (push rule at-rules))
        (qualified-rule
         (let ((declarations (parse-declarations (rule-block rule))))
           (dolist (part (split-on (rule-prelude rule) :comma))
             (multiple-value-bind (selector pseudo-element)
                 (split-pseudo-element (string-trim " " (serialize (trim-whitespace part))))
               (when (plusp (length selector))
                 (push (make-instance 'style-rule
                                      :selector selector
                                      :pseudo-element pseudo-element
                                      :specificity (let ((specificity (selector-specificity selector)))
                                                     (if pseudo-element
                                                         (list (first specificity) (second specificity)
                                                               (1+ (third specificity)))
                                                         specificity))
                                      :order (incf order)
                                      :declarations declarations)
                       style-rules))))))))
    (make-instance 'stylesheet :rules (nreverse style-rules) :at-rules (nreverse at-rules)
                                :base base)))
```

In `css/cascade.lisp`, the user agent's style sheet gives lists their markers, and every document a page size, A4 with margins of three-quarters of an inch, as a browser does when it prints; replace `*user-agent-css*`:

```lisp
(defparameter *user-agent-css*
  "html, body, div, p, h1, h2, h3, h4, h5, h6, ul, ol, li, blockquote, pre,
   section, article, header, footer, nav, aside, figure, figcaption, table,
   dl, dt, dd, address, hr, main { display: block }
   li { display: list-item }
   head, script, style, title, meta, link { display: none }
   p { margin-top: 1em; margin-bottom: 1em }
   h1 { font-size: 2em; margin-top: 0.67em; margin-bottom: 0.67em; font-weight: bold }
   h2 { font-size: 1.5em; margin-top: 0.83em; margin-bottom: 0.83em; font-weight: bold }
   h3 { font-size: 1.17em; margin-top: 1em; margin-bottom: 1em; font-weight: bold }
   h4, h5, h6 { margin-top: 1.33em; margin-bottom: 1.33em; font-weight: bold }
   b, strong { font-weight: bold }
   i, em, cite, var, dfn { font-style: italic }
   code, kbd, samp, pre { font-family: monospace }
   blockquote, figure { margin-left: 40px; margin-right: 40px; margin-top: 1em; margin-bottom: 1em }
   ul, ol { margin-top: 1em; margin-bottom: 1em; padding-left: 40px;
            counter-reset: list-item }
   ul { list-style-type: disc }
   ol { list-style-type: decimal }
   @page { size: A4; margin: 0.75in }"
  "The defaults that every document starts from, following the HTML
standard's rendering section, cut down to what this typesetter needs.")
```

The cascade needs two more ways in: one for a pseudo-element of an element, and one for declarations that have no selector at all, such as an `@page` rule's.  Replace `matching-declarations`, add `compute-declared`, which is the second half of the old `compute-style`, and replace `compute-style`, which now calls it; then add `style-from-declarations` after it:

```lisp
(defun matching-declarations (node stylesheets &optional pseudo-element)
  "Return the declarations from STYLESHEETS that apply to NODE, or to its
PSEUDO-ELEMENT if that isn't NIL, as a
list of (NAME VALUE IMPORTANT) from lowest priority to highest.
STYLESHEETS is a list of (ORIGIN . STYLESHEET), ORIGIN being :USER-AGENT
or :AUTHOR."
  (let ((entries '()))
    (loop for (origin . stylesheet) in stylesheets
          do (dolist (rule (rules stylesheet))
               (when (and (eq (rule-pseudo-element rule) pseudo-element)
                          (ignore-errors (clss:node-matches-p (rule-selector rule) node)))
                 (dolist (declaration (rule-declarations rule))
                   (dolist (expanded (expand-declaration declaration))
                     (push (list expanded origin (rule-specificity rule) (rule-order rule))
                           entries))))))
    (let ((inline (unless pseudo-element (plump:attribute node "style"))))
      (when inline
        (dolist (declaration (parse-declarations inline))
          (dolist (expanded (expand-declaration declaration))
            (push (list expanded :author '(1000 0 0) most-positive-fixnum) entries)))))
    (flet ((rank (entry)
             (destructuring-bind ((name value important) origin specificity order) entry
               (declare (ignore name value))
               (list (cond ((and important (eq origin :author)) 2)
                           ((eq origin :author) 1)
                           (t 0))
                     specificity order))))
      (mapcar #'first
              (sort entries
                    (lambda (a b)
                      (destructuring-bind (rank-a spec-a order-a) (rank a)
                        (destructuring-bind (rank-b spec-b order-b) (rank b)
                          (cond ((/= rank-a rank-b) (< rank-a rank-b))
                                ((specificity> spec-b spec-a) t)
                                ((specificity> spec-a spec-b) nil)
                                (t (< order-a order-b)))))))))))

(defun compute-declared (declared style parent-style)
  "Fill in STYLE, a new computed style whose parent has PARENT-STYLE (or
NIL at the root), from DECLARED, a hash table of the winning declared
value of each property, by name.  Return STYLE."
  (dolist (name *property-order*)
    (let* ((property (gethash name *properties*))
           (declared-value (gethash name declared))
           (keyword (and declared-value (ident-value declared-value))))
      (setf (style-value style name)
            (cond ((and parent-style
                        (or (eq keyword :inherit)
                            (and (null declared-value) (property-inherited-p property))))
                   (style-value parent-style name))
                  (t
                   (let ((value (if (and declared-value (not (member keyword '(:initial :inherit))))
                                    declared-value
                                    (component-values (tokenize (property-initial property))))))
                     (or (ignore-errors
                          (funcall (property-compute property) value style parent-style))
                         (funcall (property-compute property)
                                  (component-values (tokenize (property-initial property)))
                                  style parent-style))))))))
  style)

(defun compute-style (node parent-style stylesheets &optional pseudo-element)
  "Return the computed style of NODE, an element, whose parent has
PARENT-STYLE (or NIL at the root), with the rules of STYLESHEETS.  If
PSEUDO-ELEMENT isn't NIL, return the style of that pseudo-element of
NODE instead, whose parent style is NODE's."
  (let ((declared (make-hash-table :test 'equal)))
    (dolist (entry (matching-declarations node stylesheets pseudo-element))
      (destructuring-bind (name value important) entry
        (declare (ignore important))
        (setf (gethash name declared) value)))
    (compute-declared declared
                      (make-instance 'computed-style
                                     :node node
                                     :language (or (plump:attribute node "lang")
                                                   (if parent-style (style-language parent-style) "en")))
                      parent-style)))

(defun style-from-declarations (declarations parent-style)
  "Return the computed style that DECLARATIONS, a list of declarations
with no selector, give something whose parent has PARENT-STYLE."
  (let ((declared (make-hash-table :test 'equal)))
    (dolist (declaration declarations)
      (dolist (expanded (expand-declaration declaration))
        (destructuring-bind (name value important) expanded
          (declare (ignore important))
          (setf (gethash name declared) value))))
    (compute-declared declared
                      (make-instance 'computed-style
                                     :language (if parent-style (style-language parent-style) "en"))
                      parent-style)))
```

In `css/`, create `generated.lisp`, with the properties for generated content, counters, and `evaluate-content`, which turns a `content` value into text:

```lisp
;;; Copyright (c) 2026 Your Name.  See license.txt for the details.

;;; Generated content: counters, the content property of ::before,
;;; ::after and ::marker, list markers, and named strings for running
;;; headers.

(in-package :typeset-css)

(defun raw-value (value style parent)
  "Compute a property's value as its component values, unchanged, or
NIL for none or normal."
  (declare (ignore style parent))
  (unless (member (ident-value value) '(:none :normal))
    value))

(add-property "content" "normal" nil #'raw-value)
(add-property "string-set" "none" nil #'raw-value)

(defun counter-list (value default)
  "Read a counter-reset or counter-increment VALUE into a list of
(NAME . NUMBER), each name taking DEFAULT if no number follows it."
  (let ((tokens (value-tokens value)) (counters '()))
    (unless (eq (ident-value value) :none)
      (loop while tokens
            do (let ((name (token-value (pop tokens))))
                 (if (and tokens (eq (token-type (first tokens)) :number))
                     (push (cons name (token-value (pop tokens))) counters)
                     (push (cons name default) counters)))))
    (nreverse counters)))

(add-property "counter-reset" "none" nil
  (lambda (value style parent)
    (declare (ignore style parent))
    (counter-list value 0)))

(add-property "counter-increment" "none" nil
  (lambda (value style parent)
    (declare (ignore style parent))
    (counter-list value 1)))

(add-property "list-style-type" "disc" t
  (lambda (value style parent)
    (declare (ignore style parent))
    (ident-value value)))

(add-property "page" "auto" nil
  (lambda (value style parent)
    (declare (ignore style))
    (let ((name (ident-value value)))
      (if (or (null name) (eq name :auto))
          (if parent (style-value parent "page") :auto)
          name))))

;;; Counters

(defvar *counters* (make-hash-table :test 'equal)
  "The value of each counter at the current point of the document, by name.")

(defun counter-value (name)
  "The current value of the counter NAME, or 0 if it hasn't been set."
  (gethash name *counters* 0))

(defun update-counters (style)
  "Reset and then increment counters as the computed STYLE says, and
increment the list-item counter for a list item."
  (loop for (name . value) in (style-value style "counter-reset")
        do (setf (gethash name *counters*) value))
  (when (eq (style-value style "display") :list-item)
    (incf (gethash "list-item" *counters* 0)))
  (loop for (name . value) in (style-value style "counter-increment")
        do (incf (gethash name *counters* 0) value)))

(defun format-counter (value style-keyword)
  "Write VALUE, a counter's value, in the list style STYLE-KEYWORD."
  (case style-keyword
    (:lower-roman (format nil "~(~@R~)" value))
    (:upper-roman (format nil "~@R" value))
    (:lower-alpha (string (code-char (+ (char-code #\a) (mod (1- value) 26)))))
    (:upper-alpha (string (code-char (+ (char-code #\A) (mod (1- value) 26)))))
    (:disc (string (code-char #x2022)))
    (:circle (string (code-char #x25E6)))
    (:square (string (code-char #x25AA)))
    (:none "")
    (t (format nil "~D" value))))

;;; Evaluating content

(defun function-arguments (function)
  "The arguments of FUNCTION, a CSS function, split at commas, each
without white space."
  (mapcar #'value-tokens (split-on (css-function-arguments function) :comma)))

(defun element-text (node)
  "The text of NODE, with its white space collapsed."
  (string-trim " "
               (with-output-to-string (stream)
                 (let ((space nil))
                   (loop for char across (plump:text node)
                         do (if (css-whitespace-p char)
                                (setf space t)
                                (progn (when space (write-char #\Space stream))
                                       (setf space nil)
                                       (write-char char stream))))))))

(defun evaluate-content (values node &key (counter #'counter-value) (string (constantly "")))
  "Turn VALUES, the value of a content or string-set property, into a
string.  NODE is the element the value belongs to.  COUNTER is a
function that returns the value of a counter by name, and STRING one
that returns the value of a named string."
  (with-output-to-string (stream)
    (dolist (value values)
      (cond ((and (token-p value) (eq (token-type value) :string))
             (write-string (token-value value) stream))
            ((css-function-p value)
             (let ((arguments (function-arguments value)))
               (flet ((argument (n)
                        (let ((token (first (nth n arguments))))
                          (when token (token-value token)))))
                 (let ((name (css-function-name value)))
                   (cond ((string= name "counter")
                          (write-string (format-counter (funcall counter (argument 0))
                                                        (if (argument 1)
                                                            (intern (string-upcase (argument 1)) :keyword)
                                                            :decimal))
                                        stream))
                         ((string= name "string")
                          (write-string (funcall string (argument 0)) stream))
                         ((string= name "content")
                          (write-string (element-text node) stream))
                         ((string= name "attr")
                          (write-string (or (plump:attribute node (argument 0)) "") stream)))))))))))

(defun string-set-values (style node)
  "The named strings that the computed STYLE of NODE sets, as a list of
(NAME . STRING)."
  (let ((value (style-value style "string-set")))
    (when value
      (loop for part in (split-on value :comma)
            for tokens = (trim-whitespace part)
            when tokens
              collect (cons (token-value (first tokens))
                            (evaluate-content (rest tokens) node))))))

(defun marker-text (style)
  "The text of the marker of a list item with the computed STYLE."
  (let ((type (style-value style "list-style-type")))
    (case type
      ((:disc :circle :square) (format nil "~A " (format-counter 0 type)))
      (:none "")
      (t (format nil "~A. " (format-counter (counter-value "list-item") type))))))
```

`format-counter` writes Roman numerals with `format`'s `~@R` directive, from Exercise 1.18.11, which you can wrap in `~(` and `~)` to make them lower case.  `evaluate-content` takes the counters and named strings it needs as functions, rather than looking them up itself, because a margin box's `counter(page)` and an element's `counter(section)` come from different places: the page number is only known once the page is made, long after the element's text has been set.

In `css/flow.lisp`, blocks now remember the element they came from and the named strings it sets, and their text has the content of `::before`, `::after` and `::marker` in it, with every counter updated as the document is read.  Replace `block-item`:

```lisp
(defclass block-item ()
  ((style :initarg :style :reader block-style
          :documentation "The computed style of the block's element.")
   (content :initarg :content :reader block-content
            :documentation "The cl-typesetting text content of the block's text.")
   (first-text-style :initarg :first-text-style :reader block-first-text-style
                     :documentation "The text style in effect at the start of the block.")
   (element :initarg :element :initform nil :reader block-element
            :documentation "The element the block was made from, or NIL for an anonymous block.")
   (string-sets :initarg :string-sets :initform '() :reader block-string-sets
                :documentation "The named strings the block's element sets, as (NAME . STRING)."))
  (:documentation "A block of text, such as a paragraph or a heading, made from one element."))
```

Add `add-generated` and `add-marker` after `add-text`, and replace `add-inline` and `make-block`:

```lisp
(defun add-generated (node style pseudo-element)
  "Add the content of NODE's PSEUDO-ELEMENT, :BEFORE or :AFTER, if its
content property gives it any.  NODE has the computed STYLE."
  (let* ((pseudo-style (compute-style node style *stylesheets* pseudo-element))
         (content (style-value pseudo-style "content")))
    (when content
      (update-counters pseudo-style)
      (use-text-style (text-style-for pseudo-style))
      (call-with-hyphenation pseudo-style
                             (lambda ()
                               (add-text (evaluate-content content node) pseudo-style)))
      (use-text-style (text-style-for style)))))

(defun add-marker (node style)
  "Add the marker of NODE, a list item with the computed STYLE, at the
start of its text."
  (let ((marker-style (compute-style node style *stylesheets* :marker)))
    (use-text-style (text-style-for marker-style))
    (typeset:put-string (marker-text style))
    (use-text-style (text-style-for style))))

(defun add-inline (node style)
  "Add the text of NODE, an inline element or text node inside a
block, whose parent has the computed STYLE."
  (cond ((plump:text-node-p node)
         (call-with-hyphenation style (lambda () (add-text (plump:text node) style))))
        ((element-p node)
         (let ((own-style (compute-style node style *stylesheets*)))
           (unless (eq (style-value own-style "display") :none)
             (update-counters own-style)
             (use-text-style (text-style-for own-style))
             (add-generated node own-style :before)
             (loop for child across (plump:children node)
                   do (add-inline child own-style))
             (add-generated node own-style :after)
             (use-text-style (text-style-for style)))))))

(defun make-block (style nodes &optional element)
  "Make a block with the computed STYLE from NODES, the inline
elements and text nodes that make up its text.  ELEMENT is the element
whose block it is, or NIL for an anonymous block."
  (let ((content (make-instance 'typeset::text-content))
        (first-style (text-style-for style)))
    (typeset:with-text-content (content)
      (let ((*pending-space* nil))
        (use-text-style first-style)
        (unless (zerop (style-value style "text-indent"))
          (typeset::add-box (make-instance 'typeset::h-spacing
                                           :dx (style-value style "text-indent"))))
        (when (and element (eq (style-value style "display") :list-item))
          (add-marker element style))
        (when element
          (add-generated element style :before))
        (dolist (node nodes)
          (add-inline node style))
        (when element
          (add-generated element style :after))
        (typeset:new-line)))
    (make-instance 'block-item :style style :content content
                               :first-text-style first-style
                               :element element
                               :string-sets (when element (string-set-values style element)))))
```

And replace `block-children` and `document-blocks`:

```lisp
(defun block-children (node style)
  "Return the blocks that NODE, a block element with STYLE, makes: one
block of its own if it holds only inline content, or the blocks of its
children, between markers (:START STYLE NODE) and (:END STYLE NODE)."
  (update-counters style)
  (if (has-block-children-p node style)
      (append (list (list :start style node))
              (collect-blocks node style)
              (list (list :end style node)))
      (list (make-block style (coerce (plump:children node) 'list) node))))

(defun document-blocks (document)
  "Return the blocks of DOCUMENT, a Plump root, in order, with markers
(:START STYLE NODE) and (:END STYLE NODE) around the children of each
block element that holds other blocks."
  (let* ((html (or (find-if (lambda (child) (and (element-p child)
                                                  (string-equal (plump:tag-name child) "html")))
                            (plump:children document))
                   document))
         (style (compute-style html nil *stylesheets*))
         (*counters* (make-hash-table :test 'equal)))
    (block-children html style)))
```

Now the pages themselves.  In `css/`, create `paged.lisp`, which reads `@page` rules into `page-rule` instances, chooses the ones that apply to each page, and draws the margin boxes:

```lisp
;;; Copyright (c) 2026 Your Name.  See license.txt for the details.

;;; Pages, as CSS Paged Media Level 3 describes them: @page rules that
;;; set each page's size and margins, chosen by page name and by :first,
;;; :left and :right, and the margin boxes that hold running headers
;;; and page numbers.

(in-package :typeset-css)

(defclass page-rule ()
  ((name :initarg :name :reader page-rule-name
         :documentation "The page name the rule applies to, or NIL for every page.")
   (pseudo-classes :initarg :pseudo-classes :reader page-rule-pseudo-classes
                   :documentation "The pseudo-classes it requires, such as :FIRST or :LEFT.")
   (declarations :initarg :declarations :reader page-rule-declarations
                 :documentation "Its declarations for the page itself.")
   (margin-rules :initarg :margin-rules :reader page-rule-margin-rules
                 :documentation "Its margin boxes, as a list of (NAME . DECLARATIONS).")
   (order :initarg :order :reader page-rule-order
          :documentation "Its position among the document's @page rules."))
  (:documentation "An @page rule."))

(defparameter *margin-box-names*
  '("top-left" "top-center" "top-right" "bottom-left" "bottom-center" "bottom-right")
  "The margin boxes this typesetter draws.")

(defun parse-page-rule (at-rule order)
  "Read AT-RULE, an @page rule, into a page rule at position ORDER."
  (let ((name nil) (pseudo-classes '()) (tokens (value-tokens (at-rule-prelude at-rule))))
    (loop while tokens
          do (let ((token (pop tokens)))
               (case (token-type token)
                 (:ident (setf name (intern (string-upcase (token-value token)) :keyword)))
                 (:colon (push (intern (string-upcase (token-value (pop tokens))) :keyword)
                               pseudo-classes)))))
    (multiple-value-bind (declarations nested) (consume-declaration-list (at-rule-block at-rule))
      (make-instance 'page-rule
                     :name name
                     :pseudo-classes pseudo-classes
                     :declarations declarations
                     :margin-rules (loop for rule in nested
                                         when (and (typep rule 'at-rule)
                                                   (member (at-rule-name rule) *margin-box-names*
                                                           :test #'string=))
                                           collect (cons (at-rule-name rule)
                                                         (parse-declarations (at-rule-block rule))))
                     :order order))))

(defun document-page-rules (stylesheets)
  "The @page rules in STYLESHEETS, in order."
  (let ((order 0))
    (loop for (origin . stylesheet) in stylesheets
          nconc (loop for rule in (at-rules stylesheet)
                      when (string= (at-rule-name rule) "page")
                        collect (parse-page-rule rule (incf order))))))

(defvar *page-rules* '()
  "The document's @page rules.")

;;; Page contexts

(defclass page-context ()
  ((name :initarg :name :initform :auto :reader page-name
         :documentation "The page's name, from the page property, or :AUTO.")
   (side :initarg :side :initform :right :reader page-side
         :documentation ":RIGHT for a recto page, :LEFT for a verso page.")
   (first :initarg :first :initform nil :reader page-first-p
          :documentation "True for the first page of the document.")
   (blank :initarg :blank :initform nil :reader page-blank-p
          :documentation "True for a page left blank by a forced break."))
  (:documentation "What a page is, for choosing the @page rules that apply to it."))

(defun page-rule-applies-p (rule context)
  "True if RULE applies to a page with CONTEXT."
  (and (or (null (page-rule-name rule)) (eq (page-rule-name rule) (page-name context)))
       (every (lambda (pseudo-class)
                (ecase pseudo-class
                  (:first (page-first-p context))
                  (:blank (page-blank-p context))
                  (:left (eq (page-side context) :left))
                  (:right (eq (page-side context) :right))))
              (page-rule-pseudo-classes rule))))

(defun page-rule-specificity (rule)
  "The specificity of RULE's page selector: its name, then :first and
:blank, then :left and :right."
  (let ((classes (page-rule-pseudo-classes rule)))
    (list (if (page-rule-name rule) 1 0)
          (count-if (lambda (class) (member class '(:first :blank))) classes)
          (count-if (lambda (class) (member class '(:left :right))) classes))))

(defun applicable-page-rules (context)
  "The page rules that apply to a page with CONTEXT, from lowest priority to highest."
  (sort (remove-if-not (lambda (rule) (page-rule-applies-p rule context)) *page-rules*)
        (lambda (a b)
          (let ((spec-a (page-rule-specificity a)) (spec-b (page-rule-specificity b)))
            (cond ((specificity> spec-b spec-a) t)
                  ((specificity> spec-a spec-b) nil)
                  (t (< (page-rule-order a) (page-rule-order b))))))))

(defun page-declarations (context)
  "The declarations for a page with CONTEXT, lowest priority first."
  (loop for rule in (applicable-page-rules context)
        append (page-rule-declarations rule)))

(defun margin-box-declarations (context box-name)
  "The declarations for the margin box BOX-NAME of a page with CONTEXT."
  (loop for rule in (applicable-page-rules context)
        append (cdr (assoc box-name (page-rule-margin-rules rule) :test #'string=))))

;;; Page geometry

(defparameter *page-sizes*
  '((:a5 420 595) (:a4 595 842) (:a3 842 1191) (:b5 499 709)
    (:letter 612 792) (:legal 612 1008))
  "The named page sizes, portrait, in points.")

(defun page-size (declarations)
  "The width and height of a page with DECLARATIONS, in points."
  (let ((width 420) (height 595))
    (dolist (declaration declarations)
      (when (string= (declaration-name declaration) "size")
        (let* ((tokens (value-tokens (declaration-value declaration)))
               (named (find-if (lambda (token)
                                 (and (eq (token-type token) :ident)
                                      (assoc (intern (string-upcase (token-value token)) :keyword)
                                             *page-sizes*)))
                               tokens))
               (lengths (remove nil (mapcar (lambda (token) (length-points token 12)) tokens)))
               (landscape (find-if (lambda (token)
                                     (and (eq (token-type token) :ident)
                                          (string-equal (token-value token) "landscape")))
                                   tokens)))
          (cond (named
                 (destructuring-bind (w h)
                     (rest (assoc (intern (string-upcase (token-value named)) :keyword) *page-sizes*))
                   (setf width w height h)))
                (lengths
                 (setf width (first lengths) height (or (second lengths) (first lengths)))))
          (when landscape
            (rotatef width height)))))
    (values width height)))

(defclass page-geometry ()
  ((width :initarg :width :reader page-width :documentation "The page's width.")
   (height :initarg :height :reader page-height :documentation "The page's height.")
   (margins :initarg :margins :reader page-margins
            :documentation "The margins, top, right, bottom and left, in points."))
  (:documentation "The size and margins of a page."))

(defun page-geometry (context)
  "The size and margins of a page with CONTEXT."
  (let ((declarations (page-declarations context)))
    (multiple-value-bind (width height) (page-size declarations)
      (let ((style (style-from-declarations declarations nil)))
        (make-instance 'page-geometry
                       :width width :height height
                       :margins (mapcar (lambda (side)
                                          (style-value style (format nil "margin-~A" side)))
                                        '("top" "right" "bottom" "left")))))))

(defun text-area (geometry)
  "The width and height of the text area of a page with GEOMETRY."
  (destructuring-bind (top right bottom left) (page-margins geometry)
    (values (- (page-width geometry) left right)
            (- (page-height geometry) top bottom))))

;;; Margin boxes

(defun margin-box-alignment (box-name)
  "The default alignment of the margin box BOX-NAME."
  (cond ((search "left" box-name) :left)
        ((search "right" box-name) :right)
        (t :center)))

(defun draw-margin-box (box-name text style geometry)
  "Draw TEXT in the margin box BOX-NAME of a page with GEOMETRY, in the
computed STYLE."
  (destructuring-bind (top right bottom left) (page-margins geometry)
    (let* ((width (- (page-width geometry) left right))
           (content (make-instance 'typeset::text-content))
           (text-style (text-style-for style))
           (align (let ((declared (style-value style "text-align")))
                    (if (eq declared :left) (margin-box-alignment box-name) declared))))
      (typeset:with-text-content (content)
        (use-text-style text-style)
        (typeset:put-string text)
        (typeset:new-line))
      (let* ((typeset::*default-h-align* (ecase align
                                           (:left :left) (:right :right) (:center :center)
                                           (:justify :left)))
             (line (first (text-lines (typeset:with-text-content (content)
                                        (typeset::fit-lines content width typeset::+huge-number+
                                                            :top)))))
             (y (if (search "top" box-name)
                    (- (page-height geometry) (/ top 2) (/ (typeset::dy line) -2))
                    (+ (/ bottom 2) (/ (typeset::dy line) 2)))))
        (when line
          (setf (typeset::h-align text-style) typeset::*default-h-align*)
          (typeset::stroke text-style 0 0)
          (setf (typeset::dx line) width)
          (typeset::do-layout line)
          (typeset::stroke line left y))))))

(defun draw-margin-boxes (context geometry root-style &key counter string)
  "Draw the margin boxes of a page with CONTEXT and GEOMETRY.  Their
styles inherit from ROOT-STYLE.  COUNTER and STRING are functions that
return the page's counters and named strings, for their content."
  (dolist (box-name *margin-box-names*)
    (let ((declarations (margin-box-declarations context box-name)))
      (when declarations
        (let* ((style (style-from-declarations declarations root-style))
               (content (style-value style "content")))
          (when content
            (draw-margin-box box-name
                             (evaluate-content content nil :counter counter :string string)
                             style geometry)))))))
```

A `page-context` holds what the page selectors can ask about a page: its name, its side, and whether it's the first page or a blank one.  `page-geometry` cascades the declarations of the `@page` rules that apply to a page into a computed style, with `style-from-declarations`, just as an element's are, so that `margin: 54pt 48pt` and `margin-left: 54pt` combine the same way on a page as on a paragraph.

Pagination needs to know where each element starts a new named page, sets a named string, and resets the page counter, so the vertical list gets one more kind of item, a `marker-item`, which takes up no space.  `paginate` starts a new page whenever the page name changes, works out each page's context, side and number as it goes, and keeps each page's named strings; and `draw-page` draws the margin boxes after the page's text, with `counter(page)` and `string(chapter)` as that page has them.  Every line of a page has the width of that page's text area, which depends on its side and name, so `vertical-list` asks `page-text-width` for each block's width, assuming that every page with the same name has the same width; that's not true of a recto and a verso with different margins, and you'll see in Example Implementation 3.2.3 what it costs.

In `css/pages.lisp`, delete `*page-width*`, `*page-height*` and `*page-margins*` at the top, and `text-area-height` and `text-area-width`, before `paginate`, since every page's size and margins now come from its `@page` rules.  Add `marker-item` after `space-item`, and replace `item-height`, which gives it no height:

```lisp
(defclass marker-item ()
  ((kind :initarg :kind :reader marker-kind
         :documentation "What the marker records: :PAGE-NAME, :STRING-SET or :COUNTER-RESET.")
   (value :initarg :value :reader marker-value
          :documentation "The page name, the (NAME . STRING) of a named string,
or the (NAME . VALUE) of a counter."))
  (:documentation "Something that happens at a point in the vertical list, without taking up space."))

(defgeneric item-height (item)
  (:documentation "The height that ITEM takes up on a page.")
  (:method ((item line-item)) (typeset::dy (item-line item)))
  (:method ((item space-item)) (item-dy item))
  (:method ((item marker-item)) 0))
```

Add `page-text-width` and `element-markers` after `break-lines`, and replace `vertical-list`, which no longer takes a width:

```lisp
(defun page-text-width (name)
  "The width of the text area of a right-hand page named NAME, which
every page of that name is assumed to share."
  (values (text-area (page-geometry (make-instance 'page-context :name name)))))

(defun element-markers (style node)
  "The markers for the start of an element with the computed STYLE:
its page name, the named strings it sets, and a reset of the page
counter if it has one."
  (append (list (make-instance 'marker-item :kind :page-name :value (style-value style "page")))
          (mapcar (lambda (string-set)
                    (make-instance 'marker-item :kind :string-set :value string-set))
                  (when node (string-set-values style node)))
          (loop for (name . value) in (style-value style "counter-reset")
                when (string= name "page")
                  collect (make-instance 'marker-item :kind :counter-reset
                                                      :value (cons name value)))))

(defun vertical-list (blocks)
  "Return the vertical list for BLOCKS: line items, with space items
for the margins between blocks, and marker items where page names
change, named strings are set and the page counter is reset.
Adjoining vertical margins collapse into the largest of them."
  (let ((items '()) (margin 0) (left 0) (right 0) (indents '()))
    (flet ((side (style name)
             (+ (style-value style (format nil "margin-~A" name))
                (style-value style (format nil "padding-~A" name))))
           (flush-margin ()
             (when (plusp margin)
               (push (make-instance 'space-item :dy margin) items))
             (setf margin 0)))
      (dolist (block blocks)
        (if (consp block)
            (destructuring-bind (marker style node) block
              (ecase marker
                (:start
                 (dolist (item (element-markers style node))
                   (push item items))
                 (setf margin (max margin (style-value style "margin-top")))
                 (push (list left right) indents)
                 (incf left (side style "left"))
                 (incf right (side style "right")))
                (:end
                 (destructuring-bind (old-left old-right) (pop indents)
                   (setf left old-left right old-right))
                 (setf margin (max margin (style-value style "margin-bottom"))))))
            (let* ((style (block-style block))
                   (width (page-text-width (style-value style "page")))
                   (x (+ left (side style "left")))
                   (line-width (- width x right (side style "right"))))
              (setf margin (max margin (style-value style "margin-top")))
              (dolist (item (element-markers style (block-element block)))
                (push item items))
              (flush-margin)
              (dolist (item (block-line-items block x line-width))
                (push item items))
              (setf margin (max margin (style-value style "margin-bottom"))))))
      (nreverse items))))
```

Replace `page-layout`, add `page-string` after it, and replace `paginate`:

```lisp
(defclass page-layout ()
  ((context :initarg :context :reader page-context
            :documentation "The page's name, side and whether it's the first page.")
   (items :initarg :items :initform '() :accessor page-items
          :documentation "The items on the page, in order from the top.")
   (number :initarg :number :accessor page-number
           :documentation "The value of the page counter on this page.")
   (strings :initarg :strings :accessor page-strings
            :documentation "The value of each named string at the start of the page,
as a list of (NAME . STRING)."))
  (:documentation "One page of the document, before it's drawn."))

(defun page-string (page name)
  "The value of the named string NAME on PAGE, as string(NAME) gives it:
its first value set on the page, or else its value at the start of the page."
  (let ((set-here (find-if (lambda (item)
                             (and (typep item 'marker-item)
                                  (eq (marker-kind item) :string-set)
                                  (string= (car (marker-value item)) name)))
                           (page-items page))))
    (if set-here
        (cdr (marker-value set-here))
        (or (cdr (assoc name (page-strings page) :test #'string=)) ""))))

(defun paginate (items)
  "Stack ITEMS onto pages, starting a new page whenever the next line
doesn't fit or the page name changes.  Space at the top of a page is
dropped.  Return the pages."
  (let ((pages '()) (page-items '()) (name :auto) (strings '()) (number 0) (room nil)
        (reset nil))
    (labels ((context ()
               (make-instance 'page-context :name name
                                            :side (if (evenp (length pages)) :right :left)
                                            :first (null pages)))
             (room-on-page ()
               (nth-value 1 (text-area (page-geometry (context)))))
             (finish-page ()
               (let ((page (make-instance 'page-layout :context (context)
                                                       :items (nreverse page-items)
                                                       :number (or reset (1+ number))
                                                       :strings strings)))
                 (setf number (page-number page) reset nil)
                 (dolist (item (page-items page))
                   (when (and (typep item 'marker-item) (eq (marker-kind item) :string-set))
                     (setf strings (cons (marker-value item)
                                         (remove (car (marker-value item)) strings
                                                 :key #'car :test #'string=)))))
                 (push page pages)
                 (setf page-items '() room nil))))
      (dolist (item items)
        (unless room (setf room (room-on-page)))
        (cond ((typep item 'marker-item)
               (case (marker-kind item)
                 (:page-name
                  (unless (eq (marker-value item) name)
                    (when (some (lambda (item) (not (typep item 'marker-item))) page-items)
                      (finish-page))
                    (setf name (marker-value item) room (room-on-page))))
                 (:counter-reset
                  (setf reset (cdr (marker-value item)))))
               (push item page-items))
              ((and (typep item 'space-item)
                    (notany (lambda (item) (typep item 'line-item)) page-items)))
              ((<= (item-height item) room)
               (push item page-items)
               (decf room (item-height item)))
              ((typep item 'space-item) (finish-page))
              (t (finish-page)
                 (setf room (room-on-page))
                 (push item page-items)
                 (decf room (item-height item)))))
      (when (some (lambda (item) (not (typep item 'marker-item))) page-items)
        (finish-page)))
    (nreverse pages)))
```

Replace `draw-item`, `draw-page` and `write-pages`:

```lisp
(defgeneric draw-item (item x y)
  (:documentation "Draw ITEM with its top left corner at X and Y on the current page.")
  (:method ((item space-item) x y)
    (declare (ignore x y)))
  (:method ((item marker-item) x y)
    (declare (ignore x y)))
  (:method ((item line-item) x y)
    (let ((line (item-line item)))
      (typeset::stroke (item-text-style item) 0 0)
      (setf (typeset::dx line) (item-width item))
      (typeset::do-layout line)
      (typeset::stroke line (+ x (item-x item)) y))))

(defun draw-page (page page-count root-style)
  "Draw PAGE as a new page of the current PDF document, one of
PAGE-COUNT pages, with margin boxes styled from ROOT-STYLE."
  (let ((geometry (page-geometry (page-context page))))
    (destructuring-bind (top right bottom left) (page-margins geometry)
      (declare (ignore right bottom))
      (pdf:with-page (:bounds (vector 0 0 (page-width geometry) (page-height geometry)))
        (let ((y (- (page-height geometry) top)))
          (dolist (item (page-items page))
            (draw-item item left y)
            (decf y (item-height item))))
        (draw-margin-boxes (page-context page) geometry root-style
                           :counter (lambda (name)
                                      (cond ((string= name "page") (page-number page))
                                            ((string= name "pages") page-count)
                                            (t 0)))
                           :string (lambda (name) (page-string page name)))))))

(defun write-pages (pages file root-style)
  "Write PAGES to FILE as a PDF, with margin boxes styled from ROOT-STYLE."
  (pdf:with-document ()
    (dolist (page pages)
      (draw-page page (length pages) root-style))
    (pdf:write-document file)))
```

And add `html-element` after `load-stylesheets`, and replace `typeset-html`:

```lisp
(defun html-element (document)
  "The html element of DOCUMENT, a Plump root."
  (or (find-if (lambda (child) (and (element-p child)
                                    (string-equal (plump:tag-name child) "html")))
               (plump:children document))
      document))

(defun typeset-html (html css file)
  "Typeset HTML, a string, styled with CSS, a list of strings of CSS or
of conses of a string and the pathname its url()s are relative to, into
FILE as a PDF.  Return the number of pages."
  (let* ((*stylesheets* (load-stylesheets css))
         (*font-faces* (document-font-faces *stylesheets*))
         (*page-rules* (document-page-rules *stylesheets*))
         (document (plump:parse html))
         (root-style (compute-style (html-element document) nil *stylesheets*))
         (blocks (document-blocks document))
         (pages (paginate (vertical-list blocks))))
    (write-pages pages file root-style)
    (length pages)))
```

In `cl-typesetting.asd`, add `(:file "generated")` to the components of `cl-typesetting/css` after `fonts`, and `(:file "paged")` after `flow`; and add `(:file "pages")` to the components of `cl-typesetting/tests`, after `fonts`.  In `tests/`, create `pages.lisp`:

```lisp
;;; Copyright (c) 2026 Your Name.  See license.txt for the details.

(in-package :typeset-tests)

(in-suite typesetting)

(defun page-geometry-for (css &rest context)
  "The geometry of a page with CONTEXT, an initarg list for a page
context, under the @page rules in CSS."
  (let* ((typeset-css::*stylesheets* (typeset-css::load-stylesheets (list css)))
         (typeset-css::*page-rules* (typeset-css::document-page-rules
                                     typeset-css::*stylesheets*)))
    (typeset-css::page-geometry (apply #'make-instance 'typeset-css::page-context context))))

(test page-sizes
  "@page's size takes names, lengths and orientations."
  (let ((geometry (page-geometry-for "@page { size: A5 }")))
    (is (= 420 (typeset-css::page-width geometry)))
    (is (= 595 (typeset-css::page-height geometry))))
  (let ((geometry (page-geometry-for "@page { size: A5 landscape }")))
    (is (= 595 (typeset-css::page-width geometry))))
  (let ((geometry (page-geometry-for "@page { size: 6in 9in }")))
    (is (= 432 (typeset-css::page-width geometry)))
    (is (= 648 (typeset-css::page-height geometry)))))

(test page-selectors
  "Named pages and :first, :left and :right choose the rules that apply,
the more specific winning."
  (let ((css "@page { margin: 10pt }
              @page :left { margin-left: 20pt }
              @page :first { margin-left: 30pt }
              @page front { margin-left: 40pt }"))
    (flet ((left-margin (&rest context)
             (fourth (typeset-css::page-margins (apply #'page-geometry-for css context)))))
      (is (= 10 (left-margin :side :right)))
      (is (= 20 (left-margin :side :left)))
      (is (= 30 (left-margin :side :left :first t)))
      (is (= 40 (left-margin :name :front :side :left))))))

(test margin-boxes
  "Margin boxes are read from inside @page rules, after declarations."
  (let* ((typeset-css::*stylesheets* (typeset-css::load-stylesheets
                                      (list "@page { margin: 1in; @top-center { content: \"x\" } }")))
         (typeset-css::*page-rules* (typeset-css::document-page-rules
                                     typeset-css::*stylesheets*)))
    (is (= 1 (length (typeset-css::margin-box-declarations
                      (make-instance 'typeset-css::page-context) "top-center"))))))

(test counter-styles
  "Counters can be written in each list style."
  (is (equal '("4" "iv" "IV" "d" "D")
             (mapcar (lambda (style) (typeset-css::format-counter 4 style))
                     '(:decimal :lower-roman :upper-roman :lower-alpha :upper-alpha)))))

(defun report-pages (html css)
  "The pages that HTML, styled with CSS, is paginated into."
  (let* ((typeset-css::*stylesheets* (typeset-css::load-stylesheets (list css)))
         (typeset-css::*font-faces* '())
         (typeset-css::*page-rules* (typeset-css::document-page-rules
                                     typeset-css::*stylesheets*)))
    (typeset-css::paginate
     (typeset-css::vertical-list (typeset-css::document-blocks (plump:parse html))))))

(test named-pages-and-page-numbers
  "A change of page name starts a new page, and counter-reset sets the
page number."
  (let ((pages (report-pages "<html><body><header>Title</header>
                              <main><h2>One</h2><p>Text</p></main></body></html>"
                             "header { display: block; page: front }
                              main { display: block; page: body; counter-reset: page 1 }")))
    (is (= 2 (length pages)))
    (is (equal '(1 1) (mapcar #'typeset-css::page-number pages)))
    (is (eq :body (typeset-css::page-name (typeset-css::page-context (second pages)))))))

(test named-strings
  "string-set sets a named string that the page reports."
  (let ((pages (report-pages "<html><body><h2>Focusing and Control</h2><p>Text</p></body></html>"
                             "h2 { string-set: chapter content(text) }")))
    (is (string= "Focusing and Control" (typeset-css::page-string (first pages) "chapter")))))

(test generated-content
  "::before content with a counter numbers the headings."
  (let* ((typeset-css::*stylesheets*
           (typeset-css::load-stylesheets
            (list "body { counter-reset: section }
                   h2::before { counter-increment: section; content: counter(section) \". \" }")))
         (blocks (remove-if #'consp (typeset-css::document-blocks
                                     (plump:parse "<html><body><h2>One</h2><h2>Two</h2></body></html>")))))
    (is (equal '("1. One" "2. Two")
               (mapcar (lambda (block)
                         (first (content-lines (typeset-css::block-content block) 1000)))
                       blocks)))))
```

Now give the report its pages.  The body of the report goes in a `main` element, which will be a named page of its own, and its recommendations become a numbered list.

##### In the File

In `report.html`, put `<main>` after the title page's `</header>`, and `</main>` before `</body>`, around every `section`:

```html
</header>

<main>

<section>
<h2>How the Effect Was Found</h2>
```

```html
</section>

</main>

</body>
```

And replace the last paragraph of the Recommendations section with a list:

```html
<section>
<h2>Recommendations</h2>

<p>The laboratory makes three recommendations.</p>

<ol>
<li>That work on the effect continue, and that it be given first call on the Citadel's power supply and on the time of its remaining staff.</li>
<li>That a second apparatus be built, both to guard against the loss of the first and to allow two lines of work to go forward at once.</li>
<li>That knowledge of the effect be kept within the Citadel until Major Ardmore has decided what use is to be made of it.</li>
</ol>
</section>
```

At the end of `report.css`, add the page rules, and the rules that name the pages, number the sections and set the running header:

```css
/* Pages */

@page {
  size: A5;
  margin: 54pt 48pt 60pt 48pt;

  @bottom-center {
    content: counter(page);
    font-size: 8.5pt;
  }
}

@page :right {
  margin-left: 54pt;
  margin-right: 42pt;

  @top-right {
    content: string(chapter);
    font-size: 8pt;
    font-style: italic;
  }
}

@page :left {
  margin-left: 42pt;
  margin-right: 54pt;

  @top-left {
    content: "The Ledbetter Effect";
    font-size: 8pt;
    font-style: italic;
  }
}

@page front {
  @top-left { content: none }
  @top-right { content: none }
  @bottom-center {
    content: counter(page, lower-roman);
  }
}

.title-page {
  page: front;
}

main {
  page: body;
  counter-reset: page 1 section;
}

h2 {
  string-set: chapter content(text);
}

h2::before {
  counter-increment: section;
  content: counter(section) ". ";
}

ol {
  margin: 0.5em 0;
  padding-left: 1.5em;
}

li {
  text-align: justify;
  margin-bottom: 0.3em;
}
```

The `@page front` rule clears the running headers on the title page, and numbers it in Roman numerals, and `main` resets the page counter to 1 where the body starts.  The page counter is the only counter that lives on pages rather than on elements, which is why `element-markers` looks for `counter-reset: page` and passes it on to `paginate`, instead of leaving it to `update-counters`.

##### In the REPL

```lisp
(load "build.lisp")

(build)
```

##### What You Should See

```lisp
* (load "build.lisp")
To load "cl-typesetting/css":
  Load 1 ASDF system:
    cl-typesetting/css
; Loading "cl-typesetting/css"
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
[package typeset-css]............
T

* (build)
5
```

##### On the Command Line

`pdftotext`'s `-f` and `-l` options choose the first and last pages to print, so these print the top and bottom of page 2:

```
$ pdftotext -layout -f 2 -l 2 report.pdf - | head -4
$ pdftotext -layout -f 2 -l 2 report.pdf - | tail -4
```

##### What You Should See

```
$ pdftotext -layout -f 2 -l 2 report.pdf - | head -4
The Ledbetter Effect

$ pdftotext -layout -f 2 -l 2 report.pdf - | tail -4


                                 1

```

The title page has a page of its own, since it's on a different named page from the body, and the body starts on page 2, numbered 1, with the running header of a verso, the report's title, at its top.  But that's a mistake that no book designer would make: a report's body, like a book's first chapter, should start on a recto.  You'll fix it in the next stage, with a page break that knows its left from its right.  Open the PDF, and look at the section numbers, the running headers on the rectos, each naming the first section that starts on its page, or else the section that runs onto it, and the numbered recommendations at the end.

##### In the REPL

```lisp
(asdf:test-system "cl-typesetting")
```

##### What You Should See

```lisp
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
 Did 56 checks.
    Pass: 56 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

#### Stage 7: Fragmentation, Footnotes, Floats and Columns

Your paginator breaks a page wherever the next line doesn't fit, and that's all it knows.  It will leave a heading alone at the foot of a page, with its section on the next; it will leave the first line of a paragraph alone at the foot of a page, an *orphan*, or its last line alone at the head of the next, a *widow*, both of which look like mistakes; and it can't start the body of the report on a recto, as you saw in Stage 6.  CSS Fragmentation Level 3 gives authors the properties to say what they want: `break-before` and `break-after` force a page break before or after an element, or to the next `left` or `right` page, or ask the typesetter to `avoid` one; `break-inside: avoid` asks it not to break inside an element at all; and `orphans` and `widows` set the fewest lines of a paragraph that may be left at the foot or the head of a page, which are 2 by default.

TeX does all of this with penalties, as it breaks lines: a break where a widow would be left costs a penalty of 150, for example, and a break after a heading can't be made at all.  Your paginator will do something simpler, which has the same effect for these rules.  Each line in the vertical list says whether the page may break after it, and when a line doesn't fit, `paginate` doesn't just start a new page with it; it looks back for the last line after which a break is allowed, and moves every line after that one to the next page too.

Three more things need to move on the page, rather than stay where they are in the text.

* A *footnote* is written where it's called, but set at the foot of the page that calls it, with a number in the text and the same number before the note.  CSS Generated Content for Paged Media describes footnotes as elements with `float: footnote`, whose call is the `::footnote-call` pseudo-element, and whose number is the `::footnote-marker`, both counting with the `footnote` counter.  A line with a footnote call only fits on a page if its footnote fits there too.
* A *float*, such as a figure or a table, goes to the top or the bottom of the page where it's mentioned, if there's room for it, and otherwise to the top of the next page, so that it doesn't leave a hole in the text.  CSS Page Floats, which is still an early draft, describes them with `float: top` and `float: bottom`.
* *Columns*, from CSS Multi-column Layout, set an element's text in several columns side by side, with `column-count` and `column-gap`.  Where the columns end, partway down a page, they should be *balanced*, so that they end at the same height, rather than filling the first column and leaving the last one short.

The report needs one more thing that isn't about pages at all: a table of figures set in a fixed-width font, with its spaces and line breaks kept as they are, which is what `white-space: pre` does.  cl-typesetting has a function for it, `verbatim`, which sets a string line for line, with spaces that a break never removes.

##### In the File

In `css/`, create `fragment.lisp`, with the new properties, and the classes that footnotes, floats and columns need:

```lisp
;;; Copyright (c) 2026 Your Name.  See license.txt for the details.

;;; Fragmentation: the properties that control where pages may break,
;;; following CSS Fragmentation Level 3; footnotes, following CSS
;;; Generated Content for Paged Media; page floats; and multiple
;;; columns, following CSS Multi-column Layout.

(in-package :typeset-css)

(add-property "break-before" "auto" nil
  (lambda (value style parent)
    (declare (ignore style parent))
    (keyword-value value '(:auto :avoid :page :left :right))))

(add-property "break-after" "auto" nil
  (lambda (value style parent)
    (declare (ignore style parent))
    (keyword-value value '(:auto :avoid :page :left :right))))

(add-property "break-inside" "auto" nil
  (lambda (value style parent)
    (declare (ignore style parent))
    (keyword-value value '(:auto :avoid))))

(dolist (name '("widows" "orphans"))
  (add-property name "2" t
    (lambda (value style parent)
      (declare (ignore style parent))
      (token-value (first (value-tokens value))))))

(add-property "float" "none" nil
  (lambda (value style parent)
    (declare (ignore style parent))
    (case (ident-value value)
      (:footnote :footnote)
      ((:top :block-start) :top)
      ((:bottom :block-end) :bottom)
      (t :none))))

(add-property "column-count" "auto" nil
  (lambda (value style parent)
    (declare (ignore style parent))
    (let ((token (first (value-tokens value))))
      (if (eq (token-type token) :number) (token-value token) 1))))

(add-property "column-gap" "normal" nil
  (lambda (value style parent)
    (declare (ignore parent))
    (if (eq (ident-value value) :normal)
        (style-value style "font-size")
        (single-length value (style-value style "font-size")))))

(add-property "white-space" "normal" t
  (lambda (value style parent)
    (declare (ignore style parent))
    (keyword-value value '(:normal :pre))))

(add-property "vertical-align" "baseline" nil
  (lambda (value style parent)
    (declare (ignore style parent))
    (keyword-value value '(:baseline :super :sub))))

(defun baseline-offset (style)
  "How far text with the computed STYLE is raised: up for super, down for sub."
  (case (style-value style "vertical-align")
    (:super (* 0.4 (style-value style "font-size")))
    (:sub (* -0.2 (style-value style "font-size")))
    (t 0)))

;;; Footnotes

(defclass footnote ()
  ((block :initarg :block :reader footnote-block
          :documentation "The block holding the footnote's text.")
   (items :initform nil :accessor footnote-items
          :documentation "The footnote's lines, once it has been broken into lines."))
  (:documentation "A footnote, which belongs at the foot of the page where it's called."))

(defclass footnote-anchor (typeset::box)
  ((footnote :initarg :footnote :reader anchor-footnote
             :documentation "The footnote called here."))
  (:documentation "An invisible box in a line, marking where a footnote is called."))

(defun footnote-height (footnote)
  "The height of FOOTNOTE's lines."
  (reduce #'+ (footnote-items footnote) :key #'item-height))

(defun line-footnotes (line)
  "The footnotes called in LINE, a text line."
  (loop for box in (typeset::boxes line)
        when (typep box 'footnote-anchor)
          collect (anchor-footnote box)))

;;; Floats and columns in the vertical list

(defclass float-item ()
  ((placement :initarg :placement :reader float-placement
              :documentation ":TOP or :BOTTOM of the page.")
   (items :initarg :items :reader float-items
          :documentation "The float's own vertical list."))
  (:documentation "A block that floats to the top or bottom of a page."))

(defclass columns-item ()
  ((count :initarg :count :reader columns-count
          :documentation "The number of columns.")
   (gap :initarg :gap :reader columns-gap
        :documentation "The space between the columns.")
   (width :initarg :width :reader columns-width
          :documentation "The width of each column.")
   (items :initarg :items :reader columns-items
          :documentation "The lines to set in the columns, in order."))
  (:documentation "Lines to set in several columns, balanced on the last page."))
```

`vertical-align: super` raises a footnote call above the baseline, by binding cl-typesetting's `*offset*`, which raises every box made while it's bound, as its `with-superscript` macro does.

The user agent's style sheet keeps every heading with the block after it, sets `pre` verbatim, and gives footnotes their calls and markers.  In `css/cascade.lisp`, replace `*user-agent-css*`:

```lisp
(defparameter *user-agent-css*
  "html, body, div, p, h1, h2, h3, h4, h5, h6, ul, ol, li, blockquote, pre,
   section, article, header, footer, nav, aside, figure, figcaption, table,
   dl, dt, dd, address, hr, main { display: block }
   li { display: list-item }
   head, script, style, title, meta, link { display: none }
   p { margin-top: 1em; margin-bottom: 1em }
   h1 { font-size: 2em; margin-top: 0.67em; margin-bottom: 0.67em; font-weight: bold }
   h2 { font-size: 1.5em; margin-top: 0.83em; margin-bottom: 0.83em; font-weight: bold }
   h3 { font-size: 1.17em; margin-top: 1em; margin-bottom: 1em; font-weight: bold }
   h4, h5, h6 { margin-top: 1.33em; margin-bottom: 1.33em; font-weight: bold }
   b, strong { font-weight: bold }
   i, em, cite, var, dfn { font-style: italic }
   code, kbd, samp, pre { font-family: monospace }
   blockquote, figure { margin-left: 40px; margin-right: 40px; margin-top: 1em; margin-bottom: 1em }
   ul, ol { margin-top: 1em; margin-bottom: 1em; padding-left: 40px;
            counter-reset: list-item }
   ul { list-style-type: disc }
   ol { list-style-type: decimal }
   h1, h2, h3, h4, h5, h6 { break-after: avoid }
   pre { white-space: pre }
   *::footnote-call { content: counter(footnote); vertical-align: super; font-size: 0.7em }
   *::footnote-marker { content: counter(footnote) '. ' }
   @page { size: A4; margin: 0.75in }"
  "The defaults that every document starts from, following the HTML
standard's rendering section, cut down to what this typesetter needs.")
```

In `css/syntax.lisp`, replace `*pseudo-elements*`, which now knows the two pseudo-elements of a footnote:

```lisp
(defparameter *pseudo-elements*
  '(("::before" . :before) ("::after" . :after) ("::marker" . :marker)
    ("::footnote-call" . :footnote-call) ("::footnote-marker" . :footnote-marker)
    (":before" . :before) (":after" . :after))
  "The pseudo-elements a selector may end in, and their keywords.")
```

In `css/paged.lisp`, replace `*page-sizes*`, which gets A6, a small enough page for the tests to fill:

```lisp
(defparameter *page-sizes*
  '((:a6 298 420) (:a5 420 595) (:a4 595 842) (:a3 842 1191) (:b5 499 709)
    (:letter 612 792) (:legal 612 1008))
  "The named page sizes, portrait, in points.")
```

A verbatim space is a `white-char-box` that isn't *trimmable*, and Knuth and Plass mustn't break a line at one, or throw one away at the start of a line.  In `knuth-plass.lisp`, replace `discardable-p` and `breakpoints`:

```lisp
(defun discardable-p (item)
  "True if ITEM disappears at the start of a line: spaces, except those
set verbatim, and unused hyphenation points."
  (or (and (typep item 'white-char-box) (trimmable-p item))
      (typep item 'hyphen-box)))

(defun breakpoints (items)
  "Return the legal breakpoints in ITEMS, a vector, in order."
  (loop for i from 0 below (length items)
        for item = (aref items i)
        for previous = (when (plusp i) (aref items (1- i)))
        when (eq item :eol)
          collect (make-breakpoint i i 0 most-negative-fixnum :forced)
        else when (and (discardable-p item) (typep item 'white-char-box) previous
                       (not (discardable-p previous)))
          collect (make-breakpoint i i 0 0 :glue)
        else when (typep item 'hyphen-box)
          collect (make-breakpoint i i (hyphen-width item) *hyphen-penalty* :hyphen)
        else when (and (explicit-hyphen-p item) (< (1+ i) (length items)))
          collect (make-breakpoint i (1+ i) 0 *explicit-hyphen-penalty* :hyphen)))
```

In `css/flow.lisp`, `add-text` sets `pre` text verbatim, `add-generated` and `add-inline` raise superscripts, and `add-inline` makes footnotes.  Replace all three:

```lisp
(defun add-text (string style)
  "Add STRING, the text of a text node, to the current content in the
computed STYLE.  With white-space: normal, every run of white space
collapses into one space, even across elements; with white-space: pre,
the text is set as it stands, line for line."
  (if (eq (style-value style "white-space") :pre)
      (typeset:verbatim (string-left-trim '(#\Newline) string))
      (let ((start 0) (length (length string)))
        (loop while (< start length)
              do (let ((space-start (position-if #'css-whitespace-p string :start start)))
                   (when (> (or space-start length) start)
                     (when *pending-space*
                       (typeset:put-string " ")
                       (setf *pending-space* nil))
                     (put-text (subseq string start (or space-start length)) style))
                   (if space-start
                       (progn (setf *pending-space* t)
                              (setf start (or (position-if-not #'css-whitespace-p string
                                                               :start space-start)
                                              length)))
                       (setf start length)))))))

(defun add-generated (node style pseudo-element)
  "Add the content of NODE's PSEUDO-ELEMENT, such as :BEFORE or :AFTER,
if its content property gives it any.  NODE has the computed STYLE."
  (let* ((pseudo-style (compute-style node style *stylesheets* pseudo-element))
         (content (style-value pseudo-style "content")))
    (when content
      (update-counters pseudo-style)
      (use-text-style (text-style-for pseudo-style))
      (let ((typeset::*offset* (+ typeset::*offset* (baseline-offset pseudo-style))))
        (call-with-hyphenation pseudo-style
                               (lambda ()
                                 (add-text (evaluate-content content node) pseudo-style))))
      (use-text-style (text-style-for style)))))

(defun add-inline (node style)
  "Add the text of NODE, an inline element or text node inside a
block, whose parent has the computed STYLE."
  (cond ((plump:text-node-p node)
         (call-with-hyphenation style (lambda () (add-text (plump:text node) style))))
        ((element-p node)
         (let ((own-style (compute-style node style *stylesheets*)))
           (cond ((eq (style-value own-style "display") :none))
                 ((eq (style-value own-style "float") :footnote)
                  (add-footnote node own-style)
                  (use-text-style (text-style-for style)))
                 (t
                  (update-counters own-style)
                  (use-text-style (text-style-for own-style))
                  (let ((typeset::*offset* (+ typeset::*offset* (baseline-offset own-style))))
                    (add-generated node own-style :before)
                    (loop for child across (plump:children node)
                          do (add-inline child own-style))
                    (add-generated node own-style :after))
                  (use-text-style (text-style-for style))))))))
```

Replace `collect-blocks` and `block-children`, whose blocks can now be floats, or hold columns:

```lisp
(defun collect-blocks (node style)
  "Return the list of blocks made from the children of NODE, a block
element with the computed STYLE.  Runs of inline children between block
children become anonymous blocks with NODE's style."
  (let ((blocks '()) (run '()))
    (flet ((end-run ()
             (when (inline-content-p run)
               (push (list (make-block style (reverse run))) blocks))
             (setf run '())))
      (loop for child across (plump:children node)
            do (if (element-p child)
                   (let ((child-style (compute-style child style *stylesheets*)))
                     (cond ((eq (style-value child-style "display") :none))
                           ((block-level-p child-style)
                            (end-run)
                            (push (if (member (style-value child-style "float") '(:top :bottom))
                                      (list (list :float child-style child
                                                  (block-children child child-style)))
                                      (block-children child child-style))
                                  blocks))
                           (t (push child run))))
                   (push child run)))
      (end-run))
    (reduce #'append (nreverse blocks))))

(defun block-children (node style)
  "Return the blocks that NODE, a block element with STYLE, makes: one
block of its own if it holds only inline content, or the blocks of its
children, between markers (:START STYLE NODE) and (:END STYLE NODE).
If it has more than one column, its children's blocks go inside a
marker (:COLUMNS STYLE NODE BLOCKS) instead."
  (update-counters style)
  (cond ((not (has-block-children-p node style))
         (list (make-block style (coerce (plump:children node) 'list) node)))
        ((> (style-value style "column-count") 1)
         (list (list :start style node)
               (list :columns style node (collect-blocks node style))
               (list :end style node)))
        (t
         (append (list (list :start style node))
                 (collect-blocks node style)
                 (list (list :end style node))))))
```

And add `add-footnote` and `make-footnote-block` at the end of the file:

```lisp
(defun add-footnote (node style)
  "Make NODE, an element with the computed STYLE whose float is
footnote, into a footnote: add its call to the current content, and an
anchor that ties the line holding the call to the footnote."
  (incf (gethash "footnote" *counters* 0))
  (add-generated node style :footnote-call)
  (let ((footnote (make-instance 'footnote
                                 :block (let ((typeset::*offset* 0))
                                          (make-footnote-block node style)))))
    (typeset::add-box (make-instance 'footnote-anchor :footnote footnote))))

(defun make-footnote-block (node style)
  "Make the block that holds the text of NODE, a footnote with the
computed STYLE, starting with its marker."
  (let ((content (make-instance 'typeset::text-content))
        (first-style (text-style-for style)))
    (typeset:with-text-content (content)
      (let ((*pending-space* nil))
        (use-text-style first-style)
        (add-generated node style :footnote-marker)
        (loop for child across (plump:children node)
              do (add-inline child style))
        (typeset:new-line)))
    (make-instance 'block-item :style style :content content
                               :first-text-style first-style :element node)))
```

A footnote's text is made into a block of its own, with `make-footnote-block`, the moment its call is set, and an invisible `footnote-anchor` box goes into the line beside the call, so that when the paragraph is broken into lines, the line that holds the call knows which footnotes it carries.  A float's blocks are wrapped in a `(:float style node blocks)` marker, and the blocks inside a multi-column element in a `(:columns style node blocks)` marker, so that `vertical-list` can make them into items of their own.

Most of this stage's work is in `css/pages.lisp`.  Each line now knows whether the page may break after it, and which footnotes it calls, and a marker can be a forced break; replace `line-item` and `marker-item`:

```lisp
(defclass line-item ()
  ((line :initarg :line :reader item-line
         :documentation "The cl-typesetting text line.")
   (x :initarg :x :reader item-x
      :documentation "How far the line starts from the left edge of the text area.")
   (width :initarg :width :reader item-width
          :documentation "The width the line is set to.")
   (text-style :initarg :text-style :reader item-text-style
               :documentation "The text style in effect where the line starts.")
   (break-after :initarg :break-after :initform :auto :accessor item-break-after
                :documentation ":AVOID if the page mustn't break after this line.")
   (footnotes :initarg :footnotes :initform '() :reader item-footnotes
              :documentation "The footnotes called in this line."))
  (:documentation "One line of text in the vertical list."))

(defclass marker-item ()
  ((kind :initarg :kind :reader marker-kind
         :documentation "What the marker records: :PAGE-NAME, :STRING-SET, :COUNTER-RESET or :BREAK.")
   (value :initarg :value :reader marker-value
          :documentation "The page name, the (NAME . STRING) of a named string,
or the (NAME . VALUE) of a counter, or the kind of break, :PAGE, :LEFT or :RIGHT."))
  (:documentation "Something that happens at a point in the vertical list, without taking up space."))
```

Replace `block-line-items`:

```lisp
(defun block-line-items (block x width)
  "Return the line items for BLOCK, set WIDTH points wide, starting X
points from the left of the text area.  Lines that would leave fewer
than orphans lines at the foot of a page, or fewer than widows lines at
the head of the next, may not be broken after, nor may any line of a
block whose break-inside is avoid."
  (let* ((style (block-style block))
         (typeset::*default-h-align* (alignment-keyword style))
         (text-style (block-first-text-style block))
         (lines (break-lines block width))
         (count (length lines)))
    (setf (typeset::h-align text-style) typeset::*default-h-align*)
    (loop for line in lines
          for i from 1
          collect (make-instance 'line-item
                                 :line line :x x :width width :text-style text-style
                                 :footnotes (line-footnotes line)
                                 :break-after (if (and (< i count)
                                                       (or (< i (style-value style "orphans"))
                                                           (< (- count i) (style-value style "widows"))
                                                           (eq (style-value style "break-inside") :avoid)))
                                                  :avoid
                                                  :auto))
          do (setf text-style (last-text-style (typeset::boxes line) text-style)))))
```

Add `break-marker` after `page-text-width`, replace `element-markers`, and add `avoid-break-after-last-line` and `layout-footnotes` after it; then replace `vertical-list`:

```lisp
(defun break-marker (value)
  "A marker for a forced break before the next content, if VALUE, a
break-before or break-after value, forces one."
  (when (member value '(:page :left :right))
    (list (make-instance 'marker-item :kind :break :value value))))

(defun element-markers (style node)
  "The markers for the start of an element with the computed STYLE, in
order: its page name, a forced break before it if it has one, the
named strings it sets, and a reset of the page counter if it has one.
The page counter is reset after the break, on the element's own page."
  (append (list (make-instance 'marker-item :kind :page-name :value (style-value style "page")))
          (break-marker (style-value style "break-before"))
          (mapcar (lambda (string-set)
                    (make-instance 'marker-item :kind :string-set :value string-set))
                  (when node (string-set-values style node)))
          (loop for (name . value) in (style-value style "counter-reset")
                when (string= name "page")
                  collect (make-instance 'marker-item :kind :counter-reset
                                                      :value (cons name value)))))

(defun avoid-break-after-last-line (items)
  "Make the last line among ITEMS, a vertical list in reverse order,
one that the page mustn't break after."
  (let ((line (find-if (lambda (item) (typep item 'line-item)) items)))
    (when line
      (setf (item-break-after line) :avoid))))

(defun layout-footnotes (item width)
  "Break the footnotes called in ITEM, a line item, into lines WIDTH points wide."
  (when (typep item 'line-item)
    (dolist (footnote (item-footnotes item))
      (setf (footnote-items footnote)
            (block-line-items (footnote-block footnote) 0 width)))))

(defun vertical-list (blocks &optional width)
  "Return the vertical list for BLOCKS: line items, with space items
for the margins between blocks, marker items where page names change,
named strings are set, the page counter is reset and pages must break,
float items for floats and columns items for multi-column elements.
Adjoining vertical margins collapse into the largest of them.  WIDTH is
the width to set the blocks in, or NIL for the width of their page."
  (let ((items '()) (margin 0) (left 0) (right 0) (indents '()))
    (flet ((side (style name)
             (+ (style-value style (format nil "margin-~A" name))
                (style-value style (format nil "padding-~A" name))))
           (flush-margin ()
             (when (plusp margin)
               (push (make-instance 'space-item :dy margin) items))
             (setf margin 0))
           (area-width (style)
             (or width (page-text-width (style-value style "page")))))
      (dolist (block blocks)
        (if (consp block)
            (destructuring-bind (marker style node &optional sub-blocks) block
              (ecase marker
                (:start
                 (dolist (item (element-markers style node))
                   (push item items))
                 (setf margin (max margin (style-value style "margin-top")))
                 (push (list left right) indents)
                 (incf left (side style "left"))
                 (incf right (side style "right")))
                (:end
                 (destructuring-bind (old-left old-right) (pop indents)
                   (setf left old-left right old-right))
                 (setf margin (max margin (style-value style "margin-bottom")))
                 (dolist (item (break-marker (style-value style "break-after")))
                   (push item items)))
                (:float
                 (push (make-instance 'float-item
                                      :placement (style-value style "float")
                                      :items (vertical-list sub-blocks (area-width style)))
                       items))
                (:columns
                 (let* ((count (style-value style "column-count"))
                        (gap (style-value style "column-gap"))
                        (column-width (/ (- (area-width style) left right (* gap (1- count))) count)))
                   (flush-margin)
                   (push (make-instance 'columns-item
                                        :count count :gap gap :width column-width
                                        :items (remove-if-not (lambda (item) (typep item 'line-item))
                                                              (vertical-list sub-blocks column-width)))
                         items)))))
            (let* ((style (block-style block))
                   (x (+ left (side style "left")))
                   (line-width (- (area-width style) x right (side style "right"))))
              (dolist (item (element-markers style (block-element block)))
                (push item items))
              (when (eq (style-value style "break-before") :avoid)
                (avoid-break-after-last-line items))
              (setf margin (max margin (style-value style "margin-top")))
              (flush-margin)
              (dolist (item (block-line-items block x line-width))
                (layout-footnotes item (area-width style))
                (push item items))
              (when (eq (style-value style "break-after") :avoid)
                (avoid-break-after-last-line items))
              (setf margin (max margin (style-value style "margin-bottom")))
              (dolist (item (break-marker (style-value style "break-after")))
                (push item items)))))
      (nreverse items))))
```

Replace `page-layout`, which holds the page's floats too, and add these after `page-string`, for the floats, footnotes and columns on a page:

```lisp
(defclass page-layout ()
  ((context :initarg :context :reader page-context
            :documentation "The page's name, side and whether it's the first page.")
   (items :initarg :items :initform '() :accessor page-items
          :documentation "The items in the page's body, in order from the top.")
   (top-floats :initarg :top-floats :initform '() :accessor page-top-floats
               :documentation "The floats at the top of the page.")
   (bottom-floats :initarg :bottom-floats :initform '() :accessor page-bottom-floats
                  :documentation "The floats at the bottom of the page, above its footnotes.")
   (number :initarg :number :accessor page-number
           :documentation "The value of the page counter on this page.")
   (strings :initarg :strings :accessor page-strings
            :documentation "The value of each named string at the start of the page,
as a list of (NAME . STRING)."))
  (:documentation "One page of the document, before it's drawn."))

(defparameter *float-gap* 12
  "The space between a float and the body of the page.")

(defparameter *footnote-gap* 12
  "The space above the footnotes, which holds the rule that separates them from the body.")

(defclass placed-columns ()
  ((columns :initarg :columns :reader placed-columns
            :documentation "The lines of each column, as a list of lists.")
   (width :initarg :width :reader placed-width
          :documentation "The width of each column.")
   (gap :initarg :gap :reader placed-gap
        :documentation "The space between columns.")
   (height :initarg :height :reader placed-height
           :documentation "The height of the columns on the page."))
  (:documentation "The part of a columns item set on one page."))

(defmethod item-height ((item placed-columns))
  (placed-height item))

(defun page-footnotes (items)
  "The footnotes called in the lines among ITEMS, in order."
  (loop for item in items
        when (typep item 'line-item)
          append (item-footnotes item)
        when (typep item 'placed-columns)
          append (loop for column in (placed-columns item)
                       append (loop for line in column append (item-footnotes line)))))

(defun footnotes-height (footnotes)
  "The height that FOOTNOTES take at the foot of a page."
  (if footnotes
      (+ *footnote-gap* (reduce #'+ footnotes :key #'footnote-height))
      0))

(defun fill-columns (lines count height)
  "Fill up to COUNT columns HEIGHT points tall with LINES, in order.
Return the columns, as a list of lists of lines, and the lines left over."
  (let ((columns '()))
    (loop repeat count
          while lines
          do (let ((column '()) (used 0))
               (loop while (and lines (<= (+ used (item-height (first lines))) height))
                     do (incf used (item-height (first lines)))
                        (push (pop lines) column))
               (push (nreverse column) columns)))
    (values (nreverse columns) lines)))

(defun balanced-height (lines count)
  "The least height in which COUNT columns hold all of LINES."
  (let ((low (/ (reduce #'+ lines :key #'item-height) count))
        (high (reduce #'+ lines :key #'item-height)))
    (loop repeat 20
          do (let ((middle (/ (+ low high) 2)))
               (if (nth-value 1 (fill-columns lines count middle))
                   (setf low middle)
                   (setf high middle))))
    high))

(defmethod item-height ((item float-item))
  (+ *float-gap* (reduce #'+ (float-items item) :key #'item-height)))
```

Replace `paginate`:

```lisp
(defun paginate (items)
  "Stack ITEMS onto pages.  A page breaks where a line doesn't fit, at
the last place before it where breaking is allowed, and where a forced
break or a change of page name requires it, with a blank page if a
break to a left or right page needs one.  Floats go to the top or
bottom of the page they appear on if they fit, or of the next page.
Footnotes go at the foot of the page that calls them, and columns are
balanced when they end.  Return the pages."
  (let ((pages '()) (queue items) (pending-floats '())
        (page-items '()) (top '()) (bottom '())
        (name :auto) (strings '()) (number 0) (reset nil) (blank nil))
    (labels ((context ()
               (make-instance 'page-context :name name
                                            :side (if (evenp (length pages)) :right :left)
                                            :first (null pages)
                                            :blank blank))
             (body-content-p ()
               (some (lambda (item) (not (typep item 'marker-item))) page-items))
             (room-left ()
               (- (nth-value 1 (text-area (page-geometry (context))))
                  (reduce #'+ page-items :key #'item-height)
                  (reduce #'+ top :key #'item-height)
                  (reduce #'+ bottom :key #'item-height)
                  (footnotes-height (page-footnotes page-items))))
             (finish-page ()
               (let ((page (make-instance 'page-layout
                                          :context (context)
                                          :items (reverse page-items)
                                          :top-floats (reverse top)
                                          :bottom-floats (reverse bottom)
                                          :number (or reset (1+ number))
                                          :strings strings)))
                 (setf number (page-number page) reset nil blank nil)
                 (dolist (item (page-items page))
                   (when (and (typep item 'marker-item) (eq (marker-kind item) :string-set))
                     (setf strings (cons (marker-value item)
                                         (remove (car (marker-value item)) strings
                                                 :key #'car :test #'string=)))))
                 (push page pages)
                 (setf page-items '() top '() bottom '())
                 (place-pending-floats)))
             (place-pending-floats ()
               (loop while (and pending-floats
                                (<= (item-height (first pending-floats)) (room-left)))
                     do (place-float (pop pending-floats))))
             (place-float (item)
               (if (eq (float-placement item) :top)
                   (push item top)
                   (push item bottom)))
             (forced-break (side)
               (when (body-content-p)
                 (finish-page))
               (let ((next-side (if (evenp (length pages)) :right :left)))
                 (when (and (member side '(:left :right)) (not (eq side next-side)))
                   (setf blank t)
                   (finish-page))))
             (break-before-line (line &aux moved)
               ;; Move the lines after the last allowed break back onto
               ;; the queue, ahead of LINE, unless that would leave the
               ;; page without a line.
               (let* ((lines (remove-if-not (lambda (item) (typep item 'line-item)) page-items))
                      (allowed (position :auto lines :key #'item-break-after)))
                 (when (and allowed (plusp allowed))
                   (let ((keep-from (position (nth allowed lines) page-items)))
                     (setf moved (reverse (subseq page-items 0 keep-from))
                           page-items (subseq page-items keep-from))))
                 (finish-page)
                 (setf queue (append moved (list line) queue))))
             (place-columns (item)
               (let* ((lines (columns-items item))
                      (count (columns-count item))
                      (room (room-left))
                      (height (balanced-height lines count)))
                 (if (<= height room)
                     (push (make-instance 'placed-columns
                                          :columns (fill-columns lines count height)
                                          :width (columns-width item) :gap (columns-gap item)
                                          :height height)
                           page-items)
                     (multiple-value-bind (columns left-over) (fill-columns lines count room)
                       (if (null (first columns))
                           (progn (finish-page) (push item queue))
                           (progn
                             (push (make-instance 'placed-columns
                                                  :columns columns :width (columns-width item)
                                                  :gap (columns-gap item) :height room)
                                   page-items)
                             (finish-page)
                             (when left-over
                               (push (make-instance 'columns-item
                                                    :count count :gap (columns-gap item)
                                                    :width (columns-width item) :items left-over)
                                     queue)))))))))
      (loop while queue
            do (let ((item (pop queue)))
                 (etypecase item
                   (marker-item
                    (case (marker-kind item)
                      (:page-name
                       (unless (eq (marker-value item) name)
                         (when (body-content-p) (finish-page))
                         (setf name (marker-value item))))
                      (:break (forced-break (marker-value item)))
                      (:counter-reset (setf reset (cdr (marker-value item)))))
                    (unless (eq (marker-kind item) :break)
                      (push item page-items)))
                   (float-item
                    (if (and (null pending-floats) (<= (item-height item) (room-left)))
                        (place-float item)
                        (setf pending-floats (append pending-floats (list item)))))
                   (space-item
                    (cond ((notany (lambda (item) (typep item 'line-item)) page-items))
                          ((<= (item-height item) (room-left)) (push item page-items))
                          (t (finish-page))))
                   (columns-item (place-columns item))
                   (line-item
                    (let ((need (+ (item-height item)
                                   (- (footnotes-height (append (page-footnotes page-items)
                                                                (item-footnotes item)))
                                      (footnotes-height (page-footnotes page-items))))))
                      (cond ((<= need (room-left)) (push item page-items))
                            ((notany (lambda (item) (typep item 'line-item)) page-items)
                             (push item page-items))
                            (t (break-before-line item))))))))
      (loop while pending-floats
            do (finish-page))
      (when (or (body-content-p) top bottom)
        (finish-page)))
    (nreverse pages)))
```

And replace `draw-item`, add `draw-items` and `draw-footnote-rule` after it, and replace `draw-page`:

```lisp
(defgeneric draw-item (item x y)
  (:documentation "Draw ITEM with its top left corner at X and Y on the current page.")
  (:method ((item space-item) x y)
    (declare (ignore x y)))
  (:method ((item marker-item) x y)
    (declare (ignore x y)))
  (:method ((item line-item) x y)
    (let ((line (item-line item)))
      (typeset::stroke (item-text-style item) 0 0)
      (setf (typeset::dx line) (item-width item))
      (typeset::do-layout line)
      (typeset::stroke line (+ x (item-x item)) y)))
  (:method ((item float-item) x y)
    (draw-items (float-items item) x (if (eq (float-placement item) :top) y (- y *float-gap*))))
  (:method ((item placed-columns) x y)
    (loop for column in (placed-columns item)
          for column-x from x by (+ (placed-width item) (placed-gap item))
          do (draw-items column column-x y))))

(defun draw-items (items x y)
  "Draw ITEMS one below another, the first with its top left corner at X and Y."
  (dolist (item items)
    (draw-item item x y)
    (decf y (item-height item))))

(defun draw-footnote-rule (x y width)
  "Draw the rule that separates the footnotes from the body, at X and Y."
  (pdf:with-saved-state
    (pdf:set-line-width 0.4)
    (pdf:move-to x y)
    (pdf:line-to (+ x (/ width 3)) y)
    (pdf:stroke)))

(defun draw-page (page page-count root-style)
  "Draw PAGE as a new page of the current PDF document, one of
PAGE-COUNT pages, with margin boxes styled from ROOT-STYLE: its top
floats, its body, its bottom floats and its footnotes."
  (let ((geometry (page-geometry (page-context page))))
    (destructuring-bind (top right bottom left) (page-margins geometry)
      (declare (ignore right))
      (pdf:with-page (:bounds (vector 0 0 (page-width geometry) (page-height geometry)))
        (let ((y (- (page-height geometry) top)))
          (dolist (item (page-top-floats page))
            (draw-item item left y)
            (decf y (item-height item)))
          (draw-items (page-items page) left y))
        (let* ((footnotes (page-footnotes (page-items page)))
               (footnote-items (loop for footnote in footnotes append (footnote-items footnote)))
               (y (+ bottom (footnotes-height footnotes))))
          (dolist (item (page-bottom-floats page))
            (draw-item item left (+ y (item-height item)))
            (incf y (item-height item)))
          (when footnotes
            (let ((rule-y (+ bottom (reduce #'+ footnote-items :key #'item-height)
                             (/ *footnote-gap* 2))))
              (draw-footnote-rule left rule-y (text-area geometry))
              (draw-items footnote-items left (- rule-y (/ *footnote-gap* 2))))))
        (draw-margin-boxes (page-context page) geometry root-style
                           :counter (lambda (name)
                                      (cond ((string= name "page") (page-number page))
                                            ((string= name "pages") page-count)
                                            (t 0)))
                           :string (lambda (name) (page-string page name)))))))
```

`block-line-items` marks every line after which the page mustn't break: the first `orphans` minus one lines of a paragraph, its last `widows` lines but one, and every line of a block whose `break-inside` is `avoid`.  `vertical-list` adds a `:break` marker for every forced break, and marks the last line before a block whose `break-before` is `avoid`, or of a block whose `break-after` is `avoid`, such as a heading.

`paginate` now works through a *queue* of items rather than a list, since `break-before-line` puts the lines it takes off a page back at the front of the queue.  `room-left` is what's left of the page after its body, its floats and the footnotes its lines call.  A float that doesn't fit waits in `pending-floats`, and goes to the next page that has room for it, before anything else on that page.  A forced break to a `left` or `right` page that's on the wrong side adds a page with nothing on it, whose context says it's *blank*, so that `@page :blank` can clear its running headers and page number.  Columns are balanced by `balanced-height`, which finds the least height in which the columns hold all their lines with a binary search: twenty halvings of the gap between the height of one column and the height of all of them, more than enough to find it to a fraction of a point.

In `cl-typesetting.asd`, add `(:file "fragment")` to the components of `cl-typesetting/css`, after `generated`, and `(:file "fragment")` to those of `cl-typesetting/tests`, after `pages`.  In `tests/`, create `fragment.lisp`:

```lisp
;;; Copyright (c) 2026 Your Name.  See license.txt for the details.

(in-package :typeset-tests)

(in-suite typesetting)

(defun lorem (sentences)
  "A paragraph of SENTENCES sentences of filler text."
  (format nil "~{~A~^ ~}"
          (make-list sentences :initial-element
                     "The field was measured again at every distance the laboratory could reach.")))

(defun page-lines (page)
  "The text of the lines in PAGE's body."
  (loop for item in (typeset-css::page-items page)
        when (typep item 'typeset-css::line-item)
          collect (line-string (typeset-css::item-line item))))

(test widows-and-orphans
  "The first and last lines of a paragraph can't be split from their neighbours."
  (let* ((typeset-css::*stylesheets* (typeset-css::load-stylesheets '()))
         (typeset-css::*page-rules* (typeset-css::document-page-rules
                                     typeset-css::*stylesheets*))
         (block (find-if-not #'consp
                             (typeset-css::document-blocks
                              (plump:parse (format nil "<html><body><p>~A</p></body></html>"
                                                   (lorem 12))))))
         (items (typeset-css::block-line-items block 0 300)))
    (is (< 4 (length items)))
    (is (equal '(:avoid :auto)
               (mapcar #'typeset-css::item-break-after (subseq items 0 2))))
    (is (eq :avoid (typeset-css::item-break-after (car (last items 2)))))))

(test forced-breaks
  "break-before: right starts a right-hand page, leaving a blank page if it must."
  (let ((pages (report-pages "<html><body><p>One</p><p class='r'>Two</p></body></html>"
                             "p.r { break-before: right }")))
    (is (= 3 (length pages)))
    (is (typeset-css::page-blank-p (typeset-css::page-context (second pages))))
    (is (equal '("Two") (page-lines (third pages))))))

(test headings-stay-with-what-follows
  "A heading never ends a page."
  (let ((pages (report-pages (format nil "<html><body><p>~A</p><h2>Heading</h2><p>~A</p></body></html>"
                                     (lorem 41) (lorem 6))
                             "@page { size: A6; margin: 36pt }")))
    (is (< 1 (length pages)))
    (dolist (page pages)
      (is (string/= "Heading" (car (last (page-lines page))))))))

(test footnotes
  "A footnote leaves its call in the text and its body at the foot of the page."
  (let* ((pages (report-pages "<html><body><p>Text<span class='fn'>A note.</span> more.</p></body></html>"
                              ".fn { float: footnote }"))
         (footnotes (typeset-css::page-footnotes (typeset-css::page-items (first pages)))))
    (is (equal '("Text1 more.") (page-lines (first pages))))
    (is (= 1 (length footnotes)))
    (is (equal '("1. A note.")
               (mapcar (lambda (item) (line-string (typeset-css::item-line item)))
                       (typeset-css::footnote-items (first footnotes)))))))

(test top-floats
  "A float goes to the top of the page."
  (let ((pages (report-pages "<html><body><p>Before</p><div class='f'>Floated</div><p>After</p></body></html>"
                             ".f { float: top; display: block }")))
    (is (= 1 (length pages)))
    (is (= 1 (length (typeset-css::page-top-floats (first pages)))))))

(test balanced-columns
  "Columns that end on a page are balanced."
  (let* ((pages (report-pages (format nil "<html><body><div class='c'>~{<p>~A</p>~}</div></body></html>"
                                      (make-list 6 :initial-element "Term.  A definition."))
                              ".c { column-count: 2 } p { margin: 0 }"))
         (columns (find-if (lambda (item) (typep item 'typeset-css::placed-columns))
                           (typeset-css::page-items (first pages)))))
    (is (equal '(3 3) (mapcar #'length (typeset-css::placed-columns columns))))))

(test preformatted-text
  "white-space: pre keeps the spaces and line breaks of the text."
  (let ((pages (report-pages (format nil "<html><body><pre>~%  a  b~%c</pre></body></html>") "")))
    (is (equal '(" a b" "c") (page-lines (first pages))))
    (let ((first-line (find-if (lambda (item) (typep item 'typeset-css::line-item))
                               (typeset-css::page-items (first pages)))))
      (is (typep (find-if (lambda (box) (typep box 'typeset::box))
                          (typeset::boxes (typeset-css::item-line first-line)))
                 'typeset::white-char-box)))))
```

`headings-stay-with-what-follows` fills just over a page of A6 with a paragraph, and then a heading and another paragraph, and checks that no page ends with the heading, wherever the break falls.

Now use all of it in the report.  The report gets two footnotes, a table of measurements that floats to the top of its page, and a glossary of the terms it uses, in two columns.

##### In the File

In `report.html`, add a footnote to the last paragraph of the first section:

```html
<p>Dr. Ledbetter's first notes describe the reading as a disturbance of the field, and nothing more.  He was careful not to call it anything else until he could produce it on purpose.  That took eleven days, most of which were spent rebuilding the apparatus to the state it had been in when the reading was first taken, since nobody had written down every change that had been made to it in the week before.<span class="footnote">Dr. Ledbetter's notebook for those eleven days survives, and is the source of most of what this section says about them.</span>  The lesson was not lost on the laboratory: every change to the apparatus has been recorded since, however small it seemed at the time.</p>
```

In the Measurements section, replace the first paragraph, which gets a footnote too, and add the table after it:

```html
<p>The measurements in this section were all made with the present apparatus, at the laboratory's standard distance, with the coils held at their working temperature.  Each figure is the mean of at least ten runs, and none of the runs differed from the mean by more than the instruments could resolve.<span class="footnote">The instruments resolve the strength of the field to about one part in two hundred, and distances to a quarter of an inch.</span>  Table 1 gives the figures for the focused field.</p>

<figure class="table">
<pre>
Distance (ft)   Power 50%   Power 100%
      5            0.48        0.97
     10            0.46        0.93
     20            0.43        0.87
     40            0.37        0.75
</pre>
<figcaption>Table 1.  Strength of the focused field, relative to its strength at the apparatus.</figcaption>
</figure>
```

And add the glossary as the last section, after Recommendations:

```html
<section>
<h2>Terms Used in This Report</h2>

<div class="glossary">

<p><b>Apparatus.</b>  The coils, circuits and power supply that produce the effect, taken together.</p>
<p><b>Attracting form.</b>  The form of the field that draws a responsive material toward the apparatus.</p>
<p><b>Band of zero field.</b>  The narrow range of settings between the two forms, at which no field is produced.</p>
<p><b>Driving circuits.</b>  The two circuits whose relative phase sets the form of the field.</p>
<p><b>Focused field.</b>  A field shaped by the arrangement of the coils to be strong along one line.</p>
<p><b>Repelling form.</b>  The form of the field that drives a responsive material away from the apparatus.</p>
<p><b>Responsive material.</b>  A material that the field acts on at a given setting.</p>
<p><b>Setting.</b>  The phase, power and coil arrangement that together decide what the field does.</p>
<p><b>Standard distance.</b>  The distance from the apparatus at which the laboratory makes its measurements.</p>
</div>
</section>
```

In `report.css`, add an `@font-face` rule for the table's font, after the rule for DejaVu Sans:

```css
@font-face {
  font-family: "DejaVu Sans Mono";
  src: url("fonts/DejaVuSansMono.ttf");
}
```

And add these rules at the end:

```css
/* Breaks, footnotes, floats and columns */

main {
  break-before: right;
}

@page :blank {
  @top-left { content: none }
  @top-right { content: none }
  @bottom-center { content: none }
}

.footnote {
  float: footnote;
  font-size: 8pt;
  line-height: 1.25;
  text-indent: 0;
}

figure.table {
  float: top;
  margin: 0;
}

pre {
  font-family: "DejaVu Sans Mono", monospace;
  font-size: 8pt;
  margin: 0 0 0 4em;
}

figcaption {
  font-size: 8pt;
  font-style: italic;
  text-align: center;
  text-indent: 0;
  margin-top: 0.5em;
}

.glossary {
  column-count: 2;
  column-gap: 12pt;
}

.glossary p {
  text-align: left;
  text-indent: 0;
  margin-bottom: 0.4em;
  font-size: 8.5pt;
}
```

Copy `DejaVuSansMono.ttf` from the DejaVu release into `~/ledbetter/fonts/` too.

##### In the REPL

```lisp
(load "build.lisp")

(build)
```

##### What You Should See

```lisp
* (load "build.lisp")
To load "cl-typesetting/css":
  Load 1 ASDF system:
    cl-typesetting/css
; Loading "cl-typesetting/css"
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
[package typeset-css]..............
T

* (build)
7
```

##### On the Command Line

`pdfinfo`, from poppler-utils, prints what a PDF says about itself, including how many pages it has:

```
$ pdfinfo report.pdf | grep Pages
$ pdftotext -layout -f 3 -l 3 report.pdf - | tail -8
```

##### What You Should See

```
$ pdfinfo report.pdf | grep Pages
Pages:           7

$ pdftotext -layout -f 3 -l 3 report.pdf - | tail -8

1. Dr. Ledbetter's notebook for those eleven days survives, and is the source of
most of what this section says about them.



                                       1

```

The report has seven pages now.  Page 2 is blank, with no running header and no number, so that the body starts on page 3, a recto, numbered 1, with the first footnote at its foot, below a short rule.  Open the PDF, and find the table, at the top of the page where the Measurements section starts, above its heading, and the second footnote at the foot of the same page.

Then look at the last two pages, and you'll find the first flaw that this Project leaves for you to fix.  The glossary starts near the foot of page 6, in two columns, and fills them, but its last line, "laboratory makes its measurements.", doesn't fit, and goes to page 7 on its own.  Columns that cross a page are filled, not balanced, since only the part that ends a multi-column element is balanced, and nothing keeps widows out of a column, since `fill-columns` knows nothing about `break-after`.  Making columns respect widows and orphans, as the body does, is on the list of improvements in Example Implementation 3.2.3; until then, a glossary this long is better off in one column, or on a page of its own.

##### In the REPL

```lisp
(asdf:test-system "cl-typesetting")
```

##### What You Should See

```lisp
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
 Did 76 checks.
    Pass: 76 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

#### Stage 8: Contents, Indexes, Citations and Bibliographies

A book refers to itself.  Its contents page gives the page of every chapter, a cross-reference says "see page 42", and its index gives the pages where each term appears.  None of these can be set until the pages they point to are known, and the pages can't be known until everything before them is set, including the contents page itself, whose length depends on how many chapters there are.  TeX's answer, and cl-typesetting's, is to typeset the document more than once.  The first pass writes down where everything landed; the next pass uses those pages, which may move things, since "42" is wider than "?"; and the passes go on until nothing moves.  cl-typesetting already does this for documents written with its macros: `with-document` typesets its body again, up to `*max-number-of-passes*` times, which is 2 by default, while any of the reference points of `references.lisp` are undefined or have changed, and you'll do the same for documents written in HTML.

CSS Generated Content for Paged Media gives you the CSS for it.  `target-counter(attr(href), page)` is the page number of the element that a link points to, and `target-text()` is its text, so a contents page is a list of links to the headings, with `a::after { content: target-counter(attr(href), page) }`.  `leader(".")` fills the space between the title and the page number with dots, as every contents page has done since long before computers.

Some parts of a book are made from the rest of it, rather than written: the contents page, from the headings; the bibliography, from the works the text cites; and the index, from the terms marked for it.  A browser can't make these, which is why HTML has no elements for them, but your typesetter can.  Before it lays out the document, it will fill each empty element with the class `toc`, `bibliography` or `index` with what belongs there, as ordinary HTML elements, which the cascade then styles like any others.

##### In the File

The page of every element with an `id` has to be found when the pages are made.  A block element with an `id` starts where its block starts, so the vertical list gets a marker for it; an inline element, such as a term marked for the index, can start anywhere in a line, so it leaves an invisible box in the line, an `id-anchor`, just as a footnote call does.

In `css/`, create `references.lisp`, with the anchors, leaders, and the functions that build the contents page, the citations and bibliography, and the index:

```lisp
;;; Copyright (c) 2026 Your Name.  See license.txt for the details.

;;; References between parts of a document: anchors, and the page each
;;; falls on, for target-counter() and target-text(); leaders; and the
;;; parts of a book that are made from the rest of it: the table of
;;; contents, citations and the bibliography, and the index.

(in-package :typeset-css)

;;; Anchors

(defclass id-anchor (typeset::box)
  ((id :initarg :id :reader anchor-id
       :documentation "The id of the element that starts here."))
  (:documentation "An invisible box in a line, where an inline element with an id starts."))

(defun line-anchors (line)
  "The ids of the inline elements that start in LINE, a text line."
  (loop for box in (typeset::boxes line)
        when (typep box 'id-anchor)
          collect (anchor-id box)))

(defun item-anchors (item)
  "The ids anchored in ITEM, an item on a page."
  (typecase item
    (marker-item (when (eq (marker-kind item) :anchor) (list (marker-value item))))
    (line-item (line-anchors (item-line item)))
    (placed-columns (loop for column in (placed-columns item)
                          append (loop for line in column append (item-anchors line))))
    (float-item (loop for float-line in (float-items item) append (item-anchors float-line)))))

(defun anchor-pages (pages)
  "Return a hash table of the page number of every anchor on PAGES, by id."
  (let ((table (make-hash-table :test 'equal)))
    (dolist (page pages table)
      (dolist (item (append (page-top-floats page) (page-items page) (page-bottom-floats page)))
        (dolist (id (item-anchors item))
          (setf (gethash id table) (page-number page)))))))

;;; Leaders

(defparameter *leader-expansibility* (* 1000 typeset::+huge-number+)
  "How much more a leader stretches than the glue that aligns a line,
so that it fills the space and pushes what follows it to the end of the line.")

(defun add-leader (pattern)
  "Add a leader of PATTERN, such as \".\", to the current content."
  (typeset::add-box (make-instance 'typeset::dotted-spacing
                                   :char-pattern pattern :dx 0
                                   :max-expansion *leader-expansibility*
                                   :expansibility *leader-expansibility*)))

;;; Building the document's own parts

(defun make-child (parent tag &rest attributes)
  "Add an element with TAG and ATTRIBUTES, a property list of strings,
as the last child of PARENT, and return it."
  (let ((element (plump:make-element parent tag)))
    (loop for (name value) on attributes by #'cddr
          do (setf (plump:attribute element name) value))
    element))

(defun make-text (parent text)
  "Add TEXT as the last child of PARENT."
  (plump:make-text-node parent text))

(defun ensure-id (element prefix counter)
  "Return ELEMENT's id, giving it one made from PREFIX and COUNTER if it has none."
  (or (plump:attribute element "id")
      (setf (plump:attribute element "id") (format nil "~A~D" prefix counter))))

(defun build-contents (document)
  "Fill each element of DOCUMENT with the class toc with a list of links
to the h2 headings in its main element, giving each heading an id if it
has none."
  (let ((headings (clss:select "main h2" document)))
    (loop for toc across (clss:select ".toc" document)
          do (let ((list (make-child toc "ol")))
               (loop for heading across headings
                     for i from 1
                     do (let ((id (ensure-id heading "section-" i)))
                          (make-text (make-child (make-child list "li")
                                                 "a" "href" (format nil "#~A" id))
                                     (element-text heading))))))))

(defclass bibliography-entry ()
  ((key :initarg :key :reader entry-key
        :documentation "The key that cites the entry, such as \"calhoun-7\".")
   (author :initarg :author :reader entry-author
           :documentation "The author, surname first.")
   (title :initarg :title :reader entry-title
          :documentation "The title of the work.")
   (details :initarg :details :initform nil :reader entry-details
            :documentation "Where the work is to be found, if anywhere."))
  (:documentation "One work that a document may cite."))

(defun cited-entries (document bibliography)
  "The entries of BIBLIOGRAPHY that DOCUMENT cites, in the order it
first cites them."
  (let ((keys '()))
    (loop for cite across (clss:select "cite[data-key]" document)
          do (pushnew (plump:attribute cite "data-key") keys :test #'string=))
    (loop for key in (nreverse keys)
          for entry = (find key bibliography :key #'entry-key :test #'string=)
          unless entry
            do (warn "Nothing in the bibliography has the key ~S." key)
          when entry
            collect entry)))

(defun build-citations (document bibliography)
  "Number the works DOCUMENT cites from BIBLIOGRAPHY, a list of
bibliography entries, in the order they're first cited: make each cite
element with a data-key a link to its entry, showing its number in
brackets, and list the cited works in each element with the class
bibliography."
  (let ((entries (cited-entries document bibliography)))
    (flet ((number-of (key)
             (1+ (position key entries :key #'entry-key :test #'string=))))
      (loop for cite across (clss:select "cite[data-key]" document)
            do (let ((key (plump:attribute cite "data-key")))
                 (when (find key entries :key #'entry-key :test #'string=)
                   (plump:clear cite)
                   (make-text (make-child cite "a" "href" (format nil "#ref-~A" key))
                              (format nil "[~D]" (number-of key))))))
      (loop for list across (clss:select ".bibliography" document)
            do (dolist (entry entries)
                 (let ((item (make-child list "p" "class" "entry"
                                         "id" (format nil "ref-~A" (entry-key entry)))))
                   (make-text item (format nil "[~D] ~A. " (number-of (entry-key entry))
                                           (entry-author entry)))
                   (make-text (make-child item "i") (entry-title entry))
                   (make-text item (format nil ".~@[  ~A.~]" (entry-details entry)))))))))

(defun index-terms (document)
  "Gather the terms marked for the index in DOCUMENT: elements with the
class index-term, whose data-term attribute, or else whose text, is the
term.  Give each an id, and return a hash table of each term's ids, in order."
  (let ((terms (make-hash-table :test 'equal)))
    (loop for element across (clss:select ".index-term" document)
          for i from 1
          do (let ((term (or (plump:attribute element "data-term") (element-text element))))
               (setf (gethash term terms)
                     (append (gethash term terms) (list (ensure-id element "index-" i))))))
    terms))

(defun page-ranges (pages)
  "Write PAGES, a sorted list of page numbers without repeats, as text,
joining runs of consecutive pages into ranges, such as \"2, 4–6\"."
  (let ((ranges '()))
    (dolist (page pages)
      (if (and ranges (= page (1+ (cdr (first ranges)))))
          (setf (cdr (first ranges)) page)
          (push (cons page page) ranges)))
    (format nil "~{~A~^, ~}"
            (mapcar (lambda (range)
                      (if (= (car range) (cdr range))
                          (format nil "~D" (car range))
                          (format nil "~D~C~D" (car range) (code-char #x2013) (cdr range))))
                    (nreverse ranges)))))

(defun build-index (document)
  "Fill each element of DOCUMENT with the class index with an entry for
each term marked for the index, in alphabetical order, listing the
pages it's on as the last pass found them."
  (let* ((terms (index-terms document))
         (sorted (sort (loop for term being the hash-keys of terms collect term) #'string-lessp)))
    (loop for index across (clss:select ".index" document)
          do (dolist (term sorted)
               (let ((pages (sort (remove-duplicates
                                   (remove nil (mapcar (lambda (id) (gethash id *anchor-pages*))
                                                       (gethash term terms))))
                                  #'<)))
                 (make-text (make-child index "p" "class" "entry")
                            (format nil "~A, ~A" term (if pages (page-ranges pages) "?"))))))))

(defun prepare-document (document bibliography)
  "Build DOCUMENT's own parts from the rest of it: its table of
contents, its citations and bibliography from BIBLIOGRAPHY, and its index."
  (build-contents document)
  (build-citations document bibliography)
  (build-index document)
  document)
```

A leader is cl-typesetting's own `dotted-spacing` box, which draws a pattern across whatever width it's given; with an expansibility far larger than any other glue's, it takes all the space a line has to spare.  Citations are numbered in the order they're first cited, as in most technical reports, and a work that isn't in the bibliography is reported with a warning rather than an error, so that one missing entry doesn't stop the whole report.

`index-terms` gathers the places where each term is marked in a hash table, from Chapter 1.14, keyed by the term, and the index builder takes each place's page from `*anchor-pages*`, which holds the page of every `id` as the last pass found it.  On the first pass, it's empty, and every entry says "?"; by the second, the pages are known.

In `css/generated.lisp`, add these after `format-counter`:

```lisp
(defvar *anchor-pages* (make-hash-table :test 'equal)
  "The page number of each element with an id, by id, as the last pass
of the layout found them.")

(defvar *document* nil
  "The Plump root of the document being typeset.")

(defun find-element-by-id (id)
  "The element of the document being typeset whose id is ID."
  (when *document*
    (let ((found (clss:select (format nil "[id=\"~A\"]" id) *document*)))
      (when (plusp (length found)) (aref found 0)))))

(defun target-id (argument node)
  "The id of the element that ARGUMENT, the first argument of
target-counter() or target-text(), points to: a url, a string or an
attr() of NODE, without its leading #."
  (let ((url (cond ((css-function-p argument)
                    (or (plump:attribute node (token-value (first (first (function-arguments argument)))))
                        ""))
                   (t (token-value argument)))))
    (string-left-trim "#" url)))
```

Then replace `evaluate-content` with two functions: `content-pieces`, which turns a `content` value into a list of strings and leaders, and a new `evaluate-content` that keeps only the strings, for named strings and margin boxes, where a leader means nothing:

```lisp
(defun content-pieces (values node &key (counter #'counter-value) (string (constantly "")))
  "Turn VALUES, the value of a content or string-set property, into a
list of strings and leaders, each leader a cons (:LEADER . PATTERN).
NODE is the element the value belongs to.  COUNTER is a function that
returns the value of a counter by name, and STRING one that returns the
value of a named string."
  (let ((pieces '()))
    (dolist (value values (nreverse pieces))
      (cond ((and (token-p value) (eq (token-type value) :string))
             (push (token-value value) pieces))
            ((css-function-p value)
             (let ((arguments (function-arguments value)))
               (flet ((argument (n)
                        (let ((token (first (nth n arguments))))
                          (when (token-p token) (token-value token))))
                      (counter-style (n)
                        (let ((token (first (nth n arguments))))
                          (if token
                              (intern (string-upcase (token-value token)) :keyword)
                              :decimal))))
                 (let ((name (css-function-name value)))
                   (cond ((string= name "counter")
                          (push (format-counter (funcall counter (argument 0)) (counter-style 1))
                                pieces))
                         ((string= name "string")
                          (push (funcall string (argument 0)) pieces))
                         ((string= name "content")
                          (push (element-text node) pieces))
                         ((string= name "attr")
                          (push (or (plump:attribute node (argument 0)) "") pieces))
                         ((string= name "target-counter")
                          (let ((page (gethash (target-id (first (first arguments)) node)
                                               *anchor-pages*)))
                            (push (if page (format-counter page (counter-style 2)) "?") pieces)))
                         ((string= name "target-text")
                          (let ((target (find-element-by-id (target-id (first (first arguments)) node))))
                            (push (if target (element-text target) "") pieces)))
                         ((string= name "leader")
                          (let ((pattern (argument 0)))
                            (push (cons :leader
                                        (cond ((null pattern) ".")
                                              ((string-equal pattern "dotted") ".")
                                              ((string-equal pattern "solid") "_")
                                              ((string-equal pattern "space") " ")
                                              (t pattern)))
                                  pieces))))))))))))

(defun evaluate-content (values node &rest keys &key counter string)
  "Turn VALUES, the value of a content or string-set property, into a
string, leaving out any leaders.  NODE is the element the value belongs
to.  COUNTER and STRING are as for content-pieces."
  (declare (ignore counter string))
  (format nil "~{~A~}" (remove-if-not #'stringp (apply #'content-pieces values node keys))))
```

In `css/flow.lisp`, replace `add-generated`, which now sets leaders, and `add-inline`, which leaves an anchor where an element with an `id` starts:

```lisp
(defun add-generated (node style pseudo-element)
  "Add the content of NODE's PSEUDO-ELEMENT, such as :BEFORE or :AFTER,
if its content property gives it any, with its leaders.  NODE has the
computed STYLE."
  (let* ((pseudo-style (compute-style node style *stylesheets* pseudo-element))
         (content (style-value pseudo-style "content")))
    (when content
      (update-counters pseudo-style)
      (use-text-style (text-style-for pseudo-style))
      (let ((typeset::*offset* (+ typeset::*offset* (baseline-offset pseudo-style))))
        (call-with-hyphenation pseudo-style
                               (lambda ()
                                 (dolist (piece (content-pieces content node))
                                   (if (consp piece)
                                       (add-leader (cdr piece))
                                       (add-text piece pseudo-style))))))
      (use-text-style (text-style-for style)))))

(defun add-inline (node style)
  "Add the text of NODE, an inline element or text node inside a
block, whose parent has the computed STYLE.  An element with an id
leaves an anchor where it starts."
  (cond ((plump:text-node-p node)
         (call-with-hyphenation style (lambda () (add-text (plump:text node) style))))
        ((element-p node)
         (let ((own-style (compute-style node style *stylesheets*)))
           (cond ((eq (style-value own-style "display") :none))
                 ((eq (style-value own-style "float") :footnote)
                  (add-footnote node own-style)
                  (use-text-style (text-style-for style)))
                 (t
                  (when (plump:attribute node "id")
                    (typeset::add-box (make-instance 'id-anchor :id (plump:attribute node "id"))))
                  (update-counters own-style)
                  (use-text-style (text-style-for own-style))
                  (let ((typeset::*offset* (+ typeset::*offset* (baseline-offset own-style))))
                    (add-generated node own-style :before)
                    (loop for child across (plump:children node)
                          do (add-inline child own-style))
                    (add-generated node own-style :after))
                  (use-text-style (text-style-for style))))))))
```

In `css/pages.lisp`, replace `element-markers`, which adds a marker for a block element's `id`:

```lisp
(defun element-markers (style node)
  "The markers for the start of an element with the computed STYLE, in
order: its page name, a forced break before it if it has one, its
anchor if it has an id, the named strings it sets, and a reset of the
page counter if it has one.  The page counter is reset after the
break, on the element's own page."
  (append (list (make-instance 'marker-item :kind :page-name :value (style-value style "page")))
          (break-marker (style-value style "break-before"))
          (when (and node (plump:attribute node "id"))
            (list (make-instance 'marker-item :kind :anchor :value (plump:attribute node "id"))))
          (mapcar (lambda (string-set)
                    (make-instance 'marker-item :kind :string-set :value string-set))
                  (when node (string-set-values style node)))
          (loop for (name . value) in (style-value style "counter-reset")
                when (string= name "page")
                  collect (make-instance 'marker-item :kind :counter-reset
                                                      :value (cons name value)))))
```

In `paginate`, a space after columns, such as the space after the index, was dropped, because the page held no line items, only placed columns; find the `space-item` clause near the end, and change its test:

```lisp
                    (cond ((notany (lambda (item) (typep item '(or line-item placed-columns)))
                                   page-items))
```

Then add `*maximum-passes*` and `layout-pages` before `typeset-html`, and replace `typeset-html` and `typeset-html-file`, which take a bibliography:

```lisp
(defparameter *maximum-passes* 4
  "The most times typeset-html lays out a document while waiting for
its page references to settle.")

(defun layout-pages (html bibliography)
  "Lay out HTML, a string, styled with the current style sheets, citing
works from BIBLIOGRAPHY, and return its pages and the computed style of
its root.
Lay it out again, up to *MAXIMUM-PASSES* times, until the page of every
anchor is the same as on the pass before, so that the table of
contents, cross-references and index are right."
  (let ((*anchor-pages* (make-hash-table :test 'equal)))
    (loop for pass from 1
          do (let* ((*document* (prepare-document (plump:parse html) bibliography))
                    (root-style (compute-style (html-element *document*) nil *stylesheets*))
                    (pages (paginate (vertical-list (document-blocks *document*))))
                    (anchors (anchor-pages pages)))
               (when (or (= pass *maximum-passes*)
                         (equalp anchors *anchor-pages*))
                 (return (values pages root-style)))
               (setf *anchor-pages* anchors)))))

(defun typeset-html (html css file &key bibliography)
  "Typeset HTML, a string, styled with CSS, a list of strings of CSS or
of conses of a string and the pathname its url()s are relative to, into
FILE as a PDF.  BIBLIOGRAPHY is a list of bibliography entries that the
document may cite.  Return the number of pages."
  (let* ((*stylesheets* (load-stylesheets css))
         (*font-faces* (document-font-faces *stylesheets*))
         (*page-rules* (document-page-rules *stylesheets*)))
    (multiple-value-bind (pages root-style) (layout-pages html bibliography)
      (write-pages pages file root-style)
      (length pages))))

(defun typeset-html-file (html-file css-files pdf-file &key bibliography)
  "Typeset HTML-FILE, styled with CSS-FILES, into PDF-FILE, citing
works from BIBLIOGRAPHY.  Return the number of pages."
  (typeset-html (read-file html-file)
                (mapcar (lambda (css-file)
                          (cons (read-file css-file)
                                (make-pathname :name nil :type nil :defaults css-file)))
                        css-files)
                pdf-file
                :bibliography bibliography))
```

`layout-pages` reads the HTML afresh on every pass, since `prepare-document` changes the tree it builds, and stops when the pages of the anchors are the same as on the pass before, or after `*maximum-passes*` passes, in case the pages never settle.  They can fail to: if a page number grows by a digit, the line that holds it can wrap, which pushes a heading to the next page, which changes the number back.  LaTeX has the same problem: it tells you that its labels may have changed, and to run it again, and tools such as latexmk, which run it for you, stop after a fixed number of runs.  Yours stops quietly, and saying so would be worth adding.

In `css/package.lisp`, add `#:bibliography-entry` to the exports at the end of the `defpackage`, so that a document can make its bibliography.

In `cl-typesetting.asd`, add `(:file "references")` to the components of `cl-typesetting/css`, after `pages`, and `(:file "references")` to those of `cl-typesetting/tests`, after `fragment`.  In `tests/`, create `references.lisp`:

```lisp
;;; Copyright (c) 2026 Your Name.  See license.txt for the details.

(in-package :typeset-tests)

(in-suite typesetting)

(defun css-value (css)
  "The component values of CSS, a property value."
  (typeset-css::component-values (typeset-css:tokenize css)))

(test target-counter-and-leaders
  "target-counter() finds the page of an anchor, and leader() makes a leader."
  (let ((typeset-css::*anchor-pages* (make-hash-table :test 'equal)))
    (setf (gethash "measurements" typeset-css::*anchor-pages*) 4)
    (is (equal '((:leader . ".") "4")
               (typeset-css::content-pieces
                (css-value "leader(\".\") target-counter(\"#measurements\", page)") nil)))
    (is (equal '("iv")
               (typeset-css::content-pieces
                (css-value "target-counter(\"#measurements\", page, lower-roman)") nil)))
    (is (equal '("?")
               (typeset-css::content-pieces
                (css-value "target-counter(\"#nowhere\", page)") nil)))))

(test page-ranges
  "Consecutive pages join into ranges."
  (is (string= (format nil "1, 3~C5, 8" (code-char #x2013))
               (typeset-css::page-ranges '(1 3 4 5 8)))))

(test contents
  "The table of contents links to each heading in main."
  (let ((document (plump:parse "<html><body><nav class='toc'></nav>
                                <main><h2>One</h2><h2 id='two'>Two</h2></main></body></html>")))
    (typeset-css::build-contents document)
    (is (equal '("#section-1" "#two")
               (map 'list (lambda (a) (plump:attribute a "href"))
                    (clss:select ".toc a" document))))))

(test citations
  "Citations are numbered in the order they're first cited, and only
cited works are listed."
  (let ((document (plump:parse "<html><body><p><cite data-key='b'></cite>
                                <cite data-key='a'></cite><cite data-key='b'></cite></p>
                                <div class='bibliography'></div></body></html>"))
        (bibliography (list (make-instance 'typeset-css:bibliography-entry
                                           :key "a" :author "Ardmore, Whitey" :title "A")
                            (make-instance 'typeset-css:bibliography-entry
                                           :key "b" :author "Calhoun, Lowell" :title "B")
                            (make-instance 'typeset-css:bibliography-entry
                                           :key "c" :author "Nobody" :title "C"))))
    (typeset-css::build-citations document bibliography)
    (is (equal '("[1]" "[2]" "[1]")
               (map 'list #'plump:text (clss:select "cite" document))))
    (is (= 2 (length (clss:select ".bibliography .entry" document))))))

(test index-terms
  "Terms marked for the index are gathered under their data-term or their text."
  (let* ((document (plump:parse "<html><body><p><span class='index-term'>coils</span>
                                 <span class='index-term' data-term='coils'>coil</span></p></body></html>"))
         (terms (typeset-css::index-terms document)))
    (is (equal '("index-1" "index-2") (gethash "coils" terms)))))

(test references-settle
  "The layout is repeated until every anchor's page is the same as on the
pass before, so the table of contents gives the right page."
  (let* ((html (format nil "<html><body><nav class='toc'></nav>~{<p>~A</p>~}
                            <main><h2>Late</h2></main></body></html>"
                       (make-list 4 :initial-element (lorem 12))))
         (typeset-css::*stylesheets*
           (typeset-css::load-stylesheets
            (list "@page { size: A6; margin: 36pt }
                   .toc a::after { content: leader('.') target-counter(attr(href), page) }")))
         (typeset-css::*font-faces* '())
         (typeset-css::*page-rules* (typeset-css::document-page-rules typeset-css::*stylesheets*))
         (pages (typeset-css::layout-pages html '()))
         (toc-line (first (page-lines (first pages)))))
    (is (< 2 (length pages)))
    (is (string= (format nil "1. Late~D" (length pages)) toc-line))))
```

`references-settle` puts a contents page in front of four long paragraphs, and checks that its one entry has the page that its heading actually ends up on.  The "1. " in front of it is the entry's list marker, since the test's style sheet doesn't take the markers away.

Now give the report a contents page, citations, a bibliography and an index.  The bibliography is Lisp data, kept beside the report rather than in it, so that several documents can cite from the same one.

##### In the File

In `~/ledbetter/`, create `bibliography.lisp`:

```lisp
;;; The works that the Ledbetter Report cites.

(defparameter *bibliography*
  (list (make-instance 'tt-css:bibliography-entry
                       :key "ledbetter-notebook"
                       :author "Ledbetter"
                       :title "Laboratory notebook, last series"
                       :details "Unpublished; held by the laboratory")
        (make-instance 'tt-css:bibliography-entry
                       :key "calhoun-coils"
                       :author "Calhoun, Lowell"
                       :title "On shaping the field with crossed coils"
                       :details "Citadel research memorandum")
        (make-instance 'tt-css:bibliography-entry
                       :key "apparatus-log"
                       :author "Research Laboratory of the Citadel"
                       :title "Log of changes to the main apparatus"
                       :details "Kept since the effect was found"))
  "The works the report cites.")
```

In `build.lisp`, load it after `*here*`:

```lisp
(load (merge-pathnames "bibliography.lisp" *here*))
```

And replace `build`, which passes it to `typeset-html-file`:

```lisp
(defun build ()
  "Typeset report.html, styled with report.css, into report.pdf."
  (tt-css:typeset-html-file (merge-pathnames "report.html" *here*)
                            (list (merge-pathnames "report.css" *here*))
                            (merge-pathnames "report.pdf" *here*)
                            :bibliography *bibliography*))
```

In `report.html`, add a contents page after the title page's `</header>`:

```html
<nav class="contents">
<h2>Contents</h2>
<div class="toc"></div>
</nav>
```

Replace the paragraphs of the first section, which get `cite` elements where they cite a work, and terms marked for the index:

```html
<p>The <span class="index-term" data-term="Ledbetter Effect">effect that bears Dr. Ledbetter's name</span> was found by accident, in the last week of the laboratory's old programme, when a routine measurement of the magnetic field near the main apparatus gave a reading that no instrument should have given.  The reading was repeated, and then repeated again under conditions that ruled out every fault in the instruments that anyone at the Citadel could suggest.  What remained was an effect, not an error.</p>

<p>This report sets out what the laboratory has learned about the effect since then: how it is produced, how it can be focused and controlled, and what it can and cannot do.  It is written for Major Ardmore, who will have to decide what use to make of it, and so it assumes no knowledge of the laboratory's earlier work.</p>

<p>Dr. Ledbetter's first notes describe the reading as a disturbance of the field, and nothing more <cite data-key="ledbetter-notebook"></cite>.  He was careful not to call it anything else until he could produce it on purpose.  That took eleven days, most of which were spent rebuilding the apparatus to the state it had been in when the reading was first taken, since nobody had written down every change that had been made to it in the week before.<span class="footnote">Dr. Ledbetter's notebook for those eleven days survives, and is the source of most of what this section says about them.</span>  The lesson was not lost on the laboratory: every change to the <span class="index-term">apparatus</span> has been recorded since, however small it seemed at the time <cite data-key="apparatus-log"></cite>.</p>
```

In What the Effect Is, replace the second paragraph:

```html
<p>The field has two forms, which the laboratory has come to call the attracting and the repelling form, for want of better names.  Which form the apparatus produces depends on the relative phase of its two <span class="index-term">driving circuits</span>, and can be changed in a fraction of a second.  Between the two forms there is a narrow <span class="index-term" data-term="band of zero field">band of settings</span> at which the field vanishes altogether, and it was by working outward from that band that the laboratory first learned to predict what a given setting would do.</p>
```

In Focusing and Control, replace all three paragraphs:

```html
<p>An unfocused field is of little use.<span class="index-term" data-term="focusing"></span>  It spreads out from the apparatus in every direction, and its strength falls off quickly with distance, so that it acts on everything nearby and on nothing farther away.  The laboratory's first task, once the effect could be produced at will, was to learn to direct it.</p>

<p>The answer came from an old idea: the field can be shaped by the arrangement of the coils that produce it, much as a beam of light can be shaped by a lens.  A pair of <span class="index-term">coils</span> set at the right angle to each other produces a field that is strong along one line and weak everywhere else <cite data-key="calhoun-coils"></cite>.  With a third coil, the line can be moved without moving the apparatus.  The present apparatus can direct the field at a point some distance away, choose the form it takes there, and change either in less time than it takes to describe.</p>

<p>Control has proved harder than focusing.  The field is sensitive to the <span class="index-term">temperature</span> of the <span class="index-term">coils</span>, and drifts as they warm, so that a setting that acts on a material at the start of a day's work may not act on it an hour later.  The laboratory now measures the temperature of every coil continuously, and corrects the settings as it changes.  With that correction, a setting can be repeated to within the accuracy of the instruments.</p>
```

In Measurements, replace the paragraph after the table:

```html
<p>The strength of the field at a given distance depends on the <span class="index-term" data-term="power supply">power supplied</span> to the apparatus, and rises with it almost exactly in proportion, up to the limit of the present supply.  Doubling the power doubles the strength of the field at every distance the laboratory has measured.  How far that proportion holds beyond the present supply is not known, and the laboratory has no way of finding out without a larger supply than the Citadel can provide.</p>
```

In What the Effect Cannot Do, replace both paragraphs:

```html
<p>It would be easy, after a report like this one, to expect too much of the effect, and so the laboratory sets down here what it has tried and failed to do.  The effect cannot be produced without the apparatus, and the apparatus cannot be made small: the present one fills a room, and none of the laboratory's attempts to build a smaller one has produced a field strong enough to measure.  The effect needs a steady <span class="index-term">power supply</span>, and stops the instant the supply fails.  And it cannot be hidden from instruments of the kind the laboratory itself uses to measure it, although no such instruments are known to exist outside the Citadel.</p>

<p>None of these limits is absolute.<span class="index-term" data-term="apparatus"></span>  Each of them is a limit of the present apparatus and the present understanding of the effect, and each of them may give way to further work.  But they are the limits within which any use of the effect must be planned today.</p>
```

And add a References section and an Index section after the glossary, before `</main>`:

```html
<section>
<h2>References</h2>
<div class="bibliography"></div>
</section>

<section class="index-section">
<h2>Index</h2>
<div class="index"></div>
</section>
```

A term marked for the index is a `span` with the class `index-term`; its text is the term, unless its `data-term` attribute gives another, and an empty one marks a place without any text, such as the start of a passage about focusing.

In `report.css`, replace the rules from `.title-page` to `h2::before`, so that the contents page is a front-matter page of its own, and only the headings in `main` are numbered and set the running header:

```css
.title-page, .contents {
  page: front;
}

.contents {
  break-before: page;
}

main {
  page: body;
  counter-reset: page 1 section;
}

main h2 {
  string-set: chapter content(text);
}

main h2::before {
  counter-increment: section;
  content: counter(section) ". ";
}
```

And add these rules at the end:

```css
/* Contents, references and index */

.toc ol {
  list-style-type: none;
  padding-left: 0;
  margin: 0;
}

.toc li {
  text-align: left;
  margin-bottom: 0.4em;
}

.toc a::after {
  content: leader(".") target-counter(attr(href), page);
}

.bibliography .entry {
  text-indent: 0;
  text-align: left;
  margin-bottom: 0.5em;
}

.index-section {
  break-before: page;
}

.index {
  column-count: 2;
  column-gap: 12pt;
}

.index .entry {
  text-indent: 0;
  text-align: left;
  margin: 0;
}

cite {
  font-style: normal;
}
```

##### In the REPL

```lisp
(load "build.lisp")

(build)
```

##### What You Should See

```lisp
* (load "build.lisp")
To load "cl-typesetting/css":
  Load 1 ASDF system:
    cl-typesetting/css
; Loading "cl-typesetting/css"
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
[package typeset-css]................
T

* (build)
8
```

##### On the Command Line

```
$ pdftotext -layout -f 2 -l 2 report.pdf - | head -14
$ pdftotext -layout -l 8 report.pdf - | grep -A6 'Index'
```

##### What You Should See

```
$ pdftotext -layout -f 2 -l 2 report.pdf - | head -14
Contents
How the Effect Was Found . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 1
What the Effect Is . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 1
Focusing and Control . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 2
Measurements . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 3
What the Effect Cannot Do . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 3
Recommendations . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 4
Terms Used in This Report. . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 4
References . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 5
Index . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 6

$ pdftotext -layout -l 8 report.pdf - | grep -A6 'Index'
Index . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . . 6




                                                   ii
                                                     How the Effect Was Found
--
9. Index
apparatus, 1, 4            focusing, 2
band of zero ﬁeld, 2       Ledbetter Effect, 1
coils, 2                   power supply, 3–4
driving circuits, 1        temperature, 2
```

The contents page is page ii, and gives the page of every section, which you can check against the running headers.  `grep -A6` prints six lines after each line it finds, which shows the index at the end: every term in alphabetical order, in two columns, with "power supply" on pages 3 and 4, written as a range.  The Index heading is numbered 9, since it's in `main`, along with every other section.  A report that numbers its back matter as sections is unusual, and the Ledbetter Report keeps doing it to the end of this Project; stopping it takes a class on the two sections and one more rule in the style sheet, which you can write yourself.

##### In the REPL

```lisp
(asdf:test-system "cl-typesetting")
```

##### What You Should See

```lisp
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
 Did 86 checks.
    Pass: 86 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

#### Stage 9: One Source, Two Outputs

HTML is a good format for a typesetter to read, but not for a writer to write: every paragraph needs a `<p>`, every footnote a `<span class="footnote">`, and a missing `</section>` breaks the whole document.  Writers prefer a *markup* language, which gets out of their way, and most of them know Markdown: a blank line between paragraphs, `##` before a heading, `*` around a word for emphasis.  3bmd, by Bart Botta, reads Markdown and writes HTML, and it's in Quicklisp.  But Markdown has nothing for footnotes, citations or index entries, so your markup will add a few extensions of its own, each turned into the HTML that your typesetter already understands before 3bmd sees it:

* `^[text]` for a footnote, as in Pandoc's Markdown
* `[@key]` for a citation, as in Pandoc's too
* `{{term}}` for a term marked for the index, `{{text|term}}` for text marked under another term, and `{{|term}}` for a place without any text
* a *fenced div*, from a line `::: class` to a line `:::`, for a block with a class, such as the glossary, which Pandoc writes the same way

A self-published book has two readers to reach: those who want paper, and those who want an e-book, and the stores that sell e-books want them as EPUB.  EPUB 3.3, a W3C Recommendation since 2023, is HTML and CSS in a ZIP file: XHTML *content documents*, which are HTML written as XML; a *package document*, which lists every file in the book and says what order to read them in; a *navigation document*, which is the book's table of contents; and a file called `META-INF/container.xml`, which says where the package document is.  The ZIP file has one rule that most ZIP libraries won't follow unless you ask them to: its first entry has to be a file called `mimetype`, holding the text `application/epub+zip`, *stored* rather than compressed, so that a program can tell what the file is by reading its first few bytes.

An e-reader isn't a page.  It lays the book out for its own screen, at whatever size of type its reader has chosen, so a page number means nothing to it, and an e-book has no page rules, running headers, or page numbers in its contents and index.  But it has links, which paper doesn't, so the contents and the index become lists of links, and each footnote becomes an `aside` that the reader can pop up by tapping its number.  Everything else, the fonts, the headings, the paragraphs, comes from the same CSS.  So the report's style sheet splits in two: `report.css` for both outputs, and `print.css` for the page rules, which only the PDF uses.  CSS has a way to put rules for print in a shared style sheet too, with `@media print { ... }`, which your typesetter should understand, since it's a typesetter for print.

##### In the File

In `css/syntax.lisp`, add `*media-types*` and `media-applies-p` before `parse-stylesheet`, and replace `parse-stylesheet`, which now reads the rules inside an `@media` rule that's for print, and leaves out the rest:

```lisp
(defparameter *media-types* '("all" "print")
  "The media types a style sheet's @media rules may name for their rules
to apply: this typesetter is for print.")

(defun media-applies-p (prelude)
  "True if PRELUDE, the prelude of an @media rule, names a media type in
*MEDIA-TYPES*.  Only media types are understood, not media features."
  (some (lambda (value)
          (and (token-p value) (eq (token-type value) :ident)
               (member (token-value value) *media-types* :test #'string-equal)))
        prelude))

(defun parse-stylesheet (text &key (start 0) (base *default-pathname-defaults*))
  "Parse TEXT, a string of CSS, into a stylesheet whose url()s are
relative to BASE.  Each rule's ORDER counts from START, so that rules
from several style sheets can be ordered together.  The rules inside
an @media rule count only if it's for print."
  (let ((style-rules '()) (at-rules '()) (order start))
    (labels ((add-rules (rules)
               (dolist (rule rules)
                 (etypecase rule
                   (at-rule
                    (if (string= (at-rule-name rule) "media")
                        (when (media-applies-p (at-rule-prelude rule))
                          (add-rules (consume-rules (at-rule-block rule))))
                        (push rule at-rules)))
                   (qualified-rule
                    (let ((declarations (parse-declarations (rule-block rule))))
                      (dolist (part (split-on (rule-prelude rule) :comma))
                        (multiple-value-bind (selector pseudo-element)
                            (split-pseudo-element (string-trim " " (serialize (trim-whitespace part))))
                          (when (plusp (length selector))
                            (push (make-instance 'style-rule
                                                 :selector selector
                                                 :pseudo-element pseudo-element
                                                 :specificity (let ((specificity (selector-specificity selector)))
                                                                (if pseudo-element
                                                                    (list (first specificity) (second specificity)
                                                                          (1+ (third specificity)))
                                                                    specificity))
                                                 :order (incf order)
                                                 :declarations declarations)
                                  style-rules))))))))))
      (add-rules (consume-rules (component-values (tokenize text)) :top-level t)))
    (make-instance 'stylesheet :rules (nreverse style-rules) :at-rules (nreverse at-rules)
                                :base base)))
```

Now a new module for writing books, beside the CSS module.  In `cl-typesetting.asd`, add `(:file "book")` to the components of `cl-typesetting/tests`, after `references`, add `:cl-typesetting/book` to its `:depends-on`, and add a new system at the end of the file:

```lisp
(defsystem :cl-typesetting/book
  :author "Your Name"
  :licence "BSD like licence"
  :description "Writing books in a plain markup, and publishing them as PDF and EPUB."
  :depends-on (:cl-typesetting/css :3bmd :cl-ppcre :zippy :babel)
  :pathname "book/"
  :serial t
  :components ((:file "package")
               (:file "markup")
               (:file "epub")))
```

Make a folder called `book`, and in it, create `package.lisp`:

```lisp
;;; Copyright (c) 2026 Your Name.  See license.txt for the details.

(in-package :cl-user)

(defpackage :typeset-book
  (:nicknames :tt-book)
  (:use :common-lisp)
  (:local-nicknames (:zippy :org.shirakumo.zippy))
  (:export #:markup-to-html #:fill-template
           #:write-epub))
```

Zippy, by Yukari Hafner, the author of Plump and CLSS, reads and writes ZIP files, and its package is called `org.shirakumo.zippy`.  A *local nickname*, from Chapter 1.12, lets your package call it `zippy` without giving that name to every other package in the image.

Create `markup.lisp`:

```lisp
;;; Copyright (c) 2026 Your Name.  See license.txt for the details.

;;; A plain markup for writing books: Markdown, as 3bmd reads it, with
;;; a few extensions for what Markdown doesn't have, each turned into
;;; the HTML that the typesetter understands before 3bmd sees it.

(in-package :typeset-book)

(defparameter *markup-extensions*
  '(;; ^[A footnote.]
    ("\\^\\[([^\\]]*)\\]" . "<span class=\"footnote\">\\1</span>")
    ;; [@key], a citation
    ("\\[@([^\\]\\s]+)\\]" . "<cite data-key=\"\\1\"></cite>")
    ;; {{text|term}}, text marked for the index under term; {{|term}}
    ;; marks the place without any text
    ("\\{\\{([^|}]*)\\|([^}]+)\\}\\}" . "<span class=\"index-term\" data-term=\"\\2\">\\1</span>")
    ;; {{term}}, a term marked for the index under itself
    ("\\{\\{([^}]+)\\}\\}" . "<span class=\"index-term\">\\1</span>"))
  "The extensions to Markdown, as (REGEX . REPLACEMENT), applied in order.")

(defun expand-extensions (text)
  "Turn the markup extensions in TEXT into HTML."
  (loop for (regex . replacement) in *markup-extensions*
        do (setf text (cl-ppcre:regex-replace-all regex text replacement)))
  text)

(defun markdown-to-html (text)
  "Turn TEXT, Markdown, into HTML with 3bmd."
  (with-output-to-string (stream)
    (3bmd:parse-string-and-print-to-stream text stream)))

(defun fenced-div-start (line)
  "If LINE opens a fenced div, such as \"::: glossary\", return its class."
  (let ((trimmed (string-trim " " line)))
    (when (and (> (length trimmed) 3) (string= ":::" trimmed :end2 3))
      (string-trim " " (subseq trimmed 3)))))

(defun fenced-div-end-p (line)
  "True if LINE closes a fenced div."
  (string= ":::" (string-trim " " line)))

(defun markup-to-html (text)
  "Turn TEXT, written in the markup, into HTML.  A fenced div, from a
line \"::: class\" to a line \":::\", becomes a div with that class,
with the markup inside it turned into HTML too, since Markdown leaves
what's inside an HTML block alone."
  (let ((lines (uiop:split-string (remove #\Return text) :separator '(#\Newline)))
        (chunks '())
        (plain '()))
    (flet ((flush ()
             (when plain
               (push (markdown-to-html (expand-extensions (format nil "~{~A~%~}" (nreverse plain))))
                     chunks)
               (setf plain '()))))
      (loop while lines
            do (let* ((line (pop lines))
                      (class (fenced-div-start line)))
                 (if class
                     (let ((inner '()))
                       (loop while (and lines (not (fenced-div-end-p (first lines))))
                             do (push (pop lines) inner))
                       (pop lines)
                       (flush)
                       (push (format nil "<div class=\"~A\">~%~A</div>~%"
                                     class (markup-to-html (format nil "~{~A~%~}" (nreverse inner))))
                             chunks))
                     (push line plain))))
      (flush))
    (format nil "~{~A~%~}" (nreverse chunks))))

(defun unwrap-block-paragraphs (document)
  "Remove the paragraphs that 3bmd wraps around block elements it
doesn't know, such as figure, from DOCUMENT, a Plump root."
  (loop for paragraph across (clss:select "p" document)
        do (let ((elements (remove-if-not (lambda (child) (typep child 'plump:element))
                                          (plump:children paragraph))))
             (when (and (= 1 (length elements))
                        (member (plump:tag-name (aref elements 0)) '("figure" "div")
                                :test #'string-equal))
               (plump:replace-child paragraph (aref elements 0)))))
  document)

(defun fill-template (template-html body-html)
  "Return TEMPLATE-HTML, a string of HTML, with BODY-HTML put in place
of its element whose id is body."
  (let* ((document (plump:parse template-html))
         (slot (aref (clss:select "#body" document) 0))
         (body (unwrap-block-paragraphs (plump:parse body-html))))
    (loop for child across (copy-seq (plump:children body))
          do (plump:insert-before slot child)
             (setf (plump:parent child) (plump:parent slot)))
    (plump:remove-child slot)
    (with-output-to-string (stream)
      (plump:serialize document stream))))
```

The extensions are regular expressions from Chapter 1.21, applied in order, so that `{{text|term}}` is turned into HTML before `{{term}}` can match the same braces.  A fenced div can't simply become a `div` before 3bmd reads the text, since Markdown leaves everything inside an HTML block alone, and the glossary inside it would stay as Markdown; so `markup-to-html` cuts each fenced div out, turns its own text into HTML, and wraps that in the `div`.  When 3bmd meets an HTML element it doesn't know, such as `figure`, on a line of its own, it wraps it in a paragraph, and `unwrap-block-paragraphs` takes it back out.

The book's front and back matter, the title page, contents, references and index, stay in HTML, in a *template*, since a writer writes them once, not chapter by chapter.  `fill-template` puts the HTML made from the markup in place of the template's element whose `id` is `body`.

Create `epub.lisp`:

```lisp
;;; Copyright (c) 2026 Your Name.  See license.txt for the details.

;;; Packaging the same HTML and CSS as an EPUB 3.3 file: an XHTML
;;; content document, a navigation document, a package document, and
;;; the OCF ZIP container that holds them, with the style sheets and
;;; the fonts they use.

(in-package :typeset-book)

;;; What changes for an e-reader

(defun make-child (parent tag &rest attributes)
  "Add an element with TAG and ATTRIBUTES, a property list of strings,
as the last child of PARENT, and return it."
  (let ((element (plump:make-element parent tag)))
    (loop for (name value) on attributes by #'cddr
          do (setf (plump:attribute element name) value))
    element))

(defun insert-element-after (sibling tag &rest attributes)
  "Insert an element with TAG and ATTRIBUTES just after SIBLING, and return it."
  (let ((element (make-instance 'plump:element :parent (plump:parent sibling) :tag-name tag)))
    (loop for (name value) on attributes by #'cddr
          do (setf (plump:attribute element name) value))
    (plump:insert-after sibling element)
    element))

(defun epub-footnotes (document)
  "Turn each footnote in DOCUMENT into an EPUB footnote: a numbered
link, a noteref, where it was, and an aside holding its text just after
the paragraph that calls it, which e-readers can show as a pop-up."
  (loop for note across (clss:select ".footnote" document)
        for n from 1
        do (let* ((paragraph (loop for node = (plump:parent note) then (plump:parent node)
                                   until (or (null node)
                                             (and (typep node 'plump:element)
                                                  (member (plump:tag-name node) '("p" "li")
                                                          :test #'string-equal)))
                                   finally (return node)))
                  (aside (insert-element-after paragraph "aside"
                                               "epub:type" "footnote"
                                               "id" (format nil "note-~D" n)
                                               "class" "note"))
                  (text (make-child aside "p")))
             (plump:make-text-node (make-child text "a" "href" (format nil "#noteref-~D" n))
                                   (format nil "~D." n))
             (plump:make-text-node text " ")
             (loop for child across (copy-seq (plump:children note))
                   do (plump:append-child text child))
             (let ((reference (make-instance 'plump:element :parent (plump:parent note) :tag-name "a")))
               (setf (plump:attribute reference "epub:type") "noteref"
                     (plump:attribute reference "href") (format nil "#note-~D" n)
                     (plump:attribute reference "id") (format nil "noteref-~D" n)
                     (plump:attribute reference "class") "noteref")
               (plump:make-text-node reference (format nil "~D" n))
               (plump:replace-child note reference))))
  document)

(defun epub-index (document)
  "Fill each element of DOCUMENT with the class index with an entry for
each term marked for the index, in alphabetical order, linking to each
place the term is marked, since an e-reader has no page numbers."
  (let* ((terms (typeset-css::index-terms document))
         (sorted (sort (loop for term being the hash-keys of terms collect term) #'string-lessp)))
    (loop for index across (clss:select ".index" document)
          do (dolist (term sorted)
               (let ((entry (make-child index "p" "class" "entry")))
                 (plump:make-text-node entry (format nil "~A, " term))
                 (loop for (id . more) on (gethash term terms)
                       for n from 1
                       do (plump:make-text-node (make-child entry "a" "href" (format nil "#~A" id))
                                                (format nil "~D" n))
                          (when more (plump:make-text-node entry ", "))))))))

;;; The files in the container

(defun xhtml-string (document)
  "Serialize DOCUMENT as XHTML."
  (with-output-to-string (stream)
    (format stream "<?xml version=\"1.0\" encoding=\"UTF-8\"?>~%")
    (let ((plump:*tag-dispatchers* plump:*xml-tags*))
      (plump:serialize document stream))))

(defun prepare-xhtml (document language css-names)
  "Make DOCUMENT's html element an XHTML one, in LANGUAGE, linking to
the style sheets CSS-NAMES."
  (let ((html (typeset-css::html-element document)))
    (setf (plump:attribute html "xmlns") "http://www.w3.org/1999/xhtml"
          (plump:attribute html "xmlns:epub") "http://www.idpf.org/2007/ops"
          (plump:attribute html "xml:lang") language
          (plump:attribute html "lang") language)
    (loop for link across (clss:select "link[rel=stylesheet]" document)
          do (plump:remove-child link))
    (let ((head (aref (clss:select "head" document) 0)))
      (dolist (name css-names)
        (make-child head "link" "rel" "stylesheet" "type" "text/css" "href" name))))
  document)

(defun navigation-document (document title language)
  "The EPUB navigation document for DOCUMENT, listing the h2 headings
in its main element, which build-contents has given ids."
  (with-output-to-string (stream)
    (format stream "<?xml version=\"1.0\" encoding=\"UTF-8\"?>
<!DOCTYPE html>
<html xmlns=\"http://www.w3.org/1999/xhtml\" xmlns:epub=\"http://www.idpf.org/2007/ops\" xml:lang=\"~A\" lang=\"~A\">
<head><title>~A</title></head>
<body>
<nav epub:type=\"toc\" id=\"toc\">
<h1>Contents</h1>
<ol>~%" language language (plump:encode-entities title))
    (loop for heading across (clss:select "main h2" document)
          do (format stream "<li><a href=\"content.xhtml#~A\">~A</a></li>~%"
                     (plump:attribute heading "id")
                     (plump:encode-entities (typeset-css::element-text heading))))
    (format stream "</ol>
</nav>
</body>
</html>~%")))

(defun package-document (&key title language identifier creator modified css-names font-names)
  "The EPUB package document, which names the publication's metadata,
lists every file in it, and gives the order the content is read in."
  (with-output-to-string (stream)
    (format stream "<?xml version=\"1.0\" encoding=\"UTF-8\"?>
<package xmlns=\"http://www.idpf.org/2007/opf\" version=\"3.0\" unique-identifier=\"pub-id\" xml:lang=\"~A\">
<metadata xmlns:dc=\"http://purl.org/dc/elements/1.1/\">
<dc:identifier id=\"pub-id\">~A</dc:identifier>
<dc:title>~A</dc:title>
<dc:language>~A</dc:language>
~@[<dc:creator>~A</dc:creator>~%~]<meta property=\"dcterms:modified\">~A</meta>
</metadata>
<manifest>
<item id=\"nav\" href=\"nav.xhtml\" media-type=\"application/xhtml+xml\" properties=\"nav\"/>
<item id=\"content\" href=\"content.xhtml\" media-type=\"application/xhtml+xml\"/>~%"
            language (plump:encode-entities identifier) (plump:encode-entities title)
            language (when creator (plump:encode-entities creator)) modified)
    (loop for name in css-names
          for i from 1
          do (format stream "<item id=\"css-~D\" href=\"~A\" media-type=\"text/css\"/>~%" i name))
    (loop for name in font-names
          for i from 1
          do (format stream "<item id=\"font-~D\" href=\"~A\" media-type=\"font/ttf\"/>~%" i name))
    (format stream "</manifest>
<spine>
<itemref idref=\"content\"/>
</spine>
</package>~%")))

(defparameter *container-document*
  "<?xml version=\"1.0\" encoding=\"UTF-8\"?>
<container version=\"1.0\" xmlns=\"urn:oasis:names:tc:opendocument:xmlns:container\">
<rootfiles>
<rootfile full-path=\"OEBPS/content.opf\" media-type=\"application/oebps-package+xml\"/>
</rootfiles>
</container>
"
  "META-INF/container.xml, which tells a reading system where the package document is.")

(defun font-files (css-file)
  "The fonts that the @font-face rules of CSS-FILE use, as a list of
(URL . PATHNAME), URL being the address as the style sheet writes it."
  (let ((stylesheet (typeset-css:parse-stylesheet (typeset-css::read-file css-file))))
    (loop for rule in (typeset-css:at-rules stylesheet)
          when (string= (typeset-css:at-rule-name rule) "font-face")
            nconc (loop for declaration in (typeset-css:parse-declarations
                                            (typeset-css:at-rule-block rule))
                        when (string= (typeset-css:declaration-name declaration) "src")
                          nconc (loop for value in (typeset-css:declaration-value declaration)
                                      for url = (cond ((and (typeset-css::token-p value)
                                                            (eq (typeset-css::token-type value) :url))
                                                       (typeset-css::token-value value))
                                                      ((and (typeset-css::css-function-p value)
                                                            (string= (typeset-css::css-function-name value)
                                                                     "url"))
                                                       (typeset-css::token-value
                                                        (first (typeset-css::css-function-arguments value)))))
                                      when url
                                        collect (cons url (merge-pathnames url css-file)))))))

(defun utc-timestamp (&optional (time (get-universal-time)))
  "TIME as EPUB's dcterms:modified wants it: CCYY-MM-DDThh:mm:ssZ, in UTC."
  (multiple-value-bind (second minute hour day month year) (decode-universal-time time 0)
    (format nil "~4,'0D-~2,'0D-~2,'0DT~2,'0D:~2,'0D:~2,'0DZ" year month day hour minute second)))

(defun utf-8 (string)
  "STRING as UTF-8 octets."
  (babel:string-to-octets string :encoding :utf-8))

(defun add-entry (zip name content &key (compression nil))
  "Add an entry called NAME to ZIP with CONTENT, octets or a pathname."
  (vector-push-extend (make-instance 'zippy:zip-entry :zip-file zip :file-name name
                                                      :content content
                                                      :compression-method compression)
                      (zippy:entries zip)))

(defun write-epub (html css-files file &key title (language "en") identifier creator
                                            bibliography (modified (utc-timestamp)))
  "Write HTML, a string, styled with CSS-FILES, to FILE as an EPUB 3.3
publication called TITLE, in LANGUAGE, with the unique IDENTIFIER, such
as a urn:uuid: or an ISBN, by CREATOR, citing works from BIBLIOGRAPHY."
  (let* ((document (plump:parse html))
         (css-names (mapcar #'file-namestring css-files))
         (fonts (remove-duplicates (loop for css-file in css-files append (font-files css-file))
                                   :key #'car :test #'string=))
         (zip (make-instance 'zippy:zip-file)))
    (typeset-css::build-contents document)
    (typeset-css::build-citations document bibliography)
    (epub-footnotes document)
    (epub-index document)
    (prepare-xhtml document language css-names)
    ;; The mimetype file must come first, stored, not compressed.
    (add-entry zip "mimetype" (babel:string-to-octets "application/epub+zip" :encoding :ascii)
               :compression :store)
    (add-entry zip "META-INF/container.xml" (utf-8 *container-document*))
    (add-entry zip "OEBPS/content.opf"
               (utf-8 (package-document :title title :language language :identifier identifier
                                        :creator creator :modified modified
                                        :css-names css-names :font-names (mapcar #'car fonts))))
    (add-entry zip "OEBPS/nav.xhtml" (utf-8 (navigation-document document title language)))
    (add-entry zip "OEBPS/content.xhtml" (utf-8 (xhtml-string document)))
    (loop for css-file in css-files
          for name in css-names
          do (add-entry zip (format nil "OEBPS/~A" name) css-file))
    (loop for (url . pathname) in fonts
          do (add-entry zip (format nil "OEBPS/~A" url) pathname))
    (zippy:compress-zip zip file :if-exists :supersede)
    file))
```

`write-epub` builds the contents and citations with the same functions as the PDF, from Stage 8, but replaces the footnotes and the index with EPUB's own forms of them.  It serializes the document with Plump's XML tag dispatchers, so that every empty element is closed, as XML requires, and Plump doesn't treat it as HTML.  The fonts that the style sheets name in their `@font-face` rules go in the container too, at the same address relative to the style sheet, so that the same `url()` finds them in the EPUB as on your disk.  Zippy works out the CRC-32 of every entry for you, the checksum from Exercise 1.25.12, which every ZIP file holds for each of the files in it.

`package-document` gives the EPUB the metadata that EPUB 3.3 requires: a unique identifier, a title, a language, and the time it was last modified, in UTC, which `utc-timestamp` writes with `decode-universal-time`'s optional time zone, 0.

In `tests/`, create `book.lisp`:

```lisp
;;; Copyright (c) 2026 Your Name.  See license.txt for the details.

(in-package :typeset-tests)

(in-suite typesetting)

(test media-queries
  "Rules inside @media print apply, and rules for other media don't."
  (let ((rules (typeset-css:rules
                (typeset-css:parse-stylesheet
                 "@media print { p { margin: 0 } } @media screen { h1 { margin: 0 } }"))))
    (is (equal '("p") (mapcar #'typeset-css:rule-selector rules)))))

(test markup-extensions
  "The markup's extensions become the HTML the typesetter understands."
  (let ((html (typeset-book:markup-to-html
               "A note.^[The note.]  A citation [@key].  A {{term}} and {{text|other term}}.")))
    (is (search "<span class=\"footnote\">The note.</span>" html))
    (is (search "<cite data-key=\"key\"></cite>" html))
    (is (search "<span class=\"index-term\">term</span>" html))
    (is (search "<span class=\"index-term\" data-term=\"other term\">text</span>" html))))

(test fenced-divs
  "A fenced div becomes a div, with the markup inside it turned into HTML."
  (let ((html (typeset-book:markup-to-html (format nil "::: glossary~%~%**Term.**  Text.~%~%:::~%"))))
    (is (search "<div class=\"glossary\">" html))
    (is (search "<strong>Term.</strong>" html))))

(test fill-template
  "The body goes where the template's element with the id body was, and
3bmd's paragraphs around figures are taken away."
  (let* ((html (typeset-book:fill-template
                "<html><body><main><div id='body'></div><p>End</p></main></body></html>"
                "<h2>One</h2><p><figure>F</figure></p>"))
         (document (plump:parse html)))
    (is (zerop (length (clss:select "#body" document))))
    (is (equal '("h2" "figure" "p")
               (map 'list #'plump:tag-name
                    (remove-if-not (lambda (node) (typep node 'plump:element))
                                   (plump:children (aref (clss:select "main" document) 0))))))))

(test epub-container
  "The EPUB's mimetype comes first, stored rather than compressed, and
its footnotes become EPUB footnotes."
  (let ((file (merge-pathnames "typeset-test.epub" (uiop:temporary-directory)))
        (css (merge-pathnames "typeset-test.css" (uiop:temporary-directory))))
    (with-open-file (out css :direction :output :if-exists :supersede)
      (write-string "p { margin: 0 }" out))
    (typeset-book:write-epub "<html><head><title>T</title></head>
                              <body><main><h2>One</h2><p>Text<span class='footnote'>Note.</span></p></main></body></html>"
                             (list css) file
                             :title "T" :identifier "urn:uuid:00000000-0000-4000-8000-000000000000")
    (org.shirakumo.zippy:with-zip-file (zip file)
      (let ((first (aref (org.shirakumo.zippy:entries zip) 0)))
        (is (string= "mimetype" (org.shirakumo.zippy:file-name first)))
        (is (eq :store (org.shirakumo.zippy:compression-method first))))
      (is (find "OEBPS/nav.xhtml" (org.shirakumo.zippy:entries zip)
                :key #'org.shirakumo.zippy:file-name :test #'string=))
      (let* ((entry (find "OEBPS/content.xhtml" (org.shirakumo.zippy:entries zip)
                          :key #'org.shirakumo.zippy:file-name :test #'string=))
             (xhtml (babel:octets-to-string (org.shirakumo.zippy:entry-to-vector entry)
                                            :encoding :utf-8)))
        (is (search "epub:type=\"noteref\"" xhtml))
        (is (search "epub:type=\"footnote\"" xhtml))))))
```

`epub-container` writes an EPUB to your temporary folder, opens it again with Zippy, and checks the one rule that EPUB readers are strictest about: that the first entry is `mimetype`, stored.

Now rewrite the report in the markup.

##### On the Command Line

EPUBCheck, the reference validator for EPUB, is maintained by the DAISY Consortium on behalf of the W3C, and runs on Java.  Download `epubcheck-5.4.0.zip` from [its releases](https://github.com/w3c/epubcheck/releases) on GitHub, and unpack it in your home folder, so that `~/epubcheck-5.4.0/epubcheck.jar` is where the transcripts below expect it.  You'll need a Java runtime to run it; any current OpenJDK will do.

##### In the File

In `~/ledbetter/`, create `report.md`, the body of the report, from the first section to the glossary:

```markdown
## How the Effect Was Found

The {{effect that bears Dr. Ledbetter's name|Ledbetter Effect}} was found by accident, in the last week of the laboratory's old programme, when a routine measurement of the magnetic field near the main apparatus gave a reading that no instrument should have given.  The reading was repeated, and then repeated again under conditions that ruled out every fault in the instruments that anyone at the Citadel could suggest.  What remained was an effect, not an error.

This report sets out what the laboratory has learned about the effect since then: how it is produced, how it can be focused and controlled, and what it can and cannot do.  It is written for Major Ardmore, who will have to decide what use to make of it, and so it assumes no knowledge of the laboratory's earlier work.

Dr. Ledbetter's first notes describe the reading as a disturbance of the field, and nothing more [@ledbetter-notebook].  He was careful not to call it anything else until he could produce it on purpose.  That took eleven days, most of which were spent rebuilding the apparatus to the state it had been in when the reading was first taken, since nobody had written down every change that had been made to it in the week before.^[Dr. Ledbetter's notebook for those eleven days survives, and is the source of most of what this section says about them.]  The lesson was not lost on the laboratory: every change to the {{apparatus}} has been recorded since, however small it seemed at the time [@apparatus-log].

## What the Effect Is

At its simplest, the effect is a field that the apparatus produces alongside the ordinary magnetic field, and which acts on matter in a way that the ordinary field does not.  It is not a stronger magnetic field.  It acts on materials that no magnet will move, and it passes through shielding that stops a magnetic field entirely.

The field has two forms, which the laboratory has come to call the attracting and the repelling form, for want of better names.  Which form the apparatus produces depends on the relative phase of its two {{driving circuits}}, and can be changed in a fraction of a second.  Between the two forms there is a narrow {{band of settings|band of zero field}} at which the field vanishes altogether, and it was by working outward from that band that the laboratory first learned to predict what a given setting would do.

What the field acts on, and how strongly, depends on the material.  Some materials are hardly affected at all.  Others respond strongly at one setting and not at another, so that the apparatus can be tuned to act on one material while leaving its neighbours alone.  The laboratory does not yet understand why, and this report does not pretend to.  It records what has been measured, and leaves the explanation to a time when there are more people to look for it.

## Focusing and Control

An unfocused field is of little use.{{|focusing}}  It spreads out from the apparatus in every direction, and its strength falls off quickly with distance, so that it acts on everything nearby and on nothing farther away.  The laboratory's first task, once the effect could be produced at will, was to learn to direct it.

The answer came from an old idea: the field can be shaped by the arrangement of the coils that produce it, much as a beam of light can be shaped by a lens.  A pair of {{coils}} set at the right angle to each other produces a field that is strong along one line and weak everywhere else [@calhoun-coils].  With a third coil, the line can be moved without moving the apparatus.  The present apparatus can direct the field at a point some distance away, choose the form it takes there, and change either in less time than it takes to describe.

Control has proved harder than focusing.  The field is sensitive to the {{temperature}} of the {{coils}}, and drifts as they warm, so that a setting that acts on a material at the start of a day's work may not act on it an hour later.  The laboratory now measures the temperature of every coil continuously, and corrects the settings as it changes.  With that correction, a setting can be repeated to within the accuracy of the instruments.

## Measurements

The measurements in this section were all made with the present apparatus, at the laboratory's standard distance, with the coils held at their working temperature.  Each figure is the mean of at least ten runs, and none of the runs differed from the mean by more than the instruments could resolve.^[The instruments resolve the strength of the field to about one part in two hundred, and distances to a quarter of an inch.]  Table 1 gives the figures for the focused field.

<figure class="table">
<pre>
Distance (ft)   Power 50%   Power 100%
      5            0.48        0.97
     10            0.46        0.93
     20            0.43        0.87
     40            0.37        0.75
</pre>
<figcaption>Table 1.  Strength of the focused field, relative to its strength at the apparatus.</figcaption>
</figure>

The strength of the field at a given distance depends on the {{power supplied|power supply}} to the apparatus, and rises with it almost exactly in proportion, up to the limit of the present supply.  Doubling the power doubles the strength of the field at every distance the laboratory has measured.  How far that proportion holds beyond the present supply is not known, and the laboratory has no way of finding out without a larger supply than the Citadel can provide.

The strength of the field falls off with distance more slowly when it is focused than when it is not.  An unfocused field loses half its strength within a few feet of the apparatus; a focused field keeps half its strength over a distance many times as great.  The laboratory has not yet found the limit of focusing, and suspects that it is set by the accuracy with which the coils can be placed, rather than by anything in the effect itself.

## What the Effect Cannot Do

It would be easy, after a report like this one, to expect too much of the effect, and so the laboratory sets down here what it has tried and failed to do.  The effect cannot be produced without the apparatus, and the apparatus cannot be made small: the present one fills a room, and none of the laboratory's attempts to build a smaller one has produced a field strong enough to measure.  The effect needs a steady {{power supply}}, and stops the instant the supply fails.  And it cannot be hidden from instruments of the kind the laboratory itself uses to measure it, although no such instruments are known to exist outside the Citadel.

None of these limits is absolute.{{|apparatus}}  Each of them is a limit of the present apparatus and the present understanding of the effect, and each of them may give way to further work.  But they are the limits within which any use of the effect must be planned today.

## Recommendations

The laboratory makes three recommendations.

1. That work on the effect continue, and that it be given first call on the Citadel's power supply and on the time of its remaining staff.
2. That a second apparatus be built, both to guard against the loss of the first and to allow two lines of work to go forward at once.
3. That knowledge of the effect be kept within the Citadel until Major Ardmore has decided what use is to be made of it.

## Terms Used in This Report

::: glossary

**Apparatus.**  The coils, circuits and power supply that produce the effect, taken together.

**Attracting form.**  The form of the field that draws a responsive material toward the apparatus.

**Band of zero field.**  The narrow range of settings between the two forms, at which no field is produced.

**Driving circuits.**  The two circuits whose relative phase sets the form of the field.

**Focused field.**  A field shaped by the arrangement of the coils to be strong along one line.

**Repelling form.**  The form of the field that drives a responsive material away from the apparatus.

**Responsive material.**  A material that the field acts on at a given setting.

**Setting.**  The phase, power and coil arrangement that together decide what the field does.

**Standard distance.**  The distance from the apparatus at which the laboratory makes its measurements.

:::
```

The table stays in HTML, since Markdown's tables, where they exist, can't say that a table floats, and Markdown lets you write HTML wherever you need it.

Create `template.html`, the front and back matter:

```html
<!DOCTYPE html>
<html lang="en-GB">
<head>
<meta charset="utf-8">
<title>The Ledbetter Effect</title>
<link rel="stylesheet" href="report.css">
</head>
<body>

<header class="title-page">
<h1>The Ledbetter Effect</h1>
<p class="subtitle">A report from the research laboratory of the Citadel</p>
<p class="author">Colonel Lowell Calhoun, Director of Research</p>
<p class="recipient">Prepared for Major Whitey Ardmore</p>
</header>

<nav class="contents">
<h2>Contents</h2>
<div class="toc"></div>
</nav>

<main>

<div id="body"></div>

<section>
<h2>References</h2>
<div class="bibliography"></div>
</section>

<section class="index-section">
<h2>Index</h2>
<div class="index"></div>
</section>

</main>

</body>
</html>
```

`report.css` keeps everything that both outputs share.  The paragraphs that were in a `section` are now directly in `main`, since Markdown has no sections, so replace the `section p` and `section h2 + p` rules:

```css
main p {
  text-align: justify;
  margin: 0;
  text-indent: 1.5em;
}

main h2 + p {
  text-indent: 0;
}
```

Delete every `@page` rule from `report.css`, from the `/* Pages */` comment to the end of `@page front`, and the `@page :blank` rule, since they go into `print.css`.  Footnotes become notes in the EPUB, with the same type, so replace the `.footnote` rule with one for both, and take `float: top` out of the `figure.table` rule:

```css
.footnote, .note {
  font-size: 8pt;
  line-height: 1.25;
  text-indent: 0;
}

figure.table {
  margin: 0;
}
```

Leaders, footnotes and floats only make sense on a page, so replace the `.toc a::after` rule with an `@media print` rule that holds it and the two floats:

```css
@media print {
  .toc a::after {
    content: leader(".") target-counter(attr(href), page);
  }

  .footnote {
    float: footnote;
  }

  figure.table {
    float: top;
  }
}
```

And at the end, add a rule for the numbers that call the EPUB's notes:

```css

/* For e-readers */

.noteref {
  vertical-align: super;
  font-size: 0.7em;
}
```

Create `print.css`, with the page rules, for the PDF alone:

```css
/* The Ledbetter Report's pages, for print only: e-readers set their own pages. */

@page {
  size: A5;
  margin: 54pt 48pt 60pt 48pt;

  @bottom-center {
    content: counter(page);
    font-size: 8.5pt;
  }
}

@page :right {
  margin-left: 54pt;
  margin-right: 42pt;

  @top-right {
    content: string(chapter);
    font-size: 8pt;
    font-style: italic;
  }
}

@page :left {
  margin-left: 42pt;
  margin-right: 54pt;

  @top-left {
    content: "The Ledbetter Effect";
    font-size: 8pt;
    font-style: italic;
  }
}

@page front {
  @top-left { content: none }
  @top-right { content: none }
  @bottom-center {
    content: counter(page, lower-roman);
  }
}

@page :blank {
  @top-left { content: none }
  @top-right { content: none }
  @bottom-center { content: none }
}
```

In `build.lisp`, which now turns the markup into `report.html`, through the template, and typesets that into both outputs, change the first comment to say so, and load `cl-typesetting/book` instead of `cl-typesetting/css`:

```lisp
;;; Typeset the Ledbetter Report from its markup, as a PDF and an EPUB.

(ql:quickload "cl-typesetting/book")
```

Add `report-file` before `build`, and replace `build`:

```lisp
(defun report-file (name)
  "The pathname of the report's file called NAME."
  (merge-pathnames name *here*))

(defun build ()
  "Turn report.md into report.html, through template.html, and typeset
it into report.pdf and report.epub."
  (let ((html (tt-book:fill-template
               (uiop:read-file-string (report-file "template.html") :external-format :utf-8)
               (tt-book:markup-to-html
                (uiop:read-file-string (report-file "report.md") :external-format :utf-8)))))
    (with-open-file (out (report-file "report.html") :direction :output :if-exists :supersede
                                                     :external-format :utf-8)
      (write-string html out))
    (list (tt-css:typeset-html-file (report-file "report.html")
                                    (list (report-file "report.css") (report-file "print.css"))
                                    (report-file "report.pdf")
                                    :bibliography *bibliography*)
          (tt-book:write-epub html
                              (list (report-file "report.css"))
                              (report-file "report.epub")
                              :title "The Ledbetter Effect"
                              :language "en-GB"
                              :identifier "urn:uuid:5d2f7c3e-8a41-4b6e-9f0d-3c1e2a7b9d40"
                              :creator "Lowell Calhoun"
                              :bibliography *bibliography*))))
```

You don't write `report.html` any more; `build` writes it, and you can open it in a browser to see the report as HTML.  The EPUB's identifier is a *UUID*, a number that's meant to be unique in the world, written as a `urn:uuid:`; make your own for each book, with a UUID generator, or `uuidgen` on the command line, and keep it for every edition of that book.

##### In the REPL

```lisp
(load "build.lisp")

(build)
```

##### What You Should See

```lisp
* (load "build.lisp")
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
[package typeset-book]...
T

* (build)
(8 #P"/home/you/ledbetter/report.epub")
```

`build` returns the number of pages in the PDF, and the pathname of the EPUB.

##### On the Command Line

`unzip -l` lists the files in a ZIP file, in order, without unpacking it:

```
$ unzip -l report.epub
$ java -jar ~/epubcheck-5.4.0/epubcheck.jar report.epub 2>&1 | tail -4
```

##### What You Should See

```
$ unzip -l report.epub
Archive:  report.epub
  Length      Date    Time    Name
---------  ---------- -----   ----
       20  2026-12-31 14:17   mimetype
      244  2026-12-31 14:17   META-INF/container.xml
     1233  2026-12-31 14:17   OEBPS/content.opf
      896  2026-12-31 14:17   OEBPS/nav.xhtml
    12094  2026-12-31 14:17   OEBPS/content.xhtml
     2920  2026-12-31 14:17   OEBPS/report.css
   380132  2026-12-31 14:17   OEBPS/fonts/DejaVuSerif.ttf
   356088  2026-12-31 14:17   OEBPS/fonts/DejaVuSerif-Bold.ttf
   345996  2026-12-31 14:17   OEBPS/fonts/DejaVuSerif-Italic.ttf
   347460  2026-12-31 14:17   OEBPS/fonts/DejaVuSerif-BoldItalic.ttf
   705684  2026-12-31 14:17   OEBPS/fonts/DejaVuSans-Bold.ttf
   340712  2026-12-31 14:17   OEBPS/fonts/DejaVuSansMono.ttf
---------                     -------
  2493479                     12 files

$ java -jar ~/epubcheck-5.4.0/epubcheck.jar report.epub 2>&1 | tail -4
No errors or warnings detected.
Messages: 0 fatals / 0 errors / 0 warnings / 0 infos

EPUBCheck completed
```

`mimetype` is the first entry, and it's 20 bytes long, the length of `application/epub+zip`, since it's stored, not compressed.  EPUBCheck 5.4.0 checks an EPUB 3 publication against the latest rules it knows, which are EPUB 3.4's, and found nothing wrong.  Open the EPUB in an e-reader, and tap a footnote's number, or an entry in the index.

##### In the REPL

```lisp
(asdf:test-system "cl-typesetting")
```

##### What You Should See

```lisp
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
 Did 100 checks.
    Pass: 100 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

#### Stage 10: Book Design and Self-Publishing

Your typesetter can do everything the report needs now, and the last stage is about the report itself: designing it as a book, publishing it from one function, and checking it the way a printer and a retailer will.  Then you'll publish the typesetter, too.

Book design, for a technical report, is mostly a matter of restraint.  The report is A5, a common trim size for reports and short books, set in one serif face for the text and one sans-serif face for the headings, at a size that's comfortable to read on that page, with margins that leave room for the reader's thumbs.  The *front matter* comes before the body, in Roman numerals: the title page, the *colophon* on its back, which says who made the book and how, and the contents page, on a recto.  cl-typesetting's licence asks, though it doesn't require, that a program which uses it say "Document(s) generated with cl-pdf/cl-typesetting" somewhere, such as on a page of credits; a book's colophon is exactly that page, so the report's says so, in its own words.

The whole pipeline, from markup to both outputs, belongs in one function, so that publishing a new edition is one call, and nothing about it depends on remembering the steps.  And before you upload anything, check it yourself.  Print-on-demand services publish their own requirements for the PDFs they print, and they differ, but two checks are close to universal: every font has to be embedded, and every page has to be the trim size of the book you've ordered, since the printer can't guess how to fit a page of another size.  E-book retailers expect an EPUB that EPUBCheck accepts.  So `publish` will check the pages it has just laid out for both of those things, and run EPUBCheck on the EPUB, and tell you what it found.

##### In the File

In `book/`, create `book.lisp`:

```lisp
;;; Copyright (c) 2026 Your Name.  See license.txt for the details.

;;; A book: everything needed to publish it, and one function that
;;; turns its markup into a PDF for the printer and an EPUB for
;;; e-readers, and checks both before they're uploaded.

(in-package :typeset-book)

(defclass book ()
  ((title :initarg :title :reader book-title
          :documentation "The book's title.")
   (author :initarg :author :reader book-author
           :documentation "The book's author.")
   (language :initarg :language :initform "en" :reader book-language
             :documentation "The book's language tag, such as \"en-GB\".")
   (identifier :initarg :identifier :reader book-identifier
               :documentation "A unique identifier for the e-book: a urn:uuid: or an ISBN.")
   (directory :initarg :directory :reader book-directory
              :documentation "The folder that holds the book's files.")
   (markup :initarg :markup :initform "book.md" :reader book-markup
           :documentation "The name of the file holding the book's text, in the markup.")
   (template :initarg :template :initform "template.html" :reader book-template
             :documentation "The name of the HTML file that the text goes into.")
   (stylesheets :initarg :stylesheets :initform '("book.css") :reader book-stylesheets
                :documentation "The names of the style sheets for every output.")
   (print-stylesheets :initarg :print-stylesheets :initform '("print.css")
                      :reader book-print-stylesheets
                      :documentation "The names of the style sheets for print only.")
   (bibliography :initarg :bibliography :initform '() :reader book-bibliography
                 :documentation "The works the book may cite.")
   (trim-size :initarg :trim-size :initform nil :reader book-trim-size
              :documentation "The width and height of the printed page in points, as a
list, which every page of the PDF must have, or NIL not to check."))
  (:documentation "A book, ready to be published as a PDF and as an EPUB."))

(defun book-file (book name)
  "The pathname of BOOK's file called NAME."
  (merge-pathnames name (book-directory book)))

(defun read-text (pathname)
  "The contents of the file at PATHNAME, as UTF-8 text."
  (uiop:read-file-string pathname :external-format :utf-8))

(defun book-html (book)
  "BOOK's text, turned from its markup into HTML and put into its template."
  (fill-template (read-text (book-file book (book-template book)))
                 (markup-to-html (read-text (book-file book (book-markup book))))))

;;; Checking the PDF

(defun line-fonts (item)
  "The fonts that ITEM, a line item, sets text in."
  (let ((fonts '()))
    (flet ((note (style)
             (when (and (typep style 'typeset::text-style) (typeset::font style))
               (pushnew (typeset::font style) fonts))))
      (note (typeset-css::item-text-style item))
      (mapc #'note (typeset::boxes (typeset-css::item-line item))))
    fonts))

(defun page-lines (page)
  "Every line item on PAGE: in its body, its floats, its columns and its footnotes."
  (labels ((lines (items)
             (loop for item in items
                   append (typecase item
                            (typeset-css::line-item (list item))
                            (typeset-css::float-item (lines (typeset-css::float-items item)))
                            (typeset-css::placed-columns
                             (loop for column in (typeset-css::placed-columns item)
                                   append (lines column)))))))
    (append (lines (typeset-css::page-top-floats page))
            (lines (typeset-css::page-items page))
            (lines (typeset-css::page-bottom-floats page))
            (loop for footnote in (typeset-css::page-footnotes (typeset-css::page-items page))
                  append (typeset-css::footnote-items footnote)))))

(defun embedded-font-p (font)
  "True if FONT is embedded in the PDF: cl-pdf embeds every TrueType
font it loads, and none of the PDF standard fonts."
  (typep (pdf::font-metrics font) 'pdf::ttu-font-metrics))

(defun margin-box-fonts (page root-style)
  "The fonts that the margin boxes of PAGE set text in, whose styles
inherit from ROOT-STYLE, as draw-margin-boxes draws them."
  (loop for box-name in typeset-css::*margin-box-names*
        for declarations = (typeset-css::margin-box-declarations
                            (typeset-css::page-context page) box-name)
        for style = (when declarations
                      (typeset-css::style-from-declarations declarations root-style))
        when (and style (typeset-css:style-value style "content"))
          collect (typeset-css::resolve-font style)))

(defun check-pages (pages trim-size &optional root-style)
  "Check PAGES as a print-on-demand service would, and return a list of
problems, each a string: fonts that aren't embedded, in the pages' text
or, if ROOT-STYLE is given, in their margin boxes, and pages whose size
isn't TRIM-SIZE, if it isn't NIL."
  (let ((problems '()) (fonts '()))
    (dolist (page pages)
      (dolist (line (page-lines page))
        (dolist (font (line-fonts line))
          (pushnew font fonts)))
      (when root-style
        (dolist (font (margin-box-fonts page root-style))
          (pushnew font fonts)))
      (when trim-size
        (let ((geometry (typeset-css::page-geometry (typeset-css::page-context page))))
          (unless (and (= (first trim-size) (typeset-css::page-width geometry))
                       (= (second trim-size) (typeset-css::page-height geometry)))
            (push (format nil "Page ~D is ~A by ~A points, not ~A by ~A."
                          (typeset-css::page-number page)
                          (typeset-css::page-width geometry) (typeset-css::page-height geometry)
                          (first trim-size) (second trim-size))
                  problems)))))
    (dolist (font fonts)
      (unless (embedded-font-p font)
        (push (format nil "The font ~A isn't embedded." (pdf::name font)) problems)))
    (nreverse problems)))

;;; Checking the EPUB

(defparameter *epubcheck-command* '("java" "-jar" "epubcheck.jar")
  "The command that runs EPUBCheck, as a list of strings, before the
file to check.")

(defun check-epub (file)
  "Run EPUBCheck on FILE.  Return true if it found no errors, and its
report.  If EPUBCheck can't be run, return NIL and say why."
  (handler-case
      (multiple-value-bind (output error-output status)
          (uiop:run-program (append *epubcheck-command* (list (namestring file)))
                            :output :string :error-output :string :ignore-error-status t)
        (values (zerop status) (concatenate 'string output error-output)))
    (error (condition)
      (values nil (format nil "EPUBCheck couldn't be run: ~A" condition)))))

;;; Publishing

(defun publish (book)
  "Publish BOOK: turn its markup into HTML, typeset that into a PDF for
print and package it as an EPUB, in BOOK's directory, named after its
markup file.  Check both, and return the PDF's problems, as a list of
strings, and EPUBCheck's verdict and report."
  (let* ((html (book-html book))
         (name (pathname-name (book-markup book)))
         (pdf (book-file book (make-pathname :name name :type "pdf")))
         (epub (book-file book (make-pathname :name name :type "epub")))
         (css-files (mapcar (lambda (name) (book-file book name)) (book-stylesheets book)))
         (print-files (mapcar (lambda (name) (book-file book name)) (book-print-stylesheets book))))
    (let* ((typeset-css::*stylesheets*
             (typeset-css::load-stylesheets
              (mapcar (lambda (file)
                        (cons (read-text file) (make-pathname :name nil :type nil :defaults file)))
                      (append css-files print-files))))
           (typeset-css::*font-faces* (typeset-css::document-font-faces typeset-css::*stylesheets*))
           (typeset-css::*page-rules* (typeset-css::document-page-rules typeset-css::*stylesheets*)))
      (multiple-value-bind (pages root-style)
          (typeset-css::layout-pages html (book-bibliography book))
        (typeset-css::write-pages pages pdf root-style)
        (let ((problems (check-pages pages (book-trim-size book) root-style)))
          (write-epub html css-files epub
                      :title (book-title book) :language (book-language book)
                      :identifier (book-identifier book) :creator (book-author book)
                      :bibliography (book-bibliography book))
          (multiple-value-bind (valid report) (check-epub epub)
            (values problems valid report)))))))
```

A `book` holds everything `publish` needs to know, by name, relative to the book's folder.  `publish` lays out the pages once, with `layout-pages`, and uses them both to write the PDF and to check it, so that what it checks is exactly what it wrote.  `check-pages` collects the font of every line, including those in floats, columns and footnotes, and of every margin box, which `margin-box-fonts` styles exactly as `draw-margin-boxes` does, and reports each one that isn't embedded, and each page whose size isn't the trim size.  The margin boxes are easy to forget, since they're drawn after everything else, and they're where an unembedded font is most likely to hide: a page number styled from the root element, when the fonts were set on `body`, comes out in Times.  `check-epub` runs EPUBCheck with UIOP's `run-program`, and returns its verdict, and if EPUBCheck can't be run at all, because Java isn't installed, say, it says so rather than signalling an error, since a missing tool doesn't mean that the book is wrong.

In `book/package.lisp`, export them, by replacing the `defpackage`:

```lisp
(defpackage :typeset-book
  (:nicknames :tt-book)
  (:use :common-lisp)
  (:local-nicknames (:zippy :org.shirakumo.zippy))
  (:export #:markup-to-html #:fill-template
           #:write-epub
           #:book #:publish #:check-pages #:check-epub #:*epubcheck-command*))
```

In `cl-typesetting.asd`, add `(:file "book")` to the components of `cl-typesetting/book`, after `epub`.  At the end of `tests/book.lisp`, add:

```lisp
(test print-checks
  "The checks find fonts that aren't embedded and pages of the wrong size."
  (let ((pages (report-pages "<html><body><p>Text</p></body></html>" "@page { size: A5 }")))
    (is (equal '("The font times-roman isn't embedded.")
               (typeset-book:check-pages pages '(420 595))))
    (is (= 2 (length (typeset-book:check-pages pages '(432 648)))))))

(test margin-box-fonts-are-checked
  "The checks find a margin box set in a font that isn't embedded."
  (let* ((typeset-css::*stylesheets*
           (typeset-css::load-stylesheets
            (list "@page { size: A5; @bottom-center { content: counter(page) } }")))
         (typeset-css::*font-faces* '())
         (typeset-css::*page-rules* (typeset-css::document-page-rules
                                     typeset-css::*stylesheets*))
         (document (plump:parse "<html><body><p>Text</p></body></html>"))
         (pages (typeset-css::paginate
                 (typeset-css::vertical-list (typeset-css::document-blocks document))))
         (root-style (typeset-css::compute-style (typeset-css::html-element document)
                                                 nil typeset-css::*stylesheets*)))
    (is (equal '("The font times-roman isn't embedded.")
               (typeset-book:check-pages pages '(420 595) root-style)))))

(test epub-check-without-epubcheck
  "check-epub says so when it can't run EPUBCheck."
  (let ((typeset-book:*epubcheck-command* '("no-such-command-for-epubcheck")))
    (multiple-value-bind (valid report) (typeset-book:check-epub "nothing.epub")
      (is (null valid))
      (is (search "couldn't be run" report)))))
```

Now design the report as a book.

##### In the File

In `template.html`, add a colophon after the title page:

```html
<section class="colophon">
<p>A report from the research laboratory of the Citadel, prepared for Major Whitey Ardmore by Colonel Lowell Calhoun, Director of Research.</p>
<p>Set in DejaVu Serif and DejaVu Sans.  Typeset with cl-typesetting and cl-pdf, from HTML and CSS written in Common Lisp.</p>
</section>
```

In `report.css`, replace the rules from `.title-page, .contents` to `.contents`, so that the colophon is front matter, on the back of the title page, and the contents page starts on a recto:

```css
.title-page, .colophon, .contents {
  page: front;
}

.colophon {
  break-before: page;
}

.colophon p {
  font-size: 7.5pt;
  text-align: left;
  text-indent: 0;
  margin: 0 0 0.5em 0;
}

.contents {
  break-before: right;
}
```

In `~/ledbetter/`, create `publish.lisp`, which replaces `build.lisp`; you can delete `build.lisp` now:

```lisp
;;; Publish the Ledbetter Report, as a PDF for print and an EPUB.

(ql:quickload "cl-typesetting/book")

(defparameter *here*
  (make-pathname :name nil :type nil :defaults (or *load-truename* *default-pathname-defaults*))
  "The folder that holds the report.")

(load (merge-pathnames "bibliography.lisp" *here*))

(typeset:add-hyphenation-exception "Led-bet-ter" :british)

(defparameter *report*
  (make-instance 'tt-book:book
                 :title "The Ledbetter Effect"
                 :author "Lowell Calhoun"
                 :language "en-GB"
                 :identifier "urn:uuid:5d2f7c3e-8a41-4b6e-9f0d-3c1e2a7b9d40"
                 :directory *here*
                 :markup "report.md"
                 :stylesheets '("report.css")
                 :print-stylesheets '("print.css")
                 :bibliography *bibliography*
                 :trim-size '(420 595))
  "The Ledbetter Report.")
```

The report's trim size is A5, which `*page-sizes*` gives in whole points, 420 by 595, so that's the size `check-pages` checks for.

##### In the REPL

`publish` runs EPUBCheck with `*epubcheck-command*`, which assumes `epubcheck.jar` is in the folder your Lisp is running in, so point it at your copy first:

```lisp
(load "publish.lisp")

(setf tt-book:*epubcheck-command*
      (list "java" "-jar" (namestring (merge-pathnames "epubcheck-5.4.0/epubcheck.jar"
                                                       (user-homedir-pathname)))))

(tt-book:publish *report*)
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
[package typeset-book]...
T

* (setf tt-book:*epubcheck-command*
        (list "java" "-jar" (namestring (merge-pathnames "epubcheck-5.4.0/epubcheck.jar"
                                                         (user-homedir-pathname)))))
("java" "-jar" "/home/you/epubcheck-5.4.0/epubcheck.jar")

* (tt-book:publish *report*)
NIL
T
"Validating using EPUB version 3.4 rules.
No errors or warnings detected.
Messages: 0 fatals / 0 errors / 0 warnings / 0 infos

EPUBCheck completed
"
```

`publish` found no problems with the PDF, an empty list, and EPUBCheck accepted the EPUB, which it checked against EPUB 3.4's rules, the latest it knows.

##### On the Command Line

```
$ pdfinfo report.pdf | grep -E 'Pages|Page size'
```

##### What You Should See

```
$ pdfinfo report.pdf | grep -E 'Pages|Page size'
Pages:           10
Page size:       420 x 595 pts (A5)
```

The report is ten pages: the title page, the colophon, the contents page, a blank page so that the body starts on a recto, and six pages of the report itself.  Open the PDF and the EPUB side by side, and you'll see one report, in two forms, from one source.

Now compare your pages against another engine's.  WeasyPrint is the easiest of the open-source engines from the Case Study to install, with `pip install weasyprint` if you have Python, and it reads the same HTML and CSS.  `publish` doesn't write the HTML it typesets to a file, as `build` did, so write it yourself, to `report.html`, which links to `report.css`; WeasyPrint's `-s` option adds `print.css`.

##### In the REPL

```lisp
(with-open-file (out "report.html" :direction :output :if-exists :supersede
                                   :external-format :utf-8)
  (write-string (tt-book::book-html *report*) out)
  (truename out))
```

##### What You Should See

```lisp
* (with-open-file (out "report.html" :direction :output :if-exists :supersede
                                     :external-format :utf-8)
    (write-string (tt-book::book-html *report*) out)
    (truename out))
#P"/home/you/ledbetter/report.html"
```

`book-html` isn't exported, since writing the HTML out is something you'll only do to compare engines, or to look at it in a browser.

##### On the Command Line

```
$ weasyprint -s print.css report.html weasyprint.pdf
```

WeasyPrint 70.0 typesets the report in ten pages too, and the differences between the two PDFs are a map of where each engine stands.  It warns that it doesn't know `text-wrap-style` or `hyphenate-limit-lines`, and that `float: top` isn't a value it understands, so its lines are broken first fit, and the table stays where it is in the text.  It leaves the contents page and the index empty, since your typesetter fills those in as it lays the report out, and they aren't in `report.html`.  It numbers the body's first page 5, because it doesn't reset the page counter where `main` starts, as yours does.  On the other hand, it embeds only the characters that the report uses from each font, a *subset*, and its A5 is exact, 419.528 by 595.276 points, where yours is rounded.  None of these is a reason to prefer one engine to the other; each is a place where the specifications leave room, or where one engine has done more than the other so far.  Run the comparison again whenever you change your fork, and with Prince's free licence too, if you can.

Last, publish your fork, so that other Lispers can use it.  Its licence stays cl-typesetting's, with your name added beside Marc Battyani's, and its README says what it adds, how to load it, and how to run its tests.

##### In the File

In `license.txt`, add a line after Marc Battyani's copyright notice:

```
 * Copyright (c) 2002-2021 Marc Battyani.  All rights reserved.
 * Portions copyright (c) 2026 Your Name.
```

In your fork, create `README.md`:

```markdown
# cl-typesetting, with HTML and CSS

This is a fork of Marc Battyani's [cl-typesetting](https://github.com/mbattyani/cl-typesetting),
a typesetting system in Common Lisp, which adds:

* optimal line breaking, after Knuth and Plass, with hyphenation limits;
* hyphenation controlled by CSS, with exceptions and Spanish patterns;
* ligatures, TrueType fonts from `@font-face` rules, and small capitals;
* `cl-typesetting/css`, which typesets HTML styled with CSS, following
  the CSS Paged Media, Generated Content for Paged Media, Fragmentation
  and Multi-column Layout modules: pages, margin boxes, running headers,
  counters, footnotes, page floats, columns, widows and orphans, leaders
  and cross-references;
* tables of contents, citations, bibliographies and indexes;
* `cl-typesetting/book`, which turns a book written in Markdown, with a
  few extensions, into a PDF for print and an EPUB 3.3 file, and checks both.

## Loading

    (ql:quickload "cl-typesetting/book")

The fork depends on `cl-pdf-parser` as well as `cl-pdf`, since `cl-pdf`
calls a function that only `cl-pdf-parser` defines.

## Tests

    (asdf:test-system "cl-typesetting")

The tests that need a TrueType font look for `tests/fonts/DejaVuSerif.ttf`,
and are skipped if it isn't there.

## Licence

The fork keeps cl-typesetting's BSD-style licence; see `license.txt`.
The original code is copyright Marc Battyani; the additions are
copyright their author.
```

##### In the REPL

```lisp
(asdf:test-system "cl-typesetting")
```

##### What You Should See

```lisp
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
 Did 105 checks.
    Pass: 105 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

Commit your work, and push it to your fork on GitHub.  To make it easy to install, you can ask Ultralisp, from Exercise 1.12.17, to follow your fork, so that anyone can load it with `ql:quickload` after adding the Ultralisp dist, as Chapter 2.29 describes.  Your fork can't go into Quicklisp under cl-typesetting's name, since that name belongs to the original; the way to get your changes into Quicklisp is to propose them upstream, as pull requests to Marc Battyani's repository, one feature at a time, and the two fixes that belong in cl-pdf, its missing `extended-ascii-p` and its descenders, as pull requests to cl-pdf's own repository, since they help everyone who uses cl-pdf, with or without cl-typesetting.

<ul class="pager">
  <li class="previous"><a href="/book/3-02-01-publishing-open-standards/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-02-03-ledbetter-report/">Next &raquo;</a><li>
</ul>
