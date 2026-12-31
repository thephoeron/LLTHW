<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">Typesetting</li>
</ol>

## Chapter 3.2

# Typesetting

> TODO(epigraph): <em>Sixth Column</em>, Ch. 5, p. 68, "They made a good team.".
> <footer>Robert A. Heinlein, <em>Sixth Column</em></footer>

<!-- Outline current as of 2026-12-31, in the Case Study and Project format (STYLE.md, Section 9).  Revised on 2026-12-31 (Step A) to typeset from open standards: HTML and CSS in, PDF and EPUB out.  Standards status, checked on 2026-12-31: CSS Paged Media Level 3 (Working Draft, 2023-09-14), CSS Generated Content for Paged Media (Working Draft), CSS Fragmentation Level 3 (Candidate Recommendation, 2016), CSS Text Level 4 (Working Draft), XSL-FO 1.1 (Recommendation, 2006; its working group closed on 2013-07-24), EPUB 3.3 (Recommendation, 2023, updated since), MathML Core (Candidate Recommendation Snapshot, 2025-06-24).

Libraries, checked on 2026-12-31: cl-typesetting's latest commit is still 86eba98 (2021-04-13), and cl-pdf's is still 0a1cd33 (2023-06-19), both under BSD-style licences, and both in the 2026-12-26 Quicklisp dist; 3bmd (MIT) is active.  The two Quicklisp releases don't work together on SBCL 2.7.0 as they stand: cl-pdf's pdf.lisp calls EXTENDED-ASCII-P, which is only defined in the separate cl-pdf-parser system, so typesetting fails until cl-pdf-parser is loaded too; with it loaded, cl-typesetting produced a justified PDF page.  Quicklisp has no CSS parser (cl-css and css-lite generate CSS; clss and css-selectors match selectors), so the reader writes one, following CSS Syntax Level 3.  Plump, CLSS and Zippy are in the dist; their licences, and those of the engines in the Case Study, are to be checked from their own sources when drafting.

The comparison against LaTeX is the one in the Writing Plan, checked against the source on 2026-11-29.  Regular chapters it builds on: 1.11 (macros), 1.12 (local projects), 1.14 (hash tables), 1.18 (FORMAT, including Roman numerals in 1.18.11), 1.20 (tests), 1.21 (regular expressions and pattern matching), 1.25 (binary streams, and CRC-32 for ZIP in 1.25.12), 1.27 (logic and advanced maths), 1.29 (domain-specific languages), 2.4 and 2.13 (memoization, in 2.4.20 and 2.13.5), 2.5 (CLOS) and 2.29 (packaging libraries). -->

<!-- Code examples take their names from Sixth Column (STYLE.md, Section 4): the sample book is a technical report from the research laboratory of the Citadel on the Ledbetter Effect, by Colonel Lowell Calhoun, its director of research, for Major Whitey Ardmore.  The names were checked against the Heinlein Society's concordance on 2026-12-31. -->

The Web and plain text aren't the only document formats you can target with Common Lisp.  You can generate code for the TeX typesetting system, and descendants of it such as LaTeX, and leave the hard work to them; or you can typeset your documents natively from within Lisp, using the `cl-typesetting` and `cl-pdf` libraries.

There's a third way, too, and it's the one this chapter takes.  The W3C has spent two decades describing print in open standards: CSS has modules for pages, page breaks, footnotes, running headers, cross-references and hyphenation, and EPUB packages the same HTML and CSS as an e-book.  Write your book once in HTML, style it with CSS, and a typesetter that follows these standards can turn it into a PDF for the printer and an EPUB for e-readers, the two channels that self-publishing needs.  Commercial typesetters already work this way, and so do several open-source ones, so you can compare your work against both.

`cl-typesetting` gives you a sound base for such a typesetter: boxes and glue, hyphenation, tables, and cross-references that are resolved over several passes.  Next to LaTeX, though, it's unfinished.  It breaks each line at the last place that fits, instead of looking for the best set of breaks for the whole paragraph, and it has no footnotes, floats, indexes or bibliographies at all.

In this chapter, you'll finish it.  You'll work on your own fork of the library, one stage at a time, until it can read HTML and CSS and typeset a whole book from them, with the line breaking, typography and references that you would expect from LaTeX, and package the same book as an EPUB, so that you can focus entirely on your writing.  The EigenLisp project plans to take the same approach to print, building on open standards rather than inventing its own formats.

