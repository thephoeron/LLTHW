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

<div class="alert alert-danger">
  <p><strong>BUTCHERED EPIGRAPH. DO NOT PUBLISH.</strong> Claude quoted this from memory, and stopped after the first sentence of a longer passage.  Restore it from the Phoeron's own copy of the book, or replace it with a quotation that is whole, and then delete this box.</p>
</div>

<!-- To be verified by the author (2026-12-24): the epigraph, quoted from memory and cut at the end of its first sentence, and the names taken from the book (Zeb Carter, Deety, Jake Burroughs, Hilda Corners, and the car Gay Deceiver), have not been checked against it. -->

<!-- To be verified by the author (2026-12-25): that Deety plays a game of sorites with Lewis Carroll in the novel, which comes from a reader's post on alt.fan.heinlein that gives page numbers (351-352 of the Fawcett paperback), and hasn't been checked against the book. -->

<!-- Outlined by Claude (2026-12-24), replacing the revision note.  Exercises 2.14.1 to 2.14.19 are regular; 2.14.20 and 2.14.21 are Extra Credit, and build only on this chapter.  Semi-naive evaluation, negation and stratification are taught in full here, because Exercises 1.29.13 to 1.29.15 are Extra Credit. -->

Chapter 1.29 built a small Datalog: facts, rules and queries, evaluated by applying every rule until nothing new appears.  That's the heart of *logic programming*, the paradigm in which a program is a set of statements about what's true, and running it means asking questions, which the system answers by deduction.  You say what, and the system works out how.

This chapter starts from the logic underneath, propositions, connectives and quantifiers, and then builds a complete Datalog engine, with the efficient evaluation, negation and stratification that Chapter 1.29 left to its Extra Credit.  Then it goes beyond Datalog, to the Horn clauses of Prolog, where terms can be built from function symbols, which needs *unification* to match two patterns against each other, *resolution* to work backwards from a question to the facts that answer it, and *backtracking* to find every answer.  The unifier follows Peter Norvig's in *Paradigms of Artificial Intelligence Programming*.

The examples come from the four travellers of *The Number of the Beast*, and their car, Gay Deceiver, whose computer plans their trips between universes.  The chapter's language is called Sorites.  In logic, a *sorites* is a chain of premises, in which what follows from the first two is used with the third, and so on to the end; Lewis Carroll wrote dozens of them as puzzles, and Deety plays a game of them with him in the novel.  (The word is also used for the paradox of the heap, which is a different thing.)  Sorites has a `rules` form that states facts and rules together, and checks at macroexpansion time that every predicate is used with one number of arguments, that every rule is safe, and that negation can be stratified.  It lays the groundwork for Chapter 3.19, which uses logic programming to explain what went wrong.

This chapter contains:

* [Formal Logic](/book/2-14-01-formal-logic/)
* [Predicates and Quantifiers](/book/2-14-02-quantifiers/)
* [Logic Programming](/book/2-14-03-logic-programming/)
* [A Datalog Engine](/book/2-14-04-engine/)
* [Semi-Naive Evaluation](/book/2-14-05-semi-naive/)
* [Negation](/book/2-14-06-negation/)
* [Stratification](/book/2-14-07-stratification/)
* [Recursive Rules](/book/2-14-08-recursion/)
* [Beyond Datalog](/book/2-14-09-beyond-datalog/)
* [Unification](/book/2-14-10-unification/)
* [Resolution](/book/2-14-11-resolution/)
* [Backtracking](/book/2-14-12-backtracking/)
* [Lists in Logic](/book/2-14-13-lists/)
* [Negation as Failure](/book/2-14-14-negation-as-failure/)
* [Sorites: A Language of Rules](/book/2-14-15-rules-language/)
* [Compiling Rules](/book/2-14-16-compiling-rules/)
* [Checking Rules](/book/2-14-17-checking-rules/)
* [Gay Deceiver's Navigator](/book/2-14-18-navigator/)
* [What Logic Programming Costs](/book/2-14-19-costs/)
* Extra Credit: [The Occurs Check](/book/2-14-20-occurs-check/)
* Extra Credit: [Explaining Answers](/book/2-14-21-explaining/)

<ul class="pager">
  <li class="previous"><a href="/book/2-13-21-graphs/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-14-01-formal-logic/">Next &raquo;</a><li>
</ul>
