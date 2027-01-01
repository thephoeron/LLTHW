<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-10-00-data/">Data Analysis and Statistics</a></li>
  <li class="active">Resampling</li>
</ol>

## Extra Credit Project 3.10.4

# Resampling

<!-- Replayed on 2027-01-01 with SBCL 2.7.0, cl-falsify 0.1.2 and the 2026-12-26 Quicklisp dist, on Ubuntu 24.04, as an ordinary user, against a snapshot of the finished project.  Every number comes from a seed, including cl-falsify's resamples, whose generator is passed in explicitly. -->

Every interval in the Project came from a formula, and every formula came with an assumption: that a mean is close to normal, or that two groups have the same spread.  *Resampling* drops the formula, and lets the data stand in for its own distribution.

The **bootstrap**, from Bradley Efron's paper of 1979, asks how much a statistic would vary if you could draw the sample again, and answers by drawing from the sample itself: take a sample of the same size from your data, with replacement, so that some values come twice and some not at all, calculate the statistic, and do it a few thousand times.  The spread of those statistics stands in for the spread you'd have seen with new samples, and the middle 95% of them is a *percentile interval*.  It works for any statistic you can calculate, including the ones with no formula for their interval, such as a median or a 99th percentile.

A **permutation test** asks whether two groups differ, by shuffling: if the labels *old* and *new* made no difference, then every way of dividing the pooled measurements into two groups of the same sizes was equally likely, so compare the real difference with the differences from many random divisions.  The p-value is the fraction at least as big as the real one.  It's Fisher's test for the lady tasting tea, in general form, and it's exact, whatever the distribution, as long as the labels really are exchangeable.

cl-falsify has both, as `bootstrap-interval` and `permutation-test`, with their generators passed in so that they repeat.  Neither is magic, and in this Extra Credit Project you'll find out, by simulation, where each one breaks.

### In the File

Add `(:file "resampling")` after `(:file "streams")`, in both systems in `libby.asd`, and the new exports:

```lisp
   #:sketch-in-parallel
   ;; Resampling
   #:median-of-list
   #:bootstrap-coverage
   #:permutation-false-rate))
```

Create `src/resampling.lisp`.  `bootstrap-coverage` is Stage 6's `coverage` for the bootstrap, with its own generator for each sample's resamples; `permutation-false-rate` is Stage 7's `false-finding-rate` for the permutation test, on two samplers that have the same mean, though not necessarily the same distribution.

```lisp
;;;; src/resampling.lisp

(in-package #:libby)

;;; Resampling: letting the data stand in for its own distribution.
;;; cl-falsify does the resampling; these check, by simulation, when
;;; its answers can be trusted.

(defun median-of-list (list)
  "Return the median of LIST, a list of reals."
  (percentile list 50))

(defun bootstrap-coverage (sampler n truth &key (statistic #'stat-generics:mean)
                                               (repeats 200) (resamples 1000) (seed 1))
  "Draw REPEATS samples of N values from SAMPLER, a function of no arguments, and return the fraction whose 95% bootstrap percentile interval for STATISTIC contains TRUTH."
  (with-seed (seed)
    (/ (loop for i from 0 below repeats
             count (let ((data (loop repeat n collect (funcall sampler))))
                     (multiple-value-bind (lower upper)
                         (cl-falsify:bootstrap-interval data :statistic statistic
                                                             :resamples resamples
                                                             :prng (cl-falsify:make-prng (+ seed i)))
                       (<= lower truth upper))))
       repeats)))

(defun permutation-false-rate (sampler-a na sampler-b nb &key (repeats 200) (permutations 999) (seed 1))
  "Draw REPEATS pairs of samples, NA values from SAMPLER-A and NB from SAMPLER-B, which should have the same mean, and return the fraction a permutation test of the difference of means finds significant at 5%."
  (with-seed (seed)
    (/ (loop for i from 0 below repeats
             count (let ((xs (loop repeat na collect (funcall sampler-a)))
                         (ys (loop repeat nb collect (funcall sampler-b))))
                     (< (cl-falsify:permutation-test xs ys
                                                     :permutations permutations
                                                     :prng (cl-falsify:make-prng (+ seed i)))
                        1/20)))
       repeats)))
```

Create `tests/resampling.lisp`:

```lisp
;;;; tests/resampling.lisp

(in-package #:libby/tests)

(def-suite resampling :in libby :description "When resampling can be trusted.")

(in-suite resampling)

(test bootstrap-covers-a-normal-mean
  "For 100 normal values, the bootstrap's 95% interval for the mean covers the truth about 95% of the time."
  (is (<= 0.88 (bootstrap-coverage (lambda () (normal 10d0 2d0)) 100 10d0
                                   :repeats 100 :resamples 500 :seed 101)
          1)))

(test permutation-test-is-exact-for-exchangeable-data
  "When both samples come from the same distribution, a permutation test finds a difference at 5% about 5% of the time, even for heavy tails."
  (is (<= (permutation-false-rate (lambda () (pareto 200d0 1.5d0)) 20
                                  (lambda () (pareto 200d0 1.5d0)) 20
                                  :repeats 200 :permutations 199 :seed 102)
          0.1)))
```

