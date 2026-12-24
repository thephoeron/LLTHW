<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-05-00-clos/">CLOS Object-Oriented Programming</a></li>
  <li class="active">Multiple Dispatch</li>
</ol>

## Exercise 2.5.11

# Multiple Dispatch


A CLOS method can specialize every required parameter, not only the first.  When a generic function is called, its methods are chosen by the classes of all their specialized arguments together, so the behaviour can depend on two objects at once.  That's *multiple dispatch*, and CLOS's methods are often called *multimethods* because of it.

Greetings in the worlds of Alec's novel depend on who's speaking and who's listening.  With single dispatch, a `greet` method on the speaker would need a `typecase` on the listener inside it; with multiple dispatch, each pair gets its own method, and the most specific pair wins.

### In the REPL

```lisp
(defclass person ()
  ((name :initarg :name :reader name :documentation "What the person is called."))
  (:documentation "Someone in one of Alec's worlds."))

(defclass minister (person) () (:documentation "A person who serves a church."))

(defclass stewardess (person) () (:documentation "A person who works on a ship."))

(defclass stranger (person) () (:documentation "Someone nobody knows."))

(defgeneric greet (speaker listener)
  (:documentation "Return what SPEAKER says on meeting LISTENER."))

(defmethod greet ((speaker person) (listener person))
  (format nil "~A nods to ~A." (name speaker) (name listener)))

(defmethod greet ((speaker minister) (listener person))
  (format nil "~A says, \"Bless you, ~A.\"" (name speaker) (name listener)))

(defmethod greet ((speaker minister) (listener stewardess))
  (format nil "~A says, \"Good evening, Miss ~A.\"" (name speaker) (name listener)))

(defmethod greet ((speaker person) (listener stranger))
  (format nil "~A keeps quiet." (name speaker)))

(defparameter *alec* (make-instance 'minister :name "Alec"))

(defparameter *margrethe* (make-instance 'stewardess :name "Margrethe"))

(defparameter *loafer* (make-instance 'stranger :name "the loafer"))

(list (greet *alec* *margrethe*)
      (greet *margrethe* *alec*)
      (greet *alec* (make-instance 'person :name "the purser"))
      (greet *margrethe* *loafer*)
      (greet *alec* *loafer*))
```

### What You Should See

```lisp
* (defclass person ()
    ((name :initarg :name :reader name :documentation "What the person is called."))
    (:documentation "Someone in one of Alec's worlds."))
#<STANDARD-CLASS PERSON>

* (defclass minister (person) () (:documentation "A person who serves a church."))
#<STANDARD-CLASS MINISTER>

* (defclass stewardess (person) () (:documentation "A person who works on a ship."))
#<STANDARD-CLASS STEWARDESS>

* (defclass stranger (person) () (:documentation "Someone nobody knows."))
#<STANDARD-CLASS STRANGER>

* (defgeneric greet (speaker listener)
    (:documentation "Return what SPEAKER says on meeting LISTENER."))
#<STANDARD-GENERIC-FUNCTION GREET (0)>

* (defmethod greet ((speaker person) (listener person))
    (format nil "~A nods to ~A." (name speaker) (name listener)))
#<STANDARD-METHOD GREET (PERSON PERSON) {1201376283}>

* (defmethod greet ((speaker minister) (listener person))
    (format nil "~A says, \"Bless you, ~A.\"" (name speaker) (name listener)))
#<STANDARD-METHOD GREET (MINISTER PERSON) {12013BC983}>

* (defmethod greet ((speaker minister) (listener stewardess))
    (format nil "~A says, \"Good evening, Miss ~A.\"" (name speaker) (name listener)))
#<STANDARD-METHOD GREET (MINISTER STEWARDESS) {120140AC23}>

* (defmethod greet ((speaker person) (listener stranger))
    (format nil "~A keeps quiet." (name speaker)))
#<STANDARD-METHOD GREET (PERSON STRANGER) {1201460BF3}>

* (defparameter *alec* (make-instance 'minister :name "Alec"))
*ALEC*

* (defparameter *margrethe* (make-instance 'stewardess :name "Margrethe"))
*MARGRETHE*

* (defparameter *loafer* (make-instance 'stranger :name "the loafer"))
*LOAFER*

* (list (greet *alec* *margrethe*)
        (greet *margrethe* *alec*)
        (greet *alec* (make-instance 'person :name "the purser"))
        (greet *margrethe* *loafer*)
        (greet *alec* *loafer*))
("Alec says, \"Good evening, Miss Margrethe.\"" "Margrethe nods to Alec."
 "Alec says, \"Bless you, the purser.\"" "Margrethe keeps quiet."
 "Alec says, \"Bless you, the loafer.\"")
```

Each call finds the methods whose specializers fit both arguments, and runs the most specific.  Alec and Margrethe match the minister-and-stewardess method, the most specific of all; Margrethe greeting Alec only matches the general person-and-person method, since there's none for a stewardess speaking.

The last call is the interesting one.  Alec greeting the loafer matches two methods, minister-and-person and person-and-stranger, and neither is more specific in both arguments.  CLOS breaks the tie by looking at the arguments from left to right: the first argument decides first, and a minister is more specific than a person, so Alec blesses the stranger.  That rule is the default *argument precedence order*, which `defgeneric` can change with its `:argument-precedence-order` option.

Written with single dispatch, this table of cases would be a chain of type tests on the listener inside each speaker's method, and adding a new kind of person would mean editing all of them.  With multimethods, each case is a method of its own, and a new kind of person adds methods without changing any that exist.  Extra Credit Exercise 2.5.20 writes the same table the single-dispatch way, to see the difference.

<ul class="pager">
  <li class="previous"><a href="/book/2-05-10-methods/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-05-12-call-next-method/">Next &raquo;</a><li>
</ul>
