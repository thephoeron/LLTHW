<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-17-00-probabilistic/">Probabilistic Programming</a></li>
  <li class="active">Continuous Values</li>
</ol>

## Exercise 2.17.11

# Continuous Values


The ship's fuel gauge is unreliable: it reads the true level plus an error that's normally distributed, with a standard deviation of 15 percentage points.  It reads 62.  What's in the tank?  A model would draw the true level, draw a reading from `(gaussian level 15)`, and observe that the reading is 62, but that observation will never hold: a normal value is a real number, and the chance of it being exactly 62 is zero.  Rejection sampling would run forever.

The way out is to stop rejecting and start weighing.  The normal distribution has a *density*, a curve whose height at each value says how likely values near it are, relative to others; for a reading of 62, the density at 62 of the normal centred on the true level is the *likelihood* of that level.  Instead of drawing a reading and testing it, the program multiplies the weight of the run by the likelihood of the reading it saw, with `(factor weight)`.  A run whose level makes 62 likely counts for a lot; one that makes it unlikely counts for little, but nothing is thrown away.

`factor` calls the function in `*weigh*`, the special variable defined in Exercise 2.17.6, which the inference method binds.  Enumeration multiplies each run's weight by its factors, along with its choices' probabilities.  Rejection sampling has no way to use a weight, so outside a method that weighs, `factor` is an error.

Add to the end of `prob.lisp`:

```lisp
(defun factor (weight)
  "Multiply the weight of this run of the program by WEIGHT; return WEIGHT."
  (funcall *weigh* weight)
  weight)

(defun gaussian-density (x mean deviation)
  "Return the density at X of the normal distribution with MEAN and standard DEVIATION."
  (/ (exp (- (/ (expt (- x mean) 2) (* 2 (expt deviation 2)))))
     (* deviation (sqrt (* 2 pi)))))
```

Replace `enumerate` in `prob.lisp` with:

```lisp
(defun enumerate (program)
  "Return the exact distribution of PROGRAM's value, by running it once for every combination of its
choices, weighting each run by the probabilities of its choices and its factors, and dropping runs
whose observations fail."
  (setf *runs* 0)
  (let ((pending (list '()))
        (results '()))
    (loop while pending
          do (let ((prefix (pop pending))
                   (index 0)
                   (weight 1))
               (incf *runs*)
               (catch 'stop
                 (let* ((*reject* (lambda () (throw 'stop nil)))
                        (*weigh* (lambda (factor) (setf weight (* weight factor))))
                        (*chooser*
                          (lambda (values probabilities)
                            (if (< index (length prefix))
                                (let ((choice (nth index prefix)))
                                  (incf index)
                                  (setf weight (* weight (nth choice probabilities)))
                                  (nth choice values))
                                (progn
                                  (loop for choice from (1- (length values)) downto 0
                                        unless (zerop (nth choice probabilities))
                                          do (push (append prefix (list choice)) pending))
                                  (throw 'stop nil)))))
                        (value (funcall program)))
                   (unless (zerop weight)
                     (push (cons value weight) results))))))
    (tally results)))
```

### In the REPL

```lisp
(ql:quickload "cl-isaac" :silent t)

(load "prob.lisp")

(gaussian-density 62 50 15)

(gaussian-density 62 100 15)

(defun fuel (reading)
  "Return a program that draws the fuel level, as a quarter of the tank, weighs it by how likely the
gauge's READING is for that level, and returns the level."
  (lambda ()
    (let ((level (uniform-draw '(0 25 50 75 100))))
      (factor (gaussian-density reading level 15))
      level)))

(rounded (enumerate (fuel 62)))

(rounded (enumerate (fuel 95)))

(rounded (enumerate (lambda ()
                      (let ((level (uniform-draw '(0 25 50 75 100))))
                        (factor (gaussian-density 62 level 15))
                        (factor (gaussian-density 58 level 15))
                        (factor (gaussian-density 66 level 15))
                        level))))

(factor 1/2)
```

### What You Should See

```lisp
* (ql:quickload "cl-isaac" :silent t)
("cl-isaac")

* (load "prob.lisp")
T

* (gaussian-density 62 50 15)
0.019312769798600984d0

* (gaussian-density 62 100 15)
0.0010745237350717816d0

* (defun fuel (reading)
    "Return a program that draws the fuel level, as a quarter of the tank, weighs it by how likely the
gauge's READING is for that level, and returns the level."
    (lambda ()
      (let ((level (uniform-draw '(0 25 50 75 100))))
        (factor (gaussian-density reading level 15))
        level)))
FUEL

* (rounded (enumerate (fuel 62)))
((50 . 0.484) (75 . 0.458) (25 . 0.032) (100 . 0.027) (0 . 0.0))

* (rounded (enumerate (fuel 95)))
((100 . 0.691) (75 . 0.3) (50 . 0.008) (25 . 0.0) (0 . 0.0))

* (rounded (enumerate (lambda ()
                        (let ((level (uniform-draw '(0 25 50 75 100))))
                          (factor (gaussian-density 62 level 15))
                          (factor (gaussian-density 58 level 15))
                          (factor (gaussian-density 66 level 15))
                          level))))
((50 . 0.541) (75 . 0.458) (25 . 0.0) (100 . 0.0) (0 . 0.0))

* (factor 1/2)
;; Error (SIMPLE-ERROR): A weight was given outside a query that weighs runs.
```

A reading of 62 is about eighteen times as likely if the tank is half full as if it's full, and the posterior divides between half and three quarters, leaning slightly to half, since 62 is a little nearer 50 than 75, with a little left for a quarter and a full tank.  A reading of 95 points to full, but leaves three quarters a real chance.  Three readings, 58, 62 and 66, are three factors, whose likelihoods multiply, and between them they rule out a quarter and a full tank: three independent errors of 30 or more are far less likely than one.  They still can't choose between half and three quarters, because their average, 62, lies almost halfway between: more readings narrow down where the level is, but not which side of a midpoint it's on.

`factor` outside a query signals its error, from the default `*weigh*`.  The weights are double-floats here, because `gaussian-density` is, so the distribution's probabilities are floats; with rational weights, enumeration stays exact, as before.  The true level here is still a choice from a list.  The next exercise lets it be any real number, which enumeration can't handle, and adds a method that can.

<ul class="pager">
  <li class="previous"><a href="/book/2-17-10-generative/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-17-12-weighting/">Next &raquo;</a><li>
</ul>
