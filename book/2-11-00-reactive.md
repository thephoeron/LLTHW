<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Reactive Programming</li>
</ol>

## Chapter 2.11

# Reactive Programming

> "Climate is what we expect, weather is what we get."
> <footer>Robert A. Heinlein, <em>Time Enough for Love</em></footer>

<!-- To be verified by the author (2026-12-24): the epigraph, quoted from memory from Lazarus Long's notebooks, and the names taken from the book (Lazarus Long, Ira Weatheral, Minerva, Hamadryad, and the ship Dora), have not been checked against it. -->

<!-- Outlined by Claude (2026-12-24), replacing the revision note.  Libraries checked on 2026-12-24: Cells, by Kenny Tilton, is in the 2026-11-29 Quicklisp dist (release 2023-06-18, last commit February 2023) and loads on SBCL 2.6.11; it is used in one regular exercise.  Exercises 2.11.1 to 2.11.19 are regular; 2.11.20 and 2.11.21 are Extra Credit, and build only on this chapter. -->

A spreadsheet is the most widely used programming language in the world, and most of the people who use it don't think of it as one.  You type a number into one cell and a formula into another, and when the number changes, the formula's value changes with it, without anyone running anything.  That's *reactive programming*: a program described as relations between values, which keeps those relations true as the values change, instead of a series of steps that compute an answer once.

Lazarus Long's ship, the *Dora*, has readings that change all the time: fuel, air, the number of people aboard, and her speed.  The questions worth asking about them, such as how many days the air will last, depend on several readings at once, and should be answered again whenever any of them changes.  This chapter builds the machinery for that from the bottom: observers, cells, formulas that track what they read, and streams of events, from Chapter 2.8's series and Chapter 2.9's threads.  Then it looks at Cells, the Common Lisp library that has done this since 1996.

The chapter's language is a `sheet`, a group of named cells, some given values and some given formulas, in the spirit of a spreadsheet.  The macro works out which cells each formula reads, and refuses, at macroexpansion time, a cell defined twice, formulas that read each other in a circle, and a body that sets a formula's value.

This chapter contains:

* [Reactive Programming](/book/2-11-01-reactive/)
* [Asking Again](/book/2-11-02-asking-again/)
* [Observers](/book/2-11-03-observers/)
* [Cells](/book/2-11-04-cells/)
* [Formula Cells](/book/2-11-05-formulas/)
* [Tracking Dependencies](/book/2-11-06-tracking/)
* [Glitches](/book/2-11-07-glitches/)
* [Eager and Lazy](/book/2-11-08-eager-lazy/)
* [Observers on Cells](/book/2-11-09-cell-observers/)
* [Event Streams](/book/2-11-10-event-streams/)
* [Pull and Push](/book/2-11-11-pull-push/)
* [Events from Another Thread](/book/2-11-12-thread-events/)
* [Functional Reactive Programming](/book/2-11-13-frp/)
* [Cells, the Library](/book/2-11-14-cells-library/)
* [A Language of Sheets](/book/2-11-15-sheet-language/)
* [Compiling Sheets](/book/2-11-16-compiling-sheets/)
* [Checking Sheets](/book/2-11-17-checking-sheets/)
* [The Dora's Dashboard](/book/2-11-18-dashboard/)
* [What Reactivity Costs](/book/2-11-19-costs/)
* Extra Credit: [Weak Observers](/book/2-11-20-weak-observers/)
* Extra Credit: [Debouncing and Throttling](/book/2-11-21-debounce/)

<ul class="pager">
  <li class="previous"><a href="/book/2-10-21-rolling-back/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-11-01-reactive/">Next &raquo;</a><li>
</ul>
