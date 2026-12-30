<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">State-Space Search: Finding the Bug Testing Missed</li>
</ol>

## Chapter 3.16

# State-Space Search: Finding the Bug Testing Missed

> TODO(epigraph): <em>The Puppet Masters</em>, Ch. 1, p. 7, "There is one thing no head of a country".
> <footer>Robert A. Heinlein, <em>The Puppet Masters</em></footer>

<!-- Outline written on 2026-12-05 (STYLE.md, Section 9). Scope: state-space search only. Information retrieval is Chapter 3.12. Chapters 3.17 (Pathfinding), 3.18 (Logic Programming), 3.19 (Theorem Proving), 3.20 (Planning) and 3.21 (Scheduling) build on this chapter. -->

<!-- Epigraph to verify: wording and source (Time Enough for Love, the Notebooks of Lazarus Long) are from memory and have not been checked against the book. Code examples take their names from Time Enough for Love (STYLE.md, Section 4); the names are confirmed against the book when the chapter is drafted. -->

A lot of problems turn out to be the same problem in disguise.  Solving a puzzle, finding a route, proving a goal, choosing a plan, and hunting for the one sequence of events that makes a program fall over: each one starts somewhere, has a set of moves it can make from wherever it is, and is looking for somewhere in particular.  Write down the starting point, the moves, and what you're looking for, and you have a *state space*.  Searching it is one of the oldest ideas in symbolic AI, and the next four chapters are built on top of it.

The word "search" means something else entirely in Chapter 3.12.  A search engine looks things up in an index of documents it already has.  State-space search builds its world as it goes, one move at a time, and the world is usually far too big to build in full.  The two share a word and nothing else, so keep them apart in your head.

In this chapter you'll write a small model checker: a program that explores every state a model of concurrent processes can reach, and reports the deadlocks and broken invariants it finds, along with the exact sequence of steps that leads to each one.  Along the way you'll write depth-first, breadth-first, iterative-deepening, best-first and A\* search, and see for yourself why the order you explore things in matters so much.  Then you'll point it at a simplified model of a real bug: the race condition that deadlocked a Lisp program on a spacecraft 96 million kilometres from Earth.

This chapter contains:

* Case Study 3.16.1: Finding the Bug Testing Missed
* Project 3.16.2: An Explicit-State Model Checker
* Example Implementation 3.16.3
* Extra Credit Project 3.16.4: Searching in Bounded Memory

## Case Study 3.16.1

**Finding the Bug Testing Missed**

* The problem: concurrent and distributed software fails under rare interleavings of events that testing almost never reaches.  Explicit-state model checking searches every reachable state of a model of the system, so it finds those interleavings systematically instead of by luck.
* The Remote Agent: in 1997, NASA Ames modelled part of the Remote Agent's executive, a Lisp program, and checked it with SPIN.  That effort found five concurrency errors that, by the developers' account, testing would not have found.  In May 1999 a deadlock in a sibling subsystem halted the Remote Agent Experiment on Deep Space 1.  It turned out to be isomorphic to one of the 1997 errors, and it hadn't shown up in more than 300 hours of system-level testing (Havelund et al., *Formal Analysis of the Remote Agent Before and After Flight*).  Chapter 3.21 returns to the Remote Agent and its planner/scheduler.
* Industry practice: Amazon Web Services engineers have used TLA+ and its explicit-state model checker, TLC, on critical systems since 2011 (Newcombe et al., *How Amazon Web Services Uses Formal Methods*, CACM, 2015).
* Heuristic search in verification: directed model checking replaces blind depth-first search with A\* and other heuristic algorithms, to find errors faster and produce shorter, more readable counterexamples (Edelkamp, Lluch-Lafuente and Leue, HSF-SPIN, 2001).
* Open source: **SPIN** (BSD 3-Clause since version 6.4.5); **TLA+ tools**, including TLC (MIT).  Java PathFinder, NASA's model checker for Java, is mentioned with the Remote Agent story (licence to be checked when drafting).
* Commercial: hardware formal verification suites that explore the reachable states of chip designs: **Cadence Jasper**, **Synopsys VC Formal** and **Siemens Questa Formal** (each licensed by its vendor).
* The same algorithms elsewhere, briefly: puzzles such as the 15-puzzle, route finding (Chapter 3.17), logic programming (Chapter 3.18), theorem proving (Chapter 3.19), and planning (Chapter 3.20).

## Project 3.16.2

**An Explicit-State Model Checker**

### Requirements

