<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-05-00-clos/">CLOS Object-Oriented Programming</a></li>
  <li class="active">Changing an Object's Class</li>
</ol>

## Exercise 2.5.16

# Changing an Object's Class


Alec wakes up in a new world again and again in the novel, each time with a different job and different money in his pocket, but still the same man.  CLOS can do that to an object.  Redefine a class with `defclass`, and its existing instances are updated to the new definition the next time they're touched, with new slots initialized and removed slots dropped.  `change-class` goes further: it moves one live object to a different class, keeping the slots the two classes share, so that every reference to the object sees the change.

Both call a generic function you can add methods to: `update-instance-for-redefined-class` after a redefinition, and `update-instance-for-different-class` after `change-class`.

### In the REPL

```lisp
(defclass traveller ()
  ((name :initarg :name :reader name :documentation "What the traveller is called.")
   (cash :initarg :cash :initform 0 :accessor cash :documentation "Money on hand."))
  (:documentation "Someone moving from world to world."))

(defparameter *alec* (make-instance 'traveller :name "Alec" :cash 40))

(defclass traveller ()
  ((name :initarg :name :reader name :documentation "What the traveller is called.")
   (cash :initarg :cash :initform 0 :accessor cash :documentation "Money on hand.")
   (world :initarg :world :initform "Kansas" :accessor world
          :documentation "The world the traveller is in."))
  (:documentation "Someone moving from world to world, now with a world."))

(list (name *alec*) (cash *alec*) (world *alec*))

(defclass dishwasher (traveller)
  ((wage :initarg :wage :initform 1 :reader wage :documentation "Pay for an hour."))
  (:documentation "Alec, as he is in most worlds."))

(defmethod update-instance-for-different-class :after
    ((old traveller) (new dishwasher) &key)
  (setf (cash new) 0
        (world new) "Texas"))

(defparameter *same-alec* *alec*)

(class-name (class-of (change-class *alec* 'dishwasher)))

(list (class-name (class-of *same-alec*)) (name *same-alec*) (cash *same-alec*)
      (world *same-alec*) (wage *same-alec*) (eq *alec* *same-alec*))
```

### What You Should See

```lisp
* (defclass traveller ()
    ((name :initarg :name :reader name :documentation "What the traveller is called.")
     (cash :initarg :cash :initform 0 :accessor cash :documentation "Money on hand."))
    (:documentation "Someone moving from world to world."))
#<STANDARD-CLASS TRAVELLER>

* (defparameter *alec* (make-instance 'traveller :name "Alec" :cash 40))
*ALEC*

* (defclass traveller ()
    ((name :initarg :name :reader name :documentation "What the traveller is called.")
     (cash :initarg :cash :initform 0 :accessor cash :documentation "Money on hand.")
     (world :initarg :world :initform "Kansas" :accessor world
            :documentation "The world the traveller is in."))
    (:documentation "Someone moving from world to world, now with a world."))
#<STANDARD-CLASS TRAVELLER>

* (list (name *alec*) (cash *alec*) (world *alec*))
("Alec" 40 "Kansas")

* (defclass dishwasher (traveller)
    ((wage :initarg :wage :initform 1 :reader wage :documentation "Pay for an hour."))
    (:documentation "Alec, as he is in most worlds."))
#<STANDARD-CLASS DISHWASHER>

* (defmethod update-instance-for-different-class :after
      ((old traveller) (new dishwasher) &key)
    (setf (cash new) 0
          (world new) "Texas"))
#<STANDARD-METHOD COMMON-LISP:UPDATE-INSTANCE-FOR-DIFFERENT-CLASS :AFTER (TRAVELLER
                                                                          DISHWASHER) {12023A35E3}>

* (defparameter *same-alec* *alec*)
*SAME-ALEC*

* (class-name (class-of (change-class *alec* 'dishwasher)))
DISHWASHER

* (list (class-name (class-of *same-alec*)) (name *same-alec*) (cash *same-alec*)
        (world *same-alec*) (wage *same-alec*) (eq *alec* *same-alec*))
(DISHWASHER "Alec" 0 "Texas" 1 T)
```

Redefining `traveller` with a `world` slot updated Alec on his next access: he kept his name and cash, and his new slot got its initform.  Nothing had to be done to the instance itself, which is why CLOS classes can be developed at the REPL while their instances are in use, as Chapter 2.10 shows.

`change-class` moved Alec, the very object, into `dishwasher`.  `*same-alec*` holds the same object, and sees the change: its class is `dishwasher`, it has a wage, and the `:after` method on `update-instance-for-different-class` emptied his pockets and put him in Texas, as the novel tends to.  He's still `eq` to himself, which is the point: everything that referred to Alec before refers to him still.

This is something no frame in Part Two so far could do.  In the pure frame, you'd make a new dishwasher and leave the old traveller as it was; in the imperative frame, you'd copy fields into a new struct by hand.  CLOS treats an object's class as part of its state, which can change like any other, and that's both its power and the reason to use it carefully: a method that was right for an object a moment ago may not apply to it now.

<ul class="pager">
  <li class="previous"><a href="/book/2-05-15-printing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-05-17-prototypes/">Next &raquo;</a><li>
</ul>
