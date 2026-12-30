<div class="alert alert-warning">Marked for the author's review (2026-12-25): Chapter 2.10 has been written as one file per exercise, starting at <code>2-10-00-cooperative.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Coroutines</li>
</ol>

## Chapter 2.10

# Coroutines

> "The toast must fall butter side down---but the cat must land on its feet."
> <footer>Robert A. Heinlein and Spider Robinson, <em>Variable Star</em></footer>

<!-- To be verified by the author (2026-12-25): the epigraph is joined from two adjacent pieces of dialogue as Goodreads quotes them, and its wording, its speakers and what stands between the pieces have not been checked against the book.  Spider Robinson wrote the novel from Heinlein's outline, so the words are probably his; the footer credits both.  Example names will come from the book (Joel Johnston, Jinny, Evelyn, the Sheffield and its six relativists, who keep the ship's drive running), checked when the chapter is drafted. -->

<!-- Outlined by Claude (2026-12-25), replacing the revision note (Decision 42).  Exercises 2.10.1 to 2.10.21 are regular; 2.10.22 and 2.10.23 are Extra Credit, and build only on this chapter.  The macro, its refusals, the thread-backed version, the waiting parser and symmetric transfer were prototyped in SBCL 2.6.11 before this outline was written.  Libraries: bordeaux-threads 0.9.4 and cl-cont 0.3.8, both loaded from the 2026-11-29 Quicklisp dist.  green-threads is not in that dist, and cl-coroutine builds on cl-cont, so the chapter writes its own coroutines.  Sources: Melvin Conway, "Design of a Separable Transition-Diagram Compiler", Communications of the ACM 6(7), July 1963; Ana Lúcia de Moura and Roberto Ierusalimschy, "Revisiting Coroutines", ACM Transactions on Programming Languages and Systems 31(2), February 2009. -->

When you call a function, it starts at the beginning, runs until it returns, and forgets everything it was doing---the next call starts all over again.  A *coroutine* is a function that can stop partway through, hand a value back to whoever resumed it, and carry on later from exactly where it left off, with all of its local variables as they were.  Melvin Conway described the first ones in 1963, in a paper on a COBOL compiler whose parts took turns with each other instead of running one after another, and they have come and gone from programming languages ever since, from Simula and Modula-2 to Lua, Python and Ruby.

Common Lisp doesn't have them.  The Standard has no way to suspend a function, no first-class continuations like Scheme's, and no promise that a tail call won't use up the stack.  In principle, none of this matters, since you already know everything needed to build coroutines yourself: closures that stand for the rest of a computation, macros that rewrite the code they're given, and threads that can wait for each other.  In practice, each of these gives you a slightly different kind of coroutine, with its own limits on where it can stop and what survives while it's stopped, and most of the work in implementing them correctly is in knowing those limits and refusing to cross them quietly.

The chapter's language is a `coroutine` form with a `yield` inside it, which a macro compiles into the continuation-passing style of Exercise 1.10.13, and which refuses, at macroexpansion time, any `yield` that couldn't be resumed safely.  We will use it to work up from a simple counter, through generators, pipelines, a scheduler, and the event loop of Exercise 2.9.14 without its callbacks, to coroutines that are mutually recursive in both senses of the term: those whose bodies delegate to each other, the way that mutually recursive functions call each other, and those that hand control back and forth as equals, neither of them ever returning to the other.  The second kind is the cat with buttered toast on its back from this chapter's epigraph---each half keeps the other from finishing, and the whole thing can spin forever without using any more of the stack than when it started.

This chapter will contain exercises on:

* What Is a Coroutine?
* A State Machine by Hand
* The Rest of the Computation
* The Life of a Coroutine
* A Language of Coroutines
* Compiling Sequences
* Compiling Branches and Loops
* The Trampoline
* Checking Yields
* Generators, Revisited
* Producers and Consumers
* Taking Turns
* An Event Loop without Callbacks
* Coroutines on Threads
* What Survives a Yield
* Delegation
* Two Trees in Step
* Mutual Recursion by Delegation: A Parser That Waits
* Symmetric Coroutines
* Mutually Recursive Coroutines
* What Coroutines Cost

