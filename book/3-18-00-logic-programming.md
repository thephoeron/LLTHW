<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">Logic Programming: Explaining What Went Wrong</li>
</ol>

## Chapter 3.18

# Logic Programming: Explaining What Went Wrong

> "...most things are right or wrong only in their backgrounds; few things are good or evil in themselves."
> <footer>Robert A. Heinlein, <em>Citizen of the Galaxy</em></footer>

<div class="alert alert-danger">
  <p><strong>BUTCHERED EPIGRAPH. DO NOT PUBLISH.</strong> This quotation is missing its beginning, and the sentence after it that completes the thought.  Claude copied it that way from a quotations site.  Restore it from the Phoeron's own copy of the book, or replace it with a quotation that is whole, and then delete this box.</p>
</div>

<!-- Outline written on 2026-12-05 (STYLE.md, Section 9), following the Logic Programming decisions in the Writing Plan. Scope: logic programming itself, not implementing its algorithms. The open-source (Screamer) and commercial (KnowledgeWorks) variants of the Project stay at about the same level. Chapter 3.16 comes before it; Chapters 3.19 (Theorem Proving), 3.20 (Planning) and 3.21 (Scheduling) build on it. -->

<!-- Epigraph to verify against the book: the wording is taken from the Goodreads quotations page for Citizen of the Galaxy, not from the book, and the chapter and speaker have not been checked. Code examples take their names from Citizen of the Galaxy (STYLE.md, Section 4), for example Thorby, Baslim and the Sisu; the names are confirmed against the book when the chapter is drafted. -->

Most of the programs you've written so far tell the computer *how* to do something.  A logic program tells it *what is true*, and asks a question; the language works out how to answer it.  You state facts and rules, and the system searches for proofs.  That search is the depth-first search with backtracking from Chapter 3.16, wearing different clothes.

The question in this chapter is one every engineer asks eventually: something has gone wrong, so what's broken?  You'll write a model-based diagnosis engine, the same kind of program that flew on Deep Space 1 to work out which of the spacecraft's components had failed.  You describe how each component behaves when it works and how it can fail, tell the engine what you commanded and what you observed, and it explains the observations: which faults are consistent with them, which faults would account for them, and which explanation is most likely.  Along the way you'll use all three kinds of reasoning that logic programming supports: deduction to predict what should happen, abduction to explain what did, and induction to learn a rule you didn't write.

You'll build the engine twice, at the same level: once on Screamer, an open-source library that adds backtracking and constraints to Common Lisp, and once on KnowledgeWorks, the rule and Prolog system that comes with LispWorks Enterprise.

This chapter contains:

* Case Study 3.18.1: Explaining What Went Wrong
* Project 3.18.2: A Model-Based Diagnosis Engine
* Example Implementation 3.18.3
* Extra Credit Project 3.18.4: Higher-Order Logic Programming

<!-- Implementation alert box to add when drafting (STYLE.md, Section 9): the commercial variant uses LispWorks Enterprise 8.1 with KnowledgeWorks, with transcripts from LispWorks; the open-source variant uses SBCL. -->

## Case Study 3.18.1

**Explaining What Went Wrong**

