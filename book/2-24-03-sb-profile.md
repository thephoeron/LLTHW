<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-24-00-compiler/">The Compiler</a></li>
  <li class="active">Profiling with SB-PROFILE</li>
</ol>

## Exercise 2.24.3

# Profiling with SB-PROFILE


A benchmark says how long the whole computation takes; a *profiler* says where the time goes.  A *deterministic* profiler wraps each function it's told to watch, so that every call is counted and timed.  SBCL's is `sb-profile`: `sb-profile:profile` takes the names of the functions to watch, `sb-profile:report` prints a table of calls, time and bytes consed for each one, and `sb-profile:unprofile` takes the wrappers away again.

The counts are exact, because every call goes through a wrapper, and the times are approximate, because the wrapper itself takes time, which the profiler measures and subtracts as well as it can.  Wrapping a function that's called hundreds of thousands of times makes the program noticeably slower while it's being profiled, and the report includes an estimate of that overhead.  It's the same idea as the advice of Chapter 2.22, applied to measuring.

### In the REPL

```lisp
(load "catapult.lisp")

(sb-profile:profile launch step-state flight range)

(best-angle 100)

(sb-profile:report)

(sb-profile:unprofile)
```

### What You Should See

```lisp
* (load "catapult.lisp")
T

* (sb-profile:profile launch step-state flight range)

* (best-angle 100)
45
6173.749306540294d0

* (sb-profile:report)
measuring PROFILE overhead..done
  seconds  |     gc     |    consed   |  calls  |  sec/call  |  name
-----------------------------------------------------------
     0.012 |      0.003 | 123,420,304 | 701,295 |   0.000000 | STEP-STATE
     0.000 |      0.000 |           0 |      89 |   0.000001 | LAUNCH
     0.000 |      0.000 |           0 |      89 |   0.000000 | FLIGHT
     0.000 |      0.000 |           0 |      89 |   0.000000 | RANGE
-----------------------------------------------------------
     0.012 |      0.003 | 123,420,304 | 701,562 |            | Total

estimated total profiling overhead: 0.57 seconds
overhead estimation parameters:
  5.626e-9s/call, 8.14464e-7s total profiling, 3.7286202e-7s internal profiling

* (sb-profile:unprofile)
NIL
```

The table is sorted by time.  `step-state` was called over seven hundred thousand times, once for every step of every flight, and the report puts nearly all the bytes consed against it, over a hundred and fifty for each call: a new list of four conses, and new boxed floats for the numbers it computed.  `flight`, called once per angle, took time of the same order, for the loop around each step, the test and the `push`.  `launch` and `range` were called once per angle and cost nothing to speak of.

So the work is in the inner loop, which is no surprise in a simulator, and the consing is all in `step-state`, which the next exercises go after.  What the deterministic profiler can't say is what inside `step-state` takes the time, since it only sees function boundaries, and only the functions it was told to watch.  The next exercise looks inside.

<ul class="pager">
  <li class="previous"><a href="/book/2-24-02-benchmarking/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-24-04-sb-sprof/">Next &raquo;</a><li>
</ul>