Extra Credit exercises on:

* Channels between Coroutines
* Continuations with `cl-cont`

## Exercise 2.10.1

**What Is a Coroutine?**

Subroutines as a special case of coroutines, ones that never yield, and the vocabulary for the rest of the chapter: *resume* and *yield*; *asymmetric* coroutines, which yield to whoever resumed them, and *symmetric* ones, which name the coroutine to run next; *stackless* coroutines, which can only yield from their own code, and *stackful* ones, which can yield from any function they call.  How a coroutine differs from a thread: it only ever stops where it says so.  A closure over a counter at the REPL, from Exercise 1.10.6, as the smallest thing that remembers where it was, and what it can't do.

## Exercise 2.10.2

**A State Machine by Hand**

A closure that remembers which step it's on as well as its variables: a countdown for the *Sheffield*'s launch with a `case` on its state, one step for each call.  The same steps with a loop in the middle, where the bookkeeping starts to take over from the program, which is the work the rest of the chapter gives to a macro.

## Exercise 2.10.3

**The Rest of the Computation**

The countdown again, with the state replaced by a continuation: each step stores a closure for everything that comes after it, and returns.  Sending a value in when resuming, which becomes the value of the step that stopped, and a running total that takes a number and gives back the sum each time.  Exercise 1.10.13's style, with a continuation that's kept for later instead of being called right away.

## Exercise 2.10.4

**The Life of a Coroutine**

A structure that holds the continuation and a state, *suspended*, *running* or *done*, and `resume`, a generic function so that more than one kind of coroutine can share it.  Telling the last value apart from the ones before it with `done-p`, and a condition, `coroutine-error`, signalled for resuming a coroutine that has finished, or one that's already running, as when a coroutine tries to resume itself.  What happens to the state when the body signals an error, using `unwind-protect` from Exercise 2.3.9.

## Exercise 2.10.5

**A Language of Coroutines**

The language for this chapter's frame, designed on paper first as in Exercise 1.29.16: `(coroutine (first-value) ...)`, which makes a coroutine from a body of ordinary Common Lisp, the way that `lambda` makes a function, and `yield`, which can appear wherever a value can.  Which forms can hold a `yield`: `progn`, `let`, `let*`, `setq`, `if`, `when`, `unless`, `block`, `return`, simple `loop`, `dolist`, `dotimes`, and the arguments of a function call.  Code without a `yield` left exactly as it's written.

Why the macro has its own short list instead of expanding every macro first, as in Exercise 2.7.14: an implementation can expand its macros into anything that's correct for code that runs straight through.  SBCL's `loop` with a `collect` clause keeps the head of its list on the stack, with a `dynamic-extent` declaration, and the Standard leaves the consequences undefined if a closure uses that list after the coroutine has stopped and its stack frame has gone.

## Exercise 2.10.6

**Compiling Sequences**

The first half of the compiler: a function that takes a form and the code for its continuation, and returns the form in continuation-passing style.  `progn`, `let*`, `setq` and function calls, with their arguments still evaluated from left to right around a `yield`.  `yield` itself, which stores its continuation in the coroutine and returns.  Reading an expansion with `macroexpand-1`, and finding the closures of Exercise 2.10.3 in it, written by the macro this time.

## Exercise 2.10.7

**Compiling Branches and Loops**

`if`, with one continuation shared by both branches instead of copied into each; `block` and `return`, which call the continuation of the block they name; and `loop`, compiled into a local function that calls itself.  `when`, `unless`, `dolist` and `dotimes` written in terms of those.  The countdown of Exercise 2.10.2, now an ordinary `dotimes` with a `yield` in it.

## Exercise 2.10.8

