<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Series, Generators, and Gatherers</li>
</ol>

## Chapter 2.8

# Series, Generators, and Gatherers

> TODO(epigraph): <em>Citizen of the Galaxy</em>, Ch. 15, p. 164, "I'm not lazy, I'm efficient.".
> <footer>Robert A. Heinlein, <em>Citizen of the Galaxy</em></footer>

<!-- To be verified by the author (2026-12-12): this epigraph is taken from Wikiquote, which cites Citizen of the Galaxy, Chapter 15, p. 164; its wording and its speaker have not been checked against the book. Citizen of the Galaxy is also the source of the epigraphs of Chapters 1.6 and 1.27. Example names will come from the novel (Thorby, Baslim, the Sisu, Jubbul and others), checked against the Heinlein Society concordance when the chapter is drafted. -->

<!-- Outline revised on 2026-12-12, and reviewed in Step A on 2026-12-24 (Decision 36: Series is the chapter's language; the PRODUCING exercise points back to Chapter 2.2 instead of an Extra Credit exercise). Libraries: series 2.2.11 (Quicklisp release series-20131111-git) and cl-transducers 1.7.0 (system transducers, Quicklisp release cl-transducers-20261129-git), both loaded and checked in SBCL 2.6.11. -->

In Chapter 1.16 you met two ways to repeat yourself.  Mapping functions like `mapcar` say *what* you want done to every element, and they compose nicely: map one function over a list, filter the result, then add it up.  But each step builds a whole new list for the next step to read, only to throw it away.  Loops like `do` and `loop` build nothing they don't need, but they say *how*, one variable and one step at a time, and two loops don't compose into a third.  Richard C. Waters' *Series* library gives you both at once.  A *series* is a data type much like a sequence, and you write with it in the functional style you learned in Chapter 1.10; but when you compile your code, Series turns the whole expression into a single loop, with none of the intermediate lists.  That transformation is called *fusion*, or *deforestation*.  Series was described in Appendix A of the second edition of *Common Lisp: The Language*, though it never became part of the ANSI Standard, and it's still available through Quicklisp.

Appendix B of the same book, by Crispin Perdue and Waters, adds *generators* and *gatherers*: input and output streams of values that you pull elements from, or push elements into, one at a time.  They are where the functional style stops, because taking an element from a generator changes it, and they are a good place to look at how other languages deal with the same problem.  Haskell confines mutable state with its `ST` monad, where Series rewards you for confining it to one lexical scope; Clojure's *transducers*, which share a name with one of Waters' kinds of series function but not its design, compose at run time instead of at compile time.  You'll try Clojure's model without leaving Lisp, through the cl-transducers library, and you'll write a small State monad of your own out of closures.

Series is this chapter's language, and the one in Part Two that you use rather than build: a language of series expressions, which its macros compile into loops, and check as they do, warning at macroexpansion time when an expression breaks the restrictions that fusion needs.  By the end of this chapter, you'll be able to write data-processing code that reads like a chain of mapping functions and runs like a hand-written loop, and you'll know when it can't be fused and why.  Series does its fusing as a macro, while your code is being compiled; you'll see what the compiler does after that in Chapter 2.24.

This chapter contains:

* [What Is a Series?](/book/2-08-01-what-is-a-series/)
* [Loading Series](/book/2-08-02-loading/)
* [Scanners](/book/2-08-03-scanners/)
* [Mapping](/book/2-08-04-mapping/)
* [Collectors](/book/2-08-05-collectors/)
* [Simple Transducers: Truncation](/book/2-08-06-truncation/)
* [Complex Transducers: Choosing and Splitting](/book/2-08-07-choosing/)
* [Unbounded Series](/book/2-08-08-unbounded/)
* [Altering Series](/book/2-08-09-altering/)
* [Optimizable Series Expressions](/book/2-08-10-optimizable/)
* [When Fusion Fails](/book/2-08-11-fusion-fails/)
* [Defining Your Own Series Functions](/book/2-08-12-defining/)
* [PRODUCING](/book/2-08-13-producing/)
* [Generators](/book/2-08-14-generators/)
* [Gatherers](/book/2-08-15-gatherers/)
* [Generators and Gatherers Are Closures](/book/2-08-16-closures/)
* [A State Monad Made of Closures](/book/2-08-17-state-monad/)
* [Containing Mutation: Series and Haskell's ST](/book/2-08-18-st/)
* [Clojure's Transducers, in Common Lisp](/book/2-08-19-transducers/)
* [Series and Transducers, Side by Side](/book/2-08-20-side-by-side/)
* [Other Languages, Other Pipelines](/book/2-08-21-other-languages/)
* [One Problem, Three Ways: LOOP, Iterate, and Series](/book/2-08-22-three-ways/)
* Extra Credit: [Writing Your Own Transducers](/book/2-08-23-own-transducers/)

<ul class="pager">
  <li class="previous"><a href="/book/2-07-21-compile-time/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-08-01-what-is-a-series/">Next &raquo;</a><li>
</ul>
