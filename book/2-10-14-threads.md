<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-10-00-coroutines/">Coroutines</a></li>
  <li class="active">Coroutines on Threads</li>
</ol>

## Exercise 2.10.14

# Coroutines on Threads

A coroutine made by the `coroutine` macro is stackless: only code that the macro can see is able to yield, and a function that it calls can't.  To yield from anywhere, a coroutine needs a stack of its own, so that all of the calls in progress can stay where they are while it waits.  Common Lisp has one way to get another stack, and that's to start a thread.

Two threads would normally run at the same time, and here only one of them ever will.  Control goes back and forth with a pair of *semaphores*.  A semaphore is a counter that you can signal, which adds one to it, or wait on, which waits until it's more than zero and then takes one away.  Unlike the condition variables of Exercise 2.9.7, it remembers a signal that comes before anyone is waiting for it, so there's no moment when one could be lost.  `resume` signals the coroutine's turn and waits for its answer, and `yield` signals the answer and waits for its next turn.

This `yield` is an ordinary function.  It finds out which coroutine it belongs to from a special variable, which each thread binds for itself.

Create a file named `threaded.lisp`:

```lisp
;;;; threaded.lisp -- Coroutines that each have a thread of their own

(ql:quickload "bordeaux-threads" :silent t)

(load "coroutines.lisp")

(defvar *this-coroutine* nil
  "The coroutine whose thread this is, or NIL.")

(defstruct (threaded-coroutine (:include coroutine))
  "A coroutine that runs on its own thread."
  thread
  (turn (bt:make-semaphore))
  (answer (bt:make-semaphore))
  (message nil)
  (failure nil)
  (closing nil))

(defun wait-for-turn (coroutine)
  "Wait until COROUTINE is resumed, and return the value it was resumed with.
If it's being closed instead, leave its code."
  (bt:wait-on-semaphore (threaded-coroutine-turn coroutine))
  (when (threaded-coroutine-closing coroutine)
    (throw 'closed nil))
  (threaded-coroutine-message coroutine))

(defun run-on-thread (coroutine function)
  "Call FUNCTION with the first value that COROUTINE is resumed with, and answer
with its value, or its error."
  (let ((*this-coroutine* coroutine))
    (catch 'closed
      (handler-case
          (setf (threaded-coroutine-message coroutine)
                (funcall function (wait-for-turn coroutine)))
        (error (condition)
          (setf (threaded-coroutine-failure coroutine) condition))))
    (setf (coroutine-state coroutine) :done)
    (bt:signal-semaphore (threaded-coroutine-answer coroutine))))

(defun threaded-coroutine (function)
  "Return a coroutine that calls FUNCTION, on a thread of its own, with the value
of the first RESUME."
  (let ((coroutine (make-threaded-coroutine)))
    (setf (threaded-coroutine-thread coroutine)
          (bt:make-thread (lambda () (run-on-thread coroutine function))
                          :name "coroutine"))
    coroutine))

(defun yield (&optional value)
  "Stop this thread's coroutine with VALUE, and return the value it's resumed with."
  (let ((coroutine *this-coroutine*))
    (unless coroutine
      (error 'coroutine-error
             :format-control "There's no coroutine here to YIELD from."))
    (setf (threaded-coroutine-message coroutine) value
          (coroutine-state coroutine) :suspended)
    (bt:signal-semaphore (threaded-coroutine-answer coroutine))
    (wait-for-turn coroutine)))

(defmethod resume ((coroutine threaded-coroutine) &optional value)
  "Give COROUTINE's thread its turn, and wait for its answer."
  (check-suspended coroutine)
  (setf (threaded-coroutine-message coroutine) value
        (coroutine-state coroutine) :running)
  (bt:signal-semaphore (threaded-coroutine-turn coroutine))
  (bt:wait-on-semaphore (threaded-coroutine-answer coroutine))
  (if (threaded-coroutine-failure coroutine)
      (error (threaded-coroutine-failure coroutine))
      (threaded-coroutine-message coroutine)))

(defgeneric close-coroutine (coroutine)
  (:documentation "Finish COROUTINE without resuming it, and return it."))

(defmethod close-coroutine ((coroutine coroutine))
  "Forget the continuation of COROUTINE."
  (check-suspended coroutine)
  (finish coroutine coroutine))

(defmethod close-coroutine ((coroutine threaded-coroutine))
  "Have COROUTINE's thread leave its code, and wait for it to end."
  (check-suspended coroutine)
  (setf (threaded-coroutine-closing coroutine) t)
  (bt:signal-semaphore (threaded-coroutine-turn coroutine))
  (bt:join-thread (threaded-coroutine-thread coroutine))
  coroutine)
```

