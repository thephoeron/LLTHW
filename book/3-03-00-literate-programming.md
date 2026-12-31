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

<!-- Outline current as of 2026-12-31, in the Case Study and Project format (STYLE.md, Section 9).  Revised on 2026-12-31 (Step A): the Project builds one library in five literate forms, ends by publishing its documentation through the fork from Chapter 3.2, and gains an Extra Credit Project that writes a literate reader from scratch.

Libraries, checked on 2026-12-31: every one is in the 2026-12-26 Quicklisp dist, under the MIT licence, and loads on SBCL 2.7.0.  Latest upstream commits: CLWEB, by Alex Plotnick, 2dc9346 (2020-11-29); Erudite, by Mariano Montone, 97e5d1c (2023-12-27); Papyrus, by TANIGUCHI Masaya, 45511ef (2025-03-03); literate-lisp, by Xu Jingtao, 824037b (2026-05-28); MGL-PAX, by Gábor Melis, d5a38b7 (2026-12-29).  CLWEB weaves to TeX, so Stage 1 needs a TeX installation for its woven output; CLWEB also has LOAD-WEB, which loads a web without writing a tangled file, so the Case Study can't say that WEB-style tools rule out the REPL, only that they put a step between you and it.

Regular chapters it builds on: 1.11 (reader macros, with functions and macros), 1.12 (systems and ASDF), 1.20 (tests), 1.24 (documentation and introspection), 1.29 (domain-specific languages), 2.11 (the interactive image), 2.29 (packaging libraries), and Chapter 3.2, whose fork publishes the documentation. -->

<!-- Code examples take their names from Stranger in a Strange Land (STYLE.md, Section 4): the sample library is fair-witness, a record of observations that never infers anything beyond what was seen, after Anne, the Fair Witness, kept for Jubal Harshaw.  To be verified by the author: the names, against the novel. -->

Most programs are written for the computer first, and explained to people afterwards, if there's any time left to do it.  The explanation lives in another file, written in another format, and starts to drift away from the code with the very next change that somebody makes to it.

In 1984, Donald Knuth proposed turning this around, under the name of *literate programming*: you write the program as an essay for another person to read, in whatever order explains it best, with the code in the middle of the text that it belongs to.  In his WEB system, one tool *tangles* the essay into a program that the compiler can read, and another *weaves* it into a typeset document, so that both of them always come from the same source.

A separate tangling step sits awkwardly with the way that you've been working in this book, where you compile one function at a time into a running Lisp image.  Lisp has an answer to that, since you can change what the reader accepts, and load the document itself as source code.

In this chapter, you'll write one small library five times over, once in each of the main forms that literate programming takes in Common Lisp: tangled and woven, with CLWEB; documented in its comments, with Erudite; written in Markdown and loaded as it stands, with Papyrus; written in Org, with literate-lisp; and documented from its own docstrings, with MGL-PAX.  Then you'll publish the version you prefer, as a PDF and an EPUB, with the typesetter you finished in Chapter 3.2.

This chapter contains:

* Case Study 3.3.1: Programs as Literature
* Project 3.3.2: A Literate Lisp Library
* Example Implementation 3.3.3: The Fair Witness
* Extra Credit Project 3.3.4: A Literate Reader of Your Own

## Case Study 3.3.1

**Programs as Literature**

* The problem: code that its maintainers can't read, and documentation that drifts away from the code it describes, because the two are written in different places, at different times, by people with different jobs.  What a reader of a program needs and the compiler doesn't: the order of ideas, the reasons for each decision, and the alternatives that were tried and dropped.
* Knuth's WEB, from 1984, and what came after it: tangling and weaving, named sections that can be written in any order, CWEB for C, Norman Ramsey's noweb, which works with any language, and Org mode's Babel in Emacs, which runs code blocks inside an outline.  Notebooks, such as Jupyter's, as a close relative: code and prose in one document, but with the results of running it kept in the document too, and no tangling at all.
* Why literate programming is rare in practice, even though most programmers agree with its aims: the extra step between the source and the program, editors and debuggers that point at the tangled file rather than the essay, and teams whose members don't all want to write essays.
* The forms it takes in Common Lisp, all MIT-licensed and in Quicklisp, each labelled at its first mention:
    * **CLWEB**, the WEB-style tool, which tangles and weaves, and can load a web into the image without writing a tangled file
    * **Erudite**, which keeps the code a plain Lisp file, with the essay in its comments, and writes the documentation out as LaTeX, Sphinx or Markdown
    * **Papyrus**, which reads a Markdown document as Lisp source, through a readtable that skips everything outside the code blocks, so there's nothing to tangle
    * **literate-lisp**, which does the same for Org files, so that they can be loaded with SLIME and edited in Emacs with polymode
    * **MGL-PAX**, which turns the direction around: the documentation is written in the code, as docstrings and sections, and generated as Markdown or HTML, with transcripts in it that it can check against the code
* Commercial: no commercial literate programming tools for Common Lisp are in current use that I could find; the closest relatives are commercial notebooks for other languages, such as Mathematica's.
* In the second half, in the first person: why Lisp is the language where literate programming needs the least machinery, since a readtable can make any document into source code; when it's worth the effort, which is mostly in code that other people have to learn from, such as a library's core or a tricky algorithm, and when it isn't; and where expertise matters, which is in writing the essay well, not in choosing the tool.

