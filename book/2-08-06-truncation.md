<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-08-00-series/">Series, Generators, and Gatherers</a></li>
  <li class="active">Simple Transducers: Truncation</li>
</ol>

## Exercise 2.8.6

# Simple Transducers: Truncation


Transducers take series and return series.  The *simple* ones keep their input and output in step: each element out comes from the element in at the same position, though a transducer can stop early.  `until` and `until-if` end a series at the first element where a test is true, or where a series of booleans is true; `cotruncate` cuts several series to the length of the shortest; `previous` shifts a series one place later, so each element can be compared with the one before it; `latch` passes elements through until one passes a test, and then replaces the rest with `nil`.

`collecting-fn` is the general simple transducer.  It carries state from one element to the next, like a fold that reports every intermediate value.

### In the REPL

```lisp
(ql:quickload "series" :silent t)

(load "sisu.lisp")

(in-package :sisu)

(defparameter *log* '(120 135 150 0 140 160)
  "The Sisu's speed, logged once an hour, with 0 when the drive was off.")

(collect (until-if #'zerop (scan *log*)))

(collect (let ((speeds (scan *log*)))
           (until (#Mzerop speeds) speeds)))

(multiple-value-bind (a b) (cotruncate (scan '(1 2 3 4)) (scan '(x y)))
  (list (collect a) (collect b)))

(let ((speeds (scan *log*)))
  (collect (#M- speeds (previous speeds 0))))

(collect (latch (scan *log*) :after 2))

(collect (collecting-fn 'integer (lambda () 0) #'+ (scan '(1 2 3 4))))
```

### What You Should See

```lisp
* (ql:quickload "series" :silent t)
("series")

* (load "sisu.lisp")
T

* (in-package :sisu)
#<PACKAGE "SISU">

* (defparameter *log* '(120 135 150 0 140 160)
    "The Sisu's speed, logged once an hour, with 0 when the drive was off.")
*LOG*

* (collect (until-if #'zerop (scan *log*)))
(120 135 150)

* (collect (let ((speeds (scan *log*)))
             (until (#Mzerop speeds) speeds)))
(120 135 150)

* (multiple-value-bind (a b) (cotruncate (scan '(1 2 3 4)) (scan '(x y)))
    (list (collect a) (collect b)))
((1 2) (X Y))

* (let ((speeds (scan *log*)))
    (collect (#M- speeds (previous speeds 0))))
(120 15 15 -150 140 20)

* (collect (latch (scan *log*) :after 2))
(120 135 NIL NIL NIL NIL)

* (collect (collecting-fn 'integer (lambda () 0) #'+ (scan '(1 2 3 4))))
(1 3 6 10)
```

`until-if` stops before the first zero, and `until` does the same with a series of booleans made by mapping `zerop`; the speeds after the stop are never read.  `cotruncate` returns two series cut to two elements each.

`previous` with a default of 0 gives the series shifted one place, `(0 120 135 150 0 140)`, so subtracting it from the speeds gives the change in each hour, with the first change measured from 0.  `latch` with `:after 2` passes the first two elements, and then replaces every later one with `nil`.

`collecting-fn` is `collect-fn` that keeps every step: its result here is the running total of 1, 2, 3 and 4.  Its state functions are the same as `collect-fn`'s, which is the pattern of all of Series: a collector and a transducer that differ only in whether they report the end or every step.

<ul class="pager">
  <li class="previous"><a href="/book/2-08-05-collectors/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-08-07-choosing/">Next &raquo;</a><li>
</ul>
