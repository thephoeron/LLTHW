<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-10-00-interactive/">Interactive Programming</a></li>
  <li class="active">Live Hacking</li>
</ol>

## Exercise 2.10.11

# Live Hacking


Now for the chapter's goal: a bug in the running catapult, found and fixed without stopping it.  At the REPL, an unhandled error lands you in the debugger, where you can look around, fix the code, and choose a restart, as in Chapter 1.20.  A thread that isn't the REPL's has no one to ask, and in many setups an unhandled error simply ends it.  So the catapult's thread gets a handler that does what the debugger would: it records the error and the restarts on offer, and then waits for someone to choose one.

The wait uses a promise, from Exercise 2.9.11: the handler forces it, which blocks the catapult's thread, and `resume`, called from the REPL, fulfills it with the restart to invoke.  The handler then invokes it in the catapult's thread, where the restart is.

Add to the end of `catapult.lisp`:

```lisp
(defvar *trouble* nil
  "The error the catapult is waiting on, the names of its restarts, and the promise to fulfill.")

(defun ask-for-help (condition)
  "Record CONDITION and its restarts in *TROUBLE*, wait for a restart's name, and invoke it."
  (let ((choice (lparallel:promise)))
    (setf *trouble* (list condition (mapcar #'restart-name (compute-restarts condition)) choice))
    (note "Waiting for help: ~S on ~A." (type-of condition) (what *cargo*))
    (invoke-restart (lparallel:force choice))))

(defun resume (restart)
  "Tell the waiting catapult to invoke the restart called RESTART."
  (let ((choice (third *trouble*)))
    (setf *trouble* nil)
    (lparallel:fulfill choice restart)))
```

Replace `start-catapult` in `catapult.lisp` with:

```lisp
(defun start-catapult ()
  "Start the catapult's thread, which waits for help when a load fails, and return it."
  (bt:make-thread (lambda ()
                    (handler-bind ((error #'ask-for-help))
                      (run-catapult)))
                  :name "catapult"))
```

### In the REPL

```lisp
(ql:quickload '("bordeaux-threads" "lparallel") :silent t)

(load "catapult.lisp")

(defun launch-speed (cargo)
  "Return the speed, in km/s, to give CARGO: faster for lighter loads, between 2.3 and 2.6."
  (min 2.6 (max 2.3 (/ 240.0 (mass cargo)))))

(defparameter *catapult* (start-catapult))

(ship "wheat" 100)

(ship "pallets" 0)

(ship "barley" 70)

(sleep 0.2)

(recent 2)

(subseq *trouble* 0 2)

(lparallel.queue:queue-count *loads*)

(bt:thread-alive-p *catapult*)

(defun launch-speed (cargo)
  "Return the speed, in km/s, to give CARGO: faster for lighter loads, between 2.3 and 2.6."
  (if (zerop (mass cargo))
      2.6
      (min 2.6 (max 2.3 (/ 240.0 (mass cargo))))))

(resume 'retry)

(sleep 0.2)

(recent 3)

(stop-catapult *catapult*)
```

### What You Should See

```lisp
* (ql:quickload '("bordeaux-threads" "lparallel") :silent t)
("bordeaux-threads" "lparallel")

* (load "catapult.lisp")
T

* (defun launch-speed (cargo)
    "Return the speed, in km/s, to give CARGO: faster for lighter loads, between 2.3 and 2.6."
    (min 2.6 (max 2.3 (/ 240.0 (mass cargo)))))
LAUNCH-SPEED

* (defparameter *catapult* (start-catapult))
*CATAPULT*

* (ship "wheat" 100)
"wheat"

* (ship "pallets" 0)
"pallets"

* (ship "barley" 70)
"barley"

* (sleep 0.2)
NIL

* (recent 2)
("wheat: 100 t at 2.4 km/s" "Waiting for help: DIVISION-BY-ZERO on pallets.")

* (subseq *trouble* 0 2)
(#<DIVISION-BY-ZERO {1207268693}> (CONTINUE CONTINUE RETRY SKIP ABORT))

* (lparallel.queue:queue-count *loads*)
1

* (bt:thread-alive-p *catapult*)
T

* (defun launch-speed (cargo)
    "Return the speed, in km/s, to give CARGO: faster for lighter loads, between 2.3 and 2.6."
    (if (zerop (mass cargo))
        2.6
        (min 2.6 (max 2.3 (/ 240.0 (mass cargo))))))
LAUNCH-SPEED

* (resume 'retry)
T

* (sleep 0.2)
NIL

* (recent 3)
("Waiting for help: DIVISION-BY-ZERO on pallets." "pallets: 0 t at 2.6 km/s"
 "barley: 70 t at 2.6 km/s")

* (stop-catapult *catapult*)
:STOPPED
```

The new `launch-speed` worked for the wheat, but the empty pallets, with a mass of 0, made it divide by zero.  In an ordinary thread, that would have been the end of the catapult, with the barley stuck in the queue behind it.  Instead, the catapult's handler noted the error and waited: `*trouble*` holds the condition and the restarts on offer at that moment: the catapult's own `retry` and `skip`, the thread's `abort`, and two `continue` restarts that SBCL offers for a floating-point error, which aren't portable, and which the catapult doesn't need.  The barley is still waiting in the queue, and the thread is alive.

The fix was an ordinary `defun`, made at the REPL while the catapult waited.  Then `resume` chose `retry`, the catapult tried the pallets again with the new `launch-speed`, which handled them, and went on to the barley as if nothing had happened.  No load was lost, and the thread never stopped.

That's live hacking, and its ingredients are all from earlier chapters: restarts, so the code with the problem can offer ways to carry on; a handler that waits rather than giving up; and functions called by name, so a fix made at the REPL reaches the running code.  SLIME and Sly do the same for any thread, with their own debugger: when a thread signals an error, the editor opens a debugger window for that thread, and you can fix the code and pick a restart there.  The handler here is the same idea in a few lines, for a program that runs without an editor attached.

<ul class="pager">
  <li class="previous"><a href="/book/2-10-10-restarts/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-10-12-looking-inside/">Next &raquo;</a><li>
</ul>
