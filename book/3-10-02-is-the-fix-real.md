<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/3-00-00-overview/">Part Three: Lisp So(u)rcery</a></li>
  <li><a href="/book/3-10-00-data/">Data Analysis and Statistics</a></li>
  <li class="active">Is the Fix Real?</li>
</ol>

## Project 3.10.2

# Is the Fix Real?

<!-- Every transcript below was replayed on 2027-01-01 with SBCL 2.7.0, CL-ISAAC 2.1.0, cl-falsify 0.1.2, Lisp-Stat 1.4.3 and the 2026-12-26 Quicklisp dist, on Ubuntu 24.04 with two cores, as an ordinary user, each stage against a snapshot of the project as it stands at the end of that stage; Stage 1 with an empty ASDF cache, and the rest with the cache that the stage before them left, as yours will be.  Stage 9 used Margrethe as Chapter 3.8's Extra Credit Project left it, in local-projects beside Libby.  Object addresses, times, and the dots that Quicklisp prints while it loads, will be different on your computer; every other number comes from a seed, and will be the same. -->

In *Methuselah's Children*, Andrew Jackson Libby is the one the others go to when a number has to be right: he works out a course, or a fuel budget, or whether the plan will work at all, in his head, and he's the one who says so when it won't.  The library that you'll write in this Project is named after him, since its job is to be the colleague who asks, before anyone celebrates a result, whether it would have happened anyway.

The question that it answers is one you'll be asked at work for as long as you write software: somebody changed something, the numbers moved, and now everybody wants to know whether the change did it.  Here, the change is a fix that makes a service answer its requests 5% faster, and since the service is simulated from a seed, you'll always know that the true answer is 5%, and can count every time a method says something else.  You'll measure it with one run, and then many; describe what the measurements look like; design a sample and an experiment that can see the difference; work out how big the experiment has to be before running it; say what the result supports, and no more; spring every common trap on data where nothing has changed, and count how often each one lies; take the same questions to data too big for memory; and, at the end, write up the findings.

### Requirements

* Measures a change by many trials, never one, building on Exercise 1.20.18's experiments
* Describes measurements by their distributions, with percentiles for heavy-tailed data, and not only means
* Designs its samples and experiments before running them: random, stratified where it should be, controlled, randomized and independent
* Works out how many trials an experiment needs, from the smallest effect worth finding, before running it
* Reports effect sizes with confidence intervals, and says what a result that isn't significant does and doesn't mean
* Shows, on data with nothing to find, how often each common trap finds something anyway: many comparisons, stopping early, regression to the mean, and a cause inferred from a correlation
* Handles data too big for memory in one pass, with streaming statistics, sampling from a stream, and sketches, spread over every core
* Checks every method on simulated data with a known answer, from a seed, so that its mistakes can be counted
* Writes findings that state the claim, the design, the interval and the limits, with charts

### Tools

* SBCL with Quicklisp, or any other Common Lisp.  Everything is portable Common Lisp; only lparallel's threads, in Stage 8, need a Lisp with threads.
* **cl-falsify** (MIT), by the author of this book, from Exercise 1.20.18, version 0.1.2 or later, which Quicklisp has carried since its dist of 2026-12-26
* **CL-ISAAC** (BSD), from Chapter 2.18, as the source of chance, as it was in Chapter 3.9
* **Lisp-Stat** (MS-PL), by Steven Nunez, and its **statistics**, **distributions**, **data-frame** and **plot** systems
* **lparallel** (BSD), by James Lawrence, for Stage 8
* **Margrethe**, the charting library that you wrote in Chapter 3.8, in `~/quicklisp/local-projects/margrethe/`, for Stage 9
* **FiveAM** (BSD), for the tests

Every library but your own is in Quicklisp.  You'll keep the project in `~/quicklisp/local-projects/libby/`.

### Building It

#### Stage 1: One Run Proves Nothing

In Exercise 1.20.18, you used cl-falsify to test a claim about a function by running it many times, with its inputs drawn from a seed, and found that a claim that holds for one input can fail for another.  A claim about speed is the same kind of claim, with one more difficulty: the function gives a different answer every time, even for the same input, since how long a request takes depends on what else the computer is doing, what's in its caches, and whether the garbage collector picks that moment to run.  So a claim like *the fix is faster* is a claim about a distribution of times, and one run of each is one draw from each distribution.

The service that you'll measure is simulated, so that you know the truth.  Most of its requests take about 40 milliseconds, spread out so that their logarithms are normal, which is what real response times usually look like, as you'll see in Stage 2; and one request in a hundred also stalls, for a time drawn from a Pareto distribution, with a long tail, as a real service does when it waits for a lock, or a disk, or the network.  The fixed service takes exactly 95% as long as the old one, request for request.  Its chance comes from CL-ISAAC, seeded the same way as in Chapter 3.9, so that the same seed always gives the same times, in any Lisp.

##### In the File

Make a folder called `libby` in `~/quicklisp/local-projects/`, with folders called `src` and `tests` inside it, and create `libby.asd`:

```lisp
;;;; libby.asd

(asdf:defsystem "libby"
  :description "Honest answers from noisy measurements."
  :author "The reader of Learn Lisp The Hard Way"
  :license "MIT"
  :version "0.1.0"
  :depends-on ("cl-isaac" "cl-falsify")
  :serial t
  :components ((:module "src"
                :components ((:file "package")
                             (:file "chance")
                             (:file "service"))))
  :in-order-to ((test-op (test-op "libby/tests"))))

(asdf:defsystem "libby/tests"
  :description "Tests for Libby."
  :depends-on ("libby" "fiveam")
  :serial t
  :components ((:module "tests"
                :components ((:file "package")
                             (:file "service"))))
  :perform (test-op (operation component)
             (declare (ignore operation component))
             (unless (uiop:symbol-call :fiveam :run!
                                       (uiop:find-symbol* :libby :libby/tests))
               (error "Libby's tests failed."))))
```

Create `src/package.lisp`:

```lisp
;;;; src/package.lisp

(defpackage #:libby
  (:use #:cl)
  (:export
   ;; Chance
   #:make-isaac-generator
   #:*generator*
   #:with-seed
   #:chance
   #:chance-below
   #:normal
   #:log-normal
   #:pareto
   ;; The service
   #:service
   #:make-service
   #:service-fixed-p
   #:serve
   #:serve-many
   #:mean-time))
```

Create `src/chance.lisp`.  `make-isaac-generator` is Joel's `make-generator` from Chapter 3.9, renamed, since cl-falsify exports a `make-generator` of its own, and a package that uses both would have two symbols with the same name.  `chance` never returns 0, since the samplers take its logarithm; `normal` is the Box-Muller transform, which turns two uniform numbers into a normal one; a log-normal number is the exponential of a normal one; and a Pareto number is its minimum divided by a power of a uniform one.

```lisp
;;;; src/chance.lisp

(in-package #:libby)

;;; A source of chance that every Lisp agrees on

(defun make-isaac-generator (seed)
  "Return an ISAAC generator seeded with SEED, a non-negative integer, put into its first words thirty-two bits at a time.  The same seed gives the same numbers in every Lisp."
  (let ((generator (isaac:make-isaac-ctx)))
    (loop for i from 0 below 256
          for word = (ldb (byte 32 (* 32 i)) seed)
          do (setf (aref (isaac:isaac-ctx-randrsl generator) i) word))
    (isaac:scramble generator)))

(defvar *generator* (make-isaac-generator 0)
  "Where chance comes from.")

(defmacro with-seed ((seed) &body body)
  "Run BODY with chance coming from a new generator seeded with SEED."
  `(let ((*generator* (make-isaac-generator ,seed)))
     ,@body))

(defun chance ()
  "Return a number greater than 0 and less than 1, as a double: never 0, so that its logarithm is always defined."
  (/ (+ (isaac:rand32 *generator*) 0.5d0) 4294967296d0))

(defun chance-below (limit)
  "Return a whole number from 0 to LIMIT, but never LIMIT, all equally likely."
  (assert (< 0 limit (expt 2 32)))
  ;; Throw away the numbers that would make some answers more likely than others.
  (let ((largest (* limit (floor (expt 2 32) limit))))
    (loop for number = (isaac:rand32 *generator*)
          when (< number largest)
            return (mod number limit))))

;;; Three shapes of chance

(defun normal (&optional (mean 0d0) (sd 1d0))
  "Return a number from the normal distribution with MEAN and standard deviation SD, by the Box-Muller transform."
  (+ mean (* sd (sqrt (* -2 (log (chance)))) (cos (* 2 pi (chance))))))

(defun log-normal (median sigma)
  "Return a number whose logarithm is normal, with the logarithm of MEDIAN as its mean and SIGMA as its standard deviation."
  (exp (normal (log median) sigma)))

(defun pareto (minimum alpha)
  "Return a number from the Pareto distribution: never below MINIMUM, with a tail that gets thinner as ALPHA grows.  Its mean is infinite when ALPHA is 1 or less, and its variance when ALPHA is 2 or less."
  (/ minimum (expt (chance) (/ alpha))))
```

Create `src/service.lisp`:

```lisp
;;;; src/service.lisp

