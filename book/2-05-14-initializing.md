<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-05-00-clos/">CLOS Object-Oriented Programming</a></li>
  <li class="active">Initializing Objects</li>
</ol>

## Exercise 2.5.14

# Initializing Objects


`make-instance` does more than fill slots from its arguments.  It calls `initialize-instance` on the new object, which calls `shared-initialize`, which fills each slot from its initarg or, failing that, its initform.  Those are generic functions, so you can add methods to them, and the usual place is an `:after` method on `initialize-instance`, which runs once the slots are filled: it can compute a slot from the others, or check that the arguments make sense.  `:default-initargs`, a class option, gives initargs default values, which is different from an initform, because a default initarg can be inherited and overridden as an argument, not as a slot.

`reinitialize-instance` runs `shared-initialize` again on an existing object, with new initargs, which is how you'd reset part of an object without making a new one.

### In the REPL

```lisp
(defclass traveller ()
  ((name :initarg :name :reader name :documentation "What the traveller is called.")
   (world :initarg :world :accessor world :documentation "The world the traveller is in.")
   (cash :initarg :cash :accessor cash :documentation "Money, in the local currency.")
   (greeting :reader greeting :documentation "A line computed when the traveller is made."))
  (:default-initargs :world "Kansas" :cash 0)
  (:documentation "Someone moving from world to world."))

(defmethod initialize-instance :after ((traveller traveller) &key)
  (unless (stringp (name traveller))
    (error "A traveller's name must be a string, not ~S." (name traveller)))
  (setf (slot-value traveller 'greeting)
        (format nil "~A, newly arrived in ~A." (name traveller) (world traveller))))

(defparameter *alec* (make-instance 'traveller :name "Alec" :cash 40))

(list (world *alec*) (cash *alec*) (greeting *alec*))

(make-instance 'traveller :name 7)

(progn (reinitialize-instance *alec* :world "Texas" :cash 2)
       (list (world *alec*) (cash *alec*) (greeting *alec*)))
```

### What You Should See

```lisp
* (defclass traveller ()
    ((name :initarg :name :reader name :documentation "What the traveller is called.")
     (world :initarg :world :accessor world :documentation "The world the traveller is in.")
     (cash :initarg :cash :accessor cash :documentation "Money, in the local currency.")
     (greeting :reader greeting :documentation "A line computed when the traveller is made."))
    (:default-initargs :world "Kansas" :cash 0)
    (:documentation "Someone moving from world to world."))
#<STANDARD-CLASS TRAVELLER>

* (defmethod initialize-instance :after ((traveller traveller) &key)
    (unless (stringp (name traveller))
      (error "A traveller's name must be a string, not ~S." (name traveller)))
    (setf (slot-value traveller 'greeting)
          (format nil "~A, newly arrived in ~A." (name traveller) (world traveller))))
#<STANDARD-METHOD COMMON-LISP:INITIALIZE-INSTANCE :AFTER (TRAVELLER) {1201E14563}>

* (defparameter *alec* (make-instance 'traveller :name "Alec" :cash 40))
*ALEC*

* (list (world *alec*) (cash *alec*) (greeting *alec*))
("Kansas" 40 "Alec, newly arrived in Kansas.")

* (make-instance 'traveller :name 7)
;; Error (SIMPLE-ERROR): A traveller's name must be a string, not 7.

* (progn (reinitialize-instance *alec* :world "Texas" :cash 2)
         (list (world *alec*) (cash *alec*) (greeting *alec*)))
("Texas" 2 "Alec, newly arrived in Kansas.")
```

Alec was made without a world, so the default initarg gave him Kansas, and the `:after` method computed his greeting from his name and world once both were in place.  An integer for a name is caught by the same method, and the error says what's wrong in the class's own terms, which is the dependable version of the `:type` check from Exercise 2.5.5.

`reinitialize-instance` changed Alec's world and cash, but his greeting still says Kansas, because the `:after` method is on `initialize-instance`, which only runs when an object is made.  To recompute the greeting on every initialization, the method would go on `shared-initialize` instead, which both `make-instance` and `reinitialize-instance` call, and which Exercise 2.5.16 will call too, when objects change class.  Choosing which of the three to specialize is choosing when your code runs: only at birth, or every time the object is set up.

The method's lambda list ends with `&key` and no keyword names, which accepts any initargs and ignores them, as `initialize-instance` methods should, so that subclasses can pass initargs of their own through.

<ul class="pager">
  <li class="previous"><a href="/book/2-05-13-method-combination/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-05-15-printing/">Next &raquo;</a><li>
</ul>
