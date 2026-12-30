<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Pure Functional Programming</li>
</ol>

## Chapter 2.4

# Pure Functional Programming

> TODO(epigraph): <em>Stranger in a Strange Land</em>, "Waiting is.".
> <footer>Robert A. Heinlein, <em>Stranger in a Strange Land</em></footer>

<!-- To be verified by the author (2026-12-24): the epigraph's wording, and the names taken from the book (Jubal Harshaw, and Anne, his Fair Witness), have not been checked against it. -->

The last two chapters were about commands: how to change the state of a program, and how to keep the changes in order.  This chapter gives up changing anything.  A *pure function* computes its result from its arguments alone, and does nothing else: it doesn't assign to variables, change its arguments, print, or read the clock.  Call it twice with the same arguments and you get the same result, every time, so you can replace any call by its value, and reason about a program the way you reason about algebra.

Common Lisp doesn't enforce purity, which is why so much of Part One could mix the two styles freely.  But it has everything a pure program needs: functions as values and closures, from Chapters 1.10 and 1.11; lists that can share their structure instead of being copied; `reduce`, `mapcar` and the rest of Chapter 1.16; and libraries of persistent data structures, which keep every old version of themselves.  This chapter puts them together as a frame of its own, with the discipline that Haskell and other pure languages build in, and shows where the frame's limits are.

Anne, Jubal Harshaw's Fair Witness in *Stranger in a Strange Land*, reports only what she has seen, the same way every time you ask, and never adds to it.  The chapter's language is called Testimony, and it's a small pipeline language for her reports: queries over records, written as a chain of stages, compiled into a composition of pure functions, and refused at macroexpansion time if any stage tries to change what it was given.  Then, because the stages are pure, the compiler can rearrange and fuse them without changing the answer.  The epigraph is the frame's other lesson: a pure value can wait to be computed until somebody needs it.

This chapter contains:

* [What Purity Means](/book/2-04-01-purity/)
* [Referential Transparency](/book/2-04-02-transparency/)
* [Equational Reasoning](/book/2-04-03-equational/)
* [Immutable Data](/book/2-04-04-immutable/)
* [Sharing Structure](/book/2-04-05-sharing/)
* [A Persistent Queue](/book/2-04-06-queue/)
* [Persistent Trees](/book/2-04-07-trees/)
* [Persistent Maps with FSet](/book/2-04-08-fset/)
* [Composition](/book/2-04-09-composition/)
* [Folds](/book/2-04-10-folds/)
* [Recursion instead of Loops](/book/2-04-11-recursion/)
* [Laziness](/book/2-04-12-laziness/)
* [Lazy Streams](/book/2-04-13-streams/)
* [Effects at the Edges](/book/2-04-14-edges/)
* [Testimony: A Pipeline Language for Anne](/book/2-04-15-pipeline-language/)
* [Compiling Pipelines](/book/2-04-16-compiling/)
* [Checking for Purity](/book/2-04-17-purity-check/)
* [Fusing Stages](/book/2-04-18-fusing/)
* [What Purity Costs](/book/2-04-19-costs/)
* Extra Credit: [Memoization](/book/2-04-20-memoization/)
* Extra Credit: [Threading State by Hand](/book/2-04-21-threading-state/)

<ul class="pager">
  <li class="previous"><a href="/book/2-03-21-guarded/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-04-01-purity/">Next &raquo;</a><li>
</ul>
