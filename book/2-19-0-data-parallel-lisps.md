<div class="alert alert-warning">Marked for the author's review (2026-12-24): Chapter 2.19 has been written as one file per exercise, starting at <code>2-19-00-data-parallel-lisps.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Data-Parallel Lisps</li>
</ol>

## Chapter 2.19

# Data-Parallel Lisps

> "There ain't no such thing as a free lunch."
> <footer>Robert A. Heinlein, <em>The Moon Is a Harsh Mistress</em></footer>

<!-- To be verified by the author (2026-12-24): the epigraph, quoted from memory, and the names taken from the book (Mike, Mannie, Wyoh, Prof, and Luna's catapult), have not been checked against it. -->

<!-- Outlined by Claude (2026-12-24), replacing the revision note.  The old outline had the reader run *Lisp through STARSIM.  STARSIM's F20 source is on GitHub (LdBeth/star-lisp, ported for ASDF and Clozure CL, described there as public domain, by J. P. Massar, with Thinking Machines' 1990 copyright notices in the files); running it in the workspace was blocked pending the author's approval, so this draft builds its own small simulator with *Lisp's names and conventions, checked against STARSIM's Getting Started guide, and describes STARSIM in Exercise 2.19.12.  If STARSIM runs on SBCL once approved, Exercise 2.19.12 should run its examples instead.  Exercises 2.19.1 to 2.19.18 are regular; 2.19.19 and 2.19.20 are Extra Credit, and build only on this chapter. -->

Chapter 2.9 made a program do several things at once, each in its own thread, with locks and messages to keep them from colliding.  *Data parallelism* is a different idea: one operation, done to every element of a large collection at the same time, by as many processors as there are elements.  There's only one thread of control; the parallelism is in the data.  "Add one to every cell" is a single step, whether there are eight cells or sixty-five thousand.

The idea's Lisp history runs through the Connection Machine, built by Thinking Machines in the 1980s with up to 65,536 tiny processors, and its languages: *Lisp, Common Lisp with *parallel variables*, values that have one element in every processor; and Connection Machine Lisp, described by Guy Steele and Danny Hillis in 1986, whose *xappings* generalize arrays and whose α and β operators apply functions across them and reduce them.  STARSIM, Thinking Machines' *Lisp simulator, is preserved in the CMU AI Repository.

This chapter builds a small *Lisp of its own, on the vectors of Chapter 2.18: a simulated machine whose parallel variables are vectors with one element per processor, elementwise operations, contexts that select which processors act, reductions, scans, grid and router communication, and xappings.  The chapter's language is a `parallel` form that compiles an elementwise expression over parallel variables into a single pass, checking at macroexpansion time that every operator is one that works elementwise and every variable is declared.

This chapter will cover:

* Data-parallel programming as a paradigm, and how it differs from the concurrency of Chapter 2.9
* *Lisp (StarLisp) and its parallel variables, with a simulator built in the chapter, and the STARSIM simulator from the CMU AI Repository described
* Contexts, reductions, scans and communication between processors
* Connection Machine Lisp and its xappings (Steele and Hillis, 1986)
* Building on the vector techniques of Chapter 2.18
* A small DSL for parallel expressions, with checks at macroexpansion time
* What parallelism costs: steps, work, and Amdahl's law

## Exercise 2.19.1

**Data-Parallel Programming**

One operation on every element at once, and how that differs from threads.

## Exercise 2.19.2

**A Simulated Machine**

Processors, parallel variables as vectors, and printing them.

## Exercise 2.19.3

**Parallel Values**

Constants in every processor, each processor's own address, and applying a function in every processor.

## Exercise 2.19.4

**Elementwise Operations**

`+!!`, `<!!` and the rest: Common Lisp's functions, lifted to parallel variables.

## Exercise 2.19.5

**Contexts**

`*when` and `*all`: selecting the processors that take part.

## Exercise 2.19.6

**Assignment**

`*set`, which changes a parallel variable only in the active processors.

## Exercise 2.19.7

**Reductions**

`*sum`, `*max`, `*count` and `*or`: combining a parallel value into one.

## Exercise 2.19.8

**Scans**

Running totals in logarithmic steps, with `scan!!`.

## Exercise 2.19.9

**Neighbours**

Grid communication with `news!!`, in one and two dimensions.

## Exercise 2.19.10

**Communication**

Router communication: `pref!!` to fetch from any processor, and `*pset` to send, with combining.

## Exercise 2.19.11

**Life on a Grid**

A cellular automaton on Mike's grid of processors.

## Exercise 2.19.12

***Lisp and STARSIM**

Thinking Machines' language and its simulator, and how this chapter's simulator differs.

## Exercise 2.19.13

**Xappings**

Connection Machine Lisp's generalization of arrays: mappings from indices to values.

## Exercise 2.19.14

**Alpha and Beta**

Applying a function across xappings, and reducing them.

## Exercise 2.19.15

**A Language of Parallel Expressions**

The `parallel` form: an elementwise expression, compiled into one pass.

## Exercise 2.19.16

**Checking Parallel Expressions**

Refusing unknown operators, undeclared variables and non-elementwise functions, at macroexpansion time.

## Exercise 2.19.17

**Sorting in Parallel**

Odd-even transposition sort, with neighbours and contexts, for the catapult's loads.

## Exercise 2.19.18

**What Parallelism Costs**

Steps and work, scans against loops, and Amdahl's law.

## Extra Credit Exercise 2.19.19

**Segmented Scans**

Independent scans over segments of a parallel variable.

## Extra Credit Exercise 2.19.20

**Real Parallelism**

Running elementwise operations on real threads, with lparallel.

<ul class="pager">
  <li class="previous"><a href="/book/2-18-20-tail-calls/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-20-0-vector-databases/">Next &raquo;</a><li>
</ul>
