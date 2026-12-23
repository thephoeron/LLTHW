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

<!-- To be verified by the author (2026-12-23): this epigraph's wording, and the names taken from the book (Rod, Jack, Jimmy, and the stobor), have not been checked against it. -->

No matter what you do, things will eventually go wrong in any program you write.  You may have overlooked a bug, passed a function an object of the wrong data type, overestimated the ability of your users to follow instructions, incorrectly gauged the needs of your users, or, most commonly, kept working when you were burned out, and really messed up your code.  It happens to everyone.

Thankfully, Lisp has a mature and comprehensive error-handling system called Conditions, so that your users can have a seamless experience.  You've met parts of it already: the debugger and its restarts in Exercises 1.3.3 and 1.3.4, `warn` and `error` in Exercise 1.3.5, and `handler-case` in Exercise 1.3.16.  What sets it apart is that it keeps three questions separate.  What went wrong?  What are the ways to carry on?  And which of them should we take?  In most languages, by the time you get to handle an error, the work you were doing is already lost.  In Lisp, your program can stop right where the problem is, ask for help from the code that called it, or from you, and then pick up where it left off.

A good error-handling system won't make your programs reliable all by itself, though.  For that, you need a discipline, and the one I'd recommend is *Robust Programming*, as taught by Matt Bishop at the University of California, Davis.  It has four principles---*paranoia*, *stupidity*, *dangerous implements*, and *can't happen*---and together they come down to never taking it for granted that things will go the way you planned.  Bishop's own [introduction to it](https://nob.cs.ucdavis.edu/bishop/secprog/robust.html) works through a small library in C, but it's a natural and rigorous discipline in any language, and in Common Lisp, it puts every tool you have to good use: conditions and restarts, of course, but also types, packages, closures, and macros.  You've been practising parts of it since the beginning of this book.  Keep the four principles in mind as you work through the chapter, and in Exercise 1.19.16, you'll see all of them in a single function.

You'll start with conditions themselves, and the ways to signal them.  Then you'll learn to handle them, first by leaving, and then without leaving.  After that, you'll choose and write restarts, and put all the pieces together, before you define conditions of your own.  The Extra Credit exercise takes the magic out of the whole thing, by having you write a small condition system yourself.

This chapter contains:

* [Conditions and Errors](/book/1-19-01-conditions-errors/)
* [SIGNAL, WARN, ERROR, and CERROR](/book/1-19-02-signalling/)
* [ASSERT](/book/1-19-03-assert/)
* [ASSERT with Places, and CHECK-TYPE](/book/1-19-04-assert-places/)
* [HANDLER-CASE, Revisited](/book/1-19-05-handler-case/)
* [What to Catch, and What to Let Go](/book/1-19-06-what-to-catch/)
* [Asking a Condition What Happened](/book/1-19-07-asking-conditions/)
* [UNWIND-PROTECT](/book/1-19-08-unwind-protect/)
* [HANDLER-BIND](/book/1-19-09-handler-bind/)
* [Watching without Handling](/book/1-19-10-watching/)
* [Choosing a Restart from Code](/book/1-19-11-choosing-restarts/)
* [Offering Restarts of Your Own](/book/1-19-12-own-restarts/)
* [Three Jobs, Three Places](/book/1-19-13-three-jobs/)
* [Defining Your Own Conditions](/book/1-19-14-define-condition/)
* [Families of Conditions](/book/1-19-15-condition-families/)
* [Error, Condition, or Return Value?](/book/1-19-16-error-or-value/)
* Extra Credit: [Writing Your Own HANDLER-BIND](/book/1-19-17-your-own/)

<ul class="pager">
  <li class="previous"><a href="/book/1-18-28-advanced-pretty-printing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-19-01-conditions-errors/">Next &raquo;</a><li>
</ul>
