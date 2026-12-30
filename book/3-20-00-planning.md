<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">Planning: A Day on Mars</li>
</ol>

## Chapter 3.20

# Planning: A Day on Mars

> TODO(epigraph): <em>Red Planet</em>, Ch. 2, "The thin air of Montana".
> <footer>Robert A. Heinlein, <em>Red Planet</em></footer>

<!-- Outline written on 2026-12-05 (STYLE.md, Section 9). Scope: automated planning, STRIPS/PDDL-style and hierarchical task network (HTN) planning, with HTN as the main focus; every major approach in the history of planners gets at least an honourable mention, as do the tracks of the International Planning Competition. It builds on Chapters 3.16 (State-Space Search) and 3.18 (Logic Programming). Chapter 3.21 may reuse the rover domain but doesn't have to. No commercial general-purpose planner was found, so the commercial variant runs SHOP3 on LispWorks Enterprise with its domain knowledge in KnowledgeWorks (decided by the Phoeron). -->

<!-- Epigraph to verify against the book: the line is the opening of Chapter 1 ("Willis") of Red Planet as quoted in a Heinlein Society reading-group post (heinleinsociety.org), not checked against the book. The "Montana" of the line is a place on Heinlein's Mars. Code examples take their names from Red Planet (STYLE.md, Section 4), for example Jim Marlowe, Willis, Syrtis Major and Cynia; the names are confirmed against the book when the chapter is drafted. -->

Search finds a way from where you are to where you want to be, but someone still has to say what the moves are.  A *planner* takes a description of the world, the actions available in it, and a goal, and works out which actions to take and in what order.  Planning is one of the oldest problems in symbolic AI, and its history reads like a tour of the field: means–ends analysis, logic, search, constraint satisfaction, SAT solving, and heuristics borrowed from all of them.

Every Martian day, the teams running NASA's Mars rovers had to turn a pile of science requests into a plan the rover could carry out the next day: which rocks to photograph, where to drive, when to use the drill, when to send data home, all within the power, time and safety limits of a machine millions of kilometres away.  In this chapter you'll build a planner for a day like that.  First you'll write a classical planner yourself, on top of the search from Chapter 3.16 and the logic from Chapter 3.18.  Then you'll describe the same rover as a hierarchical task network for SHOP3, an HTN planner written in Common Lisp, and see how much the planner can do when you tell it how the work is usually done.

This chapter contains:

* Case Study 3.20.1: A Day on Mars
* Project 3.20.2: A Planner for a Rover's Science Day
* Example Implementation 3.20.3
* Extra Credit Project 3.20.4: Partial-Order Planning

<!-- Implementation alert box to add when drafting (STYLE.md, Section 9): the commercial variant uses LispWorks Enterprise 8.1 with KnowledgeWorks, with transcripts from LispWorks; the open-source variant uses SBCL. -->

## Case Study 3.20.1

**A Day on Mars**

* The problem: operating the Mars Exploration Rovers, Spirit and Opportunity, meant producing a new activity plan for each rover every Martian day, within hours, from science requests that asked for more than the rover's power and time allowed, while obeying the mission's safety rules.
* MAPGEN, NASA's mixed-initiative activity plan generator, combined JPL's APGEN activity-planning tool with the EUROPA constraint-based planner from NASA Ames, and was a mission-critical part of the rovers' ground operations from January 2004 (Bresina, Jónsson, Morris and Rajan, *Activity Planning for the Mars Exploration Rovers*, 2005).
* Planning elsewhere, briefly: the applications of SHOP and SHOP2 surveyed by Nau et al. (*Applications of SHOP and SHOP2*, 2004; examples chosen when drafting), and SAP's research compiling business-process models into PDDL for an off-the-shelf planner.
* A short history of planners, each with an honourable mention, dates checked against the papers when drafting: GPS and means–ends analysis; STRIPS (Fikes and Nilsson, 1971) and the Sussman anomaly; hierarchical and partial-order planning in NOAH (Sacerdoti, 1975), Nonlin (Tate), SIPE (Wilkins) and O-Plan; TWEAK, SNLP and UCPOP; Graphplan and planning as satisfiability; heuristic search planners such as HSP, FF and Fast Downward; and the SHOP family of HTN planners.
* PDDL and the International Planning Competition: PDDL, a Lisp-like language, was created for the first competition in 1998, which offered STRIPS, ADL and HTN tracks, though no hierarchical planner entered.  The 2023 competition ran classical, numeric, HTN, learning, and probabilistic and reinforcement-learning tracks.
* Open source: **SHOP3** (Mozilla Public License), the HTN planner written in Common Lisp, in Quicklisp, and tested on SBCL, CCL, Allegro CL and LispWorks; planners in other languages, such as Fast Downward and PANDA, mentioned for comparison (licences checked when drafting).
* Commercial: no commercial general-purpose planner was found to compare with SHOP3.  Industry tends to adapt research planners, and game studios build HTN planners in-house.  The commercial variant of the Project therefore pairs SHOP3 with **KnowledgeWorks** (part of LispWorks Enterprise; licensed per user).