This chapter contains:

* Case Study 3.2.1: Publishing with Open Standards
* Project 3.2.2: Finishing cl-typesetting
* Example Implementation 3.2.3: The Ledbetter Report
* Extra Credit Project 3.2.4: Mathematics with MathML Core
* Extra Credit Project 3.2.5: Mathematics in TeX's Notation

## Case Study 3.2.1

**Publishing with Open Standards**

* The problem: producing book-quality documents from code, data and markup, automatically and repeatably, for more than one channel at once, where a page layout program would have to be driven by hand for each.  What readers notice in a badly set page, even when they can't name it: loose lines, rivers of white space, widows and orphans, and mathematics that doesn't look like mathematics.
* How TeX solved it first: Knuth and Plass's line breaking, which chooses the breaks for a whole paragraph at once; Liang's hyphenation patterns; boxes, glue and penalties; and LaTeX's packages on top.  TeX's ideas run through every engine since, including the CSS specifications.
* The open standards for print, and where each stands, cited from the W3C's own publication histories:
    * **XSL-FO**, the W3C's first answer: a Recommendation since 2006, whose working group has since closed, though it's still in use in technical documentation
    * **CSS for paged media**: Paged Media, Generated Content for Paged Media, Fragmentation, Multi-column Layout, and Text Level 4 for line breaking and hyphenation; most of them still Working Drafts, which means the engines that follow them agree on the core and differ at the edges
    * **EPUB 3.3**, a W3C Recommendation, for e-books built from the same HTML and CSS
    * **MathML Core**, a Candidate Recommendation, for mathematics
* The engines, open-source and commercial side by side, each labelled at its first mention:
    * CSS paged media, open source: **WeasyPrint**, **Paged.js** and **Vivliostyle**
    * CSS paged media, commercial: **Prince** (YesLogic), **Antenna House Formatter** (which also reads XSL-FO) and **PDFreactor**, with prices linked rather than given
    * XSL-FO, open source: **Apache FOP**
    * Engines with their own input formats instead of a standard: **TeX** and **LaTeX**, **Typst** and **SILE**, for comparison
    * For checking e-books: **EPUBCheck**, the reference validator
    * In Lisp: **cl-pdf** and **cl-typesetting** (BSD-style), by Marc Battyani, which this chapter builds on; neither has changed upstream since 2021 and 2023, which is why you'll work on a fork
* In the second half, in the first person: why open standards are worth following even while they're still drafts (your source documents outlive any one engine, and you can check your output against others), where expertise matters in typesetting, which is mostly in knowing what a good page looks like and why, and why a typesetter in Lisp is worth having when others exist: your documents become Lisp data, which you can generate, transform and check with all of Common Lisp, in the same image as the program that produces them.  EigenLisp's plans for open standards, briefly, as the place where this approach goes next.

## Project 3.2.2

**Finishing cl-typesetting**

### Requirements

* Reads HTML and CSS, and typesets them following the CSS specifications for paged media: pages and margin boxes, page breaks, running headers, page counters, footnotes, floats, multiple columns, generated contents pages and cross-references, and hyphenation
* Typesets a book-length document with quality comparable to LaTeX: optimal line breaking, hyphenation, ligatures and kerning, widows and orphans kept out, an index, citations and a bibliography
* Adds each feature that cl-typesetting lacks, as listed in the Writing Plan's comparison
* Produces two outputs from one source: a PDF that a print-on-demand service accepts, with every font embedded, and an EPUB 3.3 file that EPUBCheck accepts
* Reads a plain markup syntax as well, by turning it into HTML first
* Has tests for each new feature that check the layout itself, not just that a file was written
* Published as the reader's own fork of cl-typesetting, keeping its BSD-style licence, and Marc Battyani's copyright notice beside the reader's own, in the source files and documentation (the licence asks nothing of the documents the typesetter produces)

### Tools

* SBCL with Quicklisp, ocicl or Ultralisp.  The library is portable Common Lisp; nothing in this Project is implementation-specific.
* Open source: **cl-typesetting** and **cl-pdf** (BSD-style), forked; **Plump**, for reading HTML; **CLSS**, for matching CSS selectors; **Zippy**, for writing EPUB's ZIP container; **3bmd** (MIT), for the markup; **FiveAM** (BSD), for the tests; **EPUBCheck**, for checking your EPUBs; any PDF viewer and any e-reader, to look at your output; and optionally **WeasyPrint**, to compare your pages against another engine's.
* Commercial: none needed.  Prince's free non-commercial licence is optional, to compare against a commercial engine.  A print-on-demand service, and an e-book retailer, if you publish the book in Stage 10 (any provider).