### In the REPL

Load the findings system as well as Libby, since the tests need it, and take two hundred requests to the old service, and find bootstrap intervals for their mean, median and 99th percentile.  Then check the bootstrap's coverage for the mean of the service's log-normal part, with twenty values and with two hundred, for its median, for the mean of its stalls, and for its 99th percentile; test whether the first and second hundred of the requests differ; and find the permutation test's false-finding rate for two small samples of stalls, and for two samples with the same mean, different spreads and different sizes.  Then run the tests:

```lisp
(ql:quickload "libby/report")

(in-package :libby)

(defparameter *times* (serve-many (make-service :seed 111) 200))

(cl-falsify:bootstrap-interval *times* :prng (cl-falsify:make-prng 1))

(cl-falsify:bootstrap-interval *times* :statistic #'median-of-list
                                       :prng (cl-falsify:make-prng 1))

(cl-falsify:bootstrap-interval *times* :statistic (lambda (list) (percentile list 99))
                                       :prng (cl-falsify:make-prng 1))

(defparameter *true-mean* (* 40 (exp (/ (expt 0.5d0 2) 2))))

(bootstrap-coverage (lambda () (log-normal 40d0 0.5d0)) 20 *true-mean*)

(bootstrap-coverage (lambda () (log-normal 40d0 0.5d0)) 200 *true-mean*)

(bootstrap-coverage (lambda () (log-normal 40d0 0.5d0)) 200 40d0
                    :statistic #'median-of-list)

(bootstrap-coverage (lambda () (pareto 200d0 1.5d0)) 200 600d0)

(bootstrap-coverage (lambda () (log-normal 40d0 0.5d0)) 200
                    (* 40 (exp (* 0.5d0 (cl-falsify:normal-quantile 0.99d0))))
                    :statistic (lambda (list) (percentile list 99)))

(cl-falsify:permutation-test (subseq *times* 0 100) (subseq *times* 100)
                             :prng (cl-falsify:make-prng 2))

(permutation-false-rate (lambda () (pareto 200d0 1.5d0)) 20
                        (lambda () (pareto 200d0 1.5d0)) 20)

(permutation-false-rate (lambda () (normal 50d0 1d0)) 100
                        (lambda () (normal 50d0 10d0)) 10)

(in-package :cl-user)

(asdf:test-system "libby")
```

### What You Should See

