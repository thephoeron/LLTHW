<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Aspect-Oriented Programming</li>
</ol>

## Chapter 2.22

# Aspect-Oriented Programming

> TODO(epigraph): <em>Time for the Stars</em>, Ch. 15, "Harry, I need advice.".
> <footer>Robert A. Heinlein, <em>Time for the Stars</em></footer>

<!-- To be verified by the author (2026-12-30): the names taken from Time for the Stars, written from memory: Tom Bartlett and his twin Pat, Uncle Steve, Maudie, Vicky, Dusty, Captain Urquhart and Dr. Babcock, and the special communicators; I am least sure of Dusty, Urquhart and Babcock. The landing party, its drill, its ranks and its fight with the natives are invented for the examples. -->

<!-- Outlined by Claude (2026-12-24), replacing the revision note.  Library check: cl-advice, which advises ordinary functions, is in the 2026-11-29 Quicklisp dist (its release there is from 2023-02-14); no library of pointcuts and weaving was found, so the chapter builds its own with the Metaobject Protocol of Chapter 2.21.  Exercises 2.22.1 to 2.22.18 are regular; 2.22.19 and 2.22.20 are Extra Credit, and build only on this chapter. -->

Some concerns don't belong to any one part of a program.  Logging every order a crewman is given, checking every order against the crewman's rank, timing every drill: each touches dozens of functions, and written into each of them, it *tangles* the functions' real work with code that has nothing to do with it, and *scatters* the concern itself across the program, so that changing how logging works means changing every function that logs.  These are *cross-cutting concerns*, and *aspect-oriented programming* is the paradigm that writes each one in one place, as an *aspect*, and adds it to the program from outside.

Common Lisp has had the essential mechanism since before the paradigm had a name.  Flavors, on the Lisp Machine, had *daemons*, methods that ran before and after a primary method, and CLOS inherited them as `:before`, `:after` and `:around` methods, from Chapter 2.5: code that a generic function runs without its primary methods knowing.  Gregor Kiczales, one of the authors of the Metaobject Protocol, went on to lead the team at Xerox PARC that named aspect-oriented programming and built AspectJ for Java.

This chapter starts from methods as advice, adds advice to ordinary functions with the cl-advice library, then builds the rest of the paradigm with the MOP of Chapter 2.21: *join points*, the places advice can apply, *pointcuts*, which pick them out, and *weaving*, which applies an aspect to every join point a pointcut picks, and *unweaving*, which takes it away again.  Method combinations, defined with `define-method-combination`, give another way to build aspects into the object system itself.  The chapter's language is called Reveille, after the bugle call that gets a whole camp out of bed at once, without anyone going from bunk to bunk.  It has an `aspect` form that states a pointcut and its advice, checked at macroexpansion time, and woven by a function.

This chapter contains:

* [Cross-Cutting Concerns](/book/2-22-01-cross-cutting/)
* [Advice with Methods](/book/2-22-02-advice-methods/)
* [Around Advice](/book/2-22-03-around/)
* [An Aspect in Its Own File](/book/2-22-04-own-file/)
* [Advising Ordinary Functions](/book/2-22-05-cl-advice/)
* [Join Points and Pointcuts](/book/2-22-06-pointcuts/)
* [Finding Join Points](/book/2-22-07-finding/)
* [Weaving](/book/2-22-08-weaving/)
* [Unweaving](/book/2-22-09-unweaving/)
* [Method Combinations](/book/2-22-10-method-combinations/)
* [Contracts as a Method Combination](/book/2-22-11-contracts/)
* [Mixins as Aspects](/book/2-22-12-mixins/)
* [Reveille: A Language of Aspects](/book/2-22-13-language/)
* [Checking Aspects](/book/2-22-14-checking/)
* [Aspects for a Dynamic Extent](/book/2-22-15-dynamic/)
* [The Landing Party's Drill](/book/2-22-16-drill/)
* [Aspects Elsewhere](/book/2-22-17-elsewhere/)
* [What Aspects Cost](/book/2-22-18-costs/)
* Extra Credit: [Slots as Join Points](/book/2-22-19-slots/)
* Extra Credit: [Advice on Advice](/book/2-22-20-ordering/)

<ul class="pager">
  <li class="previous"><a href="/book/2-21-20-funcallable/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-22-01-cross-cutting/">Next &raquo;</a><li>
</ul>