* The problem: when a complex engineered system misbehaves (a spacecraft, a vehicle, a power plant), operators need to know which components have failed, quickly and reliably.  Hand-written fault tables cover only the failures someone thought of; model-based diagnosis reasons from a model of how each component works, so it can diagnose combinations of faults nobody listed.
* Livingstone: NASA Ames's model-based diagnosis and recovery engine (Williams and Nayak, 1996), a discrete, propositional, consistency-based reasoner.  The original was written in Lisp and flew as the Mode Identification and Recovery component of the Remote Agent Experiment on Deep Space 1 in 1999.  Its successor, Livingstone 2, monitored the Earth Observing One satellite from 2004.  Chapter 3.21 returns to the Remote Agent's planner and scheduler.
* Two theories of diagnosis: consistency-based diagnosis, which looks for faults consistent with what was observed (Reiter, 1987; de Kleer and Williams, 1987), and abductive diagnosis, which looks for faults that explain it.  How the two relate (Console and Torasso, 1991) is checked against the papers when drafting.
* Logic programming outside diagnosis, briefly: IBM Watson's question analysis, written as Prolog rules over the parse of each clue (Lally and Fodor, *Natural Language Processing With Prolog in the IBM Watson System*, 2011).
* The logics, and where each stops: propositional logic through its Horn clauses, with SAT solving as the contrast; first-order logic, with unification, resolution, cut and negation as failure; and higher-order logic as the limit of first-order systems, which leads to the Extra Credit Project, and to Chapter 3.19.
* Reference: Norvig's *Paradigms of Artificial Intelligence Programming* (PAIP), Chapters 11 and 12, on unification and on implementing Prolog in Lisp.  The Project uses libraries rather than repeating that work.
* Open source, in Lisp: **Screamer** (MIT), which adds nondeterministic choice, backtracking and constraint propagation to Common Lisp; **PAIProlog**, the PAIP Prolog packaged for Quicklisp (its changelog's last entry is from 2005); and **cl-prolog** (MIT, not in Quicklisp).  Temperance was checked and not used, because it describes itself as still in development.
* Commercial, in Lisp: **KnowledgeWorks** (part of LispWorks Enterprise; licensed per user), with forward chaining, backward chaining, Common Prolog, and logical dependencies with truth maintenance; **Allegro Prolog** (part of Allegro CL), developed from the PAIP Prolog.
* Third-party Prolog systems, mentioned as standalone tools and used only to validate the Project's results: **SWI-Prolog** and **SICStus Prolog** (licences checked when drafting).

## Project 3.18.2

**A Model-Based Diagnosis Engine**

### Requirements

* Describes systems in a small modelling language: components, their nominal and fault modes with prior probabilities, the behaviour of each mode as logical constraints, and the connections between components
* Predicts what a system should do, given its commands and the modes of its components
* Finds every minimal diagnosis consistent with the commands and observations, and ranks the diagnoses by probability
* Finds abductive explanations: sets of faults that, with the model, entail the observations
* Explains each diagnosis: the conflicts it resolves and the facts it rests on
* Updates its diagnoses as new observations arrive, retracting conclusions that no longer hold
* Learns a missing behaviour rule for a component from logged examples
* Diagnoses two example systems: a small digital circuit, and a simplified spacecraft propellant feed system of tanks, valves and sensors
* Comes in two variants at the same level: one built on Screamer, and one built on KnowledgeWorks

### Tools

* Open-source variant: SBCL with Quicklisp, ocicl or Ultralisp, and **Screamer** (MIT), installed through Quicklisp
* Commercial variant: **LispWorks Enterprise 8.1** with **KnowledgeWorks**, with transcripts from LispWorks
* Optional, for writing the same rules in Prolog syntax: **PAIProlog** (through Quicklisp) or **cl-prolog** (cloned into Quicklisp's `local-projects`)
* For validating results only: **SWI-Prolog** or **SICStus Prolog**, run on the same facts and rules

### Building It

#### Stage 1: Facts, Rules and Questions

* Propositions, Horn clauses, facts and rules, and what a query asks
* Proof as search: resolution, and Prolog's strategy as depth-first search with backtracking (pointing back to Chapter 3.16)
* Unification, in brief, with PAIP Chapter 11 as the reference

#### Stage 2: Logic Programming in Lisp

* Screamer: nondeterministic choice with `either`, backtracking with `fail`, collecting answers with `all-values` and `one-value`, and constraint variables with forward propagation
* KnowledgeWorks: backward-chaining rules with `defrule ... :backward`, queries from Lisp with `any` and `findall`, `cut`, and Common Prolog
* The same small family database in both, to compare their styles, and once more in Prolog syntax with PAIProlog or cl-prolog

#### Stage 3: Modelling Components

* A `define-component` macro for modes, priors, constraints and ports (pointing back to macros in Chapter 1.11 and domain-specific languages in Chapter 1.29)
* Connecting components into systems, as CLOS objects or as KnowledgeWorks objects (pointing back to Chapter 2.5)
* The example systems: the digital circuit, and the propellant feed

#### Stage 4: Deduction: Predicting Behaviour

* Simulating a system from its commands and modes
* Forward propagation with Screamer constraints, and forward-chaining rules in KnowledgeWorks contexts

#### Stage 5: Consistency-Based Diagnosis

* Conflicts: sets of components that can't all be working, given the observations
* Minimal diagnoses as minimal hitting sets of the conflicts
* Enumerating diagnoses most-likely first, with the best-first search and priority queue of Chapter 3.16

#### Stage 6: Abductive Diagnosis

* Explanations that entail the observations, found by backward chaining from them
* Comparing the two theories on the same faults, and which one Livingstone used

#### Stage 7: Changing Your Mind

* New observations, retracted conclusions, and why diagnosis needs non-monotonic reasoning
* KnowledgeWorks logical dependencies and truth maintenance, against Screamer's undoable side effects and recomputation

#### Stage 8: Induction: Learning a Rule

* Learning a Horn clause from positive and negative examples, in the style of FOIL (Quinlan and Cameron-Jones, 1995)
* Learning a component's fault behaviour from logged observations, and adding it to the model

#### Stage 9: Where to Go from Here

* Where the next chapters take this: proofs about programs, instead of answers from them, in Chapter 3.19, planning operators as logical rules in Chapter 3.20, and the Remote Agent's planner and scheduler in Chapter 3.21

## Example Implementation 3.18.3

*To be written with the chapter.*

## Extra Credit Project 3.18.4

**Higher-Order Logic Programming**

* Why first-order unification can't reason about functions and binders, and what higher-order logic programming adds, as in λProlog.
* The goal: a λProlog-style interpreter in Common Lisp, built as a library in two layers, so that Extra Credit Project 3.19.5 can load it and build a theorem prover on top.  The *core* knows about types, terms and substitution, and nothing about logic; the *engine* knows how to unify terms and search for proofs, and only uses the core through its exported functions.
* The starting point: eLP, the Ergo Lambda Prolog of Conal Elliott, Frank Pfenning and Dale Miller, version 0.15 of 1990, written in Common Lisp and kept in the CMU AI Repository.  Read it next to Elliott and Pfenning's *A Semi-Functional Implementation of a Higher-Order Logic Programming Language*, which rebuilds its design step by step.
* Stage 1, the core: simple types with type variables, terms with binders, substitution that never captures a variable, normal forms, and type inference.  Everything in both projects rests on this layer, so it gets the most tests, with the random data of Exercise 1.20.17.
* Stage 2, unification: higher-order *pattern* unification, the decidable fragment that Miller described as Lλ (Miller, 1991), and what to do with the problems that fall outside of it: put them off until more is known, or give up after a limit.
* Stage 3, the engine: hereditary Harrop formulas, with goals that contain implications and quantifiers, searched depth-first, as in Stage 1 of the main Project.
* Stage 4, programs about programs: a simplifier for lambda terms, and type inference for a small language, both as λProlog programs.

<!-- eLP's licence is unknown: its page in the CMU AI Repository gives none. Until the terms are found, or its authors give permission, the book only describes and links to eLP, and prints none of its code. The archive's own files still have to be read for terms; the site's rules don't allow automated access to that directory, so this needs a copy from the author. -->

<!-- The core and the engine are shared with Extra Credit Project 3.19.5 (decided by the Phoeron, 2026-12-25). Tested so far: only a small pattern unifier without types or pruning, written in ACL2 for Chapter 3.19. -->

<ul class="pager">
  <li class="previous"><a href="/book/3-17-00-pathfinding/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-19-00-theorem-proving/">Next &raquo;</a><li>
</ul>
