<div class="alert alert-warning">Marked for the author's review (2026-12-24): Chapter 2.12 has been written as one file per exercise, starting at <code>2-12-00-reactive.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Reactive Programming</li>
</ol>

## Chapter 2.12

# Reactive Programming

> "Climate is what we expect, weather is what we get."
> <footer>Robert A. Heinlein, <em>Time Enough for Love</em></footer>

<!-- To be verified by the author (2026-12-24): the epigraph, quoted from memory from Lazarus Long's notebooks, and the names taken from the book (Lazarus Long, Ira Weatheral, Minerva, Hamadryad, and the ship Dora), have not been checked against it. -->

<!-- Outlined by Claude (2026-12-24), replacing the revision note.  Libraries checked on 2026-12-24: Cells, by Kenny Tilton, is in the 2026-11-29 Quicklisp dist (release 2023-06-18, last commit February 2023) and loads on SBCL 2.6.11; it is used in one regular exercise.  Exercises 2.12.1 to 2.12.19 are regular; 2.12.20 and 2.12.21 are Extra Credit, and build only on this chapter. -->

A spreadsheet is the most widely used programming language in the world, and most of the people who use it don't think of it as one.  You type a number into one cell and a formula into another, and when the number changes, the formula's value changes with it, without anyone running anything.  That's *reactive programming*: a program described as relations between values, which keeps those relations true as the values change, instead of a series of steps that compute an answer once.

Lazarus Long's ship, the *Dora*, has readings that change all the time: fuel, air, the number of people aboard, and her speed.  The questions worth asking about them, such as how many days the air will last, depend on several readings at once, and should be answered again whenever any of them changes.  This chapter builds the machinery for that from the bottom: observers, cells, formulas that track what they read, and streams of events, from Chapter 2.8's series and Chapter 2.9's threads.  Then it looks at Cells, the Common Lisp library that has done this since 1996.

The chapter's language is a `sheet`, a group of named cells, some given values and some given formulas, in the spirit of a spreadsheet.  The macro works out which cells each formula reads, and refuses, at macroexpansion time, a cell defined twice, formulas that read each other in a circle, and a body that sets a formula's value.

This chapter will cover:

* Values that change over time, and programs that respond to them, as a paradigm
* Observers and callbacks, and their problems
* Dataflow between cells, as in a spreadsheet, with dependencies tracked automatically
* Glitches, and updating cells in the right order
* Event streams, building on Series (Chapter 2.8) and concurrency (Chapter 2.9)
* Functional reactive programming: behaviours and events
* Cells, Kenny Tilton's dataflow library
* A small DSL for describing reactions, with checks at macroexpansion time

## Exercise 2.12.1

**Reactive Programming**

The paradigm: relations kept true as values change, compared with computing an answer once.

## Exercise 2.12.2

**Asking Again**

Recomputing on demand, and what it costs when the question is asked often and the answers rarely change.

## Exercise 2.12.3

**Observers**

Telling interested code when a value changes, with callbacks, and the tangles that follow.

## Exercise 2.12.4

**Cells**

A cell holds a value and knows which cells depend on it.

## Exercise 2.12.5

**Formula Cells**

A cell whose value is a formula over other cells, recomputed when they change.

## Exercise 2.12.6

**Tracking Dependencies**

Finding the cells a formula reads by watching it read them, with a special variable.

## Exercise 2.12.7

**Glitches**

A formula that reads two cells that depend on the same one, seeing one new value and one old, and updating in order to prevent it.

## Exercise 2.12.8

**Eager and Lazy**

Recomputing formulas when their inputs change, or when their values are next asked for.

## Exercise 2.12.9

**Observers on Cells**

Side effects at the edges: running code when a cell's value changes.

## Exercise 2.12.10

**Event Streams**

Values that arrive one at a time, and mapping, filtering and merging them as they come.

## Exercise 2.12.11

**Pull and Push**

Series from Chapter 2.8 pull their values; event streams push them.  The same pipeline both ways.

## Exercise 2.12.12

**Events from Another Thread**

Readings that arrive from a thread of their own, through a queue from Chapter 2.9.

## Exercise 2.12.13

**Functional Reactive Programming**

Behaviours, which have a value at every moment, and events, which happen at moments, combined with pure functions.

## Exercise 2.12.14

**Cells, the Library**

Kenny Tilton's Cells: models, input cells, formula cells and observers.

## Exercise 2.12.15

**A Language of Sheets**

The `sheet` form: named cells, with values and formulas, in one place.

## Exercise 2.12.16

**Compiling Sheets**

Expanding a sheet into cells and formulas that read them by name.

## Exercise 2.12.17

**Checking Sheets**

Refusing cells defined twice, circles of formulas, and setting a formula's value, at macroexpansion time.

## Exercise 2.12.18

**The Dora's Dashboard**

A sheet of the ship's readings, fed by a thread of instruments, with alarms as observers.

## Exercise 2.12.19

**What Reactivity Costs**

Hidden control flow, observers that keep objects alive, and order that's hard to see.

## Extra Credit Exercise 2.12.20

**Weak Observers**

Observers that don't keep their cells alive, with weak pointers from `trivial-garbage`.

## Extra Credit Exercise 2.12.21

**Debouncing and Throttling**

Event streams that pass on only the last event of a burst, or at most one event in a period.

<ul class="pager">
  <li class="previous"><a href="/book/2-11-21-rolling-back/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-XX-13-data-persistence/">Next &raquo;</a><li>
</ul>
