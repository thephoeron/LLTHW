<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-02-00-typesetting/">Typesetting</a></li>
  <li class="active">The Ledbetter Report</li>
</ol>

## Example Implementation 3.2.3

# The Ledbetter Report

At the end of Project 3.2.2, your fork of cl-typesetting has about 4,300 new lines of Lisp, in two new systems and two new files in the core, with their tests, besides the changes to `typo.lisp`, `hyphenation.lisp`, `defpackage.lisp` and `cl-typesetting.asd`:

```
cl-typesetting/
  knuth-plass.lisp       optimal line breaking, with limits on hyphens in a row
  hyphenation.lisp       hyphens, soft hyphens, exceptions and Spanish patterns
  typo.lisp              put-string, with ligatures
  css/package.lisp       the typeset-css package, tt-css
  css/syntax.lisp        the CSS tokenizer and parser, specificity and @media
  css/cascade.lisp       properties, the user agent's style sheet, and the cascade
  css/hyphens.lisp       hyphens, hyphenate-limit-chars and -lines, and lang
  css/fonts.lisp         @font-face, the descender fix, ligatures and small capitals
  css/generated.lisp     content, counters, named strings and target-counter()
  css/fragment.lisp      breaks, widows and orphans, footnotes, floats and columns
  css/flow.lisp          styled HTML into blocks of cl-typesetting's boxes
  css/paged.lisp         @page rules, page geometry and margin boxes
  css/pages.lisp         lines, the vertical list, pagination, drawing, passes
  css/references.lisp    anchors, leaders, contents, citations and the index
  book/package.lisp      the typeset-book package, tt-book
  book/markup.lisp       Markdown with extensions, and templates
  book/epub.lisp         EPUB 3.3: the content, the package and the container
  book/book.lisp         the book class, the checks, and publish
  tests/                 one file of tests for each stage
  README.md
```

The report itself is about six hundred lines: `report.md`, `template.html`, `report.css` and `print.css`, `bibliography.lisp` and `publish.lisp`, and the DejaVu fonts it uses.

### How a Document Travels

`publish` turns the report into its two outputs in eight steps, and each step is one part of the fork:

1. `markup-to-html`, in `book/markup.lisp`, turns the extensions in `report.md` into HTML, and the rest of it, with 3bmd, from Markdown into HTML, and `fill-template` puts that HTML into `template.html`.
2. `load-stylesheets` parses the style sheets, the user agent's first, then `report.css` and `print.css`; `document-font-faces` loads every font that an `@font-face` rule names, and `document-page-rules` reads the `@page` rules.
3. `layout-pages` starts a pass: Plump reads the HTML, and `prepare-document` fills in the contents, the citations, the bibliography and the index, the last with the pages from the pass before.
4. `document-blocks` walks the tree, computing each element's style with the cascade, and turns every block-level element into a block of cl-typesetting's boxes, with its generated content, its markers, its footnotes and its anchors.
5. `vertical-list` breaks each block into lines, with Knuth and Plass's algorithm wherever `text-wrap-style` is `pretty`, and stacks them, with the space between blocks, and the markers for page names, breaks, named strings and anchors.
6. `paginate` fills the pages, keeping widows, orphans and headings with their neighbours, and placing floats, footnotes and columns.  If any anchor landed on a different page from the pass before, `layout-pages` goes back to step 3.
7. `write-pages` draws every page with cl-pdf, its margin boxes last, and `check-pages` checks the same pages for fonts and trim size.
8. `write-epub` takes the same HTML, replaces the footnotes and the index with EPUB's own forms of them, and writes the container, which `check-epub` hands to EPUBCheck.

### How It Meets the Requirements

* **HTML and CSS in, following the specifications for paged media.**  The parser follows CSS Syntax Level 3, from Stage 2, and the cascade follows CSS's own rules for origin, importance, specificity and order.  Pages, margin boxes, page selectors and named pages come from Stage 6, page breaks, footnotes, floats and columns from Stage 7, and contents pages and cross-references from Stage 8.
* **Quality comparable to LaTeX.**  Each row of the comparison in Case Study 3.2.1 is now filled in, except tables:
    * *Line breaking*: Knuth and Plass's algorithm, from Stage 3, chosen with `text-wrap-style: pretty`.
    * *Hyphenation*: Liang's patterns, controlled by `hyphens` and the `hyphenate-limit-` properties, with exceptions, Spanish, and a limit on hyphenated lines in a row, from Stage 4.
    * *Fonts*: TrueType fonts from `@font-face`, embedded, with kerning, the five common ligatures and synthesized small capitals, from Stage 5.
    * *Contents, section numbers and lists*: CSS counters, `::before` and `::marker`, from Stage 6, and the contents page, from Stage 8.
    * *Index, bibliography, footnotes, floats and columns*: Stages 7 and 8.
    * *Mathematics*: MathML Core, if you do Extra Credit Project 3.2.4.
    * *Input*: HTML, or the markup of Stage 9, and TeX's notation for mathematics, if you do Extra Credit Project 3.2.5.
