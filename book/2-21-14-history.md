<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-21-00-mop/">The Metaobject Protocol</a></li>
  <li class="active">Slots with a History</li>
</ol>

## Exercise 2.21.14

# Slots with a History


Lazarus's lawyers want to know not only what Richard's accounts hold, but what they held before.  A metaclass can keep that for every slot of every object of its classes: before each write, if the slot already has a value, push the old value onto a record of that slot's history, kept outside the object, so the classes need no extra slots for it.

The record is a hash table from objects to their histories, and an ordinary hash table would keep every object it mentions alive for ever, since the table refers to it.  A *weak* hash table doesn't: an entry whose key is no longer referenced anywhere else can be removed by the garbage collector.  Weak tables aren't in the standard, and every implementation offers them differently, so the portable way is the trivial-garbage library, in Quicklisp, whose `make-weak-hash-table` takes a `:weakness` argument.

Create `history.lisp`:

```lisp
;;;; history.lisp --- a metaclass whose classes remember every value their slots have held

(defvar *histories* (trivial-garbage:make-weak-hash-table :weakness :key :test 'eq)
  "A weak hash table from each object of a history class to a hash table from slot names to lists of past values, newest first.")

(defclass history-class (standard-class) ()
  (:documentation "A metaclass whose classes remember the past values of every slot."))

(defmethod c2mop:validate-superclass ((class history-class) (superclass standard-class))
  t)

(defmethod (setf c2mop:slot-value-using-class) :before (value (class history-class) object slot)
  (declare (ignore value))
  (when (c2mop:slot-boundp-using-class class object slot)
    (let ((table (or (gethash object *histories*)
                     (setf (gethash object *histories*) (make-hash-table)))))
      (push (c2mop:slot-value-using-class class object slot)
            (gethash (c2mop:slot-definition-name slot) table)))))

(defun slot-history (object slot-name)
  "Return the values OBJECT's slot named SLOT-NAME has held, oldest first, ending with its present value."
  (append (reverse (let ((table (gethash object *histories*)))
                     (and table (gethash slot-name table))))
          (list (slot-value object slot-name))))
```

### In the REPL

```lisp
(ql:quickload '("closer-mop" "trivial-garbage") :silent t)

(load "history.lisp")

(defclass account ()
  ((owner :initarg :owner :reader owner :documentation "Whose account it is.")
   (balance :initarg :balance :accessor balance :documentation "How much is in it."))
  (:metaclass history-class)
  (:documentation "An account whose every past balance is remembered."))

(defparameter *richard* (make-instance 'account :owner "Richard" :balance 100))

(setf (balance *richard*) 5000)

(decf (balance *richard*) 1200)

(setf (balance *richard*) 0)

(slot-history *richard* 'balance)

(slot-history *richard* 'owner)

(hash-table-count *histories*)
```

### What You Should See

```lisp
* (ql:quickload '("closer-mop" "trivial-garbage") :silent t)
("closer-mop" "trivial-garbage")

* (load "history.lisp")
T

* (defclass account ()
    ((owner :initarg :owner :reader owner :documentation "Whose account it is.")
     (balance :initarg :balance :accessor balance :documentation "How much is in it."))
    (:metaclass history-class)
    (:documentation "An account whose every past balance is remembered."))
#<HISTORY-CLASS ACCOUNT>

* (defparameter *richard* (make-instance 'account :owner "Richard" :balance 100))
*RICHARD*

* (setf (balance *richard*) 5000)
5000

* (decf (balance *richard*) 1200)
3800

* (setf (balance *richard*) 0)
0

* (slot-history *richard* 'balance)
(100 5000 3800 0)

* (slot-history *richard* 'owner)
("Richard")

* (hash-table-count *histories*)
1
```

The balance's history runs from its first value, 100, through each change, to its present value, 0; the owner's has only its present value, since it was set once.  The table of histories has one entry, for Richard's account, the only object that has ever changed a slot.

The method reads the old value with `slot-value-using-class` and checks whether the slot is bound with `slot-boundp-using-class`, the MOP's own functions, rather than `slot-value`, which would go through the protocol again; here that would be harmless, but in a metaclass that also intercepted reads, it could recurse.  The first write of every slot, during `initialize-instance`, finds the slot unbound, and records nothing, which is why the history starts with the initial value instead of with nothing.

<ul class="pager">
  <li class="previous"><a href="/book/2-21-13-slot-options/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-21-15-data-types/">Next &raquo;</a><li>
</ul>
