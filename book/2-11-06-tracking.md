<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-11-00-reactive/">Reactive Programming</a></li>
  <li class="active">Tracking Dependencies</li>
</ol>

## Exercise 2.11.6

# Tracking Dependencies


A formula's function already says which cells it reads: it calls `cell-value` on them.  So instead of listing the inputs, a formula cell can find them by watching its function run.  While a formula is computing, a special variable, `*formula*`, holds it, and a `:before` method on `cell-value` records each cell that's read while `*formula*` is bound as one of that formula's inputs, and the formula as one of the cell's dependents.  Special variables are dynamic, as Chapter 1.10 showed, so the recording works however deeply the function calls other functions before it reads a cell.

The `formula` macro wraps a body in a function, and makes a formula cell with no inputs listed: it finds them the first time it computes its value.

Add to the end of `cells.lisp`:

```lisp
(defvar *formula* nil
  "The formula cell whose value is being computed, or NIL.")

(defmethod recompute :around ((cell formula-cell))
  (let ((*formula* cell))
    (call-next-method)))

(defmethod cell-value :before ((cell cell))
  (when *formula*
    (pushnew *formula* (dependents cell))
    (pushnew cell (inputs *formula*))))

(defmacro formula (name &body body)
  "Return a formula cell called NAME whose value is BODY, depending on whatever cells BODY reads."
  `(make-formula (lambda () ,@body) '() ,name))
```

### In the REPL

```lisp
(load "cells.lisp")

(defparameter *air* (make-cell 3000 "air"))

(defparameter *crew* (make-cell 4 "crew"))

(defun breathing (crew)
  "Return how much air CREW breathes in a day, in cubic metres."
  (* (cell-value crew) 25))

(defparameter *air-days* (formula "air-days" (/ (cell-value *air*) (breathing *crew*))))

(inputs *air-days*)

(setf (cell-value *crew*) 6)

*air-days*

(cell-value *crew*)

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

* (defun breathing (crew)
    "Return how much air CREW breathes in a day, in cubic metres."
    (* (cell-value crew) 25))
BREATHING

* (defparameter *air-days* (formula "air-days" (/ (cell-value *air*) (breathing *crew*))))
*AIR-DAYS*

* (inputs *air-days*)
(#<CELL crew 4> #<CELL air 3000>)

* (setf (cell-value *crew*) 6)
6

* *air-days*
#<FORMULA-CELL air-days 20>

* (cell-value *crew*)
6

* (dependents *crew*)
(#<FORMULA-CELL air-days 20>)
```

The formula found both of its inputs, including `*crew*`, which it reads only inside `breathing`, a function that knows nothing about formulas.  Reading `*crew*` at the REPL afterwards recorded nothing, because `*formula*` was `nil` there, so `*crew*` still has just the one dependent.

This is the central trick of most reactive libraries, Cells included: dependencies are discovered by running the code, not by reading it.  It also handles formulas whose inputs depend on the data, such as one that reads one cell or another in the two branches of an `if`: each computation records what it actually read.  This library only adds inputs, never removes them, so a formula that stops reading a cell is still recomputed when that cell changes; that wastes a little time, but never gives a wrong answer, and a production library would forget the old inputs before each computation.

<ul class="pager">
  <li class="previous"><a href="/book/2-11-05-formulas/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-11-07-glitches/">Next &raquo;</a><li>
</ul>
