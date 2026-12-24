<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-11-00-reactive/">Reactive Programming</a></li>
  <li class="active">Eager and Lazy</li>
</ol>

## Exercise 2.11.8

# Eager and Lazy


The formula cells so far are *eager*: when an input changes, they recompute at once, whether or not anyone will read the new value.  A *lazy* formula cell does less: when an input changes, it only marks itself out of date, and it recomputes the next time its value is read.  Eager cells suit values that someone is always watching, like a display; lazy cells suit values that are expensive to compute and rarely read, like a report.

A lazy formula is a subclass of `formula-cell`, with a slot that says whether it's out of date, a `recompute` method that only sets that slot, and a `:before` method on `cell-value` that brings the value up to date before it's read.  It computes with `*formula*` bound to itself, so that its own inputs are tracked as usual.  `make-formula` gets an optional class, so that it can make either kind.

Add to the end of `cells.lisp`:

```lisp
(defclass lazy-formula-cell (formula-cell)
  ((stale :initform t :accessor stale
          :documentation "True when the value may be out of date."))
  (:documentation "A formula cell that recomputes only when its value is read."))

(defmethod recompute ((cell lazy-formula-cell))
  (setf (stale cell) t))

(defmethod cell-value :before ((cell lazy-formula-cell))
  (when (stale cell)
    (setf (stale cell) nil)
    (let ((*formula* cell))
      (setf (slot-value cell 'value) (funcall (formula-function cell))))))

(defmacro lazy-formula (name &body body)
  "Return a lazy formula cell called NAME whose value is BODY, depending on whatever cells BODY reads."
  `(make-formula (lambda () ,@body) '() ,name 'lazy-formula-cell))
```

Replace `make-formula` in `cells.lisp` with:

```lisp
(defun make-formula (function inputs &optional name (class 'formula-cell))
  "Return a formula cell of CLASS, called NAME, that computes its value by calling FUNCTION, and reads INPUTS."
  (let ((cell (make-instance class :function function :name name)))
    (setf (inputs cell) inputs)
    (dolist (input inputs)
      (push cell (dependents input)))
    (recompute cell)
    cell))
```

### In the REPL

```lisp
(load "cells.lisp")

(defparameter *eager-runs* 0)

(defparameter *lazy-runs* 0)

(defparameter *fuel* (make-cell 900 "fuel"))

(defparameter *range* (formula "range" (incf *eager-runs*) (* (cell-value *fuel*) 2)))

(defparameter *report* (lazy-formula "report"
                         (incf *lazy-runs*)
                         (format nil "Fuel for ~A light-years." (cell-value *range*))))

(cell-value *report*)

(dotimes (hour 10)
  (setf (cell-value *fuel*) (- (cell-value *fuel*) 10)))

(list *eager-runs* *lazy-runs* (stale *report*))

(cell-value *report*)

(list *eager-runs* *lazy-runs* (stale *report*))
```

### What You Should See

```lisp
* (load "cells.lisp")
T

* (defparameter *eager-runs* 0)
*EAGER-RUNS*

* (defparameter *lazy-runs* 0)
*LAZY-RUNS*

* (defparameter *fuel* (make-cell 900 "fuel"))
*FUEL*

* (defparameter *range* (formula "range" (incf *eager-runs*) (* (cell-value *fuel*) 2)))
*RANGE*

* (defparameter *report* (lazy-formula "report"
                           (incf *lazy-runs*)
                           (format nil "Fuel for ~A light-years." (cell-value *range*))))
*REPORT*

* (cell-value *report*)
"Fuel for 1800 light-years."

* (dotimes (hour 10)
    (setf (cell-value *fuel*) (- (cell-value *fuel*) 10)))
NIL

* (list *eager-runs* *lazy-runs* (stale *report*))
(11 1 T)

* (cell-value *report*)
"Fuel for 1600 light-years."

* (list *eager-runs* *lazy-runs* (stale *report*))
(11 2 NIL)
```

Over ten changes of fuel, the eager `range` was recomputed every time, eleven runs in all with the first, while the lazy `report` ran only twice: when it was first read, and when it was read again at the end, with the latest range.  In between, it was only marked stale.

Lazy cells fit into the topological order without trouble, because reading a stale cell brings it up to date first, so a formula that reads one never sees an old value.  What they give up is the moment of change: an observer on a lazy cell, which the next exercise adds, would have nothing to report until someone read the cell.  So a reactive system usually mixes both, eager cells where something must happen at once, and lazy ones where the answer is only needed on request.

<ul class="pager">
  <li class="previous"><a href="/book/2-11-07-glitches/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-11-09-cell-observers/">Next &raquo;</a><li>
</ul>
