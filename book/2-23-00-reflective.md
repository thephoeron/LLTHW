<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Reflective Programming</li>
</ol>

## Chapter 2.23

# Reflective Programming

> TODO(epigraph): "&mdash;All You Zombies&mdash;", "I know where I came from".
> <footer>Robert A. Heinlein, "&mdash;All You Zombies&mdash;"</footer>

<!-- To be verified by the author (2026-12-24): the epigraph, quoted from memory, and the names taken from the story (the Temporal Bureau, Pop's Place, the Ouroboros ring, the Unmarried Mother), have not been checked against it.  Also from memory, and to be checked: the dates and authors of 3-Lisp, Brown, Blond, Black and Pink in Exercises 2.23.16 and 2.23.20, and the description of how Black ran unchanged levels directly. -->

<!-- Outlined by Claude (2026-12-24), replacing the revision note.  No library is used: the chapter's interpreters are written from scratch, as 3-Lisp's and its successors' were.  Exercises 2.23.1 to 2.23.18 are regular; 2.23.19 and 2.23.20 are Extra Credit, and build only on this chapter. -->

A program that can examine itself is *introspective*: Chapter 1.24 asked Lisp for a function's documentation and arguments, and Chapter 2.21 asked a class for its slots and its superclasses.  A program that can also change what it examines, and have the change take effect, is *reflective*.  Chapter 2.21 crossed that line for the object system, changing how slots are stored and how instances are made, by writing methods on the protocol the object system itself runs on.  This chapter crosses it for evaluation: a language whose programs can lay hands on the interpreter running them.

Brian Cantwell Smith built the first such language, 3-Lisp, in his 1982 thesis at MIT.  In 3-Lisp, a *reflective procedure* doesn't receive its arguments' values: it receives the expressions themselves, the environment they were to be evaluated in, and the continuation waiting for their value, all *reified*, made into ordinary data, and it runs one level up, as part of the interpreter that was running the program.  When it's done, it *reflects*, handing a value back to the continuation, and the program continues one level down.  And since the interpreter at that level is itself a program, it can be reflected on as well, from a level above it: 3-Lisp is conceptually an infinite *tower* of interpreters, each running the one below.

This chapter writes that tower in Common Lisp, small enough to read in an evening: an interpreter for a little Lisp, rewritten in the continuation-passing style of Exercise 1.10.13 so that its continuations can be handed to programs, then reflective procedures, then the tower, built lazily, a level at a time, only when a program reaches up for it.  An interpreter for the little Lisp written in itself shows the price of interpreting interpreters, and a compiler that collapses the levels shows how to stop paying it, and why reflection limits how far it can.  The chapter's language is called Ouroboros, after the snake that eats its own tail, which is also the ring on the bartender's finger in the story that this chapter's epigraph comes from.  It has a `tower` form that checks a program in the little Lisp at macroexpansion time, before any level of the tower runs it, and the chapter ends with the questions no level of any tower can answer about programs in general.

This chapter contains:

* [Introspection and Reflection](/book/2-23-01-introspection/)
* [Code as Data](/book/2-23-02-code-as-data/)
* [A Small Lisp](/book/2-23-03-small-lisp/)
* [Primitives and Definitions](/book/2-23-04-primitives/)
* [The Interpreter in Continuation-Passing Style](/book/2-23-05-cps/)
* [Continuations as Values](/book/2-23-06-call-cc/)
* [Reification](/book/2-23-07-reification/)
* [Reflection](/book/2-23-08-reflection/)
* [Special Forms from Inside](/book/2-23-09-special-forms/)
* [Changing the Interpreter from Inside](/book/2-23-10-changing/)
* [The Tower](/book/2-23-11-tower/)
* [An Infinite Tower, Lazily](/book/2-23-12-lazily/)
* [Ouroboros: A Language for the Tower](/book/2-23-13-language/)
* [Checking at Macroexpansion Time](/book/2-23-14-checking/)
* [A Meta-Circular Interpreter](/book/2-23-15-meta/)
* [Collapsing the Tower](/book/2-23-16-collapse/)
* [Whether a Program Halts](/book/2-23-17-halting/)
* [Whether Two Programs Are Equivalent](/book/2-23-18-equivalence/)
* Extra Credit: [A Breakpoint from Inside](/book/2-23-19-breakpoint/)
* Extra Credit: [Reflection Elsewhere](/book/2-23-20-elsewhere/)

<ul class="pager">
  <li class="previous"><a href="/book/2-22-20-ordering/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-23-01-introspection/">Next &raquo;</a><li>
</ul>