```
* (ql:quickload "libby/report")
To load "libby/report":
  Load 1 ASDF system:
    libby/report
; Loading "libby/report"
..................................................
[package libby]...................................
[package margrethe]...............................
[package libby/report].
("libby/report")

* (in-package :libby)
#<PACKAGE "LIBBY">

* (defparameter *times* (serve-many (make-service :seed 111) 200))
*TIMES*

* (cl-falsify:bootstrap-interval *times* :prng (cl-falsify:make-prng 1))
42.596674708873586d0
63.08071381356771d0

* (cl-falsify:bootstrap-interval *times* :statistic #'median-of-list
                                         :prng (cl-falsify:make-prng 1))
34.17949938878514d0
40.70137600388654d0

* (cl-falsify:bootstrap-interval *times* :statistic (lambda (list) (percentile list 99))
                                         :prng (cl-falsify:make-prng 1))
120.88550829553168d0
927.7119253829185d0

* (defparameter *true-mean* (* 40 (exp (/ (expt 0.5d0 2) 2))))
*TRUE-MEAN*

* (bootstrap-coverage (lambda () (log-normal 40d0 0.5d0)) 20 *true-mean*)
9/10

* (bootstrap-coverage (lambda () (log-normal 40d0 0.5d0)) 200 *true-mean*)
187/200

* (bootstrap-coverage (lambda () (log-normal 40d0 0.5d0)) 200 40d0
                      :statistic #'median-of-list)
47/50

* (bootstrap-coverage (lambda () (pareto 200d0 1.5d0)) 200 600d0)
17/25

* (bootstrap-coverage (lambda () (log-normal 40d0 0.5d0)) 200
                      (* 40 (exp (* 0.5d0 (cl-falsify:normal-quantile 0.99d0))))
                      :statistic (lambda (list) (percentile list 99)))
7/8

* (cl-falsify:permutation-test (subseq *times* 0 100) (subseq *times* 100)
                               :prng (cl-falsify:make-prng 2))
6237/10000
:SAMPLED

* (permutation-false-rate (lambda () (pareto 200d0 1.5d0)) 20
                          (lambda () (pareto 200d0 1.5d0)) 20)
13/200

* (permutation-false-rate (lambda () (normal 50d0 1d0)) 100
                          (lambda () (normal 50d0 10d0)) 10)
51/100

* (in-package :cl-user)
#<PACKAGE "COMMON-LISP-USER">

* (asdf:test-system "libby")

Running test suite LIBBY
 Running test suite SERVICE
  Running test SEEDS-REPEAT .
  Running test CHANCE-STAYS-INSIDE .
  Running test FIX-SCALES-TIMES .
  Running test TIMES-ARE-POSITIVE .
 Running test suite SERVICE
 Running test suite SHAPES
  Running test SAMPLERS-MATCH-THEIR-DISTRIBUTIONS ...
  Running test POISSON-MEAN-IS-ITS-VARIANCE ..
  Running test PERCENTILES-OF-A-KNOWN-LIST .
 Running test suite SHAPES
 Running test suite POPULATION
  Running test DAY-IS-IN-ORDER .
  Running test SAMPLES-HAVE-NO-REPEATS .
  Running test STRATA-COVER-THE-POPULATION .
  Running test LOGS-LOSE-THE-SLOWEST .
 Running test suite POPULATION
 Running test suite POWER
  Running test EFFECT-SIZE-OF-A-SHIFT .
  Running test CLASSIC-SAMPLE-SIZE .
  Running test Z-TEST-ON-IDENTICAL-SAMPLES ..
 Running test suite POWER
 Running test suite DESIGN
  Running test BENCH-WARMS-UP .
  Running test DESIGNS-SERVE-EVERY-REQUEST ..
  Running test AB-TEST-SPLITS-USERS-EVENLY .
 Running test suite DESIGN
 Running test suite RESULTS
  Running test INTERVAL-IS-AROUND-THE-MEAN ..
  Running test VERDICTS-SAY-WHAT-THE-INTERVAL-SAYS ....
  Running test SLOW-FRACTION-COUNTS .
 Running test suite RESULTS
 Running test suite TRAPS
  Running test ONE-TEST-IS-WRONG-ONE-TIME-IN-TWENTY .
  Running test HOLM-KEEPS-THE-RATE-DOWN .
  Running test STRATIFYING-UNDOES-THE-CONFOUNDER ..
 Running test suite TRAPS
 Running test suite STREAMS
  Running test WELFORD-MATCHES-THE-EXACT-VARIANCE ..
  Running test COMBINING-EQUALS-ONE-PASS ..
  Running test RESERVOIR-IS-UNIFORM .
  Running test DIGEST-FINDS-PERCENTILES ..
  Running test COUNTER-COUNTS-DISTINCT-ITEMS .
 Running test suite STREAMS
 Running test suite REPORT
  Running test FINDINGS-STATE-CLAIM-RESULT-AND-LIMITS .....
 Running test suite REPORT
 Running test suite RESAMPLING
  Running test BOOTSTRAP-COVERS-A-NORMAL-MEAN .
  Running test PERMUTATION-TEST-IS-EXACT-FOR-EXCHANGEABLE-DATA .
 Running test suite RESAMPLING
 Did 48 checks.
    Pass: 48 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

The interval for the mean, from 43 to 63 milliseconds, is lopsided around the sample's own, since it reflects the stalls; the median's, from 34 to 41, is narrow; and the 99th percentile's runs from 121 to 928, which is the bootstrap's honest way of saying that two hundred requests hold two values beyond it.

For the log-normal part, whose true mean is 40e<sup>0.125</sup>, about 45.3, the bootstrap's 95% intervals cover the truth 90% of the time with twenty values, and 93.5% with two hundred: the percentile interval is a little too narrow for small and lopsided samples, and gets better as they grow.  For the median, 94%.  For the mean of two hundred stalls, 68%, no better than Stage 6's normal interval for thirty: the bootstrap can only resample what the sample contains, and a sample of a heavy-tailed distribution usually doesn't contain the rare huge values that decide its mean.  For the 99th percentile of two hundred, 87.5%.

The permutation test finds no difference between the two halves of the requests, with a p-value of 0.62, from 9,999 random regroupings.  Between two samples of twenty stalls, it's wrong 6.5% of the time, which is its promised 5%, within the noise of two hundred tries, though the stalls are as heavy-tailed as anything in the Project: exchangeable data is all that it needs.  Between a hundred values with a standard deviation of 1 and ten with a standard deviation of 10, both with a mean of 50, it finds a difference in the means 51% of the time, since the two groups *aren't* exchangeable: they differ in spread, and the test, which asks whether they come from the same distribution, rightly says they don't, though the question was about their means.  A permutation test answers exactly the question that its shuffling asks, which isn't always yours.

<ul class="pager">
  <li class="previous"><a href="/book/3-10-03-slipstick/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-11-00-vector-databases/">Next &raquo;</a><li>
</ul>
