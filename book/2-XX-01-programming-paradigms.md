<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-24):</strong> Chapter 2.1 has been written as one file per exercise, starting at <code>2-01-00-programming-paradigms.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Programming Paradigms</li>
</ol>

## Chapter 2.1

# Programming Paradigms

> "A human being should be able to change a diaper, plan an invasion, butcher a hog, conn a ship, design a building, write a sonnet, balance accounts, build a wall, set a bone, comfort the dying, take orders, give orders, cooperate, act alone, solve equations, analyze a new problem, pitch manure, program a computer, cook a tasty meal, fight efficiently, die gallantly. Specialization is for insects."
> <footer>Robert A. Heinlein, <em>Time Enough for Love</em></footer>

<!-- To be verified by the author (2026-12-24): the epigraph's wording, and any names taken from the book, have not been checked against it. -->

Every way of writing a program lets you say some things easily and makes other things hard, and the choice you make before you write the first line decides which is which.  The usual name for those choices is *programming paradigms*: imperative, functional, object-oriented, logic, and a few dozen more.  Part Two is organized around them, so this chapter starts by asking what a paradigm actually is, because the people who study programming languages don't agree.

Peter Van Roy defines a paradigm by the set of concepts it's built from, such as records, closures, concurrency and named state, and argues that a good language supports many of them in a well-factored way, so you can use the ones a problem needs without being encumbered by the rest.  He also names Common Lisp as a language that has many concepts without factoring them.  Shriram Krishnamurthi goes further, and calls paradigms a legacy of a bygone age: modern languages borrow features as they please, and the useful thing to study is the features, and how they interact.  This book takes the middle ground.  A paradigm is a *frame*: a choice of a subset of the design patterns and language features available to you, made so that a problem becomes easier to state and to reason about.

Common Lisp doesn't make that choice for you, and that's both Van Roy's complaint and its strength.  With packages, macros and the Metaobject Protocol, you can build the frame yourself, as part of your program, and enforce it: a package that offers only the features of one paradigm, a macro that refuses code outside it, a class whose instances can't be changed.  This book calls that *Paradigm-Oriented Programming*.  Each paradigm chapter in Part Two builds or uses a domain-specific language in that spirit, which transforms its domain into Lisp without compromising either the domain or the language underneath.

This chapter is the map for the rest of Part Two.  It defines paradigms, shows you how to build one in Common Lisp, takes you on a short tour of every paradigm that Part Two explores, with a small working example of each and the chapter where it's covered in full, and ends with how to combine paradigms without letting them interfere with each other.

This chapter will contain exercises on:

* Paradigms, Concepts and Languages
* Features, Not Taxonomies
* A Paradigm Is a Frame
* Interference
* A Paradigm as a Package
* A Paradigm as a Macro
* A Paradigm as a Metaclass
* Languages for Domains
* Imperative Programming
* Structured Programming
* Pure Functional Programming
* Object-Oriented Programming with CLOS
* Metaprogramming
* Dataflow with Series
* Concurrent Programming
* Cooperative Programming
* Interactive Programming
* Reactive Programming
* Logic Programming
* Agent-Oriented Programming
* Constraint Programming
* Probabilistic Programming
* Array Programming
* Reflective and Aspect-Oriented Programming
* Combining Paradigms
* Choosing a Paradigm

Extra Credit exercises on:

* Paradigms as Data
* Languages at the Reader

## Exercise 2.1.1

**Paradigms, Concepts and Languages**

Van Roy's definition: a paradigm is an approach to programming based on a coherent set of principles, defined by the concepts it's built from, and a language realizes one or more paradigms.  The same small program, a counter, written without named state and then with it, to see what one concept adds, and his *creative extension principle*: when a program gets complicated for reasons that have nothing to do with the problem, a concept is missing.

## Exercise 2.1.2

**Features, Not Taxonomies**

Krishnamurthi's argument against paradigms: languages are aggregations of features, and the features and their interactions are what matter.  Taking apart a few short Common Lisp programs from Part One into the features each one uses, and finding that no single paradigm's name describes any of them.

## Exercise 2.1.3

**A Paradigm Is a Frame**

This book's middle ground: a paradigm is a choice of a subset of the features and design patterns available, made to make a problem easier to state and reason about.  The same small problem, totalling a list of orders, framed three ways, imperative, functional and declarative, and what each frame lets you say and what it rules out.

## Exercise 2.1.4

**Interference**

Van Roy's complaint about Common Lisp, made concrete.  A function written in a functional frame, and a caller that changes the list it was given, so that the function's answer changes behind its back.  Why a language that has every concept but doesn't separate them leaves it to you to keep them apart.

## Exercise 2.1.5

**A Paradigm as a Package**

The first tool of Paradigm-Oriented Programming: a package that uses only the parts of Common Lisp that belong to one frame.  A `pure` package that shadows the operators that assign and destroy, such as `setf`, `incf` and `push`, so that code written in it can't use them by accident.  What a package can enforce, and what it can't.

## Exercise 2.1.6

**A Paradigm as a Macro**

The second tool: a macro that checks the code it's given before it expands, and refuses code outside its frame with a clear error at macroexpansion time.  A `with-no-assignment` macro that walks its body for assignment forms, as the `defrule` of Exercise 1.29.12 checked for unsafe rules, and the limits of walking code by hand.

## Exercise 2.1.7

**A Paradigm as a Metaclass**

