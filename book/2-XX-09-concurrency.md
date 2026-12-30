<div class="alert alert-warning">Marked for the author's review (2026-12-24): Chapter 2.9 has been written as one file per exercise, starting at <code>2-09-00-concurrency.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Concurrency</li>
</ol>

## Chapter 2.9

# Concurrency

> "I think the major problem in growing up is to become sophisticated without becoming cynical."
> <footer>Robert A. Heinlein, <em>I Will Fear No Evil</em></footer>

<!-- To be verified by the author (2026-12-24): the names taken from the epigraph's book (Johann Sebastian Bach Smith, Eunice Branca and Jake Salomon) have not been checked against it. -->

<!-- Revised by Claude (2026-12-24), keeping the old introduction's two paragraphs and their points.  The first is corrected: Qlisp was proposed by Richard Gabriel and John McCarthy in 1984 ("Queue-based Multi-processing Lisp", Proceedings of the 1984 ACM Symposium on LISP and Functional Programming), as parallel extensions to Lisp, and the claim that McCarthy intended a fully parallel successor to the Lisps of the time is not in the sources found.  The second now describes the chapter's web exercise as a concurrent web server, since Hunchentoot from Chapter 1.22 is threaded, and an asynchronous server would need libuv. -->

In 1984, Richard Gabriel and John McCarthy proposed Qlisp, a Lisp with a few powerful constructs for running parts of a program at the same time, such as `qlet`, a `let` whose values are computed in parallel.  Qlisp didn't make it into the ANSI Common Lisp standard, which says nothing about threads at all.  Nevertheless, every major implementation has them, and many libraries for threading and full concurrency exist for Common Lisp, and achieve the same ends: Bordeaux Threads for a portable interface to the implementation's threads, Atomics for operations that can't be interrupted, and lparallel for futures, promises, and parallel versions of the mapping functions you know.

*Concurrency* is about structure: a program made of several threads of control, whose steps can interleave.  *Parallelism* is about speed: running those steps at the same moment, on different processors.  This chapter covers both, from the dangers of shared state that Exercise 2.1.15 showed, through the tools that tame them, to the higher-level ideas of futures, promises and channels, and the single-threaded alternative, an event loop.  Lastly, we will wrap up our first tour of concurrency with a concurrent web server, using Hunchentoot from Chapter 1.22, which already gives each request a thread of its own.

The chapter's language is Qlisp's idea, revived: a `task-let` whose bindings are tasks, computed in parallel as futures, where a task that mentions another waits for it.  The macro works out the order from the names, and refuses, at macroexpansion time, a set of tasks that wait for each other in a cycle, which would be a deadlock if it ran.

This chapter will contain exercises on:

* Concurrency and Parallelism
* Threads
* Shared State and Races
* Locks
* Deadlock
* Atomic Operations
* Condition Variables
* Special Variables and Threads
* Thread Pools
* Futures
* Promises
* Parallel Mapping
* Channels
* Event Loops
* A Language of Tasks
* Compiling Tasks into Futures
* Checking for Deadlock
* A Concurrent Web Server
* What Concurrency Costs

Extra Credit exercises on:

* A Lock-Free Stack
* Software Transactional Memory

## Exercise 2.9.1

**Concurrency and Parallelism**

The difference between doing several things at once in structure and in fact, and why a Lisp image on one processor can still need to worry about concurrency.  Qlisp, the Standard's silence about threads, and how implementations and libraries filled the gap.  How many processors your computer has, and how SBCL sees them.

## Exercise 2.9.2

**Threads**

Bordeaux Threads, the portable interface to each implementation's threads: `bt:make-thread`, `bt:join-thread`, thread names, `bt:current-thread` and `bt:all-threads`.  Starting a thread that computes something while the REPL carries on, and getting its result.

## Exercise 2.9.3

**Shared State and Races**

Two threads incrementing one counter, from Exercise 2.1.15, and the lost updates that come from `incf`'s read, add and write being separate steps.  Why the bug comes and goes from run to run, which is what makes races hard to find.

## Exercise 2.9.4

**Locks**

`bt:make-lock` and `bt:with-lock-held` around the counter, so that one thread at a time does the update.  What a lock costs, and recursive locks with `bt:make-recursive-lock`.

## Exercise 2.9.5

**Deadlock**

Two threads that each hold one lock and wait for the other's, and never finish.  The two usual cures: always taking locks in the same order, and taking them with a timeout, `bt:acquire-lock` with `:wait nil`, and giving up.

## Exercise 2.9.6

**Atomic Operations**

Updates that can't be interrupted, from the Atomics library: `atomics:atomic-incf` on a structure slot or a vector element, and compare-and-swap, `atomics:cas`, as the building block of everything else.  The counter fixed without a lock.

