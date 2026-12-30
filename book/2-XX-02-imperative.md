<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-24):</strong> Chapter 2.2 has been written as one file per exercise, starting at <code>2-02-00-imperative.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Imperative Programming</li>
</ol>

## Chapter 2.2

# Imperative Programming

> "There ain't no such thing as a free lunch."
> <footer>Robert A. Heinlein, <em>The Moon Is a Harsh Mistress</em></footer>

<!-- To be verified by the author (2026-12-24): the epigraph's wording, and the names taken from the book (Mannie, Mike, Wyoh and Prof), have not been checked against it. -->

An imperative program is a list of orders.  Do this, then do that, then change this value, and if it's still too small, go back and do it again.  It's the oldest way to program, because it's how the machine itself works, as you saw when you built a small computer in Chapter 1.25, and it's still the frame that most programmers think in first.

Common Lisp is often described as a functional language, which it isn't.  It has everything an imperative program needs: assignment to variables and to any place that `setf` understands, destructive operations that change data where it lives, global variables with dynamic binding, and even `tagbody` and `go`, which jump to a label as directly as the `GOTO` of the first high-level languages.  Most Lisp code keeps these tools wrapped up inside `loop`, `do` and `dolist`, which are built from them, but you can use them directly whenever a problem is best stated as a sequence of commands.

This chapter goes through the imperative frame from the bottom up: state and how to change it, the order things happen in, and jumps.  Then it puts them to work in the way Part Two puts every paradigm to work, with a language of your own: a tiny BASIC, written as Lisp forms, that compiles into `tagbody` and `go`, and refuses programs that jump to lines that don't exist.  The free lunch in the epigraph is the reminder that runs through the chapter: every change of state is fast and direct, and every one of them is something you have to keep in mind while you read the code.

This chapter will contain exercises on:

* Commands and State
* Places
* Swapping and Shifting
* Destructive Operations
* The Order of Evaluation
* TAGBODY
* GO
* Loops from TAGBODY
* State Machines
* PROG and PROG*
* PROGN, PROG1 and PROG2
* PROGV
* Global State
* A Tiny BASIC
* Compiling BASIC into TAGBODY
* GOSUB and RETURN
* Checking a Program before It Runs
* Running Mike's Programs
* What Imperative Code Costs

Extra Credit exercises on:

* An Interpreter for the Same BASIC
* Jump Tables

## Exercise 2.2.1

**Commands and State**

A program as a sequence of commands that change the state of the image.  `setf` on variables, `progn` to make one command out of several, and the name for a function that works by its side effects, a *procedure*.  Two calls to the same procedure with the same arguments that give different answers, and why.

## Exercise 2.2.2

**Places**

Everything `setf` can assign to: variables, `car` and `cdr`, `aref`, `gethash`, `getf`, slots and the readers of a structure.  `incf`, `decf`, `push` and `pop` on any place, and the rule that each place's parts are evaluated once.

## Exercise 2.2.3

**Swapping and Shifting**

`rotatef` and `shiftf`, which change several places at once: swapping two variables without a temporary, rotating three, and shifting a row of places along like a register.  A small queue of orders, served by shifting.

## Exercise 2.2.4

**Destructive Operations**

The destructive counterparts of the functions from Part One: `nconc`, `nreverse`, `delete` and `sort`.  When changing a list where it lives is worth it, why you always use the value they return, and the rule from Exercise 2.1.4 about lists you don't own.

## Exercise 2.2.5

**The Order of Evaluation**

What the Standard promises: arguments are evaluated from left to right, `let` evaluates all its values before binding any, and `let*` binds them in turn.  Commands with side effects in the arguments of a function, and why imperative code has to care about the order when functional code doesn't.

## Exercise 2.2.6

**TAGBODY**

`tagbody` as a sequence of statements and labels: symbols and integers as tags, statements as forms evaluated for their effects, and why `tagbody` always returns `NIL`.

## Exercise 2.2.7

**GO**

Jumping to a tag with `go`.  Tags are lexical, so a `go` has to be inside the `tagbody` it jumps in, including inside a closure made there, and the jump unwinds anything between them.  What happens when a closure tries to `go` after its `tagbody` has finished.

