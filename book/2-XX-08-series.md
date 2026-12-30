<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-24):</strong> Chapter 2.8 has been written as one file per exercise, starting at <code>2-08-00-series.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Series, Generators, and Gatherers</li>
</ol>

## Chapter 2.8

# Series, Generators, and Gatherers

> "I'm not lazy, I'm efficient."
> <footer>Robert A. Heinlein, <em>Citizen of the Galaxy</em></footer>

<!-- To be verified by the author (2026-12-12): this epigraph is taken from Wikiquote, which cites Citizen of the Galaxy, Chapter 15, p. 164; its wording and its speaker have not been checked against the book. Citizen of the Galaxy is also the source of the epigraphs of Chapters 1.6 and 1.27. Example names will come from the novel (Thorby, Baslim, the Sisu, Jubbul and others), checked against the Heinlein Society concordance when the chapter is drafted. -->

<!-- Outline revised on 2026-12-12, and reviewed in Step A on 2026-12-24 (Decision 36: Series is the chapter's language; the PRODUCING exercise points back to Chapter 2.2 instead of an Extra Credit exercise). Libraries: series 2.2.11 (Quicklisp release series-20131111-git) and cl-transducers 1.7.0 (system transducers, Quicklisp release cl-transducers-20261129-git), both loaded and checked in SBCL 2.6.11. -->

In Chapter 1.16 you met two ways to repeat yourself.  Mapping functions like `mapcar` say *what* you want done to every element, and they compose nicely: map one function over a list, filter the result, then add it up.  But each step builds a whole new list for the next step to read, only to throw it away.  Loops like `do` and `loop` build nothing they don't need, but they say *how*, one variable and one step at a time, and two loops don't compose into a third.  Richard C. Waters' *Series* library gives you both at once.  A *series* is a data type much like a sequence, and you write with it in the functional style you learned in Chapter 1.10; but when you compile your code, Series turns the whole expression into a single loop, with none of the intermediate lists.  That transformation is called *fusion*, or *deforestation*.  Series was described in Appendix A of the second edition of *Common Lisp: The Language*, though it never became part of the ANSI Standard, and it's still available through Quicklisp.

Appendix B of the same book, by Crispin Perdue and Waters, adds *generators* and *gatherers*: input and output streams of values that you pull elements from, or push elements into, one at a time.  They are where the functional style stops, because taking an element from a generator changes it, and they are a good place to look at how other languages deal with the same problem.  Haskell confines mutable state with its `ST` monad, where Series rewards you for confining it to one lexical scope; Clojure's *transducers*, which share a name with one of Waters' kinds of series function but not its design, compose at run time instead of at compile time.  You'll try Clojure's model without leaving Lisp, through the cl-transducers library, and you'll write a small State monad of your own out of closures.

Series is this chapter's language, and the one in Part Two that you use rather than build: a language of series expressions, which its macros compile into loops, and check as they do, warning at macroexpansion time when an expression breaks the restrictions that fusion needs.  By the end of this chapter, you'll be able to write data-processing code that reads like a chain of mapping functions and runs like a hand-written loop, and you'll know when it can't be fused and why.  Series does its fusing as a macro, while your code is being compiled; you'll see what the compiler does after that in Chapter 2.24.

This chapter will contain exercises on:

* What Is a Series?
* Loading Series
* Scanners
* Mapping
* Collectors
* Simple Transducers: Truncation
* Complex Transducers: Choosing and Splitting
* Unbounded Series
* Altering Series
* Optimizable Series Expressions
* When Fusion Fails
* Defining Your Own Series Functions
* `PRODUCING`
* Generators
* Gatherers
* Generators and Gatherers Are Closures
* A State Monad Made of Closures
* Containing Mutation: Series and Haskell's `ST`
* Clojure's Transducers, in Common Lisp
* Series and Transducers, Side by Side
* Other Languages, Other Pipelines
* One Problem, Three Ways: `LOOP`, Iterate, and Series

Extra Credit exercises on:

* Writing Your Own Transducers

## Exercise 2.8.1

**What Is a Series?**

A series as a data type: like a sequence, its elements are in order, but they are computed only when something asks for them, and there may be no end to them.  The `#Z` literal syntax and how a series prints.  `series` as a type specifier, including `(series integer)`, pointing back to type specifiers and `deftype` in Chapter 2.6; a list or a vector is not a series, and `typep` says so.

## Exercise 2.8.2

**Loading Series**

Loading the library with `ql:quickload`; why Series shadows `let`, `let*`, `multiple-value-bind`, `funcall` and `defun`, and how to define a package that uses it, pointing back to packages and shadowing in Chapter 1.12; `series::install` and the `#Z` and `#M` reader macros it installs, pointing back to the Lisp reader in Exercise 1.3.1.  Why the library's entry point is an internal symbol.

## Exercise 2.8.3

**Scanners**

Functions that make a series out of something else: `scan` over lists, vectors and strings, `scan-range`, `scan-sublists`, `scan-alist`, `scan-plist`, and `scan-hash`, pointing back to sequences in Exercise 1.3.6, look-up lists in Chapter 1.5 and hash tables in Exercises 1.14.1--1.14.3.  Waters' three kinds of series function: scanners, transducers and collectors.

## Exercise 2.8.4

**Mapping**

`map-fn`, the `#M` reader macro, and the `mapping` macro, each compared with `mapcar` from Exercise 1.16.7; mapping over several series at once, and stopping at the shortest, as `mapcar` does.

## Exercise 2.8.5

**Collectors**

Functions that turn a series into something else: `collect` into a list, a vector or a string; `collect-sum`, `collect-length`, `collect-max` and `collect-min`; `collect-first`, `collect-last` and `collect-nth`; `collect-alist`, `collect-plist` and `collect-hash`; and the general `collect-fn`, compared with `reduce` from Chapter 1.16.

## Exercise 2.8.6

**Simple Transducers: Truncation**

Transducers take series and return series.  The simple ones keep their input and output in step, element for element: `until` and `until-if`, which cut a series short; `cotruncate`, which cuts several series to the shortest; `previous` and `latch`; and `collecting-fn`, the general transducer that carries state from one element to the next.

## Exercise 2.8.7

**Complex Transducers: Choosing and Splitting**

Transducers whose output doesn't keep in step with their input: `choose` and `choose-if`, `expand` and `spread`, `split` and `split-if`, `catenate`, `subseries`, `positions`, `mask`, `mingle` and `chunk`; returning several series at once as multiple values.

## Exercise 2.8.8

**Unbounded Series**

`scan-range` with no upper bound and `scan-fn` make series with no end, and nothing is computed until a collector asks for it.  Truncating an unbounded series before you collect it; the counterexample, collecting an unbounded series directly, is described rather than run, because it never returns.

## Exercise 2.8.9

**Altering Series**

`alter` and `to-alter` write values back into the list or vector a series was scanned from.  A first look at series code with side effects, pointing back to destructive operations and shared structure in Exercise 1.4.18.

## Exercise 2.8.10

**Optimizable Series Expressions**

What Series does when you compile a series expression: `macroexpand` it, pointing back to macros in Chapter 1.11, and find a single loop with no series objects left in it; the same computation written by hand with `loop` from Chapter 1.16.  The words *fusion* and *deforestation*, which Philip Wadler named in 1990 for the same idea in functional languages.  Series promises to optimize only compiled code; whether what you type at the REPL is compiled depends on the implementation.

## Exercise 2.8.11

**When Fusion Fails**

The restrictions an expression must meet to be fused: a series used in two places, a series passed through a variable it can't follow, and data flowing in a cycle through an *off-line* port.  The warning Series gives when it can't optimize an expression, and the fact that the unoptimized code still returns the right answer, only more slowly.  Long warnings are described in the explanation rather than pasted, under STYLE.md section 3.

## Exercise 2.8.12

**Defining Your Own Series Functions**

Defining a function that takes and returns series with Series' `defun` and the `optimizable-series-function` declaration, so that calls to it are fused with the expression around them, pointing back to `defun` in Exercise 1.11.1.  A counterexample without the declaration.

## Exercise 2.8.13

**PRODUCING**

Writing a new scanner or transducer from scratch with `producing`, `next-in`, `next-out` and `terminate-producing`.  Series requires the body to have the form `(loop (tagbody ...))`, which reads easily after `tagbody` and `go` in Chapter 2.2.

## Exercise 2.8.14

**Generators**

Appendix B: `generator` turns any series into a *generator*, an input stream of values you take one at a time with `next-in`, in the sense of Smalltalk's streams.  Taking an element removes it, by side effect; what happens when a generator runs out, and the default value `next-in` returns then.  Every scanner from Exercise 2.8.3 can make a generator.

## Exercise 2.8.15

**Gatherers**

`gatherer` turns a collector into a *gatherer*, an output stream you give values to with `next-out` and read the result from with `result-of`; `gathering` for several gatherers at once.  It is an error to call `result-of` twice, or `next-out` after `result-of`.  Every one-input collector from Exercise 2.8.5 can make a gatherer.

## Exercise 2.8.16

**Generators and Gatherers Are Closures**

A generator and a gatherer written in plain Common Lisp as closures, pointing back to Chapter 1.10.  Pavel Curtis' observation, quoted in Appendix B, that such closures compile efficiently when they are created and used within one lexical scope, so their variables can live on the stack: the optimization he called *let eversion*.  The Standard's `dynamic-extent` declaration, which asks the compiler for the same kind of stack allocation, with the hedge that an implementation is free to ignore it.

## Exercise 2.8.17

**A State Monad Made of Closures**

Threading state through a computation without changing anything: a state action as a function from a state to a result and a new state, with `unit`, `bind`, `get-state`, `put-state` and `run-state` written as closures, pointing back to higher-order functions in Exercise 1.10.5, multiple values, and the pure frame of Chapter 2.4.  Numbering items with a counter that is never assigned, and the same job done with a generator from Exercise 2.8.14, which does change.

## Exercise 2.8.18

**Containing Mutation: Series and Haskell's ST**

Haskell's `ST` monad lets a computation mutate variables inside itself, while `runST`'s type stops any of them from escaping, so the function is pure from the outside, as John Launchbury and Simon Peyton Jones described in 1994.  Series asks the same of generators, through let eversion, but rewards it with speed instead of enforcing it with types.  The Haskell side is described in prose; the runnable code is the State monad from Exercise 2.8.17 and a generator kept inside one function.  Haskell's lazy lists and its streaming libraries, the closer match to generators as streams, get a short mention.

## Exercise 2.8.19

**Clojure's Transducers, in Common Lisp**

Loading cl-transducers, from Quicklisp or Ultralisp, with the install steps for each.  A Clojure *transducer* transforms a reducing function into another reducing function, so it knows nothing about where its input comes from: `transduce`, `comp`, `map`, `filter` and `take`; the same transducer over a list, a vector and an unbounded source; stopping early.  The name collision with Waters' transducers, which take and return series.

## Exercise 2.8.20

**Series and Transducers, Side by Side**

One pipeline written with Series and with cl-transducers.  Series composes when your code is compiled, so the expression has to be visible to it; a transducer composes when your code runs, so it's an ordinary value you can store, pass around and reuse on any source.  What each can do that the other can't.

## Exercise 2.8.21

**Other Languages, Other Pipelines**

The same ideas elsewhere, described in prose, each tied to the exercise in this chapter that does the same job in Common Lisp: the shortcut deforestation that Andrew Gill, Launchbury and Peyton Jones built into Haskell's compiler, Python's generators, and the Stream Gatherers that Java finalized in JDK 24.

## Exercise 2.8.22

**One Problem, Three Ways: LOOP, Iterate, and Series**

One small job written with `loop` from Chapter 1.16, Iterate from Chapter 1.17, and Series, compared for how they read, how they extend, and what they compile into.

## Extra Credit Exercise 2.8.23

**Writing Your Own Transducers**

A minimal transducer protocol from scratch: reducing functions with init, step and completion arities, written with `&optional` from Chapter 1.9, a wrapper value for stopping early, and `map`, `filter` and `take` transducers of your own, checked against cl-transducers from Exercise 2.8.19.

<ul class="pager">
  <li class="previous"><a href="/book/2-07-21-compile-time/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-XX-09-concurrency/">Next &raquo;</a><li>
</ul>