### Building It

#### Stage 1: Your Fork, and the Box-and-Glue Model

* Forking cl-typesetting, cloning it into `~/quicklisp/local-projects/`, so that Quicklisp loads your copy instead of the dist's (pointing back to Chapter 1.12), and keeping the licence and copyright notices
* The first fix: since cl-pdf's last commit, `pdf.lisp` calls `extended-ascii-p`, which is only defined in `cl-pdf-parser`, so your fork's system depends on `cl-pdf-parser` too, with a comment saying why (Robust Programming: a fix you can explain, not just one that works)
* How cl-typesetting sees a page, read from its own source: characters and boxes, glue that can stretch and shrink, penalties, the `compile-text` macro that builds them (pointing back to macros in Chapter 1.11 and DSLs in Chapter 1.29), and the CLOS classes underneath (pointing back to Chapter 2.5)
* A test harness of your own, with FiveAM, that typesets into boxes and checks the lines and pages they make, without opening a PDF (pointing back to Exercise 1.20.15 and Chapter 2.29)
* The Ledbetter Report's first page, set with the library as it stands, to measure each stage against

#### Stage 2: Reading HTML and CSS

* Reading HTML into a tree of nodes with Plump
* Reading CSS: a tokenizer and parser that follow the CSS Syntax specification, since no Lisp library parses CSS yet (pointing back to Chapter 1.21)
* Matching selectors against the tree with CLSS, and the cascade: specificity, inheritance, and computed values
* Turning styled HTML into cl-typesetting's boxes, so that the rest of the Project works on HTML input, and the Ledbetter Report's first page, rewritten in HTML and CSS

#### Stage 3: Knuth-Plass Line Breaking

* Why breaking each line at the last place that fits makes loose lines: the first-fit `fit-lines` in `layout.lisp`, whose own comment says it would need a complete rewrite
* Badness, demerits and feasible breakpoints: what Knuth and Plass's algorithm minimizes, explained from the paper, with the arithmetic worked by hand for one small paragraph
* The algorithm as dynamic programming over the breakpoints, with the active list it keeps, and how it relates to memoization (pointing back to Exercises 2.4.20 and 2.13.5)
* Replacing `fit-lines`, keeping the old one available, and choosing between them with CSS's `text-align` and `text-wrap-style`; comparing the two on the same paragraph, in tests and on the page
* Tolerance, looseness, and what to do when no set of breaks is good enough

#### Stage 4: Hyphenation, Revisited

* How Liang's patterns work, and the ones cl-typesetting already has, ported from TeX by Fabrice Popineau, for English, German, French and Spanish, chosen by the HTML `lang` attribute
* Hyphenation as a source of breakpoints for Knuth-Plass, controlled by CSS Text Level 4's `hyphens` and `hyphenate-limit-*` properties, including the limit on hyphenated lines in a row, which cl-typesetting's `to-do.txt` lists as unfinished
* Exceptions: words that the patterns get wrong, and a list of your own to fix them

#### Stage 5: Fonts and Typography

* What cl-pdf already does with Type 1 and TrueType fonts, and with kerning (pointing back to Chapter 1.25 for reading binary font files), and CSS's `@font-face` rules for choosing them
* Ligatures, which neither library has: fi, fl, ff, ffi and ffl, from a font's own tables when it has them, controlled by `font-variant-ligatures`, and why they're a substitution made before line breaking, not after
* Embedding every font, which print services and PDF/A require
* Small capitals, old-style figures, and the other details that tell a reader that someone cared, used with restraint

#### Stage 6: Pages

* CSS Paged Media's `@page` rules: page size, margins for a book's recto and verso pages, and named pages for the front matter, chapters and back matter
* Margin boxes, running headers that name the current chapter with `string-set`, and page counters, in Roman numerals for the front matter (pointing back to Exercise 1.18.11)
* Sections and numbering with CSS counters, and lists, brought into the core from `kw-extensions.lisp`, where they've only been an extension

#### Stage 7: Fragmentation, Footnotes, Floats and Columns