* Reads a model of concurrent processes, written in a small Lisp modelling language: shared variables, processes, and guarded atomic actions
* Explores every reachable state of the model, or stops at the first error if asked to
* Detects deadlocks and violations of invariants written as Lisp predicates
* Prints a counterexample for each error: the sequence of actions from the initial state to the error state
* Searches depth-first, breadth-first, by iterative deepening, best-first and by A\*, chosen by a keyword argument
* Reports, for each search, the number of states stored and expanded, the time taken, and the length of the counterexample
* Finds a shortest counterexample with breadth-first search, and with A\* under an admissible heuristic
* Finds the deadlock in a simplified model of the Remote Agent bug, and proves the fixed model free of deadlock by exhausting its state space

### Tools

* SBCL with Quicklisp, ocicl or Ultralisp.  The project is portable Common Lisp and runs unchanged on LispWorks; no implementation-specific features are needed.
* Open source: **damn-fast-priority-queue** (MIT), for the priority queue in best-first and A\* search, or the reader's own binary heap (see Stage 5)
* Optional, for comparison: **SPIN** (BSD 3-Clause), to check the same Remote Agent model written in Promela and compare its counterexample with yours

### Building It

#### Stage 1: States, Actions and the State Space

* A state as a value: the program counter of each process plus the shared variables, kept immutable so that every state can be stored and compared
* Canonical keys for states, and `equal` and `equalp` hash tables for the set of visited states (pointing back to hash tables in Chapter 1.14, and to the comparison with look-up lists in Exercise 1.5.8)
* The successor function: the state space as a graph that is never built in full, only explored (pointing back to graphs and paths in Exercises 1.5.14–1.5.16)
* Interleaving semantics: one atomic action of one process per step

#### Stage 2: A Modelling Language for Concurrent Processes

* A `define-model` macro for shared variables, processes and guarded actions (pointing back to macros in Chapter 1.11 and to domain-specific languages in Chapter 1.29)
* Compiling guards and actions into closures (Chapter 1.10)
* Small test models: a mutual-exclusion protocol, the dining philosophers, a bounded buffer

#### Stage 3: Uninformed Search

* Depth-first search with an explicit stack, compared with the recursive `find-path` of Exercise 1.5.15, and why the explicit stack survives deep state spaces
* The visited set, cycles, and why a search without one may never finish
* Breadth-first search with a queue, built on adjustable vectors with fill pointers (pointing back to Exercises 1.7.5 and 1.7.6), and why it finds shortest counterexamples
* Iterative deepening: depth-first memory with breadth-first guarantees
* Branching factor, depth, and the state explosion problem: measuring how fast the state space grows as processes are added

#### Stage 4: Checking Properties

* Deadlock: a state with no enabled actions that isn't a valid end state
* Invariants: predicates checked in every reachable state
* Counterexamples: recording each state's parent and action, and walking back from the error state to print the trace

#### Stage 5: Heuristic Search

* Best-first search and A\*: ordering the frontier by estimated cost
* Priority queues: using damn-fast-priority-queue, or writing a binary heap on a vector
* Heuristics for finding errors: for example, the number of blocked processes for deadlock, or how close the shared variables are to breaking an invariant
* Admissible and consistent heuristics, and why A\* with an admissible heuristic returns a shortest counterexample
* Comparing the five searches on the same models: states expanded, memory used, and counterexample length

#### Stage 6: The Remote Agent Deadlock

* A simplified model of the bug, following the published description by Havelund et al.: a process checks an event counter and then waits for the event, and the two steps aren't one atomic action, so an event signalled between them is lost and the process waits forever (to be checked against the papers when drafting)
* Finding the deadlock and reading the counterexample
* Fixing the model by making the check and the wait one atomic action, then exhausting the state space to show that no deadlock remains
* What this does and doesn't prove: a model is not the program, and the Remote Agent bug was in a subsystem nobody had modelled

#### Stage 7: Where to Go from Here

* State-space reductions used by real model checkers, as reading: partial-order reduction, symmetry reduction, and bitstate hashing (the last is the Extra Credit Project)
* Where the next chapters take this: A\* on real maps in Chapter 3.17, depth-first search with backtracking in Chapter 3.18, and states and operators as plans in Chapter 3.20

## Example Implementation 3.16.3

*To be written with the chapter.*

## Extra Credit Project 3.16.4

**Searching in Bounded Memory**

* Iterative-deepening A\* (IDA\*, Korf, 1985): A\*'s guarantees in memory proportional to the depth of the search
* Bitstate hashing (Holzmann's supertrace): storing each visited state as a few bits in a large bit vector, trading certainty for coverage of state spaces too big to store (pointing back to bit vectors in Chapter 1.25)
* Measuring the trade-off on a model too big for the Project's exhaustive search: states covered, memory used, and errors missed

<ul class="pager">
  <li class="previous"><a href="/book/3-15-00-cryptosec/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-17-00-pathfinding/">Next &raquo;</a><li>
</ul>
