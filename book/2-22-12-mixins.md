<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-22-00-aspect-oriented/">Aspect-Oriented Programming</a></li>
  <li class="active">Mixins as Aspects</li>
</ol>

## Exercise 2.22.12

# Mixins as Aspects


A *mixin*, from Chapter 2.5, is a class meant to be combined with others, adding a concern to whatever class inherits it.  When the concern is a cross-cutting one, and the mixin adds it with `:around` or `:after` methods on generic functions it doesn't define, a mixin is an aspect, of a coarser kind: its pointcut is "every class that inherits me", and its join points are the generic functions it has methods for.  It's the oldest form of aspect in Lisp, from Flavors, and the most ordinary-looking, since it's just a class.

A timing mixin records how long each order takes, for any kind of crewman whose class includes it.  The record goes in a slot the mixin adds, so each crewman keeps their own.

Create `timing.lisp`:

```lisp
;;;; timing.lisp --- a mixin that times every order its crewmen are given

(defclass timed ()
  ((timings :initform '() :accessor timings
            :documentation "Each order this object has been given, newest first, with the internal run time it took."))
  (:documentation "A mixin that times every order given to an instance of a class that inherits it."))

(defmethod advance :around ((crewman timed) metres)
  (declare (ignore metres))
  (let ((start (get-internal-run-time)))
    (multiple-value-prog1 (call-next-method)
      (push (list 'advance (- (get-internal-run-time) start)) (timings crewman)))))

(defmethod fire :around ((crewman timed) target)
  (declare (ignore target))
  (let ((start (get-internal-run-time)))
    (multiple-value-prog1 (call-next-method)
      (push (list 'fire (- (get-internal-run-time) start)) (timings crewman)))))
```

### In the REPL

```lisp
(load "drill.lisp")

(load "timing.lisp")

(defclass timed-crewman (timed crewman) ()
  (:documentation "A crewman whose orders are timed."))

(defparameter *tom* (make-instance 'timed-crewman :name "Tom"))

(defparameter *maudie* (make-instance 'crewman :name "Maudie"))

(list (advance *tom* 10) (fire *tom* "the natives") (fire *maudie* "the natives"))

(mapcar #'first (timings *tom*))

(every (lambda (timing) (>= (second timing) 0)) (timings *tom*))

(slot-exists-p *maudie* 'timings)
```

### What You Should See

```lisp
* (load "drill.lisp")
T

* (load "timing.lisp")
T

* (defclass timed-crewman (timed crewman) ()
    (:documentation "A crewman whose orders are timed."))
#<STANDARD-CLASS TIMED-CREWMAN>

* (defparameter *tom* (make-instance 'timed-crewman :name "Tom"))
*TOM*

* (defparameter *maudie* (make-instance 'crewman :name "Maudie"))
*MAUDIE*

* (list (advance *tom* 10) (fire *tom* "the natives") (fire *maudie* "the natives"))
("Tom advances 10 metres." "Tom fires at the natives."
 "Maudie fires at the natives.")

* (mapcar #'first (timings *tom*))
(FIRE ADVANCE)

* (every (lambda (timing) (>= (second timing) 0)) (timings *tom*))
T

* (slot-exists-p *maudie* 'timings)
NIL
```

Tom, whose class mixes in `timed`, had both his orders timed; Maudie, an ordinary crewman, had nothing timed, and has no `timings` slot at all.  The times themselves are internal run time units, too small to show anything for orders this quick, so the example checks only that they were recorded.

A mixin's pointcut is fixed by the class hierarchy, which makes it the least surprising kind of aspect: a reader of `timed-crewman`'s definition can see that it's timed.  It's also the least flexible: it can't be added to existing instances of existing classes without changing their class, and its methods still have to be written once per generic function, which is what the earlier exercises' weaving avoided.

<ul class="pager">
  <li class="previous"><a href="/book/2-22-11-contracts/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-22-13-language/">Next &raquo;</a><li>
</ul>
