<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Structured Programming</li>
</ol>

## Chapter 2.3

# Structured Programming

> TODO(epigraph): <em>Time Enough for Love</em>, "Place your clothes and weapons".
> <footer>Robert A. Heinlein, <em>Time Enough for Love</em></footer>

<!-- To be verified by the author (2026-12-24): the epigraph's wording, and the names taken from the book (Lazarus Long and Dora, his ship's computer), have not been checked against it. -->

In the last chapter, a program was a list of orders and a set of labels, and any line could jump to any other.  That's how the machine works, and it's how the first programs were written, but it makes a program hard to read: to know what's true at a label, you have to find every `GOTO` that leads there.  In 1968, Edsger Dijkstra wrote a short letter to the *Communications of the ACM*, printed under the title "Go To Statement Considered Harmful," arguing that the jumps should go.  Two years before, Corrado Böhm and Giuseppe Jacopini had proved that they could: any program built from jumps can be rebuilt from three structures alone, a sequence of steps, a choice between two, and a loop.

*Structured programming* is imperative programming with its control flow put where you can find it in the dark.  Every piece of the program has one way in and one way out, and the only jumps are the ones the structure names: leaving a loop early, returning from a function, or unwinding to a handler when something goes wrong.  You've been writing this way since Part One, with `if`, `cond`, `dolist` and `loop`; this chapter looks at those tools as a frame of their own, at the structured exits Common Lisp adds to them, `block`, `return-from`, `catch`, `throw` and `unwind-protect`, and at how to reason about a program written with them.

The chapter's language is called Shipshape, a sailor's word for having everything in its proper place, so that you can find it in the dark, as the epigraph advises.  It's a small structured language for Dora, the computer of Lazarus Long's ship, with `if`, `while`, `repeat` and named exits, and nothing else: no line numbers and no `goto`.  The macro that compiles it checks that every exit names a loop it's inside.  Then it does what Böhm and Jacopini proved could be done, and turns Mike's BASIC programs from Chapter 2.2 into Shipshape, jumps and all.

This chapter contains:

* [Three Structures](/book/2-03-01-three-structures/)
* [Sequence](/book/2-03-02-sequence/)
* [Selection](/book/2-03-03-selection/)
* [Iteration](/book/2-03-04-iteration/)
* [Blocks](/book/2-03-05-blocks/)
* [Hidden Blocks](/book/2-03-06-hidden-blocks/)
* [Leaving Early](/book/2-03-07-leaving-early/)
* [Named Loops](/book/2-03-08-named-loops/)
* [UNWIND-PROTECT, Structured](/book/2-03-09-unwind-protect/)
* [CATCH and THROW](/book/2-03-10-catch-throw/)
* [Conditions as Structure](/book/2-03-11-conditions/)
* [Loop Invariants](/book/2-03-12-invariants/)
* [Stepwise Refinement](/book/2-03-13-refinement/)
* [Böhm and Jacopini by Hand](/book/2-03-14-bohm-jacopini/)
* [Shipshape: A Language for Dora](/book/2-03-15-language/)
* [Compiling Dora's Language](/book/2-03-16-compiling/)
* [Checking Exits](/book/2-03-17-checking/)
* [Structuring Mike's BASIC](/book/2-03-18-structuring-basic/)
* [What Structure Costs](/book/2-03-19-costs/)
* Extra Credit: [Finding the Loops in BASIC](/book/2-03-20-finding-loops/)
* Extra Credit: [Guarded Commands](/book/2-03-21-guarded/)

<ul class="pager">
  <li class="previous"><a href="/book/2-02-21-jump-tables/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-03-01-three-structures/">Next &raquo;</a><li>
</ul>
