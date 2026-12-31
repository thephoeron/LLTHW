<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">Literate Programming</li>
</ol>

## Chapter 3.3

# Literate Programming

> TODO(epigraph): <em>Stranger in a Strange Land</em>, Ch. 21, "Language itself shapes".
> <footer>Robert A. Heinlein, <em>Stranger in a Strange Land</em></footer>

<!-- Drafted by Claude (2026-12-31) from the outline approved in commit 5230ad5.  Libraries checked against the 2026-12-26 Quicklisp dist, loading on SBCL 2.7.0: CLWEB, Erudite, Papyrus, literate-lisp and MGL-PAX (all MIT), named-readtables (BSD), FiveAM (BSD) and trivial-garbage (public domain).  Latest upstream commits: CLWEB 2dc9346 (2020-11-29), Erudite 97e5d1c (2023-12-27), Papyrus 45511ef (2025-03-03), literate-lisp 824037b (2026-05-28), MGL-PAX d5a38b7 (2026-12-29).  CLWEB's woven TeX needs the CWEB macros, which Ubuntu and Debian package in texlive-extra-utils.  Every transcript was replayed against a snapshot of the project at the end of its stage, with an empty ASDF cache.  Stage 7 found that Chapter 3.2's markup didn't read fenced code blocks, and adds 3bmd-ext-code-blocks to the fork.  Regular chapters it builds on: 1.11, 1.12, 1.20, 1.24, 2.11, 2.29, and Chapter 3.2. -->

<!-- Code examples take their names from Stranger in a Strange Land (STYLE.md, Section 4): the sample library is fair-witness, a record of observations that never infers anything beyond what was seen, after Anne, the Fair Witness, kept for Jubal Harshaw.  To be verified by the author: the names, against the novel. -->

Most programs are written for the computer first, and explained to people afterwards, if there's any time left to do it.  The explanation lives in another file, written in another format, and starts to drift away from the code with the very next change that somebody makes to it.

In 1984, Donald Knuth proposed turning this around, under the name of *literate programming*: you write the program as an essay for another person to read, in whatever order explains it best, with the code in the middle of the text that it belongs to.  In his WEB system, one tool *tangles* the essay into a program that the compiler can read, and another *weaves* it into a typeset document, so that both of them always come from the same source.

A separate tangling step sits awkwardly with the way that you've been working in this book, where you compile one function at a time into a running Lisp image.  Lisp has an answer to that, since you can change what the reader accepts, and load the document itself as source code.

In this chapter, you'll write one small library five times over, once in each of the main forms that literate programming takes in Common Lisp: tangled and woven, with CLWEB; documented in its comments, with Erudite; written in Markdown and loaded as it stands, with Papyrus; written in Org, with literate-lisp; and documented from its own docstrings, with MGL-PAX.  Then you'll publish the version you prefer, as a PDF and an EPUB, with the typesetter you finished in Chapter 3.2.

This chapter contains:

* Case Study: [Programs as Literature](/book/3-03-01-programs-as-literature/)
* Project: [A Literate Lisp Library](/book/3-03-02-literate-lisp-library/)
* Example Implementation: [The Fair Witness](/book/3-03-03-fair-witness/)
* Extra Credit Project: [A Literate Reader of Your Own](/book/3-03-04-literate-reader/)

<ul class="pager">
  <li class="previous"><a href="/book/3-02-05-tex-notation/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-03-01-programs-as-literature/">Next &raquo;</a><li>
</ul>