### In the REPL

```lisp
(load "threaded.lisp")

(let ((decks (threaded-coroutine
              (lambda (greeting)
                (yield greeting)
                (mapc #'yield '(alpha bravo))
                :no-more-decks))))
  (list (resume decks :welcome-aboard) (resume decks) (resume decks) (resume decks) decks))

(yield :nobody-home)

(let ((broken (threaded-coroutine (lambda (value) (/ 1 value)))))
  (resume broken 0))

(defun coroutine-threads ()
  "Return the number of threads that belong to coroutines."
  (count "coroutine" (bt:all-threads) :key #'bt:thread-name :test #'equal))

(defparameter *watch*
  (threaded-coroutine (lambda (name)
                        (loop (yield (list name :on-watch))))))

(list (resume *watch* :solomon) (coroutine-threads))

(list (close-coroutine *watch*) (coroutine-threads))
```

### What You Should See

```lisp
* (load "threaded.lisp")
T

* (let ((decks (threaded-coroutine
                (lambda (greeting)
                  (yield greeting)
                  (mapc #'yield '(alpha bravo))
                  :no-more-decks))))
    (list (resume decks :welcome-aboard) (resume decks) (resume decks) (resume decks) decks))
(:WELCOME-ABOARD ALPHA BRAVO :NO-MORE-DECKS #<THREADED-COROUTINE DONE>)

* (yield :nobody-home)
;; Error (COROUTINE-ERROR): There's no coroutine here to YIELD from.

* (let ((broken (threaded-coroutine (lambda (value) (/ 1 value)))))
    (resume broken 0))
;; Error (DIVISION-BY-ZERO): arithmetic error DIVISION-BY-ZERO signalled Operation was (/ 1 0).

* (defun coroutine-threads ()
    "Return the number of threads that belong to coroutines."
    (count "coroutine" (bt:all-threads) :key #'bt:thread-name :test #'equal))
COROUTINE-THREADS

* (defparameter *watch*
    (threaded-coroutine (lambda (name)
                          (loop (yield (list name :on-watch))))))
*WATCH*

* (list (resume *watch* :solomon) (coroutine-threads))
((:SOLOMON :ON-WATCH) 1)

* (list (close-coroutine *watch*) (coroutine-threads))
(#<THREADED-COROUTINE DONE> 0)
```

`mapc` calls `yield` for each deck, from the middle of its own code, which knows nothing about coroutines.  That's what being *stackful* gives you.  The macro had to refuse the same `mapc` in Exercise 2.10.9, because it would have had to rewrite `mapc` itself.

Outside of a coroutine, there's nothing for `yield` to stop, and you get a `coroutine-error`.  The division by zero happened on the coroutine's thread, where it would have landed you in a debugger for a thread that you never asked for, so `run-on-thread` catches it, and `resume` signals it again on the thread that was waiting for the answer.

The watch has an endless loop in it, and would never finish by itself.  A coroutine made by the macro is only a structure and some closures, and if you drop it, the garbage collector takes care of it.  A thread isn't garbage as long as it hasn't ended, even one that's waiting for a signal that will never come, so if you drop one of these coroutines before it's done, its thread stays, along with its stack.  `close-coroutine` wakes it up for one last time, and `wait-for-turn` leaves the coroutine's code with the `throw` of Exercise 2.3.10, which lets the thread come to its end.

<ul class="pager">
  <li class="previous"><a href="/book/2-10-13-event-loop/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-10-15-survives/">Next &raquo;</a><li>
</ul>
