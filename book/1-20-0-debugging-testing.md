<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-23):</strong> Chapter 1.20 has been written as one file per exercise, starting at <code>1-20-00-debugging-testing.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Debugging and Unit Testing</li>
</ol>

## Chapter 1.20

# Debugging and Unit Testing

> "I know, as the prime lesson of my profession, that good intentions are the source of more folly than all other causes put together."
> <footer>Robert A. Heinlein, <em>Glory Road</em></footer>

<!-- To be verified by the author (2026-12-23): this epigraph's wording, and the names the examples will take from the book (Oscar, Star, Rufo, and the Egg of the Phoenix), have not been checked against it. -->

<!-- Outline revised on 2026-12-23. Rules for this chapter: the debugger's basics stay in 1.3, and conditions and restarts in 1.19. Describing and inspecting objects belong to 1.24, and working on a live program to 2.10. Exercises about the debugger itself show full SBCL sessions, as STYLE.md allows for 1.3.3, 1.3.4, 1.19.4 and 1.19.12. -->

No matter what you do, how hard you try, your code will eventually break.  You, or someone else maintaining your code, will make a mistake, or overlook that one use-case that brings your whole program down.  It happens.  Software is fragile by nature, and programmers *are* only human.  So remember this: the debugger is your friend.  It's only there to help you.

You've seen the interactive debugger enough times by now to have a general idea how it works, but Lisp has a lot more tools to help you debug as you go; you've already seen how to write and handle Conditions in Chapter 1.19---but that's just a small piece of a much bigger puzzle.


*To be expanded when the chapter is drafted: the two halves of the chapter, which are finding out what went wrong, and making sure that it can't go wrong again without telling you.  Then tie both halves to Robust Programming, from Chapter 1.19: a robust program catches its own mistakes early and says clearly what they are, which is what makes it easy to debug, and tests are how you find out whether it really does.  Last, name Andreas Zeller's two books, "The Debugging Book" and "Why Programs Fail", for readers who want to go further.*

This chapter will contain exercises on:

* How to Find a Bug
* Looking Around in the Debugger
* The Control Stack and the Backtrace
* Asking the Compiler for Better Clues
* Fix It and Carry On
* TRACE, Revisited
* BREAK, and Printing in the Right Places
* \*BREAK-ON-SIGNALS\*
* STEP
* TIME
* Writing Your Own Tests
* Your First FiveAM Tests
* Checking for Errors
* Regression Tests
* Code That's Easy to Test
* A Test System

Extra Credit exercises on:

* Testing with Random Data
* Scientific Debugging with cl-falsify
* LDB, SBCL's Low-Level Debugger
* Interactive Debugging in Emacs and SLIME

## Exercise 1.20.1

**How to Find a Bug**

Debugging as an experiment instead of a hunt: make the bug happen on demand, shrink the input until it's as small as it can be, make a guess, test the guess at the REPL, and change one thing at a time.  Done with a short function that gives a wrong answer without any error, so there's no debugger to help.  This is a plain version of the scientific method: a hypothesis, a prediction that could turn out wrong, an experiment, and a written record of all three.  Andreas Zeller calls it *Scientific Debugging* in *Why Programs Fail*, and teaches it again in *The Debugging Book*, which is free to read online.  Its code is in Python, but the ideas work in any language.

## Exercise 1.20.2

**Looking Around in the Debugger**

Picking up from Exercise 1.3.3, with a full SBCL session: moving up and down the frames, listing a frame's variables, and evaluating forms that use them.  The standard leaves the debugger's commands to the implementation, so the ideas matter more than the names; what the same things look like in an editor.

## Exercise 1.20.3

**The Control Stack and the Backtrace**

What a frame is, and why the backtrace reads from the newest call to the oldest; finding the first frame that's yours.  Runaway recursion, and the error SBCL signals when the stack is full, pointing back to Exercise 1.11.5.  Calls that aren't in the backtrace, because they were tail calls, as in Exercise 1.11.8.

## Exercise 1.20.4

**Asking the Compiler for Better Clues**

The `optimize` qualities, and `debug` in particular: why the debugger sometimes can't show you a variable, and how `declaim` and `declare` can ask for more.  The trade against speed, and that the Standard makes these requests, not orders.

## Exercise 1.20.5

**Fix It and Carry On**

Finding a mistake in the debugger, redefining the function without leaving, and choosing a restart to run it again, as in Exercises 1.3.4 and 1.19.11.  Restarting a single frame in SBCL.  A look ahead to Interactive Programming in Chapter 2.10.

## Exercise 1.20.6

**TRACE, Revisited**

