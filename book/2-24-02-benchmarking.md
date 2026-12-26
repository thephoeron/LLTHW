<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-24-00-compiler/">The Compiler</a></li>
  <li class="active">Benchmarking</li>
</ol>

## Exercise 2.24.2

# Benchmarking


One call to `time` is an anecdote, not a measurement.  The first call to a function may pay for things later calls don't: pages of memory touched for the first time, caches filled, a garbage collection that happens to fall in it.  Every later call is disturbed by everything else the computer is doing.  So a benchmark runs the computation a few times first, without counting, to *warm up*, then runs it several more times, counting each, and reports the fastest run, which is the closest to what the computation itself costs, and the median, which is closer to what a user would see.

The standard gives you the clock, `get-internal-real-time`, counting in units of `internal-time-units-per-second`, and nothing for memory.  SBCL counts every byte it allocates, in `sb-ext:get-bytes-consed`, which `time` uses for its report; it counts in chunks, as it hands memory out, so a computation that conses very little can show up as consing nothing.  In LispWorks, `hcl:extended-time` reports time and allocation together, and `hcl:total-allocation` counts allocation.

Create `bench.lisp`:

```lisp
;;;; bench.lisp --- measuring how long a computation takes, and how much it conses

(defun seconds-since (start)
  "Return the seconds elapsed since START, a value of GET-INTERNAL-REAL-TIME."
  (/ (- (get-internal-real-time) start) (float internal-time-units-per-second 1d0)))

(defun measure (thunk &key (runs 5) (warmup 1))
  "Call THUNK WARMUP times without counting, then RUNS times, and return the fastest run's seconds,
the median run's seconds, and the bytes consed per run."
  (dotimes (i warmup)
    (funcall thunk))
  (let ((times '())
        (bytes (sb-ext:get-bytes-consed)))
    (dotimes (i runs)
      (let ((start (get-internal-real-time)))
        (funcall thunk)
        (push (seconds-since start) times)))
    (let ((sorted (sort times #'<)))
      (values (first sorted)
              (nth (floor runs 2) sorted)
              (round (- (sb-ext:get-bytes-consed) bytes) runs)))))
```

### In the REPL

```lisp
(load "catapult.lisp")

(load "bench.lisp")

internal-time-units-per-second

(loop repeat 5
      collect (let ((start (get-internal-real-time)))
                (best-angle 100)
                (seconds-since start)))

(measure (lambda () (best-angle 100)))

(measure (lambda () (best-angle 100)) :runs 11 :warmup 2)
```

### What You Should See

```lisp
* (load "catapult.lisp")
T

* (load "bench.lisp")
T

* internal-time-units-per-second
1000000

* (loop repeat 5
        collect (let ((start (get-internal-real-time)))
                  (best-angle 100)
                  (seconds-since start)))
(0.068d0 0.08d0 0.084d0 0.064d0 0.052d0)

* (measure (lambda () (best-angle 100)))
0.048001d0
0.068d0
123443293

* (measure (lambda () (best-angle 100)) :runs 11 :warmup 2)
0.048d0
0.056d0
123435777
```

The five separate timings weren't the same, and won't be the same on your computer, or the next time you run them.  The clock also advances in steps, which on some systems are a few milliseconds, whatever `internal-time-units-per-second` says, so a computation shorter than a step can measure as zero; the way around that is to repeat a short computation inside the thunk until the whole takes long enough to time.  `measure` reports the fastest and the median, and the two are close, which says the noise is small next to the work; when they're far apart, something else is taking the computer's time, and neither number can be trusted much.  The bytes consed per run were the same every time, because allocation is decided by the program, not by the computer's other business, which makes it the steadier of the two things to measure.

Every number from here on is a measurement of this kind, and every claim about speed in this chapter is a ratio between two measurements taken the same way on the same computer, since absolute times say more about the computer than the program.

<ul class="pager">
  <li class="previous"><a href="/book/2-24-01-prototype/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-24-03-sb-profile/">Next &raquo;</a><li>
</ul>
