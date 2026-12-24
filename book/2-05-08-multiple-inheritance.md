<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-05-00-clos/">CLOS Object-Oriented Programming</a></li>
  <li class="active">Multiple Inheritance</li>
</ol>

## Exercise 2.5.8

# Multiple Inheritance


A class can have more than one superclass.  It inherits the slots of all of them, and every one of their methods applies to it.  When two superclasses define a slot with the same name, the instance gets one slot, whose options are combined; when two superclasses have methods for the same generic function, CLOS has to choose.  It chooses by the *class precedence list*: an ordering of the class and all its superclasses, from most specific to least, which puts each class before its superclasses and keeps the order in which each class listed its own.

The commonest use of multiple inheritance is the *mixin*: a small class that adds one ability, meant to be combined with others rather than used alone.  The class precedence list is part of the Metaobject Protocol, which Chapter 2.21 covers; the portable way to read it is through the closer-mop library.

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(defclass person ()
  ((name :initarg :name :reader name :documentation "What the person is called."))
  (:documentation "Someone in one of Alec's worlds."))

(defclass worker ()
  ((wage :initarg :wage :initform 0 :reader wage :documentation "Pay for an hour's work."))
  (:documentation "A mixin for anyone who works for a wage."))

(defclass traveller ()
  ((world :initarg :world :initform "unknown" :accessor world
          :documentation "The world the traveller is in now."))
  (:documentation "A mixin for anyone who can be moved between worlds."))

(defclass dishwasher (person worker traveller)
  ()
  (:documentation "Alec, as he is in most of the worlds he lands in."))

(defparameter *alec* (make-instance 'dishwasher :name "Alec" :wage 1 :world "Texas"))

(list (name *alec*) (wage *alec*) (world *alec*))

(mapcar #'class-name (closer-mop:class-precedence-list (find-class 'dishwasher)))

(defgeneric describe-role (who)
  (:documentation "Return a phrase describing WHO's role."))

(defmethod describe-role ((who worker)) "works for a wage")

(defmethod describe-role ((who traveller)) "moves between worlds")

(describe-role *alec*)

(defclass wanderer (traveller worker)
  ()
  (:documentation "The same mixins, in the other order."))

(describe-role (make-instance 'wanderer))
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (defclass person ()
    ((name :initarg :name :reader name :documentation "What the person is called."))
    (:documentation "Someone in one of Alec's worlds."))
#<STANDARD-CLASS PERSON>

* (defclass worker ()
    ((wage :initarg :wage :initform 0 :reader wage :documentation "Pay for an hour's work."))
    (:documentation "A mixin for anyone who works for a wage."))
#<STANDARD-CLASS WORKER>

* (defclass traveller ()
    ((world :initarg :world :initform "unknown" :accessor world
            :documentation "The world the traveller is in now."))
    (:documentation "A mixin for anyone who can be moved between worlds."))
#<STANDARD-CLASS TRAVELLER>

* (defclass dishwasher (person worker traveller)
    ()
    (:documentation "Alec, as he is in most of the worlds he lands in."))
#<STANDARD-CLASS DISHWASHER>

* (defparameter *alec* (make-instance 'dishwasher :name "Alec" :wage 1 :world "Texas"))
*ALEC*

* (list (name *alec*) (wage *alec*) (world *alec*))
("Alec" 1 "Texas")

* (mapcar #'class-name (closer-mop:class-precedence-list (find-class 'dishwasher)))
(DISHWASHER PERSON WORKER TRAVELLER STANDARD-OBJECT SB-PCL::SLOT-OBJECT T)

* (defgeneric describe-role (who)
    (:documentation "Return a phrase describing WHO's role."))
#<STANDARD-GENERIC-FUNCTION DESCRIBE-ROLE (0)>

* (defmethod describe-role ((who worker)) "works for a wage")
#<STANDARD-METHOD DESCRIBE-ROLE (WORKER) {120D609353}>

* (defmethod describe-role ((who traveller)) "moves between worlds")
#<STANDARD-METHOD DESCRIBE-ROLE (TRAVELLER) {120D60E6D3}>

* (describe-role *alec*)
"works for a wage"

* (defclass wanderer (traveller worker)
    ()
    (:documentation "The same mixins, in the other order."))
#<STANDARD-CLASS WANDERER>

* (describe-role (make-instance 'wanderer))
"moves between worlds"
```

A dishwasher has the slots of all three of its superclasses, and the class precedence list puts them in the order they were written, after the class itself and before `standard-object` and `t`, which every class inherits from.  `sb-pcl::slot-object` between them is one of SBCL's own internal classes; other implementations have their own.  `closer-mop:class-precedence-list` needs the class to be *finalized*, which `make-instance` did; on a class with no instances yet, call `closer-mop:ensure-finalized` first.

Both mixins have a method on `describe-role`, so both apply to a dishwasher, and CLOS runs the one whose class comes first in the precedence list: `worker`, so Alec "works for a wage".  For a `wanderer`, which lists the same mixins the other way round, the traveller's method wins.  The order of superclasses is a decision about which ability takes precedence, and it's written in one place, the `defclass`.

Some languages forbid multiple inheritance because of the conflicts it can cause.  CLOS resolves them with a rule you can read, and the mixin style keeps them rare: each mixin adds slots and methods of its own, and only the class that combines them has to think about their order.

<ul class="pager">
  <li class="previous"><a href="/book/2-05-07-inheritance/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-05-09-defgeneric/">Next &raquo;</a><li>
</ul>
