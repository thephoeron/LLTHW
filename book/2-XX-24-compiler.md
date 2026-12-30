<div class="alert alert-warning">Marked for the author's review (2026-12-24): Chapter 2.24 has been written as one file per exercise, starting at <code>2-24-00-compiler.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">The Compiler</li>
</ol>

## Chapter 2.24

# The Compiler

> "I will accept the rules that you feel necessary to your freedom. I am free, no matter what rules surround me. If I find them tolerable, I tolerate them; if I find them too obnoxious, I break them. I am free because I know that I alone am morally responsible for everything I do."
> <footer>Robert A. Heinlein, <em>The Moon Is a Harsh Mistress</em></footer>

<!-- To be verified by the author (2026-12-24): the names taken from the book for the chapter's examples (Mike, Mannie, Wyoh, Prof, the catapult), alongside the existing epigraph; and, from memory, the CL-PPCRE benchmark against Perl in the introduction, and CMUCL's `purify` in Exercise 2.24.20. -->

<!-- Outlined by Claude (2026-12-24), replacing the old exercise stubs, and revising the old introduction; the author's review of the revised introduction is requested.  The chapter's profiling, consing and garbage-collection tools are SBCL's, since the standard says nothing about them, and each exercise that uses one says so and names what LispWorks offers instead.  Exercises 2.24.1 to 2.24.18 are regular; 2.24.19 and 2.24.20 are Extra Credit, and build only on this chapter and on Exercise 1.23.11. -->

One of the great things about Lisp is that you can write a full application with clean, straightforward, simple, dynamic code that always gives you exactly what you mean---and in fact, that's what we've been doing so far.  Applications written this way won't always be as fast as they could be, and they'll often use more memory than they need, but they will work, without you needing to worry about such things as garbage collection, static type declarations, memory allocation and deallocation, and so on.  But at this stage of development, your application isn't *done*.  It's just a prototype.

Another great thing about Lisp is that you can also optimize your applications to the point of absurdity, in the same language and often in the same file, without rewriting the hot spots in C.  When Edi Weitz released CL-PPCRE, compiled with CMUCL it outperformed Perl's regular-expression engine, which is written in highly optimized C, on his benchmarks.  That's what we'll be covering here---the tools the Common Lisp compiler offers that you'll need to milk your computer for every last GHz, and the tools you'll need to find out where those cycles are going in the first place.

In principle, the standard gives you the means to tell the compiler what you know about your program: declarations of types, of how much speed matters against safety and debugging, of which functions to inline, and `eval-when` to say when code runs at all.  In practice, how much a compiler does with that knowledge, and the tools for measuring what it did, belong to the implementation, so the profilers, the counts of bytes consed, the garbage collector and the efficiency notes in this chapter are SBCL's, and each exercise that uses one names what LispWorks offers instead.  We will be covering profiling your code-base, minimizing extraneous consing, static type declarations, reviewing the disassembly of your compiled code, and garbage collection, on a catapult simulator of the kind Mike might have run for Luna, starting slow and generic and ending fast; the techniques are available to every chapter after this one, wherever performance matters.  The chapter's language is a `compare` form, which runs several versions of the same computation and reports what each one cost, checked at macroexpansion time.

This chapter will cover:

* Measuring before optimizing: benchmarking with repeated runs, building on `time` from Exercise 1.20.10
* Deterministic profiling with sb-profile, and statistical profiling with sb-sprof
* Consing: where allocation comes from, and how to avoid it with destructive operations, preallocated and specialized arrays, and `dynamic-extent`
* Static typing in a dynamic language: type declarations, `the`, and what they mean at different levels of `safety`
* `declare`, `proclaim` and `declaim`, and the `optimize` qualities from Exercise 1.20.4
* Type inference, and the efficiency notes SBCL gives when it can't optimize
* `eval-when`, and code that runs at compile time
* `disassemble`, and reading the machine code of generic and typed functions
* Inlining and compiler macros, from Exercises 1.20.6 and 2.7.9, as optimizations
* Garbage collection: generations, `room`, and what the collector costs
* A small DSL for comparing versions of a computation, with checks at macroexpansion time

## Exercise 2.24.1

**A Prototype**

The catapult simulator written the simple way: generic arithmetic, lists, and no declarations.

## Exercise 2.24.2

**Benchmarking**

Repeated runs, warm-up, and why one call to `time` isn't a measurement.

## Exercise 2.24.3

**Profiling with SB-PROFILE**

Counting calls and time per function, deterministically.

## Exercise 2.24.4

**Profiling with SB-SPROF**

Sampling where the time goes, statistically.

## Exercise 2.24.5

**Consing**

Where the bytes come from: boxed floats, intermediate lists, and `&rest` arguments.

## Exercise 2.24.6

**Less Consing**

Destructive operations, `map-into`, and reusing what was already allocated.

## Exercise 2.24.7

**Even Less Consing**

Specialized arrays of `double-float`, and `dynamic-extent`.

## Exercise 2.24.8

**Static Typing**

Type declarations and `the`: assertions or promises, depending on `safety`.

## Exercise 2.24.9

**DECLARE**

Local declarations of types and `optimize` qualities.

## Exercise 2.24.10

**Type Inference and Efficiency Notes**

What SBCL works out for itself, and what it tells you when it can't.

## Exercise 2.24.11

**PROCLAIM and DECLAIM**

Global declarations, `ftype`, and the difference between the two.

## Exercise 2.24.12

**EVAL-WHEN**

Compile time, load time and run time, and code that has to exist at each.

## Exercise 2.24.13

**DISASSEMBLE**

The machine code of the generic and the typed versions, side by side.

## Exercise 2.24.14

**Inlining and Compiler Macros**

Removing calls, and rewriting them, without changing what they mean.

## Exercise 2.24.15

**A Language for Benchmarks**

`compare`: several versions of a computation, run the same way, with their costs.

## Exercise 2.24.16

**Checking at Macroexpansion Time**

Unknown options, impossible run counts and versions that can't be compared, caught before anything runs.

## Exercise 2.24.17

**Garbage Collection**

Generations, `room`, and what a collection costs.

## Exercise 2.24.18

**The Fast Version**

Everything at once, measured against the prototype.

## Extra Credit Exercise 2.24.19

**What's in an Image**

The heap, and what saving it with `save-lisp-and-die` keeps, building on Exercise 1.23.11.

## Extra Credit Exercise 2.24.20

**Purifying Lisp Images**

What purifying an image meant for older collectors, and what SBCL's generational collector does instead.

<ul class="pager">
  <li class="previous"><a href="/book/2-23-20-elsewhere/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-XX-25-2d-game/">Next &raquo;</a><li>
</ul>
