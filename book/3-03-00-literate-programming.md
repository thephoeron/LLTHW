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

<!-- Outline current as of 2026-12-30, in the Case Study and Project format (STYLE.md, Section 9). -->

Most programs are written for the computer first, and explained to people afterwards, if there's any time left to do it.  The explanation lives in another file, written in another format, and starts to drift away from the code with the very next change that somebody makes to it.

In 1984, Donald Knuth proposed turning this around, under the name of *literate programming*: you write the program as an essay for another person to read, in whatever order explains it best, with the code in the middle of the text that it belongs to.  In his WEB system, one tool *tangles* the essay into a program that the compiler can read, and another *weaves* it into a typeset document, so that both of them always come from the same source.

A separate tangling step doesn't sit well with the way that you've been working in this book, where you compile one function at a time into a running Lisp image.  Lisp has an answer to that, since you can change what the reader accepts, and load the document itself as source code.

In this chapter, you'll write a small library as a literate program.  You'll start with tangling and weaving in CLWEB, compare it with two tools that need no tangling, Erudite and Papyrus, and then typeset your library's documentation with the tools that you built in Chapter 3.2.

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
  <li class="previous"><a href="/book/3-02-05-tex-notation/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-04-00-gui/">Next &raquo;</a><li>
</ul>
