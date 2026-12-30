<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-29-00-dsl/">Domain-Specific Languages</a></li>
  <li class="active">Safe Rules</li>
</ol>

## Exercise 1.29.12

# Safe Rules

Your grammar allows a rule like this one: Y is in X's circle if X met Z.  The variable `?y` appears in the head, but nothing in the body says who it is.  Taken at its word, the rule says that everyone in the world is in the circle of anyone who has ever met anybody---not just the people in your database, but anyone at all.  No finite set of facts can hold that answer.

So Datalog adds a rule to its grammar: a rule is *safe* when every variable in its head also appears in its body, and only safe rules are allowed.  The best place to check it is in `defrule`, when the macro expands, so the mistake is caught before the rule is ever stored, let alone run.

Replace your definition of `defrule` in `datalog.lisp` with these three definitions.

### In the File

```lisp
(defun variables-in (x)
  (cond ((variable-p x) (list x))
        ((consp x) (union (variables-in (car x))
                          (variables-in (cdr x))))
        (t '())))

(defun check-rule (rule)
  (let ((bound (variables-in (rule-body rule))))
    (dolist (variable (variables-in (rule-head rule)) rule)
      (unless (member variable bound)
        (error "Unsafe rule ~S: ~S appears in the head but not in the body."
               rule variable)))))

(defmacro defrule (head &body body)
  (let ((rule (cons head body)))
    (check-rule rule)
    `(pushnew ',rule *rules* :test #'equal)))
```

### In the REPL

```lisp
(load "datalog.lisp")

(load "circle.lisp")

(in-package :circle)

(datalog::apply-rule '((circle ?x ?y) (met ?x ?z))
                     datalog::*facts*)

(defrule (circle ?x ?y)
  (met ?x ?z))

(macroexpand-1 '(defrule (party ?x)))

(defrule (knows-anyone ?x)
  (knows ?x ?y))

(?- (knows-anyone ?who))
```

### What You Should See

```lisp
* (load "datalog.lisp")
T

* (load "circle.lisp")
T

* (in-package :circle)
#<PACKAGE "CIRCLE">

* (datalog::apply-rule '((circle ?x ?y) (met ?x ?z))
                       datalog::*facts*)
((CIRCLE KIKU ?Y) (CIRCLE LUMMOX ?Y) (CIRCLE LUMMOX ?Y) (CIRCLE LUMMOX ?Y))

* (defrule (circle ?x ?y)
    (met ?x ?z))
;; Error (SIMPLE-ERROR): Unsafe rule ((CIRCLE ?X ?Y) (MET ?X ?Z)): ?Y appears in the head but not in the body.

* (macroexpand-1 '(defrule (party ?x)))
;; Error (SIMPLE-ERROR): Unsafe rule ((PARTY ?X)): ?X appears in the head but not in the body.

* (defrule (knows-anyone ?x)
    (knows ?x ?y))
(((KNOWS-ANYONE ?X) (KNOWS ?X ?Y))
 ((CIRCLE ?X ?Z) (CIRCLE ?X ?Y) (KNOWS ?Y ?Z)) ((CIRCLE ?X ?Y) (KNOWS ?X ?Y))
 ((KNOWS ?X ?Y) (MET ?Y ?X)) ((KNOWS ?X ?Y) (MET ?X ?Y)))

* (?- (knows-anyone ?who))
(((?WHO . KIKU)) ((?WHO . LUMMOX)) ((?WHO . FTAEML)) ((?WHO . BETTY))
 ((?WHO . JOHN)))
```

The first form shows what would go wrong without the check.  It reaches into the `datalog` package with a double colon, as you learned in Exercise 1.12.8, to call the internal `apply-rule` from Exercise 1.29.9 directly.  The unsafe rule produces "facts" with the variable `?Y` still in them, one for each `met` fact, because the body never gives `?y` a value.  They aren't facts at all, and `add-fact` would refuse every one of them; but `naive-eval` doesn't use `add-fact`, so without `check-rule` they'd slip into the answer, and a query like `(circle lummox ?who)` would answer with the symbol `?Y` itself.

With the check in place, `defrule` refuses the rule.  The error is signalled when the macro expands, as the `macroexpand-1` form shows, so a rule like this in a file stops the file from loading, at the line where the mistake is, and the message names both the rule and the variable.  A rule with no body at all can't use any variables in its head, either; that's why `(party ?x)` on its own is refused.

`variables-in` collects the variables in any tree with `union`, which keeps each one once.  The order in which `union` returns them isn't specified by the Standard, but here only membership matters, so the order doesn't.  The check also works in the other direction from what you might expect: variables in the body that aren't in the head, like `?y` in `knows-anyone`, are perfectly safe.  They're matched against facts, and then simply not used.  A safe rule is stored as before, and `defrule` returns what `pushnew` returns, the whole list of rules, newest first.

You've now built a complete small language: a grammar, a database, matching, evaluation, queries, a surface syntax, and a check that keeps its programs meaningful.  The next three exercises are Extra Credit, and the regular exercises pick up again with Exercise 1.29.16.

<ul class="pager">
  <li class="previous"><a href="/book/1-29-11-surface-syntax/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-29-13-semi-naive-evaluation/">Next &raquo;</a><li>
</ul>
