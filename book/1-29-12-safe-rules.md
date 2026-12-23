<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-29-00-dsl/">Domain-Specific Languages</a></li>
  <li class="active">Safe Rules</li>
</ol>

## Exercise 1.29.12

# Safe Rules

Your grammar allows a rule like this one: Y is in X's nest if X shared water with Z.  The variable `?y` appears in the head, but nothing in the body says who it is.  Taken at its word, the rule says that everyone in the world is in the nest of anyone who has ever shared water---not just the people in your database, but anyone at all.  No finite set of facts can hold that answer.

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

(load "nest.lisp")

(in-package :nest)

(datalog::apply-rule '((nest ?x ?y) (shared-water ?x ?z))
                     datalog::*facts*)

(defrule (nest ?x ?y)
  (shared-water ?x ?z))

(macroexpand-1 '(defrule (household ?x)))

(defrule (has-water-brother ?x)
  (water-brother ?x ?y))

(?- (has-water-brother ?who))
```

### What You Should See

```lisp
* (load "datalog.lisp")
T

* (load "nest.lisp")
T

* (in-package :nest)
#<PACKAGE "NEST">

* (datalog::apply-rule '((nest ?x ?y) (shared-water ?x ?z))
                       datalog::*facts*)
((NEST JUBAL ?Y) (NEST MIKE ?Y) (NEST MIKE ?Y) (NEST MIKE ?Y))

* (defrule (nest ?x ?y)
    (shared-water ?x ?z))
;; Error (SIMPLE-ERROR): Unsafe rule ((NEST ?X ?Y) (SHARED-WATER ?X ?Z)): ?Y appears in the head but not in the body.

* (macroexpand-1 '(defrule (household ?x)))
;; Error (SIMPLE-ERROR): Unsafe rule ((HOUSEHOLD ?X)): ?X appears in the head but not in the body.

* (defrule (has-water-brother ?x)
    (water-brother ?x ?y))
(((HAS-WATER-BROTHER ?X) (WATER-BROTHER ?X ?Y))
 ((NEST ?X ?Z) (NEST ?X ?Y) (WATER-BROTHER ?Y ?Z))
 ((NEST ?X ?Y) (WATER-BROTHER ?X ?Y))
 ((WATER-BROTHER ?X ?Y) (SHARED-WATER ?Y ?X))
 ((WATER-BROTHER ?X ?Y) (SHARED-WATER ?X ?Y)))

* (?- (has-water-brother ?who))
(((?WHO . JUBAL)) ((?WHO . MIKE)) ((?WHO . ANNE)) ((?WHO . BEN))
 ((?WHO . JILL)))
```

The first form shows what would go wrong without the check.  It reaches into the `datalog` package with a double colon, as you learned in Exercise 1.12.8, to call the internal `apply-rule` from Exercise 1.29.9 directly.  The unsafe rule produces "facts" with the variable `?Y` still in them, one for each `shared-water` fact, because the body never gives `?y` a value.  They aren't facts at all, and `add-fact` would refuse every one of them; but `naive-eval` doesn't use `add-fact`, so without `check-rule` they'd slip into the answer, and a query like `(nest mike ?who)` would answer with the symbol `?Y` itself.

With the check in place, `defrule` refuses the rule.  The error is signalled when the macro expands, as the `macroexpand-1` form shows, so a rule like this in a file stops the file from loading, at the line where the mistake is, and the message names both the rule and the variable.  A rule with no body at all can't use any variables in its head, either; that's why `(household ?x)` on its own is refused.

`variables-in` collects the variables in any tree with `union`, which keeps each one once.  The order in which `union` returns them isn't specified by the Standard, but here only membership matters, so the order doesn't.  The check also works in the other direction from what you might expect: variables in the body that aren't in the head, like `?y` in `has-water-brother`, are perfectly safe.  They're matched against facts, and then simply not used.  A safe rule is stored as before, and `defrule` returns what `pushnew` returns, the whole list of rules, newest first.

You've now built a complete small language: a grammar, a database, matching, evaluation, queries, a surface syntax, and a check that keeps its programs meaningful.  The next three exercises are Extra Credit, and the regular exercises pick up again with Exercise 1.29.16.

<ul class="pager">
  <li class="previous"><a href="/book/1-29-11-surface-syntax/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-29-13-semi-naive-evaluation/">Next &raquo;</a><li>
</ul>
