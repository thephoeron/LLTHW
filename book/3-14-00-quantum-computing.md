<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">Quantum Computing</li>
</ol>

## Chapter 3.14

# Quantum Computing

> "Who taught me that the world is not only stranger than we imagine but stranger than we <em>can</em> imagine? Who has already taken me into two universes that are <em>not</em> this one... and brought me safely home?"
> <footer>Robert A. Heinlein, <em>The Number of the Beast</em></footer>

<!-- Outline current as of 2026-12-30, in the Case Study and Project format (STYLE.md, Section 9). OPEN-BLACKFIRE is the chapter's framework, and quilc and the QVM are only mentioned as alternatives (decided by the Phoeron, 2026-12-30). Described from the README of OPEN-BLACKFIRE 0.8.0; its language for circuits is still to come, so check every name against the current release when drafting, and again at 1.0.0, together with Exercise 1.28.24. -->

A quantum computer isn't just a faster version of the computer on your desk.  A *qubit* can be in a superposition of 0 and 1 until you measure it, and several qubits can be *entangled*, so that no description of each one on its own tells you everything about all of them together.  A quantum algorithm is a circuit of gates that takes advantage of both, by making the wrong answers cancel each other out, so that when you finally measure your qubits, a right answer is the likely one.

In principle, you can simulate any quantum computer on an ordinary one.  In practice, a simulator that writes down the whole state of its qubits needs a complex number for every combination of zeros and ones that they could be in, so each qubit that you add doubles the memory it takes.  At double precision, thirty qubits take sixteen gibibytes, and fifty would take sixteen pebibytes.  That's one of the reasons that people build quantum computers in the first place, and it's also why some simulators look for better ways to store a state than writing all of it down.

You don't need one of those computers to learn how to program them, though.  In this chapter, you'll write a quantum computer simulator of your own, starting with a single qubit, and working your way up through measurement, superposition and entanglement to registers of qubits, and the gates that act on them.  Then you'll run the same circuits on OPEN-BLACKFIRE, a quantum computing framework for Common Lisp that isn't tied to any one vendor's hardware, compare its answers with yours, and draw your circuits as diagrams with LaTeX.

This chapter contains:

* Case Study 3.14.1: Lisp in the Quantum Computing Industry
* Project 3.14.2: A Quantum Computer Simulator
* Example Implementation 3.14.3

## Case Study 3.14.1

**Lisp in the Quantum Computing Industry**

* The problem: running the same quantum program on machines that are noisy, that are built in very different ways, and that each come with tools of their own
* Open source: **OPEN-BLACKFIRE** (MIT), a vendor-agnostic quantum computing framework in Common Lisp, by the author of this book: registers of qubits with exact gates, measurement and noise, and back ends for other kinds of quantum computer, starting with photonic ones
* Alternatives, also open source and written in Common Lisp: **quilc**, an optimizing compiler for the Quil language, and the **QVM**, which simulates the machine that it compiles for (licences checked when drafting)

## Project 3.14.2

**A Quantum Computer Simulator**

### Requirements

* Simulates qubits, gates and measurement
* Runs standard circuits, with the same results as OPEN-BLACKFIRE
* Outputs circuit diagrams

### Tools

* SBCL with Quicklisp, ocicl or Ultralisp
* Open source: OPEN-BLACKFIRE, from Ultralisp, to run your circuits and check your simulator against; MAGICL, for matrices

### Building It

#### The Qubit

#### State Preparation and Measurement

#### Probability and Superposition

#### Entanglement

#### Quantum Registers

#### Quantum Gates: Hadamard, CNOT and T

#### Running Your Circuits on OPEN-BLACKFIRE

#### Outputting Circuit Diagrams with LaTeX

## Example Implementation 3.14.3

*To be written with the chapter.*

<ul class="pager">
  <li class="previous"><a href="/book/3-13-00-scientific-computing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-15-00-cryptosec/">Next &raquo;</a><li>
</ul>
