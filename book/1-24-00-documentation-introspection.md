<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Documentation and Introspection</li>
</ol>

## Chapter 1.24

# Documentation and Introspection

> "[I'm a] good listener because you never can tell when you will pick up something useful."
> <footer>Robert A. Heinlein, <em>Podkayne of Mars</em></footer>

<div class="alert alert-danger">
  <p><strong>BUTCHERED EPIGRAPH. DO NOT PUBLISH.</strong> Claude cut the beginning off this quotation, and put words of its own in brackets to cover the gap.  Restore it from the Phoeron's own copy of the book, or replace it with a quotation that is whole, and then delete this box.</p>
</div>

<!-- Temporary epigraph (2026-12-23): the author expects to choose a new epigraph for this chapter from his own copy of Podkayne of Mars.  This one is shortened from a quotation on QuotePark, which cites Chapter 6, p. 60, without naming the edition, and has not been checked against the book.  The names taken from the book (Poddy, Clark, Tom) and Clark's notes in invisible ink are to be checked at the same time. -->

When you explore a new library, its documentation is the first thing you look for, and often the last thing its author thought about.  Whether a project succeeds or fails can rest squarely on how well it has been documented.  And if you write a library that has no competition, people will use it even without documentation, and then they'll ask you.  How much time and effort can you save by providing clear documentation, examples and tutorials up-front?

The same goes for commenting your source code.  Sometimes you might think your code is perfectly self-explanatory, but then six months down the road---or even the next day!---you come back to it, and have no idea what you were thinking when you wrote a critical function.  Imagine how a newcomer to your source code might feel!

Another problem can be the opaqueness of objects.  In any serious project, you have all these complex, structured objects running in your program---they could be from any number of libraries, each of which could be using very different conventions.  If only there was some way to see inside these black boxes!

Oh right, this is Lisp.  You can get into the REPL of any running Lisp application, and inspect nearly *everything*.  Better still, you don't have to do it by hand.  Functions, packages, types and documentation are all part of the running program, so your code can ask about them, too.  When a program examines itself, it's called *introspection*, and it's one of the things that Lisp does best.

We'll start with the words that you write for other people, and then look inside a running Lisp, first by hand, and then from code.  Then we'll put the two together: you'll write a test that fails when a function has no documentation, and a program that writes a manual for your library.  In Chapter 2.23, you'll take the next step, to *reflection*, where a program doesn't only look at itself, but changes itself as well.

This chapter contains:

* [Comments That Help](/book/1-24-01-comments/)
* [Docstrings That Help](/book/1-24-02-docstrings/)
* [Documenting Everything Else](/book/1-24-03-everything-else/)
* [APROPOS: Finding Things by Name](/book/1-24-04-apropos/)
* [DESCRIBE, Revisited](/book/1-24-05-describe/)
* [INSPECT, Revisited](/book/1-24-06-inspect/)
* [Asking a Function about Itself](/book/1-24-07-functions/)
* [Asking an Object What It Is](/book/1-24-08-objects/)
* [Asking a Package What It Holds](/book/1-24-09-packages/)
* [Asking Lisp about Itself](/book/1-24-10-lisp-itself/)
* [Unreadable Objects](/book/1-24-11-unreadable/)
* [Modifying the Lisp Printer](/book/1-24-12-printer/)
* [Printing for the Reader](/book/1-24-13-for-the-reader/)
* [Finding What Isn't Documented](/book/1-24-14-undocumented/)
* [Writing a README](/book/1-24-15-readme/)
* [A Manual from Your Docstrings](/book/1-24-16-manual/)
* Extra Credit: [Documentation Libraries](/book/1-24-17-libraries/)
* Extra Credit: [Documentation and Introspection in Emacs+SLIME](/book/1-24-18-slime/)

<ul class="pager">
  <li class="previous"><a href="/book/1-23-19-lispworks-delivery/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-24-01-comments/">Next &raquo;</a><li>
</ul>
