<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Namespaces, Symbols, Packages, and Systems</li>
</ol>

## Chapter 1.13

# Namespaces, Symbols, Packages, and Systems

<!-- To be verified by the author (2026-12-05): this epigraph's attribution to Red Planet has not been confirmed. -->

> "Every law that was ever written opened up a new way to graft."
> <footer>Robert A. Heinlein, <em>Red Planet</em></footer>

As briefly introduced in previous chapters, Common Lisp is a Lisp-2: within any given package, you can use the same symbol to refer to both a function and a variable, if you like, because functions and variables have separate namespaces.  A symbol keeps track of both its value and its function itself, and every symbol lives in a package.

Scope matters too.  A variable bound inside a function body may not mean the same thing as a variable of the same name at the top level.  This is by design---and whenever you use a variable, it is important to remember the difference between dynamic and lexical scope.  Not every form that encloses code introduces a new lexical scope the way `defun` does.

So what a symbol means depends a great deal on its context---and for the most part, Lisp is very good at working out which meaning you intend.  When you want to stray from the norm, Lisp has tools to help you be more specific.

We will also cover some basic aspects of packaging your Lisp code for the wild: defining systems with ASDF, and getting libraries with the Quicklisp library manager, which uses ASDF to load the libraries it downloads, along with two alternatives to it, Ultralisp and ocicl.

This chapter contains:

* [Dynamic and Lexical Scope, Revisited](/book/1-13-01-scope/)
* [Implicit Lexical Scope](/book/1-13-02-implicit-scope/)
* [Function and Variable Namespaces, Revisited](/book/1-13-03-namespaces/)
* [First-Class Functions](/book/1-13-04-first-class-functions/)
* [Symbol Names](/book/1-13-05-symbol-names/)
* [Packages](/book/1-13-06-packages/)
* [More Packages: Nicknames](/book/1-13-07-nicknames/)
* [More Packages: Exporting Symbols](/book/1-13-08-exporting/)
* [More Packages: Using Other Packages](/book/1-13-09-using/)
* [More Packages: Importing Specific Symbols](/book/1-13-10-importing/)
* [More Packages: Shadowing](/book/1-13-11-shadowing/)
* Extra Credit: [ASDF and Systems](/book/1-13-12-asdf/)
* Extra Credit: [ASDF Systems: Dependencies](/book/1-13-13-dependencies/)
* Extra Credit: [ASDF Systems: Files](/book/1-13-14-files/)
* Extra Credit: [ASDF Systems: Modules](/book/1-13-15-modules/)
* Extra Credit: [ASDF Systems: Serial Mode vs. Dependency Tree](/book/1-13-16-serial/)
* Extra Credit: [The Quicklisp Package Manager](/book/1-13-17-quicklisp/)

<ul class="pager">
  <li class="previous"><a href="/book/1-12-0-text-adventure/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-13-01-scope/">Next &raquo;</a><li>
</ul>
