<div class="alert alert-warning">Marked for the author's review (2026-12-24): Chapter 2.17 has been written as one file per exercise, starting at <code>2-17-00-constraint.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Constraint Programming</li>
</ol>

## Chapter 2.17

# Constraint Programming

> "If it can't be expressed in figures, it is not science; it is opinion."
> <footer>Robert A. Heinlein, <em>Time Enough for Love</em></footer>

<!-- To be verified by the author (2026-12-24): the epigraph, quoted from memory from Lazarus Long's notebooks, and the names taken from the book (Lazarus Long, Ira Weatheral, Ishtar, Hamadryad, Galahad, Tamara, Minerva, and the twins Lapis Lazuli and Lorelei Lee), have not been checked against it. -->

<!-- Outlined by Claude (2026-12-24), replacing the revision note.  Screamer is in the 2026-11-29 Quicklisp dist and loads on SBCL 2.6.11.  Exercises 2.17.1 to 2.17.18 are regular; 2.17.19 and 2.17.20 are Extra Credit, and build only on this chapter. -->

Some problems are easier to describe than to solve.  Seating Lazarus Long's family at a banquet, so that the twins sit together, nobody sits next to someone they've quarrelled with, and Lazarus has the head of the table, is easy to state, and tedious to work out by hand.  *Constraint programming* is the paradigm that takes the statement as the program: you declare the unknowns, called *variables*, the values each may take, its *domain*, and the *constraints*, the conditions a solution must satisfy, and a general solver finds the values.  Like the logic programming of Chapter 2.14, it says what, and leaves how to the system; unlike it, its unknowns range over numbers and finite sets, and its solvers are built for search.

This chapter builds a solver from the ground up: generating and testing every possibility, then *backtracking*, which abandons a partial assignment as soon as a constraint fails, then *propagation*, which removes values from domains that can't be part of any solution, and *heuristics* that choose which variable to try next.  Then it turns to Screamer, the Common Lisp library that adds nondeterminism and constraints to Lisp itself, and which Chapter 3.18 uses.

The chapter's language is a `solve` form that names variables with their domains, states constraints as ordinary Lisp expressions over them, and compiles the problem for the solver, checking at macroexpansion time that no variable is declared twice, that no domain is plainly empty, and that every constraint mentions at least one of the variables.

This chapter will cover:

* Stating what must be true of a solution, and leaving the search to the program, as a paradigm
* Variables, domains and constraints, building on logic programming (Chapter 2.14)
* Generate and test, backtracking, and constraint propagation
* Heuristics for the order of search, and optimization
* Puzzles, scheduling and seating plans
* Screamer: nondeterminism and constraint variables, pointing forward to its use in Chapter 3.18
* A small DSL for constraint problems, with checks at macroexpansion time

## Exercise 2.17.1

**Constraint Programming**

The paradigm: variables, domains and constraints, and a solver that finds values.

## Exercise 2.17.2

**Variables and Domains**

Representing a problem's unknowns and the values each may take.

## Exercise 2.17.3

**Constraints**

Conditions on some of the variables, as functions, and checking an assignment against them.

## Exercise 2.17.4

**Generate and Test**

Trying every combination of values, and why it doesn't scale.

## Exercise 2.17.5

**Backtracking**

Assigning one variable at a time, and abandoning an assignment as soon as a constraint fails.

## Exercise 2.17.6

**Constraint Propagation**

Removing values that can't be part of any solution, with arc consistency.

## Exercise 2.17.7

**Choosing What to Try Next**

Heuristics for the order of variables and values.

## Exercise 2.17.8

**Colouring a Map**

The classic constraint problem, on the fields of a farm.

## Exercise 2.17.9

**Scheduling**

Fitting the household's tasks into time slots, with precedences and shared resources.

## Exercise 2.17.10

**Optimization**

Finding the best solution, not just any, with branch and bound.

## Exercise 2.17.11

**Constraints and Logic**

How constraint programming relates to the logic programming of Chapter 2.14.

## Exercise 2.17.12

**Nondeterminism with Screamer**

`either`, `fail` and `all-values`: choice points in ordinary Lisp code.

## Exercise 2.17.13

**Constraint Variables with Screamer**

Variables whose domains Screamer narrows as constraints are asserted.

## Exercise 2.17.14

**A Language of Constraints**

The `solve` form: variables with domains, and constraints as Lisp expressions.

## Exercise 2.17.15

**Compiling Constraints**

Turning each constraint into a function of the variables it mentions, at macroexpansion time.

## Exercise 2.17.16

**Checking Constraints**

Refusing duplicate variables, plainly empty domains, misspelled names in `distinct`, and constraints on no variable, at macroexpansion time.

## Exercise 2.17.17

**A Seating Plan**

Seating Lazarus Long's family at a banquet, with the chapter's language.

## Exercise 2.17.18

**What Constraints Cost**

Exponential search in the worst case, and why the way a problem is stated matters.

## Extra Credit Exercise 2.17.19

**Global Constraints**

`all-different` as one constraint, with stronger propagation than pairs of inequalities.

## Extra Credit Exercise 2.17.20

**Local Search**

Min-conflicts: repairing a complete assignment instead of building one, for the n-queens problem.

<ul class="pager">
  <li class="previous"><a href="/book/2-16-24-auto-save/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-XX-18-probabilistic/">Next &raquo;</a><li>
</ul>