(in-package #:libby)

;;; A service to measure: it answers most requests quickly, and now and
;;; then stalls.  The fix makes it a little faster, and Libby's job is
;;; to find out whether that can be seen, and how sure to be.

(defclass service ()
  ((fixed :initarg :fixed :initform nil :reader service-fixed-p)
   (median :initarg :median :initform 40d0 :reader service-median)
   (spread :initarg :spread :initform 0.5d0 :reader service-spread)
   (stall-rate :initarg :stall-rate :initform 1/100 :reader service-stall-rate)
   (speed-up :initarg :speed-up :initform 0.95d0 :reader service-speed-up)
   (generator :initarg :generator :accessor service-generator))
  (:documentation "A simulated service, whose time to answer a request, in milliseconds, is log-normal around MEDIAN, with SPREAD, plus a stall, from a Pareto distribution, in STALL-RATE of requests.  When FIXED is true, every answer takes SPEED-UP times as long."))

(defun make-service (&key fixed (seed 0) (median 40d0) (spread 0.5d0)
                          (stall-rate 1/100) (speed-up 0.95d0))
  "Return a service, fixed or not, whose chance comes from SEED."
  (make-instance 'service :fixed fixed :median median :spread spread
                          :stall-rate stall-rate :speed-up speed-up
                          :generator (make-isaac-generator seed)))

(defun serve (service)
  "Return how long SERVICE takes to answer one request, in milliseconds."
  (let* ((*generator* (service-generator service))
         (time (log-normal (service-median service) (service-spread service))))
    (when (< (chance) (service-stall-rate service))
      (incf time (pareto 200d0 1.5d0)))
    (if (service-fixed-p service)
        (* time (service-speed-up service))
        time)))

(defun serve-many (service count)
  "Return a list of the times SERVICE takes to answer COUNT requests."
  (loop repeat count
        collect (serve service)))

(defun mean-time (service count)
  "Return the mean time SERVICE takes to answer COUNT requests."
  (/ (reduce #'+ (serve-many service count)) count))
```

Create `tests/package.lisp`:

```lisp
;;;; tests/package.lisp

(defpackage #:libby/tests
  (:use #:cl #:libby #:fiveam))

(in-package #:libby/tests)

(def-suite libby :description "All of Libby's tests.")
```

Create `tests/service.lisp`:

```lisp
;;;; tests/service.lisp

(in-package #:libby/tests)

(def-suite service :in libby :description "Chance and the simulated service.")

(in-suite service)

(test seeds-repeat
  "The same seed gives the same times."
  (is (equal (serve-many (make-service :seed 7) 5)
             (serve-many (make-service :seed 7) 5))))

(test chance-stays-inside
  "Chance is never 0 or 1."
  (with-seed (1)
    (is (loop repeat 100000
              always (< 0 (chance) 1)))))

(test fix-scales-times
  "With the same seed, the fixed service takes exactly SPEED-UP as long."
  (is (every (lambda (old new)
               (= new (* old 0.95d0)))
             (serve-many (make-service :seed 3) 100)
             (serve-many (make-service :seed 3 :fixed t) 100))))

(test times-are-positive
  "Every answer takes some time."
  (is (every #'plusp (serve-many (make-service :seed 5) 10000))))
```

##### In the REPL

Measure the old service and the fixed one, fifty requests each, twice, each from a seed of its own; then do it twenty times, and count how often the fix wins.  Then make it an experiment, in a package of its own that uses cl-falsify, with runs of 10, 100, 1,000 and 10,000 requests, twenty trials each, expecting the fix to win every one; and run the tests:

```lisp
(ql:quickload "libby")

(in-package :libby)

(mean-time (make-service :seed 1) 50)

(mean-time (make-service :seed 2 :fixed t) 50)

(mean-time (make-service :seed 5) 50)

(mean-time (make-service :seed 6 :fixed t) 50)

(loop for seed from 1 to 20
      count (< (mean-time (make-service :seed (* 2 seed) :fixed t) 50)
               (mean-time (make-service :seed (1+ (* 2 seed))) 50)))

(in-package :cl-user)

(defpackage :trials
  (:use :cl :libby :cl-falsify))

(in-package :trials)

(defexperiment fix-is-faster
    (:claim "The fixed service answers faster than the old one"
     :factors ((requests '(10 100 1000 10000)))
     :trials 20)
  (with-factors ((seed (integers 0 1000000)))
    (let ((old (mean-time (make-service :seed seed) requests))
          (new (mean-time (make-service :seed (+ seed 1000001) :fixed t) requests)))
      (observe 'difference (- old new))
      (expect (< new old)))))

(run 'fix-is-faster :seed 1)

(in-package :cl-user)

(asdf:test-system "libby")
```

##### What You Should See

```
* (ql:quickload "libby")
To load "libby":
  Load 1 ASDF system:
    libby
; Loading "libby"
[package cl-isaac]................................
[package alexandria]..............................
[package alexandria-2]............................
[package closer-mop]..............................
[package closer-common-lisp]......................
[package closer-common-lisp-user].................
[package cl-falsify]..............................
..................................................
[package libby]
("libby")

* (in-package :libby)
#<PACKAGE "LIBBY">

* (mean-time (make-service :seed 1) 50)
44.29122082225613d0

* (mean-time (make-service :seed 2 :fixed t) 50)
43.3301221718159d0

* (mean-time (make-service :seed 5) 50)
41.57963826382872d0

* (mean-time (make-service :seed 6 :fixed t) 50)
50.484669487495296d0

* (loop for seed from 1 to 20
        count (< (mean-time (make-service :seed (* 2 seed) :fixed t) 50)
                 (mean-time (make-service :seed (1+ (* 2 seed))) 50)))
12

* (in-package :cl-user)
#<PACKAGE "COMMON-LISP-USER">

* (defpackage :trials
    (:use :cl :libby :cl-falsify))
#<PACKAGE "TRIALS">

* (in-package :trials)
#<PACKAGE "TRIALS">

* (defexperiment fix-is-faster
      (:claim "The fixed service answers faster than the old one"
       :factors ((requests '(10 100 1000 10000)))
       :trials 20)
    (with-factors ((seed (integers 0 1000000)))
      (let ((old (mean-time (make-service :seed seed) requests))
            (new (mean-time (make-service :seed (+ seed 1000001) :fixed t) requests)))
        (observe 'difference (- old new))
        (expect (< new old)))))
FIX-IS-FASTER

* (run 'fix-is-faster :seed 1)
cl-falsify: 1 test, 80 trials: 0 passed, 1 failed, 0 errored, 0 exited, 0 skipped, 0 pending; seed 1; 0.113 s
Verdicts: 1 falsified, 0 flaky, 0 inconclusive, 0 corroborated
Falsified:
  FIX-IS-FASTER  The fixed service answers faster than the old one
    21 of 80 trials failed; first in trial 5, seed 10546419174445163913, with REQUESTS = 10, SEED = 270599
    (< NEW OLD), with arguments 42.682325498387165d0 37.37727351040338d0
    at REQUESTS = 10: 7 of 20 trials failed; falsified
    at REQUESTS = 100: 5 of 20 trials failed; falsified
    at REQUESTS = 1000: 6 of 20 trials failed; falsified
    at REQUESTS = 10000: 3 of 20 trials failed; falsified
    factor REQUESTS: Fisher's exact p = 0.5914
    replayed from its seed: failed the same way
#<REPORT 1 test: 0 passed, 1 failed>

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
 Did 4 checks.
    Pass: 4 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

The first pair says that the fix saves about a millisecond, and the second that it costs nine: each is one draw from each distribution, and the difference between two draws is mostly the draws.  Over twenty pairs, the fix wins twelve times, which is about what a coin would do.

The experiment is *falsified*: in 21 of its 80 trials, the fix lost, and the first failure replays the same way from its seed, so it's a real counterexample to the claim, not an accident of timing.  What's surprising is the line for 10,000 requests, where the fix still lost three times in twenty, and Fisher's test finds no clear effect of the run's length on how often the fix loses.  Ten thousand requests ought to be plenty to see a difference of 5% in the mean, and they aren't, because of the stalls: one stall of a few seconds, in either run, moves its mean by more than the fix does.  The claim is a reasonable one, and it was tested badly; the rest of this Project is about testing it well.

#### Stage 2: Distributions

Before comparing two distributions, you need to know what they look like.  A few shapes turn up over and over, each for a reason:

* The **normal** distribution, the bell curve, is what you get when many small, independent effects add up: the errors of a measuring instrument, or the mean of many measurements of almost anything.
* The **log-normal** distribution is what you get when many small effects *multiply*: a request that waits a little longer at each of several steps.  Its logarithm is normal, so it's lopsided, with a long tail to the right, and its mean is always above its median.  Response times, file sizes and incomes are roughly log-normal.
* The **exponential** distribution is the time until something that happens at random, at a steady rate, happens next: the gap between two requests arriving, or until a part fails.
* The **Poisson** distribution is how many of those things happen in a fixed period: requests a second, or errors an hour.  Its variance equals its mean, which is a quick way to check whether counts really are Poisson.
* A **Pareto** distribution, a power law, has a tail so heavy that its mean is infinite when its parameter α is 1 or less, and its variance when α is 2 or less.  The stalls in the service have α = 1.5, so their mean is finite, at 600 milliseconds, but their variance isn't.

What matters in practice is the tail.  The mean of a heavy-tailed distribution is dragged around by its largest values, which are rare, so it takes far more data to pin down than a median does; and the *central limit theorem*, which says that the mean of many independent values is close to normal, needs the values to have a finite variance.  When they don't, as with the stalls, the means of samples stay lopsided however big the samples get.  So for times, report *percentiles*: the median, or 50th percentile, for a typical request, and the 90th, 99th and 99.9th for the slow ones, which are what users notice.  There are nine common ways of calculating a percentile from a sample, which differ in how they interpolate between two values, and R, NumPy and Lisp-Stat don't all default to the same one, so say which one you used when it matters.

To check that a sampler really draws from the distribution it claims, compare the two with the **Kolmogorov-Smirnov distance**: the largest gap between the fraction of the sample up to some value and the fraction that the distribution says should be there.  For *N* values from the right distribution, it's below 1.36 divided by the square root of *N* 95% of the time; Lisp-Stat's distributions library gives the distribution's side of it, as `cdf`.

##### In the File

Add `"statistics"` to the system's dependencies, `(:file "shapes")` after `(:file "service")`, and `(:file "shapes")` to the tests, which also need `"distributions"`:

```lisp
(asdf:defsystem "libby"
  :description "Honest answers from noisy measurements."
  :author "The reader of Learn Lisp The Hard Way"
  :license "MIT"
  :version "0.1.0"
  :depends-on ("cl-isaac" "cl-falsify" "statistics")
  :serial t
  :components ((:module "src"
                :components ((:file "package")
                             (:file "chance")
                             (:file "service")
                             (:file "shapes"))))
  :in-order-to ((test-op (test-op "libby/tests"))))

(asdf:defsystem "libby/tests"
  :description "Tests for Libby."
  :depends-on ("libby" "fiveam" "distributions")
  :serial t
  :components ((:module "tests"
                :components ((:file "package")
                             (:file "service")
                             (:file "shapes"))))
  :perform (test-op (operation component)
             (declare (ignore operation component))
             (unless (uiop:symbol-call :fiveam :run!
                                       (uiop:find-symbol* :libby :libby/tests))
               (error "Libby's tests failed."))))
```

Add the new exports to `src/package.lisp`, in place of the last line:

```lisp
   #:mean-time
   ;; Shapes
   #:exponential
   #:poisson
   #:percentile
   #:summarize
   #:histogram
   #:ks-distance
   #:sample-means
   #:skewness))
```

Create `src/shapes.lisp`.  `percentile`, `summarize` and `skewness` use Lisp-Stat's statistics, through the generic functions that it exports from `stat-generics`, rather than writing them again; the histogram can be drawn with logarithmic bins, in which a log-normal distribution looks like a bell.

```lisp
;;;; src/shapes.lisp

(in-package #:libby)

;;; Two more shapes of chance

(defun exponential (mean)
  "Return a number from the exponential distribution with MEAN: the time until something that happens at random, at a steady rate, next happens."
  (* mean (- (log (chance)))))

(defun poisson (mean)
  "Return how many things happen in a period when they happen at random, MEAN times a period on average, by Knuth's method of multiplying chances.  Fine for a MEAN up to a few hundred."
  (loop with limit = (exp (- mean))
        for product = (chance) then (* product (chance))
        for count from 0
        while (> product limit)
        finally (return count)))

;;; Describing data

(defun percentile (data p)
  "Return the Pth percentile of DATA, a sequence of reals: the value that P percent of the data is below.  There are nine common definitions; this uses Lisp-Stat's."
  (stat-generics:quantile data (/ p 100)))

(defun summarize (data)
  "Return a property list describing DATA, a sequence of reals: how many, their mean and standard deviation, their median, 90th and 99th percentiles, and the largest."
  (let ((sorted (sort (coerce data 'vector) #'<)))
    (list :count (length sorted)
          :mean (stat-generics:mean sorted)
          :sd (stat-generics:standard-deviation sorted)
          :median (percentile sorted 50)
          :p90 (percentile sorted 90)
          :p99 (percentile sorted 99)
          :max (aref sorted (1- (length sorted))))))

(defun skewness (data)
  "Return how lopsided DATA is: 0 for a symmetric shape, positive for one with a long tail to the right."
  (streaming-statistics:skewness data))

(defun histogram (data &key (bins 12) (width 50) log (stream *standard-output*))
  "Print a histogram of DATA, a sequence of positive reals, in BINS bins of equal width, or of equal ratio when LOG is true, with the longest bar WIDTH characters long."
  (let* ((scale (if log #'log #'identity))
         (low (funcall scale (reduce #'min data)))
         (high (funcall scale (reduce #'max data)))
         (step (/ (- high low) bins))
         (counts (make-array bins :initial-element 0)))
    (map nil (lambda (x)
               (incf (aref counts (min (1- bins) (floor (- (funcall scale x) low) step)))))
         data)
    (let ((most (reduce #'max counts)))
      (dotimes (i bins)
        (let ((from (+ low (* i step))))
          (format stream "~&~10,1f  ~7d  ~a~%"
                  (if log (exp from) from)
                  (aref counts i)
                  (make-string (ceiling (* width (aref counts i)) most)
                               :initial-element #\#)))))))

(defun ks-distance (data cdf)
  "Return the Kolmogorov-Smirnov distance between DATA, a sequence of reals, and CDF, a function giving the chance that a value is at most X: the largest gap between the fraction of DATA up to a point and what CDF says it should be.  With N values from that distribution, it's below 1.36/sqrt(N) 95% of the time."
  (let* ((sorted (sort (coerce data 'vector) #'<))
         (n (length sorted)))
    (loop for i from 0 below n
          for expected = (funcall cdf (aref sorted i))
          maximize (max (abs (- (/ (1+ i) n) expected))
                        (abs (- expected (/ i n)))))))

(defun sample-means (sampler size count)
  "Return a list of COUNT means, each of SIZE values from SAMPLER, a function of no arguments."
  (loop repeat count
        collect (/ (loop repeat size sum (funcall sampler)) size)))
```

Create `tests/shapes.lisp`:

```lisp
;;;; tests/shapes.lisp

(in-package #:libby/tests)

(def-suite shapes :in libby :description "Samplers and summaries.")

(in-suite shapes)

(test samplers-match-their-distributions
  "Each sampler's values are within the 95% Kolmogorov-Smirnov bound of the distribution it claims."
  (with-seed (11)
    (let ((n 20000))
      (is (< (ks-distance (loop repeat n collect (normal 3d0 2d0))
                          (lambda (x) (distributions:cdf (distributions:r-normal 3 4) x)))
             (/ 1.36 (sqrt n))))
      (is (< (ks-distance (loop repeat n collect (log-normal 40d0 0.5d0))
                          (lambda (x) (distributions:cdf (distributions:r-log-normal (log 40d0) 0.5d0) x)))
             (/ 1.36 (sqrt n))))
      (is (< (ks-distance (loop repeat n collect (exponential 5d0))
                          (lambda (x) (distributions:cdf (distributions:r-exponential 1/5) x)))
             (/ 1.36 (sqrt n)))))))

(test poisson-mean-is-its-variance
  "A Poisson count's mean and variance are both its MEAN."
  (with-seed (12)
    (let ((counts (loop repeat 20000 collect (poisson 4))))
      (is (< (abs (- (stat-generics:mean counts) 4)) 0.1))
      (is (< (abs (- (stat-generics:variance counts) 4)) 0.2)))))

(test percentiles-of-a-known-list
  "The median of 1 to 10 is 5.5."
  (is (= 5.5 (percentile '(1 2 3 4 5 6 7 8 9 10) 50))))
```

##### In the REPL

Summarize ten thousand requests to the old service, and draw their histogram; compare the mean with the median for five seeds; check the samplers against Lisp-Stat's distributions, the exponential one twice; look at how the means of samples are shaped, for the log-normal part of the service and for its stalls; and run the tests:

```lisp
(ql:quickload '("libby" "distributions"))

(in-package :libby)

(defparameter *old* (serve-many (make-service :seed 1) 10000))

(summarize *old*)

(histogram *old* :log t)

(loop for seed from 1 to 5
      collect (let ((times (serve-many (make-service :seed seed) 10000)))
                (list (round (stat-generics:mean times))
                      (round (percentile times 50)))))

(percentile '(1 2 3 4 5 6 7 8 9 10) 90)

(with-seed (2)
  (ks-distance (loop repeat 10000 collect (log-normal 40d0 0.5d0))
               (lambda (x)
                 (distributions:cdf (distributions:r-log-normal (log 40d0) 0.5d0) x))))

(/ 1.36 (sqrt 10000))

(with-seed (3)
  (ks-distance (loop repeat 10000 collect (exponential 5d0))
               (lambda (x)
                 (distributions:cdf (distributions:r-exponential 5) x))))

(with-seed (3)
  (ks-distance (loop repeat 10000 collect (exponential 5d0))
               (lambda (x)
                 (distributions:cdf (distributions:r-exponential 1/5) x))))

(distributions:cdf (distributions:r-normal 0 4) 2)

(with-seed (4)
  (let ((counts (loop repeat 10000 collect (poisson 4))))
    (list (float (stat-generics:mean counts))
          (float (stat-generics:variance counts)))))

(with-seed (5)
  (skewness (sample-means (lambda () (log-normal 40d0 0.5d0)) 30 2000)))

(with-seed (6)
  (skewness (sample-means (lambda () (pareto 200d0 1.5d0)) 30 2000)))

(with-seed (7)
  (skewness (sample-means (lambda () (pareto 200d0 1.5d0)) 3000 2000)))

(in-package :cl-user)

(asdf:test-system "libby")
```

##### What You Should See

```
* (ql:quickload '("libby" "distributions"))
To load "libby":
  Load 1 ASDF system:
    libby
; Loading "libby"
..................................................
[package anaphora]................................
[package anaphora-basic]..........................
[package anaphora-symbol].........................
[package let-plus]................................
[package dref-ext]................................
[package dref]....................................
[package dref-ext]................................
[package dref]....................................
[package mgl-pax-pln].............................
[package mgl-pax].................................
[package mgl-pax].................................
[package editor-hints.named-readtables]...........
[package pythonic-string-reader]..................
[package array-operations/generic]................
[package array-operations/reducing]...............
[package array-operations/utilities]..............
[package array-operations/creating]...............
[package array-operations/indexing]...............
[package array-operations/displacing].............
[package array-operations/transforming]...........
[package array-operations/stacking]...............
..................................................
..................................................
[package libby]
To load "distributions":
  Load 1 ASDF system:
    distributions
; Loading "distributions"
[package babel-encodings].........................
[package babel]...................................
..................................................
[package cffi-sys]................................
[package cffi-features]...........................
[package cffi]....................................
..................................................
[package trivial-indent]..........................
[package documentation-utils].....................
[package float-features]..........................

("libby" "distributions")

* (in-package :libby)
#<PACKAGE "LIBBY">

* (defparameter *old* (serve-many (make-service :seed 1) 10000))
*OLD*

* (summarize *old*)
(:COUNT 10000 :MEAN 51.14463277746469d0 :SD 117.747035514232d0 :MEDIAN
 40.25795586469617d0 :P90 77.04244205149595d0 :P99 180.91571638628483d0 :MAX
 8113.410118992189d0)

* (histogram *old* :log t)
       5.8       31  #
      10.7      721  #########
      19.5     3284  #######################################
      35.7     4294  ##################################################
      65.2     1436  #################
     119.2      141  ##
     217.8       53  #
     398.0       22  #
     727.4        9  #
    1329.3        3  #
    2429.4        5  #
    4439.6        1  #
NIL

* (loop for seed from 1 to 5
        collect (let ((times (serve-many (make-service :seed seed) 10000)))
                  (list (round (stat-generics:mean times))
                        (round (percentile times 50)))))
((51 40) (54 40) (51 40) (50 40) (51 40))

* (percentile '(1 2 3 4 5 6 7 8 9 10) 90)
19/2

* (with-seed (2)
    (ks-distance (loop repeat 10000 collect (log-normal 40d0 0.5d0))
                 (lambda (x)
                   (distributions:cdf (distributions:r-log-normal (log 40d0) 0.5d0) x))))
0.005349949532597015d0

* (/ 1.36 (sqrt 10000))
0.0136

* (with-seed (3)
    (ks-distance (loop repeat 10000 collect (exponential 5d0))
                 (lambda (x)
                   (distributions:cdf (distributions:r-exponential 5) x))))
0.8398116056969014d0

* (with-seed (3)
    (ks-distance (loop repeat 10000 collect (exponential 5d0))
                 (lambda (x)
                   (distributions:cdf (distributions:r-exponential 1/5) x))))
0.00805194947589205d0

* (distributions:cdf (distributions:r-normal 0 4) 2)
0.8413447460685429d0

* (with-seed (4)
    (let ((counts (loop repeat 10000 collect (poisson 4))))
      (list (float (stat-generics:mean counts))
            (float (stat-generics:variance counts)))))
(4.0235 3.9667444)

* (with-seed (5)
    (skewness (sample-means (lambda () (log-normal 40d0 0.5d0)) 30 2000)))
0.3099718457555499d0

* (with-seed (6)
    (skewness (sample-means (lambda () (pareto 200d0 1.5d0)) 30 2000)))
23.019565148320837d0

* (with-seed (7)
    (skewness (sample-means (lambda () (pareto 200d0 1.5d0)) 3000 2000)))
22.032255972638943d0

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
 Did 10 checks.
    Pass: 10 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

The median request takes 40 milliseconds, the mean 51, and the slowest more than eight seconds; on the logarithmic histogram, the body of the distribution is a bell, and the stalls are the long thin tail to its right.  Across five seeds, the median is 40 every time, and the mean wanders from 50 to 54, which is the whole problem of Stage 1 in one line.

The log-normal sampler is within the Kolmogorov-Smirnov bound.  The first exponential check isn't, by a mile, and that's a mistake in the check, not in the sampler: Lisp-Stat's `r-exponential` takes the *rate*, the number of events per unit of time, where `exponential` takes the mean, which is one over the rate, so the right call is `(r-exponential 1/5)`, and with it the distance is well inside the bound.  Its `r-normal` takes a *variance*, not a standard deviation, which is why a value of 2 is one standard deviation above the mean of `(r-normal 0 4)`.  Every statistics library parameterizes its distributions in its own way, and checking a sample against a distribution is how you find out which way, before it costs you anything.

The Poisson counts have a mean and a variance of about 4 each, as they should.  And the central limit theorem holds for one and fails for the other: the means of thirty log-normal values are close to symmetric, with a skewness of 0.3, while the means of thirty stalls have a skewness of 23, and the means of three thousand still have 22.  No sample size makes those means normal, so no method that assumes they are can be trusted on them.

#### Stage 3: Designing the Sample

A measurement describes the population it was drawn from, and no other.  A benchmark run at night describes the service at night; a survey of the users who answered it describes the users who answer surveys.  The **population** is what you want to know about, and the **sample** is what you measured; the design of the sample decides which population it actually describes, and no amount of analysis afterwards can change that.

To see it, you need a population that you can see all of, which a real one never is.  `make-day` simulates a day of traffic, 100,000 requests from 2,000 users: three kinds of request, with different times; more traffic, and a slower service, in the afternoon; and users with habits, since some always ask for more, and some upload far more than others.  Its requests are kept in the order they came in, as a log would keep them.

Then four ways of sampling it:

* A **convenience sample** takes whatever is easiest to get: the first thousand requests in the log, which are the ones that came in just after midnight.
* A **simple random sample** gives every request the same chance of being chosen, and every set of requests the same chance of being the sample.  It's unbiased, and its mean varies from one sample to the next by the *standard error*, which shrinks as the square root of the sample's size grows.
* A **stratified sample** splits the population into groups that differ, here the three kinds of request, samples each at random in proportion to its size, and weights the groups' means by their sizes.  Since it can't get the mix of kinds wrong by chance, its estimates vary less than a simple random sample's of the same size.
* A **cluster sample** picks users at random, and takes all of their requests.  It's cheaper, since one user's requests are in one place, but one user's requests are alike, so a thousand requests from twenty users carry far less information than a thousand from a thousand users: they aren't *independent*.

And one more way to go wrong, which isn't a way of sampling at all: a log that records how long each request took only when it finished.  A request that took too long was cut off by its client, and the log kept an error instead of a time, so the slowest requests are exactly the ones missing.  That's **survivorship bias**: a sample of what survived to be counted.

`sampling-spread` calls an estimate two hundred times, each with a new sample, and returns the mean and standard deviation of what it got, so that each design's bias and spread can be compared with the truth.

##### In the File

Add `(:file "population")` after `(:file "shapes")`, in both systems in `libby.asd`, and add the new exports:

```lisp
   #:skewness
   ;; The population and its samples
   #:request
   #:request-hour
   #:request-kind
   #:request-user
   #:request-time
   #:make-day
   #:mean-of
   #:simple-random-sample
   #:convenience-sample
   #:strata
   #:stratified-mean
   #:cluster-sample
   #:logged
   #:sampling-spread))
```

Create `src/population.lisp`:

```lisp
;;;; src/population.lisp

(in-package #:libby)

;;; A day of traffic: the whole population, which no one ever gets to
;;; see in real life.  Here Libby can see it, so it can check how well
;;; each way of sampling it finds the truth.

(defstruct request
  "One request: the HOUR it came in, its KIND, the USER who sent it, and the milliseconds it TIME-took."
  hour kind user time)

(defparameter *kinds* '((:browse 20d0 6) (:search 40d0 3) (:upload 200d0 1))
  "Each kind of request, with its median time, and how common it is, as a weight.")

(defun load-factor (hour)
  "Return how much slower the service is at HOUR, 0 to 23, than when it's idle: busiest in the early afternoon."
  (+ 1 (* 0.6d0 (max 0 (cos (* 2 pi (/ (- hour 14) 24)))))))

(defun traffic-weight (hour)
  "Return how much traffic comes in at HOUR, relative to the quietest hour."
  (+ 1 (* 4 (max 0 (cos (* 2 pi (/ (- hour 13) 24)))))))

(defun pick-weighted (weights)
  "Return one of the things in WEIGHTS, a list of (THING . WEIGHT), each as likely as its weight."
  (let ((point (* (chance) (reduce #'+ weights :key #'cdr))))
    (loop for (thing . weight) in weights
          do (decf point weight)
          when (minusp point)
            return thing
          finally (return (car (first (last weights)))))))

(defun make-day (&key (seed 0) (requests 100000) (users 2000))
  "Return a vector of REQUESTS requests from USERS users over one day, in the order they came in.  Each user has a habit: some only browse, some upload a lot, and each user's requests take longer or shorter than others' in the same way."
  (with-seed (seed)
    (let* ((hours (loop for hour from 0 below 24
                        collect (cons hour (traffic-weight hour))))
           (kinds (loop for (kind nil weight) in *kinds*
                        collect (cons kind weight)))
           (habits (coerce (loop repeat users
                                 collect (cons (normal 0d0 0.3d0)
                                               (exp (normal 0d0 1d0))))
                           'vector))
           (day (coerce
                 (loop repeat requests
                       for user = (chance-below users)
                       for (slowness . upload-habit) = (aref habits user)
                       for hour = (pick-weighted hours)
                       for kind = (pick-weighted
                                   (mapcar (lambda (pair)
                                             (if (eq (car pair) :upload)
                                                 (cons :upload (* (cdr pair) upload-habit))
                                                 pair))
                                           kinds))
                       collect (make-request
                                :hour hour :kind kind :user user
                                :time (* (load-factor hour)
                                         (exp slowness)
                                         (log-normal (second (assoc kind *kinds*)) 0.5d0))))
                 'vector)))
      (sort day #'< :key #'request-hour))))

(defun mean-of (requests)
  "Return the mean time of REQUESTS, a sequence of requests."
  (/ (reduce #'+ requests :key #'request-time) (length requests)))

;;; Ways of choosing a sample

(defun simple-random-sample (population n)
  "Return N different members of POPULATION, a vector, every set of N equally likely to be chosen, by the first N steps of a Fisher-Yates shuffle."
  (let ((copy (copy-seq population)))
    (loop for i from 0 below n
          for j = (+ i (chance-below (- (length copy) i)))
          do (rotatef (aref copy i) (aref copy j)))
    (subseq copy 0 n)))

(defun convenience-sample (population n)
  "Return the first N members of POPULATION: what's easiest to get, such as the first log file, or the first hour."
  (subseq population 0 n))

(defun strata (population key)
  "Return an alist from each value of KEY, a function of a member, to a vector of the members of POPULATION with that value."
  (let ((table (make-hash-table :test #'equal)))
    (map nil (lambda (member)
               (push member (gethash (funcall key member) table)))
         population)
    (loop for value being the hash-keys of table using (hash-value members)
          collect (cons value (coerce (nreverse members) 'vector)))))

(defun stratified-mean (population n key)
  "Return an estimate of the mean time of POPULATION from a sample of about N, split into strata by KEY, each sampled at random in proportion to its size, and the stratum means weighted by those sizes."
  (let ((total (length population)))
    (loop for (nil . members) in (strata population key)
          for size = (length members)
          for share = (max 2 (round (* n size) total))
          sum (* (/ size total)
                 (mean-of (simple-random-sample members (min share size)))))))

(defun cluster-sample (population n-users)
  "Return every request from N-USERS users chosen at random: cheaper to collect, but requests from one user are alike."
  (let* ((by-user (strata population #'request-user))
         (chosen (simple-random-sample (coerce by-user 'vector) n-users)))
    (coerce (loop for (nil . members) across chosen
                  append (coerce members 'list))
            'vector)))

(defun logged (population &key (timeout 1000d0))
  "Return the members of POPULATION that a log would have kept: a request that took longer than TIMEOUT was cut off, and only an error was logged, with no time."
  (remove-if (lambda (request) (> (request-time request) timeout)) population))

;;; How well does a way of sampling do?

(defun sampling-spread (estimate &key (repeats 200) (seed 1))
  "Call ESTIMATE, a function of no arguments that samples and returns an estimate, REPEATS times, and return the mean and standard deviation of its estimates."
  (with-seed (seed)
    (let ((estimates (loop repeat repeats collect (funcall estimate))))
      (values (stat-generics:mean estimates)
              (stat-generics:standard-deviation estimates)))))
```

Create `tests/population.lisp`:

```lisp
;;;; tests/population.lisp

(in-package #:libby/tests)

(def-suite population :in libby :description "The simulated day and ways of sampling it.")

(in-suite population)

(defvar *small-day* (make-day :seed 3 :requests 5000 :users 100))

(test day-is-in-order
  "A day's requests come in hour by hour."
  (is (loop for (a b) on (coerce *small-day* 'list)
            while b
            always (<= (request-hour a) (request-hour b)))))

(test samples-have-no-repeats
  "A simple random sample never picks the same request twice."
  (with-seed (4)
    (let ((sample (simple-random-sample *small-day* 500)))
      (is (= 500 (length (remove-duplicates sample)))))))

(test strata-cover-the-population
  "Every request is in exactly one stratum."
  (is (= (length *small-day*)
         (reduce #'+ (strata *small-day* #'request-kind)
                 :key (lambda (stratum) (length (cdr stratum)))))))

(test logs-lose-the-slowest
  "Nothing the log keeps took longer than the timeout."
  (is (every (lambda (request) (<= (request-time request) 100))
             (logged *small-day* :timeout 100))))
```

##### In the REPL

Make a day, and find its true mean, and the mean of each kind of request; estimate the mean from a convenience sample, and then two hundred times each from simple random, stratified and cluster samples of about a thousand; see what the log leaves out; and run the tests:

```lisp
(ql:quickload "libby")

(in-package :libby)

(defparameter *day* (make-day :seed 1))

(length *day*)

(mean-of *day*)

(loop for (kind . members) in (strata *day* #'request-kind)
      collect (list kind (length members) (round (mean-of members))))

(mean-of (convenience-sample *day* 1000))

(sampling-spread (lambda () (mean-of (simple-random-sample *day* 1000))))

(sampling-spread (lambda () (stratified-mean *day* 1000 #'request-kind)))

(sampling-spread (lambda () (mean-of (cluster-sample *day* 20))))

(length (cluster-sample *day* 20))

(let ((kept (logged *day*)))
  (list (- (length *day*) (length kept))
        (mean-of kept)
        (percentile (map 'vector #'request-time kept) 99)
        (percentile (map 'vector #'request-time *day*) 99)))

(in-package :cl-user)

(asdf:test-system "libby")
```

##### What You Should See

```
* (ql:quickload "libby")
To load "libby":
  Load 1 ASDF system:
    libby
; Loading "libby"
..................................................
[package libby]..
("libby")

* (in-package :libby)
#<PACKAGE "LIBBY">

* (defparameter *day* (make-day :seed 1))
*DAY*

* (length *day*)
100000

* (mean-of *day*)
80.25344029789284d0

* (loop for (kind . members) in (strata *day* #'request-kind)
        collect (list kind (length members) (round (mean-of members))))
((:BROWSE 57635 32) (:UPLOAD 13732 319) (:SEARCH 28633 63))

* (mean-of (convenience-sample *day* 1000))
54.422946092680796d0

* (sampling-spread (lambda () (mean-of (simple-random-sample *day* 1000))))
80.14185458239744d0
3.9798043230248443d0

* (sampling-spread (lambda () (stratified-mean *day* 1000 #'request-kind)))
80.18963936517416d0
2.7065694654889487d0

* (sampling-spread (lambda () (mean-of (cluster-sample *day* 20))))
80.06502230314003d0
9.49118908418455d0

* (length (cluster-sample *day* 20))
978

* (let ((kept (logged *day*)))
    (list (- (length *day*) (length kept))
          (mean-of kept)
          (percentile (map 'vector #'request-time kept) 99)
          (percentile (map 'vector #'request-time *day*) 99)))
(197 77.97698364089251d0 609.7185547704853d0 644.9270094094902d0)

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
 Did 14 checks.
    Pass: 14 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

The day's true mean is 80 milliseconds, and uploads, one request in seven, take ten times as long as browsing.  The convenience sample says 54: every one of its requests came in the quiet hours after midnight, when the service is fast, and nothing about its size could fix that.

The three random designs all average 80, so none of them is biased, but they differ in how far a single sample can be trusted.  A simple random sample of a thousand is typically within 4 milliseconds of the truth; a stratified one, within 2.7, as good as a simple random sample of about twice the size; and a cluster sample of twenty users, with 978 requests between them, only within 9.5.  That's a *design effect* of about six: twenty users' worth of requests are worth about a sixth of their number of independent ones, and any standard error that counted them as a thousand would claim more than twice the precision that it had.

The log lost 197 requests of 100,000, a fifth of a percent, and that was enough to take 2 milliseconds off the mean and 35 off the 99th percentile, since they were all from the far end of the tail.

#### Stage 4: How Many Trials

An experiment that's too small can't find the effect it's looking for, however well it's designed; worse, when it does find one, the effect it reports is too big, since only the samples that overshot by chance cleared the bar.  So work out the size of an experiment before running it, from three things:

* The **effect size**: how big a difference you need to be able to see, measured in standard deviations of the measurements, which is called *Cohen's d*.  Choose it from the smallest difference that would be worth having, not from what you hope to find, and not from a small pilot experiment, whose own estimate of the effect is as noisy as any other small experiment's.
* The **significance level**, α, the chance of finding a difference when there isn't one, conventionally 5%.
* The **power**, the chance of finding the difference when it's really there, conventionally 80%, and more when missing it would be expensive.

For two groups compared by their means, each group needs about 2((*z*<sub>1-α/2</sub> + *z*<sub>power</sub>) / *d*)<sup>2</sup> measurements, where the *z*'s are quantiles of the normal distribution, which cl-falsify's `normal-quantile` gives.  It's an approximation, so check it by simulation: run the experiment of that size many times on data with a real effect, and count how often it finds it.

What you measure matters as much as how many.  Times multiply, so a fix that saves 5% moves the logarithm of every time by the same amount, and the logarithms are close to normal apart from the stalls, where the raw times aren't close to anything; a test on the logarithms compares geometric means, and needs far fewer measurements to see the same fix.

##### In the File

Add `"distributions"` to the system's dependencies, `(:file "power")` after `(:file "population")` in both systems, and the new exports:

```lisp
   #:sampling-spread
   ;; Effect sizes and power
   #:log-times
   #:pooled-sd
   #:effect-size
   #:normal-cdf
   #:z-test
   #:trials-for
   #:finds-fix-p))
```

Create `src/power.lisp`.  `z-test` compares two means with the normal approximation, which is fine for the hundreds of measurements a side that every experiment in this Project has; for a handful, use Student's t-distribution instead.

```lisp
;;;; src/power.lisp

(in-package #:libby)

;;; How big is the difference, how much noise is there, and so how many
;;; requests does an experiment need?

(defun log-times (times)
  "Return the logarithms of TIMES, a sequence of positive reals, as a vector: times multiply, so a fix that saves 5% moves every logarithm by the same amount."
  (map 'vector #'log times))

(defun pooled-sd (xs ys)
  "Return the standard deviation of XS and YS, each around its own mean."
  (let ((nx (length xs))
        (ny (length ys)))
    (sqrt (/ (+ (* (1- nx) (stat-generics:variance xs))
                (* (1- ny) (stat-generics:variance ys)))
             (+ nx ny -2)))))

(defun effect-size (xs ys)
  "Return Cohen's d for YS against XS: how far apart their means are, in standard deviations."
  (/ (- (stat-generics:mean ys) (stat-generics:mean xs))
     (pooled-sd xs ys)))

(defun normal-cdf (z)
  "Return the chance that a standard normal value is at most Z."
  (distributions:cdf (distributions:r-normal 0 1) z))

(defun z-test (xs ys)
  "Compare the means of the samples XS and YS, of a few hundred or more each.  Return the difference of YS's mean from XS's, its standard error, and the two-sided p-value: how often a difference at least this large would turn up by chance, if the two came from the same distribution."
  (let* ((difference (- (stat-generics:mean ys) (stat-generics:mean xs)))
         (error (sqrt (+ (/ (stat-generics:variance xs) (length xs))
                         (/ (stat-generics:variance ys) (length ys)))))
         (z (/ difference error)))
    (values difference error (* 2 (- 1 (normal-cdf (abs z)))))))

(defun trials-for (effect &key (alpha 0.05d0) (power 0.8d0))
  "Return how many requests each of two groups needs for a difference of EFFECT standard deviations to be found at level ALPHA with chance POWER, by the normal approximation."
  (let ((z-alpha (cl-falsify:normal-quantile (- 1 (/ alpha 2))))
        (z-power (cl-falsify:normal-quantile power)))
    (values (ceiling (* 2 (expt (/ (+ z-alpha z-power) effect) 2))))))

(defun finds-fix-p (n &key (seed 0) (measure #'log-times) (alpha 0.05d0))
  "Run an experiment with N requests to the old service and N to the fixed one, from SEED, and return true if a z-test on MEASURE of their times finds a difference at level ALPHA."
  (let ((old (serve-many (make-service :seed seed) n))
        (new (serve-many (make-service :seed (+ seed (expt 2 40)) :fixed t) n)))
    (< (nth-value 2 (z-test (funcall measure old) (funcall measure new))) alpha)))
```

Create `tests/power.lisp`:

```lisp
;;;; tests/power.lisp

(in-package #:libby/tests)

(def-suite power :in libby :description "Effect sizes, tests and sample sizes.")

(in-suite power)

(test effect-size-of-a-shift
  "Shifting every value by one standard deviation is an effect of 1."
  (let ((xs #(1d0 2d0 3d0 4d0 5d0)))
    (is (< (abs (- 1 (effect-size xs (map 'vector (lambda (x) (+ x (pooled-sd xs xs))) xs))))
           1d-12))))

(test classic-sample-size
  "A half standard deviation needs 63 a group at 5% and 80% power, as the normal approximation's textbook value."
  (is (= 63 (trials-for 0.5d0))))

(test z-test-on-identical-samples
  "Identical samples differ by nothing, with a p-value of 1."
  (multiple-value-bind (difference error p) (z-test #(1 2 3 4) #(1 2 3 4))
    (declare (ignore error))
    (is (zerop difference))
    (is (= 1 p))))
```

##### In the REPL

Take a pilot of two thousand requests a side, and measure the fix's effect size on the logarithms and on the raw times; then work out the effect size of the smallest speed-up worth finding, 5%, on each, and how many requests each needs; check the calculation by simulation, a hundred experiments of each size, on logarithms and on raw times; ask cl-falsify how many failure-free trials it takes to claim a failure rate below 1%; and make the check an experiment:

```lisp
(ql:quickload "libby")

(in-package :libby)

(defparameter *pilot-old* (serve-many (make-service :seed 21) 2000))

(defparameter *pilot-new* (serve-many (make-service :seed 22 :fixed t) 2000))

(effect-size (log-times *pilot-old*) (log-times *pilot-new*))

(effect-size *pilot-old* *pilot-new*)

(/ (log 0.95d0) (stat-generics:standard-deviation (log-times *pilot-old*)))

(/ (* 0.05d0 (stat-generics:mean *pilot-old*)) (stat-generics:standard-deviation *pilot-old*))

(trials-for 0.09d0)

(trials-for 0.09d0 :power 0.95d0)

(trials-for 0.04d0)

(loop for n in '(200 1000 2000 3000)
      collect (list n (loop for seed from 1 to 100
                            count (finds-fix-p n :seed (* seed 1000)))))

(loop for n in '(200 1000 2000 3000)
      collect (list n (loop for seed from 1 to 100
                            count (finds-fix-p n :seed (* seed 1000) :measure #'identity))))

(cl-falsify:trials-needed 1/100)

(in-package :cl-user)

(defpackage :trials
  (:use :cl :libby :cl-falsify))

(in-package :trials)

(defexperiment finds-the-fix
    (:claim "An experiment of N requests a side finds a 5% speed-up"
     :factors ((n '(500 2000)))
     :trials 100)
  (with-factors ((seed (integers 0 1000000000)))
    (expect (finds-fix-p n :seed seed))))

(run 'finds-the-fix :seed 4)

(in-package :cl-user)

(asdf:test-system "libby")
```

##### What You Should See

```
* (ql:quickload "libby")
To load "libby":
  Load 1 ASDF system:
    libby
; Loading "libby"
..................................................
[package libby]...
("libby")

* (in-package :libby)
#<PACKAGE "LIBBY">

* (defparameter *pilot-old* (serve-many (make-service :seed 21) 2000))
*PILOT-OLD*

* (defparameter *pilot-new* (serve-many (make-service :seed 22 :fixed t) 2000))
*PILOT-NEW*

* (effect-size (log-times *pilot-old*) (log-times *pilot-new*))
-0.0552916248376918d0

* (effect-size *pilot-old* *pilot-new*)
-0.047027152617074956d0

* (/ (log 0.95d0) (stat-generics:standard-deviation (log-times *pilot-old*)))
-0.09537706559894846d0

* (/ (* 0.05d0 (stat-generics:mean *pilot-old*)) (stat-generics:standard-deviation *pilot-old*))
0.04024557676158601d0

* (trials-for 0.09d0)
1938

* (trials-for 0.09d0 :power 0.95d0)
3209

* (trials-for 0.04d0)
9812

* (loop for n in '(200 1000 2000 3000)
        collect (list n (loop for seed from 1 to 100
                              count (finds-fix-p n :seed (* seed 1000)))))
((200 19) (1000 49) (2000 83) (3000 93))

* (loop for n in '(200 1000 2000 3000)
        collect (list n (loop for seed from 1 to 100
                              count (finds-fix-p n :seed (* seed 1000) :measure #'identity))))
((200 8) (1000 13) (2000 18) (3000 25))

* (cl-falsify:trials-needed 1/100)
299

* (in-package :cl-user)
#<PACKAGE "COMMON-LISP-USER">

* (defpackage :trials
    (:use :cl :libby :cl-falsify))
#<PACKAGE "TRIALS">

* (in-package :trials)
#<PACKAGE "TRIALS">

* (defexperiment finds-the-fix
      (:claim "An experiment of N requests a side finds a 5% speed-up"
       :factors ((n '(500 2000)))
       :trials 100)
    (with-factors ((seed (integers 0 1000000000)))
      (expect (finds-fix-p n :seed seed))))
FINDS-THE-FIX

* (run 'finds-the-fix :seed 4)
cl-falsify: 1 test, 200 trials: 0 passed, 1 failed, 0 errored, 0 exited, 0 skipped, 0 pending; seed 4; 0.136 s
Verdicts: 1 falsified, 0 flaky, 0 inconclusive, 0 corroborated
Falsified:
  FINDS-THE-FIX  An experiment of N requests a side finds a 5% speed-up
    76 of 200 trials failed; first in trial 1, seed 777013843319678591, with N = 500, SEED = 665934862
    (FINDS-FIX-P N :SEED SEED), with arguments 500 :SEED 665934862
    at N = 500: 64 of 100 trials failed; falsified
    at N = 2000: 12 of 100 trials failed; falsified
    factor N: Fisher's exact p = 1.6e-14
    replayed from its seed: failed the same way
#<REPORT 1 test: 0 passed, 1 failed>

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
 Did 18 checks.
    Pass: 18 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

The pilot measured an effect of 0.055 standard deviations, though the true one is about 0.095: a pilot is a small experiment, and its effect size is a noisy estimate, which is why the plan starts from the smallest effect worth finding instead.  At 5% and 80% power, that effect needs 1,938 requests a side on the logarithms; to be 95% sure of finding it, 3,209.  On the raw times, where the stalls make the standard deviation more than twice the mean, the same fix is an effect of 0.04, which needs 9,812.

The simulation agrees: with 2,000 requests a side, the test on logarithms found the fix 83 times in a hundred, and with 200, only 19 times, so an experiment of 200 would have missed a real improvement four times in five.  On raw times, even 3,000 requests a side found it only a quarter of the time.  The experiment says the same, with a verdict: at 500 requests, the claim that the fix will be found fails 64 times in a hundred, and at 2,000, twelve times, close to the 20% that 80% power promises.

`trials-needed` answers a different question, the one cl-falsify asks: how many trials with no failure at all you need before you can say, with 95% confidence, that something fails less than 1% of the time.  The answer, 299, is the *rule of three* in exact form: about three divided by the rate.

#### Stage 5: Controls and Randomization

Everything that changes during an experiment, other than the change you meant to make, can look like an effect.  Computers warm up: caches fill, the JIT compiler of whatever you're calling finishes its work, the operating system pages things in; and later, other things start up, the disk fills, or a backup runs.  So if you measure the old version first and the new one second, the new one gets the warm computer, and looks faster whether or not it is.

The cure is **randomization**, which R. A. Fisher made the foundation of experimental design: decide at random which trials get the change, so that nothing else can line up with it except by chance, and chance is what the statistics account for.  Three designs:

* **Sequential**, all of the old and then all of the new, which is what most people do.
* **Interleaved**, the same requests in a random order, so that the warm-up falls on both equally.
* **Paired**, each request run twice, once each way, in a random order, and compared with itself: the differences between requests cancel out, and only the difference between the versions is left.

Before trusting a design, run it as an **A/A test**: the same version against itself, where the right answer is no difference at all.  A design that finds one is broken, and you've learned that without having to believe anything about the fix.

The same ideas, at the scale of a company, are an **A/B test**: users, not requests, are assigned at random to the old version or the new one, and compared.  The catch is that the unit that was randomized is the unit that has to be analysed.  One user's requests are alike, as you found in Stage 3, so a test that treats every request as independent thinks that it has far more information than it does, and finds differences that aren't there.

##### In the File

Add `(:file "design")` after `(:file "power")` in both systems, and the new exports:

```lisp
   #:finds-fix-p
   ;; Designs
   #:bench
   #:make-bench
   #:shuffle
   #:run-sequential
   #:run-interleaved
   #:run-paired
   #:time-ratio
   #:ab-test
   #:request-level-p
   #:user-level-p))
```

Create `src/design.lisp`.  The bench is 20% slower when cold, and warms up over about two thousand requests.

```lisp
;;;; src/design.lisp

(in-package #:libby)

;;; A test bench that warms up: its caches fill as it serves, so the
;;; same request gets quicker the longer the bench has been running.
;;; Whatever runs first looks slow, fix or no fix.

(defclass bench ()
  ((served :initform 0 :accessor bench-served)
   (warm-up :initarg :warm-up :initform 2000 :reader bench-warm-up)
   (speed-up :initarg :speed-up :initform 0.95d0 :reader bench-speed-up))
  (:documentation "A test bench, 20% slower when cold, which warms up over about WARM-UP requests.  The fix takes SPEED-UP times as long."))

(defun make-bench (&key (warm-up 2000) (speed-up 0.95d0))
  "Return a cold test bench."
  (make-instance 'bench :warm-up warm-up :speed-up speed-up))

(defun request-work ()
  "Return how much work a random request needs: what it would take, in milliseconds, on a warm bench before the fix."
  (log-normal 40d0 0.5d0))

(defun bench-serve (bench fixed &optional (work (request-work)))
  "Serve a request needing WORK on BENCH, with the fix if FIXED is true, and return how long it took, in milliseconds."
  (let ((cold (+ 1 (* 0.2d0 (exp (- (/ (bench-served bench) (bench-warm-up bench))))))))
    (incf (bench-served bench))
    (* work
       cold
       (log-normal 1d0 0.1d0)
       (if (< (chance) 1/100) (+ 1 (/ (pareto 200d0 1.5d0) 40)) 1)
       (if fixed (bench-speed-up bench) 1))))

(defun shuffle (list)
  "Return a copy of LIST in a random order, every order equally likely."
  (coerce (simple-random-sample (coerce list 'vector) (length list)) 'list))

;;; Three designs for the same experiment

(defun run-sequential (bench n)
  "Serve N requests without the fix, then N with it.  Return the two lists of times."
  (values (loop repeat n collect (bench-serve bench nil))
          (loop repeat n collect (bench-serve bench t))))

(defun run-interleaved (bench n)
  "Serve N requests without the fix and N with it, in a random order.  Return the two lists of times."
  (let (old new)
    (dolist (fixed (shuffle (append (make-list n :initial-element nil)
                                    (make-list n :initial-element t))))
      (if fixed
          (push (bench-serve bench t) new)
          (push (bench-serve bench nil) old)))
    (values (nreverse old) (nreverse new))))

(defun run-paired (bench n)
  "Serve N requests each twice, without the fix and with it, in a random order each time.  Return the list of differences of their logarithms, fixed less old."
  (loop repeat n
        collect (let ((work (request-work)))
                  (if (< (chance) 1/2)
                      (let* ((old (bench-serve bench nil work))
                             (new (bench-serve bench t work)))
                        (- (log new) (log old)))
                      (let* ((new (bench-serve bench t work))
                             (old (bench-serve bench nil work)))
                        (- (log new) (log old)))))))

(defun time-ratio (old new)
  "Return how many times as long NEW's requests take as OLD's, as the ratio of their geometric means."
  (exp (- (stat-generics:mean (log-times new))
          (stat-generics:mean (log-times old)))))

;;; An A/B test: users, not requests, are assigned to the old or the new

(defun ab-test (users per-user &key (speed-up 0.95d0))
  "Split USERS users at random into two groups, the second getting the fix, and have each send PER-USER requests.  Each user's requests are alike: some users always ask for more.  Return two lists, one a group, of each user's list of times."
  (let ((bench (make-bench :warm-up 1 :speed-up speed-up))
        (a '())
        (b '()))
    (dolist (fixed (shuffle (loop for i below users collect (oddp i))))
      (let* ((habit (exp (normal 0d0 0.4d0)))
             (times (loop repeat per-user
                          collect (bench-serve bench fixed (* habit (request-work))))))
        (if fixed (push times b) (push times a))))
    (values a b)))

(defun request-level-p (a b)
  "Return the p-value of a z-test on the logarithms of every request in the groups A and B, as though each were independent."
  (nth-value 2 (z-test (log-times (reduce #'append a))
                       (log-times (reduce #'append b)))))

(defun user-level-p (a b)
  "Return the p-value of a z-test on each user's mean logarithm in the groups A and B: one number a user, the unit that was randomized."
  (flet ((user-means (group)
           (map 'vector (lambda (times) (stat-generics:mean (log-times times))) group)))
    (nth-value 2 (z-test (user-means a) (user-means b)))))
```

Create `tests/design.lisp`:

```lisp
;;;; tests/design.lisp

(in-package #:libby/tests)

(def-suite design :in libby :description "Benches, designs and A/B tests.")

(in-suite design)

(test bench-warms-up
  "The same work takes longer on a cold bench than a warm one, on average."
  (with-seed (31)
    (let ((bench (make-bench)))
      (let ((cold (loop repeat 200 collect (libby::bench-serve bench nil 40d0))))
        (loop repeat 20000 do (libby::bench-serve bench nil 40d0))
        (let ((warm (loop repeat 200 collect (libby::bench-serve bench nil 40d0))))
          (is (> (percentile cold 50) (* 1.1 (percentile warm 50)))))))))

(test designs-serve-every-request
  "Each design serves as many requests as asked."
  (with-seed (32)
    (multiple-value-bind (old new) (run-interleaved (make-bench) 50)
      (is (= 50 (length old) (length new))))
    (is (= 50 (length (run-paired (make-bench) 50))))))

(test ab-test-splits-users-evenly
  "An A/B test puts half the users in each group."
  (with-seed (33)
    (multiple-value-bind (a b) (ab-test 40 3)
      (is (= 20 (length a) (length b))))))
```

##### In the REPL

Estimate the fix's ratio of times with a sequential design, once and then two hundred times; run the same design as an A/A test; do both again, interleaved; estimate it with a paired design; run two hundred A/A tests as A/B tests of two hundred users, twenty requests each, and count how often each analysis finds a difference; and run the tests:

```lisp
(ql:quickload "libby")

(in-package :libby)

(with-seed (41)
  (multiple-value-call #'time-ratio (run-sequential (make-bench) 2000)))

(sampling-spread
 (lambda () (multiple-value-call #'time-ratio (run-sequential (make-bench) 2000))))

(sampling-spread
 (lambda () (multiple-value-call #'time-ratio (run-sequential (make-bench :speed-up 1) 2000))))

(sampling-spread
 (lambda () (multiple-value-call #'time-ratio (run-interleaved (make-bench) 2000))))

(sampling-spread
 (lambda () (multiple-value-call #'time-ratio (run-interleaved (make-bench :speed-up 1) 2000))))

(sampling-spread
 (lambda () (exp (stat-generics:mean (run-paired (make-bench) 2000)))))

(with-seed (42)
  (loop repeat 200
        for (a b) = (multiple-value-list (ab-test 200 20 :speed-up 1))
        count (< (request-level-p a b) 0.05) into by-request
        count (< (user-level-p a b) 0.05) into by-user
        finally (return (list by-request by-user))))

(in-package :cl-user)

(asdf:test-system "libby")
```

##### What You Should See

```
* (ql:quickload "libby")
To load "libby":
  Load 1 ASDF system:
    libby
; Loading "libby"
..................................................
[package libby]...
("libby")

* (in-package :libby)
#<PACKAGE "LIBBY">

* (with-seed (41)
    (multiple-value-call #'time-ratio (run-sequential (make-bench) 2000)))
0.8755631242068462d0

* (sampling-spread
   (lambda () (multiple-value-call #'time-ratio (run-sequential (make-bench) 2000))))
0.8840001727281817d0
0.015573342381673908d0

* (sampling-spread
   (lambda () (multiple-value-call #'time-ratio (run-sequential (make-bench :speed-up 1) 2000))))
0.930526497608613d0
0.016392991980709027d0

* (sampling-spread
   (lambda () (multiple-value-call #'time-ratio (run-interleaved (make-bench) 2000))))
0.950941903247687d0
0.01761526549169179d0

* (sampling-spread
   (lambda () (multiple-value-call #'time-ratio (run-interleaved (make-bench :speed-up 1) 2000))))
1.0009914771028277d0
0.018542384728096807d0

* (sampling-spread
   (lambda () (exp (stat-generics:mean (run-paired (make-bench) 2000)))))
0.9505415951314934d0
0.008743297709385088d0

* (with-seed (42)
    (loop repeat 200
          for (a b) = (multiple-value-list (ab-test 200 20 :speed-up 1))
          count (< (request-level-p a b) 0.05) into by-request
          count (< (user-level-p a b) 0.05) into by-user
          finally (return (list by-request by-user))))
(93 7)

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
 Did 22 checks.
    Pass: 22 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

The sequential design says that the fix takes 88% as long, a speed-up of 12%, more than twice the truth; and its A/A test says that the service is 7% faster than itself.  The bias is the warm-up, and it's the same size every time, which is why running the experiment again, or running it bigger, would only make you surer of the wrong answer.

Interleaved, the estimate is 0.951, the true 0.95, and the A/A test finds 1.001, nothing.  Paired, the estimate is the same, and half as variable, with a standard deviation of 0.009 instead of 0.018, since every request is compared with itself: a paired design of a thousand requests is as good as an interleaved one of four thousand, when you can run the same request twice.

In the A/B tests, where nothing changed, the analysis by request found a difference at 5% in 93 of 200, and the analysis by user, in 7, which is the 5% it promises, within the noise of two hundred tries.

#### Stage 6: What the Results Say

A p-value is the chance of seeing a difference at least as big as the one you saw, *if* the two versions were the same.  It isn't the chance that they're the same, or that the result was a fluke, and a small one doesn't mean that the difference is big, or that it matters: with enough data, a difference too small to care about has a tiny p-value.  And a large one doesn't mean that there's no difference.  It means that this experiment couldn't tell, which may be because there's nothing to find, or because the experiment was too small to find it.

A **confidence interval** says more, in the units you care about: the range of effects that the data is consistent with.  A 95% interval is one made by a method that, over many experiments, contains the true effect 95% of the time.  Its width says how precise the experiment was, and where it falls says what the data supports, once you've decided, before the experiment, how big a change has to be to matter.  That gives five kinds of answer, not two:

* The whole interval is faster than the smallest speed-up worth having: **faster, by enough to matter**.
* The whole interval is within the range that doesn't matter: **no difference that matters**, which is a positive finding, not the absence of one.
* The interval is faster than no change, but reaches into the range that doesn't matter: **faster, but perhaps not by enough to matter**.
* The same, slower.
* The interval reaches from faster to slower: **can't tell**, and more data is needed.

An interval is only as good as the assumptions behind it, so check those by simulation too: run the experiment many times on data with a known effect, and count how often the interval contains it, which is called its *coverage*.

For a fraction, such as the share of requests slower than 200 milliseconds, cl-falsify's `wilson-interval` gives Wilson's interval, which stays sensible when the fraction is near 0 or 1, as a fraction of slow requests always is.

##### In the File

Add `(:file "results")` after `(:file "design")` in both systems, and the new exports:

```lisp
   #:user-level-p
   ;; What the results say
   #:interval-of-mean
   #:ratio-interval
   #:paired-ratio-interval
   #:slow-fraction
   #:percent
   #:verdict
   #:coverage))
```

Create `src/results.lisp`:

```lisp
;;;; src/results.lisp

(in-package #:libby)

;;; Saying what the results say, and no more

(defun interval-of-mean (data &key (confidence 0.95d0))
  "Return the mean of DATA, a sequence of a few hundred or more reals, and the lower and upper limits of its confidence interval, by the normal approximation."
  (let* ((n (length data))
         (mean (stat-generics:mean data))
         (z (cl-falsify:normal-quantile (- 1 (/ (- 1 confidence) 2))))
         (half (* z (/ (stat-generics:standard-deviation data) (sqrt n)))))
    (values mean (- mean half) (+ mean half))))

(defun ratio-interval (old new &key (confidence 0.95d0))
  "Return how many times as long NEW's requests take as OLD's, as the ratio of their geometric means, and the limits of its confidence interval, from two independent samples of a few hundred or more each."
  (let* ((log-old (log-times old))
         (log-new (log-times new))
         (difference (- (stat-generics:mean log-new) (stat-generics:mean log-old)))
         (z (cl-falsify:normal-quantile (- 1 (/ (- 1 confidence) 2))))
         (error (sqrt (+ (/ (stat-generics:variance log-old) (length log-old))
                         (/ (stat-generics:variance log-new) (length log-new))))))
    (values (exp difference)
            (exp (- difference (* z error)))
            (exp (+ difference (* z error))))))

(defun paired-ratio-interval (differences &key (confidence 0.95d0))
  "Return the ratio of times, and the limits of its confidence interval, from DIFFERENCES, the differences of the logarithms of paired times, as RUN-PAIRED returns."
  (multiple-value-bind (mean lower upper)
      (interval-of-mean differences :confidence confidence)
    (values (exp mean) (exp lower) (exp upper))))

(defun slow-fraction (times threshold &key (confidence 0.95d0))
  "Return the fraction of TIMES over THRESHOLD, and the limits of Wilson's confidence interval for it."
  (let ((slow (count-if (lambda (time) (> time threshold)) times))
        (n (length times)))
    (multiple-value-bind (lower upper)
        (cl-falsify:wilson-interval slow n :confidence confidence)
      (values (/ slow n) lower upper))))

(defun percent (ratio)
  "Return how much faster, in percent, a RATIO of times means: positive for faster, negative for slower."
  (* 100 (- 1 ratio)))

(defun verdict (ratio lower upper &key (worth 0.02d0))
  "Return a sentence saying what a ratio of times, RATIO, with confidence limits LOWER and UPPER, supports, given that a change smaller than WORTH, as a fraction, isn't worth having either way."
  (let ((faster (- 1 worth))
        (slower (+ 1 worth)))
    (format nil "~a: ~,1f% faster, between ~,1f% and ~,1f%."
            (cond ((< upper faster) "Faster, by enough to matter")
                  ((> lower slower) "Slower, by enough to matter")
                  ((<= faster lower upper slower) "No difference that matters")
                  ((< upper 1) "Faster, but perhaps not by enough to matter")
                  ((> lower 1) "Slower, but perhaps not by enough to matter")
                  (t "Can't tell: more data is needed"))
            (percent ratio) (percent upper) (percent lower))))

(defun coverage (interval truth &key (repeats 200) (seed 1))
  "Return the fraction of REPEATS calls to INTERVAL, a function of no arguments that returns an estimate and the limits of its interval, whose interval contains TRUTH."
  (with-seed (seed)
    (/ (loop repeat repeats
             count (multiple-value-bind (estimate lower upper) (funcall interval)
                     (declare (ignore estimate))
                     (<= lower truth upper)))
       repeats)))
```

Create `tests/results.lisp`:

```lisp
;;;; tests/results.lisp

(in-package #:libby/tests)

(def-suite results :in libby :description "Intervals and verdicts.")

(in-suite results)

(test interval-is-around-the-mean
  "A confidence interval has the mean in its middle."
  (multiple-value-bind (mean lower upper) (interval-of-mean #(1d0 2d0 3d0 4d0 5d0))
    (is (= 3 mean))
    (is (< (abs (- (- mean lower) (- upper mean))) 1d-12))))

(test verdicts-say-what-the-interval-says
  "Each place an interval can fall gets its own verdict."
  (is (search "Faster, by enough" (verdict 0.9 0.88 0.92)))
  (is (search "No difference that matters" (verdict 1.0 0.99 1.01)))
  (is (search "Can't tell" (verdict 0.97 0.9 1.05)))
  (is (search "perhaps not by enough" (verdict 0.985 0.975 0.995))))

(test slow-fraction-counts
  "Two of four over the threshold is a half."
  (is (= 1/2 (slow-fraction '(1 5 10 20) 7))))
```

##### In the REPL

Run an interleaved experiment of two thousand requests a side, and get its interval, its verdict and its p-value; get the verdicts of a small experiment, and of a huge paired one of a fix that saves only half a percent; compare the fractions of slow requests; and check the coverage of three intervals, one of them for the mean of thirty stalls:

```lisp
(ql:quickload "libby")

(in-package :libby)

(defparameter *old* nil)

(defparameter *new* nil)

(with-seed (61)
  (multiple-value-setq (*old* *new*) (run-interleaved (make-bench) 2000))
  (length *old*))

(ratio-interval *old* *new*)

(multiple-value-call #'verdict (ratio-interval *old* *new*))

(z-test (log-times *old*) (log-times *new*))

(with-seed (62)
  (multiple-value-call #'verdict
    (multiple-value-call #'ratio-interval (run-interleaved (make-bench) 200))))

(with-seed (63)
  (multiple-value-call #'verdict
    (paired-ratio-interval (run-paired (make-bench :speed-up 0.995d0) 100000))))

(slow-fraction *old* 200)

(slow-fraction *new* 200)

(coverage (lambda ()
            (multiple-value-call #'ratio-interval (run-interleaved (make-bench) 2000)))
          0.95d0)

(coverage (lambda ()
            (multiple-value-call #'ratio-interval (run-sequential (make-bench) 2000)))
          0.95d0)

(coverage (lambda ()
            (interval-of-mean (loop repeat 30 collect (pareto 200d0 1.5d0))))
          600d0)

(in-package :cl-user)

(asdf:test-system "libby")
```

##### What You Should See

```
* (ql:quickload "libby")
To load "libby":
  Load 1 ASDF system:
    libby
; Loading "libby"
..................................................
[package libby]....
("libby")

* (in-package :libby)
#<PACKAGE "LIBBY">

* (defparameter *old* nil)
*OLD*

* (defparameter *new* nil)
*NEW*

* (with-seed (61)
    (multiple-value-setq (*old* *new*) (run-interleaved (make-bench) 2000))
    (length *old*))
2000

* (ratio-interval *old* *new*)
0.9242233354737782d0
0.8930738671785307d0
0.9564592641512358d0

* (multiple-value-call #'verdict (ratio-interval *old* *new*))
"Faster, by enough to matter: 7.6% faster, between 4.4% and 10.7%."

* (z-test (log-times *old*) (log-times *new*))
-0.0788015314882129d0
0.017492388790676d0
6.6402967950907055d-6

* (with-seed (62)
    (multiple-value-call #'verdict
      (multiple-value-call #'ratio-interval (run-interleaved (make-bench) 200))))
"Can't tell: more data is needed: 6.3% faster, between -5.3% and 16.6%."

* (with-seed (63)
    (multiple-value-call #'verdict
      (paired-ratio-interval (run-paired (make-bench :speed-up 0.995d0) 100000))))
"No difference that matters: 0.6% faster, between 0.4% and 0.8%."

* (slow-fraction *old* 200)
27/2000
0.009294493997659237d0
0.019570793006999862d0

* (slow-fraction *new* 200)
3/500
0.003435594376936235d0
0.01045844833694166d0

* (coverage (lambda ()
              (multiple-value-call #'ratio-interval (run-interleaved (make-bench) 2000)))
            0.95d0)
191/200

* (coverage (lambda ()
              (multiple-value-call #'ratio-interval (run-sequential (make-bench) 2000)))
            0.95d0)
3/200

* (coverage (lambda ()
              (interval-of-mean (loop repeat 30 collect (pareto 200d0 1.5d0))))
            600d0)
131/200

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
 Did 29 checks.
    Pass: 29 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

The experiment estimates a speed-up of 7.6%, between 4.4% and 10.7%, which contains the true 5%, and is all above 2%, the smallest speed-up worth having: faster, by enough to matter.  Its p-value is 0.0000066, which says only that the two versions very probably differ; the interval says by how much.

With two hundred requests a side, the interval runs from 5.3% slower to 16.6% faster: it can't tell, and that's the honest summary, not *no effect*.  With a hundred thousand pairs, a fix that saves half a percent is measured very precisely, between 0.4% and 0.8%, with a p-value too small to print, and it doesn't matter.  Both of those would be reported as a single word by anyone who only looked at the p-value, and both words would be wrong.

The fractions of slow requests overlap: 1.35% before, between 0.93% and 1.96%, and 0.6% after, between 0.34% and 1.05%.  That looks like an improvement, and may be one, but it isn't shown by these intervals, and two thousand requests can't say much about a thing that happens to one request in a hundred.

The interleaved design's intervals contain the truth 191 times in 200, 95.5%, as they should.  The sequential design's, 3 times: each of its intervals is narrow and confident and in the wrong place, since no interval can correct for a bias in the design.  And the interval for the mean of thirty stalls, built on the normal approximation, contains the true mean, 600, only 65.5% of the time, since, as Stage 2 found, those means are nowhere near normal.

#### Stage 7: The Traps

Every trap in this stage is sprung on data where nothing has changed, so every finding is false, and counting them gives each trap's *false-finding rate*: how often it will tell you something that isn't so.  A test at 5% should be wrong 5% of the time.

* **Many comparisons.**  Test twenty metrics, and the chance that at least one of them looks significant at 5% by chance is 1 - 0.95<sup>20</sup>, about 64%.  Report that one, and you've reported noise.  Sture Holm's step-down adjustment, which cl-falsify gives as `holm-adjust`, raises each p-value enough to keep the chance of *any* false finding at 5%, and is never worse than the better-known adjustment of Carlo Emilio Bonferroni, which multiplies them all by the number of tests.
* **Peeking.**  Look at the results every so often, and stop when they look significant, and the test gets many chances to be fooled: the p-value wanders as the data comes in, and sooner or later it dips below 5%.  Decide the size in advance, as in Stage 4, and look only at the end; or use a *sequential* test, designed for looking as you go, which A/B testing platforms now offer.
* **Regression to the mean.**  Measure fifty endpoints, pick the five slowest, fix them, and measure again, and they'll be faster, whether or not the fix did anything: they were picked for being slow, and some of them were slow by chance, which doesn't happen twice.  Francis Galton found it in the heights of parents and children, in 1886.  The cure is a control: pick the slowest, and fix only half of them, chosen at random.
* **Confounding.**  A fix rolled out first to the new servers, which are faster anyway, looks like it made them faster.  The rollout is *correlated* with speed, through a third thing, the **confounder**, that causes both.  Comparing within each kind of server takes out that confounder, if you know about it; randomizing who gets the fix takes out every confounder, including the ones you don't know about, which is why randomized experiments are the standard for claims about causes.

`false-finding-rate` runs a trap five hundred times, and gives Wilson's interval for its rate, so that you can see how much of the rate itself is noise.

##### In the File

Add `(:file "traps")` after `(:file "results")` in both systems, and the new exports:

```lisp
   #:coverage
   ;; The traps
   #:false-finding-rate
   #:many-metrics
   #:peeking
   #:regression-to-the-mean
   #:confounded-rollout))
```

Create `src/traps.lisp`:

```lisp
;;;; src/traps.lisp

(in-package #:libby)

;;; The traps, each sprung on data where nothing has changed.  Any
;;; "finding" here is false, so how often each one finds something is
;;; its false-finding rate.

(defun false-finding-rate (finding &key (repeats 500) (seed 1))
  "Call FINDING, a function of no arguments that returns true when an experiment finds something, REPEATS times, and return the fraction that did, with the limits of Wilson's 95% interval for it."
  (with-seed (seed)
    (let ((found (loop repeat repeats count (funcall finding))))
      (multiple-value-bind (lower upper) (cl-falsify:wilson-interval found repeats)
        (values (/ found repeats) lower upper)))))

(defun a-a-p (n)
  "Return the p-value of a z-test comparing the logarithms of two samples of N times from the same service."
  (flet ((sample ()
           (loop repeat n collect (log-normal 40d0 0.5d0))))
    (nth-value 2 (z-test (log-times (sample)) (log-times (sample))))))

(defun many-metrics (metrics n &key holm)
  "Compare METRICS metrics, none of which changed, with N measurements a side each, and return true if any looks significant at 5%: after Holm's adjustment for testing many, if HOLM is true."
  (let ((ps (loop repeat metrics collect (a-a-p n))))
    (some (lambda (p) (< p 0.05d0))
          (if holm (cl-falsify:holm-adjust ps) ps))))

(defun peeking (n step)
  "Run an A/A test that looks at its results after every STEP measurements a side, up to N, and stops as soon as the difference looks significant at 5%.  Return true if it ever does."
  (let ((old '())
        (new '()))
    (loop for done from step to n by step
          do (loop repeat step
                   do (push (log (log-normal 40d0 0.5d0)) old)
                      (push (log (log-normal 40d0 0.5d0)) new))
          thereis (< (nth-value 2 (z-test old new)) 0.05d0))))

(defun regression-to-the-mean (&key (endpoints 50) (n 100) (worst 5))
  "Measure N requests to each of ENDPOINTS endpoints, whose medians differ a little, pick the WORST slowest, change nothing, and measure them again.  Return how many times as long their second measurement took as their first."
  (let* ((medians (loop repeat endpoints collect (log-normal 40d0 0.05d0)))
         (measure (lambda (median)
                    (exp (stat-generics:mean
                          (loop repeat n
                                collect (+ (log (log-normal median 0.5d0))
                                           (if (< (chance) 1/100) (log 6d0) 0d0)))))))
         (first (mapcar (lambda (median) (cons median (funcall measure median))) medians))
         (slowest (subseq (sort first #'> :key #'cdr) 0 worst)))
    (exp (stat-generics:mean
          (mapcar (lambda (pair)
                    (- (log (funcall measure (car pair))) (log (cdr pair))))
                  slowest)))))

(defun confounded-rollout (n &key (speed-up 1))
  "Roll a fix out to most of the new, faster servers and few of the old ones, serve N requests on each kind of server with and without it, and compare.  Return the ratio of times with the fix to without it, comparing everything at once, and the ratio comparing within each kind of server."
  (let ((groups '()))
    (dolist (server '((:new 0.85d0 9/10) (:old 1d0 1/10)))
      (destructuring-bind (kind speed share) server
        (let ((fixed '())
              (unfixed '()))
          (loop repeat (* 2 n)
                for time = (* speed (log-normal 40d0 0.5d0))
                do (if (< (chance) share)
                       (push (* speed-up time) fixed)
                       (push time unfixed)))
          (push (list kind unfixed fixed) groups))))
    (values (time-ratio (reduce #'append groups :key #'second)
                        (reduce #'append groups :key #'third))
            (exp (/ (loop for (nil unfixed fixed) in groups
                          sum (log (time-ratio unfixed fixed)))
                    (length groups))))))
```

Create `tests/traps.lisp`:

```lisp
;;;; tests/traps.lisp

(in-package #:libby/tests)

(def-suite traps :in libby :description "The traps, sprung on null data.")

(in-suite traps)

(test one-test-is-wrong-one-time-in-twenty
  "A single A/A test at 5% finds something about 5% of the time."
  (multiple-value-bind (rate lower upper)
      (false-finding-rate (lambda () (< (libby::a-a-p 100) 0.05d0)) :repeats 1000 :seed 71)
    (declare (ignore rate))
    (is (<= lower 0.05d0 upper))))

(test holm-keeps-the-rate-down
  "Holm's adjustment keeps the chance of any false finding among 20 metrics near 5%."
  (is (< (false-finding-rate (lambda () (many-metrics 20 50 :holm t)) :repeats 300 :seed 72)
         0.1d0)))

(test stratifying-undoes-the-confounder
  "Within each kind of server, a fix that does nothing shows no difference."
  (with-seed (73)
    (multiple-value-bind (naive within) (confounded-rollout 20000)
      (is (< naive 0.95d0))
      (is (< 0.98d0 within 1.02d0)))))
```

##### In the REPL

Spring each trap: one metric, twenty, and twenty with Holm's adjustment; an A/A test looked at once, at the end, and one looked at every fifty requests; the five slowest endpoints, measured again; and a confounded rollout of a fix that does nothing, and of one that saves 5%.  Then make peeking a cl-falsify test, once drawing its chance from Libby's generator, and once from the trial's seed; and run the tests:

```lisp
(ql:quickload "libby")

(in-package :libby)

(false-finding-rate (lambda () (many-metrics 1 200)))

(false-finding-rate (lambda () (many-metrics 20 200)))

(false-finding-rate (lambda () (many-metrics 20 200 :holm t)))

(false-finding-rate (lambda () (peeking 2000 2000)))

(false-finding-rate (lambda () (peeking 2000 50)))

(with-seed (74) (regression-to-the-mean))

(sampling-spread #'regression-to-the-mean :repeats 100)

(with-seed (75) (confounded-rollout 5000))

(with-seed (76) (confounded-rollout 5000 :speed-up 0.95d0))

(in-package :cl-user)

(defpackage :trials
  (:use :cl :libby :cl-falsify))

(in-package :trials)

(deftest peeking-finds-nothing
    (:claim "An A/A test, checked every 50 requests, finds nothing" :trials 200)
  (expect (not (peeking 1000 50))))

(run 'peeking-finds-nothing :seed 7)

(deftest peeking-finds-nothing
    (:claim "An A/A test, checked every 50 requests, finds nothing" :trials 200)
  (with-factors ((seed (integers 0 1000000000)))
    (with-seed (seed)
      (expect (not (peeking 1000 50))))))

(run 'peeking-finds-nothing :seed 7)

(in-package :cl-user)

(asdf:test-system "libby")
```

##### What You Should See

```
* (ql:quickload "libby")
To load "libby":
  Load 1 ASDF system:
    libby
; Loading "libby"
..................................................
[package libby]....
("libby")

* (in-package :libby)
#<PACKAGE "LIBBY">

* (false-finding-rate (lambda () (many-metrics 1 200)))
33/500
0.04737852635977388d0
0.0912394011608535d0

* (false-finding-rate (lambda () (many-metrics 20 200)))
16/25
0.597006617075836d0
0.6808585675949294d0

* (false-finding-rate (lambda () (many-metrics 20 200 :holm t)))
7/125
0.03902562068315149d0
0.0797447936467069d0

* (false-finding-rate (lambda () (peeking 2000 2000)))
7/100
0.0507597429450181d0
0.09579718985191686d0

* (false-finding-rate (lambda () (peeking 2000 50)))
31/100
0.2710389112735686d0
0.3518583381018213d0

* (with-seed (74) (regression-to-the-mean))
0.9295678426862407d0

* (sampling-spread #'regression-to-the-mean :repeats 100)
0.9338246939253129d0
0.027625252274171952d0

* (with-seed (75) (confounded-rollout 5000))
0.8760739408712077d0
1.011517249807955d0

* (with-seed (76) (confounded-rollout 5000 :speed-up 0.95d0))
0.8337041410163586d0
0.9456766204330224d0

* (in-package :cl-user)
#<PACKAGE "COMMON-LISP-USER">

* (defpackage :trials
    (:use :cl :libby :cl-falsify))
#<PACKAGE "TRIALS">

* (in-package :trials)
#<PACKAGE "TRIALS">

* (deftest peeking-finds-nothing
      (:claim "An A/A test, checked every 50 requests, finds nothing" :trials 200)
    (expect (not (peeking 1000 50))))
PEEKING-FINDS-NOTHING

* (run 'peeking-finds-nothing :seed 7)
cl-falsify: 1 test, 200 trials: 0 passed, 1 failed, 0 errored, 0 exited, 0 skipped, 0 pending; seed 7; 0.220 s
Verdicts: 0 falsified, 1 flaky, 0 inconclusive, 0 corroborated
Flaky:
  PEEKING-FINDS-NOTHING  An A/A test, checked every 50 requests, finds nothing
    64 of 200 trials failed; first in trial 0, seed 17552310931497631744
    (NOT (PEEKING 1000 50)), with arguments T
    failure rate 32% (95% interval 26% to 39%)
    replayed from its seed: passed
#<REPORT 1 test: 0 passed, 1 failed>

* (deftest peeking-finds-nothing
      (:claim "An A/A test, checked every 50 requests, finds nothing" :trials 200)
    (with-factors ((seed (integers 0 1000000000)))
      (with-seed (seed)
        (expect (not (peeking 1000 50))))))
PEEKING-FINDS-NOTHING

* (run 'peeking-finds-nothing :seed 7)
cl-falsify: 1 test, 200 trials: 0 passed, 1 failed, 0 errored, 0 exited, 0 skipped, 0 pending; seed 7; 0.242 s
Verdicts: 1 falsified, 0 flaky, 0 inconclusive, 0 corroborated
Falsified:
  PEEKING-FINDS-NOTHING  An A/A test, checked every 50 requests, finds nothing
    49 of 200 trials failed; first in trial 0, seed 17552310931497631744, with SEED = 648832855
    (NOT (PEEKING 1000 50)), with arguments T
    replayed from its seed: failed the same way
#<REPORT 1 test: 0 passed, 1 failed>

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
 Did 33 checks.
    Pass: 33 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

One metric finds something 6.6% of the time, which is 5%, within its interval; twenty metrics, 64%, as the arithmetic said; and twenty with Holm's adjustment, 5.6%.

An A/A test looked at once is wrong 7% of the time, which is 5%, within the noise of a hundred tries; looked at forty times, and stopped at the first significant result, it's wrong 31% of the time, six times as often, with nothing in the data to show it.

The five slowest endpoints, measured again with nothing changed, took 93% as long: a 7% improvement from doing nothing, about what a real fix might promise, and it's there in every one of a hundred repeats, with a standard deviation of under 3%.

The fix that does nothing, rolled out mostly to the fast new servers, takes 88% as long as the old one, compared over everything; compared within each kind of server, 101%, nothing, as it should.  The fix that saves 5% looks like 17% over everything, and 5.4% within each kind.  A confounded comparison doesn't only invent effects; it inflates the real ones.

The first version of the cl-falsify test is *flaky*, not falsified: its failing trial passed when it was replayed from its seed, because `peeking` draws its chance from Libby's generator, which the trial's seed doesn't control, just as Exercise 1.20.18's documentation warned.  The second version draws a seed as a factor, and runs `peeking` with it, so the trial's seed decides everything; now the failure replays the same way, and the verdict is *falsified*, with 49 false findings in 200.

#### Stage 8: Big Data

Everything so far has kept its data in a list, and sorted it to find a percentile.  That stops working when the data is a week of logs from a thousand servers: too big for memory, arriving faster than you can store it, and spread over many machines.  The answer is to summarize it in one pass, as it goes by, in a fixed amount of memory, with summaries that can be made separately on each machine, or each core, and combined afterwards.  Four of them:

* **Welford's method** keeps a running count, mean, and sum of squared differences from the mean, and updates them with each value.  The textbook shortcut, the sum of the squares less the square of the sum, over the count, gives the same answer in exact arithmetic, and in floating point it subtracts two enormous, nearly equal numbers, and loses every digit.  Two of Welford's summaries combine exactly, by the formula of Chan, Golub and LeVeque.  In Lisp, you can check both against the exact answer, since every float is a rational, and rationals never round.
* **Reservoir sampling** keeps a random sample of fixed size from a stream of unknown length: keep the first *k*, and then keep the *n*th value with chance *k*/*n*, in place of one chosen at random.  Every value in the stream ends up in the sample with the same chance, which is Algorithm R, from Donald Knuth's *Seminumerical Algorithms*.  A sample is fine for a median, and hopeless for a 99.9th percentile, since a sample of a thousand has one value beyond it.
* A **t-digest**, by Ted Dunning and Otmar Ertl, summarizes a distribution as a list of *centroids*, each a mean and a count, kept small near the tails and allowed to grow in the middle, by a *scale function* that changes fastest near 0 and 1.  Percentiles near the tails are what matter for times, and the t-digest keeps those most accurately, in about as many centroids as its *compression*, whatever the amount of data.  Two digests combine by merging their centroids.
* **HyperLogLog**, by Philippe Flajolet, Éric Fusy, Olivier Gandouet and Frédéric Meunier, counts distinct things, such as users, in a few kilobytes: hash each one, use the first bits of the hash to pick one of *m* registers, and keep in each register the longest run of leading zeros it's seen in the rest.  A run of *r* zeros turns up about once in 2<sup>*r*</sup> distinct hashes, so the registers together estimate how many there were, with a typical error of 1.04 divided by the square root of *m*; two counters combine by taking the larger of each pair of registers.  The hash has to mix its bits well, so Libby uses SplitMix64's finalizer, on the integer users' identifiers.

A *sketch* puts three of them together, for a stream of requests.  With lparallel, as in Chapter 2.9, each worker makes a sketch of its part of the stream, from its own seed, and `preduce` combines them.

##### In the File

Add `"lparallel"` to the system's dependencies, `(:file "streams")` after `(:file "traps")` in both systems, and the new exports:

```lisp
   #:confounded-rollout
   ;; One pass over a stream
   #:running
   #:make-running
   #:add-value
   #:running-count
   #:running-mean
   #:running-variance
   #:combine-running
   #:naive-variance
   #:exact-variance
   #:make-reservoir
   #:reservoir-add
   #:reservoir-sample
   #:make-digest
   #:digest-add
   #:digest-combine
   #:digest-percentile
   #:digest-centroids
   #:make-counter
   #:counter-add
   #:counter-estimate
   #:counter-combine
   #:make-sketch
   #:sketch-running
   #:sketch-digest
   #:sketch-users
   #:sketch-add
   #:sketch-combine
   #:sketch-stream
   #:sketch-in-parallel))
```

Create `src/streams.lisp`:

```lisp
;;;; src/streams.lisp

(in-package #:libby)

;;; Too much data to keep: summaries made in one pass, in bounded
;;; memory, that can be made in pieces and combined.

;;; The mean and variance, by Welford's method

(defstruct (running (:constructor make-running ()))
  "The count, mean, and sum of squared differences from the mean of the values seen so far."
  (count 0)
  (mean 0d0)
  (m2 0d0))

(defun add-value (running x)
  "Add X to RUNNING, and return RUNNING: Welford's update, which never subtracts two large, nearly equal numbers."
  (let ((delta (- x (running-mean running))))
    (incf (running-count running))
    (incf (running-mean running) (/ delta (running-count running)))
    (incf (running-m2 running) (* delta (- x (running-mean running))))
    running))

(defun running-variance (running)
  "Return the sample variance of the values in RUNNING."
  (/ (running-m2 running) (1- (running-count running))))

(defun combine-running (a b)
  "Return a new summary of the values in both A and B, by Chan, Golub and LeVeque's formula."
  (let* ((n (+ (running-count a) (running-count b)))
         (delta (- (running-mean b) (running-mean a)))
         (result (make-running)))
    (setf (running-count result) n
          (running-mean result) (+ (running-mean a)
                                   (* delta (/ (running-count b) n)))
          (running-m2 result) (+ (running-m2 a) (running-m2 b)
                                 (* delta delta (/ (* (running-count a) (running-count b)) n))))
    result))

(defun naive-variance (data)
  "Return the sample variance of DATA from one pass of sums and sums of squares: the textbook shortcut, which loses every digit when the values are large and close together."
  (let ((n 0) (sum 0d0) (squares 0d0))
    (map nil (lambda (x) (incf n) (incf sum x) (incf squares (* x x))) data)
    (/ (- squares (/ (* sum sum) n)) (1- n))))

(defun exact-variance (data)
  "Return the sample variance of DATA exactly, as a rational: every float is a rational, and Lisp's rationals never round."
  (let* ((values (map 'list #'rational data))
         (n (length values))
         (mean (/ (reduce #'+ values) n)))
    (/ (reduce #'+ values :key (lambda (x) (expt (- x mean) 2))) (1- n))))

;;; A sample of fixed size from a stream of any length

(defstruct (reservoir (:constructor %make-reservoir))
  "A uniform random sample of the values seen so far, of at most SIZE."
  size
  (seen 0)
  items)

(defun make-reservoir (size)
  "Return an empty reservoir that keeps SIZE values."
  (%make-reservoir :size size :items (make-array size)))

(defun reservoir-add (reservoir x)
  "Offer X to RESERVOIR, by Algorithm R: keep the first SIZE, then keep the Nth value seen with chance SIZE/N, in place of one chosen at random."
  (let ((seen (incf (reservoir-seen reservoir)))
        (size (reservoir-size reservoir)))
    (if (<= seen size)
        (setf (aref (reservoir-items reservoir) (1- seen)) x)
        (let ((j (chance-below seen)))
          (when (< j size)
            (setf (aref (reservoir-items reservoir) j) x))))
    reservoir))

(defun reservoir-sample (reservoir)
  "Return the values RESERVOIR holds, as a vector."
  (subseq (reservoir-items reservoir) 0 (min (reservoir-seen reservoir)
                                             (reservoir-size reservoir))))

;;; Percentiles in bounded memory: a merging t-digest

(defstruct (digest (:constructor %make-digest))
  "Dunning and Ertl's merging t-digest: CENTROIDS, a vector of (MEAN . WEIGHT), sorted by mean, small near the tails and large in the middle, and values not yet merged in BUFFER."
  (compression 100)
  (centroids (make-array 0 :adjustable t :fill-pointer t))
  (buffer (make-array 0 :adjustable t :fill-pointer t))
  (count 0))

(defun make-digest (&key (compression 100))
  "Return an empty t-digest: COMPRESSION bounds how many centroids it keeps, about COMPRESSION of them."
  (%make-digest :compression compression))

(defun digest-scale (q compression)
  "Return the t-digest's k1 scale at the fraction Q: it changes fastest near 0 and 1, so centroids there stay small."
  (* (/ compression (* 2 pi)) (asin (- (* 2 (max 0 (min 1 q))) 1))))

(defun digest-merge (digest)
  "Merge DIGEST's buffer into its centroids, joining neighbours while the scale allows."
  (let ((points (sort (concatenate 'vector (digest-centroids digest)
                                   (map 'vector (lambda (x) (cons x 1)) (digest-buffer digest)))
                      #'< :key #'car))
        (total (digest-count digest))
        (compression (digest-compression digest))
        (merged (make-array 0 :adjustable t :fill-pointer t))
        (before 0))
    (when (plusp (length points))
      (let ((current (copy-list (aref points 0)))
            (limit (digest-scale 0 compression)))
        (setf limit (+ limit 1))
        (loop for i from 1 below (length points)
              for (mean . weight) = (aref points i)
              for q = (/ (+ before (cdr current) weight) total)
              do (if (<= (digest-scale q compression) limit)
                     (setf (car current) (/ (+ (* (car current) (cdr current)) (* mean weight))
                                            (+ (cdr current) weight))
                           (cdr current) (+ (cdr current) weight))
                     (progn
                       (incf before (cdr current))
                       (vector-push-extend current merged)
                       (setf limit (+ 1 (digest-scale (/ before total) compression))
                             current (cons mean weight)))))
        (vector-push-extend current merged)))
    (setf (digest-centroids digest) merged
          (digest-buffer digest) (make-array 0 :adjustable t :fill-pointer t))
    digest))

(defun digest-add (digest x)
  "Add X to DIGEST, merging when its buffer is full."
  (vector-push-extend x (digest-buffer digest))
  (incf (digest-count digest))
  (when (>= (length (digest-buffer digest)) (* 5 (digest-compression digest)))
    (digest-merge digest))
  digest)

(defun digest-combine (a b)
  "Return a new digest of the values in both A and B."
  (digest-merge a)
  (digest-merge b)
  (let ((result (make-digest :compression (digest-compression a))))
    (setf (digest-centroids result)
          (let ((all (make-array 0 :adjustable t :fill-pointer t)))
            (loop for c across (digest-centroids a) do (vector-push-extend (copy-list c) all))
            (loop for c across (digest-centroids b) do (vector-push-extend (copy-list c) all))
            all)
          (digest-count result) (+ (digest-count a) (digest-count b)))
    (digest-merge result)))

(defun digest-percentile (digest p)
  "Return DIGEST's estimate of the Pth percentile, interpolating between the centres of neighbouring centroids."
  (digest-merge digest)
  (let* ((centroids (digest-centroids digest))
         (target (* (/ p 100) (digest-count digest))))
    (loop with before = 0
          for i from 0 below (length centroids)
          for (mean . weight) = (aref centroids i)
          for centre = (+ before (/ weight 2))
          do (when (<= target centre)
               (if (zerop i)
                   (return mean)
                   (destructuring-bind (last-mean . last-weight) (aref centroids (1- i))
                     (let ((last-centre (- before (/ last-weight 2))))
                       (return (+ last-mean (* (- mean last-mean)
                                               (/ (- target last-centre)
                                                  (- centre last-centre)))))))))
             (incf before weight)
          finally (return (car (aref centroids (1- (length centroids))))))))

;;; Counting distinct things: HyperLogLog

(defun mix64 (x)
  "Return a 64-bit hash of the integer X, by SplitMix64's finalizer: every bit of the result depends on every bit of X."
  (let* ((x (ldb (byte 64 0) x))
         (x (ldb (byte 64 0) (* (logxor x (ash x -30)) #xBF58476D1CE4E5B9)))
         (x (ldb (byte 64 0) (* (logxor x (ash x -27)) #x94D049BB133111EB))))
    (logxor x (ash x -31))))

(defstruct (counter (:constructor %make-counter))
  "Flajolet, Fusy, Gandouet and Meunier's HyperLogLog: 2^BITS registers, each the most leading zeros seen, plus one, among the hashes sent to it."
  bits
  registers)

(defun make-counter (&key (bits 12))
  "Return an empty HyperLogLog counter with 2^BITS registers: its typical error is 1.04/sqrt(2^BITS)."
  (%make-counter :bits bits
                 :registers (make-array (expt 2 bits) :element-type '(unsigned-byte 8)
                                                      :initial-element 0)))

(defun counter-add (counter item)
  "Count ITEM, an integer, in COUNTER."
  (let* ((bits (counter-bits counter))
         (hash (mix64 item))
         (index (ldb (byte bits (- 64 bits)) hash))
         (rest (ldb (byte (- 64 bits) 0) hash))
         (rank (- (- 64 bits) (integer-length rest) -1)))
    (setf (aref (counter-registers counter) index)
          (max rank (aref (counter-registers counter) index)))
    counter))

(defun counter-estimate (counter)
  "Return COUNTER's estimate of how many distinct items it has seen, with the linear counting correction for small counts."
  (let* ((m (length (counter-registers counter)))
         (alpha (/ 0.7213d0 (+ 1 (/ 1.079d0 m))))
         (raw (/ (* alpha m m)
                 (loop for r across (counter-registers counter) sum (expt 2d0 (- r)))))
         (zeros (count 0 (counter-registers counter))))
    (round (if (and (<= raw (* 5/2 m)) (plusp zeros))
               (* m (log (/ m zeros)))
               raw))))

(defun counter-combine (a b)
  "Return a counter of the items in both A and B: the larger of each pair of registers."
  (%make-counter :bits (counter-bits a)
                 :registers (map '(vector (unsigned-byte 8)) #'max
                                 (counter-registers a) (counter-registers b))))

;;; All three, over a stream of requests, in pieces across cores

(defstruct (sketch (:constructor make-sketch
                       (&aux (running (make-running))
                             (digest (make-digest))
                             (users (make-counter)))))
  "What Libby keeps about a stream of requests: the running mean and variance of their times, a t-digest of their times, and a count of the distinct users who sent them."
  running
  digest
  users)

(defun sketch-add (sketch time user)
  "Add a request that took TIME and came from USER to SKETCH."
  (add-value (sketch-running sketch) time)
  (digest-add (sketch-digest sketch) time)
  (counter-add (sketch-users sketch) user)
  sketch)

(defun sketch-combine (a b)
  "Return a sketch of the requests in both A and B."
  (let ((result (make-sketch)))
    (setf (sketch-running result) (combine-running (sketch-running a) (sketch-running b))
          (sketch-digest result) (digest-combine (sketch-digest a) (sketch-digest b))
          (sketch-users result) (counter-combine (sketch-users a) (sketch-users b)))
    result))

(defun sketch-stream (count &key (seed 0) (users 1000000))
  "Return a sketch of COUNT requests from a simulated stream, drawn from SEED, from up to USERS users, some much busier than others."
  (let ((service (make-service :seed seed))
        (sketch (make-sketch)))
    (with-seed ((+ seed (expt 2 50)))
      (loop repeat count
            do (sketch-add sketch (serve service)
                           (floor (* users (expt (chance) 3))))))
    sketch))

(defun sketch-in-parallel (count pieces &key (seed 0))
  "Return a sketch of COUNT requests made in PIECES pieces, each from its own seed, on lparallel's workers, and combined."
  (lparallel:preduce #'sketch-combine
                     (lparallel:pmap 'vector
                                     (lambda (i)
                                       (sketch-stream (floor count pieces) :seed (+ seed i)))
                                     (loop for i from 0 below pieces collect i))))
```

Create `tests/streams.lisp`:

```lisp
;;;; tests/streams.lisp

(in-package #:libby/tests)

(def-suite streams :in libby :description "One-pass summaries.")

(in-suite streams)

(defun close-p (a b tolerance)
  "True if A and B differ by at most TOLERANCE of B."
  (<= (abs (- a b)) (* tolerance (abs b))))

(test welford-matches-the-exact-variance
  "Welford's variance of large, close values matches the exact one, where the shortcut doesn't."
  (with-seed (81)
    (let* ((data (loop repeat 10000 collect (+ 1d9 (normal 0d0 1d0))))
           (running (reduce #'libby::add-value data :initial-value (libby::make-running)))
           (exact (libby::exact-variance data)))
      (is (close-p (libby::running-variance running) exact 1d-6))
      (is (not (close-p (libby::naive-variance data) exact 1d-2))))))

(test combining-equals-one-pass
  "Two summaries combined are the summary of all the values."
  (with-seed (82)
    (let* ((xs (loop repeat 1000 collect (normal 5d0 2d0)))
           (ys (loop repeat 3000 collect (normal 7d0 3d0)))
           (summary (lambda (data) (reduce #'libby::add-value data :initial-value (libby::make-running))))
           (both (libby::combine-running (funcall summary xs) (funcall summary ys)))
           (all (funcall summary (append xs ys))))
      (is (close-p (libby::running-mean both) (libby::running-mean all) 1d-12))
      (is (close-p (libby::running-variance both) (libby::running-variance all) 1d-9)))))

(test reservoir-is-uniform
  "Every position in a stream is about equally likely to be kept."
  (with-seed (83)
    (let ((kept (make-array 10 :initial-element 0)))
      (loop repeat 20000
            do (let ((reservoir (libby::make-reservoir 2)))
                 (dotimes (i 10) (libby::reservoir-add reservoir i))
                 (loop for x across (libby::reservoir-sample reservoir)
                       do (incf (aref kept x)))))
      (is (every (lambda (count) (< 3600 count 4400)) kept)))))

(test digest-finds-percentiles
  "A t-digest's 50th and 99th percentiles are within 2% of the exact ones."
  (with-seed (84)
    (let* ((data (loop repeat 100000 collect (log-normal 40d0 0.5d0)))
           (digest (reduce #'libby::digest-add data :initial-value (libby::make-digest))))
      (is (close-p (libby::digest-percentile digest 50) (percentile data 50) 0.02d0))
      (is (close-p (libby::digest-percentile digest 99) (percentile data 99) 0.02d0)))))

(test counter-counts-distinct-items
  "HyperLogLog counts 50,000 distinct items, each seen twice, within 5%."
  (let ((counter (libby::make-counter)))
    (dotimes (repeat 2)
      (dotimes (i 50000) (libby::counter-add counter i)))
    (is (close-p (libby::counter-estimate counter) 50000 0.05d0))))
```

##### In the REPL

Find the variance of a hundred thousand readings near a billion, three ways; make a digest of a million requests, and compare its percentiles with the exact ones, then again with a larger compression; compare a reservoir's percentiles; count a million requests' distinct users with HyperLogLog and exactly; make a sketch of four million requests, in eight pieces, on two workers; and run the tests:

```lisp
(ql:quickload "libby")

(in-package :libby)

(defparameter *readings*
  (with-seed (85)
    (loop repeat 100000 collect (+ 1d9 (normal 0d0 1d0)))))

(naive-variance *readings*)

(running-variance (reduce #'add-value *readings* :initial-value (make-running)))

(float (exact-variance *readings*) 1d0)

(defparameter *times* (serve-many (make-service :seed 86) 1000000))

(let ((digest (make-digest)))
  (dolist (time *times*) (digest-add digest time))
  (list (length (digest-centroids digest))
        (digest-percentile digest 50) (percentile *times* 50)
        (digest-percentile digest 99) (percentile *times* 99)
        (digest-percentile digest 99.9) (percentile *times* 99.9)))

(let ((digest (make-digest :compression 1000)))
  (dolist (time *times*) (digest-add digest time))
  (list (length (digest-centroids digest))
        (digest-percentile digest 99) (percentile *times* 99)
        (digest-percentile digest 99.9) (percentile *times* 99.9)))

(with-seed (87)
  (let ((reservoir (make-reservoir 1000)))
    (dolist (time *times*) (reservoir-add reservoir time))
    (list (percentile (reservoir-sample reservoir) 50)
          (percentile (reservoir-sample reservoir) 99))))

(let ((sketch (sketch-stream 1000000 :seed 88))
      (exact (make-hash-table)))
  (with-seed ((+ 88 (expt 2 50)))
    (loop repeat 1000000
          do (setf (gethash (floor (* 1000000 (expt (chance) 3))) exact) t)))
  (list (counter-estimate (sketch-users sketch))
        (hash-table-count exact)))

(setf lparallel:*kernel* (lparallel:make-kernel 2))

(let ((whole (sketch-in-parallel 4000000 8 :seed 100)))
  (list (running-count (sketch-running whole))
        (running-mean (sketch-running whole))
        (digest-percentile (sketch-digest whole) 99)
        (counter-estimate (sketch-users whole))))

(length (lparallel:end-kernel :wait t))

(in-package :cl-user)

(asdf:test-system "libby")
```

##### What You Should See

```
* (ql:quickload "libby")
To load "libby":
  Load 1 ASDF system:
    libby
; Loading "libby"
..................................................
[package anaphora]................................
[package anaphora-basic]..........................
[package anaphora-symbol].........................
[package let-plus]................................
[package dref-ext]................................
[package dref]....................................
[package dref-ext]................................
[package dref]....................................
[package mgl-pax-pln].............................
[package mgl-pax].................................
[package mgl-pax].................................
[package editor-hints.named-readtables]...........
[package pythonic-string-reader]..................
[package array-operations/generic]................
[package array-operations/reducing]...............
[package array-operations/utilities]..............
[package array-operations/creating]...............
[package array-operations/indexing]...............
[package array-operations/displacing].............
[package array-operations/transforming]...........
[package array-operations/stacking]...............
..................................................
..................................................
[package babel-encodings].........................
[package babel]...................................
..................................................
[package cffi-sys]................................
[package cffi-features]...........................
[package cffi]....................................
..................................................
[package trivial-indent]..........................
[package documentation-utils].....................
[package float-features]..........................
[package global-vars].............................
[package trivial-garbage].........................
[package bordeaux-threads]........................
[package bt2].....................................
[package lparallel.util]..........................
[package lparallel.thread-util]...................
[package lparallel.raw-queue].....................
[package lparallel.cons-queue]....................
[package lparallel.vector-queue]..................
[package lparallel.queue].........................
[package lparallel.counter].......................
[package lparallel.spin-queue]....................
[package lparallel.kernel]........................
[package lparallel.kernel-util]...................
[package lparallel.promise].......................
[package lparallel.ptree].........................
[package lparallel.slet]..........................
[package lparallel.defpun]........................
[package lparallel.cognate].......................
[package lparallel]...............................
[package libby]......
("libby")

* (in-package :libby)
#<PACKAGE "LIBBY">

* (defparameter *readings*
    (with-seed (85)
      (loop repeat 100000 collect (+ 1d9 (normal 0d0 1d0)))))
*READINGS*

* (naive-variance *readings*)
-7717.59653596536d0

* (running-variance (reduce #'add-value *readings* :initial-value (make-running)))
1.0031037080020178d0

* (float (exact-variance *readings*) 1d0)
1.0031036998845757d0

* (defparameter *times* (serve-many (make-service :seed 86) 1000000))
*TIMES*

* (let ((digest (make-digest)))
    (dolist (time *times*) (digest-add digest time))
    (list (length (digest-centroids digest))
          (digest-percentile digest 50) (percentile *times* 50)
          (digest-percentile digest 99) (percentile *times* 99)
          (digest-percentile digest 99.9) (percentile *times* 99.9)))
(60 40.29520995740797d0 40.28062272177852d0 234.7852085255235d0
 231.61675457212772d0 1955.4825047710283d0 967.3571751622978d0)

* (let ((digest (make-digest :compression 1000)))
    (dolist (time *times*) (digest-add digest time))
    (list (length (digest-centroids digest))
          (digest-percentile digest 99) (percentile *times* 99)
          (digest-percentile digest 99.9) (percentile *times* 99.9)))
(589 229.08628181030434d0 231.61675457212772d0 976.2423898838442d0
 967.3571751622978d0)

* (with-seed (87)
    (let ((reservoir (make-reservoir 1000)))
      (dolist (time *times*) (reservoir-add reservoir time))
      (list (percentile (reservoir-sample reservoir) 50)
            (percentile (reservoir-sample reservoir) 99))))
(40.14161799342271d0 160.29185232216105d0)

* (let ((sketch (sketch-stream 1000000 :seed 88))
        (exact (make-hash-table)))
    (with-seed ((+ 88 (expt 2 50)))
      (loop repeat 1000000
            do (setf (gethash (floor (* 1000000 (expt (chance) 3))) exact) t)))
    (list (counter-estimate (sketch-users sketch))
          (hash-table-count exact)))
(469595 478661)

* (setf lparallel:*kernel* (lparallel:make-kernel 2))
#<LPARALLEL.KERNEL:KERNEL :NAME "lparallel" :WORKER-COUNT 2 :USE-CALLER NIL :ALIVE T :SPIN-COUNT 2000 {1202CD5323}>

* (let ((whole (sketch-in-parallel 4000000 8 :seed 100)))
    (list (running-count (sketch-running whole))
          (running-mean (sketch-running whole))
          (digest-percentile (sketch-digest whole) 99)
          (counter-estimate (sketch-users whole))))
(4000000 51.12737780348983d0 239.6430964855616d0 863058)

* (length (lparallel:end-kernel :wait t))
2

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
 Did 41 checks.
    Pass: 41 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
```

The readings vary by about 1 around a billion, and the shortcut says that their variance is -7,717, which no variance can be: the digits it needed were lost in the squares, each about 10<sup>18</sup>.  Welford's method gives 1.0031037, and the exact rational agrees to seven figures.

The digest of a million times keeps 60 centroids, and its median and 99th percentile are within 1.4% of the exact ones; its 99.9th percentile is twice the exact one, since at a compression of 100 the last centroid holds the slowest tenth of a percent of the requests by itself, and the digest can only report their mean.  With a compression of 1,000, in 589 centroids, the 99.9th percentile is within 1%: choose the compression for the highest percentile that you need.  The reservoir of a thousand gets the median right, and says the 99th percentile is 160 milliseconds, when it's 232, since it has ten values to go on.

HyperLogLog counts 469,595 users, where there were 478,661: 1.9% low, with 4,096 registers, whose typical error is 1.6%.  The sketch of four million requests, made in eight pieces on two workers and combined, has the right count, the mean and 99th percentile that you'd expect from Stages 2 and 8, and 863,058 distinct users, though no piece of it saw more than half a million requests.

#### Stage 9: The Report

The findings are the part that other people read, and they'll read the first line, so the first line has to be right.  Good findings say:

* **The claim that was tested**, in the words that people are using for it.
* **The design**: what was compared, how it was randomized, and how many measurements, decided how.
* **The result**, as an effect with its interval, and what that interval supports, given the smallest change worth having, which was decided before the experiment.
* **The limits**: what wasn't measured, where the results may not carry over, and what the data is too thin to say.

Charts help, if they show the distributions and the uncertainty rather than hiding them.  Libby draws two with Margrethe, your charting library from Chapter 3.8, as SVG for the printed findings: the percentiles of the two versions, on a logarithmic scale, and the estimated speed-up with its interval as the requests come in, with the smallest speed-up worth having marked, which shows the interval narrowing, and why a decision made at the first good-looking moment would have been a guess.  Bars on a logarithmic scale exaggerate the differences between short ones, so read the chart for where the two versions differ, and the table for how much.  For exploring, Libby also puts the measurements in a Lisp-Stat data frame, and has Lisp-Stat's plot library draw their distributions as an interactive web page, with Vega-Lite, which runs in the browser.

The findings system is a system of its own, since nothing else in Libby needs Margrethe or all of Lisp-Stat.

##### In the File

Add the findings system to `libby.asd`, and `"libby/report"` and `(:file "report")` to the tests:

```lisp
(asdf:defsystem "libby/report"
  :description "Libby's findings, with charts from Margrethe and Lisp-Stat."
  :depends-on ("libby" "lisp-stat" "plot/vega" "margrethe")
  :components ((:module "src"
                :components ((:file "report")))))

(asdf:defsystem "libby/tests"
  :description "Tests for Libby."
  :depends-on ("libby" "libby/report" "fiveam" "distributions")
  :serial t
  :components ((:module "tests"
                :components ((:file "package")
                             (:file "service")
                             (:file "shapes")
                             (:file "population")
                             (:file "power")
                             (:file "design")
                             (:file "results")
                             (:file "traps")
                             (:file "streams")
                             (:file "report"))))
  :perform (test-op (operation component)
             (declare (ignore operation component))
             (unless (uiop:symbol-call :fiveam :run!
                                       (uiop:find-symbol* :libby :libby/tests))
               (error "Libby's tests failed."))))
```

Create `src/report.lisp`:

```lisp
;;;; src/report.lisp

(defpackage #:libby/report
  (:use #:cl #:libby)
  (:export #:experiment-frame
           #:histogram-page
           #:percentile-chart
           #:interval-chart
           #:write-findings))

(in-package #:libby/report)

;;; The experiment as a table, for Lisp-Stat

(defun experiment-frame (old new)
  "Return a Lisp-Stat data frame of the times OLD and NEW, one row a request, with its version, time and the logarithm of its time."
  (let ((times (concatenate 'vector old new)))
    (lisp-stat:make-df '(:version :time :log-time)
                       (list (concatenate 'vector
                                          (make-array (length old) :initial-element "old")
                                          (make-array (length new) :initial-element "new"))
                             times
                             (map 'vector #'log times)))))

(defun histogram-page (old new path)
  "Write to PATH a web page with a histogram of the logarithms of the times OLD and NEW, one over the other, drawn by Vega-Lite in the browser.  Return PATH."
  (vega:write-html (vega:make-plot (experiment-frame old new)
                                   (geom:histogram :log-time :group :version
                                                             :stack :null :opacity 0.5))
                   path)
  path)

;;; Charts for the printed findings, with Margrethe

(defparameter *percentiles* '(50 75 90 95 99 99.9)
  "The percentiles the findings report.")

(defun percentile-chart (old new path)
  "Draw the percentiles of the times OLD and NEW, on a logarithmic scale, to PATH.  Return PATH."
  (flet ((series (name times)
           (margrethe:make-series name (loop for p in *percentiles*
                                             collect (cons (princ-to-string p)
                                                           (percentile times p))))))
    (margrethe:render-chart
     (margrethe:make-chart (list (series "Old" old) (series "Fixed" new))
                           :kind :bar
                           :title "Time to answer, by percentile"
                           :x-label "Percentile" :y-label "Milliseconds" :y-scale :log)
     path)))

(defun interval-chart (old new path &key (step 200) (worth 0.02d0))
  "Draw how the estimated speed-up, and its 95% interval, settle as the requests OLD and NEW come in, STEP at a time, with the smallest speed-up worth having, WORTH, marked, to PATH.  Return PATH."
  (let (estimates lowers uppers)
    (loop for n from step to (min (length old) (length new)) by step
          do (multiple-value-bind (ratio lower upper)
                 (ratio-interval (subseq old 0 n) (subseq new 0 n))
               (push (cons n (percent ratio)) estimates)
               (push (cons n (percent upper)) lowers)
               (push (cons n (percent lower)) uppers)))
    (margrethe:render-chart
     (margrethe:make-chart (list (margrethe:make-series "Estimate" (nreverse estimates))
                                 (margrethe:make-series "Lower limit" (nreverse lowers))
                                 (margrethe:make-series "Upper limit" (nreverse uppers))
                                 (margrethe:make-series "Worth having"
                                                        (list (cons step (* 100 worth))
                                                              (cons (min (length old) (length new))
                                                                    (* 100 worth)))))
                           :title "Speed-up, with its 95% interval"
                           :x-label "Requests a side" :y-label "Percent faster")
     path)))

;;; The findings

(defun write-findings (old new directory &key claim design limits
                                              (worth 0.02d0) (threshold 200))
  "Write the findings of an experiment that measured the times OLD, without the fix, and NEW, with it, into DIRECTORY: findings.md, which states CLAIM, DESIGN, what the results support, and LIMITS, a list of strings, and the charts it shows.  Return the path of findings.md."
  (ensure-directories-exist directory)
  (let ((path (merge-pathnames "findings.md" directory)))
    (multiple-value-bind (ratio lower upper) (ratio-interval old new)
      (with-open-file (out path :direction :output :if-exists :supersede)
        (format out "# Findings~%~%")
        (format out "**Claim tested:** ~a~%~%" claim)
        (format out "**Design:** ~a ~:d requests without the fix and ~:d with it.~%~%"
                design (length old) (length new))
        (format out "**Result:** ~a~%~%" (verdict ratio lower upper :worth worth))
        (format out "A change of less than ~,1f% either way was decided, before the experiment, not to be worth having.  The interval is a 95% confidence interval for the ratio of the geometric means of the times.~%~%"
                (* 100 worth))
        (format out "| Percentile | Old (ms) | Fixed (ms) |~%|---|---|---|~%")
        (dolist (p *percentiles*)
          (format out "| ~a | ~,1f | ~,1f |~%" p (percentile old p) (percentile new p)))
        (format out "~%Requests slower than ~d ms, with 95% intervals: ~{~a~^; ~}.~%"
                threshold
                (loop for (name . times) in (list (cons "old" old) (cons "fixed" new))
                      collect (multiple-value-bind (fraction low high)
                                  (slow-fraction times threshold)
                                (format nil "~a ~,2f% (~,2f% to ~,2f%)"
                                        name (* 100 fraction) (* 100 low) (* 100 high)))))
        (format out "~%## Limits~%~%")
        (dolist (limit limits)
          (format out "* ~a~%" limit))
        (format out "~%## Charts~%~%![Percentiles](percentiles.svg)~%~%![Speed-up](speed-up.svg)~%~%")
        (format out "[The distributions, one over the other](histogram.html)~%")))
    (percentile-chart old new (merge-pathnames "percentiles.svg" directory))
    (interval-chart old new (merge-pathnames "speed-up.svg" directory) :worth worth)
    (histogram-page old new (merge-pathnames "histogram.html" directory))
    path))
```

Create `tests/report.lisp`:

```lisp
;;;; tests/report.lisp

(in-package #:libby/tests)

(def-suite report :in libby :description "Writing the findings.")

(in-suite report)

(test findings-state-claim-result-and-limits
  "The findings name the claim, give a verdict and list the limits, and the charts exist."
  (let ((directory (uiop:ensure-directory-pathname
                    (merge-pathnames "libby-test-findings/" (uiop:temporary-directory)))))
    (with-seed (91)
      (multiple-value-bind (old new) (run-interleaved (make-bench) 1000)
        (let* ((path (libby/report:write-findings old new directory
                                                  :claim "The fix is faster."
                                                  :design "Interleaved at random."
                                                  :limits '("One bench only.")))
               (text (uiop:read-file-string path)))
          (is (search "The fix is faster." text))
          (is (search "faster, between" text))
          (is (search "* One bench only." text))
          (is (probe-file (merge-pathnames "percentiles.svg" directory)))
          (is (probe-file (merge-pathnames "histogram.html" directory))))))
    (uiop:delete-directory-tree directory :validate t)))
```

##### In the REPL

Load the findings system quietly, since Lisp-Stat brings a great deal with it; run an interleaved experiment; put it in a data frame; and write its findings into a folder called `findings`, in the project's folder:

```lisp
(ql:quickload "libby/report" :silent t)

(in-package :libby)

(defparameter *old* nil)

(defparameter *new* nil)

(with-seed (99)
  (multiple-value-setq (*old* *new*) (run-interleaved (make-bench) 2000))
  (length *old*))

(libby/report:experiment-frame *old* *new*)

(libby/report:write-findings
 *old* *new* #p"findings/"
 :claim "The fix makes the service answer requests faster."
 :design "On one test bench, warmed up, requests interleaved at random:"
 :limits '("One test bench, with simulated requests: the real service's traffic may differ."
           "Only the time to answer was measured, not the answers' correctness."
           "The interval covers the geometric mean; the slowest 1% are too few to compare closely."))
```

##### On the Command Line

Read them:

```bash
$ cat findings/findings.md
```

##### In the REPL

And run the tests:

```lisp
(in-package :cl-user)

(asdf:test-system "libby")
```

##### What You Should See

```
* (ql:quickload "libby/report" :silent t)
("libby/report")

* (in-package :libby)
#<PACKAGE "LIBBY">

* (defparameter *old* nil)
*OLD*

* (defparameter *new* nil)
*NEW*

* (with-seed (99)
    (multiple-value-setq (*old* *new*) (run-interleaved (make-bench) 2000))
    (length *old*))
2000

* (libby/report:experiment-frame *old* *new*)
#<DATA-FRAME:DATA-FRAME (4000 observations of 3 variables)>

* (libby/report:write-findings
   *old* *new* #p"findings/"
   :claim "The fix makes the service answer requests faster."
   :design "On one test bench, warmed up, requests interleaved at random:"
   :limits '("One test bench, with simulated requests: the real service's traffic may differ."
             "Only the time to answer was measured, not the answers' correctness."
             "The interval covers the geometric mean; the slowest 1% are too few to compare closely."))
#P"findings/findings.md"

$ cat findings/findings.md
# Findings

**Claim tested:** The fix makes the service answer requests faster.

**Design:** On one test bench, warmed up, requests interleaved at random: 2,000 requests without the fix and 2,000 with it.

**Result:** Faster, by enough to matter: 5.6% faster, between 2.2% and 8.9%.

A change of less than 2.0% either way was decided, before the experiment, not to be worth having.  The interval is a 95% confidence interval for the ratio of the geometric means of the times.

| Percentile | Old (ms) | Fixed (ms) |
|---|---|---|
| 50 | 43.7 | 41.1 |
| 75 | 61.5 | 59.3 |
| 90 | 87.1 | 81.8 |
| 95 | 106.1 | 99.5 |
| 99 | 215.6 | 159.2 |
| 99.9 | 1505.2 | 1425.1 |

Requests slower than 200 ms, with 95% intervals: old 1.05% (0.69% to 1.60%); fixed 0.70% (0.42% to 1.17%).

## Limits

* One test bench, with simulated requests: the real service's traffic may differ.
* Only the time to answer was measured, not the answers' correctness.
* The interval covers the geometric mean; the slowest 1% are too few to compare closely.

## Charts

![Percentiles](percentiles.svg)

![Speed-up](speed-up.svg)

[The distributions, one over the other](histogram.html)

* (in-package :cl-user)
#<PACKAGE "COMMON-LISP-USER">
```

Open `findings/histogram.html` in a browser, for the two distributions over each other, and `findings/percentiles.svg` and `findings/speed-up.svg`:

![The percentiles of the old and fixed services, from the findings](/img/3-10-02-percentiles.png)

![The estimated speed-up, with its interval, as the requests came in](/img/3-10-02-speed-up.png)

The verdict is the one that the data supports: 5.6% faster, between 2.2% and 8.9%, which is enough to matter, though only just at the low end.  The table shows the fix ahead at every percentile, though the 99.9th rests on the slowest two requests a side, and means little, and the slow fractions overlap as they did in Stage 6; the limits say so, rather than leaving a reader to find it.  The speed-up chart shows the interval starting wide enough to include a slow-down of 9%, and its lower limit not clearing the smallest speed-up worth having until about 1,400 requests a side, not far short of the 1,938 that Stage 4 asked for: an experiment stopped at the first good-looking estimate, at six hundred, would have had an interval too wide to support anything.

Everything in the AI chapters that compares one model with another, or claims that a model is good enough, is an experiment of exactly this kind.  A model is trained on one sample of data, tuned on a second, and judged on a third that it has never seen, the *test set*, which is a sample with a population, and a design, and a size; tuning it by looking at the test set is peeking, and comparing twenty models on it is twenty comparisons; and its score is an estimate, with an interval, not a fact.  Chapters 3.11 and 3.12 measure how well a search finds what it should, and Chapter 3.22 how often a language model keeps its facts straight, and both will need Libby, or something very like it.

<ul class="pager">
  <li class="previous"><a href="/book/3-10-01-statistics/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/3-10-03-slipstick/">Next &raquo;</a><li>
</ul>
