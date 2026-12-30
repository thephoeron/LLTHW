<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-24):</strong> Chapter 2.3 has been written as one file per exercise, starting at <code>2-03-00-structured.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Structured Programming</li>
</ol>

## Chapter 2.3

# Structured Programming

> "Place your clothes and weapons where you can find them in the dark."
> <footer>Robert A. Heinlein, <em>Time Enough for Love</em></footer>

<!-- To be verified by the author (2026-12-24): the epigraph's wording, and the names taken from the book (Lazarus Long and Dora, his ship's computer), have not been checked against it. -->

In the last chapter, a program was a list of orders and a set of labels, and any line could jump to any other.  That's how the machine works, and it's how the first programs were written, but it makes a program hard to read: to know what's true at a label, you have to find every `GOTO` that leads there.  In 1968, Edsger Dijkstra wrote a short letter to the *Communications of the ACM*, printed under the title "Go To Statement Considered Harmful," arguing that the jumps should go.  Two years before, Corrado Böhm and Giuseppe Jacopini had proved that they could: any program built from jumps can be rebuilt from three structures alone, a sequence of steps, a choice between two, and a loop.

*Structured programming* is imperative programming with its control flow put where you can find it in the dark.  Every piece of the program has one way in and one way out, and the only jumps are the ones the structure names: leaving a loop early, returning from a function, or unwinding to a handler when something goes wrong.  You've been writing this way since Part One, with `if`, `cond`, `dolist` and `loop`; this chapter looks at those tools as a frame of their own, at the structured exits Common Lisp adds to them, `block`, `return-from`, `catch`, `throw` and `unwind-protect`, and at how to reason about a program written with them.

The chapter's language is a small structured language for Dora, the computer of Lazarus Long's ship, with `if`, `while`, `repeat` and named exits, and nothing else: no line numbers and no `goto`.  The macro that compiles it checks that every exit names a loop it's inside.  Then it does what Böhm and Jacopini proved could be done, and turns Mike's BASIC programs from Chapter 2.2 into Dora's language, jumps and all.

This chapter will contain exercises on:

* Three Structures
* Sequence
* Selection
* Iteration
* Blocks
* Hidden Blocks
* Leaving Early
* Named Loops
* UNWIND-PROTECT, Structured
* CATCH and THROW
* Conditions as Structure
* Loop Invariants
* Stepwise Refinement
* Böhm and Jacopini by Hand
* A Language for Dora
* Compiling Dora's Language
* Checking Exits
* Structuring Mike's BASIC
* What Structure Costs

Extra Credit exercises on:

* Finding the Loops in BASIC
* Guarded Commands

## Exercise 2.3.1

**Three Structures**

What structured programming is, and where it came from: Dijkstra's letter of 1968 (*Communications of the ACM* 11(3), 147–148) and the structured program theorem of Böhm and Jacopini (*Communications of the ACM* 9(5), 366–371, 1966).  Sequence, selection and iteration, each with one way in and one way out, and the same small computation written with `tagbody` and `go`, and then with the three structures.

## Exercise 2.3.2

**Sequence**

Steps run one after another, in the bodies of `progn`, `let`, `defun` and `lambda`.  A body as a single structured step that can be read, moved and tested as a whole, and why a sequence never needs a label.

## Exercise 2.3.3

**Selection**

Choosing one path from several, with `if`, `when`, `unless`, `cond`, `case` and `typecase`, from Chapter 1.13, seen as structures: every branch comes back to the same place.  `ecase` and `etypecase` for the choice that has no "otherwise", and a selection that covers every case.

## Exercise 2.3.4

**Iteration**

Repeating a step, with `dotimes`, `dolist`, `do` and `loop`: a loop as a structure with a test, a body and a way out, with no labels in sight.  The same loop written with `do`, which shows its parts, and with `loop`, which names them.

## Exercise 2.3.5

**Blocks**

`block` and `return-from`, from Exercise 1.11.2, as the structured exit: a block has a name, a `return-from` can only leave a block that encloses it, and the value it carries out becomes the block's value.  Nothing can jump into a block.

## Exercise 2.3.6

**Hidden Blocks**

`macroexpand` on `defun`, `dolist`, `do` and `loop`, to find the blocks they make for you: `defun` makes one named after the function, and the loops make one named `nil`, which is what `return` leaves.

## Exercise 2.3.7

**Leaving Early**

Searching a list and stopping at the first match, with `return` from `dolist`, `return-from` a function, and the `loop` clauses `thereis`, `always` and `never`.  Leaving a loop early as the one jump that structured programming keeps, and why it doesn't spoil the structure.

## Exercise 2.3.8

**Named Loops**

