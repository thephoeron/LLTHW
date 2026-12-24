<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-11-00-reactive/">Reactive Programming</a></li>
  <li class="active">Cells, the Library</li>
</ol>

## Exercise 2.11.14

# Cells, the Library


Kenny Tilton's Cells is the best-known reactive library for Common Lisp, first shared in 1996 and used in his applications since.  It extends CLOS: a *model* is a class whose slots can hold input cells, made with `c-in`, or formula cells, made with `c?`, and observers are methods defined with `defobserver`.  Inside a formula, `(^slot)` reads the slot of the same instance and records the dependency, as the tracking in Exercise 2.11.6 did, and Cells propagates changes without glitches, as Exercise 2.11.7 required.

Cells is in Quicklisp.  Its last changes were in 2023, but it loads and runs on current SBCL, and its ideas are the same as this chapter's.

### In the REPL

```lisp
(ql:quickload "cells" :silent t)

(cells:defmodel ship ()
  ((air :initarg :air :accessor air :initform (cells:c-in 3000))
   (crew :initarg :crew :accessor crew :initform (cells:c-in 4))
   (air-days :accessor air-days :initform (cells:c? (floor (^air) (* (^crew) 25))))))

(cells:defobserver air-days ((self ship) new old)
  (format t "~&Air: ~A days, was ~A.~%" new old))

(defparameter *dora* (make-instance 'ship))

(air-days *dora*)

(setf (crew *dora*) 6)

(setf (air *dora*) 3010)

(setf (air *dora*) 1200)
```

### What You Should See

```lisp
* (ql:quickload "cells" :silent t)
("cells")

* (cells:defmodel ship ()
    ((air :initarg :air :accessor air :initform (cells:c-in 3000))
     (crew :initarg :crew :accessor crew :initform (cells:c-in 4))
     (air-days :accessor air-days :initform (cells:c? (floor (^air) (* (^crew) 25))))))
NIL

* (cells:defobserver air-days ((self ship) new old)
    (format t "~&Air: ~A days, was ~A.~%" new old))
#<STANDARD-METHOD CELLS:SLOT-VALUE-OBSERVE PROGN ((EQL AIR-DAYS) SHIP T T T T) {1205C411B3}>

* (defparameter *dora* (make-instance 'ship))
Air: 30 days, was NIL.
*DORA*

* (air-days *dora*)
30

* (setf (crew *dora*) 6)
Air: 20 days, was 30.
6

* (setf (air *dora*) 3010)
3010

* (setf (air *dora*) 1200)
Air: 8 days, was 20.
1200
```

Making the ship computed `air-days` and called its observer, with `nil` as the old value, because Cells treats a model's creation as the first change of every cell.  Six people changed the days to 20, the extra ten cubic metres didn't change the whole number of days, so the observer stayed quiet, and losing most of the air brought it down to 8.  It's the same behaviour as the library you wrote, with the cells inside an object's slots instead of in variables.

The names come from Cells: `defmodel` is its version of `defclass`, which makes the class and the `^` macros for its slots; `c-in` marks a slot that can be set from outside, and `c?` a slot computed from others.  Setting a slot made with `c?` from outside is an error, which keeps the formulas in charge of their own values.  Cells has much more, such as formulas that keep their previous value, models that contain other models, and observers for the creation and destruction of models, which its documentation, on GitHub, describes.

<ul class="pager">
  <li class="previous"><a href="/book/2-11-13-frp/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-11-15-sheet-language/">Next &raquo;</a><li>
</ul>
