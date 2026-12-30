<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">Typesetting</li>
</ol>

## Chapter 3.2

# Typesetting

> "Engineering is the art of the practical and depends more on the total state of the art than it does on the individual engineer."
> <footer>Robert A. Heinlein, <em>The Door into Summer</em></footer>

<!-- Outline current as of 2026-12-30, in the Case Study and Project format (STYLE.md, Section 9). -->

The Web and plain text aren't the only document formats you can target with Common Lisp.  You can generate code for the TeX typesetting system, and descendants of it such as LaTeX, and leave the hard work to them; or you can typeset your documents as PDF natively from within Lisp, using the `cl-typesetting` and `cl-pdf` libraries.

`cl-typesetting` already gives you a sound base for a typesetter of your own: boxes and glue, hyphenation, tables, and cross-references that are resolved over several passes.  Next to LaTeX, though, it's unfinished.  It breaks each line at the last place that fits, instead of looking for the best set of breaks for the whole paragraph, it only has the beginnings of a math mode, and it has no footnotes, floats, indexes or bibliographies at all.

In this chapter, you'll finish it.  You'll work on your own fork of the library, one stage at a time, until it can typeset a whole book from a plain markup syntax, with the line breaking, typography, mathematics and references that you would expect from LaTeX, and collect everything together so that you can focus entirely on your writing.

This chapter contains:

* Case Study 3.2.1: Publishing Without TeX
* Project 3.2.2: Finishing cl-typesetting
* Example Implementation 3.2.3

## Case Study 3.2.1

**Publishing Without TeX**

* The problem: producing book-quality documents from code, data and markup
* How LaTeX and TeX solve it: Knuth-Plass line breaking, hyphenation, math, references, indexes, bibliographies
* Open source: TeX and LaTeX; cl-pdf and cl-typesetting in Lisp
* Commercial typesetting engines, identified when drafting

## Project 3.2.2

**Finishing cl-typesetting**

### Requirements

* Typesets a book-length document with coverage comparable to LaTeX
* Adds the features cl-typesetting lacks, as listed in the writing plan's comparison
* Reads a markup syntax, not only Lisp forms
* Published as the reader's own fork of cl-typesetting (BSD-style licence)

### Tools

* SBCL with Quicklisp, ocicl or Ultralisp
* Open source: cl-pdf, cl-typesetting, 3bmd

### Building It

#### Stage 1: The Box-and-Glue Model in cl-typesetting

#### Stage 2: Knuth-Plass Line Breaking

#### Stage 3: Hyphenation, Revisited

#### Stage 4: Fonts and Typography

#### Stage 5: Document Structure, Headers, Footers and Margins

#### Stage 6: Footnotes, Floats and Multi-Column Layout

#### Stage 7: Typesetting Mathematical Notation

#### Stage 8: Contents, Indexes, Citations and Bibliographies

#### Stage 9: A Markup Front End with 3bmd

#### Stage 10: Book Design and Self-Publishing

## Example Implementation 3.2.3

*To be written with the chapter.*

<ul class="pager">
  <li class="previous"><a href="/book/3-01-00-web-apps/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-03-00-literate-programming/">Next &raquo;</a><li>
</ul>