Nested loops, and leaving the outer one from inside the inner one: `loop named`, `return-from` with the loop's name, and a `block` around a pair of `dolist`s.  Finding a pair of numbers in two lists without a flag variable.

## Exercise 2.3.9

**UNWIND-PROTECT, Structured**

Exercise 1.19.8's `unwind-protect` as the guarantee that a structure's way out is always taken: cleanup that runs whether the body finishes, returns early, throws or signals an error.  A `with-` macro that opens and closes Dora's log around a body.

## Exercise 2.3.10

**CATCH and THROW**

Exits with dynamic extent: `catch` sets up a tag at run time, and `throw` to that tag from anywhere inside it, in any function, unwinds to it.  How `catch` and `throw` differ from `block` and `return-from`, and when a search deep in a recursion is easier to stop with `throw`.

## Exercise 2.3.11

**Conditions as Structure**

The condition system from Chapter 1.19 as structured control: `handler-case` as a block with several ways out, each named by the kind of problem, and restarts as ways back in that the code itself offers.  Why an error handled this way still leaves the program with one way in and one way out.

## Exercise 2.3.12

**Loop Invariants**

Reasoning about a structured loop: the *invariant*, a statement that's true before and after every pass, and the *variant*, a quantity that shrinks until the loop stops.  Writing both into a binary search with `assert`, and finding a bug in a loop by checking its invariant.

## Exercise 2.3.13

**Stepwise Refinement**

Niklaus Wirth's method (*Communications of the ACM* 14(4), 221–227, 1971): start with the whole program as one step, then refine each step into smaller ones, until each one is a line of code.  Dora's pre-flight check written top-down, with each step a function defined after the step that uses it.

## Exercise 2.3.14

**Böhm and Jacopini by Hand**

The structured program theorem as a recipe: any program with jumps becomes one loop, a variable that holds the number of the next step, and a `case` that dispatches on it.  The lunch counter's state machine from Exercise 2.2.9 rewritten that way, with no `go`, and what the new version gained and lost.

## Exercise 2.3.15

**A Language for Dora**

The language for this chapter's frame, designed on paper first as in Exercise 1.29.16: statements `set`, `print`, `if` with `else`, `while`, `repeat ... until`, `for` over a range, and `exit` from a named loop, all written as Lisp forms, with Lisp expressions inside them.  The programs it has to run, and the jumps it leaves out on purpose.

## Exercise 2.3.16

**Compiling Dora's Language**

A `dora` macro that compiles a program into Lisp: `while` and `repeat` into `loop`, a named loop into a `block`, `exit` into `return-from`, and the program's variables into a `let`.  `macroexpand-1` to read the code it writes, and the same countdown and primes as Chapter 2.2, written without a single jump.

## Exercise 2.3.17

**Checking Exits**

Paradigm-Oriented Programming for a structured frame: the macro refuses an `exit` that names a loop it isn't inside, and a variable that's used before any `set`, with an error at macroexpansion time that names the statement.  The structure makes the check simple: a walk down the program, carrying the names of the loops around each statement.

## Exercise 2.3.18

**Structuring Mike's BASIC**

Böhm and Jacopini as a program: a function that translates any program in Mike's BASIC into Dora's language, as one `while` loop, a variable for the line number, and an `if` for each line.  Mike's countdown, primes and vote tally from Exercise 2.2.18, translated and run, with the same output as before.

## Exercise 2.3.19

**What Structure Costs**

The price of giving up jumps: a flag variable or a repeated test where a jump would do, and the state machine that's clearer with tags.  Donald Knuth's answer in "Structured Programming with go to Statements" (*Computing Surveys* 6(4), 261–301, 1974), and Common Lisp's: structured code by default, with `block`, `return-from` and `tagbody` there for the places where a jump says it best.  Where Chapter 2.4 goes next, by giving up assignment as well.

## Extra Credit Exercise 2.3.20

**Finding the Loops in BASIC**

A better translation than the one in Exercise 2.3.18: recognizing the patterns in a BASIC program that are really loops, such as a backward `if ... goto`, and turning them into `while` and `repeat`, so the structured program reads like one a person wrote.  Which programs the method can't untangle, and why.

## Extra Credit Exercise 2.3.21

**Guarded Commands**

Dijkstra's guarded commands (*Communications of the ACM* 18(8), 453–457, 1975): an `if` whose branches each have a guard and may be chosen in any order when more than one is true, and a `do` that repeats until no guard is true.  Both as macros, and Euclid's algorithm for the greatest common divisor written with them.

<ul class="pager">
  <li class="previous"><a href="/book/2-02-21-jump-tables/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-XX-04-pure-functional/">Next &raquo;</a><li>
</ul>
