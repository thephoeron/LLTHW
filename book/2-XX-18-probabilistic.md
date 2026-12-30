<div class="alert alert-warning">Marked for the author's review (2026-12-24): Chapter 2.18 has been written as one file per exercise, starting at <code>2-18-00-probabilistic.md</code>.  This outline is no longer linked from the book.  It has not been deleted.</div>

<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Probabilistic Programming</li>
</ol>

## Chapter 2.18

# Probabilistic Programming

> "Certainly the game is rigged.  Don't let that stop you; if you don't bet, you can't win."
> <footer>Robert A. Heinlein, <em>Time Enough for Love</em></footer>

<!-- To be verified by the author (2026-12-24): the epigraph, quoted from memory from Lazarus Long's notebooks, and the names taken from the book (Lazarus Long, Ishtar, Lapis Lazuli and Lorelei Lee, Galahad, Minerva, and the ship Dora), have not been checked against it. -->

<!-- Outlined by Claude (2026-12-24), replacing the revision note.  The chapter builds its own small probabilistic language on CL-ISAAC, the author's Quicklisp library, for reproducible random choices; there is no maintained probabilistic programming library for Common Lisp in the 2026-11-29 Quicklisp dist.  Exercises 2.18.1 to 2.18.18 are regular; 2.18.19 and 2.18.20 are Extra Credit, and build only on this chapter. -->

A probabilistic program is an ordinary program that makes random choices, read in a new way: not as a way of producing one random result, but as a description of every result it could produce, and how likely each is.  Flip a coin twice and add up the heads, and the program *is* the distribution of the sum.  The interesting part comes when the program is also told something about what happened, an *observation*, and asked what that implies about the choices it made along the way: that's *inference*, and doing it for any program, automatically, is what makes probabilistic programming a paradigm, not just a use of random numbers.

The idea has its roots in Lisp.  Church, from 2008, was a probabilistic language with a pure Scheme at its core, in which a model is a program, conditioning is a function call, and inference is a general procedure that works on any program; its descendants, such as WebPPL and Anglican, and the libraries built on the same ideas, carry it on.  This chapter builds a small language of the same kind in Common Lisp: random choices drawn from a reproducible source, observations, and three ways of inferring from them, by rejecting runs, by enumerating every run, and by weighting runs by how well they fit.

The chapter's language is a `model` form that binds random variables in turn, states observations and weights over them, and returns a value, compiled to check each observation as early as its variables allow, with checks at macroexpansion time that each observation mentions at least one variable, that no variable is bound twice, and that a model returns exactly one value, last.

This chapter will cover:

* Programs that describe probability distributions, as a paradigm
* Its roots in Lisp: Church, a probabilistic language with a pure Lisp at its core
* Reproducible random choices, with CL-ISAAC
* Sampling, conditioning and inference: rejection sampling, exact enumeration and likelihood weighting
* Bayes' rule, generative models, and memoized random functions
* A small DSL for probabilistic models, with checks at macroexpansion time
* Reproducible results from random programs, and testing them
* What inference costs

## Exercise 2.18.1

**Probabilistic Programming**

The paradigm: a program that makes random choices as a description of a distribution.

## Exercise 2.18.2

**Reproducible Randomness**

A random source with a fixed seed, from CL-ISAAC, so that every run makes the same choices.

## Exercise 2.18.3

**Primitive Distributions**

Coin flips, uniform draws, categorical choices and the normal distribution, all through one function.

## Exercise 2.18.4

**Sampling**

Running a program many times, and tallying its values into a distribution.

## Exercise 2.18.5

**Expectations**

Averages over a distribution, and estimating them by sampling.

## Exercise 2.18.6

**Observations**

Telling a program what happened, and rejection sampling: keeping only the runs that agree.

## Exercise 2.18.7

**Bayes' Rule**

A test at Ishtar's clinic, and why a positive result means less than it seems.

## Exercise 2.18.8

**Exact Inference**

Enumerating every combination of a program's choices, with its exact probability.

## Exercise 2.18.9

**Church and Memoization**

The language that started it, and `mem`: random functions that remember their values.

## Exercise 2.18.10

**Generative Models**

Telling the twins apart by what they do: a model of how observations come about, run backwards.

## Exercise 2.18.11

**Continuous Values**

Values from a range, not a list, and observations that weigh a run instead of rejecting it.

## Exercise 2.18.12

**Likelihood Weighting**

Weighting each run by how well it fits the observations, for a fuel gauge that can't be trusted.

## Exercise 2.18.13

**A Language of Models**

The `model` form: random variables bound in turn, observations, and a value.

## Exercise 2.18.14

**Compiling Models**

Moving each observation to just after the variables it needs, at macroexpansion time.

## Exercise 2.18.15

**Checking Models**

Refusing observations about nothing, variables bound twice, and models without a value, at macroexpansion time.

## Exercise 2.18.16

**Diagnosing a Starship**

Inferring the fault in the ship Dora from its alarms, with the chapter's language.

## Exercise 2.18.17

**Testing Random Programs**

Reproducible runs, and tests that allow for chance, with FiveAM.

## Exercise 2.18.18

**What Inference Costs**

Rejection, enumeration and weighting, measured: rare observations, many choices, and sampling error.

## Extra Credit Exercise 2.18.19

**Markov Chain Monte Carlo**

Metropolis-Hastings: changing one choice at a time, and keeping the change by chance.

## Extra Credit Exercise 2.18.20

**Learning a Parameter**

Inferring a coin's bias from flips, on a grid, and comparing the answer with the exact one.

<ul class="pager">
  <li class="previous"><a href="/book/2-17-20-local-search/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-XX-19-vector-lisps/">Next &raquo;</a><li>
</ul>
