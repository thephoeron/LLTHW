<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-30-00-review/">Term Project: Part Two in Review</a></li>
  <li class="active">Slots That Keep a Log</li>
</ol>

## Exercise 2.30.4

# Slots That Keep a Log


A ship keeps a log, and so will the watch bill: every change to a trooper's rank, qualifications or hours, recorded as it happens.  Writing a `push` into every function that changes a slot would work, until someone forgets one.  Chapter 2.21 showed the better way: the metaobject protocol lets a class's *metaclass* decide what happens when any slot of its instances is set, through `(setf slot-value-using-class)`, which every slot write goes through, whether by an accessor, `setf` of `slot-value`, or initialization.  An `:after` method on it, specialized on a metaclass of our own, `logged-class`, records the object's name, the slot, and the new value in `*changes*`, for every class whose `:metaclass` is `logged-class`, and no other.

`validate-superclass` says that a `logged-class` may have a `standard-class` as a superclass, which the protocol requires before it will mix the two.  The log is shared by every thread that changes a slot, and Challenge Three's troopers will stand their watches in threads, so the push happens with a lock held, as Chapter 2.9 taught.

Create `logged.lisp`:

```lisp
(in-package :watch-bill)

(defvar *changes* '()
  "Every change to a slot of an instance of a logged class, most recent first, as (name slot value).")

(defvar *changes-lock* (bt:make-lock "changes")
  "The lock held while *CHANGES* is changed.")

(defclass logged-class (standard-class) ()
  (:documentation "A metaclass whose instances record every change to their slots in *CHANGES*."))

(defmethod closer-mop:validate-superclass ((class logged-class) (superclass standard-class))
  t)

(defmethod (setf closer-mop:slot-value-using-class) :after (value (class logged-class) object slot)
  (bt:with-lock-held (*changes-lock*)
    (push (list (if (slot-boundp object 'name) (slot-value object 'name) '?)
                (closer-mop:slot-definition-name slot)
                value)
          *changes*)))
```

Add the component `logged` to `watch-bill.asd`, after `types`.

Add to the exports in `package.lisp`:

```lisp
#:logged-class #:*changes*
```

### In the REPL

```lisp
(ql:quickload "watch-bill" :silent t)

(in-package :watch-bill)

(defclass lamp ()
  ((name :initarg :name)
   (lit :initarg :lit :accessor lit))
  (:metaclass logged-class))

(setf *changes* '())

(defparameter *lamp* (make-instance 'lamp :name 'port-light :lit nil))

(setf (lit *lamp*) t)

(setf (slot-value *lamp* 'lit) nil)

*changes*

(class-of (class-of *lamp*))
```

### What You Should See

```lisp
* (ql:quickload "watch-bill" :silent t)
("watch-bill")

* (in-package :watch-bill)
#<PACKAGE "WATCH-BILL">

* (defclass lamp ()
    ((name :initarg :name)
     (lit :initarg :lit :accessor lit))
    (:metaclass logged-class))
#<LOGGED-CLASS WATCH-BILL::LAMP>

* (setf *changes* '())
NIL

* (defparameter *lamp* (make-instance 'lamp :name 'port-light :lit nil))
*LAMP*

* (setf (lit *lamp*) t)
T

* (setf (slot-value *lamp* 'lit) nil)
NIL

* *changes*
((PORT-LIGHT LIT NIL) (PORT-LIGHT LIT T) (PORT-LIGHT LIT NIL)
 (PORT-LIGHT NAME PORT-LIGHT))

* (class-of (class-of *lamp*))
#<STANDARD-CLASS WATCH-BILL:LOGGED-CLASS>
```

A test class, `lamp`, shows the log at work.  Making the lamp set both its slots, the name first, so the name is known when `lit` is set, and the log recorded both; then the accessor and `slot-value` each set `lit`, and each was recorded, most recent first.  The first entry would have said `?` for the object if `lit` had been initialized before `name`, which is why the method checks.  The lamp's class is an instance of our metaclass, so the class of its class is `logged-class`, which is itself an ordinary class, an instance of `standard-class`, as the printed object says.

None of this code knows about lamps, or about the troopers the next exercise defines: any class with `(:metaclass logged-class)` keeps a log, and nothing else changes.

### Your Own Schedule

Give your project a logged metaclass, and decide what your log should record for each change; a time, the thread, or the old value as well as the new are all reasonable additions.

<ul class="pager">
  <li class="previous"><a href="/book/2-30-03-types/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-30-05-crew/">Next &raquo;</a><li>
</ul>
