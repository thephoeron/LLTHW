<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-08-00-series/">Series, Generators, and Gatherers</a></li>
  <li class="active">Series and Transducers, Side by Side</li>
</ol>

## Exercise 2.8.20

# Series and Transducers, Side by Side


Series and transducers both let you write a pipeline of small steps and run it without building the data in between.  They get there in opposite ways.  Series composes your steps when your code is compiled: its macros see the whole expression, and write one loop.  A transducer composes when your code runs: `comp` makes a new function from the steps, and `transduce` calls it on each element.  That one difference decides what each can do that the other can't.

Here's one pipeline, the total tonnage of the heavy cargo on the Sisu, written both ways.

### In the REPL

```lisp
(ql:quickload '("series" "transducers") :silent t)

(load "sisu.lisp")

(in-package :sisu)

(defparameter *cargo* '(("rugs" . 40) ("spices" . 12) ("glass" . 25) ("tea" . 3))
  "The Sisu's cargo, as names and tonnes.")

(collect-sum (choose-if (lambda (tonnes) (> tonnes 10)) (#Mcdr (scan *cargo*))))

(transducers:transduce (transducers:comp (transducers:map #'cdr)
                                         (transducers:filter (lambda (tonnes) (> tonnes 10))))
                       #'+ *cargo*)

(defparameter *heavy-tonnes*
  (transducers:comp (transducers:map #'cdr)
                    (transducers:filter (lambda (tonnes) (> tonnes 10))))
  "The heavy cargo's tonnage, as a transducer that can be stored and reused.")

(list (transducers:transduce *heavy-tonnes* #'+ *cargo*)
      (transducers:transduce *heavy-tonnes* #'transducers:cons (coerce *cargo* 'vector)))

(defun heavy-tonnes (cargo)
  "Return the tonnages above 10 in CARGO, a series of (name . tonnes)."
  (declare (optimizable-series-function))
  (choose-if (lambda (tonnes) (> tonnes 10)) (#Mcdr cargo)))

(list (collect-sum (heavy-tonnes (scan *cargo*))) (collect (heavy-tonnes (scan 'vector (coerce *cargo* 'vector)))))
```

### What You Should See

```lisp
* (ql:quickload '("series" "transducers") :silent t)
("series" "transducers")

* (load "sisu.lisp")
T

* (in-package :sisu)
#<PACKAGE "SISU">

* (defparameter *cargo* '(("rugs" . 40) ("spices" . 12) ("glass" . 25) ("tea" . 3))
    "The Sisu's cargo, as names and tonnes.")
*CARGO*

* (collect-sum (choose-if (lambda (tonnes) (> tonnes 10)) (#Mcdr (scan *cargo*))))
77

* (transducers:transduce (transducers:comp (transducers:map #'cdr)
                                           (transducers:filter (lambda (tonnes) (> tonnes 10))))
                         #'+ *cargo*)
77

* (defparameter *heavy-tonnes*
    (transducers:comp (transducers:map #'cdr)
                      (transducers:filter (lambda (tonnes) (> tonnes 10))))
    "The heavy cargo's tonnage, as a transducer that can be stored and reused.")
*HEAVY-TONNES*

* (list (transducers:transduce *heavy-tonnes* #'+ *cargo*)
        (transducers:transduce *heavy-tonnes* #'transducers:cons (coerce *cargo* 'vector)))
(77 (40 12 25))

* (defun heavy-tonnes (cargo)
    "Return the tonnages above 10 in CARGO, a series of (name . tonnes)."
    (declare (optimizable-series-function))
    (choose-if (lambda (tonnes) (> tonnes 10)) (#Mcdr cargo)))
HEAVY-TONNES

* (list (collect-sum (heavy-tonnes (scan *cargo*))) (collect (heavy-tonnes (scan 'vector (coerce *cargo* 'vector)))))
(77 (40 12 25))
```

Both pipelines give 77, from the rugs, the spices and the glass.  The transducer version can be stored in a variable, `*heavy-tonnes*`, and reused with a different reducer on a different kind of source, because it's a value, made when the program runs.  The Series version can be reused too, but only as a function declared for Series, which Series expands into each expression that calls it when that expression is compiled; you can't put a series pipeline in a variable and pick it up later, because there's nothing to put there.

That's the trade.  Series sees the whole expression, so it can write one loop with no function calls per element, and it can handle things transducers can't, like several outputs at once from `split`, or combining two series in step with `#M+`.  Transducers handle things Series can't, like choosing a pipeline at run time, building one from parts a user picked, or applying the same pipeline to a source that's handed to you later, a network stream or a file.

So use Series where the whole computation is in front of you when you write it, and speed matters; use transducers where the pipeline is data, chosen or assembled while the program runs.  Both are faster and clearer than a chain of `mapcar`s, and both are better than writing the loop by hand, which is what the last exercise compares them with.

<ul class="pager">
  <li class="previous"><a href="/book/2-08-19-transducers/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-08-21-other-languages/">Next &raquo;</a><li>
</ul>
