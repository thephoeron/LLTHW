<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-02-00-typesetting/">Typesetting</a></li>
  <li class="active">Publishing with Open Standards</li>
</ol>

## Case Study 3.2.1

# Publishing with Open Standards

<!-- Sources checked on 2026-12-31: the W3C's publication histories for each specification named below; each engine's own site and licence (WeasyPrint, Paged.js, Vivliostyle, Apache FOP, Prince, PDFreactor, Antenna House Formatter, Typst, SILE, Pandoc); the licence files of cl-typesetting and cl-pdf at their latest commits; Knuth and Plass, "Breaking Paragraphs into Lines" (1981); Liang's thesis, Stanford report STAN-CS-83-977 (1983); and Knuth's own account of the second edition of volume 2 of The Art of Computer Programming, in Digital Typography (1999).  To be verified by the author: that MathML Core's layout relies on a font's OpenType MATH table, which the specification describes but which was checked only in outline. -->

Producing a book-quality document by hand is a craft, and page layout programs, which let a designer place every line of every page, are built for it; but a document that's produced from code, from data, or from markup, again for every new edition and every change, can't be laid out by hand, and has to come out right on its own, every time.  A self-published book makes the problem harder, since it has to reach its readers in more than one form at once: as a PDF that a printer can turn into paper, and as an e-book that an e-reader can lay out for whatever screen it has.  What readers notice in a badly set page, even when they can't say what it is, is always the same: lines whose words are spread so far apart that the white space runs down the page in rivers, lines that are crushed together, a paragraph's last line left alone at the top of a page, and mathematics that doesn't look like mathematics.

TeX solved most of this first.  In March 1977, Donald Knuth received the galley proofs of the second edition of the second volume of *The Art of Computer Programming*, set by a new photographic process, and found them so much worse than the first edition that he set out to write a typesetting system of his own; his book *Digital Typography* tells the story in his own words.  The ideas that came out of that work run through every typesetter since: Knuth and Plass's line breaking, from 1981, which chooses the breaks for a whole paragraph at once; Frank Liang's hyphenation patterns, from his 1983 thesis; and the model of boxes, glue and penalties that both of them rest on.  LaTeX, which Leslie Lamport built on top of TeX, added the structure of a document, sections, cross-references, a bibliography, and thousands of packages since, for everything else.  The CSS specifications for print borrow from TeX openly, and the ones for line breaking and hyphenation describe what TeX does, in CSS's own terms.

The W3C has described print in open standards for more than twenty years, and where each standard stands matters, since it says how far you can rely on engines agreeing:

* **XSL-FO** was the W3C's first answer, a vocabulary of *formatting objects* in XML, into which an XSLT style sheet transforms a document.  XSL 1.1 has been a Recommendation since 2006, and the working group that wrote it closed in 2013; it's still in use, mostly in technical documentation, but it isn't going any further.
* **CSS for paged media** is where the work went instead.  CSS Paged Media Level 3 describes pages, their sizes and margins, and margin boxes; CSS Generated Content for Paged Media describes running headers, footnotes, cross-references and leaders; CSS Fragmentation Level 3 describes page breaks; CSS Multi-column Layout describes columns; and CSS Text Level 4 describes line breaking and hyphenation.  Most of these are still Working Drafts, Fragmentation is a Candidate Recommendation, and in practice that means the engines that follow them agree on the core, and differ at the edges, each in its own way.
* **EPUB 3.3** has been a W3C Recommendation since 2023, and packages the same HTML and CSS as an e-book.
* **MathML Core**, a Candidate Recommendation, is the part of MathML that browsers implement, with its layout described precisely enough that different engines can set the same equation the same way.

The engines that implement these standards come in open-source and commercial forms, side by side:

* **WeasyPrint** (BSD 3-Clause), written in Python by CourtBouillon, turns HTML and CSS into PDF, and is the one you'll compare your own pages against in Stage 10 of the Project.
* **Paged.js** (MIT), from the Coko Foundation, is a *polyfill*: a JavaScript library that makes a browser lay out pages that it couldn't otherwise, so that a browser's own print to PDF becomes a typesetter.
* **Vivliostyle** (AGPL-3.0), written in TypeScript, does the same in the browser, and grew out of earlier work on adaptive layout for EPUB.
* **Prince**, from YesLogic, is a commercial engine for CSS print; its free licence, for non-commercial use, puts a small logo on the first page of every document.
* **PDFreactor**, from RealObjects, is commercial too, with a free licence for personal, non-commercial use.
* **Antenna House Formatter** is commercial, and reads both CSS and XSL-FO.  Its prices, like Prince's and PDFreactor's, change too often to give here, so compare them on the vendors' own pages.
* **Apache FOP** (Apache 2.0), written in Java, is the open-source engine for XSL-FO, and its own documentation lists which parts of XSL-FO 1.1 it doesn't support yet.
* **TeX** and **LaTeX**, **Typst** (Apache 2.0) and **SILE** (MIT) are typesetters with their own input languages rather than a standard one, and they're worth knowing as a measure of what's possible: Typst is a newer system with a markup and a scripting language of its own, and SILE, written in Lua, takes TeX's line breaking into a system that's easier to extend.  **Pandoc** (GPL-2.0-or-later) converts between almost every markup format and almost every output, through any of these engines, and its Markdown is the one whose extensions your markup will borrow.
* **EPUBCheck** (BSD 3-Clause), maintained by the DAISY Consortium for the W3C, is the reference validator for EPUB.
* In Lisp, **cl-pdf** and **cl-typesetting**, both by Marc Battyani, under BSD-style licences, write PDF from Lisp, and typeset text into it with boxes, glue, hyphenation and tables.  cl-typesetting's last commit was in April 2021, and cl-pdf's in June 2023, which is why you'll work on a fork of your own.