* **Two outputs from one source.**  `publish` writes a PDF whose fonts are all embedded and whose pages are all the trim size, and an EPUB 3.3 file that EPUBCheck accepts, from Stages 9 and 10.
* **A plain markup.**  Markdown, with footnotes, citations, index entries and fenced divs, from Stage 9.
* **Tests that check the layout.**  Most of the tests check lines, pages or boxes, and the rest check the parser, the markup and the EPUB container, without anyone having to look at a page:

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

* **Published as a fork, under cl-typesetting's licence.**  Marc Battyani's notice stays in every file he wrote, and in `license.txt`, with yours beside it, from Stage 10; your own files carry your notice, and none of it is in the report, apart from the colophon's credit, which the licence asks for but doesn't require.

### Where It Stands Against the Specifications

Your typesetter follows a useful part of each specification, and leaves out a good deal more.  These are the gaps you'll meet first, roughly in the order you're likely to meet them:

* **Selectors and values.**  Selectors are whatever CLSS can match, apart from pseudo-elements, which your parser takes off first.  Values have no `calc()`, no custom properties, and no colours at all, since the report is black on white.
* **Counters are flat.**  CSS scopes a counter to the element that resets it and its descendants, so that nested lists each count from 1; yours keeps one value for each counter name in the whole document, which is enough for a report, but not for nested lists.
* **Pages of the same name have the same width.**  `vertical-list` breaks every line to the width of a right-hand page with its page name, so on the report's versos, whose margins are mirrored, the lines are the same width as on the rectos, which happens to be right; a design whose left and right text areas differ in width would set the wrong width on one side.
* **Columns don't balance across pages, or keep widows out.**  As you saw in Stage 7, the glossary's last line goes to a page of its own.
* **Footnotes never split**, as Generated Content for Paged Media allows them to when a long one doesn't fit; a footnote too tall for the page would overfill it.
* **Page floats are only `top` and `bottom`**, of CSS Page Floats, which is itself an early draft.
* **Tables aren't supported in HTML at all.**  cl-typesetting has tables of its own, in `tables.lisp`, and bringing them into the CSS module, with `display: table` and its relatives, is the largest single piece of work left.
* **A5 is rounded to whole points**, 420 by 595, where WeasyPrint's is 419.528 by 595.276, which is 148 by 210 millimetres exactly.  A printer that checks trim sizes to the hundredth of a point would reject yours.

### Improving It

The fork works, and it typesets the report well, but it's a long way from finished.  Here are some places to start, roughly from the smallest change to the largest:

* **Make the page sizes exact.**  Give `*page-sizes*` the ISO sizes in millimetres, converted with `*points-per-unit*`, rather than in rounded points.
* **Say when the passes don't settle.**  `layout-pages` stops quietly after `*maximum-passes*` passes; warn, as LaTeX does, when the references may still be wrong.
* **Subset the fonts.**  cl-pdf embeds every font whole; write only the glyphs the document uses, as WeasyPrint does, and the PDF will be much smaller.
* **Fix the problems upstream.**  Propose the fix for `extended-ascii-p` and for the descenders to cl-pdf, and Knuth and Plass's algorithm, the hyphenation exceptions and the ligatures to cl-typesetting, each as a pull request of its own.
* **Scope the counters**, so that nested lists number themselves, and **balance columns across pages**, with widows and orphans in each column.
* **Read OpenType features.**  A reader for OpenType's GSUB table would give you a font's own ligatures, real small capitals, old-style figures, and every other feature a good font has, instead of the five Unicode ligatures and synthesized capitals.
* **Let ligatures and hyphens coexist**, as TeX does, by keeping both forms of a word until the lines are broken.
* **More hyphenation languages.**  TeX's pattern files cover dozens of languages, and each one is a call to `define-language` once the file is in `hyphen-patterns/`.
* **Right-to-left scripts**, such as Arabic and Hebrew, need the Unicode bidirectional algorithm, and shaping, which is a large project of its own.
* **Accessibility.**  PDF/A and *tagged PDF*, which marks the structure of a document so that a screen reader can follow it, and EPUB's accessibility metadata.
* **Tables**, from `tables.lisp` into the CSS module, and **more of CSS** generally: colours, borders, backgrounds and images, and `calc()`.

Where this approach goes next is the EigenLisp project, which plans to support print through the same open standards, HTML and CSS for paged media in and PDF and EPUB out, as part of its own libraries, rather than through a fork of a library that was written before most of these specifications existed.

<ul class="pager">
  <li class="previous"><a href="/book/3-02-02-finishing-cl-typesetting/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-02-04-mathml-core/">Next &raquo;</a><li>
</ul>
