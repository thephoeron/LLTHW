<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-12):</strong> Chapter 1.17 has been written as one file per exercise, starting at <code>1-17-00-iterate.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Revisiting Loops with Iterate</li>
</ol>

## Chapter 1.17

# Revisiting Loops with Iterate

> "People do what they want to, every time.  If it pains them to make a choice---if the choice looks like a 'sacrifice'---you can be sure that it is no nobler than the discomfort caused by greediness... the necessity of deciding between two things you want when you can't have both."
> <footer>Robert A. Heinlein, <em>Stranger in a Strange Land</em></footer>

<!-- To be verified by the author (2026-12-12): this epigraph's wording and punctuation (the em dashes and the unspaced ellipsis) have not been checked against the novel. Stranger in a Strange Land is also the source of the epigraph of Chapter 1.29. Example names will come from the novel (Mike, Jubal, Jill, Ben, Anne, Duke and others, and coined words such as grok and water brother), checked against the novel when the chapter is drafted. -->

<!-- Outline revised on 2026-12-12. Library: iterate 1.6.0 (Quicklisp release iterate-release-d27d7ff4-git, dist 2026-11-29), loaded and checked in SBCL 2.6.11 against the Iterate manual in the release's doc/iterate.texinfo. -->

In Chapter 1.16 you learned the `loop` macro, and you saw what Lispers like and dislike about it.  It covers almost every kind of iteration in a single form, but its clauses aren't Lisp forms: they're keywords strung together in a little language of their own, without parentheses to show where one clause ends and the next begins.  And you can't portably add clauses of your own to it.

Iterate is a library that answers both complaints.  Jonathan Amsterdam introduced it in a working paper from the MIT AI Lab called *Don't Loop, Iterate*, and it's still maintained today.  An Iterate form does most of what a `loop` does, and some things `loop` can't, but every clause in it is a parenthesized form that looks like a function call, and any other Lisp form can sit between the clauses with its usual meaning.  Iterate reads its whole body, expanding macros as it goes and finding clauses at any depth.  That's what makes it extensible: a new clause is just a macro, and you'll write clauses and drivers of your own before the end of this chapter.

Iterate isn't a replacement for everything you learned in Chapter 1.16.  It leaves some of `loop`'s features out on purpose---parallel stepping is the best-known one---and it moves some of your code around in ways you need to know about.  Some Lispers who learn Iterate go back to `loop`, and some never look back.  Either way, writing the same jobs both ways will teach you more about each of them, and at the end of the chapter you'll be able to choose for yourself.  In Chapter 2.6 you'll meet one more alternative, Series, which takes a different approach to the same problem.

This chapter will contain exercises on:

* Loading Iterate and Setting Up Your Package
* Iterate and `LOOP`, Side by Side
* Numerical Drivers
* Sequence Drivers
* Generalized Drivers
* Drivers Stay Where You Put Them
* Generators
* No Parallel Stepping: Using `PREVIOUS`
* Variable Binding and Setting
* Destructuring
* Accumulations
* Reductions
* Multiple Accumulations
* Finders
* Aggregated Boolean Tests
* Control Flow
* Code Placement
* Named Blocks and Nested Iterations
* Problems with Code Movement
* Types and Declarations
* Writing Your Own Clauses
* Writing Your Own Drivers
* Iterate Style

Extra Credit exercises on:

* What `ITER` Expands Into

## Exercise 1.17.1

**Loading Iterate and Setting Up Your Package**

Loading Iterate with Quicklisp, as in Exercise 1.12.17; defining a package that uses both `:cl` and `:iterate`, pointing back to packages in Exercise 1.12.6; `iter` and `iterate` are two names for the same macro.  Using Iterate without using its package: the first word of each clause must be Iterate's own symbol, as in `(iter:iter (iter:for i from 1 to 3) (iter:collect i))`, because Iterate recognizes the first word by identity and the other words by name, pointing back to symbols and packages in Chapter 1.12.  `display-iterate-clauses` for on-line help.

## Exercise 1.17.2

