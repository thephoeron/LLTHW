<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-17-00-probabilistic/">Probabilistic Programming</a></li>
  <li class="active">Learning a Parameter</li>
</ol>

## Extra Credit Exercise 2.17.20

# Learning a Parameter


Galahad has a coin he claims is fair.  Flipped ten times, it gives seven heads.  What does that say about the coin's *bias*, its probability of heads?  The bias is a *parameter*, a number the model needs and nobody knows, and learning it from data is inference like any other: put a prior on it, observe the data, and ask for the posterior.

The bias is a real number from 0 to 1, which enumeration can't handle, but it can be approximated on a *grid*: a finite list of values spread over the range, each equally likely before the data.  A grid of eleven values is coarse; one of 101 is fine enough for most purposes.  For this model there's also an exact answer: with a uniform prior on the bias, and h heads in n flips, the posterior mean of the bias is (h + 1)/(n + 2), which is *Laplace's rule of succession*, so the grid's answers can be checked.

### In the REPL

```lisp
(ql:quickload "cl-isaac" :silent t)

(load "prob.lisp")

(defun grid (n)
  "Return N + 1 numbers spread evenly from 0 to 1, as rationals."
  (loop for i from 0 to n collect (/ i n)))

(defun coin-bias (points flips)
  "Return a program that draws a coin's bias from a grid of POINTS + 1 values, observes each of
FLIPS, a list of T for heads and NIL for tails, and returns the bias."
  (lambda ()
    (let ((bias (uniform-draw (grid points))))
      (dolist (heads flips)
        (observe (eq (flip bias) heads)))
      bias)))

(defparameter *flips* '(t t nil t t t nil t t nil))

(count t *flips*)

(rounded (enumerate (coin-bias 10 *flips*)))

(float (mean-of (enumerate (coin-bias 10 *flips*))))

(float (mean-of (enumerate (coin-bias 100 *flips*))))

(float 8/12)

(mean-of (metropolis-hastings (coin-bias 100 *flips*) 5000))

(float (mean-of (enumerate (coin-bias 100 (append *flips* *flips* *flips*)))))
```

### What You Should See

```lisp
* (ql:quickload "cl-isaac" :silent t)
("cl-isaac")

* (load "prob.lisp")
T

* (defun grid (n)
    "Return N + 1 numbers spread evenly from 0 to 1, as rationals."
    (loop for i from 0 to n collect (/ i n)))
GRID

* (defun coin-bias (points flips)
    "Return a program that draws a coin's bias from a grid of POINTS + 1 values, observes each of
FLIPS, a list of T for heads and NIL for tails, and returns the bias."
    (lambda ()
      (let ((bias (uniform-draw (grid points))))
        (dolist (heads flips)
          (observe (eq (flip bias) heads)))
        bias)))
COIN-BIAS

* (defparameter *flips* '(t t nil t t t nil t t nil))
*FLIPS*

* (count t *flips*)
7

* (rounded (enumerate (coin-bias 10 *flips*)))
((7/10 . 0.293) (3/5 . 0.236) (4/5 . 0.221) (1/2 . 0.129) (9/10 . 0.063)
 (2/5 . 0.047) (3/10 . 0.01) (1/5 . 0.001) (1/10 . 0.0))

* (float (mean-of (enumerate (coin-bias 10 *flips*))))
0.6669622

* (float (mean-of (enumerate (coin-bias 100 *flips*))))
0.6666667

* (float 8/12)
0.6666667

* (mean-of (metropolis-hastings (coin-bias 100 *flips*) 5000))
0.67303586

* (float (mean-of (enumerate (coin-bias 100 (append *flips* *flips* *flips*)))))
0.6875
```

On the coarse grid, the most likely bias is 7/10, the fraction of heads, but the posterior is spread widely, and a fair coin, at 1/2, keeps a real share: seven heads in ten is not much evidence against fairness.  The posterior mean on the grid of eleven is a little off Laplace's 2/3; on the grid of 101, it agrees to the precision shown.  Metropolis-Hastings on the fine grid lands close to it too, by wandering among the bias values and the flips' choices.

The mean isn't the fraction of heads, 0.7, but pulled towards a half, because the prior counts for something: Laplace's rule is the fraction of heads after adding one imaginary head and one imaginary tail.  With thirty flips in the same proportion, the prior counts for less, and the mean moves to about 0.69: the more data, the more the answer is the data's, and the less it's the prior's, which is how learning from evidence is meant to go.

<ul class="pager">
  <li class="previous"><a href="/book/2-17-19-mcmc/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-18-00-vector-lisps/">Next &raquo;</a><li>
</ul>
