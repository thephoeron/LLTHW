<div class="alert alert-danger">
  <p><strong>Marked for the author's review (2026-12-23):</strong> Chapter 1.19 has been written as one file per exercise, starting at <code>1-19-00-conditions.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</p>
</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li class="active">Conditions and Error Handling</li>
</ol>

## Chapter 1.19

# Conditions and Error Handling

> "The death rate is the same for us as for anybody... one person, one death, sooner or later."
> <footer>Robert A. Heinlein, <em>Tunnel in the Sky</em></footer>

<!-- To be verified by the author (2026-12-23): this epigraph's wording, and the names the examples will take from the book (Rod, Jack, Jimmy, Caroline, Grant, and the stobor), have not been checked against it. -->

<!-- Outline revised on 2026-12-23. Rules for this chapter: it comes before CLOS, so define-condition is taught as a form of its own, without defclass, generic functions or print-object. The debugger's own commands stay in 1.3 and 1.20. Reporting errors from a command-line program stays in 1.23. -->

No matter what you do, things will eventually go wrong in any program you write.  You may have overlooked a bug, passed a function an object of the wrong data type, overestimated the ability of your users to follow instructions, incorrectly gauged the needs of your users, or, most commonly, kept working when you were burned out, and really messed up your code.  It happens to everyone.

Thankfully, Lisp has a mature and comprehensive error-handling system called Conditions, so that your users can have a seamless experience.  You've met parts of it already: the debugger and its restarts in Exercises 1.3.3 and 1.3.4, `warn` and `error` in Exercise 1.3.5, and `handler-case` in Exercise 1.3.16.

*To be expanded when the chapter is drafted: what sets Lisp's condition system apart, which is that the code that notices a problem, the code that knows the ways to recover, and the code that chooses between them can be three different pieces of code; and that in most languages, by the time you handle an error, the work you were doing is already lost.  Then introduce Robust Programming, Matt Bishop's discipline, as a natural and rigorous way of working that puts all of these tools to use; Exercise 1.19.16 comes back to it.*

This chapter will contain exercises on:

* Conditions and Errors
* SIGNAL, WARN, ERROR, and CERROR
* ASSERT
* ASSERT with Places, and CHECK-TYPE
* HANDLER-CASE, Revisited
* What to Catch, and What to Let Go
* Asking a Condition What Happened
* UNWIND-PROTECT
* HANDLER-BIND
* Watching without Handling
* Choosing a Restart from Code
* Offering Restarts of Your Own
* Three Jobs, Three Places
* Defining Your Own Conditions
* Families of Conditions
* Error, Condition, or Return Value?

An Extra Credit exercise on:

* Writing Your Own HANDLER-BIND

## Exercise 1.19.1

**Conditions and Errors**

A condition is an object that describes something that happened, and an error is only one kind of condition.  `condition`, `serious-condition`, `error` and `warning`, and where the errors readers have already seen (`type-error`, `division-by-zero`, `parse-error`, `unbound-variable`) fit under them; asking with `typep` and `subtypep`.  Making a condition with `make-condition` without signalling it, and printing its message with `~A`.

## Exercise 1.19.2

**SIGNAL, WARN, ERROR, and CERROR**

Four ways to announce the same condition, told apart by what happens when nobody handles it: `signal` returns `NIL`, `warn` prints a warning and returns `NIL`, `error` enters the debugger, and `cerror` enters the debugger with a `continue` restart.  Passing a format string and arguments, or the name of a condition type and its initargs.

## Exercise 1.19.3

**ASSERT**

Stating what must be true, and stopping at once when it isn't, close to the mistake instead of far away from it.  Giving `assert` a message of your own, with format arguments, so that the error says what was wrong with which value.

## Exercise 1.19.4

**ASSERT with Places, and CHECK-TYPE**

Listing places so that the debugger's `continue` restart asks for new values and tests again, shown with a full SBCL debugger session, as in Exercise 1.3.4.  `check-type` again, and choosing between the two.  Counterexample: an assertion with a side effect the program relies on.

## Exercise 1.19.5

