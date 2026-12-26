<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-21-00-mop/">The Metaobject Protocol</a></li>
  <li class="active">Slot Options of Your Own</li>
</ol>

## Exercise 2.21.13

# Slot Options of Your Own


`defclass` passes any slot option it doesn't recognize to the metaclass, which can accept it, by using a slot-definition class of its own that has a slot, and an initarg, for the option.  This exercise adds `:check`, the name of a function that every value stored in the slot must satisfy.  A *direct* slot definition class records the option as written; an *effective* one records the check that applies, computed from all the direct definitions of the slot, in the class and its superclasses, by a method on `compute-effective-slot-definition`; and a method on the slot-writing protocol calls the check before every store.

The option is the *name* of a function, not a `lambda` expression, because slot options other than `:initform` aren't evaluated: `defclass` would pass the list `(lambda (x) ...)` along as it is, which can't be called.  A symbol can be, with `funcall`, which looks up its global function when the check runs.

Create `checked.lisp`:

```lisp
;;;; checked.lisp --- a metaclass whose slots accept a :check option

(defclass checked-class (standard-class) ()
  (:documentation "A metaclass whose slots may have a :CHECK option, naming a function every value stored must satisfy."))

(defmethod c2mop:validate-superclass ((class checked-class) (superclass standard-class))
  t)

(defclass checked-direct-slot (c2mop:standard-direct-slot-definition)
  ((check :initarg :check :initform nil :reader slot-check
          :documentation "The name of the function values must satisfy, as written in this slot's definition, or NIL."))
  (:documentation "A direct slot definition with a :CHECK option."))

(defclass checked-effective-slot (c2mop:standard-effective-slot-definition)
  ((check :initform nil :accessor slot-check
          :documentation "The name of the function values must satisfy, from the most specific definition that gives one, or NIL."))
  (:documentation "An effective slot definition with a check."))

(defmethod c2mop:direct-slot-definition-class ((class checked-class) &rest initargs)
  (declare (ignore initargs))
  (find-class 'checked-direct-slot))

(defmethod c2mop:effective-slot-definition-class ((class checked-class) &rest initargs)
  (declare (ignore initargs))
  (find-class 'checked-effective-slot))

(defmethod c2mop:compute-effective-slot-definition ((class checked-class) name direct-slots)
  (declare (ignore name))
  (let ((effective (call-next-method)))
    (setf (slot-check effective)
          (some (lambda (direct) (and (typep direct 'checked-direct-slot) (slot-check direct))) direct-slots))
    effective))

(defmethod (setf c2mop:slot-value-using-class) :before (value (class checked-class) object (slot checked-effective-slot))
  (declare (ignore object))
  (let ((check (slot-check slot)))
    (when (and check (not (funcall check value)))
      (error "~S isn't a valid value for the slot ~S: it fails ~S." value (c2mop:slot-definition-name slot) check))))
```

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(load "checked.lisp")

(defun positive-integer-p (object)
  "Return true if OBJECT is an integer greater than zero."
  (and (integerp object) (plusp object)))

(defclass fair-witness ()
  ((name :initarg :name :reader name :check stringp :documentation "The witness's name.")
   (cases :initarg :cases :accessor cases :check positive-integer-p :documentation "How many times the witness has testified."))
  (:metaclass checked-class)
  (:documentation "A Fair Witness, whose record must be accurate."))

(defparameter *anne* (make-instance 'fair-witness :name "Anne" :cases 812))

(incf (cases *anne*))

(setf (cases *anne*) -1)

(make-instance 'fair-witness :name 'anne :cases 1)

(cases *anne*)

(mapcar (lambda (slot) (list (c2mop:slot-definition-name slot) (slot-check slot)))
        (c2mop:class-slots (find-class 'fair-witness)))
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (load "checked.lisp")
T

* (defun positive-integer-p (object)
    "Return true if OBJECT is an integer greater than zero."
    (and (integerp object) (plusp object)))
POSITIVE-INTEGER-P

* (defclass fair-witness ()
    ((name :initarg :name :reader name :check stringp :documentation "The witness's name.")
     (cases :initarg :cases :accessor cases :check positive-integer-p :documentation "How many times the witness has testified."))
    (:metaclass checked-class)
    (:documentation "A Fair Witness, whose record must be accurate."))
#<CHECKED-CLASS FAIR-WITNESS>

* (defparameter *anne* (make-instance 'fair-witness :name "Anne" :cases 812))
*ANNE*

* (incf (cases *anne*))
813

* (setf (cases *anne*) -1)
;; Error (SIMPLE-ERROR): -1 isn't a valid value for the slot CASES: it fails POSITIVE-INTEGER-P.

* (make-instance 'fair-witness :name 'anne :cases 1)
;; Error (SIMPLE-ERROR): ANNE isn't a valid value for the slot NAME: it fails STRINGP.

* (cases *anne*)
813

* (mapcar (lambda (slot) (list (c2mop:slot-definition-name slot) (slot-check slot)))
          (c2mop:class-slots (find-class 'fair-witness)))
((NAME STRINGP) (CASES POSITIVE-INTEGER-P))
```

Anne's record took 812 cases, and 813 after `incf`, but refused -1, and a witness named by a symbol instead of a string couldn't be made at all, since `initialize-instance` stores through the same protocol.  The failed store left the slot as it was, 813, because the check runs in a `:before` method, before anything is written.  Each effective slot records its check, the name of a function, found by `some` among the direct definitions, most specific first, as the MOP hands them over.

The effective slot class must be a subclass of `standard-effective-slot-definition` for CLOS to store and find the slot normally; the methods on `direct-slot-definition-class` and `effective-slot-definition-class` are how a metaclass says which classes to use, and receive the slot's initargs, so a metaclass could choose a different class for different slots.

<ul class="pager">
  <li class="previous"><a href="/book/2-21-12-slot-access/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-21-14-history/">Next &raquo;</a><li>
</ul>
