<div class="alert alert-warning">Marked for the author's review (2026-12-24): Chapter 2.23 has been written as one file per exercise, starting at <code>2-23-00-reflective.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Reflective Programming</li>
</ol>

## Chapter 2.23

# Reflective Programming

> "I know where I came from—but where did all you zombies come from?"
> <footer>Robert A. Heinlein, "All You Zombies—"</footer>

<!-- To be verified by the author (2026-12-24): the epigraph, quoted from memory, and the names taken from the story (the Temporal Bureau, Pop's Place, the Ouroboros ring, the Unmarried Mother), have not been checked against it.  Also from memory, and to be checked: the dates and authors of 3-Lisp, Brown, Blond, Black and Pink in Exercises 2.23.16 and 2.23.20, and the description of how Black ran unchanged levels directly. -->

<!-- Outlined by Claude (2026-12-24), replacing the revision note.  No library is used: the chapter's interpreters are written from scratch, as 3-Lisp's and its successors' were.  Exercises 2.23.1 to 2.23.18 are regular; 2.23.19 and 2.23.20 are Extra Credit, and build only on this chapter. -->

A program that can examine itself is *introspective*: Chapter 1.24 asked Lisp for a function's documentation and arguments, and Chapter 2.21 asked a class for its slots and its superclasses.  A program that can also change what it examines, and have the change take effect, is *reflective*.  Chapter 2.21 crossed that line for the object system, changing how slots are stored and how instances are made, by writing methods on the protocol the object system itself runs on.  This chapter crosses it for evaluation: a language whose programs can lay hands on the interpreter running them.

Brian Cantwell Smith built the first such language, 3-Lisp, in his 1982 thesis at MIT.  In 3-Lisp, a *reflective procedure* doesn't receive its arguments' values: it receives the expressions themselves, the environment they were to be evaluated in, and the continuation waiting for their value, all *reified*, made into ordinary data, and it runs one level up, as part of the interpreter that was running the program.  When it's done, it *reflects*, handing a value back to the continuation, and the program continues one level down.  And since the interpreter at that level is itself a program, it can be reflected on as well, from a level above it: 3-Lisp is conceptually an infinite *tower* of interpreters, each running the one below.

This chapter writes that tower in Common Lisp, small enough to read in an evening: an interpreter for a little Lisp, rewritten in the continuation-passing style of Exercise 1.10.13 so that its continuations can be handed to programs, then reflective procedures, then the tower, built lazily, a level at a time, only when a program reaches up for it.  An interpreter for the little Lisp written in itself shows the price of interpreting interpreters, and a compiler that collapses the levels shows how to stop paying it, and why reflection limits how far it can.  The chapter's language is a `tower` form that checks a program in the little Lisp at macroexpansion time, before any level of the tower runs it, and the chapter ends with the questions no level of any tower can answer about programs in general.

This chapter will cover:

* Introspection and reflection as a paradigm: from a program that examines itself, in Chapters 1.24 and 2.21, to one that changes itself, and how much of both Common Lisp provides
* Code as data: `eval`, `compile` and `function-lambda-expression`
* Writing a Lisp interpreter in Lisp, first directly and then in the continuation-passing style of Exercise 1.10.13
* Continuations as values, with `call/cc` in the interpreted language
* Reification and reflection: handing a program its own expression, environment and continuation, and taking them back
* The reflective tower of 3-Lisp, in which every interpreter is run by another, and why a conceptually infinite tower can still be implemented
* A meta-circular interpreter, and collapsing a tower of interpreters with a compiler
* A small DSL for programs in the tower, with checks at macroexpansion time
* The limits: questions no level of the tower can decide about programs in general, such as whether they halt or whether two are equivalent

## Exercise 2.23.1

**Introspection and Reflection**

What Common Lisp lets a program see of itself, and what it lets the program change.

## Exercise 2.23.2

**Code as Data**

Building forms, and running them with `eval` and `compile`.

## Exercise 2.23.3

**A Small Lisp**

An interpreter for a little Lisp: constants, variables, `quote`, `if`, `lambda` and application.

## Exercise 2.23.4

**Primitives and Definitions**

A global environment, primitives borrowed from Common Lisp, and `define`.

## Exercise 2.23.5

**The Interpreter in Continuation-Passing Style**

Every step given a continuation, as in Exercise 1.10.13.

## Exercise 2.23.6

**Continuations as Values**

`call/cc` in the little Lisp: escaping, and resuming.

## Exercise 2.23.7

**Reification**

Reflective procedures, which receive an expression, an environment and a continuation.

## Exercise 2.23.8

**Reflection**

Handing a value back, and continuing at the level below.

## Exercise 2.23.9

**Special Forms from Inside**

`when`, `unless` and `and`, written as reflective procedures in the little Lisp.

## Exercise 2.23.10

**Changing the Interpreter from Inside**

A program that changes how its own variables are looked up.

## Exercise 2.23.11

**The Tower**

Levels, each with its own environment and continuation, and a reflective procedure that runs one level up.

## Exercise 2.23.12

**An Infinite Tower, Lazily**

Building the levels above only when a program reaches them.

## Exercise 2.23.13

**A Language for the Tower**

`tower`, a form that states a program in the little Lisp and runs it.

## Exercise 2.23.14

**Checking at Macroexpansion Time**

Malformed special forms, wrong arities and unknown names, caught before the tower runs.

## Exercise 2.23.15

**A Meta-Circular Interpreter**

The little Lisp's interpreter written in the little Lisp, and what each level of interpretation costs.

## Exercise 2.23.16

**Collapsing the Tower**

Compiling the little Lisp to Common Lisp closures, and why reflection limits how far levels can be collapsed.

## Exercise 2.23.17

**Whether a Program Halts**

The diagonal argument, run against a step-limited halting checker.

## Exercise 2.23.18

**Whether Two Programs Are Equivalent**

Why testing can't decide it, and why nothing else can either.

## Extra Credit Exercise 2.23.19

**A Breakpoint from Inside**

A reflective procedure that stops a program, shows its variables, and continues it.

## Extra Credit Exercise 2.23.20

**Reflection Elsewhere**

3-Lisp, Brown, Blond and Black, and what each kept of the tower.

<ul class="pager">
  <li class="previous"><a href="/book/2-22-20-ordering/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-XX-24-compiler/">Next &raquo;</a><li>
</ul>