Measured against LaTeX, cl-typesetting has the core of a typesetter but not the rest of one, and its own source says so:

| Feature | LaTeX | cl-typesetting | Evidence in the source |
|---|---|---|---|
| Paragraph line breaking | Knuth-Plass optimal breaking | First fit, breaking each line at the last place that fits | `fit-lines` in `layout.lisp`, whose comment says it would need a complete rewrite |
| Hyphenation | Liang's patterns, in many languages | Liang's patterns, ported from TeX by Fabrice Popineau, for English, German and French, with a Spanish pattern file that's never loaded | `hyphenation-fp.lisp` and `hyphen-patterns/`; `to-do.txt` lists multi-line hyphenation as unfinished |
| Fonts | Type 1, TrueType and OpenType, depending on the engine | Type 1 and TrueType, through cl-pdf, with kerning, but no ligatures | cl-pdf's `t1-font.lisp`, `ttu-font.lisp` and `zpb-ttf-load.lisp`; no ligature code in cl-typesetting |
| Mathematics | A full math mode | Display formulas, fractions, superscripts and subscripts | `math.lisp`; `to-do.txt` asks for a complete math mode, with TeX and MathML syntaxes |
| Tables | Complete, through packages | Header and footer rows, spanning cells, and tables split across pages | `tables.lisp`; `to-do.txt` asks for more options for cells |
| Cross-references | `\label` and `\ref`, over several runs | Reference points with page numbers, over several passes | `references.lisp`, and `final-pass-p` in `top-level.lisp` |
| Contents, section numbers and lists | Built in | Only in an extensions file, not in the core | `make-toc` and `itemize` in `kw-extensions.lisp`; `to-do.txt` lists them as still needed |
| Index, bibliography, footnotes, floats, columns | Built in, or in standard packages | None | No code for any of them in the repository |
| Input | LaTeX's markup | Lisp forms only | `to-do.txt` asks for TeX syntax and markup languages |

By the end of the Project, your fork will fill in every row of this table except tables, which the report doesn't need, and it will do so through HTML and CSS rather than through Lisp forms; Example Implementation 3.2.3 goes through it again, row by row.

I think open standards are worth following even while most of them are still drafts, for two reasons that have nothing to do with which engine is best today.  The first is that a document outlives the program that sets it: a book written in LaTeX twenty years ago still builds, mostly, because TeX has hardly changed, but a book written for a page layout program from the same years may not open at all, and HTML and CSS are the formats with the best chance of being readable, by something, in another twenty.  The second is that a standard lets you check your work against someone else's: in principle, any engine that follows CSS Paged Media will set the same document the same way, and in practice, where they differ, the difference tells you exactly which part of the specification to read again.

Where expertise matters in typesetting, I've found, is less in the algorithms, which are well documented, than in knowing what a good page looks like, and why: knowing that a loose line is worse than a hyphen, that a heading at the foot of a page is a mistake even when every line fits, that a table belongs at the top of the page where it's mentioned, and that a book's first chapter starts on the right.  Every rule in a typesetter is a way of writing that knowledge down, and the reason to write your own is to understand what each of those rules is for.

There are good typesetters already, open-source and commercial, and you'll use one of them to check your own.  The reason to have one in Lisp is that your documents become Lisp data: a tree of nodes that you can generate from a database, transform with all of Common Lisp, check with your own tests, and typeset in the same image as the program that produced it, without writing a file and calling another program and reading its errors back.  The EigenLisp project plans to take the same approach to print, building its support for documents on the same open standards, rather than inventing formats of its own, and what you'll build in this chapter is a small version of that plan.

<ul class="pager">
  <li class="previous"><a href="/book/3-02-00-typesetting/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-02-02-finishing-cl-typesetting/">Next &raquo;</a><li>
</ul>