**The Trampoline**

A coroutine that goes around its loop millions of times between one `yield` and the next, and what that does to the stack: every turn is a tail call, which SBCL turns into a jump at its default settings but not at `(debug 3)`, where the same loop runs out of stack, and which the Standard never promises.  A *trampoline*: each turn of the loop returns the next one as a closure instead of calling it, and `resume` calls whatever comes back until it's a value, so the stack never grows on any implementation.  Exercise 1.11.8's caution about tail calls, answered.

## Exercise 2.10.9

**Checking Yields**

Paradigm-Oriented Programming for coroutines: the macro refuses a `yield` it can't make resumable, with an error at macroexpansion time that names the form around it.  A `yield` inside a `lambda` passed to `mapc`, which belongs to a different function; inside `unwind-protect`, whose cleanup would run the first time that the coroutine stopped; inside a `let` that binds a special variable, whose binding would be gone when it carried on; and inside any other macro or special operator that isn't on the list.  Finding out whether a variable is special from the macro's environment, with `trivial-cltl2`, and the cases that no check at macroexpansion time can catch.

## Exercise 2.10.10

**Generators, Revisited**

Generators written as straight-line code: the elements of a list, the Fibonacci numbers without end, and every pair from two lists, each compared with the closure or the series that Exercises 2.8.14 and 2.8.16 would need for it.  `take`, and collecting a finite generator into a list.  The convenience that a generator can use `dolist` and local variables, and the price of asking `done-p` after each `resume`.

## Exercise 2.10.11

**Producers and Consumers**

Coroutines in a pipeline: one that produces readings from the ship's instruments, one that filters them, and one that groups them into records, each written as if it ran the whole show.  *Pull* pipelines, where the consumer resumes the producer, and *push* pipelines, where the producer resumes the consumer and passes the value in.  Exercise 2.9.13's channels without the threads: only one side ever runs, so there's nothing to lock.

## Exercise 2.10.12

**Taking Turns**

A *round-robin* scheduler: a queue of coroutines, each resumed in turn and put back at the end of the queue until it's done, which is *cooperative multitasking* in a dozen lines.  Six relativists standing watch over the drive, their work interleaved in the same order on every run, unlike the threads of Exercise 2.9.3.  A coroutine that never yields, and what it does to everyone else.

## Exercise 2.10.13

**An Event Loop without Callbacks**

The event loop of Exercise 2.9.14, with coroutines for its handlers: yielding a number of ticks asks the loop to resume the coroutine that much later, so a chain of callbacks becomes one function that reads from top to bottom, with loops and local variables that last across the waits.  This is the idea behind `async` and `await` in the languages that have them.

## Exercise 2.10.14

**Coroutines on Threads**

A second kind of coroutine with the same `resume`: a thread of its own for each one, and a pair of *semaphores*, introduced here, to hand control across, so that only one of the two is ever running.  `yield` as an ordinary function, which works from anywhere the coroutine's code calls, including the `lambda` passed to `mapc` that Exercise 2.10.9 had to refuse.  Carrying an error across from the coroutine's thread to the one that resumed it.  The threads left waiting when a coroutine is dropped before it finishes, which the garbage collector never reclaims, and `close-coroutine`, which ends them.

## Exercise 2.10.15

**What Survives a Yield**

The two kinds side by side, on the same three programs.  Lexical variables survive in both.  A special variable's binding survives in a thread, which has bindings of its own, but the coroutine can't see the bindings of the code that resumes it, from Exercise 2.9.8.  `unwind-protect` works across a `yield` in a thread, but its cleanup only runs if the coroutine finishes or is closed.  Where to put a resource that has to be released: outside the coroutine, in the code that resumes it.

## Exercise 2.10.16

**Delegation**

Handing over to another coroutine until it finishes, with `yield-from`: its values are passed out, the values sent in are passed down to it, and its last value becomes the value of the `yield-from` form.  A coroutine that visits the leaves of a tree by delegating to a new copy of itself for each branch: recursion, spread out over time.  Why a stackless coroutine needs `yield-from` for this, where one on a thread can just call a recursive function.

