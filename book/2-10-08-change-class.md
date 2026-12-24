<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-10-00-interactive/">Interactive Programming</a></li>
  <li class="active">Changing an Object's Class</li>
</ol>

## Exercise 2.10.8

# Changing an Object's Class


Sometimes it's one object, not the class, that needs to change.  Mike has decided that a load of medicine for Earth should go first, and carefully, which makes it a different kind of cargo.  `change-class` turns an existing object into an instance of another class, in place: every variable, queue or list that holds the object still holds it, but its class, its slots and the methods that apply to it all change.  Slots with the same name in both classes keep their values, and `update-instance-for-different-class` lets you fill the rest, the way `update-instance-for-redefined-class` did in the last exercise.

### In the REPL

```lisp
(ql:quickload '("bordeaux-threads" "lparallel") :silent t)

(load "catapult.lisp")

(defclass urgent-cargo (cargo)
  ((reason :initarg :reason :reader reason :documentation "Why the load is urgent."))
  (:documentation "A load for the catapult that goes gently, and says why it's urgent."))

(defmethod update-instance-for-different-class :after ((old cargo) (new urgent-cargo) &key)
  "Give a load that has just become urgent a reason, if it has none."
  (unless (slot-boundp new 'reason)
    (setf (slot-value new 'reason) "no reason given")))

(defgeneric speed-for (cargo)
  (:documentation "Return the speed, in km/s, to give CARGO.")
  (:method ((cargo cargo)) 2.4)
  (:method ((cargo urgent-cargo)) 2.3))

(defun launch-speed (cargo)
  "Return the speed, in km/s, to give CARGO, by its class."
  (speed-for cargo))

(defparameter *medicine* (make-instance 'cargo :what "medicine" :mass 5))

(defparameter *queued* (list *medicine*))

(change-class *medicine* 'urgent-cargo :reason "an epidemic in Bombay")

(list (class-name (class-of (first *queued*))) (reason (first *queued*)) (mass (first *queued*)))

(defparameter *catapult* (start-catapult))

(lparallel.queue:push-queue *medicine* *loads*)

(ship "wheat" 100)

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

* (defclass urgent-cargo (cargo)
    ((reason :initarg :reason :reader reason :documentation "Why the load is urgent."))
    (:documentation "A load for the catapult that goes gently, and says why it's urgent."))
#<STANDARD-CLASS URGENT-CARGO>

* (defmethod update-instance-for-different-class :after ((old cargo) (new urgent-cargo) &key)
    "Give a load that has just become urgent a reason, if it has none."
    (unless (slot-boundp new 'reason)
      (setf (slot-value new 'reason) "no reason given")))
#<STANDARD-METHOD COMMON-LISP:UPDATE-INSTANCE-FOR-DIFFERENT-CLASS :AFTER (CARGO
                                                                          URGENT-CARGO) {1204F58203}>

* (defgeneric speed-for (cargo)
    (:documentation "Return the speed, in km/s, to give CARGO.")
    (:method ((cargo cargo)) 2.4)
    (:method ((cargo urgent-cargo)) 2.3))
#<STANDARD-GENERIC-FUNCTION SPEED-FOR (2)>

* (defun launch-speed (cargo)
    "Return the speed, in km/s, to give CARGO, by its class."
    (speed-for cargo))
LAUNCH-SPEED

* (defparameter *medicine* (make-instance 'cargo :what "medicine" :mass 5))
*MEDICINE*

* (defparameter *queued* (list *medicine*))
*QUEUED*

* (change-class *medicine* 'urgent-cargo :reason "an epidemic in Bombay")
#<URGENT-CARGO medicine, 5 t>

* (list (class-name (class-of (first *queued*))) (reason (first *queued*)) (mass (first *queued*)))
(URGENT-CARGO "an epidemic in Bombay" 5)

* (defparameter *catapult* (start-catapult))
*CATAPULT*

* (lparallel.queue:push-queue *medicine* *loads*)

* (ship "wheat" 100)
"wheat"

* (sleep 0.2)
NIL

* (recent 2)
("medicine: 5 t at 2.3 km/s" "wheat: 100 t at 2.4 km/s")

* (stop-catapult *catapult*)
:STOPPED
```

The object in `*queued*` is the same object as `*medicine*`, and it changed class with it: it's an `urgent-cargo` now, with a reason, and it kept its mass.  The initargs given to `change-class` filled `reason`; if there had been none, the `:after` method would have filled it instead.  The catapult launched the medicine at the urgent speed, picked by the new generic function, and the wheat at the ordinary one.

`change-class` is a powerful tool in a running program, because it changes an object without changing its identity: nothing that refers to it needs to know.  The Standard warns about one hazard: a method that's running on the object when its class changes may still assume the old class, and the consequences of that are undefined.  In a program with threads, that means changing the class of an object that another thread might be using only when you know it isn't, here before the object goes into the queue.

<ul class="pager">
  <li class="previous"><a href="/book/2-10-07-updating-instances/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-10-09-conditions/">Next &raquo;</a><li>
</ul>
