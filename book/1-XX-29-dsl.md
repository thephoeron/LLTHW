<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-13):</strong> Chapter 1.29 has been written as one file per exercise, starting at <code>1-29-00-dsl.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Domain-Specific Languages</li>
</ol>

## Chapter 1.29

# Domain-Specific Languages

> "Most of us know the code is wrong; almost everybody breaks it. But we pay Danegeld by feeling guilty and giving lip service. Willy-nilly, the code rides us, dead and stinking, an albatross around the neck."
> <footer>Robert A. Heinlein, <em>Stranger in a Strange Land</em></footer>

<!-- To be verified by the author (2026-12-13): this epigraph's wording has not been checked against the novel. Example names come from the novel (Valentine Michael "Mike" Smith, Jill Boardman, Jubal Harshaw, Ben Caxton, Anne, Duke) along with its ideas of water brothers, the nest and grokking; each is checked against the Heinlein Society concordance when the chapter is drafted. -->

<!-- Outline revised on 2026-12-13. S-SQL moved to Chapter 2.4, Persistence and Databases; Datalog is this chapter's worked example (decided by the Phoeron). Rules for this chapter: the Datalog implementation uses only lists and association lists, since hash tables are taught in Chapter 2.5; variables are symbols whose names begin with ?; the Datalog code lives in a package of its own; nothing in the regular exercises depends on Extra Credit Exercises 1.29.13--1.29.15. A prototype of every Datalog exercise, including semi-naive and stratified evaluation, was run on SBCL 2.6.11 while revising this outline. -->

You've been using Domain-Specific Languages for a while now, whether or not you called them that.  A DSL is a small language designed for one problem domain, so that you can write about that domain in its own terms, rather than in the general-purpose terms of the language that hosts it.  Common Lisp has two of them built right into the standard: the `loop` macro you met in Chapter 1.16, and the control strings of `format` you learned in full in Chapter 1.18.  In Chapter 1.17 you met a third, Iterate, written as a library to do the job of `loop` in a syntax made of ordinary S-expressions.  Love them or hate them, each was designed for a purpose, and each has an internally consistent syntax that serves it.

Lisp makes it unusually easy to write your own DSL.  Your code is already data, as you saw with `read` and `eval` in Chapter 1.3 and with trees as code in Exercise 1.5.13, and the macros of Chapter 1.11 let you turn that data into Lisp before it's ever compiled.  But a DSL is more than a library of functions and macros.  You write one when a problem needs a different way of thinking to express, and the language you write has to solve the problem on the domain's terms, not on Lisp's.

In this chapter you'll build one DSL from start to finish: Datalog, a small logic language for asking questions of a database of facts and rules.  Its whole syntax fits on a page, its meaning is precisely defined, and you can run it on top of Lisp with nothing more than the lists and association lists you already know.  Along the way, you'll find that the meaning of a language can force decisions its syntax never hints at---exactly the kind of complication you'll have to recognize in a DSL of your own.  Then you'll design and write one.

It's a bigger challenge than anything else we've covered so far---but the rewards are equal to the effort.  Being able to write a clean, native Lisp interface to any problem domain is one of the language's greatest strengths.

This chapter will contain exercises on:

* What a Domain-Specific Language Is
* DSLs as Data
* DSLs as Macros
* A Tour of Problem Domains
* Datalog
    * What Datalog Is
    * Writing Datalog as S-Expressions
    * Facts
    * Matching
    * Rules and Naive Evaluation
    * Queries
    * The Surface Syntax
    * Safe Rules
* Write Your Own DSL
    * Methodology
    * Choosing a Problem Domain
    * Finding the Domain's Natural Expression
    * Writing Out How You Would *Like* the DSL to Work
    * Implementing the DSL

Extra Credit exercises on:

* Semi-Naive Evaluation
* Negation and Its Safety Rule
* Stratified Evaluation

## Exercise 1.29.1

**What a Domain-Specific Language Is**

What makes a language domain-specific; the two DSLs in the standard as two different approaches, `loop` as syntax embedded in Lisp forms and `format` as a string parsed at run time, pointing back to Chapters 1.16 and 1.18; Iterate as a DSL written to replace `loop`, with clauses that are ordinary S-expressions, pointing back to Chapter 1.17; the same small job written all three ways; why S-expression syntax makes a DSL easier to nest inside other macros and to walk as code.

## Exercise 1.29.2

**DSLs as Data**

A small language written as quoted S-expressions and run by an interpreter function that walks it, using `case` on the first element of each form and recursion on the rest; how this is the same idea as `eval` from Exercise 1.3.2, in miniature; what an interpreter costs each time it runs.

## Exercise 1.29.3

**DSLs as Macros**

The same language from Exercise 1.29.2, now compiled by a macro into ordinary Lisp code; reading the expansion with `macroexpand-1`, pointing back to Exercise 1.11.14; backquote and splicing from Exercises 1.11.15--1.11.17 as the tools that build the expansion; keeping the work in helper functions that the macro calls, so the macro itself stays small; when to stay with the interpreter instead.

## Exercise 1.29.4

**A Tour of Problem Domains**

A short tour, in prose, of domains where Lispers have written DSLs, and of the chapters where you'll meet them: logic programming (Chapter 3.18), graphics, markup and typesetting, and assembly languages and byte-code; what each domain's natural notation looks like, and what an S-expression version of it has to keep.

