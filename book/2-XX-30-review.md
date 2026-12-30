<div class="alert alert-warning">Marked for the author's review (2026-12-24): Chapter 2.30 has been written as one file per exercise, starting at <code>2-30-00-review.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Term Project: Part Two in Review</li>
</ol>

## Chapter 2.30 --- Term Project

# Part Two in Review

> "The best things in life are beyond money; their price is agony and sweat and devotion... and the price demanded for the most precious of all things in life is life itself---ultimate cost for perfect value."
> <footer>Robert A. Heinlein, <em>Starship Troopers</em></footer>

<!-- To be verified by the author (2026-12-24): the existing epigraph, unchanged, and the names the project takes from Starship Troopers: the Rodger Young, Lieutenant Rasczak, Sergeant Jelal, Ace, Carmen, Shujumi, Johnnie Rico and Dizzy Flores, with the ranks and skills the project gives them, which are the project's own. -->

<!-- Outlined by Claude (2026-12-24), replacing the old HyperSpec review with a Term Project in Chapter 1.30's style, as the Writing Plan's note on this chapter (Decision 33) asks, and revising the old introduction; the author's review of the revised introduction is requested.  The old introduction's account of the HyperSpec becomes the project's last regular exercise, Making Peace with the HyperSpec, which keeps its challenge to read the HyperSpec through.  Left out of the revision: the HyperSpec's original design (a silver background, an aqua banner and its slogan), which couldn't be checked.  The old title, Detailed Review of Common Lisp, and the contents page's Detailed Syntax Review, become Part Two in Review.  The project uses only Part Two's regular chapters and its Midterm Project, as STYLE.md's rules for a Term Project say; it adopts the Datalog engine of Chapter 2.14, the probabilistic programming library of Chapter 2.18 and the cells of Chapter 2.12, from the files you wrote there.  Exercises 2.30.1 to 2.30.22 are regular; 2.30.23 and 2.30.24 are Extra Credit, and build only on this chapter. -->

Brutal though it may have been, you have reached the end of Part Two.  There is just one final challenge before you move on to the industry-themed practical challenges of Part Three, and it's the same challenge that ended Part One: a Term Project, which brings the whole Part together in one program.  Part Two has been a tour of paradigms---imperative, structured, pure functional, object-oriented, logic, constraint, probabilistic, reactive, agent-oriented, aspect-oriented and reflective programming, with concurrency, persistence and the metaobject protocol along the way---and Common Lisp's great strength is that you don't have to choose between them.  A real program uses whichever one suits each of its parts, and this one will use a dozen.

The project is a *watch bill* for a starship: the table that says who stands which watch, at which station, all day.  Mine is for the *Rodger Young*, and the troopers of Rasczak's Roughnecks, from this chapter's epigraph; yours can be any schedule of people, duties, rules and limits you like.  Like Chapter 1.30, it's built in three *Challenges*, each a stage of the project whose guidance tapers to a *capstone* that leaves the design and the code to you:

* **Challenge One: Modelling the Ship.**  A pure functional core, classes and types for the crew, a metaclass that keeps a log of every change, and persistence.
* **Challenge Two: Reasoning About Duty.**  Rules in Datalog, schedules by constraint programming, the odds of a repair, and series of watches without end.
* **Challenge Three: The Ship Underway.**  Crew members as agents in threads, a reactive status board, aspects, changes to a running program, and a language of standing orders, checked at macroexpansion time.

And then the last challenge of all, from the original version of this chapter: to make your peace with the Common Lisp HyperSpec, and even learn to love it.  *This* book has been your tutorial; the HyperSpec is the reference you'll use for the rest of your career as a Lisp Hacker, and the project's last regular exercise turns it on your own program.

This chapter will cover:

* Term Projects and Challenges, in Part Two
* Setting up a project from the start as Chapter 2.29 taught
* Pure functional data with FSet, CLOS classes, extended types, and a metaclass of your own
* Persistence with cl-store
* Logic programming with your Datalog engine from Chapter 2.14
* Constraint programming with Screamer
* Probabilistic estimates with your library from Chapter 2.18
* Series, unbounded
* Agents in threads, reactive cells, and aspects
* Interactive changes to a running program, and making it fast
* A language of standing orders, checked at macroexpansion time
* Packaging, tests, and a release
* Making your peace with the HyperSpec

## Exercise 2.30.1

**Term Projects in Part Two**

Your project, and how this Term Project works.

## Exercise 2.30.2

**Setting Up the Project**

A system in `~/common-lisp/`, and your earlier chapters' engines, adopted.

### Challenge One: Modelling the Ship

## Exercise 2.30.3

**Types for the Crew**

Ranks and qualifications as types.

## Exercise 2.30.4

**Slots That Keep a Log**

A metaclass that records every change.

## Exercise 2.30.5

**The Crew as Objects**

A CLOS class, and the crew mustered.

## Exercise 2.30.6

**A Pure Watch Bill**

Watch bills as immutable maps, with FSet.

## Exercise 2.30.7

**Saving the Ship**

The crew and a watch bill, stored and restored.

## Exercise 2.30.8

**Capstone: The Roster**

Who is qualified for each station.

### Challenge Two: Reasoning About Duty

## Exercise 2.30.9

**Rules in Datalog**

Who can stand which station, as logic.

## Exercise 2.30.10

**One Watch by Constraints**

Manning every station at once, with Screamer.

## Exercise 2.30.11

**The Odds of a Repair**

Estimates from your probabilistic programming library.

## Exercise 2.30.12

**Watches Without End**

An unbounded series of watches.

## Exercise 2.30.13

**Capstone: A Day's Watch Bill**

Every watch of a day, with rest and fatigue.

### Challenge Three: The Ship Underway

## Exercise 2.30.14

**The Crew as Agents**

Standing watch in threads.

## Exercise 2.30.15

**A Live Status Board**

Reactive cells for the bridge.

## Exercise 2.30.16

**Orders as Aspects**

Logging and checking every relief, without touching it.

## Exercise 2.30.17

**Changing a Running Ship**

Redefining code while threads run it.

## Exercise 2.30.18

**Making It Fast**

Measuring, then caching.

## Exercise 2.30.19

**Capstone: Standing Orders**

A language for the ship's rules, checked at macroexpansion time.

### Finishing the Project

## Exercise 2.30.20

**Packaging the Watch Bill**

Tests, a test script, and release checks.

## Exercise 2.30.21

**Making Peace with the HyperSpec**

Your program's Common Lisp, by the HyperSpec's own index.

## Exercise 2.30.22

**Running from a Fresh Image**

The whole project, from nothing.

## Extra Credit Exercise 2.30.23

**A Thousand Days**

Simulating many days at once, in parallel.

## Extra Credit Exercise 2.30.24

**Searching the Log**

Finding orders like a given one, with vectors.

<ul class="pager">
  <li class="previous"><a href="/book/2-29-18-distributions/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-00-00-overview/">Next &raquo;</a><li>
</ul>
