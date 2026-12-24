<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-10-00-interactive/">Interactive Programming</a></li>
  <li class="active">Updating Old Instances</li>
</ol>

## Exercise 2.10.7

# Updating Old Instances


Prof wants masses in kilograms, for the catapult's new controller, and it's the same quantity in different units, so the old values can be converted, if something does it.  When a class is redefined, the Standard calls `update-instance-for-redefined-class` on each instance as it's updated, with the names of the slots added and discarded, and a property list of the discarded slots' old values.  A method on it, usually an `:after` method, can fill the new slots from the old values.

### In the REPL

```lisp
(ql:quickload '("bordeaux-threads" "lparallel") :silent t)

(load "catapult.lisp")

(defparameter *waiting* (list (make-instance 'cargo :what "wheat" :mass 100)
                              (make-instance 'cargo :what "rice" :mass 50)))

(defclass cargo ()
  ((what :initarg :what :reader what :documentation "What the load is.")
   (kilograms :initarg :kilograms :reader kilograms :documentation "Its mass, in kilograms."))
  (:documentation "A load for the catapult, weighed in kilograms."))

(defmethod update-instance-for-redefined-class :after
    ((cargo cargo) added discarded old-values &key)
  "Fill the KILOGRAMS slot of an old CARGO from the tonnes in its discarded MASS slot."
  (when (and (member 'kilograms added) (member 'mass discarded))
    (setf (slot-value cargo 'kilograms) (* 1000 (getf old-values 'mass)))))

(mapcar #'kilograms *waiting*)

(defun mass (cargo)
  "Return CARGO's mass in tonnes, as the rest of the catapult expects."
  (/ (kilograms cargo) 1000))

(defparameter *catapult* (start-catapult))

(dolist (cargo *waiting*)
  (lparallel.queue:push-queue cargo *loads*))

(ship "barley" 70)

(sleep 0.2)

(recent)

(stop-catapult *catapult*)
```

### What You Should See

```lisp
* (ql:quickload '("bordeaux-threads" "lparallel") :silent t)
("bordeaux-threads" "lparallel")

* (load "catapult.lisp")
T

* (defparameter *waiting* (list (make-instance 'cargo :what "wheat" :mass 100)
                                (make-instance 'cargo :what "rice" :mass 50)))
*WAITING*

* (defclass cargo ()
    ((what :initarg :what :reader what :documentation "What the load is.")
     (kilograms :initarg :kilograms :reader kilograms :documentation "Its mass, in kilograms."))
    (:documentation "A load for the catapult, weighed in kilograms."))
#<STANDARD-CLASS CARGO>

* (defmethod update-instance-for-redefined-class :after
      ((cargo cargo) added discarded old-values &key)
    "Fill the KILOGRAMS slot of an old CARGO from the tonnes in its discarded MASS slot."
    (when (and (member 'kilograms added) (member 'mass discarded))
      (setf (slot-value cargo 'kilograms) (* 1000 (getf old-values 'mass)))))
#<STANDARD-METHOD COMMON-LISP:UPDATE-INSTANCE-FOR-REDEFINED-CLASS :AFTER (CARGO
                                                                          T T T) {120452A513}>

* (mapcar #'kilograms *waiting*)
(100000 50000)

* (defun mass (cargo)
    "Return CARGO's mass in tonnes, as the rest of the catapult expects."
    (/ (kilograms cargo) 1000))
MASS

* (defparameter *catapult* (start-catapult))
*CATAPULT*

* (dolist (cargo *waiting*)
    (lparallel.queue:push-queue cargo *loads*))
NIL

* (ship "barley" 70)
;; Error (PROGRAM-ERROR): Invalid initialization argument: :MASS in call for class #<STANDARD-CLASS COMMON-LISP-USER::CARGO>. See also: The ANSI Standard, Section 7.1.2

* (sleep 0.2)
NIL

* (recent)
("wheat: 100 t at 2.4 km/s" "rice: 50 t at 2.4 km/s")

* (stop-catapult *catapult*)
:STOPPED
```

Each old load had its tonnes converted to kilograms as it was updated, the first time `kilograms` touched it.  `added` was `(kilograms)`, `discarded` was `(mass)`, and `old-values` held the old masses, which the method read with `getf`.

There's a snag in the last part, which the transcript shows: `ship` makes a new load with `:mass`, which the new class doesn't accept, so the barley never reached the queue, and the REPL got the error, not the catapult.  The new `mass` function keeps `launch` working for loads made the new way, but `ship` needs changing too, to `(make-instance 'cargo :what what :kilograms (* 1000 mass))`.  A class change ripples out to every function that makes or reads its instances, and the image only tells you about each one when it fails, which is a good reason to change classes in small steps.

`update-instance-for-redefined-class` runs once per instance, whenever that instance is next touched, which could be much later than the redefinition, and in another thread.  So the method should depend only on the instance and its old values, not on anything that might have changed in between.

<ul class="pager">
  <li class="previous"><a href="/book/2-10-06-redefining-classes/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-10-08-change-class/">Next &raquo;</a><li>
</ul>
