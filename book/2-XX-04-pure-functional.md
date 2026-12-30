<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-24):</strong> Chapter 2.4 has been written as one file per exercise, starting at <code>2-04-00-pure-functional.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Pure Functional Programming</li>
</ol>

## Chapter 2.4

# Pure Functional Programming

> "Waiting is."
> <footer>Robert A. Heinlein, <em>Stranger in a Strange Land</em></footer>

<!-- To be verified by the author (2026-12-24): the epigraph's wording, and the names taken from the book (Jubal Harshaw, and Anne, his Fair Witness), have not been checked against it. -->

The last two chapters were about commands: how to change the state of a program, and how to keep the changes in order.  This chapter gives up changing anything.  A *pure function* computes its result from its arguments alone, and does nothing else: it doesn't assign to variables, change its arguments, print, or read the clock.  Call it twice with the same arguments and you get the same result, every time, so you can replace any call by its value, and reason about a program the way you reason about algebra.

Common Lisp doesn't enforce purity, which is why so much of Part One could mix the two styles freely.  But it has everything a pure program needs: functions as values and closures, from Chapters 1.10 and 1.11; lists that can share their structure instead of being copied; `reduce`, `mapcar` and the rest of Chapter 1.16; and libraries of persistent data structures, which keep every old version of themselves.  This chapter puts them together as a frame of its own, with the discipline that Haskell and other pure languages build in, and shows where the frame's limits are.

Anne, Jubal Harshaw's Fair Witness in *Stranger in a Strange Land*, reports only what she has seen, the same way every time you ask, and never adds to it.  The chapter's language is a small pipeline language for her reports: queries over records, written as a chain of stages, compiled into a composition of pure functions, and refused at macroexpansion time if any stage tries to change what it was given.  Then, because the stages are pure, the compiler can rearrange and fuse them without changing the answer.  The epigraph is the frame's other lesson: a pure value can wait to be computed until somebody needs it.

This chapter will contain exercises on:

* What Purity Means
* Referential Transparency
* Equational Reasoning
* Immutable Data
* Sharing Structure
* A Persistent Queue
* Persistent Trees
* Persistent Maps with FSet
* Composition
* Folds
* Recursion instead of Loops
* Laziness
* Lazy Streams
* Effects at the Edges
* A Pipeline Language for Anne
* Compiling Pipelines
* Checking for Purity
* Fusing Stages
* What Purity Costs

Extra Credit exercises on:

* Memoization
* Threading State by Hand

## Exercise 2.4.1

**What Purity Means**

A pure function's result depends only on its arguments, and it has no *side effects*: no assignment that outlives it, no change to its arguments, no input or output.  Exercise 1.10.3 revisited, with a list of the side effects in Common Lisp, and functions from Part One sorted into pure and impure.

## Exercise 2.4.2

**Referential Transparency**

Replacing a call to a pure function by its value never changes a program, which is called *referential transparency*.  Checking it at the REPL, and finding the place where an impure function breaks it.

## Exercise 2.4.3

**Equational Reasoning**

Reasoning about pure code by substitution, as in algebra: why `(reverse (reverse list))` is the list, and why two `mapcar`s in a row equal one `mapcar` of the composed function, checked with examples and with FiveAM's `for-all` from Exercise 1.20.17.

## Exercise 2.4.4

**Immutable Data**

Treating data as values that are never changed: building new lists instead of changing old ones, and why changing a literal is undefined (CLHS 3.7.1).  `copy-list`, `copy-tree` and `copy-seq` for the rare time when a pure function needs a private copy to change.

## Exercise 2.4.5

**Sharing Structure**

A new list made by consing onto an old one shares the old one's conses, and that's safe when nothing changes them.  `eq` on tails to see the sharing, and how much a pure program saves by never copying what it doesn't change.  Exercise 1.4.18, from the other side.

## Exercise 2.4.6

**A Persistent Queue**

A queue that never changes: two lists, a front and a reversed back, with `enqueue` and `dequeue` that return new queues and leave the old ones as they were.  Every old version still usable, and why each operation is cheap on average.

## Exercise 2.4.7

**Persistent Trees**

