<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-20-00-dsl/">Domain-Specific Languages</a></li>
  <li class="active">Semi-Naive Evaluation</li>
</ol>

## Extra Credit Exercise 1.20.13

# Semi-Naive Evaluation

`naive-eval` is called naive for a reason.  Every round, it applies every rule to every fact, including all the facts it already used in the round before, so it derives every old fact again just to find out that it's old.  The last round is the worst: it does all the work of the whole evaluation over again, only to find nothing new.

*Semi-naive evaluation* avoids most of that.  Its insight is that a new fact can only come from a body that uses at least one fact that's new since the last round---anything built entirely from old facts was already found.  So each round, for each literal in a rule's body, it matches that literal against only the new facts, called the *delta*, and the other literals against all the facts.  In the first round, every fact is new.

Add these definitions to the end of `datalog.lisp`.

### In the File

```lisp
(defun delta-solutions (body facts delta)
  (loop for i from 0 below (length body)
        append (let ((solutions (list '())))
                 (loop for literal in body
                       for j from 0
                       do (setf solutions
                                (literal-solutions literal
                                                   (if (= i j) delta facts)
                                                   solutions)))
                 solutions)))

(defun semi-naive-eval (rules facts)
  (let ((delta facts)
        (rounds 0))
    (loop
      (incf rounds)
      (let ((new '()))
        (dolist (rule rules)
          (dolist (bindings (delta-solutions (rule-body rule) facts delta))
            (let ((fact (instantiate (rule-head rule) bindings)))
              (unless (or (find fact facts :test #'equal)
                          (find fact new :test #'equal))
                (push fact new)))))
        (if new
            (setf facts (append facts (reverse new))
                  delta new)
            (return (values facts rounds)))))))
```

### In the REPL

```lisp
(load "datalog.lisp")

(load "nest.lisp")

(in-package :nest)

(defparameter *program* (reverse datalog::*rules*))

(defparameter *naive* (datalog::naive-eval *program* datalog::*facts*))

(defparameter *semi* (datalog::semi-naive-eval *program* datalog::*facts*))

(list (length *naive*) (length *semi*))

(set-exclusive-or *naive* *semi* :test #'equal)

(length (datalog::body-solutions '((nest ?x ?y) (water-brother ?y ?z))
                                 *naive*))

(datalog::delta-solutions '((nest ?x ?y) (water-brother ?y ?z))
                          *naive* '())
```

### What You Should See

```lisp
* (load "datalog.lisp")
T

* (load "nest.lisp")
T

* (in-package :nest)
#<PACKAGE "NEST">

* (defparameter *program* (reverse datalog::*rules*))
*PROGRAM*

* (defparameter *naive* (datalog::naive-eval *program* datalog::*facts*))
*NAIVE*

* (defparameter *semi* (datalog::semi-naive-eval *program* datalog::*facts*))
*SEMI*

* (list (length *naive*) (length *semi*))
(37 37)

* (set-exclusive-or *naive* *semi* :test #'equal)
NIL

* (length (datalog::body-solutions '((nest ?x ?y) (water-brother ?y ?z))
                                   *naive*))
40

* (datalog::delta-solutions '((nest ?x ?y) (water-brother ?y ?z))
                            *naive* '())
NIL
```

Both evaluations find the same 37 facts, though not necessarily in the same order, so comparing them with `equal` would be the wrong test.  `set-exclusive-or` returns every element that's in one list but not the other, and an empty result means the two lists hold the same facts.  That's the test that matters whenever you change how a language is implemented: the meaning has to stay exactly the same.

The last two forms show the saving at the fixpoint.  The recursive `nest` rule's body has 40 solutions among the final facts, and the naive evaluator finds every one of them again in its last round, only to throw them all away.  With an empty delta, the semi-naive evaluator finds none, because nothing new means nothing to build on.  On a database this small you won't feel the difference, but on a long chain of water brothers the naive evaluator repeats more and more work each round, and the semi-naive evaluator only ever does the new work.

`delta-solutions` makes one pass over the body for each position, putting the delta in that position and all the facts in the others, and appends the results.  It can still find a few solutions twice---when two literals in the same body both match new facts---but the `find` tests in `semi-naive-eval` throw the duplicates away, just as they did in `naive-eval`.

<ul class="pager">
  <li class="previous"><a href="/book/1-20-12-safe-rules/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-20-14-negation/">Next &raquo;</a><li>
</ul>
