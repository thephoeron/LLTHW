<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-05-00-clos/">CLOS Object-Oriented Programming</a></li>
  <li class="active">:BEFORE, :AFTER and :AROUND</li>
</ol>

## Exercise 2.5.13

# :BEFORE, :AFTER and :AROUND


The methods so far have been *primary* methods.  CLOS's standard method combination adds three other kinds, each marked by a qualifier after the generic function's name.  When a generic function is called, it runs every applicable `:before` method, most specific first; then the most specific primary method, which may call the next with `call-next-method`; then every applicable `:after` method, least specific first.  The value is the primary method's.  An `:around` method wraps all of that: the most specific one runs first, and the rest only run if it calls `call-next-method`.

That lets you add behaviour to a generic function, such as logging, checking or cleanup, without touching its primary methods.

### In the REPL

```lisp
(defclass person ()
  ((name :initarg :name :reader name :documentation "What the person is called.")
   (cash :initarg :cash :initform 0 :accessor cash :documentation "Money on hand."))
  (:documentation "Someone in one of Alec's worlds."))

(defclass minister (person) () (:documentation "A person who serves a church."))

(defgeneric spend (who amount)
  (:documentation "Have WHO spend AMOUNT, and return what's left."))

(defmethod spend ((who person) amount)
  (format t "~&  ~A pays ~D.~%" (name who) amount)
  (decf (cash who) amount))

(defmethod spend :before ((who person) amount)
  (format t "~&Before: ~A has ~D.~%" (name who) (cash who)))

(defmethod spend :before ((who minister) amount)
  (format t "~&Before: ~A says grace over the bill.~%" (name who)))

(defmethod spend :after ((who person) amount)
  (format t "~&After: ~A has ~D left.~%" (name who) (cash who)))

(defmethod spend :around ((who person) amount)
  (if (> amount (cash who))
      (progn (format t "~&~A can't afford ~D.~%" (name who) amount)
             (cash who))
      (call-next-method)))

(defparameter *alec* (make-instance 'minister :name "Alec" :cash 10))

(spend *alec* 4)

(spend *alec* 50)
```

### What You Should See

```lisp
* (defclass person ()
    ((name :initarg :name :reader name :documentation "What the person is called.")
     (cash :initarg :cash :initform 0 :accessor cash :documentation "Money on hand."))
    (:documentation "Someone in one of Alec's worlds."))
#<STANDARD-CLASS PERSON>

* (defclass minister (person) () (:documentation "A person who serves a church."))
#<STANDARD-CLASS MINISTER>

* (defgeneric spend (who amount)
    (:documentation "Have WHO spend AMOUNT, and return what's left."))
#<STANDARD-GENERIC-FUNCTION SPEND (0)>

* (defmethod spend ((who person) amount)
    (format t "~&  ~A pays ~D.~%" (name who) amount)
    (decf (cash who) amount))
#<STANDARD-METHOD SPEND (PERSON T) {1201926D93}>

* (defmethod spend :before ((who person) amount)
    (format t "~&Before: ~A has ~D.~%" (name who) (cash who)))
#<STANDARD-METHOD SPEND :BEFORE (PERSON T) {120198EFA3}>

* (defmethod spend :before ((who minister) amount)
    (format t "~&Before: ~A says grace over the bill.~%" (name who)))
#<STANDARD-METHOD SPEND :BEFORE (MINISTER T) {12019F5EB3}>

* (defmethod spend :after ((who person) amount)
    (format t "~&After: ~A has ~D left.~%" (name who) (cash who)))
#<STANDARD-METHOD SPEND :AFTER (PERSON T) {1201A4DFA3}>

* (defmethod spend :around ((who person) amount)
    (if (> amount (cash who))
        (progn (format t "~&~A can't afford ~D.~%" (name who) amount)
               (cash who))
        (call-next-method)))
#<STANDARD-METHOD SPEND :AROUND (PERSON T) {1201B719E3}>

* (defparameter *alec* (make-instance 'minister :name "Alec" :cash 10))
*ALEC*

* (spend *alec* 4)
Before: Alec says grace over the bill.
Before: Alec has 10.
  Alec pays 4.
After: Alec has 6 left.
6

* (spend *alec* 50)
Alec can't afford 50.
6
```

The first call shows the whole order.  The `:around` method runs first and decides to go ahead.  Then both `:before` methods, the minister's before the person's, because before-methods run most specific first; then the primary method; then the `:after` method.  The value, 6, comes from the primary method, through the `:around` method's `call-next-method`.

The second call is refused by the `:around` method, which never calls the next method, so none of the others run at all.  That's the shape of every `:around` method that checks something: decide, then either call the rest or don't.

Notice that the primary method knows nothing about the logging or the check, and neither do any methods that a subclass might add later.  That's the strength of method combination: concerns that cut across many methods are written once, as qualified methods, instead of being copied into every primary method.  Chapter 2.22, on aspect-oriented programming, builds on exactly this idea.

<ul class="pager">
  <li class="previous"><a href="/book/2-05-12-call-next-method/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-05-14-initializing/">Next &raquo;</a><li>
</ul>
