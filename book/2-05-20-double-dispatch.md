<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-05-00-clos/">CLOS Object-Oriented Programming</a></li>
  <li class="active">Double Dispatch without Multimethods</li>
</ol>

## Extra Credit Exercise 2.5.20

# Double Dispatch without Multimethods


Languages with single dispatch, where a method belongs to one class, need a trick to get the effect of Exercise 2.5.11's `greet`, whose behaviour depends on two objects.  The trick is *double dispatch*: the first call dispatches on the speaker, and the speaker's method calls a second method on the listener, passing itself along, so that the second call dispatches on the listener with the speaker's class already known from which method made the call.  The *visitor pattern* is the best-known form of it.

Here's the `greet` table again, written so that every method specializes only its first argument, as a single-dispatch language would require.

### In the REPL

```lisp
(defclass person ()
  ((name :initarg :name :reader name :documentation "What the person is called."))
  (:documentation "Someone in one of Alec's worlds."))

(defclass minister (person) () (:documentation "A person who serves a church."))

(defclass stewardess (person) () (:documentation "A person who works on a ship."))

(defgeneric greet (speaker listener)
  (:documentation "Dispatch on SPEAKER, then hand over to the listener."))

(defmethod greet ((speaker person) listener)
  (greeted-by-person listener speaker))

(defmethod greet ((speaker minister) listener)
  (greeted-by-minister listener speaker))

(defgeneric greeted-by-person (listener speaker)
  (:documentation "Return what a person SPEAKER says to LISTENER."))

(defmethod greeted-by-person ((listener person) speaker)
  (format nil "~A nods to ~A." (name speaker) (name listener)))

(defgeneric greeted-by-minister (listener speaker)
  (:documentation "Return what a minister SPEAKER says to LISTENER."))

(defmethod greeted-by-minister ((listener person) speaker)
  (format nil "~A says, \"Bless you, ~A.\"" (name speaker) (name listener)))

(defmethod greeted-by-minister ((listener stewardess) speaker)
  (format nil "~A says, \"Good evening, Miss ~A.\"" (name speaker) (name listener)))

(let ((alec (make-instance 'minister :name "Alec"))
      (margrethe (make-instance 'stewardess :name "Margrethe")))
  (list (greet alec margrethe) (greet margrethe alec)
        (greet alec (make-instance 'person :name "the purser"))))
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

* (defgeneric greet (speaker listener)
    (:documentation "Dispatch on SPEAKER, then hand over to the listener."))
#<STANDARD-GENERIC-FUNCTION GREET (0)>

* (defmethod greet ((speaker person) listener)
    (greeted-by-person listener speaker))
#<STANDARD-METHOD GREET (PERSON T) {1203E417A3}>

* (defmethod greet ((speaker minister) listener)
    (greeted-by-minister listener speaker))
#<STANDARD-METHOD GREET (MINISTER T) {1203E47403}>

* (defgeneric greeted-by-person (listener speaker)
    (:documentation "Return what a person SPEAKER says to LISTENER."))
#<STANDARD-GENERIC-FUNCTION GREETED-BY-PERSON (0)>

* (defmethod greeted-by-person ((listener person) speaker)
    (format nil "~A nods to ~A." (name speaker) (name listener)))
#<STANDARD-METHOD GREETED-BY-PERSON (PERSON T) {1203E9EF43}>

* (defgeneric greeted-by-minister (listener speaker)
    (:documentation "Return what a minister SPEAKER says to LISTENER."))
#<STANDARD-GENERIC-FUNCTION GREETED-BY-MINISTER (0)>

* (defmethod greeted-by-minister ((listener person) speaker)
    (format nil "~A says, \"Bless you, ~A.\"" (name speaker) (name listener)))
#<STANDARD-METHOD GREETED-BY-MINISTER (PERSON T) {1203EF62E3}>

* (defmethod greeted-by-minister ((listener stewardess) speaker)
    (format nil "~A says, \"Good evening, Miss ~A.\"" (name speaker) (name listener)))
#<STANDARD-METHOD GREETED-BY-MINISTER (STEWARDESS T) {1203F3C773}>

* (let ((alec (make-instance 'minister :name "Alec"))
        (margrethe (make-instance 'stewardess :name "Margrethe")))
    (list (greet alec margrethe) (greet margrethe alec)
          (greet alec (make-instance 'person :name "the purser"))))
("Alec says, \"Good evening, Miss Margrethe.\"" "Margrethe nods to Alec."
 "Alec says, \"Bless you, the purser.\"")
```

The answers match Exercise 2.5.11's, for the three cases written here.  Each call takes two dispatches: `greet` picks a method by the speaker, and that method calls a generic function named for the speaker's class, which picks a method by the listener.

Count the cost.  Every kind of speaker needs its own second generic function, `greeted-by-person`, `greeted-by-minister`, and one more for every speaker class you add; every kind of listener needs a method in each of them.  Adding a class means editing code in several places, and the names of the classes leak into the names of the functions.  The multimethod version had one generic function and one method for each interesting pair, and nothing else.

That's the difference between the two designs in one table.  Languages without multiple dispatch can always get its effect, by this pattern or by a `typecase`, but the program has to spell out the dispatch that CLOS does for you, and the spelling grows with every class.

<ul class="pager">
  <li class="previous"><a href="/book/2-05-19-costs/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-05-21-method-combinations/">Next &raquo;</a><li>
</ul>
