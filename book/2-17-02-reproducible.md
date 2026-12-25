<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-17-00-probabilistic/">Probabilistic Programming</a></li>
  <li class="active">Reproducible Randomness</li>
</ol>

## Exercise 2.17.2

# Reproducible Randomness


A program whose results change every time it runs is hard to debug, hard to test, and hard to write about.  The fix is to take random numbers from a *pseudo-random number generator*, a deterministic algorithm whose output looks random, started from a fixed *seed*: the same seed gives the same sequence, every time, on every machine.

Common Lisp's `random` uses a random state, which can be copied, but the standard says nothing about which algorithm it uses, or how to seed it with a chosen number, so the same seed can't be shared between implementations.  This chapter uses ISAAC instead, a fast generator designed by Bob Jenkins for cryptography, through CL-ISAAC, a Quicklisp library by the author of this book.  Its `init-null-seed` starts the generator from a fixed, null seed, and `rand32` returns the next 32-bit integer.  A seed everyone knows is useless for cryptography, where the seed must be secret, but it's exactly right for reproducible experiments.

Dividing a 32-bit integer by 2^32 gives a number from 0 up to, but not including, 1, a *uniform* random number, from which every other distribution in this chapter is built.

Make a folder called `chance`, and start your Lisp there.

Create `prob.lisp`:

```lisp
;;;; prob.lisp --- random choices, observations and inference

(defvar *source* (isaac:init-null-seed)
  "The ISAAC context every random choice draws from.")

(defun reset-source ()
  "Start the random source again from its fixed seed, so that a program makes the same choices again; return T."
  (setf *source* (isaac:init-null-seed))
  t)

(defun uniform ()
  "Return a double-float drawn uniformly from 0, inclusive, to 1, exclusive."
  (/ (isaac:rand32 *source*) 4294967296d0))
```

### In the REPL

```lisp
(ql:quickload "cl-isaac" :silent t)

(load "prob.lisp")

(loop repeat 3 collect (uniform))

(reset-source)

(loop repeat 3 collect (uniform))

(loop repeat 3 collect (uniform))

(let ((sum 0))
  (dotimes (i 100000 (/ sum 100000))
    (incf sum (uniform))))
```

### What You Should See

```lisp
* (ql:quickload "cl-isaac" :silent t)
("cl-isaac")

* (load "prob.lisp")
T

* (loop repeat 3 collect (uniform))
(0.09432989056222141d0 0.18767229025252163d0 0.18791807489469647d0)

* (reset-source)
T

* (loop repeat 3 collect (uniform))
(0.09432989056222141d0 0.18767229025252163d0 0.18791807489469647d0)

* (loop repeat 3 collect (uniform))
(0.6896179395262152d0 0.16186275915242732d0 0.5989078825805336d0)

* (let ((sum 0))
    (dotimes (i 100000 (/ sum 100000))
      (incf sum (uniform))))
0.4998246424193238d0
```

After `reset-source`, the generator repeats its first three numbers exactly, and the next three are new; anyone who loads this file, on any implementation, gets the same numbers, which is why every transcript in this chapter can be reproduced.  The average of a hundred thousand uniform numbers is close to a half, as it should be.

`*source*` is a special variable, so a program can bind its own source around a computation, with `let`, and leave the global one where it was, which the tests in Exercise 2.17.17 rely on.  The numbers from a generator aren't random, of course: they're completely determined by the seed.  They're only *statistically* random, which means that no simple test can tell them from the real thing, and that's all a simulation needs.

<ul class="pager">
  <li class="previous"><a href="/book/2-17-01-probabilistic/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-17-03-primitives/">Next &raquo;</a><li>
</ul>
