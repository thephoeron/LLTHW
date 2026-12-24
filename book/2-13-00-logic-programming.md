<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Logic Programming</li>
</ol>

## Chapter 2.13

# Logic Programming

> "Logic is a feeble reed, friend."
> <footer>Robert A. Heinlein, <em>The Number of the Beast</em></footer>

<!-- To be verified by the author (2026-12-24): the epigraph, quoted from memory and cut at the end of its first sentence, and the names taken from the book (Zeb Carter, Deety, Jake Burroughs, Hilda Corners, and the car Gay Deceiver), have not been checked against it. -->

<!-- Outlined by Claude (2026-12-24), replacing the revision note.  Exercises 2.13.1 to 2.13.19 are regular; 2.13.20 and 2.13.21 are Extra Credit, and build only on this chapter.  Semi-naive evaluation, negation and stratification are taught in full here, because Exercises 1.29.13 to 1.29.15 are Extra Credit. -->

Chapter 1.29 built a small Datalog: facts, rules and queries, evaluated by applying every rule until nothing new appears.  That's the heart of *logic programming*, the paradigm in which a program is a set of statements about what's true, and running it means asking questions, which the system answers by deduction.  You say what, and the system works out how.

This chapter starts from the logic underneath, propositions, connectives and quantifiers, and then builds a complete Datalog engine, with the efficient evaluation, negation and stratification that Chapter 1.29 left to its Extra Credit.  Then it goes beyond Datalog, to the Horn clauses of Prolog, where terms can be built from function symbols, which needs *unification* to match two patterns against each other, *resolution* to work backwards from a question to the facts that answer it, and *backtracking* to find every answer.  The unifier follows Peter Norvig's in *Paradigms of Artificial Intelligence Programming*.

The examples come from the four travellers of *The Number of the Beast*, and their car, Gay Deceiver, whose computer plans their trips between universes.  The chapter's language is a `rules` form that states facts and rules together, and checks at macroexpansion time that every predicate is used with one number of arguments, that every rule is safe, and that negation can be stratified.  It lays the groundwork for Chapter 3.18, which uses logic programming to explain what went wrong.

This chapter contains:

* [Formal Logic](/book/2-13-01-formal-logic/)
* [Predicates and Quantifiers](/book/2-13-02-quantifiers/)
* [Logic Programming](/book/2-13-03-logic-programming/)
* [A Datalog Engine](/book/2-13-04-engine/)
* [Semi-Naive Evaluation](/book/2-13-05-semi-naive/)
* [Negation](/book/2-13-06-negation/)
* [Stratification](/book/2-13-07-stratification/)
* [Recursive Rules](/book/2-13-08-recursion/)
* [Beyond Datalog](/book/2-13-09-beyond-datalog/)
* [Unification](/book/2-13-10-unification/)
* [Resolution](/book/2-13-11-resolution/)
* [Backtracking](/book/2-13-12-backtracking/)
* [Lists in Logic](/book/2-13-13-lists/)
* [Negation as Failure](/book/2-13-14-negation-as-failure/)
* [A Language of Rules](/book/2-13-15-rules-language/)
* [Compiling Rules](/book/2-13-16-compiling-rules/)
* [Checking Rules](/book/2-13-17-checking-rules/)
* [Gay Deceiver's Navigator](/book/2-13-18-navigator/)
* [What Logic Programming Costs](/book/2-13-19-costs/)
* Extra Credit: [The Occurs Check](/book/2-13-20-occurs-check/)
* Extra Credit: [Explaining Answers](/book/2-13-21-explaining/)

<ul class="pager">
  <li class="previous"><a href="/book/2-12-21-graphs/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-13-01-formal-logic/">Next &raquo;</a><li>
</ul>
