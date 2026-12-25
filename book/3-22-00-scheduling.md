<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">Scheduling: Lisp in Space</li>
</ol>

## Chapter 3.22

# Scheduling: Lisp in Space

> "Everything ought to be turned upside down occasionally; it lets in air and light."
> <footer>Robert A. Heinlein, <em>The Star Beast</em></footer>

<!-- Outline revised on 2026-12-05 (STYLE.md, Section 9). Scope: scheduling, as distinct from planning, which is Chapter 3.21; the Case Study stays on NASA projects (decided by the Phoeron). It builds on Chapters 3.17 (State-Space Search), 3.18 (Pathfinding), 3.19 (Logic Programming) and 3.21 (Planning). The Project may schedule the rover activities from Chapter 3.21, but doesn't have to. -->

<!-- Epigraph to verify against the book: the wording is taken from the Goodreads quotations page for The Star Beast, not from the book, and the chapter and speaker have not been checked. It replaces the earlier Double Star epigraph, chosen before the rescoping. Code examples take their names from The Star Beast (STYLE.md, Section 4), for example Lummox, John Thomas Stuart and Mr. Kiku; the names are confirmed against the book when the chapter is drafted. -->

A plan says what to do.  A schedule says when.  Once you know which activities have to happen, you still have to fit them into time: this one can't start until that one finishes, these two can't use the camera at once, nothing at all can happen while the battery is low, and the most important work has to get done even when there isn't room for everything.  Scheduling is constraint satisfaction with a clock in it, and it's one of the places where symbolic AI has earned its keep for decades.

It has earned it in space more than anywhere.  The Hubble Space Telescope's observations have been scheduled with AI tools since shortly after it was launched, and in 1999 a Lisp program on Deep Space 1 planned and scheduled the spacecraft's own activities, millions of kilometres from anyone who could help.  You met that program in Chapter 3.17, where a race condition deadlocked it; this chapter looks at the work it was there to do.

In this chapter you'll write a constraint-based scheduler.  It will fit activities into time under precedence, time-window and resource constraints, drop the least important work when there isn't room, explain why it put each activity where it did, and repair its schedule when the world changes, without starting again from nothing.  And because that's how the Remote Agent's team fixed their program, you'll connect to the scheduler while it's running and change it from a REPL.

This chapter contains:

* Case Study 3.22.1: Lisp in Space
* Project 3.22.2: A Constraint-Based Scheduler
* Example Implementation 3.22.3
* Extra Credit Project 3.22.4: Long-Range Observatory Scheduling

<!-- Implementation alert box to add when drafting (STYLE.md, Section 9): the commercial variant uses LispWorks Enterprise 8.1 with KnowledgeWorks, with transcripts from LispWorks; the open-source variant uses SBCL. -->

## Case Study 3.22.1

**Lisp in Space**

* The problem: deciding when activities run, under precedence constraints, time windows, shared resources and priorities, when there are more requests than time; building schedules quickly, explaining them to the people who must trust them, and repairing them when something changes.
* The Remote Agent on Deep Space 1 (1999): given high-level goals, it generated and executed plans on board, under the eye of its fault diagnosis and recovery component (Chapter 3.19).  It was written entirely in Common Lisp; an attempt to port its planner to C++ was abandoned after a year (Garret, *Lisping at JPL*, 2002).  It ran on a custom port of Harlequin's Common Lisp, the implementation that became LispWorks, as a process under VxWorks with a hard real-time garbage collector (to be confirmed against "Preparing Lisp for Flight" in the DS1 technology validation report).  How its planner/scheduler represented time, with temporal constraint networks, is checked against the papers when drafting.
* SPIKE (Space Telescope Science Institute, from 1987): an activity-based scheduler for the Hubble Space Telescope that uses AI techniques for representing constraints and for scheduling search, in operational use since shortly after Hubble's launch in April 1990, on timescales from years down to minutes.  CASL, a rule-based meta-scheduler, was added so that planning scientists could change its behaviour without asking for code changes.  Franz lists SPIKE among its customer applications; its implementation language, and whether SPIKE also schedules the James Webb Space Telescope, are checked when drafting.
* Constraint-based scheduling today: constraint programming solvers with interval variables and cumulative resources.
* Open source, in Lisp: **Screamer** (MIT), from Chapter 3.19.  Third-party, used only to validate the Project's results: **Google OR-Tools** with its CP-SAT solver (Apache 2.0).
* Commercial, in Lisp: **KnowledgeWorks** (part of LispWorks Enterprise; licensed per user).  Third-party, mentioned as the commercial standard for industrial scheduling: **IBM ILOG CP Optimizer** (part of IBM ILOG CPLEX Optimization Studio).

