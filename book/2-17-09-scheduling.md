<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-17-00-constraint/">Constraint Programming</a></li>
  <li class="active">Scheduling</li>
</ol>

## Exercise 2.17.9

# Scheduling


A schedule says when each task starts, so the variables are the tasks and the values are their start times, measured here in days from the start of the season.  Two kinds of constraint make up most schedules.  A *precedence* says one task must finish before another starts: the start of the first plus its duration is no later than the start of the second.  A shared *resource*, such as the farm's one tractor, says two tasks that need it can't overlap: one of them must finish before the other starts, either way round.

A *deadline* is a constraint too, but it's simplest to put it in the domains: a task that takes three days and must be done by day 8 can start no later than day 5.  That's the advantage of stating a problem rather than solving it by hand: changing the deadline means changing one number, and the solver works out the rest.

Create `farm.lisp`:

```lisp
;;;; farm.lisp --- a season's work on the farm, as a scheduling problem

(defparameter *tasks*
  '((plough 3 :tractor) (sow 2 :tractor) (mow-hay 2 :tractor)
    (fence 2) (build-shed 4) (dig-well 3))
  "Each task: its name, its duration in days, and :TRACTOR if it needs the tractor.")

(defparameter *precedences*
  '((plough sow) (fence build-shed) (dig-well sow))
  "Pairs of tasks, the first of which must finish before the second starts.")

(defun duration (task)
  "Return how many days TASK takes."
  (second (assoc task *tasks*)))

(defun tractor-p (task)
  "Return true if TASK needs the tractor."
  (member :tractor (assoc task *tasks*)))

(defun schedule-problem (deadline)
  "Return the problem of starting every task so that all are done by day DEADLINE, in order, with
the tractor used for one task at a time."
  (let ((problem (make-instance 'problem)))
    (loop for (task days) in *tasks*
          do (add-variable problem task (loop for day from 0 to (- deadline days) collect day)))
    (loop for (before after) in *precedences*
          do (let ((days (duration before)))
               (add-constraint problem (list before after)
                               (lambda (start-before start-after)
                                 (<= (+ start-before days) start-after)))))
    (loop for (a . rest) on (remove-if-not #'tractor-p (mapcar #'first *tasks*))
          do (dolist (b rest)
               (let ((days-a (duration a))
                     (days-b (duration b)))
                 (add-constraint problem (list a b)
                                 (lambda (start-a start-b)
                                   (or (<= (+ start-a days-a) start-b)
                                       (<= (+ start-b days-b) start-a)))))))
    problem))

(defun schedule (deadline)
  "Return a schedule that finishes every task by day DEADLINE, as an alist of tasks and start days, or NIL."
  (let ((problem (schedule-problem deadline)))
    (and (propagate problem)
         (backtrack problem :propagate t :choose (fewest-values problem)))))
```

### In the REPL

```lisp
(load "solver.lisp")

(load "farm.lisp")

(schedule 10)

(let ((problem (schedule-problem 10)))
  (propagate problem)
  (mapcar (lambda (task) (list task (domain problem task))) (variables problem)))

(schedule 7)

(schedule 6)

*tries*
```

### What You Should See

```lisp
* (load "solver.lisp")
T

* (load "farm.lisp")
T

* (schedule 10)
((PLOUGH . 0) (SOW . 3) (MOW-HAY . 5) (FENCE . 0) (BUILD-SHED . 2)
 (DIG-WELL . 0))

* (let ((problem (schedule-problem 10)))
    (propagate problem)
    (mapcar (lambda (task) (list task (domain problem task))) (variables problem)))
((PLOUGH (0 1 2 3 4 5)) (SOW (3 4 5 6 7 8)) (MOW-HAY (0 1 2 3 4 5 6 7 8))
 (FENCE (0 1 2 3 4)) (BUILD-SHED (2 3 4 5 6)) (DIG-WELL (0 1 2 3 4 5)))

* (schedule 7)
((PLOUGH . 0) (SOW . 3) (MOW-HAY . 5) (FENCE . 0) (BUILD-SHED . 2)
 (DIG-WELL . 0))

* (schedule 6)
NIL

* *tries*
6
```

With ten days there's room to spare, and the solver takes the first start day that works for each task.  Propagation alone, before any search, already narrows the domains: sowing can't start before day 3, because ploughing must come first, and building the shed can't start before day 2, after the fence; the tractor constraints, which are a choice between two orders, don't narrow anything until one of the two tasks is placed.

Seven days is the shortest season that works, since the three tractor tasks take seven days between them and can't overlap.  With six days, the search returned `nil`, after six tries to prove it.  Propagation couldn't see the problem directly, for the reason Exercise 2.17.8 gave: the overload is a fact about three tasks at once, and arc consistency looks at two at a time.  Real schedulers use constraints on whole sets of tasks, which reason about a resource's total load.

Each closure in `schedule-problem` captures `days`, `days-a` and `days-b`, bound by `let` inside the loops, for the reason Exercise 2.17.6 gave.

<ul class="pager">
  <li class="previous"><a href="/book/2-17-08-colouring/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-17-10-optimization/">Next &raquo;</a><li>
</ul>
