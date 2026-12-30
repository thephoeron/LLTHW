<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-11-00-interactive/">Interactive Programming</a></li>
  <li class="active">Restarts That Fix and Carry On</li>
</ol>

## Exercise 2.11.10

# Restarts That Fix and Carry On


When the catapult meets a load that's too heavy, crashing would be the worst choice: the loads behind it would wait for ever.  Deciding what to do instead isn't the catapult's job, though; the people running it might want to leave the load behind, split it, or raise the limit and try again.  Restarts, from Chapter 1.19, are built for exactly this split: the code that finds the problem offers ways to carry on, and the code that handles the error, higher up, chooses one.

This exercise changes `catapult.lisp` for good, adding the limit and the restarts, so that the next two exercises can build on them.

Add to the end of `catapult.lisp`:

```lisp
(define-condition overload (error)
  ((cargo :initarg :cargo :reader overload-cargo :documentation "The load that was too heavy."))
  (:documentation "Signalled when a load is too heavy for the catapult.")
  (:report (lambda (condition stream)
             (format stream "~A is too heavy to launch." (overload-cargo condition)))))

(defvar *limit* 120
  "The heaviest load the catapult can throw, in tonnes.")
```

Replace `launch` in `catapult.lisp` with:

```lisp
(defun launch (cargo)
  "Throw CARGO towards Earth, or signal an OVERLOAD if it's too heavy."
  (when (> (mass cargo) *limit*)
    (error 'overload :cargo cargo))
  (note "~A: ~A t at ~A km/s" (what cargo) (mass cargo) (launch-speed cargo)))
```

Replace `run-catapult` in `catapult.lisp` with:

```lisp
(defun run-catapult ()
  "Launch loads as they arrive, until a load of :STOP, offering restarts when one fails."
  (loop for cargo = (lparallel.queue:pop-queue *loads*)
        until (eq cargo :stop)
        do (let ((*cargo* cargo))
             (loop (restart-case (return (launch cargo))
                     (retry ()
                       :report "Try to launch the load again."
                       nil)
                     (skip ()
                       :report "Leave the load behind."
                       (note "~A left behind." (what cargo))
                       (return))))))
  (note "Catapult stopped.")
  :stopped)
```

### In the REPL

```lisp
(ql:quickload '("bordeaux-threads" "lparallel") :silent t)

(load "catapult.lisp")

(defun skip-heavy-loads (condition)
  "Leave behind the load that CONDITION complains about."
  (declare (ignore condition))
  (invoke-restart 'skip))

(defparameter *catapult*
  (bt:make-thread (lambda ()
                    (handler-bind ((overload #'skip-heavy-loads))
                      (run-catapult)))
                  :name "catapult"))

(ship "ore" 150)

(ship "wheat" 100)

(sleep 0.2)

(recent 2)

(stop-catapult *catapult*)

(defun raise-limit (condition)
  "Raise *LIMIT* to the mass of the load that CONDITION complains about, and try again."
  (setf *limit* (mass (overload-cargo condition)))
  (invoke-restart 'retry))

(defparameter *catapult*
  (bt:make-thread (lambda ()
                    (handler-bind ((overload #'raise-limit))
                      (run-catapult)))
                  :name "catapult"))

(ship "ore" 150)

(sleep 0.2)

(list (recent 1) *limit*)

(stop-catapult *catapult*)
```

### What You Should See

```lisp
* (ql:quickload '("bordeaux-threads" "lparallel") :silent t)
("bordeaux-threads" "lparallel")

* (load "catapult.lisp")
T

* (defun skip-heavy-loads (condition)
    "Leave behind the load that CONDITION complains about."
    (declare (ignore condition))
    (invoke-restart 'skip))
SKIP-HEAVY-LOADS

* (defparameter *catapult*
    (bt:make-thread (lambda ()
                      (handler-bind ((overload #'skip-heavy-loads))
                        (run-catapult)))
                    :name "catapult"))
*CATAPULT*

* (ship "ore" 150)
"ore"

* (ship "wheat" 100)
"wheat"

* (sleep 0.2)
NIL

* (recent 2)
("ore left behind." "wheat: 100 t at 2.4 km/s")

* (stop-catapult *catapult*)
:STOPPED

* (defun raise-limit (condition)
    "Raise *LIMIT* to the mass of the load that CONDITION complains about, and try again."
    (setf *limit* (mass (overload-cargo condition)))
    (invoke-restart 'retry))
RAISE-LIMIT

* (defparameter *catapult*
    (bt:make-thread (lambda ()
                      (handler-bind ((overload #'raise-limit))
                        (run-catapult)))
                    :name "catapult"))
*CATAPULT*

* (ship "ore" 150)
"ore"

* (sleep 0.2)
NIL

* (list (recent 1) *limit*)
(("ore: 150 t at 2.4 km/s") 150)

* (stop-catapult *catapult*)
:STOPPED
```

The same catapult, with the same restarts, did two different things with the same load, depending on the handler around it.  With `skip-heavy-loads`, the ore was left behind and the wheat behind it went as usual; with `raise-limit`, the limit went up to 150 tonnes and the retry launched the ore.  `run-catapult` didn't change between the two: it offers the choices, and doesn't make them.

Each handler is set up inside the catapult's own thread, by the lambda that `bt:make-thread` runs, because handlers and restarts are dynamic, and every thread has its own dynamic environment.  A `handler-bind` at the REPL would cover the REPL's thread only, and an error in the catapult's thread would never see it.  That's also why `*limit*` is a global variable here, set with `setf`: a `let` around the REPL's code would bind it in the REPL's thread alone, as Exercise 2.9.8 showed.

Choosing a restart in advance, with a handler, is only half of what restarts can do.  The other half is choosing one *after* the error, once a person has had a look, which is what the next exercise does, in the running thread.

<ul class="pager">
  <li class="previous"><a href="/book/2-11-09-conditions/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-11-11-live-hacking/">Next &raquo;</a><li>
</ul>
