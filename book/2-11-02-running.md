<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-11-00-interactive/">Interactive Programming</a></li>
  <li class="active">A Program That Keeps Running</li>
</ol>

## Exercise 2.11.2

# A Program That Keeps Running


The chapter's example is the schedule of Luna's catapult, which throws loads of grain towards Earth.  A thread of its own takes each load from a queue and launches it, writing a line in a log for each, until it's told to stop.  The REPL stays free while the catapult works, so you can put loads on its schedule, read its log, and, in the exercises that follow, change it while it runs.

The queue is lparallel's, from Exercise 2.9.13, which blocks a thread that pops from it until something arrives, and the log is a list protected by a lock, as in Exercise 2.9.4.  While it works on a load, the catapult's thread binds `*cargo*` to it, which Exercise 2.11.12 will use.

Make a folder called `live`, and start your Lisp there.

Create `catapult.lisp`:

```lisp
;;;; catapult.lisp --- the schedule of Luna's catapult, run by a thread of its own

(defclass cargo ()
  ((what :initarg :what :reader what :documentation "What the load is.")
   (mass :initarg :mass :reader mass :documentation "Its mass, in tonnes."))
  (:documentation "A load for the catapult."))

(defmethod print-object ((cargo cargo) stream)
  (print-unreadable-object (cargo stream :type t)
    (format stream "~A, ~A t" (what cargo) (mass cargo))))

(defvar *loads* (lparallel.queue:make-queue)
  "The loads waiting for the catapult.")

(defvar *log* '()
  "What the catapult has done, newest first.")

(defvar *log-lock* (bt:make-lock "log")
  "The lock that protects *LOG*.")

(defvar *cargo* nil
  "The load the catapult is working on, in the catapult's thread.")

(defun note (control &rest arguments)
  "Add a line made from CONTROL and ARGUMENTS to the catapult's log."
  (bt:with-lock-held (*log-lock*)
    (push (apply #'format nil control arguments) *log*)))

(defun recent (&optional (count 3))
  "Return the last COUNT lines of the log, oldest first."
  (bt:with-lock-held (*log-lock*)
    (reverse (subseq *log* 0 (min count (length *log*))))))

(defun launch-speed (cargo)
  "Return the speed, in km/s, to give CARGO."
  (declare (ignore cargo))
  2.4)

(defun launch (cargo)
  "Throw CARGO towards Earth."
  (note "~A: ~A t at ~A km/s" (what cargo) (mass cargo) (launch-speed cargo)))

(defun run-catapult ()
  "Launch loads as they arrive, until a load of :STOP."
  (loop for cargo = (lparallel.queue:pop-queue *loads*)
        until (eq cargo :stop)
        do (let ((*cargo* cargo))
             (launch cargo)))
  (note "Catapult stopped.")
  :stopped)

(defun ship (what mass)
  "Put a load of MASS tonnes of WHAT on the catapult's schedule."
  (lparallel.queue:push-queue (make-instance 'cargo :what what :mass mass) *loads*)
  what)

(defun start-catapult ()
  "Start the catapult's thread, and return it."
  (bt:make-thread #'run-catapult :name "catapult"))

(defun stop-catapult (thread)
  "Tell THREAD's catapult to stop after the loads already scheduled, and wait for it."
  (lparallel.queue:push-queue :stop *loads*)
  (bt:join-thread thread))
```

### In the REPL

```lisp
(ql:quickload '("bordeaux-threads" "lparallel") :silent t)

(load "catapult.lisp")

(defparameter *catapult* (start-catapult))

(ship "wheat" 100)

(ship "rice" 50)

(sleep 0.2)

(recent)

(bt:thread-alive-p *catapult*)

(stop-catapult *catapult*)

(recent)

(bt:thread-alive-p *catapult*)
```

### What You Should See

```lisp
* (ql:quickload '("bordeaux-threads" "lparallel") :silent t)
("bordeaux-threads" "lparallel")

* (load "catapult.lisp")
T

* (defparameter *catapult* (start-catapult))
*CATAPULT*

* (ship "wheat" 100)
"wheat"

* (ship "rice" 50)
"rice"

* (sleep 0.2)
NIL

* (recent)
("wheat: 100 t at 2.4 km/s" "rice: 50 t at 2.4 km/s")

* (bt:thread-alive-p *catapult*)
T

* (stop-catapult *catapult*)
:STOPPED

* (recent)
("wheat: 100 t at 2.4 km/s" "rice: 50 t at 2.4 km/s" "Catapult stopped.")

* (bt:thread-alive-p *catapult*)
NIL
```

`ship` returns at once, and the catapult's thread launches each load as it arrives.  The `sleep` gives it time to do so before you read the log, which shows both launches.  The thread waits on the empty queue between loads, without using a processor, and it's still alive until `stop-catapult` sends it `:stop`, which ends its loop; `bt:join-thread` returns the thread's value, `:stopped`.

Every exercise from here to Exercise 2.11.15 starts the catapult again from this file, changes something while it runs, and stops it at the end.  Leaving a thread running isn't harmful at the REPL, but stopping it keeps one exercise from disturbing the next.

<ul class="pager">
  <li class="previous"><a href="/book/2-11-01-interactive/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-11-03-swank/">Next &raquo;</a><li>
</ul>