## Exercise 2.9.7

**Condition Variables**

Waiting for something to happen without spinning: `bt:make-condition-variable`, `bt:condition-wait` and `bt:condition-notify`, with a lock.  A producer and a consumer passing work through a shared list, and why the waiting thread checks its condition again when it wakes.

## Exercise 2.9.8

**Special Variables and Threads**

A global value of a special variable is shared by every thread, but a binding with `let` belongs to the thread that made it.  What a new thread sees of the REPL's bindings, and `bt:*default-special-bindings*` for passing settings like `*print-base*` to it.

## Exercise 2.9.9

**Thread Pools**

Making a thread for every small job is wasteful, so lparallel keeps a *kernel*, a pool of worker threads, sized to the processors: `lparallel:make-kernel`, `lparallel:*kernel*` and `lparallel:end-kernel`.  Submitting tasks to it and receiving their results through a channel.

## Exercise 2.9.10

**Futures**

`lparallel:future` starts a computation in the pool and returns at once with a *future*, a placeholder for its result, and `lparallel:force` waits for the result when it's needed.  Two slow computations run at once, and timed with `time`.

## Exercise 2.9.11

**Promises**

A *promise* is a placeholder that something else fills in later: `lparallel:promise`, `lparallel:fulfill` and `lparallel:force`.  One thread waiting for an answer that another thread provides, and `lparallel:fulfilledp` to check without waiting.

## Exercise 2.9.12

**Parallel Mapping**

`lparallel:pmap`, `lparallel:pmapcar` and `lparallel:preduce`, the parallel versions of Chapter 1.16's mapping functions, and when they're faster: only when each element's work outweighs the cost of handing it to another thread.  Timing a heavy computation with `mapcar` and with `pmapcar` on this computer's processors.

## Exercise 2.9.13

**Channels**

Message passing instead of shared state: threads that communicate only through queues, `lparallel.queue:push-queue` and `pop-queue`, the style of Hoare's communicating sequential processes and of Go's channels.  A pipeline of three threads, each with one job.

## Exercise 2.9.14

**Event Loops**

Concurrency without threads: one thread running a loop that takes events from a queue and calls the handler for each, as JavaScript and most GUI toolkits do.  A small event loop written by hand, with timers and callbacks, and why a handler that takes a long time stops everything.

## Exercise 2.9.15

**A Language of Tasks**

The language for this chapter's frame, designed on paper first as in Exercise 1.29.16: `task-let`, a `let` whose bindings are tasks that run in parallel, where a task that uses another task's name waits for its value, as in Qlisp's `qlet`.  The pre-flight checks of a ship, written as tasks with dependencies.

## Exercise 2.9.16

**Compiling Tasks into Futures**

A `task-let` macro that finds which tasks each task uses, sorts them so that every task comes after the ones it waits for, and compiles each into an lparallel future whose body forces its dependencies.  `macroexpand-1` to read the code, and the tasks timed, to see the independent ones run at once.

## Exercise 2.9.17

**Checking for Deadlock**

Paradigm-Oriented Programming for a concurrent frame: the macro refuses tasks that wait for each other in a cycle, which would deadlock if they ran, and a task that waits for itself, with an error at macroexpansion time that names the cycle.  A deadlock found before the program runs, which Exercise 2.9.5 could only find by waiting.

## Exercise 2.9.18

**A Concurrent Web Server**

Hunchentoot from Chapter 1.22 gives each request a thread, so a handler is concurrent code: a page whose parts are computed by `task-let` in parallel, and several requests made at once with Dexador from Exercise 1.26.20, from threads of their own.  What a handler that shares state with other requests has to do about it.

## Exercise 2.9.19

**What Concurrency Costs**

What threads cost: the time to start one and to hand work to another, measured; the nondeterminism that makes bugs come and go; and Amdahl's law, which limits the speedup of any program by the part that can't run in parallel.  When to reach for threads, and when one thread and an event loop are enough.

## Extra Credit Exercise 2.9.20

**A Lock-Free Stack**

A stack that many threads can push and pop without a lock, built from compare-and-swap on its top: the update loop that retries when another thread got there first, and the ABA problem that makes lock-free structures harder than they look.

## Extra Credit Exercise 2.9.21

**Software Transactional Memory**

Shared state without locks, by transactions: the STMX library's transactional variables and `stmx:atomic`, which runs a block as if no other thread existed, and retries it if another thread changed what it read.  The bank transfer that needs two locks, written as one transaction.

<ul class="pager">
  <li class="previous"><a href="/book/2-08-23-own-transducers/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-XX-10-cooperative/">Next &raquo;</a><li>
</ul>
