<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-09-00-concurrency/">Concurrency</a></li>
  <li class="active">Event Loops</li>
</ol>

## Exercise 2.9.14

# Event Loops


There's a way to be concurrent without threads at all.  An *event loop* is one thread running a loop: take the next event from a queue, call the handler for it, repeat.  Handlers can add new events, including ones scheduled for a later time, and the loop runs them when they're due.  Nothing runs at the same moment as anything else, so there are no races and no locks, yet the program can be in the middle of many tasks at once, each one a chain of handlers.  It's how JavaScript, Node.js and most GUI toolkits work.

Here's a small event loop, written by hand, with timers.

### In the REPL

```lisp
(defvar *events* '()
  "Pending events, as (time . handler), soonest first.")

(defvar *now* 0
  "The event loop's clock, in ticks.")

(defun schedule (delay handler)
  "Run HANDLER after DELAY ticks."
  (setf *events* (merge 'list (list (cons (+ *now* delay) handler)) *events* #'< :key #'car)))

(defun run-events ()
  "Run events in order of their times until there are none left."
  (loop while *events*
        do (destructuring-bind (time . handler) (pop *events*)
             (setf *now* time)
             (funcall handler))))

(defun say (text)
  "Print TEXT with the current time."
  (format t "~&~3D: ~A~%" *now* text))

(progn
  (setf *events* '() *now* 0)
  (schedule 30 (lambda () (say "The court opens.")))
  (schedule 10 (lambda ()
                 (say "Jake files the appeal.")
                 (schedule 50 (lambda () (say "The appeal is heard.")))))
  (schedule 20 (lambda () (say "Eunice reads the papers.")))
  (run-events))

(progn
  (setf *events* '() *now* 0)
  (schedule 10 (lambda () (say "A slow handler starts.") (sleep 1) (say "It finally ends.")))
  (schedule 11 (lambda () (say "A quick handler that had to wait.")))
  (time (run-events)))
```

### What You Should See

```lisp
* (defvar *events* '()
    "Pending events, as (time . handler), soonest first.")
*EVENTS*

* (defvar *now* 0
    "The event loop's clock, in ticks.")
*NOW*

* (defun schedule (delay handler)
    "Run HANDLER after DELAY ticks."
    (setf *events* (merge 'list (list (cons (+ *now* delay) handler)) *events* #'< :key #'car)))
SCHEDULE

* (defun run-events ()
    "Run events in order of their times until there are none left."
    (loop while *events*
          do (destructuring-bind (time . handler) (pop *events*)
               (setf *now* time)
               (funcall handler))))
RUN-EVENTS

* (defun say (text)
    "Print TEXT with the current time."
    (format t "~&~3D: ~A~%" *now* text))
SAY

* (progn
    (setf *events* '() *now* 0)
    (schedule 30 (lambda () (say "The court opens.")))
    (schedule 10 (lambda ()
                   (say "Jake files the appeal.")
                   (schedule 50 (lambda () (say "The appeal is heard.")))))
    (schedule 20 (lambda () (say "Eunice reads the papers.")))
    (run-events))
 10: Jake files the appeal.
 20: Eunice reads the papers.
 30: The court opens.
 60: The appeal is heard.
NIL

* (progn
    (setf *events* '() *now* 0)
    (schedule 10 (lambda () (say "A slow handler starts.") (sleep 1) (say "It finally ends.")))
    (schedule 11 (lambda () (say "A quick handler that had to wait.")))
    (time (run-events)))
 10: A slow handler starts.
 10: It finally ends.
 11: A quick handler that had to wait.
Evaluation took:
  1.004 seconds of real time
  0.000092 seconds of total run time (0.000082 user, 0.000010 system)
  0.00% CPU
  2,100,576,030 processor cycles
  0 bytes consed

NIL
```

The events run in time order, not in the order they were scheduled, and the appeal, scheduled by a handler at tick 10 for 50 ticks later, runs at tick 60.  The clock here is a counter, not real time, so the whole thing runs at once; a real event loop would wait until each event's time came, or for input to arrive.

The second run shows the event loop's weakness.  The slow handler sleeps for a second, and nothing else can happen while it does: the quick handler, due one tick later, waits for the slow one to finish.  In an event loop, every handler has to be quick, and anything slow, like reading a file or waiting for a network, has to be split into a request and a later event that delivers the answer.  That's what callbacks, and JavaScript's promises, are for.

So the two models trade differently.  Threads let slow work block without stopping anything else, and pay for it in shared state; an event loop has no shared-state problems, and pays for it by making you split slow work into pieces.  Many servers combine them: an event loop for the network, and a thread pool, like lparallel's kernel, for the slow work.  Chapter 2.10 adds a third way, functions that can stop and carry on, which split the work into pieces for you.

<ul class="pager">
  <li class="previous"><a href="/book/2-09-13-channels/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-09-15-task-language/">Next &raquo;</a><li>
</ul>
