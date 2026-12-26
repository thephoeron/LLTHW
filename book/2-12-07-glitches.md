<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-12-00-reactive/">Reactive Programming</a></li>
  <li class="active">Glitches</li>
</ol>

## Exercise 2.12.7

# Glitches


Dataflow has a trap, which appears when two paths from one cell meet again.  Suppose `b` and `c` both depend on `a`, and `d` depends on both.  The library of the last exercise recomputes `a`'s dependents one at a time, and each of those recomputes its own dependents straight away, so `d` is recomputed after the first of `b` and `c`, while the other still has its old value.  For a moment, `d` holds a value that doesn't correspond to any value of `a`.  That's a *glitch*, and if `d` has an observer that fires a thruster, a glitch can do real harm.

The cure is to recompute in order: first everything that depends only on `a`, then everything that depends on those, and so on.  The *height* of a cell, 0 for an ordinary cell and one more than the tallest of its inputs for a formula, gives that order.  The new `(setf cell-value)` finds every formula a change affects, sorts them by height, and recomputes each once, while `*propagating*` stops the recomputations from starting propagations of their own.

Add to the end of `cells.lisp`:

```lisp
(defun height (cell)
  "Return 0 for an ordinary cell, and one more than the tallest of its inputs for a formula cell."
  (if (typep cell 'formula-cell)
      (1+ (reduce #'max (mapcar #'height (inputs cell)) :initial-value 0))
      0))

(defun affected (cell)
  "Return every formula cell that depends on CELL, directly or not, lowest first."
  (let ((found '()))
    (labels ((visit (dependent)
               (unless (member dependent found)
                 (push dependent found)
                 (mapc #'visit (dependents dependent)))))
      (mapc #'visit (dependents cell)))
    (sort found #'< :key #'height)))
```

Replace `(setf cell-value)` in `cells.lisp` with:

```lisp
(defvar *propagating* nil
  "True while a change is being propagated.")

(defun (setf cell-value) (new-value cell)
  "Set CELL's value to NEW-VALUE, and recompute every cell it affects once, lowest first."
  (setf (slot-value cell 'value) new-value)
  (unless *propagating*
    (let ((*propagating* t))
      (mapc #'recompute (affected cell))))
  new-value)
```

The REPL session below starts by doing what the old library did, depth first, with a function written for the comparison, and then sets the same cell the new way.

### In the REPL

```lisp
(load "cells.lisp")

(defun set-depth-first (cell new-value)
  "Set CELL's value to NEW-VALUE and recompute each dependent at once, depth first, as the last exercise's library did."
  (setf (slot-value cell 'value) new-value)
  (dolist (dependent (dependents cell))
    (let ((*propagating* t))
      (recompute dependent))
    (set-depth-first dependent (slot-value dependent 'value))))

(defparameter *seen* '()
  "The values D has computed, newest first.")

(defparameter *a* (make-cell 1 "a"))

(defparameter *b* (formula "b" (1+ (cell-value *a*))))

(defparameter *c* (formula "c" (* 2 (cell-value *a*))))

(defparameter *d* (formula "d" (let ((both (list (cell-value *b*) (cell-value *c*))))
                                 (push both *seen*)
                                 both)))

(setf *seen* '())

(set-depth-first *a* 10)

(reverse *seen*)

(mapcar #'height (list *a* *b* *c* *d*))

(setf *seen* '())

(setf (cell-value *a*) 20)

(reverse *seen*)
```

### What You Should See

```lisp
* (load "cells.lisp")
T

* (defun set-depth-first (cell new-value)
    "Set CELL's value to NEW-VALUE and recompute each dependent at once, depth first, as the last exercise's library did."
    (setf (slot-value cell 'value) new-value)
    (dolist (dependent (dependents cell))
      (let ((*propagating* t))
        (recompute dependent))
      (set-depth-first dependent (slot-value dependent 'value))))
SET-DEPTH-FIRST

* (defparameter *seen* '()
    "The values D has computed, newest first.")
*SEEN*

* (defparameter *a* (make-cell 1 "a"))
*A*

* (defparameter *b* (formula "b" (1+ (cell-value *a*))))
*B*

* (defparameter *c* (formula "c" (* 2 (cell-value *a*))))
*C*

* (defparameter *d* (formula "d" (let ((both (list (cell-value *b*) (cell-value *c*))))
                                   (push both *seen*)
                                   both)))
*D*

* (setf *seen* '())
NIL

* (set-depth-first *a* 10)
NIL

* (reverse *seen*)
((2 20) (11 20))

* (mapcar #'height (list *a* *b* *c* *d*))
(0 1 1 2)

* (setf *seen* '())
NIL

* (setf (cell-value *a*) 20)
20

* (reverse *seen*)
((21 40))
```

Depth first, `d` was computed for each path, and the first time it saw a pair that no value of `a` gives: the new `c` with the old `b`, or the other way round, depending on the order of `a`'s dependents.  The new `(setf cell-value)` computed `d` once, after both `b` and `c`, and saw `(21 40)`, which is right.

The heights put `b` and `c` at 1 and `d` at 2, so sorting by height recomputes `d` last.  Because a cell's height is always more than its inputs', every cell's inputs are recomputed before it, which is a *topological order*, the same idea as the task order of Exercise 2.9.16.  The `(setf cell-value)` inside each `recompute` still sets the value, but with `*propagating*` true, it leaves the propagating to the loop that's already running.  The `defvar` has to come before the function in the file: compiled without it, the `let` of `*propagating*` would make an ordinary lexical binding, which the nested calls wouldn't see, and the glitches would be back, with only a compiler warning about an undefined variable to say why.

This is the difference between a toy dataflow library and a usable one, and good reactive libraries, Cells among them, guarantee in some such way that a formula never sees inputs from two different moments.  The price is the work of finding and sorting the affected cells on every change, which is small for a sheet of readings, and matters for large graphs.

<ul class="pager">
  <li class="previous"><a href="/book/2-12-06-tracking/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-12-08-eager-lazy/">Next &raquo;</a><li>
</ul>
