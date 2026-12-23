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

<!-- To be verified by the author (2026-12-23): this epigraph's wording, and the few names and things taken from the book (Oscar, Star, and the search for the Egg), have not been checked against it. -->

No matter what you do, how hard you try, your code will eventually break.  You, or someone else maintaining your code, will make a mistake, or overlook that one use-case that brings your whole program down.  It happens.  Software is fragile by nature, and programmers *are* only human.  So remember this: the debugger is your friend.  It's only there to help you.

You've seen the interactive debugger enough times by now to have a general idea how it works, but Lisp has a lot more tools to help you debug as you go; you've already seen how to write and handle Conditions in Chapter 1.19---but that's just a small piece of a much bigger puzzle.

The chapter has two halves.  The first is about finding out what went wrong.  You'll start with a method, because without one, even the best tools only help you to get lost faster.  Then you'll get to know the debugger properly, fix a program without stopping it, and try each of the other tools that come with every Lisp: `trace`, `break`, `*break-on-signals*`, `step` and `time`.  The second half is about making sure that it never goes wrong in the same way again.  You'll write a tiny test runner of your own, move on to a real test framework, and finish by testing the game that you wrote in Chapter 1.15.

Both halves belong to the discipline of *Robust Programming*, which you met in the last chapter.  A robust program is easy to debug, because it notices its own mistakes early, close to where they were made, and says clearly what they are.  And the only way to find out whether your program really is robust is to be unkind to it: hand it nonsense, use it wrongly, and make the things happen that never should.  That's what tests are for.  Matt Bishop's four principles will help you to think of them, in Exercises 1.20.11 and 1.20.13.

If you'd like to go further than one chapter can, Andreas Zeller's *Why Programs Fail* and [*The Debugging Book*](https://www.debuggingbook.org/) are the best places I know of to start.  They treat debugging as a science, and the Extra Credit exercises give you a taste of where that leads, in Common Lisp.

This chapter contains:

* [How to Find a Bug](/book/1-20-01-finding-bugs/)
* [Looking Around in the Debugger](/book/1-20-02-debugger-frames/)
* [The Control Stack and the Backtrace](/book/1-20-03-control-stack/)
* [Asking the Compiler for Better Clues](/book/1-20-04-debug-quality/)
* [Fix It and Carry On](/book/1-20-05-fix-and-carry-on/)
* [TRACE, Revisited](/book/1-20-06-trace/)
* [BREAK, and Printing in the Right Places](/book/1-20-07-break/)
* [\*BREAK-ON-SIGNALS\*](/book/1-20-08-break-on-signals/)
* [STEP](/book/1-20-09-step/)
* [TIME](/book/1-20-10-time/)
* [Writing Your Own Tests](/book/1-20-11-own-tests/)
* [Your First FiveAM Tests](/book/1-20-12-fiveam/)
* [Checking for Errors](/book/1-20-13-checking-errors/)
* [Regression Tests](/book/1-20-14-regression/)
* [Code That's Easy to Test](/book/1-20-15-easy-to-test/)
* [A Test System](/book/1-20-16-test-system/)
* Extra Credit: [Testing with Random Data](/book/1-20-17-random-data/)
* Extra Credit: [Scientific Debugging with cl-falsify](/book/1-20-18-falsify/)
* Extra Credit: [LDB, SBCL's Low-Level Debugger](/book/1-20-19-ldb/)
* Extra Credit: [Interactive Debugging in Emacs and SLIME](/book/1-20-20-slime-debugging/)

<ul class="pager">
  <li class="previous"><a href="/book/1-19-17-your-own/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-20-01-finding-bugs/">Next &raquo;</a><li>
</ul>
