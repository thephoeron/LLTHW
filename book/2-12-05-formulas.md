<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-12-00-reactive/">Reactive Programming</a></li>
  <li class="active">Formula Cells</li>
</ol>

## Exercise 2.12.5

# Formula Cells


A *formula cell* is a cell whose value is computed by a function of other cells, as a spreadsheet cell with a formula is.  It's a subclass of `cell`, so everything that works on a cell works on it, with two additions: the function that computes its value, and the list of cells it reads, its *inputs*.  Making one registers it as a dependent of each input, so that changing any input recomputes it, through the `recompute` method that this exercise defines.

In this exercise, you list each formula's inputs yourself, as you did for the observers in Exercise 2.12.3.  The next exercise does away with that.

Add to the end of `cells.lisp`:

```lisp
(defclass formula-cell (cell)
  ((function :initarg :function :reader formula-function
             :documentation "A function of no arguments that computes the cell's value.")
   (inputs :initform '() :accessor inputs
           :documentation "The cells the formula reads."))
  (:documentation "A cell whose value is computed from other cells."))

(defmethod recompute ((cell formula-cell))
  (setf (cell-value cell) (funcall (formula-function cell))))

(defun make-formula (function inputs &optional name)
  "Return a formula cell, called NAME, that computes its value by calling FUNCTION, and reads INPUTS."
  (let ((cell (make-instance 'formula-cell :function function :name name)))
    (setf (inputs cell) inputs)
    (dolist (input inputs)
      (push cell (dependents input)))
    (recompute cell)
    cell))
```

### In the REPL

```lisp
(load "cells.lisp")

(defparameter *air* (make-cell 3000 "air"))

(defparameter *crew* (make-cell 4 "crew"))

(defparameter *air-days*
  (make-formula (lambda () (/ (cell-value *air*) (* (cell-value *crew*) 25)))
                (list *air* *crew*)
                "air-days"))

*air-days*

(setf (cell-value *crew*) 6)

*air-days*

(defparameter *air-weeks*
  (make-formula (lambda () (float (/ (cell-value *air-days*) 7)))
                (list *air-days*)
                "air-weeks"))

(setf (cell-value *air*) 2100)

(list *air-days* *air-weeks*)

(dependents *crew*)
```

### What You Should See

```lisp
* (load "cells.lisp")
T

* (defparameter *air* (make-cell 3000 "air"))
*AIR*

* (defparameter *crew* (make-cell 4 "crew"))
*CREW*

* (defparameter *air-days*
    (make-formula (lambda () (/ (cell-value *air*) (* (cell-value *crew*) 25)))
                  (list *air* *crew*)
                  "air-days"))
*AIR-DAYS*

* *air-days*
#<FORMULA-CELL air-days 30>

* (setf (cell-value *crew*) 6)
6

* *air-days*
#<FORMULA-CELL air-days 20>

* (defparameter *air-weeks*
    (make-formula (lambda () (float (/ (cell-value *air-days*) 7)))
                  (list *air-days*)
                  "air-weeks"))
*AIR-WEEKS*

* (setf (cell-value *air*) 2100)
2100

* (list *air-days* *air-weeks*)
(#<FORMULA-CELL air-days 14> #<FORMULA-CELL air-weeks 2.0>)

* (dependents *crew*)
(#<FORMULA-CELL air-days 14>)
```

Changing the crew recomputed the days of air; changing the air recomputed the days, and because the weeks are a formula over the days, setting the days recomputed the weeks too.  The change flowed through the cells as far as it needed to, and no further, which is what *dataflow* means.

The flow comes from one small loop: `(setf cell-value)` recomputes each dependent, and a formula cell's `recompute` sets its own value with `(setf cell-value)`, which recomputes its dependents in turn.  The cost is still the duplicated list of inputs: each formula names the cells it reads once in its function and again in its list of inputs, and nothing checks that the two agree.

<ul class="pager">
  <li class="previous"><a href="/book/2-12-04-cells/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-12-06-tracking/">Next &raquo;</a><li>
</ul>
