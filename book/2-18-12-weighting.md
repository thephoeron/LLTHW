<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-18-00-probabilistic/">Probabilistic Programming</a></li>
  <li class="active">Likelihood Weighting</li>
</ol>

## Exercise 2.18.12

# Likelihood Weighting


*Likelihood weighting* is sampling, with weights.  Each run makes its random choices by sampling, as usual, and its factors multiply its weight; the runs aren't rejected, but tallied by weight, so that runs that fit the observations well count for more.  Every run is used, and the observations can be about real numbers, which is exactly what rejection sampling and enumeration couldn't do between them.

It's a form of *importance sampling*: drawing from one distribution, here the prior, and correcting for the difference from the one wanted, here the posterior, by weighting.  It works well when the prior puts a fair share of its runs where the posterior is, and badly when it doesn't, because then almost every run has a tiny weight, and the answer rests on the few that don't.

Add to the end of `prob.lisp`:

```lisp
(defun likelihood-weighting (program n)
  "Return the distribution of the values of N runs of PROGRAM, each weighted by the product of its
factors, dropping runs whose observations fail."
  (setf *runs* 0)
  (let ((results '()))
    (dotimes (i n)
      (incf *runs*)
      (let ((weight 1))
        (catch 'reject
          (let ((*reject* (lambda () (throw 'reject nil)))
                (*weigh* (lambda (factor) (setf weight (* weight factor)))))
            (push (cons (funcall program) weight) results)))))
    (tally results)))
```

### In the REPL

```lisp
(ql:quickload "cl-isaac" :silent t)

(load "prob.lisp")

(defun fuel-level (&rest readings)
  "Return a program that draws the fuel level as a percentage, weighs it by how likely each of
READINGS is for that level, and returns the level."
  (lambda ()
    (let ((level (uniform-real 0 100)))
      (dolist (reading readings)
        (factor (gaussian-density reading level 15)))
      level)))

(mean-of (likelihood-weighting (fuel-level 62) 10000))

(mean-of (likelihood-weighting (fuel-level 62 58 66) 10000))

(rounded (likelihood-weighting (let ((program (fuel-level 62)))
                                 (lambda () (* 10 (round (funcall program) 10))))
                               10000)
         2)

(mean-of (likelihood-weighting (fuel-level 95) 10000))

(mean-of (likelihood-weighting (fuel-level 5) 10000))
```

### What You Should See

```lisp
* (ql:quickload "cl-isaac" :silent t)
("cl-isaac")

* (load "prob.lisp")
T

* (defun fuel-level (&rest readings)
    "Return a program that draws the fuel level as a percentage, weighs it by how likely each of
READINGS is for that level, and returns the level."
    (lambda ()
      (let ((level (uniform-real 0 100)))
        (dolist (reading readings)
          (factor (gaussian-density reading level 15)))
        level)))
FUEL-LEVEL

* (mean-of (likelihood-weighting (fuel-level 62) 10000))
61.913254640812774d0

* (mean-of (likelihood-weighting (fuel-level 62 58 66) 10000))
61.872699641981136d0

* (rounded (likelihood-weighting (let ((program (fuel-level 62)))
                                   (lambda () (* 10 (round (funcall program) 10))))
                                 10000)
           2)
((60 . 0.25) (70 . 0.23) (50 . 0.2) (80 . 0.13) (40 . 0.09) (90 . 0.05)
 (30 . 0.03) (100 . 0.01) (20 . 0.01) (10 . 0.0) (0 . 0.0))

* (mean-of (likelihood-weighting (fuel-level 95) 10000))
86.05572962004884d0

* (mean-of (likelihood-weighting (fuel-level 5) 10000))
14.056153414688373d0
```

With the level any real number, the posterior mean given a reading of 62 is close to 62, as it is with three readings that average 62, though the three leave less doubt about it; the probabilities for each band of ten show the spread: most of the weight within 15 or so of the reading.  A reading of 95 gives a mean lower than 95, and a reading of 5 one higher than 5, because the tank can't be more than full or less than empty: a reading near the ends is partly explained by error pushing it outwards, and the prior pulls the estimate back in.

The third query wraps the fuel program in another program, which rounds its value to the nearest ten; inference doesn't care how a program is built, so long as its choices go through the source and its weights through `factor`.  Ten thousand runs gave smooth answers here, because the prior is wide and the readings are fairly vague; a very precise reading, with a deviation of 0.1, say, would leave almost every run with a negligible weight, and the same ten thousand runs would give a ragged answer.

<ul class="pager">
  <li class="previous"><a href="/book/2-18-11-continuous/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-18-13-language/">Next &raquo;</a><li>
</ul>
