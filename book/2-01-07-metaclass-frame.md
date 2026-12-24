<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-01-00-programming-paradigms/">Programming Paradigms</a></li>
  <li class="active">A Paradigm as a Metaclass</li>
</ol>

## Exercise 2.1.7

# A Paradigm as a Metaclass


The third tool goes deeper than names or the shape of code.  Every class in CLOS is an object too, an instance of a *metaclass*, and the metaclass decides how the class's instances behave: how they're made, and what happens when you read or change a slot.  The Metaobject Protocol, or MOP, is the set of generic functions that make those decisions, and you can specialize them for a metaclass of your own.  Chapter 2.21 covers the MOP in full.  Here is a first look, to show that a frame can be part of the object system itself.

`immutable-class` is a metaclass whose instances can't be changed once they're made.  The method on `(setf slot-value-using-class)` runs before every write to a slot of such an instance, and refuses the write if the slot already has a value.  Writes to unbound slots are allowed, because that's how `make-instance` fills them in the first place.  The MOP isn't part of the Common Lisp standard, so the library `closer-mop` gives you the same names on every implementation.

### In the REPL

```lisp
(ql:quickload "closer-mop" :silent t)

(defclass immutable-class (standard-class)
  ()
  (:documentation "A metaclass whose instances can't be changed once made."))

(defmethod closer-mop:validate-superclass ((class immutable-class)
                                           (superclass standard-class))
  t)

(defmethod (setf closer-mop:slot-value-using-class) :before
    (value (class immutable-class) object slot)
  (declare (ignore value))
  (when (closer-mop:slot-boundp-using-class class object slot)
    (error "~S is immutable: its ~(~A~) can't be changed."
           object (closer-mop:slot-definition-name slot))))

(defclass price ()
  ((item :initarg :item :reader price-item
         :documentation "What the price is for.")
   (amount :initarg :amount :reader price-amount
           :documentation "How much it costs."))
  (:metaclass immutable-class)
  (:documentation "A price that can't change once it's been set."))

(defparameter *eggs* (make-instance 'price :item 'eggs :amount 1/2))

(list (price-item *eggs*) (price-amount *eggs*))

(setf (slot-value *eggs* 'amount) 1)

(price-amount *eggs*)

(class-of (class-of *eggs*))
```

### What You Should See

```lisp
* (ql:quickload "closer-mop" :silent t)
("closer-mop")

* (defclass immutable-class (standard-class)
    ()
    (:documentation "A metaclass whose instances can't be changed once made."))
#<STANDARD-CLASS IMMUTABLE-CLASS>

* (defmethod closer-mop:validate-superclass ((class immutable-class)
                                             (superclass standard-class))
    t)
#<STANDARD-METHOD SB-MOP:VALIDATE-SUPERCLASS (IMMUTABLE-CLASS STANDARD-CLASS) {120D340343}>

* (defmethod (setf closer-mop:slot-value-using-class) :before
      (value (class immutable-class) object slot)
    (declare (ignore value))
    (when (closer-mop:slot-boundp-using-class class object slot)
      (error "~S is immutable: its ~(~A~) can't be changed."
             object (closer-mop:slot-definition-name slot))))
#<STANDARD-METHOD (COMMON-LISP:SETF SB-MOP:SLOT-VALUE-USING-CLASS) :BEFORE (T
                                                                            IMMUTABLE-CLASS
                                                                            T T) {120D4AC0D3}>

* (defclass price ()
    ((item :initarg :item :reader price-item
           :documentation "What the price is for.")
     (amount :initarg :amount :reader price-amount
             :documentation "How much it costs."))
    (:metaclass immutable-class)
    (:documentation "A price that can't change once it's been set."))
#<IMMUTABLE-CLASS PRICE>

* (defparameter *eggs* (make-instance 'price :item 'eggs :amount 1/2))
*EGGS*

* (list (price-item *eggs*) (price-amount *eggs*))
(EGGS 1/2)

* (setf (slot-value *eggs* 'amount) 1)
;; Error (SIMPLE-ERROR): #<PRICE {120DAE0623}> is immutable: its amount can't be changed.

* (price-amount *eggs*)
1/2

* (class-of (class-of *eggs*))
#<STANDARD-CLASS IMMUTABLE-CLASS>
```

`make-instance` fills both slots, because neither had a value yet, and the readers read them.  The attempt to change the price fails, with the message from the `:before` method, and the price is still 1/2.  This isn't a convention that someone can forget, like the documentation of a function that says "don't change this", and it isn't limited to one package's names: every way of writing a slot goes through `slot-value-using-class`, so every way is refused.

`validate-superclass` is part of the protocol too.  By default, CLOS refuses to let a class with one metaclass inherit from a class with a different one, because it can't know whether they're compatible.  The method says that an `immutable-class` may have ordinary standard classes as its superclasses, which is what `defclass` gives `price` when you don't name any.

The last form asks for the class of the class of `*eggs*`.  The class of `*eggs*` is `price`, and the class of `price` is `immutable-class`: the frame is an object, in the same image, that you can look at and change like any other.  That's what makes Common Lisp different from a language that hands you one object system and stops there.

<ul class="pager">
  <li class="previous"><a href="/book/2-01-06-macro-frame/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-01-08-domain-languages/">Next &raquo;</a><li>
</ul>
