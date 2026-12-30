<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Cooperative Programming</li>
</ol>

## Chapter 2.10

# Cooperative Programming

> "The toast must fall butter side down---but the cat must land on its feet."
> <footer>Robert A. Heinlein and Spider Robinson, <em>Variable Star</em></footer>

<div class="alert alert-danger">
  <p><strong>BUTCHERED EPIGRAPH. DO NOT PUBLISH.</strong> This isn't one quotation.  Claude joined two separate pieces of dialogue with a dash, and nothing on the page says so.  Restore it from the Phoeron's own copy of the book, or replace it with a quotation that is whole, and then delete this box.</p>
</div>

<!-- To be verified by the author (2026-12-25): the epigraph is joined from two adjacent pieces of dialogue as Goodreads quotes them, and its wording, its speakers and what stands between the pieces have not been checked against the book.  Spider Robinson wrote the novel from Heinlein's outline, so the words are probably his; the footer credits both.  Also from the book, and to be checked: Joel, his saxophone and his trade as a farmer; Evelyn; the Sheffield, its decks (Alpha to Echo), and its six relativists, who keep the drive running, named here from memory as Solomon, Hideo, London and Peter. -->

<!-- Written by Claude (2026-12-25), from the outline in 2-XX-10-cooperative.md.  The chapter's paradigm and its language were named on the same day; "cooperative" follows the established "cooperative multitasking", and no settled name for the paradigm was found.  Exercises 2.10.1 to 2.10.21 are regular; 2.10.22 and 2.10.23 are Extra Credit, and build only on this chapter and required material.  Every transcript comes from SBCL 2.6.11 with the 2026-11-29 Quicklisp dist: bordeaux-threads 0.9.4, trivial-cltl2, trivial-macroexpand-all and cl-cont 0.3.8.  Sources: Melvin Conway, "Design of a Separable Transition-Diagram Compiler", Communications of the ACM 6(7), July 1963; Ana Lúcia de Moura and Roberto Ierusalimschy, "Revisiting Coroutines", ACM Transactions on Programming Languages and Systems 31(2), February 2009.  To be checked: in Exercise 2.10.20, that the version of Conway's problem that packs its output into lines is Tony Hoare's, in "Communicating Sequential Processes" (1978); and in Exercise 2.10.17, that the same-fringe problem has been used to argue for coroutines since the 1970s. -->

In the last chapter, your program could be stopped between any two steps, and much of the work went into protecting whatever it was in the middle of.  *Cooperative programming* begins with the opposite rule: control only changes hands where the program says so.  Such a program is made of parts that take turns, and each of them runs until it gives up its turn of its own accord, with nothing to lock, because nothing else can happen in between.  Whole operating systems were once built in this way, under the name of *cooperative multitasking*, and you can still find the idea in generators, event loops, and the `async` functions of newer languages.  There is no settled name for the paradigm that they have in common, so this book has given it one.

What makes it possible is a different kind of function.  When you call an ordinary one, it starts at the beginning, runs until it returns, and forgets everything it was doing---the next call starts all over again.  A *coroutine* is a function that can stop partway through, hand a value back to whoever resumed it, and carry on later from exactly where it left off, with all of its local variables as they were.  Melvin Conway described the first ones in 1963, in a paper on a COBOL compiler whose parts took turns with each other instead of running one after another, and they have come and gone from programming languages ever since, from Simula and Modula-2 to Lua, Python and Ruby.

Common Lisp doesn't have them.  The Standard has no way to suspend a function, no first-class continuations like Scheme's, and no promise that a tail call won't use up the stack.  In principle, none of this matters, since you already know everything needed to build coroutines yourself: closures that stand for the rest of a computation, macros that rewrite the code they're given, and threads that can wait for each other.  In practice, each of these gives you a slightly different kind of coroutine, with its own limits on where it can stop and what survives while it's stopped, and most of the work in implementing them correctly is in knowing those limits and refusing to cross them quietly.

The chapter's language is called Fermata, and like Counterpoint, it takes its name from music.  In written music, a *fermata* is the sign above a note or a rest that tells the performer to hold it for as long as they see fit, and then carry on.  A `yield`, inside of Fermata's `coroutine` form, does the same for a program: the pause is written down in advance, and whoever resumes the coroutine decides how long it lasts.  Fermata is compiled by a macro into the continuation-passing style of Exercise 1.10.13, and refuses, at macroexpansion time, any `yield` that couldn't be resumed safely.  We will use it to work up from a simple counter, through generators, pipelines, a scheduler, and the event loop of Exercise 2.9.14 without its callbacks, to coroutines that are mutually recursive in both senses of the term: those whose bodies delegate to each other, the way that mutually recursive functions call each other, and those that hand control back and forth as equals, neither of them ever returning to the other.  The second kind is the cat with buttered toast on its back from this chapter's epigraph---each half keeps the other from finishing, and the whole thing can spin forever without using any more of the stack than when it started.

This chapter contains:

* [What Is a Coroutine?](/book/2-10-01-what-is/)
* [A State Machine by Hand](/book/2-10-02-state-machine/)
* [The Rest of the Computation](/book/2-10-03-continuations/)
* [The Life of a Coroutine](/book/2-10-04-life/)
* [Fermata: A Language of Coroutines](/book/2-10-05-language/)
* [Compiling Sequences](/book/2-10-06-sequences/)
* [Compiling Branches and Loops](/book/2-10-07-branches-loops/)
* [The Trampoline](/book/2-10-08-trampoline/)
* [Checking Yields](/book/2-10-09-checking/)
* [Generators, Revisited](/book/2-10-10-generators/)
* [Producers and Consumers](/book/2-10-11-pipelines/)
* [Taking Turns](/book/2-10-12-scheduler/)
* [An Event Loop without Callbacks](/book/2-10-13-event-loop/)
* [Coroutines on Threads](/book/2-10-14-threads/)
* [What Survives a Yield](/book/2-10-15-survives/)
* [Delegation](/book/2-10-16-delegation/)
* [Two Trees in Step](/book/2-10-17-same-fringe/)
* [Mutual Recursion by Delegation: A Parser That Waits](/book/2-10-18-waiting-parser/)
* [Symmetric Coroutines](/book/2-10-19-symmetric/)
* [Mutually Recursive Coroutines](/book/2-10-20-mutual/)
* [What Coroutines Cost](/book/2-10-21-costs/)
* Extra Credit: [Channels between Coroutines](/book/2-10-22-channels/)
* Extra Credit: [Continuations with cl-cont](/book/2-10-23-cl-cont/)

<ul class="pager">
  <li class="previous"><a href="/book/2-09-21-stm/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-10-01-what-is/">Next &raquo;</a><li>
</ul>
