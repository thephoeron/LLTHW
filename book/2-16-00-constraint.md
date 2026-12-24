<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Constraint Programming</li>
</ol>

## Chapter 2.16

# Constraint Programming

> "If it can't be expressed in figures, it is not science; it is opinion."
> <footer>Robert A. Heinlein, <em>Time Enough for Love</em></footer>

<!-- To be verified by the author (2026-12-24): the epigraph, quoted from memory from Lazarus Long's notebooks, and the names taken from the book (Lazarus Long, Ira Weatheral, Ishtar, Hamadryad, Galahad, Tamara, Minerva, and the twins Lapis Lazuli and Lorelei Lee), have not been checked against it. -->

<!-- Outlined by Claude (2026-12-24), replacing the revision note.  Screamer is in the 2026-11-29 Quicklisp dist and loads on SBCL 2.6.11.  Exercises 2.16.1 to 2.16.18 are regular; 2.16.19 and 2.16.20 are Extra Credit, and build only on this chapter. -->

Some problems are easier to describe than to solve.  Seating Lazarus Long's family at a banquet, so that the twins sit together, nobody sits next to someone they've quarrelled with, and Lazarus has the head of the table, is easy to state, and tedious to work out by hand.  *Constraint programming* is the paradigm that takes the statement as the program: you declare the unknowns, called *variables*, the values each may take, its *domain*, and the *constraints*, the conditions a solution must satisfy, and a general solver finds the values.  Like the logic programming of Chapter 2.13, it says what, and leaves how to the system; unlike it, its unknowns range over numbers and finite sets, and its solvers are built for search.

This chapter builds a solver from the ground up: generating and testing every possibility, then *backtracking*, which abandons a partial assignment as soon as a constraint fails, then *propagation*, which removes values from domains that can't be part of any solution, and *heuristics* that choose which variable to try next.  Then it turns to Screamer, the Common Lisp library that adds nondeterminism and constraints to Lisp itself, and which Chapter 3.18 uses.

The chapter's language is a `solve` form that names variables with their domains, states constraints as ordinary Lisp expressions over them, and compiles the problem for the solver, checking at macroexpansion time that no variable is declared twice, that no domain is plainly empty, and that every constraint mentions at least one of the variables.

This chapter contains:

* [Constraint Programming](/book/2-16-01-constraint/)
* [Variables and Domains](/book/2-16-02-variables-domains/)
* [Constraints](/book/2-16-03-constraints/)
* [Generate and Test](/book/2-16-04-generate-and-test/)
* [Backtracking](/book/2-16-05-backtracking/)
* [Constraint Propagation](/book/2-16-06-propagation/)
* [Choosing What to Try Next](/book/2-16-07-choosing/)
* [Colouring a Map](/book/2-16-08-colouring/)
* [Scheduling](/book/2-16-09-scheduling/)
* [Optimization](/book/2-16-10-optimization/)
* [Constraints and Logic](/book/2-16-11-constraints-logic/)
* [Nondeterminism with Screamer](/book/2-16-12-screamer/)
* [Constraint Variables with Screamer](/book/2-16-13-screamer-constraints/)
* [A Language of Constraints](/book/2-16-14-language/)
* [Compiling Constraints](/book/2-16-15-compiling/)
* [Checking Constraints](/book/2-16-16-checking/)
* [A Seating Plan](/book/2-16-17-seating/)
* [What Constraints Cost](/book/2-16-18-costs/)
* Extra Credit: [Global Constraints](/book/2-16-19-global/)
* Extra Credit: [Local Search](/book/2-16-20-local-search/)

<ul class="pager">
  <li class="previous"><a href="/book/2-15-24-auto-save/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-16-01-constraint/">Next &raquo;</a><li>
</ul>
