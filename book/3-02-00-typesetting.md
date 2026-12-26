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

<!-- Outline restructured on 2026-11-29 to the Case Study and Project format (STYLE.md, Section 9). The introduction predates the Part Three rescoping and is rewritten when the chapter is drafted. -->

The Web and Plain Text aren't the only document formats you can target with Common Lisp.  You can generate code for any other programming language, including the TeX Typesetting System, it's variants and extensions LaTeX, ConTeXt, and XeTeX, such as with the CL-Docutils library; or you can typeset your documents as PDF natively from within Lisp using the CL-Typesetting and CL-PDF libraries.

In this chapter we will explore single-source documents with multiple output formats; structured text formats; native CL-Typesetting syntax; book design; fonts &amp; typography; in-line graphics; typesetting math; self-publishing your documents and books; and collect everything together in a library that will let you focus entirely on your writing while simultaneously publishing professional documents to every platform and medium.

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