## Exercise 1.29.5

**What Datalog Is**

Facts, rules and queries; Datalog as logic programming with no function symbols, so every fact is a flat list of constants; how a rule's body reads as "if" and its head as "then"; the answer to a program as every fact its rules can derive, and why that set is always finite; where Datalog sits between relational databases and Prolog, pointing forward to Chapter 3.18; the water brothers of *Stranger in a Strange Land* as the running example.

## Exercise 1.29.6

**Writing Datalog as S-Expressions**

Writing the grammar down before writing any code: constants as symbols, variables as symbols whose names begin with `?`, atoms as lists, rules as a head followed by a body; a `variable-p` predicate using `symbol-name` and `char=`; a package of its own for the language, pointing back to Exercises 1.12.6 and 1.12.8.

## Exercise 1.29.7

**Facts**

A database of facts as a plain list of ground atoms; adding a fact only once, with `pushnew` and `:test #'equal`; why `equal` and not `eql`, pointing back to Exercises 1.4.14 and 1.13.7; asking whether a fact is in the database with `find`.

## Exercise 1.29.8

**Matching**

Matching a pattern with variables against a fact; bindings as an association list, pointing back to Exercise 1.5.5; extending bindings with `acons`, and failing when a variable is already bound to something else; a failure value that can't be confused with the empty list of bindings; filling a pattern in from its bindings with `sublis`.

## Exercise 1.29.9

**Rules and Naive Evaluation**

Solving a rule's body one literal at a time, carrying every set of bindings forward; filling in the head to derive new facts; applying every rule again and again until a round derives nothing new, the fixpoint; a symmetric rule and a recursive rule for the nest of water brothers, and why the recursive one still stops.

## Exercise 1.29.10

**Queries**

Asking a question with a pattern and getting back every set of bindings that answers it; queries with no variables, which answer yes or no; why every query runs against the whole set of derived facts.

## Exercise 1.29.11

**The Surface Syntax**

`deffact` and `defrule` macros that add to the database, and a `?-` macro for queries, so a Datalog program reads like Datalog and not like calls to your functions; reading each expansion with `macroexpand-1`; how little the macros have to do once the functions underneath exist, as in Exercise 1.29.3.

## Exercise 1.29.12

**Safe Rules**

Why a rule with a variable in its head that's bound nowhere in its body would derive facts about anything at all, not just about what's in the database; checking every rule for this when `defrule` expands, so the mistake is caught before the rule ever runs; signalling an error that names the rule and the unbound variable, pointing back to Exercise 1.3.5.

## Extra Credit Exercise 1.29.13

**Semi-Naive Evaluation**

Why naive evaluation re-derives every old fact in every round; requiring each round's work to use at least one fact that's new since the last round; showing that it derives exactly the same facts as Exercise 1.29.9, with `set-exclusive-or`.

## Extra Credit Exercise 1.29.14

**Negation and Its Safety Rule**

Adding `not` to rule bodies, meaning "can't be derived", under the closed-world assumption; extending the safety check of Exercise 1.29.12 so every variable in a negated literal is also bound by a positive one; running a rule with `not` through the naive evaluator of Exercise 1.29.9, and watching it give the wrong answer, because the rule fired before the facts it negates had been derived.  Builds on Exercises 1.29.9 and 1.29.12 only.

## Extra Credit Exercise 1.29.15

**Stratified Evaluation**

The predicate dependency graph, with an edge marked negative wherever a predicate depends on another through `not`, pointing back to graphs in Exercises 1.5.14--1.5.16; assigning each predicate a stratum, and evaluating the program one stratum at a time; rejecting a program that has a cycle through a negative edge, with an error that names the predicate; a short pointer to how Prolog handles negation in Chapter 3.18.  Builds on Extra Credit Exercise 1.29.14.

## Exercise 1.29.16

**Write Your Own DSL: Methodology**

The steps you followed for Datalog, named so you can follow them again: choose the domain, find its natural expression, write the programs you want to be able to write, then implement the syntax; how the meaning of a domain can force design decisions that its syntax never shows, with Datalog's negation as the example, described here in full so this exercise doesn't depend on Extra Credit Exercises 1.29.14 and 1.29.15; testing the meaning before the syntax.

## Exercise 1.29.17

**Write Your Own DSL: Choosing a Problem Domain**

What makes a domain worth a DSL: its own vocabulary, its own rules, and people who already write about it in a notation of their own; keeping the first one small; choosing yours.

## Exercise 1.29.18

**Write Your Own DSL: Finding the Domain's Natural Expression**

Studying how people in the domain already write about it; separating the notation from the ideas it stands for; deciding what has to survive the move into S-expressions, as Datalog kept its facts, rules and variables.

## Exercise 1.29.19

**Write Your Own DSL: Writing Out How You Would *Like* the DSL to Work**

Writing example programs in your DSL before writing a line of its implementation, along with the answers they should give; turning those examples into checks you can run at the REPL once the implementation exists.

## Exercise 1.29.20

**Write Your Own DSL: Implementing the DSL**

Building the functions first and the macros last, as you did for Datalog; checking malformed input when the macros expand; running the examples from Exercise 1.29.19 until every one gives its answer.


<ul class="pager">
  <li class="previous"><a href="/book/1-18-28-advanced-pretty-printing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-XX-30-review/">Next &raquo;</a><li>
</ul>