**Iterate and LOOP, Side by Side**

A few `loop`s from Chapter 1.16 rewritten with `iter`, and what changes: every clause is a parenthesized form; ordinary Lisp forms sit between clauses and clauses can be nested inside them; there's no `it`, so you bind the value yourself; and there's no `return` clause, because an ordinary `return` already works, pointing back to Exercise 1.16.6.

## Exercise 1.17.3

**Numerical Drivers**

`for ... from`, `to`, `below`, `downfrom`, `downto` and `by`, compared with `loop`'s counting clauses from Exercise 1.16.17; `repeat`; a driver with no upper limit, and how the iteration ends when another clause stops it.

## Exercise 1.17.4

**Sequence Drivers**

`for ... in` and `for ... on` for lists, compared with Exercise 1.16.18; `in-vector`, `in-string` and `in-sequence`, and their `index-of-vector`, `index-of-string` and `index-of-sequence` counterparts; `by` and the other keywords these drivers share; reading forms or lines with `in-stream`, pointing back to streams in Chapter 1.2; `in-package`, for the symbols of a package, pointing back to Chapter 1.12.  Iterate's hash-table driver waits for Chapter 2.5, as `maphash` does.

## Exercise 1.17.5

**Generalized Drivers**

`for ... next`, which steps a variable to whatever an expression returns and ends the iteration when you call `terminate`; `for ... =`, set on every iteration; `for ... initially ... then ...`, which takes the place of `loop`'s `for ... = ... then ...`, a common slip when you move from one to the other.

## Exercise 1.17.6

**Drivers Stay Where You Put Them**

`loop` steps all of its driver variables at the top of each iteration, as you saw in Exercise 1.16.21; Iterate steps each one where its clause is written, so a driver can come after a `while` test and only steps when the test passes.  The same job written both ways, with different results.

## Exercise 1.17.7

**Generators**

`generate` in place of `for`, for a driver that only steps when you ask it to with `next`; pairing items from one list with the next value of a counter only when a test passes; how a generator differs from a driver that steps every time.

## Exercise 1.17.8

**No Parallel Stepping: Using PREVIOUS**

`loop`'s `for ... and ...` from Exercise 1.16.21 steps variables in parallel; Iterate deliberately has no equivalent, and its manual explains why; `for ... previous` handles the most common reason for wanting it, remembering last time's value; what happens if you write `and` between Iterate clauses out of `loop` habit.

## Exercise 1.17.9

**Variable Binding and Setting**

`with` for a variable that isn't stepped, bound in sequence like `let*` from Chapter 1.8; `for ... =` and `for ... initially ... then ...` compared with `with` and `setf`; `first-iteration-p`, `first-time-p` and `if-first-time`, for the common job of putting separators between items.

## Exercise 1.17.10

**Destructuring**

Destructuring in a `for` clause, as in Exercise 1.16.18, with a dotted pair or a nested list; `dsetq` for destructuring assignment in the body; working through an alist from Chapter 1.5 one pair at a time.

## Exercise 1.17.11

**Accumulations**

`collect`, with `at beginning` and `result-type`; `adjoining`, `appending`, `nconcing` and `unioning`, compared with `loop`'s accumulation clauses from Exercise 1.16.19, with `adjoining` and `unioning` leaving out items that are already there, compared by `eql` as in Exercise 1.13.4; `accumulate ... by` for an accumulation of your own design; `into` a named variable.

## Exercise 1.17.12

**Reductions**

`sum`, `multiplying`, `counting`, `maximize` and `minimize`; `reducing ... by` with `initial-value`, compared with `reduce` from Exercise 1.16.15.

## Exercise 1.17.13

**Multiple Accumulations**

Several accumulations in one `iter`, each `into` its own variable, as in Exercise 1.16.19; returning them with `finally`; the error Iterate gives when two different kinds of accumulation are aimed at the same variable.

## Exercise 1.17.14

**Finders**