The third tool, as a preview of Chapter 2.21: a metaclass, through `closer-mop`, whose instances refuse to have their slots changed after they're made.  An immutable record for a functional frame, enforced by the object system itself rather than by a convention that someone can forget.

## Exercise 2.1.8

**Languages for Domains**

The principle behind every paradigm chapter in Part Two: a domain-specific language should turn its domain into Lisp without compromising the domain or the language underneath.  Exercise 1.29's Datalog and 1.30's recipe language, looked at again as paradigms of their own, and how Racket's Language-Oriented Programming, with a whole language per module, compares with building the frame inside one image, in prose.

## Exercise 2.1.9

**Imperative Programming**

Commands that change state, one after another: `setf`, `incf`, `tagbody` and `go`.  A small inventory updated in place, and the questions an imperative program makes you ask about the order things happen in.  The full story in Chapter 2.2.

## Exercise 2.1.10

**Structured Programming**

Imperative code with its control flow tamed: blocks with one way in and named ways out, `block` and `return-from`, and no `go` across them.  The inventory again, structured.  Chapter 2.3 covers it in full.

## Exercise 2.1.11

**Pure Functional Programming**

Functions without side effects, values that never change, and recursion in place of loops.  The inventory as a list that's never changed, only replaced, and what that buys you when you test it.  Chapter 2.4.

## Exercise 2.1.12

**Object-Oriented Programming with CLOS**

Classes, generic functions and methods, with behaviour chosen by the classes of all the arguments rather than one.  A small example of multiple dispatch, which most object-oriented languages can't do directly.  Chapter 2.5.

## Exercise 2.1.13

**Metaprogramming**

Programs that write programs, with macros that build code at expansion time and functions that build it at run time.  A macro that generates a family of accessors from one description.  Chapter 2.7.

## Exercise 2.1.14

**Dataflow with Series**

Waters' Series: computations written as operations on whole sequences, which the macro turns into a single loop.  A running total written as a series expression, and the loop it becomes.  Chapter 2.8.

## Exercise 2.1.15

**Concurrent Programming**

More than one thing happening at once, with threads from `bordeaux-threads` and a lock to keep them from stepping on each other.  Two threads updating one counter, first wrongly and then rightly.  Chapter 2.9.

## Exercise 2.1.16

**Cooperative Programming**

Tasks that take turns, and only stop where they say so.  The counter of the last exercise again, with two tasks, no threads and no lock, first rightly and then with the turn given up in the wrong place.  Chapter 2.10.

## Exercise 2.1.17

**Interactive Programming**

The paradigm you've used since Chapter 1.1 without naming it: a program grown in a running image, redefined while it runs.  Redefining a function that a running loop calls, and watching the loop pick up the change.  Chapter 2.11.

## Exercise 2.1.18

**Reactive Programming**

Values defined by how they depend on other values, and kept up to date when those change.  A small cell that recomputes when the cells it reads change, written with closures.  Chapter 2.12.

## Exercise 2.1.19

**Logic Programming**

Facts, rules and questions, with the answers found by search.  Your Datalog from Chapter 1.29 as a paradigm, and the one thing it can't do that Chapter 2.14's Horn clauses can.

## Exercise 2.1.20

**Agent-Oriented Programming**

Programs made of agents that perceive, decide and act, each with its own state and goals.  A thermostat agent in a few lines, perceiving a temperature and acting on a heater.  Chapter 2.15.

## Exercise 2.1.21

**Constraint Programming**

Saying what a solution must satisfy and letting a solver find it.  A small puzzle stated as variables, domains and constraints, solved by a search written in a few lines.  Chapter 2.17.

## Exercise 2.1.22

**Probabilistic Programming**

Programs whose values are distributions rather than numbers.  Two dice as a distribution, and the chance of each total, computed exactly with ratios.  Chapter 2.18.

## Exercise 2.1.23

**Array Programming**

Whole arrays as values, and operations that apply to every element at once, in the style of APL.  A few operations on vectors written with `map`, and what a vector Lisp does instead.  Chapters 2.19 and 2.20.

## Exercise 2.1.24

**Reflective and Aspect-Oriented Programming**

A program that looks at and changes itself as it runs, and behaviour added around existing functions without changing them.  Asking a function about itself, and wrapping it with a trace of your own.  Chapters 2.21, 2.22 and 2.23.

## Exercise 2.1.25

**Combining Paradigms**

The tour's examples put together: an imperative shell around a functional core, with the boundary between them in a package's export list.  Why the boundary matters more than the paradigms on either side of it.

## Exercise 2.1.26

**Choosing a Paradigm**

The creative extension principle as a working method: start with the simplest frame that states the problem, notice when the code gets complicated for reasons the problem doesn't explain, and change frames there.  A short program that outgrows its first paradigm, and the change that fixes it.

## Extra Credit Exercise 2.1.27

**Paradigms as Data**

This chapter's tour as Lisp data, in the spirit of Van Roy's diagram: each paradigm with the one it builds on and the concept it adds.  Asking the data which concepts a paradigm is built from, which paradigms build on another, and which ones need named state.

## Extra Credit Exercise 2.1.28

**Languages at the Reader**

A paradigm at the level of the reader: a readtable with notation of its own, kept to the files that ask for it with `named-readtables`, and how that compares with Racket's `#lang`.

<ul class="pager">
  <li class="previous"><a href="/book/2-0-0-overview/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-XX-02-imperative/">Next &raquo;</a><li>
</ul>