**HANDLER-CASE, Revisited**

Picking up from Exercise 1.3.16: several clauses, tried in order, so a general clause placed first hides the specific ones after it; the variable that holds the condition; the `:no-error` clause.  By the time a clause runs, the work that signalled the error has been abandoned.

## Exercise 1.19.6

**What to Catch, and What to Let Go**

Catching the narrowest type that covers the problem you expect.  Counterexample: a handler for `error` that quietly hides a misspelled function name.  `ignore-errors`, its two values, and why it's rarely the right choice.

## Exercise 1.19.7

**Asking a Condition What Happened**

Reading a condition's details with functions instead of picking its message apart: `type-error-datum` and `type-error-expected-type`, `cell-error-name`, and `file-error-pathname`.  Why message text can't be relied on: it differs from one implementation to the next.

## Exercise 1.19.8

**UNWIND-PROTECT**

Cleaning up however you leave: normally, with `return-from`, or because of an error.  What `with-open-file` does for you.  What `unwind-protect` doesn't do: it handles nothing, and an error in the cleanup forms skips the rest of them.

## Exercise 1.19.9

**HANDLER-BIND**

A handler that runs while the program is still stopped at the problem, before anything is abandoned.  Handlers are functions of one argument; returning normally *declines*, and the search goes on.  The same example written with `handler-case` and `handler-bind`, with a trace that shows what order things happen in.

## Exercise 1.19.10

**Watching without Handling**

Putting declining to use: a handler that keeps a log of every problem and lets it pass to the next one.  Nested handlers, the innermost first, and that a handler isn't itself active while it runs.  Silencing one kind of warning with `muffle-warning`, and letting the others through.

## Exercise 1.19.11

**Choosing a Restart from Code**

Choosing a restart in a program instead of at the debugger: `find-restart` and `invoke-restart`; the functions for the standard restarts, `continue`, `use-value`, `store-value`, `muffle-warning` and `abort`; listing what's available with `compute-restarts`.  Checking that a restart is there before you invoke it.

## Exercise 1.19.12

**Offering Restarts of Your Own**

`restart-case`, with `:report` and `:interactive`, so that a restart is as useful to a person at the debugger as it is to a handler; `with-simple-restart`.  Naming restarts for what they do.

## Exercise 1.19.13

**Three Jobs, Three Places**

The exercise the chapter has been building to.  A function that reads supply records notices a bad one; the loop around it offers `skip-record` and `use-value`; and the caller decides which to use.  The same reader, unchanged, then serves two callers with opposite policies: a strict one that stops, and a lenient one that skips and reports what it skipped.

## Exercise 1.19.14

**Defining Your Own Conditions**

`define-condition` with slots, `:initarg` and `:reader`, and `:report`; signalling one with `error`; handling it by name.  A condition carries facts, so that a handler never has to read a message to find out what happened.

## Exercise 1.19.15

**Families of Conditions**

Conditions that inherit from others: one parent type for everything that can go wrong in a program, so callers can handle all of it or only one part.  Choosing between `error`, `warning` and plain `condition` as the parent.

## Exercise 1.19.16

**Error, Condition, or Return Value?**

When a missing thing is an ordinary answer, as with `gethash`'s second value, and when it's an error; checking what comes from outside at the edge of the program, with `assert` for what the program promises itself; messages that say what was expected, what was found and what to do next.  Returns to Robust Programming, Matt Bishop's discipline from the chapter's introduction, and points out that the reader has been practising it since the text adventure learned to cope with missing words in Exercise 1.15.7.

## Extra Credit Exercise 1.19.17

**Writing Your Own HANDLER-BIND**

A miniature condition system in plain Lisp: a special variable holding a list of handlers, as in Chapter 1.8, closures from Chapter 1.10, and `block` with `return-from`; then a small macro on top.  What it shows: signalling is only a function call, and unwinding is a separate choice that the handler makes.

<ul class="pager">
  <li class="previous"><a href="/book/1-18-28-advanced-pretty-printing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-XX-20-debugging-testing/">Next &raquo;</a><li>
</ul>