Tracing several functions at once to see how they call each other, pointing back to Exercise 1.11.5; `untrace` with no arguments; `*trace-output*`.  SBCL's extra options, for tracing only the calls you care about.  What `trace` can miss: calls that the compiler turned into something else.

## Exercise 1.20.7

**BREAK, and Printing in the Right Places**

`break` stops the program in the debugger wherever you put it, with a `CONTINUE` restart to go on.  Printing a value from the middle of an expression without changing the result, and why to print with `~S`.  Taking both out again when you're done.

## Exercise 1.20.8

**\*BREAK-ON-SIGNALS\***

Stopping at the moment a condition is signalled, even if something handles it later.  Used to find an error that a careless `handler-case` has been hiding, as in Exercise 1.19.6.

## Exercise 1.20.9

**STEP**

Walking through a form one call at a time, with a full SBCL session.  The Standard lets an implementation do nothing here except evaluate the form, and SBCL can only step through code that was compiled for debugging, as in Exercise 1.20.4.  When stepping is the right tool, and when `trace` tells you more for less work.

## Exercise 1.20.10

**TIME**

When the bug is that it's too slow: what `time` reports, and that the format is up to the implementation; comparing two versions of the same function; measuring before changing anything.  An improvement on the timing by hand in Exercise 1.14.13.

## Exercise 1.20.11

**Writing Your Own Tests**

Turning what you've been typing at the REPL into checks that run themselves: a list of forms with the values you expect, and a function in plain Lisp that evaluates them and returns the ones that failed.  Choosing what to check: an ordinary case, the edges, and the inputs that ought to fail.  Bishop's four principles from Exercise 1.19.16 make a good checklist, because each one asks a question that you can answer with a test.

## Exercise 1.20.12

**Your First FiveAM Tests**

Loading `fiveam` with Quicklisp, and what it adds to the last exercise.  A suite with `def-suite` and `in-suite`; tests with `test` and `is`; running them with `run!`; reading the report for a test that passes, and for one that fails.

## Exercise 1.20.13

**Checking for Errors**

`signals`, for code that ought to signal a condition, using conditions defined with `define-condition` as in Exercise 1.19.14; `finishes`; `is-true` and `is-false`; giving a check a reason of its own.  Counterexample: a check that passes for the wrong reason, because it expects any `error` at all.  Robust Programming, tested: misusing `take-supply` from Exercise 1.19.16 on purpose, and making the thing that "can't happen" happen, to see that the program notices.

## Exercise 1.20.14

**Regression Tests**

A bug found in the first half of the chapter comes back as a test: write the test first, watch it fail, fix the bug, and watch it pass.  The test stays, so that the bug can never return without your hearing about it.

## Exercise 1.20.15

**Code That's Easy to Test**

Testing part of the text adventure from Chapter 1.15.  Binding `*query-io*` to string streams, to type for the player and to read what the game says; giving each test its own fresh hash tables, by binding the game's special variables; and why functions that return values are easier to test than functions that print.

## Exercise 1.20.16

**A Test System**

Putting the tests in a system of their own, next to the one from Exercise 1.15.12, and connecting the two so that `asdf:test-system` runs them.  Why the tests aren't part of the game's own system.

## Extra Credit Exercise 1.20.17

**Testing with Random Data**

FiveAM's `for-all` and its generators: stating something that should be true for every input, and letting the computer look for a counterexample.  A sorting or parsing property that holds, and one that doesn't.

## Extra Credit Exercise 1.20.18

**Scientific Debugging with cl-falsify**

How far you can take this chapter's ideas.  `cl-falsify`, a library that this book's author maintains, loaded from Ultralisp as in Exercise 1.12.17, makes every step of Exercise 1.20.1 something you can write down and run.  A test states a claim, and each run tries to prove it wrong; a failing input is cut down, by Zeller's delta debugging, until nothing more can be taken away without making it pass; and a hypothesis about the cause makes a prediction, which new trials then test.  Why a claim that survives is only *corroborated*, and never proven.

## Extra Credit Exercise 1.20.19

**LDB, SBCL's Low-Level Debugger**

What's left when Lisp itself has crashed: how SBCL ends up in its low-level debugger, what the prompt looks like, what `help`, `backtrace` and `exit` do, and how to turn it off.  Only for SBCL, and nothing to do with the standard function `ldb`.

## Extra Credit Exercise 1.20.20

**Interactive Debugging in Emacs and SLIME**

The debugger, the inspector and the trace dialog from inside Emacs, building on Extra Credit Exercise 1.1.10: opening frames, seeing their variables, jumping to the source, fixing it, and restarting the frame.

<ul class="pager">
  <li class="previous"><a href="/book/1-19-17-your-own/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-21-0-regex/">Next &raquo;</a><li>
</ul>
