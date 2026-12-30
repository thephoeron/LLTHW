<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li class="active">Probabilistic Programming</li>
</ol>

## Chapter 2.18

# Probabilistic Programming

> TODO(epigraph): <em>The Number of the Beast</em>, Ch. XXI, "Random numbers are to a computer".
> <footer>Robert A. Heinlein, <em>The Number of the Beast</em></footer>

<!-- To be verified by the author (2026-12-30): the names taken from The Number of the Beast, written from memory: Zeb, Hilda, and Gay Deceiver; and Lazarus Long and his twin clone sisters, Lapis Lazuli and Lorelei Lee, kept from the earlier epigraph on the understanding that they also appear in the last part of The Number of the Beast, which needs checking. If they don't, they should change too. The clinic Hilda runs (Exercise 2.18.7), the eye colours (2.18.9), the twins' habits (2.18.10), Gay Deceiver's alarms (2.18.16) and Zeb's coin (2.18.20) are invented for the examples. -->

<!-- Outlined by Claude (2026-12-24), replacing the revision note.  The chapter builds its own small probabilistic language on CL-ISAAC, the author's Quicklisp library, for reproducible random choices; there is no maintained probabilistic programming library for Common Lisp in the 2026-11-29 Quicklisp dist.  Exercises 2.18.1 to 2.18.18 are regular; 2.18.19 and 2.18.20 are Extra Credit, and build only on this chapter. -->

A probabilistic program is an ordinary program that makes random choices, read in a new way: not as a way of producing one random result, but as a description of every result it could produce, and how likely each is.  Flip a coin twice and add up the heads, and the program *is* the distribution of the sum.  The interesting part comes when the program is also told something about what happened, an *observation*, and asked what that implies about the choices it made along the way: that's *inference*, and doing it for any program, automatically, is what makes probabilistic programming a paradigm, not just a use of random numbers.

The idea has its roots in Lisp.  Church, from 2008, was a probabilistic language with a pure Scheme at its core, in which a model is a program, conditioning is a function call, and inference is a general procedure that works on any program; its descendants, such as WebPPL and Anglican, and the libraries built on the same ideas, carry it on.  This chapter builds a small language of the same kind in Common Lisp: random choices drawn from a reproducible source, observations, and three ways of inferring from them, by rejecting runs, by enumerating every run, and by weighting runs by how well they fit.

The chapter's language is called Hindsight.  Probability has a reputation for being about the future, but most of the questions in this chapter run the other way: something has already happened, and you want to know what probably caused it.  Hindsight isn't 20/20, either.  In Exercise 2.18.7, a good test for a rare condition comes back positive, and the chance that the client has it is still only 2 in 13; what the language can do is tell you exactly how good your hindsight is.  Hindsight has a `model` form that binds random variables in turn, states observations and weights over them, and returns a value, compiled to check each observation as early as its variables allow, with checks at macroexpansion time that each observation mentions at least one variable, that no variable is bound twice, and that a model returns exactly one value, last.

This chapter contains:

* [Probabilistic Programming](/book/2-18-01-probabilistic/)
* [Reproducible Randomness](/book/2-18-02-reproducible/)
* [Primitive Distributions](/book/2-18-03-primitives/)
* [Sampling](/book/2-18-04-sampling/)
* [Expectations](/book/2-18-05-expectations/)
* [Observations](/book/2-18-06-observations/)
* [Bayes' Rule](/book/2-18-07-bayes/)
* [Exact Inference](/book/2-18-08-exact/)
* [Church and Memoization](/book/2-18-09-church/)
* [Generative Models](/book/2-18-10-generative/)
* [Continuous Values](/book/2-18-11-continuous/)
* [Likelihood Weighting](/book/2-18-12-weighting/)
* [Hindsight: A Language of Models](/book/2-18-13-language/)
* [Compiling Models](/book/2-18-14-compiling/)
* [Checking Models](/book/2-18-15-checking/)
* [Diagnosing a Starship](/book/2-18-16-starship/)
* [Testing Random Programs](/book/2-18-17-testing/)
* [What Inference Costs](/book/2-18-18-costs/)
* Extra Credit: [Markov Chain Monte Carlo](/book/2-18-19-mcmc/)
* Extra Credit: [Learning a Parameter](/book/2-18-20-learning/)

<ul class="pager">
  <li class="previous"><a href="/book/2-17-20-local-search/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-18-01-probabilistic/">Next &raquo;</a><li>
</ul>
