<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-01-00-programming-paradigms/">Programming Paradigms</a></li>
  <li class="active">Reactive Programming</li>
</ol>

## Exercise 2.1.17

# Reactive Programming


A spreadsheet is the most widely used reactive program there is.  A cell can hold a value, or a formula that reads other cells, and when you change a value, every formula that depends on it updates by itself.  *Reactive programming* brings that frame to code: you say how each value depends on others, once, and the program keeps the values consistent from then on, instead of you remembering to recompute them.

Here is a tiny version, built from closures.  A cell holds a value and a list of the cells that depend on it.  `make-formula` makes a cell whose value is computed from other cells, and registers it with each of them, so that changing one of them with `set-cell` recomputes it, and everything that depends on it in turn.

### In the REPL

```lisp
(defstruct cell
  "A value, and the formulas that have to be recomputed when it changes."
  value (dependents '()) (compute nil))

(defun set-cell (cell value)
  "Give CELL a new VALUE, and recompute everything that depends on it."
  (setf (cell-value cell) value)
  (dolist (dependent (cell-dependents cell))
    (set-cell dependent (funcall (cell-compute dependent))))
  value)

(defun make-formula (function &rest inputs)
  "Return a cell whose value is FUNCTION applied to the values of INPUTS."
  (let ((cell (make-cell)))
    (setf (cell-compute cell)
          (lambda () (apply function (mapcar #'cell-value inputs))))
    (dolist (input inputs)
      (push cell (cell-dependents input)))
    (set-cell cell (funcall (cell-compute cell)))
    cell))

(defparameter *quantity* (make-cell :value 12))

(defparameter *price* (make-cell :value 1/2))

(defparameter *cost* (make-formula #'* *quantity* *price*))

(defparameter *with-tax* (make-formula (lambda (cost) (* cost 113/100)) *cost*))

(list (cell-value *cost*) (cell-value *with-tax*))

(set-cell *quantity* 24)

(list (cell-value *cost*) (cell-value *with-tax*))
```

### What You Should See

```lisp
* (defstruct cell
    "A value, and the formulas that have to be recomputed when it changes."
    value (dependents '()) (compute nil))
CELL

* (defun set-cell (cell value)
    "Give CELL a new VALUE, and recompute everything that depends on it."
    (setf (cell-value cell) value)
    (dolist (dependent (cell-dependents cell))
      (set-cell dependent (funcall (cell-compute dependent))))
    value)
SET-CELL

* (defun make-formula (function &rest inputs)
    "Return a cell whose value is FUNCTION applied to the values of INPUTS."
    (let ((cell (make-cell)))
      (setf (cell-compute cell)
            (lambda () (apply function (mapcar #'cell-value inputs))))
      (dolist (input inputs)
        (push cell (cell-dependents input)))
      (set-cell cell (funcall (cell-compute cell)))
      cell))
MAKE-FORMULA

* (defparameter *quantity* (make-cell :value 12))
*QUANTITY*

* (defparameter *price* (make-cell :value 1/2))
*PRICE*

* (defparameter *cost* (make-formula #'* *quantity* *price*))
*COST*

* (defparameter *with-tax* (make-formula (lambda (cost) (* cost 113/100)) *cost*))
*WITH-TAX*

* (list (cell-value *cost*) (cell-value *with-tax*))
(6 339/50)

* (set-cell *quantity* 24)
24

* (list (cell-value *cost*) (cell-value *with-tax*))
(12 339/25)
```

The cost of twelve eggs at 1/2 is 6, and with 13 percent tax, it's 339/50, which is 6.78.  When you set the quantity to 24, you change one cell, and both formulas follow: the cost first, because it depends on the quantity, and then the cost with tax, because it depends on the cost.  Nothing in the code that changed the quantity knows that either formula exists.

That's the inversion that makes reactive programming a frame of its own.  In an imperative program, the code that changes a value is responsible for everything that depends on it.  Here the dependencies are data, and the change propagates through them.  This version is the simplest that works, and it has problems that real reactive systems solve: a formula with two paths back to the same input is recomputed twice, and nothing stops you from making a cycle.  Chapter 2.11 covers reactive programming in full, with propagation in the right order, cycles, and the Cells library, which builds this frame into CLOS.

<ul class="pager">
  <li class="previous"><a href="/book/2-01-16-interactive/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-01-18-logic/">Next &raquo;</a><li>
</ul>
