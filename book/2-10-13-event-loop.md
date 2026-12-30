<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-10-00-cooperative/">Cooperative Programming</a></li>
  <li class="active">An Event Loop without Callbacks</li>
</ol>

## Exercise 2.10.13

# An Event Loop without Callbacks

The event loop of Exercise 2.9.14 kept a list of handlers and the times that they were due, and ran each one when its time came.  A handler with something more to do later had to schedule another handler, and a longer story turned into a chain of them, one inside the other.  You have seen code shaped like that since, in Exercise 2.10.3, and you know what to do about it.

If the handler is a coroutine, it can yield the number of ticks that it wants to wait, and all that the loop has to do is resume it again when they have passed.

### In the REPL

```lisp
(load "coroutines.lisp")

(defvar *events* '()
  "Pending events, as (time . coroutine), soonest first.")

(defvar *now* 0
  "The event loop's clock, in ticks.")

(defun schedule (delay coroutine)
  "Resume COROUTINE after DELAY ticks."
  (setf *events* (merge 'list (list (cons (+ *now* delay) coroutine)) *events* #'< :key #'car)))

(defun run-events ()
  "Resume coroutines in order of their times.  Each one yields how long to wait
before it's resumed again."
  (loop while *events*
        do (destructuring-bind (time . coroutine) (pop *events*)
             (setf *now* time)
             (let ((delay (resume coroutine)))
               (unless (done-p coroutine)
                 (schedule delay coroutine))))))

(defun say (text)
  "Print TEXT with the current time."
  (format t "~&~3D: ~A~%" *now* text))

(defun play-a-set (tunes)
  "Return a coroutine that plays each of TUNES, a list of names and lengths."
  (coroutine ()
    (dolist (tune tunes)
      (say (format nil "Joel starts ~A." (first tune)))
      (yield (second tune))
      (say "Applause.")
      (yield 5))
    (say (format nil "Joel puts the saxophone away after ~R tunes." (length tunes)))))

(progn
  (setf *events* '() *now* 0)
  (schedule 0 (play-a-set '(("a ballad" 40) ("something faster" 20))))
  (schedule 10 (coroutine ()
                 (dotimes (round 3)
                   (say "Evelyn brings the drinks around.")
                   (yield 25))))
  (run-events))
```

### What You Should See

```lisp
* (load "coroutines.lisp")
T

* (defvar *events* '()
    "Pending events, as (time . coroutine), soonest first.")
*EVENTS*

* (defvar *now* 0
    "The event loop's clock, in ticks.")
*NOW*

* (defun schedule (delay coroutine)
    "Resume COROUTINE after DELAY ticks."
    (setf *events* (merge 'list (list (cons (+ *now* delay) coroutine)) *events* #'< :key #'car)))
SCHEDULE

* (defun run-events ()
    "Resume coroutines in order of their times.  Each one yields how long to wait
before it's resumed again."
    (loop while *events*
          do (destructuring-bind (time . coroutine) (pop *events*)
               (setf *now* time)
               (let ((delay (resume coroutine)))
                 (unless (done-p coroutine)
                   (schedule delay coroutine))))))
RUN-EVENTS

* (defun say (text)
    "Print TEXT with the current time."
    (format t "~&~3D: ~A~%" *now* text))
SAY

* (defun play-a-set (tunes)
    "Return a coroutine that plays each of TUNES, a list of names and lengths."
    (coroutine ()
      (dolist (tune tunes)
        (say (format nil "Joel starts ~A." (first tune)))
        (yield (second tune))
        (say "Applause.")
        (yield 5))
      (say (format nil "Joel puts the saxophone away after ~R tunes." (length tunes)))))
PLAY-A-SET

* (progn
    (setf *events* '() *now* 0)
    (schedule 0 (play-a-set '(("a ballad" 40) ("something faster" 20))))
    (schedule 10 (coroutine ()
                   (dotimes (round 3)
                     (say "Evelyn brings the drinks around.")
                     (yield 25))))
    (run-events))
  0: Joel starts a ballad.
 10: Evelyn brings the drinks around.
 35: Evelyn brings the drinks around.
 40: Applause.
 45: Joel starts something faster.
 60: Evelyn brings the drinks around.
 65: Applause.
 70: Joel puts the saxophone away after two tunes.
NIL
```

`play-a-set` reads from top to bottom, in the order that things happen.  It has a loop with two waits in it, and a local variable that lasts through all of them, and the drinks come around in between because the event loop is free to run something else at every `yield`.  Written as callbacks, the `dolist` would have to go, since a loop can't wait for a function that will be called later, and each turn would have to be started by the last callback of the turn before it.

`run-events` is only three lines longer than it was, and most of the program doesn't know that it's there.

Several languages now have this built in, under the names `async` and `await`: an `async` function is a coroutine, `await` is a `yield`, and there's an event loop in the language's library to resume it when the network answers or a timer runs out.  In place of a number of ticks, their coroutines yield an object that says what they're waiting for.

<ul class="pager">
  <li class="previous"><a href="/book/2-10-12-scheduler/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-10-14-threads/">Next &raquo;</a><li>
</ul>
