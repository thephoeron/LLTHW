<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-12-00-reactive/">Reactive Programming</a></li>
  <li class="active">Weak Observers</li>
</ol>

## Extra Credit Exercise 2.12.20

# Weak Observers


The leak in the last exercise comes from strong references: a cell's list of dependents keeps every formula on it alive.  A *weak pointer* refers to an object without keeping it alive; once nothing else refers to the object, the garbage collector may take it, and the weak pointer then returns `nil`.  The Standard has no weak pointers, but every major implementation does, and the `trivial-garbage` library gives them one portable interface.

This exercise changes how cells record their dependents, in a file of its own that's loaded after `cells.lisp`: the `:before` method on `cell-value` replaces the one from Exercise 2.12.6, because it has the same qualifier and specializer, and stores a weak pointer to each dependent instead of the dependent itself.  `live-dependents` follows the weak pointers, dropping any whose formula has gone, and `affected` uses it.

Create `weak.lisp`:

```lisp
;;;; weak.lisp --- cells that hold their dependents weakly, loaded after cells.lisp

(defun live-dependents (cell)
  "Return the dependents of CELL that still exist, forgetting the ones the garbage collector has taken."
  (setf (dependents cell) (remove nil (dependents cell) :key #'trivial-garbage:weak-pointer-value))
  (mapcar #'trivial-garbage:weak-pointer-value (dependents cell)))

(defmethod cell-value :before ((cell cell))
  (when *formula*
    (unless (member *formula* (live-dependents cell))
      (push (trivial-garbage:make-weak-pointer *formula*) (dependents cell)))
    (pushnew cell (inputs *formula*))))

(defun affected (cell)
  "Return every formula cell that depends on CELL, directly or not, lowest first."
  (let ((found '()))
    (labels ((visit (dependent)
               (unless (member dependent found)
                 (push dependent found)
                 (mapc #'visit (live-dependents dependent)))))
      (mapc #'visit (live-dependents cell)))
    (sort found #'< :key #'height)))
```

### In the REPL

```lisp
(ql:quickload "trivial-garbage" :silent t)

(load "cells.lisp")

(load "weak.lisp")

(defparameter *crew* (make-cell 4 "crew"))

(defparameter *kept* (formula "kept" (* 2 (cell-value *crew*))))

(dotimes (i 1000)
  (formula "rations" (format nil "Rations for ~A." (cell-value *crew*))))

(length (live-dependents *crew*))

(trivial-garbage:gc :full t)

(<= (length (live-dependents *crew*)) 3)

(member *kept* (live-dependents *crew*))

(setf (cell-value *crew*) 5)

*kept*
```

### What You Should See

```lisp
* (ql:quickload "trivial-garbage" :silent t)
("trivial-garbage")

* (load "cells.lisp")
T

* (load "weak.lisp")
T

* (defparameter *crew* (make-cell 4 "crew"))
*CREW*

* (defparameter *kept* (formula "kept" (* 2 (cell-value *crew*))))
*KEPT*

* (dotimes (i 1000)
    (formula "rations" (format nil "Rations for ~A." (cell-value *crew*))))
NIL

* (length (live-dependents *crew*))
1001

* (trivial-garbage:gc :full t)
NIL

* (<= (length (live-dependents *crew*)) 3)
T

* (member *kept* (live-dependents *crew*))
(#<FORMULA-CELL kept 8>)

* (setf (cell-value *crew*) 5)
5

* *kept*
#<FORMULA-CELL kept 10>
```

Before the garbage collector ran, all thousand and one formulas were alive.  After a full collection, nearly all of the thrown-away ones were gone; the transcript checks for "at most three left", because a collector may keep a few objects that are no longer used, depending on what's still lying in the processor's registers and on the stack, and the exact number varies.  `*kept*`, which a variable still refers to, survived, and still updates when the crew changes.

Weak references fix the leak without asking anything of the code that makes formulas, which is their appeal.  Their cost is that cleanup happens when the collector decides, not when the program does: until the next collection, a dead formula is still recomputed on each change.  For formulas with side effects, such as observers, that delay is visible, which is why many libraries prefer an explicit lifecycle, like Cells' `not-to-be`, and use weak references as a safety net.

<ul class="pager">
  <li class="previous"><a href="/book/2-12-19-costs/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-12-21-debounce/">Next &raquo;</a><li>
</ul>
