<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-11-00-interactive/">Interactive Programming</a></li>
  <li class="active">Redefining a Class</li>
</ol>

## Exercise 2.11.6

# Redefining a Class


Classes can change in a running program too.  Wyoh wants each load to record its destination, so that the catapult can aim it; that means a new slot in `cargo`, while loads made from the old class are still waiting in the queue.  Evaluating a new `defclass` for `cargo` changes the class itself, and every instance of it already in the image is updated to the new layout, keeping the values of the slots that are still there.

The Standard lets the implementation choose when an instance is updated, so long as it happens before any of its slots is next read or written; in practice, implementations update each instance the next time it's touched, and that's when an `:initform` fills in a new slot.

### In the REPL

```lisp
(ql:quickload '("bordeaux-threads" "lparallel") :silent t)

(load "catapult.lisp")

(defparameter *waiting* (make-instance 'cargo :what "wheat" :mass 100))

(defclass cargo ()
  ((what :initarg :what :reader what :documentation "What the load is.")
   (mass :initarg :mass :reader mass :documentation "Its mass, in tonnes.")
   (destination :initarg :destination :initform "Bombay" :reader destination
                :documentation "Where on Earth the load is going."))
  (:documentation "A load for the catapult, with a destination."))

(destination *waiting*)

(mass *waiting*)

(defun launch (cargo)
  "Throw CARGO towards its destination."
  (note "~A: ~A t to ~A at ~A km/s" (what cargo) (mass cargo) (destination cargo) (launch-speed cargo)))

(defparameter *catapult* (start-catapult))

(lparallel.queue:push-queue *waiting* *loads*)

(lparallel.queue:push-queue (make-instance 'cargo :what "rice" :mass 50 :destination "Sydney") *loads*)

(sleep 0.2)

(recent 2)

(stop-catapult *catapult*)
```

### What You Should See

```lisp
* (ql:quickload '("bordeaux-threads" "lparallel") :silent t)
("bordeaux-threads" "lparallel")

* (load "catapult.lisp")
T

* (defparameter *waiting* (make-instance 'cargo :what "wheat" :mass 100))
*WAITING*

* (defclass cargo ()
    ((what :initarg :what :reader what :documentation "What the load is.")
     (mass :initarg :mass :reader mass :documentation "Its mass, in tonnes.")
     (destination :initarg :destination :initform "Bombay" :reader destination
                  :documentation "Where on Earth the load is going."))
    (:documentation "A load for the catapult, with a destination."))
#<STANDARD-CLASS CARGO>

* (destination *waiting*)
"Bombay"

* (mass *waiting*)
100

* (defun launch (cargo)
    "Throw CARGO towards its destination."
    (note "~A: ~A t to ~A at ~A km/s" (what cargo) (mass cargo) (destination cargo) (launch-speed cargo)))
LAUNCH

* (defparameter *catapult* (start-catapult))
*CATAPULT*

* (lparallel.queue:push-queue *waiting* *loads*)

* (lparallel.queue:push-queue (make-instance 'cargo :what "rice" :mass 50 :destination "Sydney") *loads*)

* (sleep 0.2)
NIL

* (recent 2)
("wheat: 100 t to Bombay at 2.4 km/s" "rice: 50 t to Sydney at 2.4 km/s")

* (stop-catapult *catapult*)
:STOPPED
```

The wheat was made before the class had a `destination` slot, but it has one now, filled from the new `:initform`, and its mass is unchanged.  The rice was made from the new class, with a destination of its own.  The catapult's thread launched both with the new `launch`, which needed the new slot, and neither the thread nor the queue noticed the change.

The same `defclass` can also remove slots, rename readers, and change superclasses, and the instances follow.  A slot that's removed loses its value, though, and a slot that's renamed is treated as one slot removed and another added, so the value doesn't carry over.  The next exercise shows how to carry it over yourself.

<ul class="pager">
  <li class="previous"><a href="/book/2-11-05-old-code/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-11-07-updating-instances/">Next &raquo;</a><li>
</ul>
