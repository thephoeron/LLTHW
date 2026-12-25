<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Data-Parallel Lisps</li>
</ol>

## Chapter 2.19

# Data-Parallel Lisps

> "There ain't no such thing as a free lunch."
> <footer>Robert A. Heinlein, <em>The Moon Is a Harsh Mistress</em></footer>

<!-- To be verified by the author (2026-12-24): the epigraph, quoted from memory, and the names taken from the book (Mike, Mannie, Wyoh, Prof, and Luna's catapult), have not been checked against it. -->

<!-- Outlined by Claude (2026-12-24), replacing the revision note.  The old outline had the reader run *Lisp through STARSIM.  STARSIM's F20 source is on GitHub (LdBeth/star-lisp, ported for ASDF and Clozure CL, described there as public domain, by J. P. Massar, with Thinking Machines' 1990 copyright notices in the files); running it in the workspace was blocked pending the author's approval, so this draft builds its own small simulator with *Lisp's names and conventions, checked against STARSIM's Getting Started guide, and describes STARSIM in Exercise 2.19.12.  If STARSIM runs on SBCL once approved, Exercise 2.19.12 should run its examples instead.  Exercises 2.19.1 to 2.19.18 are regular; 2.19.19 and 2.19.20 are Extra Credit, and build only on this chapter. -->

Chapter 2.9 made a program do several things at once, each in its own thread, with locks and messages to keep them from colliding.  *Data parallelism* is a different idea: one operation, done to every element of a large collection at the same time, by as many processors as there are elements.  There's only one thread of control; the parallelism is in the data.  "Add one to every cell" is a single step, whether there are eight cells or sixty-five thousand.

The idea's Lisp history runs through the Connection Machine, built by Thinking Machines in the 1980s with up to 65,536 tiny processors, and its languages: *Lisp, Common Lisp with *parallel variables*, values that have one element in every processor; and Connection Machine Lisp, described by Guy Steele and Danny Hillis in 1986, whose *xappings* generalize arrays and whose α and β operators apply functions across them and reduce them.  STARSIM, Thinking Machines' *Lisp simulator, is preserved in the CMU AI Repository.

This chapter builds a small *Lisp of its own, on the vectors of Chapter 2.18: a simulated machine whose parallel variables are vectors with one element per processor, elementwise operations, contexts that select which processors act, reductions, scans, grid and router communication, and xappings.  The chapter's language is a `parallel` form that compiles an elementwise expression over parallel variables into a single pass, checking at macroexpansion time that every operator is one that works elementwise and every variable is declared.

This chapter contains:

* [Data-Parallel Programming](/book/2-19-01-data-parallel/)
* [A Simulated Machine](/book/2-19-02-machine/)
* [Parallel Values](/book/2-19-03-parallel-values/)
* [Elementwise Operations](/book/2-19-04-elementwise/)
* [Contexts](/book/2-19-05-contexts/)
* [Assignment](/book/2-19-06-assignment/)
* [Reductions](/book/2-19-07-reductions/)
* [Scans](/book/2-19-08-scans/)
* [Neighbours](/book/2-19-09-neighbours/)
* [Communication](/book/2-19-10-communication/)
* [Life on a Grid](/book/2-19-11-life/)
* [\*Lisp and STARSIM](/book/2-19-12-starlisp/)
* [Xappings](/book/2-19-13-xappings/)
* [Alpha and Beta](/book/2-19-14-alpha-beta/)
* [A Language of Parallel Expressions](/book/2-19-15-language/)
* [Checking Parallel Expressions](/book/2-19-16-checking/)
* [Sorting in Parallel](/book/2-19-17-sorting/)
* [What Parallelism Costs](/book/2-19-18-costs/)
* Extra Credit: [Segmented Scans](/book/2-19-19-segmented/)
* Extra Credit: [Real Parallelism](/book/2-19-20-real/)

<ul class="pager">
  <li class="previous"><a href="/book/2-18-20-tail-calls/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-19-01-data-parallel/">Next &raquo;</a><li>
</ul>
