<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-03-00-literate-programming/">Literate Programming</a></li>
  <li class="active">Programs as Literature</li>
</ol>

## Case Study 3.3.1

# Programs as Literature

<!-- Sources checked on 2026-12-31: each Common Lisp library's system definition in the 2026-12-26 Quicklisp dist, for its licence and author, and its repository on GitHub, for its latest commit; the READMEs of CLWEB, Papyrus, literate-lisp and MGL-PAX; and Knuth, "Literate Programming", The Computer Journal 27 (1984). -->

Most programs are hard to read, even for the people who maintain them, and the reason isn't that their code is bad.  The code says what the program does, precisely and completely, but a reader needs more than that before they can change it safely: which idea comes first, why each decision was made, and which alternatives were tried and dropped, and why.  None of that is in the code, and the compiler doesn't need any of it.  It's supposed to be in the documentation, but the documentation lives in another file, written in another format, often by someone else, at another time, and it drifts away from the code with every change that isn't made to both.

In 1984, Donald Knuth proposed turning the relationship around, in a paper called "Literate Programming": instead of writing a program for the computer and explaining it to people afterwards, you write an essay for people that happens to contain the program, in whatever order explains it best.  His WEB system made it practical.  A web is one file with both the essay and the program in it, cut into numbered sections, and a piece of code can be given a name and used in one section before it's defined in another, so the essay can show the shape of a function first and its details later.  One tool, TANGLE, put the pieces of code back together in the order the compiler needs, and another, WEAVE, typeset the whole web with TeX, with the code in the middle of its explanation, and an index of every name.  Knuth wrote TeX itself as a web, and published it as a book.

The idea outlived the tools.  Knuth and Silvio Levy's CWEB did the same for C.  Norman Ramsey's noweb dropped everything that depended on the language, so that one tool works for any of them.  Org mode's Babel, in Emacs, runs the code blocks of an outline, and tangles them into files if you ask it to.  And the notebooks that scientists and data analysts write every day, such as Jupyter's, are close relatives: code and prose in one document, in the order that explains the work, though with the results of running the code kept in the document too, and no program to tangle at all.

But literate programming is still rare in the software that people maintain for a living, even though most programmers agree with its aims.  In practice, three things stand in its way.  The step between the essay and the program is one more thing to run, and to get wrong.  Editors and debuggers point at the tangled file rather than the essay, so the essay is the last thing a programmer in a hurry looks at.  And a team whose members don't all want to write essays will soon have an essay that's out of date, which is worse than none.

Common Lisp is the language where literate programming needs the least machinery, and its community has tried it in every form, each of which you'll use in the Project.  All five are MIT-licensed, and in Quicklisp:

* **CLWEB**, by Alex Plotnick, is a WEB for Common Lisp: it tangles and weaves, with named sections and TeX, and it can also load a web straight into the image, without writing a tangled file.  Its last commit was in November 2020.
* **Erudite**, by Mariano Montone, keeps the program an ordinary Lisp file, with the essay in its comments, and writes the documentation out as LaTeX, Sphinx or Markdown.  Its last commit was in December 2023.
* **Papyrus**, by TANIGUCHI Masaya, reads a Markdown document as Lisp source, through a readtable that keeps the fenced Lisp code blocks and skips everything else, so there's nothing to tangle.  Its last commit was in March 2025.
* **literate-lisp**, by Xu Jingtao, does the same for Org files, one form at a time, and works with Emacs, SLIME and polymode, so that the code blocks can be edited and evaluated in place.  Its last commit was in May 2026.
* **MGL-PAX**, by Gábor Melis, turns the direction around: the documentation is written in the code, as docstrings and sections, and generated as Markdown or HTML, with transcripts in it that it checks against the code whenever it generates them.  It's the most actively maintained of the five, with a commit in the last week of 2026.

I couldn't find a commercial literate programming tool for Common Lisp in current use; the closest commercial relatives are notebooks for other languages, such as Mathematica's.

Lisp needs the least machinery because of something you learned in Chapter 1.11: the reader is a program you can change.  A readtable that treats everything outside a code block as a comment makes any document into source code, so a Lisp programmer can have the essay and the program in one file without a tangling step at all, and load it into a running image, one block at a time, the way you've worked through this whole book.  In principle, that removes the first of the three obstacles, and with it most of the second; in practice, as you'll see in the Project, each tool removes them to a different degree, and each step between the essay and the program is still a place where the essay and the program can disagree.

I think literate programming is worth the effort where other people will have to learn from the code: a library's core, an algorithm that isn't obvious, or a program that's meant to teach, like the ones in this book.  It isn't worth it for glue code, or for code that changes every week, where an essay would always be one change behind.  And where expertise matters, in my experience, isn't in choosing the tool, since any of the five will do, but in writing the essay well: deciding what a reader needs to know first, and saying why, not only what.

<ul class="pager">
  <li class="previous"><a href="/book/3-03-00-literate-programming/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-03-02-literate-lisp-library/">Next &raquo;</a><li>
</ul>
