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

<!-- Outline current as of 2026-12-30, in the Case Study and Project format (STYLE.md, Section 9). -->

Scientific computing, also known as Computational Science, is often considered a third mode of science in addition to the traditional two modes of observation/experimentation and theory, and is thus an essential basic skill for researchers of every scientific field.  Typically, computational scientists favour R, Mathematica, MATLAB, Python, C, or Fortran to implement their simulations; but Common Lisp lets you develop a model interactively at the REPL, and then compile the same code to run at full speed, without rewriting the slow parts in another language.

At the most basic level, computational science requires fast linear algebra, and a way to work on whole arrays of numbers at once.  MAGICL gives you the first, and Petalisp the second.  They leave the most important part to you, which is knowing whether the numbers that come out at the end are right, since a simulation that's wrong is every bit as fast, and draws graphs that are just as pretty.

In this chapter, you'll review the Lisp syntax of the math that you need to model a physical system, and then use it to simulate two of them: the Ising model of a magnet, and a set of bodies that move under each other's gravity.  You'll measure and optimize your code, check your results against what the physics says that they have to be, and plot them.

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