* Breaking content across pages, following CSS Fragmentation: `break-before`, `break-after` and `break-inside`, and widows and orphans, kept out with penalties, as TeX does
* Footnotes, as Generated Content for Paged Media describes them: an insertion that has to fit on the same page as the line that refers to it, and what to do when it doesn't
* Floats: figures and tables that the typesetter places at the top or bottom of a page, near where they're first mentioned
* Multiple columns, following CSS Multi-column Layout, and balancing the columns on a chapter's last page

#### Stage 8: Contents, Indexes, Citations and Bibliographies

* The table of contents, with `target-counter` and leaders, built from cl-typesetting's references, which are resolved over several passes
* An index: entries marked in the HTML, gathered in a hash table, sorted, and set with page ranges (pointing back to Chapter 1.14)
* Citations and a bibliography: entries kept as Lisp data, citations marked in the text, and a bibliography in one standard style, numbered or by author and year

#### Stage 9: One Source, Two Outputs

* Why a writer wants markup rather than HTML, and what 3bmd gives you: a parser for Markdown that produces HTML, extended for what Markdown doesn't have, such as footnotes, citations, index entries and figures
* EPUB 3.3: the package document, the navigation document, and the container, a ZIP file whose first entry has to be stored uncompressed, written with Zippy (pointing back to Exercise 1.25.12 for the CRC-32 that ZIP uses)
* What changes between the PDF and the EPUB: an e-reader paginates for itself, so page rules, page numbers and the index's page ranges give way to links, and the same CSS serves both with media queries
* Checking the EPUB with EPUBCheck, and the Ledbetter Report, written in markup from end to end, in both formats

#### Stage 10: Book Design and Self-Publishing

* A book design: the page size, margins and type of a technical report, and the front matter, title page and colophon, all in CSS
* The whole pipeline, from markup to a PDF that's ready to print and an EPUB that's ready to sell, as one function, so that you can focus entirely on your writing
* What a print-on-demand service checks in a PDF before it accepts it, and what an e-book retailer checks in an EPUB, and how to check your own before you upload them
* Comparing your pages against another engine's from the Case Study, on the same HTML and CSS, as a test of how closely you follow the standards
* Publishing your fork: its README, its licence, and a release in Quicklisp's sense, or in Ultralisp, for other Lispers to use (pointing back to Chapter 2.29)

## Example Implementation 3.2.3

**The Ledbetter Report**

* A walkthrough of the finished fork, organized by the comparison with LaTeX from the Case Study, with every row now filled in, and the complete Ledbetter Report as its output, as a PDF and an EPUB
* Which parts of the CSS specifications it follows, which it doesn't yet, and how its pages compare with another engine's
* Suggestions for improving it: more of the CSS specifications, more hyphenation languages, OpenType features beyond ligatures, right-to-left scripts, PDF/A and tagged PDF for accessibility, EPUB accessibility, and proposing your changes upstream
* Where this approach goes next: EigenLisp's plans to support print through the same open standards

## Extra Credit Project 3.2.4

**Mathematics with MathML Core**

* Why mathematics needs its own layout: cl-typesetting's `math.lisp` has only display formulas, fractions, superscripts and subscripts, and its `to-do.txt` asks for a complete math mode
* MathML Core, the subset of MathML that browsers implement, with 32 elements where MathML 3 had 195, as the input: reading it from the HTML of Stage 2, and setting it as a tree of boxes (pointing back to Chapter 1.27)
* The pieces a technical report needs: inline and display mode, fractions, roots, sums and integrals with limits, matrices, operators that stretch to fit, and numbered equations that cross-references can point to
* The spacing rules between ordinary symbols, operators, relations and punctuation, and fonts for mathematics, with the OpenType MATH table that MathML Core relies on
* Keeping the MathML in the EPUB, where e-readers that support it lay it out themselves

## Extra Credit Project 3.2.5

**Mathematics in TeX's Notation**

* Most technical writers already know TeX's math notation, so in this Project you'll write a reader for it: a parser that turns `\frac{a}{b}` and `x^{2}` into MathML, for the typesetter of Extra Credit Project 3.2.4
* Accepting it in the markup of Stage 9, so that a writer can use either notation
* Which part of TeX's notation is worth supporting, and where to stop, since TeX's macros can do anything at all

<ul class="pager">
  <li class="previous"><a href="/book/3-01-04-two-images/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-03-00-literate-programming/">Next &raquo;</a><li>
</ul>