A binary search tree whose `insert` copies only the path from the root to the new node and shares everything else.  Two versions of Jubal's address book, side by side, and counting the nodes they share.

## Exercise 2.4.8

**Persistent Maps with FSet**

FSet, from Quicklisp, as a library of persistent sets, maps and sequences: `fset:map`, `fset:with`, `fset:less` and `fset:lookup`, which return new collections and never change old ones.  When to reach for it instead of writing your own.

## Exercise 2.4.9

**Composition**

Building functions from functions: `alexandria:compose`, `alexandria:curry` and `alexandria:rcurry` from Chapter 1.26, and point-free definitions that never name their argument.  When composition reads better than a `lambda`, and when it doesn't.

## Exercise 2.4.10

**Folds**

`reduce` as the general loop over a list: summing, finding the largest, and building a list, with `:initial-value` and `:from-end`.  `mapcar` and `remove-if-not` written as folds, to see that they're the same pattern.

## Exercise 2.4.11

**Recursion instead of Loops**

Loops without assignment: recursion with an accumulator, from Exercise 1.11.8, in place of a variable that changes.  Tail calls, and what SBCL does with them at its default settings, which the Standard doesn't promise.

## Exercise 2.4.12

**Laziness**

Waiting to compute a value until it's needed: a `delay` macro that wraps an expression in a closure, and `force`, which runs it once and remembers the result.  Why that's only safe for pure expressions.

## Exercise 2.4.13

**Lazy Streams**

Infinite lists made of a value and a delayed rest: the natural numbers, the Fibonacci numbers and the primes, taken a few at a time.  Mapping and filtering over streams without computing more than you ask for.

## Exercise 2.4.14

**Effects at the Edges**

How a real program is built in the pure frame: a pure core that turns data into data, and a thin shell around it that reads files, prints, and talks to the world.  Anne's report on a list of observations, rewritten from a function that prints as it goes into a pure function and a printer.

## Exercise 2.4.15

**A Pipeline Language for Anne**

The language for this chapter's frame, designed on paper first as in Exercise 1.29.16: a query is a chain of stages, `where`, `select`, `sort-by`, `take` and `count`, each a pure function from a list of records to a list of records, or to a value at the end.  The queries Anne has to answer, and why the design leaves no stage a way to change a record.

## Exercise 2.4.16

**Compiling Pipelines**

A `pipeline` macro that compiles a query into a composition of functions, one for each stage, with the records as property lists.  `macroexpand-1` to read what it makes, and Anne's queries run on the observations from Exercise 2.4.14.

## Exercise 2.4.17

**Checking for Purity**

Paradigm-Oriented Programming for a pure frame: the macro walks each stage's expressions and refuses any that assign, change a place, or call a destructive function, with an error at macroexpansion time that names the stage and the operator.  What a check like this can catch, and what it can't, since purity is a property of what a function does, not of what it says.

## Exercise 2.4.18

**Fusing Stages**

Equational reasoning used by a compiler: two `where` stages in a row become one, and a `select` after a `where` is done in the same pass, without building the list in between.  The fused and unfused versions of a query, compared for their results, which are the same, and their time, which isn't.

## Exercise 2.4.19

**What Purity Costs**

The other side of Exercise 2.2.19: building new data instead of changing old data costs allocation and garbage collection, measured with `time`, and some algorithms, like shuffling a vector or a union-find, are slower without mutation.  Where the pure frame pays off, in code that's easy to test, share between threads and reason about, and where Chapter 2.5's objects, with their state, take over.

## Extra Credit Exercise 2.4.20

**Memoization**

A pure function can remember its answers, because the same arguments always give the same result: a `memoize` function built on a closure and a hash table, applied to the Fibonacci numbers, and the wrong answers you get when you memoize a function that isn't pure.

## Extra Credit Exercise 2.4.21

**Threading State by Hand**

State without mutation: a random number generator written as a pure function that returns a number and a new generator, and a computation that passes the generator from step to step.  How tedious that is, and how Chapter 2.8's State monad, made of closures, hides the passing.

<ul class="pager">
  <li class="previous"><a href="/book/2-03-21-guarded/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-XX-05-clos/">Next &raquo;</a><li>
</ul>
