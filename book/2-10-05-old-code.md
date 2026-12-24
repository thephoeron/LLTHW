<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-10-00-interactive/">Interactive Programming</a></li>
  <li class="active">Old Code That Keeps Running</li>
</ol>

## Exercise 2.10.5

# Old Code That Keeps Running


Some code doesn't see a redefinition: code that already holds the old function, rather than its name.  `#'launch-speed` is the function, as it is when you evaluate it; `'launch-speed` is the name, which `funcall` looks up when it's called.  A variable or a closure that holds the first keeps the old function for as long as it lives.

A loop that's already running is the other case.  Redefining `run-catapult` changes what the name refers to, but the thread is in the middle of the old `run-catapult`'s loop, and stays there until it returns.

### In the REPL

```lisp
(ql:quickload '("bordeaux-threads" "lparallel") :silent t)

(load "catapult.lisp")

(defparameter *by-function* #'launch-speed)

(defparameter *by-name* 'launch-speed)

(defun launch-speed (cargo)
  "Return the speed, in km/s, to give CARGO."
  (declare (ignore cargo))
  2.6)

(defparameter *rice* (make-instance 'cargo :what "rice" :mass 50))

(list (funcall *by-function* *rice*) (funcall *by-name* *rice*) (launch-speed *rice*))

(defparameter *catapult* (start-catapult))

(defun run-catapult ()
  "Launch loads as they arrive, noting each one first, until a load of :STOP."
  (loop for cargo = (lparallel.queue:pop-queue *loads*)
        until (eq cargo :stop)
        do (note "Next: ~A" (what cargo))
           (launch cargo))
  :stopped)

(ship "barley" 70)

(sleep 0.2)

(recent)

(stop-catapult *catapult*)

(recent 1)
```

### What You Should See

```lisp
* (ql:quickload '("bordeaux-threads" "lparallel") :silent t)
("bordeaux-threads" "lparallel")

* (load "catapult.lisp")
T

* (defparameter *by-function* #'launch-speed)
*BY-FUNCTION*

* (defparameter *by-name* 'launch-speed)
*BY-NAME*

* (defun launch-speed (cargo)
    "Return the speed, in km/s, to give CARGO."
    (declare (ignore cargo))
    2.6)
LAUNCH-SPEED

* (defparameter *rice* (make-instance 'cargo :what "rice" :mass 50))
*RICE*

* (list (funcall *by-function* *rice*) (funcall *by-name* *rice*) (launch-speed *rice*))
(2.4 2.6 2.6)

* (defparameter *catapult* (start-catapult))
*CATAPULT*

* (defun run-catapult ()
    "Launch loads as they arrive, noting each one first, until a load of :STOP."
    (loop for cargo = (lparallel.queue:pop-queue *loads*)
          until (eq cargo :stop)
          do (note "Next: ~A" (what cargo))
             (launch cargo))
    :stopped)
RUN-CATAPULT

* (ship "barley" 70)
"barley"

* (sleep 0.2)
NIL

* (recent)
("barley: 70 t at 2.6 km/s")

* (stop-catapult *catapult*)
:STOPPED

* (recent 1)
("Catapult stopped.")
```

`*by-function*` still holds the function that returned 2.4, while `*by-name*` and the ordinary call both get the new one, 2.6.  The catapult's thread was started with the old `run-catapult`, and the barley went through the old loop, with no "Next:" line, and the old loop wrote "Catapult stopped." at the end, which the new one doesn't.

So, to keep a running program open to change, call functions by name.  Give `bt:make-thread`, `sort`, a hash table of handlers, or anything else that stores a function for later, the symbol rather than `#'`: `(bt:make-thread 'run-catapult)` instead of `(bt:make-thread #'run-catapult)`.  That doesn't help a loop that never returns, though.  If the loop itself needs to change, keep it small, and let it call a function by name for each step, as `run-catapult` calls `launch`; or make the thread stop and start again, which is what Exercise 2.10.11's restarts allow without losing the queue.

<ul class="pager">
  <li class="previous"><a href="/book/2-10-04-redefining/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-10-06-redefining-classes/">Next &raquo;</a><li>
</ul>
