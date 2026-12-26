<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li class="active">Scientific and Numerical Computing</li>
</ol>

## Chapter 3.13

# Scientific and Numerical Computing

> "Behind every mystery lies another mystery. Infinite recession. But you don't need to know final answers---if there be such---and neither do I."
> <footer>Robert A. Heinlein, <em>Job: A Comedy of Justice</em></footer>

<!-- Outline restructured on 2026-11-29 to the Case Study and Project format (STYLE.md, Section 9). The introduction predates the Part Three rescoping and is rewritten when the chapter is drafted. -->

Scientific computing, also known as Computational Science, is now considered a third mode of science in addition to the traditional two modes of observation/experimentation and theory, and is thus an essential basic skill for researchers of every scientific field.  Typically, computational scientists favour R, Mathematica, MATLAB, Python's SciPy and PDL libraries, C, or Fortran to implement highly optimized numerical simulations; but Common Lisp has significant advantages over all these technologies for implementing robust, optimized, distributed algorithms for modelling scientific problems, running simulations, and further optimizing scenarios.

At the most basic level, computational science requires featureful and fast algebra and plotting libraries; but advanced use-cases and computationally expensive simulations require massive concurrency, and resource intensive floating-point calculations.  Using LParallel, CL-GPU, GSLL, CL-PLPlot, and the optimization techniques you've already learned, you can beat the performance of other platforms and technologies, and take advantage of all of Common Lisp's other intrinsic features, such as interactive programming at the REPL, for rapid prototyping of solutions to many of the most important problems in computational science.

In this chapter we will review the Lisp syntax of the math necessary to model problems in computational science, translate a selection of problems in computational science from pseudo-code to Common Lisp, work heavily from the REPL to model systems interactively in real-time, graph and plot our results, and run exhaustive tests and benchmarks against other platforms as part of the optimization process, to prove to yourself and others that Common Lisp is the ideal platform for Scientific Computing.

This chapter contains:

* Case Study 3.13.1: Numerical Work in Lisp
* Project 3.13.2: A Physics Simulation
* Example Implementation 3.13.3

## Case Study 3.13.1

**Numerical Work in Lisp**

* The problem: fast, correct numerical computation for science and engineering
* Open source: MAGICL; Petalisp; numcl; GSLL (check status)

## Project 3.13.2

**A Physics Simulation**

### Requirements

* Simulates a physical system, such as the n-body problem or the Ising model
* Performance measured and optimized
* Results checked and plotted

### Tools

* SBCL with Quicklisp, ocicl or Ultralisp
* Open source: MAGICL, Petalisp, numcl

### Building It

#### The Math of Scientific Computing

#### Linear Algebra with MAGICL

#### Array Programming with Petalisp

#### The Ising Model

#### An n-body Problem

#### Performance Testing and Optimization

#### Proofing Results

#### Plotting Your Results

## Example Implementation 3.13.3

*To be written with the chapter.*

<ul class="pager">
  <li class="previous"><a href="/book/3-12-00-information-retrieval/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-14-00-quantum-computing/">Next &raquo;</a><li>
</ul>
