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

In principle, the standard gives you the means to tell the compiler what you know about your program: declarations of types, of how much speed matters against safety and debugging, of which functions to inline, and `eval-when` to say when code runs at all.  In practice, how much a compiler does with that knowledge, and the tools for measuring what it did, belong to the implementation, so the profilers, the counts of bytes consed, the garbage collector and the efficiency notes in this chapter are SBCL's, and each exercise that uses one names what LispWorks offers instead.  We will be covering profiling your code-base, minimizing extraneous consing, static type declarations, reviewing the disassembly of your compiled code, and garbage collection, on a catapult simulator of the kind Mike might have run for Luna, starting slow and generic and ending fast; the techniques are available to every chapter after this one, wherever performance matters.  The chapter's language is called Touchstone, after the stone that gold was once rubbed on, next to a sample known to be pure, to find out whether it was real.  It has a `compare` form, which runs several versions of the same computation and reports what each one cost, checked at macroexpansion time.

This chapter contains:

* [A Prototype](/book/2-24-01-prototype/)
* [Benchmarking](/book/2-24-02-benchmarking/)
* [Profiling with SB-PROFILE](/book/2-24-03-sb-profile/)
* [Profiling with SB-SPROF](/book/2-24-04-sb-sprof/)
* [Consing](/book/2-24-05-consing/)
* [Less Consing](/book/2-24-06-less-consing/)
* [Even Less Consing](/book/2-24-07-even-less/)
* [Static Typing](/book/2-24-08-static-typing/)
* [DECLARE](/book/2-24-09-declare/)
* [Type Inference and Efficiency Notes](/book/2-24-10-inference/)
* [PROCLAIM and DECLAIM](/book/2-24-11-declaim/)
* [EVAL-WHEN](/book/2-24-12-eval-when/)
* [DISASSEMBLE](/book/2-24-13-disassemble/)
* [Inlining and Compiler Macros](/book/2-24-14-inlining/)
* [Touchstone: A Language for Benchmarks](/book/2-24-15-language/)
* [Checking at Macroexpansion Time](/book/2-24-16-checking/)
* [Garbage Collection](/book/2-24-17-gc/)
* [The Fast Version](/book/2-24-18-fast/)
* Extra Credit: [What's in an Image](/book/2-24-19-image/)
* Extra Credit: [Purifying Lisp Images](/book/2-24-20-purify/)

<ul class="pager">
  <li class="previous"><a href="/book/2-23-20-elsewhere/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-24-01-prototype/">Next &raquo;</a><li>
</ul>
