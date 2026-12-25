<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-22-00-aspect-oriented/">Aspect-Oriented Programming</a></li>
  <li class="active">Advice with Methods</li>
</ol>

## Exercise 2.22.2

# Advice with Methods


In aspect-oriented programming, code added to a function from outside is *advice*: *before* advice runs before the function, *after* advice after it, and *around* advice wraps it, deciding whether and how to call it.  CLOS has had all three since its beginning, as auxiliary methods of the standard method combination, from Chapter 2.5: a `:before` method runs before the primary methods, an `:after` method after, both without being able to change the result, and an `:around` method, in the next exercise, wraps the rest.

So the drill's orders become generic functions, with primary methods that do only the drill, and the logging is an `:after` method on each, written separately, which the primary methods know nothing about.  An `:after` method specialized on `t` would apply to every argument, but each order still needs its own, one per generic function, which is the problem the later exercises solve.

Make a folder called `roughnecks`, and start your Lisp there.

Create `drill.lisp`:

```lisp
;;;; drill.lisp --- the Roughnecks' drill: troopers and the orders they're given

(defclass trooper ()
  ((name :initarg :name :reader name :documentation "The trooper's name.")
   (rank :initarg :rank :initform :private :reader rank :documentation "The trooper's rank, as a keyword.")
   (ammunition :initarg :ammunition :initform 10 :accessor ammunition :documentation "Rounds left."))
  (:documentation "A trooper in Rasczak's Roughnecks."))

(defmethod print-object ((trooper trooper) stream)
  (print-unreadable-object (trooper stream :type t)
    (princ (name trooper) stream)))

(defgeneric advance (trooper metres)
  (:documentation "Order TROOPER to advance METRES, and return a report of it."))

(defgeneric take-cover (trooper)
  (:documentation "Order TROOPER to take cover, and return a report of it."))

(defgeneric fire (trooper target)
  (:documentation "Order TROOPER to fire at TARGET, and return a report of it."))

(defmethod advance ((trooper trooper) metres)
  (format nil "~A advances ~D metres." (name trooper) metres))

(defmethod take-cover ((trooper trooper))
  (format nil "~A takes cover." (name trooper)))

(defmethod fire ((trooper trooper) target)
  (decf (ammunition trooper))
  (format nil "~A fires at ~A." (name trooper) target))
```

### In the REPL

```lisp
(load "drill.lisp")

(defvar *log* '()
  "Every order given, newest first.")

(defmethod advance :after ((trooper trooper) metres)
  (push (list :advance (name trooper) metres) *log*))

(defmethod take-cover :after ((trooper trooper))
  (push (list :take-cover (name trooper)) *log*))

(defmethod fire :after ((trooper trooper) target)
  (push (list :fire (name trooper) target) *log*))

(defparameter *rico* (make-instance 'trooper :name "Rico"))

(list (advance *rico* 50) (take-cover *rico*) (fire *rico* "the bugs"))

(reverse *log*)

(ammunition *rico*)
```

### What You Should See

```lisp
* (load "drill.lisp")
T

* (defvar *log* '()
    "Every order given, newest first.")
*LOG*

* (defmethod advance :after ((trooper trooper) metres)
    (push (list :advance (name trooper) metres) *log*))
#<STANDARD-METHOD ADVANCE :AFTER (TROOPER T) {120C35BDC3}>

* (defmethod take-cover :after ((trooper trooper))
    (push (list :take-cover (name trooper)) *log*))
#<STANDARD-METHOD TAKE-COVER :AFTER (TROOPER) {120C3B24F3}>

* (defmethod fire :after ((trooper trooper) target)
    (push (list :fire (name trooper) target) *log*))
#<STANDARD-METHOD FIRE :AFTER (TROOPER T) {120C410DB3}>

* (defparameter *rico* (make-instance 'trooper :name "Rico"))
*RICO*

* (list (advance *rico* 50) (take-cover *rico*) (fire *rico* "the bugs"))
("Rico advances 50 metres." "Rico takes cover." "Rico fires at the bugs.")

* (reverse *log*)
((:ADVANCE "Rico" 50) (:TAKE-COVER "Rico") (:FIRE "Rico" "the bugs"))

* (ammunition *rico*)
9
```

Every order was logged, and the primary methods, in `drill.lisp`, say nothing about logging.  The results are the primary methods' reports, untouched: an `:after` method's value is ignored, which is what makes it safe advice, since it can't change what the function returns.

The logging is now in one place, the three methods in the REPL, and can be changed there.  It isn't yet written once: each generic function needs its own method, and a new order defined tomorrow would need a fourth.  Exercise 2.22.8 writes the methods automatically, for every generic function a pointcut chooses.

<ul class="pager">
  <li class="previous"><a href="/book/2-22-01-cross-cutting/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-22-03-around/">Next &raquo;</a><li>
</ul>