`finding ... such-that`, which stops at the first match and returns it; `finding ... maximizing` and `finding ... minimizing`, which return the item with the best score instead of the score; the `on-failure` default.  The same jobs written with `loop` and `find-if`, for comparison.

## Exercise 1.17.15

**Aggregated Boolean Tests**

`always`, `never` and `thereis`, compared with the mapping predicates from Exercise 1.16.13 and `loop`'s versions from Exercise 1.16.20; why `thereis` counts as an accumulation in Iterate, and what that means for the other accumulations in the same form.

## Exercise 1.17.16

**Control Flow**

`while` and `until`; `leave`, to stop with a value; `finish`, to stop and still run the `finally` code; `next-iteration`, to skip the rest of the body; `terminate`, from Exercise 1.17.5; how each of them compares with `return`.

## Exercise 1.17.17

**Code Placement**

`initially` and `finally`, compared with Exercise 1.16.21; `after-each`, for code that runs at the end of every iteration; `else`, for code that runs at the end only if the `else` clause itself was never reached, so that inside a `when` it runs only if the `when` never succeeded; `finally-protected`, which runs even when the iteration is left early with `return` or `return-from`, pointing back to `block` and `return-from` in Exercise 1.11.2, and the special operator `unwind-protect` that it expands into, explained just far enough for this exercise.

## Exercise 1.17.18

**Named Blocks and Nested Iterations**

Naming an `iter` and leaving it with `return-from`, as with `loop`'s `named` from Exercise 1.16.21; the `in` clause, which lets an inner `iter` collect into the result of an outer one, so you can gather the results of nested iterations into one list without building it yourself.

## Exercise 1.17.19

**Problems with Code Movement**

Some clauses move their code out of the place you wrote it: `initially` and `finally`, the variables of `into` and `with`, and the initial values of `reducing` and `accumulate`.  An `initially` inside a `let` refers to a different variable than it seems to; the cases Iterate catches and signals an error for, and the one it can't, where a variable changed in the body doesn't change a reduction's initial value.

## Exercise 1.17.20

**Types and Declarations**

Just enough about type declarations to use them, with `declare` and `the`, pointing back to type specifiers in Exercise 1.13.15 and forward to Chapter 2.5; many implementations of `loop`, SBCL's among them, declare the types of its variables whether you ask them to or not, while Iterate never does unless you ask with `(declare (declare-variables))`; checking what Iterate generates with `macroexpand-1`, pointing back to Chapter 1.11.

## Exercise 1.17.21

**Writing Your Own Clauses**

A clause is a macro: an ordinary `defmacro` that expands into Iterate clauses works anywhere in an `iter` body; `defmacro-clause` for a clause with Iterate's keyword syntax, built on `reducing` or `accumulate`; `defsynonym` for another name for an existing clause; why your macros should return freshly built lists, pointing back to Exercise 1.16.10.

## Exercise 1.17.22

**Writing Your Own Drivers**

`defmacro-driver` for a new `for` clause, such as one that steps through a list two items at a time; supporting `generate` as well as `for`; `defclause-sequence` for a driver over a kind of sequence that has its own element and length functions.

## Exercise 1.17.23

**Iterate Style**

Rewriting a few jobs from Exercise 1.16.23 with `iter`, to see where Iterate reads better than `loop` and where it doesn't; how to lay out a long `iter`; choosing between the mapping functions, `loop` and Iterate for a given job.  A sentence pointing ahead to Series in Chapter 2.6 as a different approach to the same problem.

## Extra Credit Exercise 1.17.24

**What ITER Expands Into**

Expanding a small `iter` form with `macroexpand-1`, pointing back to Chapter 1.11, and reading the `block`, `tagbody` and `go` forms it turns into, building on Extra Credit Exercise 1.16.24; finding where each clause's code ended up, which shows the code movement from Exercise 1.17.19 and each driver stepping where it was written, from Exercise 1.17.6; comparing it with the expansion of the same job written with `loop`.

<ul class="pager">
  <li class="previous"><a href="/book/1-16-25-alexandria-mapping/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-XX-18-format/">Next &raquo;</a><li>
</ul>
