<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-08-00-series/">Series, Generators, and Gatherers</a></li>
  <li class="active">One Problem, Three Ways: LOOP, Iterate, and Series</li>
</ol>

## Exercise 2.8.22

# One Problem, Three Ways: LOOP, Iterate, and Series


Common Lisp has three well-known languages for iteration: `loop`, which is in the Standard, from Chapter 1.16; Iterate, a library with Lisp-like syntax, from Chapter 1.17; and Series.  Each is a macro that compiles a description of a loop into code, and each describes loops differently.  The best way to compare them is on one problem.

The problem: given the Sisu's log of speeds, one an hour, find the hour with the largest increase over the hour before.

### In the REPL

```lisp
(ql:quickload '("series" "iterate") :silent t)

(load "sisu.lisp")

(in-package :sisu)

(defparameter *log* '(120 135 150 80 140 160 155)
  "The Sisu's speed, logged once an hour.")

(loop for (before after) on *log*
      for hour from 1
      while after
      for increase = (- after before)
      when (or (null best) (> increase best))
        do (setf best increase best-hour hour)
      finally (return (list best-hour best)))

(let ((best nil) (best-hour nil))
  (loop for (before after) on *log*
        for hour from 1
        while after
        do (let ((increase (- after before)))
             (when (or (null best) (> increase best))
               (setf best increase best-hour hour))))
  (list best-hour best))

(iterate:iter (iterate:for (before after) on *log*)
              (iterate:for hour from 1)
              (iterate:while after)
              (iterate:finding (list hour (- after before))
                               maximizing (- after before)))

(let* ((speeds (scan *log*))
       (increases (#M- (subseries speeds 1) speeds))
       (hours (scan-range :from 1)))
  (collect-fn t (lambda () (list nil nil))
              (lambda (best hour increase)
                (if (or (null (second best)) (> increase (second best)))
                    (list hour increase)
                    best))
              hours increases))
```

### What You Should See

```lisp
* (ql:quickload '("series" "iterate") :silent t)
("series" "iterate")

* (load "sisu.lisp")
T

* (in-package :sisu)
#<PACKAGE "SISU">

* (defparameter *log* '(120 135 150 80 140 160 155)
    "The Sisu's speed, logged once an hour.")
*LOG*

* (loop for (before after) on *log*
        for hour from 1
        while after
        for increase = (- after before)
        when (or (null best) (> increase best))
          do (setf best increase best-hour hour)
        finally (return (list best-hour best)))
;; Error (UNBOUND-VARIABLE): The variable BEST is unbound.

* (let ((best nil) (best-hour nil))
    (loop for (before after) on *log*
          for hour from 1
          while after
          do (let ((increase (- after before)))
               (when (or (null best) (> increase best))
                 (setf best increase best-hour hour))))
    (list best-hour best))
(4 60)

* (iterate:iter (iterate:for (before after) on *log*)
                (iterate:for hour from 1)
                (iterate:while after)
                (iterate:finding (list hour (- after before))
                                 maximizing (- after before)))
(4 60)

* (let* ((speeds (scan *log*))
         (increases (#M- (subseries speeds 1) speeds))
         (hours (scan-range :from 1)))
    (collect-fn t (lambda () (list nil nil))
                (lambda (best hour increase)
                  (if (or (null (second best)) (> increase (second best)))
                      (list hour increase)
                      best))
                hours increases))
(4 60)
```

The first `loop` doesn't work, because `loop` can't declare `best` and `best-hour` for itself, and the variables are undefined; the second wraps them in a `let`, and finds that the largest increase, 60, came in the fourth hour, from 80 to 140.  That's `loop`'s weakness: its clauses cover common patterns well, and anything else needs variables and `do` clauses that turn it back into the imperative frame.

Iterate has a clause for exactly this, `finding ... maximizing`, which returns the value of one expression at the element where another is largest, and its Lisp syntax means clauses nest and extend, as Chapter 1.17 showed.  Series builds the answer from parts: the increases are the speeds minus the speeds shifted by one, and `collect-fn` folds over the hours and the increases together, keeping the best pair.  Each step can be tested on its own, and Series compiles the whole thing into one loop.

So the choice is about how the problem is shaped.  `loop` is everywhere, and fine for the common cases.  Iterate is `loop` with a better grammar and more clauses.  Series is a different way of thinking, in whole sequences instead of one element at a time, and it pays off when the problem is a pipeline of transformations, which, after Chapters 2.4 and 2.8, many problems turn out to be.

<ul class="pager">
  <li class="previous"><a href="/book/2-08-21-other-languages/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-08-23-own-transducers/">Next &raquo;</a><li>
</ul>
