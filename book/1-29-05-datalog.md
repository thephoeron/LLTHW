<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-29-00-dsl/">Domain-Specific Languages</a></li>
  <li class="active">What Datalog Is</li>
</ol>

## Exercise 1.29.5

# What Datalog Is

*Datalog* is a language for drawing conclusions from a database.  A Datalog program has three kinds of statement.  A *fact* says that something is true: Mike shared water with Jill.  A *rule* says that one thing is true whenever some other things are: if X shared water with Y, then X is Y's water brother.  And a *query* asks a question: who is in Anne's nest?

A rule has two parts.  Its *head* is the conclusion, and its *body* is a list of conditions, all of which must hold.  Read the body as "if" and the head as "then".  The words X and Y are *variables*: they stand for anyone, but within one rule, each one stands for the same someone everywhere it appears.

Here are the facts and rules of the example you'll use for the rest of the chapter, written as Lisp data.  There's nothing to run them with yet, so for now they're only lists.

### In the REPL

```lisp
(defparameter *fact* '(shared-water mike jill))

(defparameter *rule*
  '((nest ?x ?z) (nest ?x ?y) (water-brother ?y ?z)))

(first *rule*)

(rest *rule*)
```

### What You Should See

```lisp
* (defparameter *fact* '(shared-water mike jill))
*FACT*

* (defparameter *rule*
    '((nest ?x ?z) (nest ?x ?y) (water-brother ?y ?z)))
*RULE*

* (first *rule*)
(NEST ?X ?Z)

* (rest *rule*)
((NEST ?X ?Y) (WATER-BROTHER ?Y ?Z))
```

The rule says: if Y is in X's nest, and Z is Y's water brother, then Z is in X's nest too.  Its head is the first element, and its body is the rest.  Notice that the rule mentions `nest` on both sides.  It's *recursive*, and recursion is the reason Datalog exists.

A relational database can answer "who are Mike's water brothers?" easily.  But "who is in Mike's nest?"---his water brothers, and theirs, and theirs, as far as it goes---needs a chain of unknown length, and it's a well-known result of database theory that the classic relational query languages, without recursion, can't express it.  Datalog grew out of exactly this problem.  In 1977, researchers in logic and in databases met at a workshop in Toulouse, and the book of its papers, *Logic and Databases*, edited by Hervé Gallaire and Jack Minker, appeared in 1978.  By the mid-1980s, Datalog was the standard language of *deductive database* research.

Datalog is a small piece of logic programming, which you'll study in Chapter 3.18, and its syntax is a subset of Prolog's.  What it leaves out is *function symbols*: in Datalog, every argument of a fact is a plain constant, like `mike`, never a structure built from other values.  That one restriction has a big consequence.  A program can only ever mention the constants that are already in it, so the set of facts it can derive is finite, and the language can always find every one of them.  The *answer* to a Datalog program is that set: every fact that follows from its facts and rules.

Prolog and Datalog also differ in how they work.  Prolog starts from the question and searches backwards for facts that support it.  Datalog, as you'll build it, works forwards: it applies every rule to the facts it has, adds what it learns, and repeats until there's nothing new to learn.  It's simple enough to write with the Lisp you already know, and you'll start in the next exercise.

<ul class="pager">
  <li class="previous"><a href="/book/1-29-04-problem-domains/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-29-06-datalog-syntax/">Next &raquo;</a><li>
</ul>
