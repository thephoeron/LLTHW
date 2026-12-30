<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Concurrency</li>
</ol>

## Chapter 2.9

# Concurrency

> TODO(epigraph): <em>For Us, the Living</em>, "Every citizen is free to perform any act" (chapter unknown).
> <footer>Robert A. Heinlein, <em>For Us, the Living</em></footer>

<!-- To be verified by the author (2026-12-30): the names taken from For Us, the Living, written from memory: Perry Nelson, Diana and Olga; I am least sure of Olga. The Nelson estate, the will, the testimony and Olga's appeal are invented for the examples. -->

<!-- Revised by Claude (2026-12-24), keeping the old introduction's two paragraphs and their points.  The first is corrected: Qlisp was proposed by Richard Gabriel and John McCarthy in 1984 ("Queue-based Multi-processing Lisp", Proceedings of the 1984 ACM Symposium on LISP and Functional Programming), as parallel extensions to Lisp, and the claim that McCarthy intended a fully parallel successor to the Lisps of the time is not in the sources found.  The second now describes the chapter's web exercise as a concurrent web server, since Hunchentoot is threaded, and an asynchronous server would need libuv.  The exercise introduces the little of Hunchentoot and Dexador it uses, because Chapter 1.22 and Exercise 1.26.20 are Extra Credit. -->

In 1984, Richard Gabriel and John McCarthy proposed Qlisp, a Lisp with a few powerful constructs for running parts of a program at the same time, such as `qlet`, a `let` whose values are computed in parallel.  Qlisp didn't make it into the ANSI Common Lisp standard, which says nothing about threads at all.  Nevertheless, every major implementation has them, and many libraries for threading and full concurrency exist for Common Lisp, and achieve the same ends: Bordeaux Threads for a portable interface to the implementation's threads, Atomics for operations that can't be interrupted, and lparallel for futures, promises, and parallel versions of the mapping functions you know.

*Concurrency* is about structure: a program made of several threads of control, whose steps can interleave.  *Parallelism* is about speed: running those steps at the same moment, on different processors.  This chapter covers both, from the dangers of shared state that Exercise 2.1.15 showed, through the tools that tame them, to the higher-level ideas of futures, promises and channels, and the single-threaded alternative, an event loop.  Lastly, we will wrap up our first tour of concurrency with a concurrent web server, using Hunchentoot, a web server that already gives each request a thread of its own.

The chapter's language is called Counterpoint, after the art of writing several independent melodies that sound at the same time, and still have to meet.  It's Qlisp's idea, revived: a `task-let` whose bindings are tasks, computed in parallel as futures, where a task that mentions another waits for it.  The macro works out the order from the names, and refuses, at macroexpansion time, a set of tasks that wait for each other in a cycle, which would be a deadlock if it ran.

This chapter contains:

* [Concurrency and Parallelism](/book/2-09-01-concurrency/)
* [Threads](/book/2-09-02-threads/)
* [Shared State and Races](/book/2-09-03-races/)
* [Locks](/book/2-09-04-locks/)
* [Deadlock](/book/2-09-05-deadlock/)
* [Atomic Operations](/book/2-09-06-atomics/)
* [Condition Variables](/book/2-09-07-condition-variables/)
* [Special Variables and Threads](/book/2-09-08-specials/)
* [Thread Pools](/book/2-09-09-thread-pools/)
* [Futures](/book/2-09-10-futures/)
* [Promises](/book/2-09-11-promises/)
* [Parallel Mapping](/book/2-09-12-pmap/)
* [Channels](/book/2-09-13-channels/)
* [Event Loops](/book/2-09-14-event-loops/)
* [Counterpoint: A Language of Tasks](/book/2-09-15-task-language/)
* [Compiling Tasks into Futures](/book/2-09-16-compiling-tasks/)
* [Checking for Deadlock](/book/2-09-17-deadlock-check/)
* [A Concurrent Web Server](/book/2-09-18-web-server/)
* [What Concurrency Costs](/book/2-09-19-costs/)
* Extra Credit: [A Lock-Free Stack](/book/2-09-20-lock-free-stack/)
* Extra Credit: [Software Transactional Memory](/book/2-09-21-stm/)

<ul class="pager">
  <li class="previous"><a href="/book/2-08-23-own-transducers/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-09-01-concurrency/">Next &raquo;</a><li>
</ul>