## Exercise 2.10.17

**Two Trees in Step**

The *same fringe* problem: whether two trees of different shapes have the same leaves in the same order.  Two coroutines from the last exercise, resumed in turn, stop at the first pair of leaves that differ, without visiting the rest of either tree or building a list of its leaves.  Counting the leaves visited, against the version that flattens both trees first.

## Exercise 2.10.18

**Mutual Recursion by Delegation: A Parser That Waits**

Coroutines whose bodies are mutually recursive, as the functions of Exercise 1.11.7 are: `parse-items` delegates to `parse-item`, which delegates back to `parse-items` whenever it meets an opening parenthesis.  Each `yield` asks for one more character, so the parser can be fed its input in pieces of any size, as it arrives from a slow connection, and picks up in the middle of a nested list, however deep, with nothing to parse twice.  Compared with Exercise 1.21.17's recursive grammars, which need the whole string first.

## Exercise 2.10.19

**Symmetric Coroutines**

Two coroutines that try to resume each other, and the `coroutine-error` that stops them: the first is still running, waiting for the second to give control back.  `transfer`, which hands control to another coroutine for good, by yielding a request to a dispatcher that resumes whichever coroutine the request names: the trampoline of Exercise 2.10.8 again, bouncing between coroutines instead of turns of a loop.  Ana Lúcia de Moura and Roberto Ierusalimschy's result that symmetric and asymmetric coroutines are equally expressive, shown by building the first from the second here, and `resume` and `yield` back out of `transfer` in a few lines more.

## Exercise 2.10.20

**Mutually Recursive Coroutines**

Coroutines that are mutually recursive as equals: each transfers to the other, by name, and neither is in charge.  Conway's own example, a reader that turns every pair of asterisks into a single character while a writer packs its output into lines, with each written as though the other were a subroutine it calls.  Defining them together, since each has to refer to the other before it exists.  Then three in a ring, and a million transfers in constant stack space, as the epigraph's cat would have it, with `(debug 3)` to prove that it doesn't depend on the compiler.

## Exercise 2.10.21

**What Coroutines Cost**

A call to a closure, a `resume` of a compiled coroutine, and a `resume` of one on a thread, measured: in the prototypes for this chapter, a compiled coroutine took a few hundredths of a microsecond, and a thread about a thousand times as long.  Memory for ten thousand suspended coroutines of each kind.  A chain of `yield-from`, whose cost for each value grows with its depth.  Which kind to reach for: a compiled one by default, one on a thread when the `yield` has to come from code that you can't rewrite, and neither when a closure or a series will do.

## Extra Credit Exercise 2.10.22

**Channels between Coroutines**

The channels of Exercise 2.9.13 rebuilt on the scheduler of Exercise 2.10.12: sending to a full channel or receiving from an empty one parks the coroutine until the other side arrives.  When every coroutine is parked and nothing can wake them, the scheduler can see that it's a deadlock, and say which coroutine is waiting for what, which the threads of Exercise 2.9.5 never could.

## Extra Credit Exercise 2.10.23

**Continuations with `cl-cont`**

`cl-cont`, from Quicklisp, transforms code into continuation-passing style as this chapter's macro does, but gives you `call/cc` instead of `yield`, and covers more of the language.  `yield` in a few lines of `call/cc`.  A continuation that's called twice, so that the code after it runs twice, which this chapter's coroutines can't do: each of their continuations is *one-shot*, used once and then replaced.  What `cl-cont` does with the forms that Exercise 2.10.9 refuses, and Chapter 2.23, where the interpreter you write has `call/cc` of its own.

<ul class="pager">
  <li class="previous"><a href="/book/2-XX-09-concurrency/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-XX-11-interactive/">Next &raquo;</a><li>
</ul>
