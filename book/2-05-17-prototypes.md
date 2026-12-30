<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-05-00-clos/">CLOS Object-Oriented Programming</a></li>
  <li class="active">Changeling: A Prototype Language</li>
</ol>

## Exercise 2.5.17

# Changeling: A Prototype Language


CLOS is one way to build objects; Changeling, the language for this chapter, takes the other.  In Self, and later in JavaScript, there are no classes at all.  An object is a set of slots and methods, and it can name another object as its *parent*.  You send an object a message; if it has a method for the message, the method runs, and if it doesn't, the message goes to its parent, and its parent's parent, until some object answers.  New objects are made by naming an old one as their parent and saying how they differ.  That's *prototype-based* programming, and building a small version of it shows, by contrast, what classes and generic functions do for you.

Designed on paper first, as Exercise 1.29.16 describes, Changeling needs three things:

* `(prototype parent definition ...)` makes a new object.  A definition `(name value)` gives it a slot, and `(:method name lambda-list body ...)` gives it a method;
* `(send object message argument ...)` delivers a message: the nearest method for it up the chain of parents runs, or, if there's none, the nearest slot of that name is returned;
* inside a method, `self` is the object that received the message, and `(@ name)` reads one of its slots, through its parents if it has to, and `(setf (@ name) value)` sets one on `self` itself.

Underneath, an object is a struct holding its parent and two hash tables, and a method is a closure.  `slot-of` is named that way because SBCL's `cl-user` already uses a function called `slot`, from its foreign-function interface, and its package lock protects it.

Create `prototype.lisp`:

```lisp
;;;; prototype.lisp -- objects without classes

(defstruct (proto (:constructor make-proto (parent)))
  "An object in Changeling: a parent, and tables of slots and methods."
  parent
  (slots (make-hash-table))
  (methods (make-hash-table)))

(defun find-owner (object name table)
  "Return the first object in OBJECT's chain of parents whose TABLE has NAME."
  (loop for current = object then (proto-parent current)
        while current
        when (nth-value 1 (gethash name (funcall table current)))
          return current))

(defun slot-of (object name)
  "Return the slot NAME of OBJECT, or of its nearest parent that has one."
  (let ((owner (find-owner object name #'proto-slots)))
    (if owner
        (gethash name (proto-slots owner))
        (error "The object has no slot ~S." name))))

(defun (setf slot-of) (value object name)
  "Set the slot NAME of OBJECT itself to VALUE, hiding any parent's slot of that name."
  (setf (gethash name (proto-slots object)) value))

(defun send (object message &rest arguments)
  "Deliver MESSAGE to OBJECT: run the nearest method for it up the chain of
parents, or return the slot of that name."
  (let ((owner (find-owner object message #'proto-methods)))
    (cond (owner (apply (gethash message (proto-methods owner)) object arguments))
          ((find-owner object message #'proto-slots) (slot-of object message))
          (t (error "The object doesn't understand ~S." message)))))

(defmacro prototype (parent &body definitions)
  "Return a new object that inherits from PARENT, with slots defined by
(name value) and methods by (:method name lambda-list body...).  Inside a
method, SELF is the object that received the message, and (@ name) is its slot."
  (let ((object (gensym "OBJECT")))
    `(let ((,object (make-proto ,parent)))
       ,@(loop for definition in definitions
               collect (if (eq (first definition) :method)
                           (destructuring-bind (name lambda-list &body body)
                               (rest definition)
                             `(setf (gethash ',name (proto-methods ,object))
                                    (lambda (self ,@lambda-list)
                                      (declare (ignorable self))
                                      (macrolet ((@ (name) `(slot-of self ',name)))
                                        ,@body))))
                           `(setf (slot-of ,object ',(first definition))
                                  ,(second definition))))
       ,object)))
```

### In the REPL

```lisp
(load "prototype.lisp")

(defparameter *person*
  (prototype nil
    (name "someone")
    (calling "nothing in particular")
    (:method introduce ()
      (format nil "I'm ~A, and I do ~A." (@ name) (@ calling)))
    (:method rename (new-name)
      (setf (@ name) new-name)
      self)))

(defparameter *alec* (prototype *person* (name "Alec") (calling "the Lord's work")))

(defparameter *margrethe*
  (prototype *person*
    (name "Margrethe")
    (:method introduce ()
      (format nil "Jeg hedder ~A." (@ name)))))

(list (send *person* 'introduce) (send *alec* 'introduce) (send *margrethe* 'introduce))

(send *alec* 'name)

(progn (send *alec* 'rename "Alex")
       (list (send *alec* 'introduce) (send *person* 'name)))

(send *alec* 'fly)
```

### What You Should See

```lisp
* (load "prototype.lisp")
T

* (defparameter *person*
    (prototype nil
      (name "someone")
      (calling "nothing in particular")
      (:method introduce ()
        (format nil "I'm ~A, and I do ~A." (@ name) (@ calling)))
      (:method rename (new-name)
        (setf (@ name) new-name)
        self)))
*PERSON*

* (defparameter *alec* (prototype *person* (name "Alec") (calling "the Lord's work")))
*ALEC*

* (defparameter *margrethe*
    (prototype *person*
      (name "Margrethe")
      (:method introduce ()
        (format nil "Jeg hedder ~A." (@ name)))))
*MARGRETHE*

* (list (send *person* 'introduce) (send *alec* 'introduce) (send *margrethe* 'introduce))
("I'm someone, and I do nothing in particular."
 "I'm Alec, and I do the Lord's work." "Jeg hedder Margrethe.")

* (send *alec* 'name)
"Alec"
T

* (progn (send *alec* 'rename "Alex")
         (list (send *alec* 'introduce) (send *person* 'name)))
("I'm Alex, and I do the Lord's work." "someone")

* (send *alec* 'fly)
;; Error (SIMPLE-ERROR): The object doesn't understand FLY.
```

`*person*` is the prototype, a complete object you can send messages to.  Alec inherits its methods and replaces two of its slots, so `introduce`, found on `*person*`, reads Alec's own name and calling through `self`.  Margrethe replaces the method instead, and introduces herself in Danish.  `rename` sets the name on Alec alone, and the prototype is still "someone", because `(setf (@ name))` always sets a slot on `self`, which hides the parent's.

Compare this with CLOS.  There are no classes, so there's nothing to define before the first object, and any object can be the model for others; the cost is that there's no type to dispatch on, and a message only looks at one object, the receiver.  An unknown message is only discovered when it's sent, as the last form shows.  The next exercise makes the macro catch what it can before that.

<ul class="pager">
  <li class="previous"><a href="/book/2-05-16-change-class/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-05-18-checking/">Next &raquo;</a><li>
</ul>
