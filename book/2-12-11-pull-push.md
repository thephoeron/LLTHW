<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-12-00-reactive/">Reactive Programming</a></li>
  <li class="active">Pull and Push</li>
</ol>

## Exercise 2.12.11

# Pull and Push


Series, in Chapter 2.8, and event streams do the same kinds of thing to sequences of values, but in opposite directions.  A series is *pulled*: the code that collects the result asks for each value, and the source produces it, so the whole sequence has to be available, or computable, when the collecting starts.  An event stream is *pushed*: the source decides when each value arrives, and the code downstream runs then, so the values can arrive over time, from the outside world, with no end in sight.

Here's the same pipeline both ways: from a list of air readings, keep the ones that are low, and convert them to a percentage of the tanks' capacity.

### In the REPL

```lisp
(ql:quickload "series" :silent t)

(load "events.lisp")

(defparameter *readings* '(2900 2850 1700 2800 1500 1450)
  "Readings of the Dora's air, in cubic metres.")

(defun percentage (reading)
  "Return READING as a percentage of the tanks' 3000 cubic metres."
  (round (* 100 reading) 3000))

(defun low-p (reading)
  "Return true if READING is below 2000 cubic metres."
  (< reading 2000))

(series:collect (series:map-fn t #'percentage (series:choose-if #'low-p (series:scan *readings*))))

(defparameter *instrument* (make-event-stream))

(defparameter *alarms* (collect-events (map-events #'percentage (filter-events #'low-p *instrument*))))

(funcall *alarms*)

(emit *instrument* 2900)

(emit *instrument* 1700)

(funcall *alarms*)

(dolist (reading '(2800 1500 1450))
  (emit *instrument* reading))

(funcall *alarms*)
```

### What You Should See

```lisp
* (ql:quickload "series" :silent t)
("series")

* (load "events.lisp")
T

* (defparameter *readings* '(2900 2850 1700 2800 1500 1450)
    "Readings of the Dora's air, in cubic metres.")
*READINGS*

* (defun percentage (reading)
    "Return READING as a percentage of the tanks' 3000 cubic metres."
    (round (* 100 reading) 3000))
PERCENTAGE

* (defun low-p (reading)
    "Return true if READING is below 2000 cubic metres."
    (< reading 2000))
LOW-P

* (series:collect (series:map-fn t #'percentage (series:choose-if #'low-p (series:scan *readings*))))
(57 50 48)

* (defparameter *instrument* (make-event-stream))
*INSTRUMENT*

* (defparameter *alarms* (collect-events (map-events #'percentage (filter-events #'low-p *instrument*))))
*ALARMS*

* (funcall *alarms*)
NIL

* (emit *instrument* 2900)
2900

* (emit *instrument* 1700)
1700

* (funcall *alarms*)
(57)

* (dolist (reading '(2800 1500 1450))
    (emit *instrument* reading))
NIL

* (funcall *alarms*)
(57 50 48)
```

Both pipelines found the same three low readings and gave the same percentages.  The series version needed all the readings at once, in a list, and gave its answer once, when `collect` pulled the values through.  The event version was built before any reading existed, and its answer grew as each reading arrived; at any moment, it holds the alarms so far.

So the choice follows the data.  If you have the values, or can compute them on demand, pull them: series are simpler to reason about, and they fuse into a single loop, as Chapter 2.8 showed.  If the values arrive when something else decides, from an instrument, a user or the network, they have to be pushed, and the program has to be ready for each one as it comes.  Many systems use both: events at the edges, where the world pushes values in, and pulled sequences inside, over the values collected so far.

<ul class="pager">
  <li class="previous"><a href="/book/2-12-10-event-streams/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-12-12-thread-events/">Next &raquo;</a><li>
</ul>
