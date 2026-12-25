<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-29-00-dsl/">Domain-Specific Languages</a></li>
  <li class="active">Stratified Evaluation</li>
</ol>

## Extra Credit Exercise 1.29.15

# Stratified Evaluation

The fix for `not` follows from what went wrong.  Before a rule can ask whether `in-nest` facts *can't* be derived, every `in-nest` fact that *can* be derived has to be there already.  So evaluate the program in layers, called *strata*: first every predicate that doesn't depend on a negation, all the way to its fixpoint; then the predicates that negate those; and so on, upwards.

To find the layers, look at how the predicates depend on each other.  Every rule makes its head's predicate depend on each predicate in its body, and the dependency is *negative* when the body literal is negated.  Those dependencies form a directed graph, like the graphs of Exercises 1.5.14--1.5.16, with the predicates as nodes.  A predicate's stratum has to be at least as high as the stratum of everything it depends on, and strictly higher than anything it depends on negatively.

This exercise builds on Extra Credit Exercise 1.29.14.  Replace your definition of `?-` in `datalog.lisp` with this one, which evaluates with `stratified-eval` instead of `naive-eval`.

### In the File

```lisp
(defmacro ?- (pattern)
  `(query ',pattern (stratified-eval (reverse *rules*) *facts*)))
```

Then add these definitions to the end of the file.

### In the File

```lisp
(defun predicate (literal)
  (first (if (negated-p literal) (second literal) literal)))

(defun dependencies (rules)
  (loop for rule in rules
        append (loop for literal in (rule-body rule)
                     collect (list (predicate (rule-head rule))
                                   (predicate literal)
                                   (negated-p literal)))))

(defun stratify (rules facts)
  (let* ((edges (dependencies rules))
         (strata (mapcar (lambda (p) (cons p 0))
                         (remove-duplicates
                          (append (mapcar #'first facts)
                                  (mapcar #'first edges)
                                  (mapcar #'second edges)))))
         (limit (length strata)))
    (loop
      (let ((changed nil))
        (dolist (edge edges)
          (destructuring-bind (head body negative) edge
            (let* ((stratum (assoc head strata))
                   (needed (+ (cdr (assoc body strata))
                              (if negative 1 0))))
              (when (> needed (cdr stratum))
                (when (> needed limit)
                  (error "Not stratifiable: ~S depends on its own negation."
                         head))
                (setf (cdr stratum) needed
                      changed t)))))
        (unless changed
          (return strata))))))

(defun stratified-eval (rules facts)
  (let* ((strata (stratify rules facts))
         (top (reduce #'max strata :key #'cdr)))
    (loop for level from 0 to top
          do (setf facts
                   (naive-eval (remove-if-not
                                (lambda (rule)
                                  (= level (cdr (assoc (predicate (rule-head rule))
                                                       strata))))
                                rules)
                               facts)))
    facts))
```

### In the REPL

```lisp
(load "datalog.lisp")

(load "nest.lisp")

(in-package :nest)

(datalog::dependencies (reverse datalog::*rules*))

(datalog::stratify (reverse datalog::*rules*) datalog::*facts*)

(?- (outsider ?who))

(?- (in-nest ?who))

(datalog::stratify '(((groks ?x) (household ?x) (not (groks-not ?x)))
                     ((groks-not ?x) (household ?x) (not (groks ?x))))
                   '((household mike)))
```

### What You Should See

```lisp
* (load "datalog.lisp")
T

* (load "nest.lisp")
T

* (in-package :nest)
#<PACKAGE "NEST">

* (datalog::dependencies (reverse datalog::*rules*))
((WATER-BROTHER SHARED-WATER NIL) (WATER-BROTHER SHARED-WATER NIL)
 (NEST WATER-BROTHER NIL) (NEST NEST NIL) (NEST WATER-BROTHER NIL)
 (IN-NEST WATER-BROTHER NIL) (OUTSIDER HOUSEHOLD NIL) (OUTSIDER IN-NEST T))

* (datalog::stratify (reverse datalog::*rules*) datalog::*facts*)
((OUTSIDER . 1) (SHARED-WATER . 0) (NEST . 0) (WATER-BROTHER . 0)
 (HOUSEHOLD . 0) (IN-NEST . 0))

* (?- (outsider ?who))
(((?WHO . DORCAS)) ((?WHO . MIRIAM)) ((?WHO . DUKE)))

* (?- (in-nest ?who))
(((?WHO . JUBAL)) ((?WHO . MIKE)) ((?WHO . ANNE)) ((?WHO . BEN))
 ((?WHO . JILL)))

* (datalog::stratify '(((groks ?x) (household ?x) (not (groks-not ?x)))
                       ((groks-not ?x) (household ?x) (not (groks ?x))))
                     '((household mike)))
;; Error (SIMPLE-ERROR): Not stratifiable: GROKS-NOT depends on its own negation.
```

Each dependency is a list of three things: the predicate that depends, the predicate it depends on, and whether the dependency goes through a `not`.  `destructuring-bind`, from Exercise 1.9.15, takes each one apart.  `stratify` starts every predicate at stratum 0 and keeps raising strata until every dependency is satisfied.  Only one is negative, `outsider` on `in-nest`, so `outsider` ends up alone in stratum 1.  `stratified-eval` then runs the rules of stratum 0 to their fixpoint before the `outsider` rule ever runs, and the answer is right: Duke, Miriam and Dorcas are the outsiders.

Not every program can be layered.  The last form defines two predicates, each true of a person when the other isn't, so each has to be in a higher stratum than the other.  Each time round the loop, both strata go up, and they'd go up for ever.  The `limit` stops it: with *n* predicates, a stratum higher than *n* needs a chain of more than *n* negative dependencies, which has to come back to some predicate with at least one `not` on the way---a cycle that passes through a `not`.  A program with such a cycle is *not stratifiable*, and the honest thing for a language to do is refuse it, with an error that names the predicate.

Stratification is one answer to the question of what `not` should mean, and it's the standard one for Datalog, but there are others that give some unstratifiable programs a meaning too.  Prolog takes a different approach again, because it searches backwards from the question instead of working forwards; you'll see how it handles negation in Chapter 3.19.

<ul class="pager">
  <li class="previous"><a href="/book/1-29-14-negation/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-29-16-methodology/">Next &raquo;</a><li>
</ul>