## Project 3.3.2

**A Literate Lisp Library**

### Requirements

* A small library, fair-witness, written as a literate program: a record of observations, each made by a named witness at a given time, which answers questions about what was observed and never about anything that wasn't
* Typeset documentation and loadable code from the same source
* Works in the interactive REPL workflow taught in this book: each definition can be compiled into a running image from the document itself, and the library loads with ASDF and Quicklisp like any other
* Has tests, which the document explains alongside the code they test, and which run with `asdf:test-system`
* The same library in each of the five forms, so that you can compare them on the same code, and one of them chosen and published, as a PDF and an EPUB, with the fork from Chapter 3.2

### Tools

* SBCL with Quicklisp, ocicl or Ultralisp.  The library is portable Common Lisp; nothing in this Project is implementation-specific.
* Open source: **CLWEB**, **Erudite**, **Papyrus**, **literate-lisp** and **MGL-PAX** (all MIT); **FiveAM** (BSD), for the tests; **TeX**, for CLWEB's woven output; your fork of **cl-typesetting**, from Chapter 3.2, with everything it needs; optionally **GNU Emacs** with **Org mode** and **polymode** (GPL), for editing Org files.
* Commercial: none.

### Building It

#### Stage 1: The Library as an Essay, with CLWEB

* What the library does, and the order in which its essay explains it, which isn't the order the compiler needs
* Writing it as a web: named sections, code referred to by name before it's defined, and the commentary between them
* Tangling it into a Lisp file, loading it straight into the image with `load-web`, and weaving it into TeX, then typesetting that with TeX
* What the round trip costs: where an error message points, and what happens when you fix a bug in the tangled file instead of the web

#### Stage 2: Documentation in Comments, with Erudite

* The same library as an ordinary Lisp file, with its essay in comments, so that every tool you already use works on it unchanged
* Writing the documentation out as Markdown, and what's lost: the essay has to follow the order of the code

#### Stage 3: Markdown as Source, with Papyrus

* How Papyrus works: a readtable that treats everything outside a Lisp code block as a comment, so a Markdown file can be loaded as it stands (pointing back to reader macros in Chapter 1.11 and named readtables)
* Writing the library as a Markdown document, compiling one block at a time into the running image (pointing back to Chapter 2.11), and loading the whole document with ASDF, as a component of a custom type (pointing back to Chapter 1.12)
* Why this is the form that suits the workflow of this book best, and its one restriction: the essay still has to put each definition before anything that needs it at load time, such as a macro before its first use

#### Stage 4: Org Files, with literate-lisp

* The same library as an Org file, loaded with literate-lisp, for readers who live in Emacs: code blocks that SLIME can evaluate in place, and Org's own export for the documentation
* What Org's header arguments add, such as blocks that are documentation only, or that only load for the tests

#### Stage 5: Documentation from the Code, with MGL-PAX

* The opposite approach: sections and docstrings in the code, from which MGL-PAX generates the documentation (pointing back to Chapter 1.24), and the transcripts in it, which it checks against the code, so the examples in the documentation can't drift
* Where this beats an essay, which is in a library's reference documentation, and where it doesn't, which is in explaining why the code is the way it is

#### Stage 6: Testing the Essay

* Tests written into the document beside the code they test, and pulled into a separate ASDF system for `asdf:test-system` (pointing back to Chapter 1.20 and Chapter 2.29)
* Checking that the document's own examples still run as printed, which is what this book does for its own transcripts

#### Stage 7: Publishing the Documentation

* Choosing one form for the library, and the reasons for the choice
* The Papyrus document is already the markup that Chapter 3.2's fork reads, so publishing it is a call to `publish`: a template for the front and back matter, a style sheet for code, and the library's documentation as a PDF and an EPUB
* Publishing the library itself, to Ultralisp, with its essay as its README (pointing back to Chapter 2.29)

## Example Implementation 3.3.3

**The Fair Witness**

* A walkthrough of the finished library in the form chosen in Stage 7, as its own essay: the record, the witnesses, the queries, and the tests
* The five forms side by side, on the same library: what each makes easy, what each makes hard, and how long each took to write
* Suggestions for improving it: cross-references between sections, an index of definitions in the published documentation, links from each definition to the source of the image it's loaded in, and editor support for jumping between the essay and the running image

## Extra Credit Project 3.3.4

**A Literate Reader of Your Own**

* Papyrus and literate-lisp both come down to a readtable, and in this Project, you'll write your own, in a few dozen lines: a reader that skips everything in a Markdown file outside the fenced Lisp code blocks, and reads what's inside them as Lisp
* Making ASDF load it, as a component class of your own, and making it report errors at the line of the Markdown file where they are, not somewhere in the middle of a string
* Running it on the fair-witness document from Stage 3, in place of Papyrus, as a test of how complete it is

<ul class="pager">
  <li class="previous"><a href="/book/3-02-05-tex-notation/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-04-00-gui/">Next &raquo;</a><li>
</ul>