## Project 3.20.2

**A Planner for a Rover's Science Day**

### Requirements

* Models a rover's day: sites, targets, instruments (cameras, a spectrometer, a drill), driving, power, onboard data storage, and communication windows, with science goals that each have a priority
* Reads and writes planning domains and problems in a subset of PDDL: STRIPS actions with typing and negative preconditions
* Plans with a classical planner of your own: forward state-space search with A\* and greedy best-first search, guided by domain-independent heuristics
* Plans the same day with SHOP3, from a hierarchical task network that encodes how rover operations are usually done
* Handles oversubscription: when not every goal fits in the day, keeps the most valuable ones
* Checks every plan by simulating it against the domain and a set of flight rules
* Writes each plan as a list of activities with durations and resource use, ready for a scheduler
* Compares the two planners on the same problems: plan quality, planning time, and the effort of writing each domain
* Comes in two variants at the same level: SHOP3 on SBCL with domain knowledge as SHOP3 axioms, and SHOP3 on LispWorks Enterprise with domain knowledge and flight rules in KnowledgeWorks

### Tools

* Open-source variant: SBCL with Quicklisp, ocicl or Ultralisp, and **SHOP3** (Mozilla Public License), installed through Quicklisp
* Commercial variant: **LispWorks Enterprise 8.1** with **KnowledgeWorks** and SHOP3, with transcripts from LispWorks
* The priority queue from Chapter 3.16 for the classical planner

### Building It

#### Stage 1: States, Actions and Goals

* States as sets of ground facts, actions as preconditions with add and delete lists, and goals as conditions on states: the STRIPS representation
* Matching preconditions against a state with the unification of Chapter 3.18
* The rover domain, written by hand in Lisp

#### Stage 2: PDDL

* Reading PDDL domains and problems with `read`, since PDDL is already written in s-expressions (pointing back to the reader in Chapter 1.3)
* Types, objects and grounding actions into every applicable instance
* Writing the rover domain and a day's problem as PDDL files, and checking them with a planner from the competition

#### Stage 3: A Forward-Search Planner

* Planning as the state-space search of Chapter 3.16: successors, goal tests, and the visited set
* Breadth-first search for short plans, and why it stops scaling

#### Stage 4: Heuristics for Planning

* Relaxed problems: ignoring delete lists, and the h-max, h-add and FF heuristics computed from them
* Which of them are admissible, and the trade-off between optimal and good-enough plans with A\* and greedy best-first search
* Graphplan's planning graph as another way to see the same relaxation

#### Stage 5: Checking Plans

* A plan validator that simulates each action and checks every precondition and goal
* Flight rules as checks on whole plans, such as never driving while the drill is deployed

#### Stage 6: Hierarchical Planning with SHOP3

* Tasks, methods, operators and axioms, and how ordered task decomposition works
* Writing the rover's procedures as methods, such as "characterize a target" or "drive, then image the site"
* SHOP3's tracing for debugging a domain, and its support for translating PDDL domains

#### Stage 7: Domain Knowledge in Two Variants

* Open source: instrument capabilities, power limits and flight rules as SHOP3 axioms
* Commercial: the same knowledge as KnowledgeWorks objects and backward-chaining rules that SHOP3's methods query, with forward rules that check finished plans against the flight rules
* Keeping the two variants at the same level

#### Stage 8: Too Much to Do

* Oversubscription: choosing which goals to keep when they don't all fit, by priority
* Replanning when a goal is dropped or an observation changes the day

#### Stage 9: Comparing Planners, and What Comes Next

* The classical planner and SHOP3 side by side on the same days
* Activities with durations and resources: what a scheduler needs from a planner, which is where Chapter 3.21 begins

## Example Implementation 3.20.3

*To be written with the chapter.*

## Extra Credit Project 3.20.4

**Partial-Order Planning**

* Why committing to an order too early makes plans brittle, and how a partial-order planner leaves actions unordered until it must decide
* Causal links, threats and how to resolve them, in the style of UCPOP (Penberthy and Weld, 1992; checked when drafting)
* A small partial-order planner for the rover domain, and how its plans differ from the forward-search planner's

<ul class="pager">
  <li class="previous"><a href="/book/3-19-00-theorem-proving/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-21-00-scheduling/">Next &raquo;</a><li>
</ul>
