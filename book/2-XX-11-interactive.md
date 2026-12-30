<div class="alert alert-warning">Marked for the author's review (2026-12-24): Chapter 2.11 has been written as one file per exercise, starting at <code>2-11-00-interactive.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Interactive Programming</li>
</ol>

## Chapter 2.11

# Interactive Programming

> "When Mike was installed in Luna, he was pure thinkum, a flexible logic."
> <footer>Robert A. Heinlein, <em>The Moon Is a Harsh Mistress</em></footer>

<!-- To be verified by the author (2026-12-24): the epigraph's wording, quoted from memory and cut at the end of a clause, and the names taken from the book (Mannie, Mike, Wyoh, Prof, and Luna's catapult), have not been checked against it. -->

<!-- Outlined by Claude (2026-12-24), replacing the revision note.  Exercises 2.11.1 to 2.11.19 are regular; 2.11.20 and 2.11.21 are Extra Credit, and build only on this chapter. -->

Most programs are written, compiled, run, stopped, changed and run again.  A Lisp program doesn't have to be stopped at all.  You met the live image in Chapter 1.30, where you grew a recipe program at the REPL one definition at a time; this chapter makes that way of working a paradigm of its own.  *Interactive programming* treats a running program as something you talk to: you ask it questions, redefine its functions, change its classes and the objects already made from them, and fix its errors with restarts, all while it keeps running.

The running example is a program that never stops: the schedule of Luna's catapult, which a thread of its own keeps working through, load after load, while you change it from the REPL, as Mannie keeps Mike running while he works on him.  The threads come from Chapter 2.9.  *Live hacking*, fixing a bug in a running program without crashing or restarting it, is the chapter's goal; the term has nothing to do with breaking into other people's software.

Not every change takes effect in a running program, and the chapter is as much about why as how: inlined functions, macros already expanded, redefined structures, closures holding old functions, and threads still running old code.  The chapter's language is a `live-patch` form that groups the changes of one fix, and checks at macroexpansion time for the kinds of change that a running image would quietly ignore.

This chapter will cover:

* Interactive programming as a paradigm, picking up from the live image of Chapter 1.30
* Connecting to a running Lisp from your editor, through Swank
* Redefining functions, classes and conditions in a running program, and updating existing instances with `update-instance-for-redefined-class`
* Using restarts (Chapter 1.19) to fix a problem and carry on
* Live hacking: fixing a bug in a running, multithreaded program, without crashing or restarting it
* Where live fixes go wrong: inlined functions, macros that have already been expanded, redefined structures, and threads still running the old code
* A language of patches, with checks at macroexpansion time
* Keeping the source files in step with the running image

The running example doesn't use the web application of Chapter 1.22, which is Extra Credit.

## Exercise 2.11.1

**Interactive Programming**

The paradigm: the image as the program, the REPL as a conversation with it, and how that differs from edit, compile, run.

## Exercise 2.11.2

**A Program That Keeps Running**

The catapult's schedule, worked through by a thread that runs until it's told to stop, with a log you can read from the REPL.

## Exercise 2.11.3

**Connecting from Your Editor**

Starting a Swank server in a running Lisp, and connecting to it from SLIME, Sly or another Swank client.

## Exercise 2.11.4

**Redefining a Running Function**

Changing a function that the running thread calls by name, and seeing the change in the next load.

## Exercise 2.11.5

**Old Code That Keeps Running**

Why a function object captured in a variable or a closure, or a loop already running, keeps the old definition; calling through the symbol instead.

## Exercise 2.11.6

**Redefining a Class**

Adding and removing slots of a class whose instances already exist, and when the instances are updated.

## Exercise 2.11.7

**Updating Old Instances**

Specializing `update-instance-for-redefined-class` to fill new slots from old ones.

## Exercise 2.11.8

**Changing an Object's Class**

`change-class` and `update-instance-for-different-class`, on an object the running thread still uses.

## Exercise 2.11.9

**Redefining Conditions and Methods**

Redefining a condition class and adding methods to generic functions in a running program.

## Exercise 2.11.10

**Restarts That Fix and Carry On**

Restarts that let the code that handles an error choose a fix, from a running thread as well as from the REPL.

## Exercise 2.11.11

**Live Hacking**

A bug in the catapult's thread, which waits on a restart instead of dying, and is fixed from the REPL without stopping it.

## Exercise 2.11.12

**Looking Inside a Running Program**

Listing threads, inspecting the objects they share, and interrupting a thread to ask it where it is.

## Exercise 2.11.13

**Inlined Functions**

Why redefining a function declared `inline` doesn't change its callers, and how to recompile them.

## Exercise 2.11.14

**Macros Already Expanded**

Why changing a macro doesn't change the functions that used it, and finding the ones to recompile.

## Exercise 2.11.15

**Redefined Structures**

Why redefining a structure is undefined in the Standard, what SBCL does, and why classes are the better choice for live data.

## Exercise 2.11.16

**A Language of Patches**

The `live-patch` form: a named group of new definitions applied together, with a record of what it replaced.

## Exercise 2.11.17

**Checking Patches**

Refusing at macroexpansion time to patch inlined functions, structures, and macros with callers, with a message that says what to do instead.

## Exercise 2.11.18

**Keeping Source and Image in Step**

Writing fixes into the source files and reloading them, and checking that a freshly loaded image behaves like the patched one.

## Exercise 2.11.19

**What Interactive Programming Costs**

Images that drift from their source, state that can't be reproduced, and the habits that keep a live program honest.

## Extra Credit Exercise 2.11.20

**Reloading Files When They Change**

A thread that watches the source files' write dates and reloads the ones that change.

## Extra Credit Exercise 2.11.21

**Rolling Back a Patch**

Using the record that `live-patch` keeps to put the old definitions back.

<ul class="pager">
  <li class="previous"><a href="/book/2-XX-10-cooperative/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-XX-12-reactive/">Next &raquo;</a><li>
</ul>
