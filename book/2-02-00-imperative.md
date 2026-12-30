<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Imperative Programming</li>
</ol>

## Chapter 2.2

# Imperative Programming

> TODO(epigraph): <em>The Moon Is a Harsh Mistress</em>, TANSTAAFL.
> <footer>Robert A. Heinlein, <em>The Moon Is a Harsh Mistress</em></footer>

<!-- To be verified by the author (2026-12-24): the epigraph's wording, and the names taken from the book (Mannie, Mike, Wyoh and Prof), have not been checked against it. -->

An imperative program is a list of orders.  Do this, then do that, then change this value, and if it's still too small, go back and do it again.  It's the oldest way to program, because it's how the machine itself works, as you saw when you built a small computer in Chapter 1.25, and it's still the frame that most programmers think in first.

Common Lisp is often described as a functional language, which it isn't.  It has everything an imperative program needs: assignment to variables and to any place that `setf` understands, destructive operations that change data where it lives, global variables with dynamic binding, and even `tagbody` and `go`, which jump to a label as directly as the `GOTO` of the first high-level languages.  Most Lisp code keeps these tools wrapped up inside `loop`, `do` and `dolist`, which are built from them, but you can use them directly whenever a problem is best stated as a sequence of commands.

This chapter goes through the imperative frame from the bottom up: state and how to change it, the order things happen in, and jumps.  Then it puts them to work in the way Part Two puts every paradigm to work, with a language of your own: a tiny BASIC, written as Lisp forms, that compiles into `tagbody` and `go`, and refuses programs that jump to lines that don't exist.  The free lunch in the epigraph is the reminder that runs through the chapter: every change of state is fast and direct, and every one of them is something you have to keep in mind while you read the code.

This chapter contains:

* [Commands and State](/book/2-02-01-commands/)
* [Places](/book/2-02-02-places/)
* [Swapping and Shifting](/book/2-02-03-swapping/)
* [Destructive Operations](/book/2-02-04-destructive/)
* [The Order of Evaluation](/book/2-02-05-order/)
* [TAGBODY](/book/2-02-06-tagbody/)
* [GO](/book/2-02-07-go/)
* [Loops from TAGBODY](/book/2-02-08-loops/)
* [State Machines](/book/2-02-09-state-machines/)
* [PROG and PROG\*](/book/2-02-10-prog/)
* [PROGN, PROG1 and PROG2](/book/2-02-11-progn/)
* [PROGV](/book/2-02-12-progv/)
* [Global State](/book/2-02-13-global/)
* [A Tiny BASIC](/book/2-02-14-tiny-basic/)
* [Compiling BASIC into TAGBODY](/book/2-02-15-compiling/)
* [GOSUB and RETURN](/book/2-02-16-gosub/)
* [Checking a Program before It Runs](/book/2-02-17-checking/)
* [Running Mike's Programs](/book/2-02-18-running/)
* [What Imperative Code Costs](/book/2-02-19-costs/)
* Extra Credit: [An Interpreter for the Same BASIC](/book/2-02-20-interpreter/)
* Extra Credit: [Jump Tables](/book/2-02-21-jump-tables/)

<ul class="pager">
  <li class="previous"><a href="/book/2-01-28-reader/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-02-01-commands/">Next &raquo;</a><li>
</ul>
