<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-18-00-probabilistic/">Probabilistic Programming</a></li>
  <li class="active">Expectations</li>
</ol>

## Exercise 2.18.5

# Expectations


The *expectation*, or *expected value*, of a numeric program is the average of its values, each weighted by its probability: what the program returns "on average".  The expected total of two dice is 7.  The *variance* measures how far values typically fall from the expectation, as the expected square of the difference, and its square root is the *standard deviation*, in the same units as the values.

Given a distribution, the expectation is a sum.  Given only a program, it's estimated by sampling: the average of many runs.  Estimating is the *Monte Carlo method*, named for the casino, and it works for quantities that have nothing obviously random about them: the area of a circle of radius 1 is pi, and the fraction of random points in a 2 by 2 square that land in the circle is pi over 4.

Add to the end of `prob.lisp`:

```lisp
(defun mean-of (distribution)
  "Return the expectation of DISTRIBUTION, an alist of numbers and their probabilities."
  (loop for (value . probability) in distribution sum (* value probability)))

(defun variance-of (distribution)
  "Return the variance of DISTRIBUTION, an alist of numbers and their probabilities."
  (let ((mean (mean-of distribution)))
    (loop for (value . probability) in distribution sum (* probability (expt (- value mean) 2)))))

(defun estimate (program n)
  "Return the average of N runs of PROGRAM, a function of no arguments that returns a number, as a double-float."
  (float (/ (loop repeat n sum (funcall program)) n) 1d0))
```

### In the REPL

```lisp
(ql:quickload "cl-isaac" :silent t)

(load "prob.lisp")

(defparameter *exact-dice*
  (loop for total from 2 to 12
        collect (cons total (/ (- 6 (abs (- total 7))) 36))))

(mean-of *exact-dice*)

(variance-of *exact-dice*)

(estimate (lambda () (+ (uniform-draw '(1 2 3 4 5 6)) (uniform-draw '(1 2 3 4 5 6)))) 10000)

(defun in-circle ()
  "Pick a random point in the square from -1 to 1 each way, and return 1 if it's in the unit circle, 0 if not."
  (let ((x (uniform-real -1 1))
        (y (uniform-real -1 1)))
    (if (<= (+ (* x x) (* y y)) 1) 1 0)))

(* 4 (estimate #'in-circle 1000))

(* 4 (estimate #'in-circle 100000))

pi
```

### What You Should See

```lisp
* (ql:quickload "cl-isaac" :silent t)
("cl-isaac")

* (load "prob.lisp")
T

* (defparameter *exact-dice*
    (loop for total from 2 to 12
          collect (cons total (/ (- 6 (abs (- total 7))) 36))))
*EXACT-DICE*

* (mean-of *exact-dice*)
7

* (variance-of *exact-dice*)
35/6

* (estimate (lambda () (+ (uniform-draw '(1 2 3 4 5 6)) (uniform-draw '(1 2 3 4 5 6)))) 10000)
7.0037d0

* (defun in-circle ()
    "Pick a random point in the square from -1 to 1 each way, and return 1 if it's in the unit circle, 0 if not."
    (let ((x (uniform-real -1 1))
          (y (uniform-real -1 1)))
      (if (<= (+ (* x x) (* y y)) 1) 1 0)))
IN-CIRCLE

* (* 4 (estimate #'in-circle 1000))
3.172d0

* (* 4 (estimate #'in-circle 100000))
3.14552d0

* pi
3.141592653589793d0
```

The exact distribution of two dice, written as a formula over the totals, has expectation 7 and variance 35/6, as exact rationals, since every probability in it is one; sampling estimated the expectation to within a few hundredths.  A thousand random points estimated pi to about one decimal place, and a hundred thousand to about two.

That's the rule for every Monte Carlo estimate: the error shrinks with the square root of the number of samples, so each extra decimal place costs a hundred times as many.  Monte Carlo is the method of last resort that's always available: slow to converge, but indifferent to how complicated the program is, which is why the inference methods of this chapter are built on it.

<ul class="pager">
  <li class="previous"><a href="/book/2-18-04-sampling/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-18-06-observations/">Next &raquo;</a><li>
</ul>
