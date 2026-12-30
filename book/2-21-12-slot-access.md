<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-21-00-mop/">The Metaobject Protocol</a></li>
  <li class="active">The Slot-Access Protocol</li>
</ol>

## Exercise 2.21.12

# The Slot-Access Protocol


Every read and write of a slot of a standard object, whether by `slot-value`, a reader, a writer or `with-slots`, goes through a generic function in the MOP: `c2mop:slot-value-using-class` to read, and its `setf` to write, each called with the class, the object and the effective slot definition.  A metaclass can specialize them, and see, change or refuse every access to every slot of every one of its classes.  It's the hook behind persistent objects, which load their slots from a database on first read, and behind every kind of observed or validated slot.

This exercise logs accesses: a metaclass whose classes record, in a list, each slot read and each slot written, with the value.  The methods are `:after` methods, so the access itself is the standard one, and they only watch.

Create `logged.lisp`:

```lisp
;;;; logged.lisp --- a metaclass whose classes log every slot access

(defvar *access-log* '()
  "Each slot access on an instance of a logged class, newest first, as a list of the operation, the slot's name and the value.")

(defclass logged-class (standard-class) ()
  (:documentation "A metaclass whose classes log every read and write of their slots in *ACCESS-LOG*."))

(defmethod c2mop:validate-superclass ((class logged-class) (superclass standard-class))
  t)

(defmethod c2mop:slot-value-using-class :around ((class logged-class) object slot)
  (declare (ignore object))
  (let ((value (call-next-method)))
    (push (list :read (c2mop:slot-definition-name slot) value) *access-log*)
    value))

(defmethod (setf c2mop:slot-value-using-class) :after (value (class logged-class) object slot)
  (declare (ignore object))
  (push (list :write (c2mop:slot-definition-name slot) value) *access-log*))
```

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(load "logged.lisp")

(defclass bank-account ()
  ((owner :initarg :owner :reader owner :documentation "Whose account it is.")
   (balance :initarg :balance :accessor balance :documentation "How much is in it."))
  (:metaclass logged-class)
  (:documentation "One of Richard's accounts, which Lazarus's lawyers watch."))

(defparameter *account* (make-instance 'bank-account :owner "Richard" :balance 1000000))

(incf (balance *account*) 250000)

(owner *account*)

(reverse *access-log*)

(with-slots (balance) *account*
  (setf balance (floor balance 2)))

(first *access-log*)
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (load "logged.lisp")
T

* (defclass bank-account ()
    ((owner :initarg :owner :reader owner :documentation "Whose account it is.")
     (balance :initarg :balance :accessor balance :documentation "How much is in it."))
    (:metaclass logged-class)
    (:documentation "One of Richard's accounts, which Lazarus's lawyers watch."))
#<LOGGED-CLASS BANK-ACCOUNT>

* (defparameter *account* (make-instance 'bank-account :owner "Richard" :balance 1000000))
*ACCOUNT*

* (incf (balance *account*) 250000)
1250000

* (owner *account*)
"Richard"

* (reverse *access-log*)
((:WRITE OWNER "Richard") (:WRITE BALANCE 1000000) (:READ BALANCE 1000000)
 (:WRITE BALANCE 1250000) (:READ OWNER "Richard"))

* (with-slots (balance) *account*
    (setf balance (floor balance 2)))
625000

* (first *access-log*)
(:WRITE BALANCE 625000)
```

Making the account wrote both slots, through `initialize-instance`, which uses the same protocol; `incf` read the balance and wrote the sum; and reading the owner was logged too.  `with-slots` went through the protocol as well, so its write was logged: there's no way to reach a standard object's slots that the metaclass can't see, short of the implementation's internals.

The read method is an `:around` method because it needs the value, which only the primary method returns, and an `:after` method doesn't see; the write method can be an `:after` method, since the new value is its first argument.  Every access now costs a generic function call and a `push`, which is why implementations normally optimize slot access on standard classes into a single memory reference, and why defining these methods turns that optimization off, as Exercise 2.21.18 measures.

<ul class="pager">
  <li class="previous"><a href="/book/2-21-11-counting/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-21-13-slot-options/">Next &raquo;</a><li>
</ul>
