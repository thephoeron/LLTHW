<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Probabilistic Programming</li>
</ol>

## Chapter 2.17

# Probabilistic Programming

> "Certainly the game is rigged.  Don't let that stop you; if you don't bet, you can't win."
> <footer>Robert A. Heinlein, <em>Time Enough for Love</em></footer>

<!-- To be verified by the author (2026-12-24): the epigraph, quoted from memory from Lazarus Long's notebooks, and the names taken from the book (Lazarus Long, Ishtar, Lapis Lazuli and Lorelei Lee, Galahad, Minerva, and the ship Dora), have not been checked against it. -->

<!-- Outlined by Claude (2026-12-24), replacing the revision note.  The chapter builds its own small probabilistic language on CL-ISAAC, the author's Quicklisp library, for reproducible random choices; there is no maintained probabilistic programming library for Common Lisp in the 2026-11-29 Quicklisp dist.  Exercises 2.17.1 to 2.17.18 are regular; 2.17.19 and 2.17.20 are Extra Credit, and build only on this chapter. -->

A probabilistic program is an ordinary program that makes random choices, read in a new way: not as a way of producing one random result, but as a description of every result it could produce, and how likely each is.  Flip a coin twice and add up the heads, and the program *is* the distribution of the sum.  The interesting part comes when the program is also told something about what happened, an *observation*, and asked what that implies about the choices it made along the way: that's *inference*, and doing it for any program, automatically, is what makes probabilistic programming a paradigm, not just a use of random numbers.

The idea has its roots in Lisp.  Church, from 2008, was a probabilistic language with a pure Scheme at its core, in which a model is a program, conditioning is a function call, and inference is a general procedure that works on any program; its descendants, such as WebPPL and Anglican, and the libraries built on the same ideas, carry it on.  This chapter builds a small language of the same kind in Common Lisp: random choices drawn from a reproducible source, observations, and three ways of inferring from them, by rejecting runs, by enumerating every run, and by weighting runs by how well they fit.

The chapter's language is a `model` form that binds random variables in turn, states observations and weights over them, and returns a value, compiled to check each observation as early as its variables allow, with checks at macroexpansion time that each observation mentions at least one variable, that no variable is bound twice, and that a model returns exactly one value, last.

This chapter contains:

* [Probabilistic Programming](/book/2-17-01-probabilistic/)
* [Reproducible Randomness](/book/2-17-02-reproducible/)
* [Primitive Distributions](/book/2-17-03-primitives/)
* [Sampling](/book/2-17-04-sampling/)
* [Expectations](/book/2-17-05-expectations/)
* [Observations](/book/2-17-06-observations/)
* [Bayes' Rule](/book/2-17-07-bayes/)
* [Exact Inference](/book/2-17-08-exact/)
* [Church and Memoization](/book/2-17-09-church/)
* [Generative Models](/book/2-17-10-generative/)
* [Continuous Values](/book/2-17-11-continuous/)
* [Likelihood Weighting](/book/2-17-12-weighting/)
* [A Language of Models](/book/2-17-13-language/)
* [Compiling Models](/book/2-17-14-compiling/)
* [Checking Models](/book/2-17-15-checking/)
* [Diagnosing a Starship](/book/2-17-16-starship/)
* [Testing Random Programs](/book/2-17-17-testing/)
* [What Inference Costs](/book/2-17-18-costs/)
* Extra Credit: [Markov Chain Monte Carlo](/book/2-17-19-mcmc/)
* Extra Credit: [Learning a Parameter](/book/2-17-20-learning/)

<ul class="pager">
  <li class="previous"><a href="/book/2-16-20-local-search/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-17-01-probabilistic/">Next &raquo;</a><li>
</ul>
