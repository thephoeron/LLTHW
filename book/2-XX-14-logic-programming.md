<div class="alert alert-warning">Marked for the author's review (2026-12-24): Chapter 2.14 has been written as one file per exercise, starting at <code>2-14-00-logic-programming.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Logic Programming</li>
</ol>

## Chapter 2.14

# Logic Programming

> "Logic is a feeble reed, friend."
> <footer>Robert A. Heinlein, <em>The Number of the Beast</em></footer>

<!-- To be verified by the author (2026-12-24): the epigraph, quoted from memory and cut at the end of its first sentence, and the names taken from the book (Zeb Carter, Deety, Jake Burroughs, Hilda Corners, and the car Gay Deceiver), have not been checked against it. -->

<!-- Outlined by Claude (2026-12-24), replacing the revision note.  Exercises 2.14.1 to 2.14.19 are regular; 2.14.20 and 2.14.21 are Extra Credit, and build only on this chapter.  Semi-naive evaluation, negation and stratification are taught in full here, because Exercises 1.29.13 to 1.29.15 are Extra Credit. -->

Chapter 1.29 built a small Datalog: facts, rules and queries, evaluated by applying every rule until nothing new appears.  That's the heart of *logic programming*, the paradigm in which a program is a set of statements about what's true, and running it means asking questions, which the system answers by deduction.  You say what, and the system works out how.

This chapter starts from the logic underneath, propositions, connectives and quantifiers, and then builds a complete Datalog engine, with the efficient evaluation, negation and stratification that Chapter 1.29 left to its Extra Credit.  Then it goes beyond Datalog, to the Horn clauses of Prolog, where terms can be built from function symbols, which needs *unification* to match two patterns against each other, *resolution* to work backwards from a question to the facts that answer it, and *backtracking* to find every answer.  The unifier follows Peter Norvig's in *Paradigms of Artificial Intelligence Programming*.

The examples come from the four travellers of *The Number of the Beast*, and their car, Gay Deceiver, whose computer plans their trips between universes.  The chapter's language is a `rules` form that states facts and rules together, and checks at macroexpansion time that every predicate is used with one number of arguments, that every rule is safe, and that negation can be stratified.  It lays the groundwork for Chapter 3.18, which uses logic programming to explain what went wrong.

This chapter will cover:

* Formal logic: propositions, connectives, truth tables, predicates and quantifiers
* A full implementation of Datalog: semi-naive evaluation, negation and stratified evaluation
* Recursive rules
* Horn clauses with function symbols: unification, resolution and backtracking, with PAIP as the reference for unification
* A small DSL for rules, with checks at macroexpansion time
* The groundwork for Chapter 3.18

## Exercise 2.14.1

**Formal Logic**

Propositions, connectives and truth tables, with Lisp functions for each connective.

## Exercise 2.14.2

**Predicates and Quantifiers**

Statements about things, and "for all" and "there exists" over a finite domain, with `every` and `some`.

## Exercise 2.14.3

**Logic Programming**

The paradigm: facts, rules and queries, from Chapter 1.29, and deduction as a way of running a program.

## Exercise 2.14.4

**A Datalog Engine**

Facts indexed by predicate, matching, and naive evaluation, in a file of its own.

## Exercise 2.14.5

**Semi-Naive Evaluation**

Joining each rule only with the facts that are new since the last round.

## Exercise 2.14.6

**Negation**

Rules that say what isn't so, and the safety rule that keeps them finite.

## Exercise 2.14.7

**Stratification**

Ordering rules so that every negated predicate is complete before it's used, and refusing programs that can't be ordered.

## Exercise 2.14.8

**Recursive Rules**

Ancestors and paths: rules that use themselves, and why Datalog always finishes.

## Exercise 2.14.9

**Beyond Datalog**

Terms built from function symbols, and why bottom-up evaluation can't handle them.

## Exercise 2.14.10

**Unification**

Matching two patterns that both have variables, following PAIP.

## Exercise 2.14.11

**Resolution**

Answering a question by working backwards from it to facts, renaming variables apart.

## Exercise 2.14.12

**Backtracking**

Finding every answer, one at a time, by trying each clause in turn.

## Exercise 2.14.13

**Lists in Logic**

`append` and `member` as Horn clauses, run forwards and backwards.

## Exercise 2.14.14

**Negation as Failure**

What "not" means when the system can only prove things, and where it differs from logic.

## Exercise 2.14.15

**A Language of Rules**

The `rules` form: facts and rules together, as a value you can query.

## Exercise 2.14.16

**Compiling Rules**

Expanding the form into data for the engine, at macroexpansion time.

## Exercise 2.14.17

**Checking Rules**

Refusing inconsistent arities, unsafe rules and negation that can't be stratified, at macroexpansion time.

## Exercise 2.14.18

**Gay Deceiver's Navigator**

Planning trips between universes with rules, recursion and negation.

## Exercise 2.14.19

**What Logic Programming Costs**

Rules that never finish, the order of clauses, and when deduction is the wrong tool.

## Extra Credit Exercise 2.14.20

**The Occurs Check**

Unification without it, and the circular terms that follow.

## Extra Credit Exercise 2.14.21

**Explaining Answers**

Keeping the proof of each answer, so the system can say why.

<ul class="pager">
  <li class="previous"><a href="/book/2-13-21-graphs/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-XX-15-agent-oriented/">Next &raquo;</a><li>
</ul>
