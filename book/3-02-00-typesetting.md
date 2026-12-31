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

<!-- Drafted by Claude (2026-12-31) from the outline approved in commit 3b7b3a8.  Libraries checked against the 2026-12-26 Quicklisp dist, loading on SBCL 2.7.0: cl-typesetting at 86eba98 (2021-04-13) and cl-pdf at 0a1cd33 (2023-06-19), both BSD-style; Plump, CLSS and Zippy (zlib); 3bmd (MIT); cl-ppcre (BSD); babel (MIT); FiveAM (BSD).  The fonts are DejaVu 2.37, and the EPUBs were checked with EPUBCheck 5.4.0.  Every transcript was replayed against a snapshot of the fork and the report at the end of its stage, with an empty ASDF cache.  Standards status, checked on 2026-12-31: CSS Paged Media Level 3 (Working Draft, 2023-09-14), CSS Generated Content for Paged Media (Working Draft), CSS Fragmentation Level 3 (Candidate Recommendation, 2016), CSS Text Level 4 (Working Draft), XSL-FO 1.1 (Recommendation, 2006; its working group closed on 2013-07-24), EPUB 3.3 (Recommendation, 2023, updated since), MathML Core (Candidate Recommendation Snapshot, 2025-06-24).  Regular chapters it builds on: 1.11, 1.12, 1.14, 1.18, 1.19, 1.20, 1.21, 1.25, 1.29, 2.4, 2.5, 2.13 and 2.29. -->

<!-- Code examples take their names from Sixth Column (STYLE.md, Section 4): the sample book is a technical report from the research laboratory of the Citadel on the Ledbetter Effect, by Colonel Lowell Calhoun, its director of research, for Major Whitey Ardmore.  The names were checked against the Heinlein Society's concordance on 2026-12-31. -->

The Web and plain text aren't the only document formats you can target with Common Lisp.  You can generate code for the TeX typesetting system, and descendants of it such as LaTeX, and leave the hard work to them; or you can typeset your documents natively from within Lisp, using the `cl-typesetting` and `cl-pdf` libraries.

There's a third way, too, and it's the one this chapter takes.  The W3C has spent two decades describing print in open standards: CSS has modules for pages, page breaks, footnotes, running headers, cross-references and hyphenation, and EPUB packages the same HTML and CSS as an e-book.  Write your book once in HTML, style it with CSS, and a typesetter that follows these standards can turn it into a PDF for the printer and an EPUB for e-readers, the two channels that self-publishing needs.  Commercial typesetters already work this way, and so do several open-source ones, so you can compare your work against both.

`cl-typesetting` gives you a sound base for such a typesetter: boxes and glue, hyphenation, tables, and cross-references that are resolved over several passes.  Next to LaTeX, though, it's unfinished.  It breaks each line at the last place that fits, instead of looking for the best set of breaks for the whole paragraph, and it has no footnotes, floats, indexes or bibliographies at all.

In this chapter, you'll finish it.  You'll work on your own fork of the library, one stage at a time, until it can read HTML and CSS and typeset a whole book from them, with the line breaking, typography and references that you would expect from LaTeX, and package the same book as an EPUB, so that you can focus entirely on your writing.  The EigenLisp project plans to take the same approach to print, building on open standards rather than inventing its own formats.
This chapter contains:

* Case Study: [Publishing with Open Standards](/book/3-02-01-publishing-open-standards/)
* Project: [Finishing cl-typesetting](/book/3-02-02-finishing-cl-typesetting/)
* Example Implementation: [The Ledbetter Report](/book/3-02-03-ledbetter-report/)
* Extra Credit Project: [Mathematics with MathML Core](/book/3-02-04-mathml-core/)
* Extra Credit Project: [Mathematics in TeX's Notation](/book/3-02-05-tex-notation/)

<ul class="pager">
  <li class="previous"><a href="/book/3-01-04-two-images/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-02-01-publishing-open-standards/">Next &raquo;</a><li>
</ul>