## Exercise 2.2.8

**Loops from TAGBODY**

Building loops by hand from `tagbody` and `go`: a counting loop, a loop that tests at the top, and one that tests at the bottom.  A `while` macro that expands into `tagbody`, and `macroexpand` on `dolist` to see that Common Lisp's own loops are built the same way.

## Exercise 2.2.9

**State Machines**

A program whose structure is a set of states and the transitions between them, written with one tag for each state: a machine that takes coins for Mike's lunch counter and gives change.  Why a state machine is one of the few places where `go` is the clearest way to say it.

## Exercise 2.2.10

**PROG and PROG\***

`prog` as `let`, `block` and `tagbody` in one form, the way programs were written in the first Lisps, and `prog*` with its bindings in turn.  `return` from a `prog`, and the same function written with `prog` and with `loop`.

## Exercise 2.2.11

**PROGN, PROG1 and PROG2**

Grouping commands and choosing which value comes back: `progn` returns the last, `prog1` the first and `prog2` the second.  Popping a value and changing state in one expression, with `prog1`.

## Exercise 2.2.12

**PROGV**

Binding special variables whose names are only known at run time.  `progv` with lists of symbols and values, a settings table applied around a computation, and why `progv` is rare.

## Exercise 2.2.13

**Global State**

Special variables as the state of a whole program: `defvar` and `defparameter`, rebinding with `let` to change a setting for the extent of one call and have it restored afterwards, and what global state costs when two parts of a program share it.

## Exercise 2.2.14

**A Tiny BASIC**

The language for this chapter's frame: Mike's BASIC, with numbered lines and the statements `let`, `print`, `if`, `goto` and `end`, written as Lisp forms.  Designing it on paper first, as in Exercise 1.29.16, and the programs it has to run.

## Exercise 2.2.15

**Compiling BASIC into TAGBODY**

A `basic` macro that turns a program into a `tagbody`, with each line number as a tag, each `goto` as a `go`, and the program's variables as `let` bindings.  `macroexpand-1` to read the code it writes, which is the code you'd have written by hand.

## Exercise 2.2.16

**GOSUB and RETURN**

Subroutines in BASIC: `gosub` pushes the line to come back to, and `return` pops it and jumps there.  Since a `go` can't jump to a tag chosen at run time, `return` becomes a `case` over the lines it might return to, which the macro works out for itself.

## Exercise 2.2.17

**Checking a Program before It Runs**

Paradigm-Oriented Programming for an imperative frame: the macro refuses a program that jumps to a line that doesn't exist, or uses a variable it never sets, with an error at macroexpansion time that names the line.  What a check at compile time can catch that a test at run time might miss.

## Exercise 2.2.18

**Running Mike's Programs**

Three programs in the finished BASIC: a countdown, the primes below a hundred, and Wyoh's tally of votes.  Each one beside the same program in ordinary Lisp, and `time` on both, to see that the compiled BASIC runs as fast as the Lisp it became.

## Exercise 2.2.19

**What Imperative Code Costs**

The free lunch, paid for.  Updating a large vector in place against building a new one each time, measured with `time`, and then the same programs read for bugs: which ones depend on the order of the steps, and which share state.  When the imperative frame is the right choice, and when Chapter 2.3's structured frame or Chapter 2.4's functional one is the better one.

## Extra Credit Exercise 2.2.20

**An Interpreter for the Same BASIC**

The same BASIC run by an interpreter instead of compiled: a loop that keeps a program counter and a table of variables, and dispatches on each statement.  Compiling against interpreting, measured, and what each one lets you change while a program runs.

## Extra Credit Exercise 2.2.21

**Jump Tables**

A computed `go`, which `tagbody` doesn't have, built from `case` and from a vector of closures.  Dispatching on a number without a chain of tests, and how the compiler handles a `case` over small integers.

<ul class="pager">
  <li class="previous"><a href="/book/2-01-28-reader/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-XX-03-structured/">Next &raquo;</a><li>
</ul>
