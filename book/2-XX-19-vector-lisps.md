<div class="alert alert-warning">Marked for the author's review (2026-12-24): Chapter 2.19 has been written as one file per exercise, starting at <code>2-19-00-vector-lisps.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Vector Lisps</li>
</ol>

## Chapter 2.19

# Vector Lisps

> "Specialization is for insects."
> <footer>Robert A. Heinlein, <em>Time Enough for Love</em></footer>

<!-- To be verified by the author (2026-12-24): the epigraph, quoted from memory from Lazarus Long's notebooks, and the names taken from the book (Lazarus Long, Minerva, Lapis Lazuli and Lorelei Lee), have not been checked against it. -->

<!-- Outlined by Claude (2026-12-24), replacing the revision note.  The old outline placed displaced arrays in Chapter 2.6; they are taught in Exercise 1.7.8, Displaced Arrays, which this chapter builds on instead.  RLisp, Tomasz Węgrzanowski's Lisp on Ruby, is described from secondary sources, not run.  The chapter's language is called Vel, a name invented for it, to avoid VLISP, an existing Lisp from Vincennes.  Exercises 2.19.1 to 2.19.18 are regular; 2.19.19 and 2.19.20 are Extra Credit, and build only on this chapter. -->

Lisp's code is lists, and its lists are chains of conses, and for sixty years the two have been taken as one idea.  They aren't.  What makes Lisp Lisp is that its code is data, in a structure simple enough to read, write and transform with ordinary functions; the cons cell is one way to build that structure, and the vector, a block of elements indexed by integers, is another.  A *vector Lisp* reads `(f x y)` as a vector of three elements, and does everything else the usual way.

The change ripples through the language.  `car` is indexing at 0, and costs the same; `cdr` needs a new vector, which a displaced array from Exercise 1.7.8 provides without copying; but `cons` must copy, so building a list front to back by consing becomes expensive, and loops by index become natural.  Integers stop being optional: a Lisp of conses can, in principle, do without numbers, but a Lisp of vectors needs them to reach its elements.

This chapter builds a small vector Lisp, called Vel, in Common Lisp: a reader that turns parentheses into vectors, a printer, `car`, `cdr` and `cons` on vectors, environments, an evaluator, functions, definitions and a REPL.  The chapter's language is Vel itself, embedded in Common Lisp by a `vel` macro that reads Vel source at macroexpansion time, checks it, and compiles it to Common Lisp.

This chapter will cover:

* Lisp-like languages that use vectors as their primitive data structure instead of lists of cons cells
* What changes when vectors replace conses: indexing needs integers as primitives, and CDR can be built from displaced arrays (Exercise 1.7.8)
* Building a small vector-based Lisp in Common Lisp: reader, printer, EVAL, CDR and CONS, environments and a REPL
* Compiling the vector Lisp to Common Lisp, with checks at macroexpansion time
* Existing examples, such as RLisp, and the vectors of Clojure and Emacs Lisp, described in prose
* What vectors cost, compared with conses

## Exercise 2.19.1

**Vector Lisps**

Code as data without conses: what a Lisp needs from its code's data structure.

## Exercise 2.19.2

**Reading Code as Vectors**

A readtable, copied from the standard one, in which parentheses read as vectors.

## Exercise 2.19.3

**Printing Vectors as Code**

Printing nested vectors back in parentheses.

## Exercise 2.19.4

**CAR, CDR and Displaced Arrays**

The rest of a vector without copying it, and why a displaced array must point at the original.

## Exercise 2.19.5

**CONS and Copying**

Why adding to the front of a vector copies it, and what that costs.

## Exercise 2.19.6

**Indexes as Primitives**

Length and indexing, and why a vector Lisp can't do without integers.

## Exercise 2.19.7

**Environments**

Frames as vectors of names and values, chained to their parents.

## Exercise 2.19.8

**EVAL**

Symbols, self-evaluating objects, `quote` and `if`.

## Exercise 2.19.9

**Functions**

`lambda`, closures, and applying them.

## Exercise 2.19.10

**Definitions and Recursion**

`define`, the global environment, and functions that call themselves.

## Exercise 2.19.11

**Primitives**

Lending Common Lisp's functions to Vel.

## Exercise 2.19.12

**A REPL**

Read, evaluate and print, for Vel, from any stream.

## Exercise 2.19.13

**Recursion or Indexing**

`map` and `filter` by `cdr` and `cons`, and by index, and what each costs.

## Exercise 2.19.14

**Compiling Vel**

The `vel` macro: reading Vel source at macroexpansion time, and compiling it to Common Lisp.

## Exercise 2.19.15

**Checking Vel**

Refusing malformed special forms, repeated parameters and undefined names, at macroexpansion time.

## Exercise 2.19.16

**A Program in Vel**

Sorting and searching Minerva's records, in a language whose lists are vectors.

## Exercise 2.19.17

**Other Vector Lisps**

RLisp, Clojure's vectors and Emacs Lisp's, and Common Lisp's own `#()`.

## Exercise 2.19.18

**What Vectors Cost**

Conses and vectors, measured: indexing, the rest of a list, and building one.

## Extra Credit Exercise 2.19.19

**Macros and Quasiquote**

Macros in Vel, with a quasiquote that builds vectors.

## Extra Credit Exercise 2.19.20

**Proper Tail Calls**

An evaluator that loops instead of recursing for calls in tail position.

<ul class="pager">
  <li class="previous"><a href="/book/2-18-20-learning/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-XX-20-data-parallel-lisps/">Next &raquo;</a><li>
</ul>
