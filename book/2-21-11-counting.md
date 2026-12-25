<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-21-00-mop/">The Metaobject Protocol</a></li>
  <li class="active">Counting Instances</li>
</ol>

## Exercise 2.21.11

# Counting Instances


A metaclass can change what happens when instances are made.  `make-instance` calls `allocate-instance` on the class to get the storage, then `initialize-instance` on the new object; a method on `allocate-instance`, specialized on the metaclass, runs for every class of that metaclass, whatever its slots.  An `:after` method that increments a counter in the class gives every class of the metaclass a count of its instances, without a line of code in the classes themselves.

One surprise is worth meeting on purpose.  CLOS may allocate an instance of a class for its own use: the *class prototype*, an instance whose slots are never initialized, which the MOP uses when it needs an instance to call a method on, such as when it finalizes the class.  It goes through `allocate-instance` too, and is counted.

Create `counted.lisp`:

```lisp
;;;; counted.lisp --- a metaclass whose classes count their instances

(defclass counted-class (standard-class)
  ((instances :initform 0 :accessor instance-count
              :documentation "How many instances of the class have been allocated."))
  (:documentation "A metaclass whose classes count how many instances they allocate."))

(defmethod c2mop:validate-superclass ((class counted-class) (superclass standard-class))
  t)

(defmethod allocate-instance :after ((class counted-class) &rest initargs)
  (declare (ignore initargs))
  (incf (instance-count class)))
```

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(load "counted.lisp")

(defclass water-brother ()
  ((name :initarg :name :reader name :documentation "The brother's name."))
  (:metaclass counted-class)
  (:documentation "Someone who has shared water with Mike."))

(instance-count (find-class 'water-brother))

(dolist (name '("Jill" "Ben" "Jubal" "Anne"))
  (make-instance 'water-brother :name name))

(instance-count (find-class 'water-brother))

(c2mop:class-prototype (find-class 'water-brother))

(instance-count (find-class 'water-brother))

(slot-boundp (c2mop:class-prototype (find-class 'water-brother)) 'name)
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (load "counted.lisp")
T

* (defclass water-brother ()
    ((name :initarg :name :reader name :documentation "The brother's name."))
    (:metaclass counted-class)
    (:documentation "Someone who has shared water with Mike."))
#<COUNTED-CLASS WATER-BROTHER>

* (instance-count (find-class 'water-brother))
0

* (dolist (name '("Jill" "Ben" "Jubal" "Anne"))
    (make-instance 'water-brother :name name))
NIL

* (instance-count (find-class 'water-brother))
5

* (c2mop:class-prototype (find-class 'water-brother))
#<WATER-BROTHER {1201AD9B03}>

* (instance-count (find-class 'water-brother))
5

* (slot-boundp (c2mop:class-prototype (find-class 'water-brother)) 'name)
NIL
```

No instances before any were made, and five after the four brothers: one more than were made, because SBCL allocated the class prototype when the class was finalized, just before the first instance was made, uninitialized, with its `name` slot unbound.  Asking for the prototype afterwards didn't allocate another, since it already existed.  Whether, and when, an implementation makes a prototype is up to it, so a count that must be exact should count in `initialize-instance` instead, which the prototype never goes through.

The counter lives in the class, a metaobject, so every class of the metaclass has its own, and the classes themselves say nothing about counting.  That separation is the MOP's main use: behaviour that applies to every class of a kind, written once, in the metaclass.

<ul class="pager">
  <li class="previous"><a href="/book/2-21-10-metaclasses/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-21-12-slot-access/">Next &raquo;</a><li>
</ul>