## Project 3.22.2

**A Constraint-Based Scheduler**

### Requirements

* Models activities with durations, earliest starts and deadlines, precedence constraints, priorities, and the resources each one uses: unary resources such as an instrument, and cumulative resources such as power
* Checks time constraints with a simple temporal network, and reports the constraints that make a problem inconsistent
* Builds a schedule by constraint propagation and search
* Drops the lowest-priority activities when not everything fits
* Explains why each activity starts when it does, and why each dropped activity didn't fit
* Repairs a schedule when an activity, a resource or a deadline changes, moving as little as possible
* Can be inspected and changed while it runs, from a REPL connected to the running image
* Agrees with OR-Tools CP-SAT on a set of sample problems
* Comes in two variants at the same level: one built on Screamer, and one built on KnowledgeWorks
* Optionally reads its activities from the planner in Chapter 3.21

### Tools

* Open-source variant: SBCL with Quicklisp, ocicl or Ultralisp, and **Screamer** (MIT); SLIME and Swank, as set up in Exercise 1.1.10, for the remote REPL
* Commercial variant: **LispWorks Enterprise 8.1** with **KnowledgeWorks**, with transcripts from LispWorks; LispWorks's own facilities for connecting to a running image are checked when drafting
* The priority queue from Chapter 3.17
* For validation only: **Google OR-Tools** (Apache 2.0)

### Building It

#### Stage 1: Activities, Resources and Constraints

* Activities, unary and cumulative resources, time windows, precedence and priorities, as CLOS objects or KnowledgeWorks objects (pointing back to Chapter 2.5 and Chapter 3.19)
* Example problems: an observatory's night, a spacecraft's day, and, optionally, the rover activities from Chapter 3.21

#### Stage 2: Time as a Graph

* Simple temporal networks: time points, and distance constraints between them
* Consistency as the absence of negative cycles, found with Bellman–Ford or Floyd–Warshall, which, unlike the Dijkstra of Chapter 3.18, handle negative edge weights (Dechter, Meiri and Pearl, 1991; checked when drafting)
* Earliest and latest start times, and slack

#### Stage 3: Constraint Propagation

* Narrowing start times from time windows and precedence constraints
* Reasoning about unary resources: if two activities can't overlap, one must come first
* Propagation with Screamer constraint variables, and with forward-chaining rules in KnowledgeWorks

#### Stage 4: Search and Priorities

* Choosing which activity to place next and where: most-constrained first, and other heuristics
* Backtracking when propagation finds a dead end (pointing back to Chapters 3.17 and 3.19)
* Oversubscription: dropping the least valuable activities first

#### Stage 5: Explaining the Schedule

* Recording why each bound was narrowed, and turning those records into explanations
* Conflicts: the smallest sets of constraints that can't all hold
* Truth maintenance in KnowledgeWorks, as in Chapter 3.19, against explicit justification records in the Screamer variant

#### Stage 6: Rescheduling

* Repairing a schedule after a change, instead of solving again from scratch
* Minimal perturbation: keeping as much of the old schedule as possible, and why operators care

#### Stage 7: Changing a Running Scheduler

* Running the scheduler as a long-lived process and connecting to it with a remote REPL (SLIME and Swank, from Exercise 1.1.10)
* Using the condition system and restarts to recover from an error without stopping the process (pointing back to Chapter 1.19)
* Redefining a function in the running image to fix a bug, and what discipline that demands in a system people depend on

#### Stage 8: Checking Your Work

* Solving the same problems with OR-Tools CP-SAT and comparing the results
* Testing schedules automatically against every constraint

## Example Implementation 3.22.3

*To be written with the chapter.*

## Extra Credit Project 3.22.4

**Long-Range Observatory Scheduling**

* Scheduling a year of observations instead of a day: visibility windows, preferences as well as hard constraints, and an objective to maximize
* Suitability functions over time, in the style SPIKE used for Hubble (checked against Johnston's papers when drafting)
* Rule-based meta-scheduling, after SPIKE's CASL, in KnowledgeWorks or as plain Lisp rules

<ul class="pager">
  <li class="previous"><a href="/book/3-21-00-planning/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-23-00-ai/">Next &raquo;</a><li>
</ul>
