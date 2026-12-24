<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-11-00-reactive/">Reactive Programming</a></li>
  <li class="active">Observers on Cells</li>
</ol>

## Exercise 2.11.9

# Observers on Cells


Cells keep values consistent, but a program has to *do* something sooner or later: show a number, sound an alarm, send a message.  Those side effects belong at the edges of the graph of cells, in observers: functions that are called with the new and old values whenever a cell's value actually changes.  Every cell has had an `observers` slot since Exercise 2.11.4, and now it's used.

Observers are called after the value has been set, and only when the new value differs from the old one by `equal`, so that recomputing a formula to the same answer doesn't repeat its side effects.  Formulas themselves should stay pure, as in Chapter 2.4, and leave all the side effects to observers.

Add to the end of `cells.lisp`:

```lisp
(defun observe (cell function)
  "Call FUNCTION with the new and old values of CELL whenever its value changes, and return CELL."
  (push function (observers cell))
  cell)
```

Replace `(setf cell-value)` in `cells.lisp` with:

```lisp
(defun (setf cell-value) (new-value cell)
  "Set CELL's value to NEW-VALUE, recompute every cell it affects once, lowest first, and call its observers if it changed."
  (let ((old-value (slot-value cell 'value)))
    (setf (slot-value cell 'value) new-value)
    (unless (equal new-value old-value)
      (dolist (observer (observers cell))
        (funcall observer new-value old-value))))
  (unless *propagating*
    (let ((*propagating* t))
      (mapc #'recompute (affected cell))))
  new-value)
```

### In the REPL

```lisp
(load "cells.lisp")

(defparameter *air* (make-cell 3000 "air"))

(defparameter *crew* (make-cell 4 "crew"))

(defparameter *air-days* (formula "air-days" (floor (cell-value *air*) (* (cell-value *crew*) 25))))

(defparameter *warning* (formula "warning" (if (< (cell-value *air-days*) 14) :low :ok)))

(observe *air-days* (lambda (new old) (format t "~&Air: ~A days, was ~A.~%" new old)))

(observe *warning* (lambda (new old) (format t "~&Minerva: air is ~A, was ~A.~%" new old)))

(setf (cell-value *crew*) 5)

(setf (cell-value *air*) 3010)

(setf (cell-value *crew*) 10)

(setf (cell-value *crew*) 4)
```

### What You Should See

```lisp
* (load "cells.lisp")
T

* (defparameter *air* (make-cell 3000 "air"))
*AIR*

* (defparameter *crew* (make-cell 4 "crew"))
*CREW*

* (defparameter *air-days* (formula "air-days" (floor (cell-value *air*) (* (cell-value *crew*) 25))))
*AIR-DAYS*

* (defparameter *warning* (formula "warning" (if (< (cell-value *air-days*) 14) :low :ok)))
*WARNING*

* (observe *air-days* (lambda (new old) (format t "~&Air: ~A days, was ~A.~%" new old)))
#<FORMULA-CELL air-days 30>

* (observe *warning* (lambda (new old) (format t "~&Minerva: air is ~A, was ~A.~%" new old)))
#<FORMULA-CELL warning :OK>

* (setf (cell-value *crew*) 5)
Air: 24 days, was 30.
5

* (setf (cell-value *air*) 3010)
3010

* (setf (cell-value *crew*) 10)
Air: 12 days, was 24.
Minerva: air is LOW, was OK.
10

* (setf (cell-value *crew*) 4)
Air: 30 days, was 12.
Minerva: air is OK, was LOW.
4
```

Five more people changed the days of air, which its observer reported, but the warning stayed `:ok`, so its observer said nothing.  Ten more cubic metres of air didn't change the whole number of days, so neither observer ran at all, though both formulas were recomputed.  Ten people brought the air below two weeks, and both observers spoke, in order: the days first, because they're lower in the graph, and then the warning.  Going back to four people reversed both.

The observers are where this little library meets the rest of the world.  Everything inside, the formulas, the heights and the order, is plain computation over values, and only the observers act.  That keeps a reactive program testable: you can set cells and check formulas without anything happening, and test the observers on their own.

<ul class="pager">
  <li class="previous"><a href="/book/2-11-08-eager-lazy/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-11-10-event-streams/">Next &raquo;</a><li>
</ul>
