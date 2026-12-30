<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Vector Lisps</li>
</ol>

## Chapter 2.19

# Vector Lisps

> TODO(epigraph): <em>The Rolling Stones</em>, Ch. 4, "Every technology goes through three stages".
> <footer>Robert A. Heinlein, <em>The Rolling Stones</em></footer>

<!-- To be verified by the author (2026-12-30): the names taken from The Rolling Stones, written from memory: the Stone family, Hazel, Roger, Edith, Meade, the twins Castor and Pollux, and Lowell, and their flat cat. The family's ages in Exercise 2.19.16 are invented for the example. -->

<!-- Outlined by Claude (2026-12-24), replacing the revision note.  The old outline placed displaced arrays in Chapter 2.6; they are taught in Exercise 1.7.8, Displaced Arrays, which this chapter builds on instead.  RLisp, Tomasz Węgrzanowski's Lisp on Ruby, is described from secondary sources, not run.  The chapter's language is called Vel, a name invented for it, to avoid VLISP, an existing Lisp from Vincennes.  Exercises 2.19.1 to 2.19.18 are regular; 2.19.19 and 2.19.20 are Extra Credit, and build only on this chapter. -->

Lisp's code is lists, and its lists are chains of conses, and for sixty years the two have been taken as one idea.  They aren't.  What makes Lisp Lisp is that its code is data, in a structure simple enough to read, write and transform with ordinary functions; the cons cell is one way to build that structure, and the vector, a block of elements indexed by integers, is another.  A *vector Lisp* reads `(f x y)` as a vector of three elements, and does everything else the usual way.

The change ripples through the language.  `car` is indexing at 0, and costs the same; `cdr` needs a new vector, which a displaced array from Exercise 1.7.8 provides without copying; but `cons` must copy, so building a list front to back by consing becomes expensive, and loops by index become natural.  Integers stop being optional: a Lisp of conses can, in principle, do without numbers, but a Lisp of vectors needs them to reach its elements.

This chapter builds a small vector Lisp, called Vel, in Common Lisp: a reader that turns parentheses into vectors, a printer, `car`, `cdr` and `cons` on vectors, environments, an evaluator, functions, definitions and a REPL.  The chapter's language is Vel itself, embedded in Common Lisp by a `vel` macro that reads Vel source at macroexpansion time, checks it, and compiles it to Common Lisp.

This chapter contains:

* [Vector Lisps](/book/2-19-01-vector-lisps/)
* [Reading Code as Vectors](/book/2-19-02-reading/)
* [Printing Vectors as Code](/book/2-19-03-printing/)
* [CAR, CDR and Displaced Arrays](/book/2-19-04-car-cdr/)
* [CONS and Copying](/book/2-19-05-cons/)
* [Indexes as Primitives](/book/2-19-06-indexes/)
* [Environments](/book/2-19-07-environments/)
* [EVAL](/book/2-19-08-eval/)
* [Functions](/book/2-19-09-functions/)
* [Definitions and Recursion](/book/2-19-10-definitions/)
* [Primitives](/book/2-19-11-primitives/)
* [A REPL](/book/2-19-12-repl/)
* [Recursion or Indexing](/book/2-19-13-recursion-indexing/)
* [Compiling Vel](/book/2-19-14-compiling/)
* [Checking Vel](/book/2-19-15-checking/)
* [A Program in Vel](/book/2-19-16-program/)
* [Other Vector Lisps](/book/2-19-17-other/)
* [What Vectors Cost](/book/2-19-18-costs/)
* Extra Credit: [Macros and Quasiquote](/book/2-19-19-macros/)
* Extra Credit: [Proper Tail Calls](/book/2-19-20-tail-calls/)

<ul class="pager">
  <li class="previous"><a href="/book/2-18-20-learning/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-19-01-vector-lisps/">Next &raquo;</a><li>
</ul>
