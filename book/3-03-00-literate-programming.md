<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">Literate Programming</li>
</ol>

## Chapter 3.3

# Literate Programming

> "Language itself shapes a man's basic ideas."
> <footer>Robert A. Heinlein, <em>Stranger in a Strange Land</em></footer>

<!-- Outline restructured on 2026-11-29 to the Case Study and Project format (STYLE.md, Section 9). The introduction predates the Part Three rescoping and is rewritten when the chapter is drafted. -->

*Introduction to be written: new chapter, split from Typesetting on 2026-11-29.*

This chapter contains:

* Case Study 3.3.1: Programs as Literature
* Project 3.3.2: A Literate Lisp Library
* Example Implementation 3.3.3

## Case Study 3.3.1

**Programs as Literature**

* The problem: code that its maintainers cannot read, and documentation that drifts from the code
* Knuth's WEB: tangling and weaving
* Open source: CLWEB, a WEB-style system for Common Lisp; Org-babel in Emacs

## Project 3.3.2

**A Literate Lisp Library**

### Requirements

* A small library written as a literate program
* Typeset documentation and loadable code from the same source
* Works in the interactive REPL workflow taught in this book

### Tools

* SBCL with Quicklisp, ocicl or Ultralisp
* Open source: CLWEB (case study); Erudite or Papyrus (project)

### Building It

#### Tangle and Weave with CLWEB

#### Documentation in Comments with Erudite

#### Markdown as Source with Papyrus

#### Typesetting the Result with Chapter 3.2's Tools

## Example Implementation 3.3.3

*To be written with the chapter.*

<ul class="pager">
  <li class="previous"><a href="/book/3-02-00-typesetting/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-04-00-gui/">Next &raquo;</a><li>
</ul>
