<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-18-00-probabilistic/">Probabilistic Programming</a></li>
  <li class="active">Testing Random Programs</li>
</ol>

## Exercise 2.18.17

# Testing Random Programs


A test checks that code gives the answer it should, and a random program doesn't give one answer.  Three kinds of test work anyway.  The first fixes the random source, so that a run is reproducible, and checks that it is: the same seed must give the same choices, or every other test is built on sand.  The second tests exact inference with exact answers, since enumeration has no randomness in it at all.  The third tests sampling *statistically*: not that an estimate equals the true value, which it almost never will, but that it's within a tolerance of it, chosen as a few *standard errors*, the typical size of a sampling error, which for a probability p estimated from n samples is the square root of p(1 - p)/n.

A statistical test with a tolerance of three standard errors fails by bad luck about one time in four hundred, for correct code.  Running it from a fixed seed makes it either always pass or always fail, which is what a test should do; the tolerance is still needed, because the seed was chosen for reproducibility, not for luck, and the test must not depend on a lucky seed.

Each test here binds its own `*source*`, from the fixed seed, with `let`, so the tests don't depend on each other's use of the global one, or on the order they run in.

Create `tests.lisp`:

```lisp
;;;; tests.lisp --- tests for prob.lisp and model.lisp, with FiveAM

(fiveam:def-suite chance
  :description "Tests of random choices, inference, and the language of models.")

(fiveam:in-suite chance)

(defparameter *screening*
  (model ((condition-p (flip 1/100))
          (positive (if condition-p (flip 9/10) (flip 1/20))))
    (:observe positive)
    (:return condition-p))
  "The screening model of Exercise 2.18.7, whose exact answer is 2/13.")

(fiveam:test reproducible
  "The same seed gives the same choices."
  (flet ((draw () (let ((*source* (isaac:init-null-seed)))
                    (loop repeat 5 collect (uniform)))))
    (fiveam:is (equal (draw) (draw)))))

(fiveam:test exact
  "Enumeration gives exact answers."
  (fiveam:is (= 2/13 (cdr (assoc t (query *screening*)))))
  (fiveam:is (= 7 (mean-of (enumerate (lambda ()
                                        (+ (uniform-draw '(1 2 3 4 5 6))
                                           (uniform-draw '(1 2 3 4 5 6)))))))))

(fiveam:test sampled
  "Rejection sampling gives the right answer, within three standard errors."
  (let* ((*source* (isaac:init-null-seed))
         (n 2000)
         (p 2/13)
         (tolerance (* 3 (sqrt (/ (* p (- 1 p)) n))))
         (estimate (cdr (assoc t (query *screening* :method :rejection :samples n)))))
    (fiveam:is (< (abs (- estimate p)) tolerance))))

(fiveam:test persistent
  "A memoized random function gives each argument the same value every time."
  (let* ((*source* (isaac:init-null-seed))
         (colour (mem (lambda (person) (declare (ignore person)) (uniform-draw '(blue green brown))))))
    (fiveam:is (eq (funcall colour 'lapis) (funcall colour 'lapis)))))

(fiveam:test checked
  "Badly formed models are refused at macroexpansion time."
  (fiveam:signals model-error (macroexpand-1 '(model ((a (flip))) (:observe a))))
  (fiveam:signals model-error (macroexpand-1 '(model ((a (flip)) (a (flip))) (:return a)))))
```

### In the REPL

```lisp
(ql:quickload '("cl-isaac" "fiveam") :silent t)

(load "prob.lisp")

(load "model.lisp")

(load "tests.lisp")

(fiveam:run! 'chance)

(let ((p 2/13) (n 2000))
  (* 3 (sqrt (/ (* p (- 1 p)) n))))
```

### What You Should See

```lisp
* (ql:quickload '("cl-isaac" "fiveam") :silent t)
("cl-isaac" "fiveam")

* (load "prob.lisp")
T

* (load "model.lisp")
T

* (load "tests.lisp")
T

* (fiveam:run! 'chance)

Running test suite CHANCE
 Running test REPRODUCIBLE .
 Running test EXACT ..
 Running test SAMPLED .
 Running test PERSISTENT .
 Running test CHECKED ..
 Did 7 checks.
    Pass: 7 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
NIL
NIL

* (let ((p 2/13) (n 2000))
    (* 3 (sqrt (/ (* p (- 1 p)) n))))
0.024203282
```

Every check passed.  The tolerance for the sampled test works out to about 0.024: with 2,000 samples, an estimate of 2/13, about 0.154, anywhere from about 0.13 to 0.18 counts as right.  That seems loose, but tightening it means more samples, and the test's job isn't to measure the answer precisely, which the exact test does, but to catch a sampler that's wrong, which would be far further off.

The exact test is the stronger one, and the sampled test is there for the sampler: if `rejection-query` dropped the wrong runs, or `tally` miscounted, the exact test would still pass, and only the sampled one would fail.  Testing each method against the others, on a model small enough to enumerate, is the standard way to test inference code.

<ul class="pager">
  <li class="previous"><a href="/book/2-18-16-starship/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-18-18-costs/">Next &raquo;</a><li>
</ul>
