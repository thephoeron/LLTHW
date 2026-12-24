<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-11-00-reactive/">Reactive Programming</a></li>
  <li class="active">The Dora's Dashboard</li>
</ol>

## Exercise 2.11.18

# The Dora's Dashboard


Now the pieces come together.  The *Dora*'s dashboard is a sheet: four inputs, for the air, the crew, the fuel and the rate it burns, and three formulas, for the days of air, the hours of fuel and an overall status.  An observer on the status records every change in a list of alarms.  The readings come from a thread of instruments, through a queue, as in Exercise 2.11.12, and the sheet's body is the dispatcher: it pops each reading and sets the matching input, and the cells do the rest.

### In the REPL

```lisp
(ql:quickload '("bordeaux-threads" "lparallel") :silent t)

(load "cells.lisp")

(load "sheet.lisp")

(defparameter *readings* '((crew 6) (fuel 400) (burn 20) (air 1500) (crew 5) (air 900)
                           (fuel 900) (air 3000) (crew 30))
  "The readings the instruments will send, in order.")

(defparameter *alarms* '()
  "The changes of status, newest first.")

(sheet ((air 3000)
        (crew 4)
        (fuel 900)
        (burn 15)
        (air-days (floor air (* crew 25)))
        (fuel-hours (floor fuel burn))
        (status (cond ((< air-days 7) :abandon-ship)
                      ((or (< air-days 14) (< fuel-hours 24)) :warning)
                      (t :ok))))
  (observe (cell status)
           (lambda (new old) (push (format nil "~A -> ~A" old new) *alarms*)))
  (let ((queue (lparallel.queue:make-queue)))
    (bt:make-thread (lambda ()
                      (dolist (reading *readings*)
                        (lparallel.queue:push-queue reading queue))
                      (lparallel.queue:push-queue :stop queue))
                    :name "instruments")
    (loop for reading = (lparallel.queue:pop-queue queue)
          until (eq reading :stop)
          do (destructuring-bind (name value) reading
               (ecase name
                 (air (setf air value))
                 (crew (setf crew value))
                 (fuel (setf fuel value))
                 (burn (setf burn value)))))
    (list air-days fuel-hours status)))

(reverse *alarms*)
```

### What You Should See

```lisp
* (ql:quickload '("bordeaux-threads" "lparallel") :silent t)
("bordeaux-threads" "lparallel")

* (load "cells.lisp")
T

* (load "sheet.lisp")
T

* (defparameter *readings* '((crew 6) (fuel 400) (burn 20) (air 1500) (crew 5) (air 900)
                             (fuel 900) (air 3000) (crew 30))
    "The readings the instruments will send, in order.")
*READINGS*

* (defparameter *alarms* '()
    "The changes of status, newest first.")
*ALARMS*

* (sheet ((air 3000)
          (crew 4)
          (fuel 900)
          (burn 15)
          (air-days (floor air (* crew 25)))
          (fuel-hours (floor fuel burn))
          (status (cond ((< air-days 7) :abandon-ship)
                        ((or (< air-days 14) (< fuel-hours 24)) :warning)
                        (t :ok))))
    (observe (cell status)
             (lambda (new old) (push (format nil "~A -> ~A" old new) *alarms*)))
    (let ((queue (lparallel.queue:make-queue)))
      (bt:make-thread (lambda ()
                        (dolist (reading *readings*)
                          (lparallel.queue:push-queue reading queue))
                        (lparallel.queue:push-queue :stop queue))
                      :name "instruments")
      (loop for reading = (lparallel.queue:pop-queue queue)
            until (eq reading :stop)
            do (destructuring-bind (name value) reading
                 (ecase name
                   (air (setf air value))
                   (crew (setf crew value))
                   (fuel (setf fuel value))
                   (burn (setf burn value)))))
      (list air-days fuel-hours status)))
(4 45 :ABANDON-SHIP)

* (reverse *alarms*)
("OK -> WARNING" "WARNING -> OK" "OK -> ABANDON-SHIP")
```

Nine readings came in, and the status changed only three times: to a warning when the burn rate left too few hours of fuel, back to normal when the ship was refuelled and the air topped up, and to abandoning ship when thirty people came aboard.  The readings in between changed the days and hours, but not the status, so its observer stayed quiet, which is exactly what an alarm should do.  The final values reflect the last readings: four days of air, forty-five hours of fuel.

Look at what the dashboard doesn't contain: no code that decides what to recompute after each reading, no list of which alarms depend on which instruments, and no order of updates.  The formulas say what each value means, the observer says what to do when the status changes, and the sheet works out the rest, at macroexpansion time for the order and the checks, and at run time for the propagation.  That's the promise of reactive programming, and on a small scale, it's kept.

The `ecase` that maps each reading's name to a cell is the one place where the instruments and the sheet have to agree.  A reading with a name the sheet doesn't have would be an error, which is right for a ship's dashboard: an instrument nobody expected should be noticed, not ignored.

<ul class="pager">
  <li class="previous"><a href="/book/2-11-17-checking-sheets/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-11-19-costs/">Next &raquo;</a><li>
</ul>
