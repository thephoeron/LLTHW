<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-29-00-dsl/">Domain-Specific Languages</a></li>
  <li class="active">Negation and Its Safety Rule</li>
</ol>

## Extra Credit Exercise 1.29.14

# Negation and Its Safety Rule

Sooner or later, every user of a logic language wants to say *not*.  Who in Jubal's household isn't in anyone's nest?  Your Datalog can't ask that yet, because every literal in a body has to match a fact.

So add one more kind of literal, `(not atom)`, which holds when the atom *can't* be derived.  That's not the same as "is false": your database has no way to say that something is false, only facts that are true.  Treating everything you can't derive as false is called the *closed-world assumption*, and it's what a database does when it tells you a name isn't in it.

This exercise builds on Exercises 1.29.9 and 1.29.12 only, so it works whether or not you did Extra Credit Exercise 1.29.13.  First, change the `literal` line of the grammar at the top of `datalog.lisp` to say `literal  ::= atom | ( not atom )`.  Then replace your definition of `literal-solutions` with these two definitions.

### In the File

```lisp
(defun negated-p (literal)
  (eq (first literal) 'not))

(defun literal-solutions (literal facts bindings-list)
  (if (negated-p literal)
      (remove-if (lambda (bindings)
                   (find (instantiate (second literal) bindings) facts
                         :test #'equal))
                 bindings-list)
      (loop for bindings in bindings-list
            append (loop for fact in facts
                         for new = (match literal fact bindings)
                         unless (eq new :fail)
                           collect new))))
```

A negated literal can't bind anything: it can only throw away the sets of bindings for which the atom it negates is a fact.  So every variable in it has to be bound already, by a positive literal in the same body.  That's a second safety rule, and it goes in `check-rule`.  Replace your definition of `check-rule` with this one.

### In the File

```lisp
(defun check-rule (rule)
  (let ((bound (variables-in (remove-if #'negated-p (rule-body rule)))))
    (dolist (variable (variables-in (rule-head rule)))
      (unless (member variable bound)
        (error "Unsafe rule ~S: head variable ~S is not in a positive literal."
               rule variable)))
    (dolist (literal (remove-if-not #'negated-p (rule-body rule)) rule)
      (dolist (variable (variables-in (second literal)))
        (unless (member variable bound)
          (error "Unsafe rule ~S: ~S in ~S is not bound by a positive literal."
                 rule variable literal))))))
```

Finally, add Jubal's household and two new rules to the end of `nest.lisp`.

### In the File

```lisp
(deffact (household jubal))
(deffact (household anne))
(deffact (household duke))
(deffact (household miriam))
(deffact (household dorcas))
(deffact (household mike))
(deffact (household jill))

(defrule (in-nest ?x)
  (water-brother ?x ?y))

(defrule (outsider ?x)
  (household ?x)
  (not (in-nest ?x)))
```

### In the REPL

```lisp
(load "datalog.lisp")

(load "nest.lisp")

(in-package :nest)

(?- (in-nest ?who))

(?- (outsider ?who))

(macroexpand-1 '(defrule (stranger ?x)
                 (not (household ?x))))

(macroexpand-1 '(defrule (lonely ?x)
                 (household ?x)
                 (not (water-brother ?x ?y))))
```

### What You Should See

```lisp
* (load "datalog.lisp")
T

* (load "nest.lisp")
T

* (in-package :nest)
#<PACKAGE "NEST">

* (?- (in-nest ?who))
(((?WHO . JUBAL)) ((?WHO . MIKE)) ((?WHO . ANNE)) ((?WHO . BEN))
 ((?WHO . JILL)))

* (?- (outsider ?who))
(((?WHO . JILL)) ((?WHO . MIKE)) ((?WHO . DORCAS)) ((?WHO . MIRIAM))
 ((?WHO . DUKE)) ((?WHO . ANNE)) ((?WHO . JUBAL)))

* (macroexpand-1 '(defrule (stranger ?x)
                   (not (household ?x))))
;; Error (SIMPLE-ERROR): Unsafe rule ((STRANGER ?X) (NOT (HOUSEHOLD ?X))): head variable ?X is not in a positive literal.

* (macroexpand-1 '(defrule (lonely ?x)
                   (household ?x)
                   (not (water-brother ?x ?y))))
;; Error (SIMPLE-ERROR): Unsafe rule ((LONELY ?X) (HOUSEHOLD ?X) (NOT (WATER-BROTHER ?X ?Y))): ?Y in (NOT (WATER-BROTHER ?X ?Y)) is not bound by a positive literal.
```

The safety checks work: `stranger` would mean everyone in the world who isn't in the household, which is the same infinite answer you met in Exercise 1.29.12, and `lonely` asks about a `?y` that nothing has bound.

But look at the outsiders.  Every member of the household is listed, including Mike, Jill, Anne and Jubal, who are all in nests---the `in-nest` query just said so.  The language has given a wrong answer, and every line of your code did exactly what it was written to do.

The problem is in the meaning of `not`.  In the first round of `naive-eval`, the `in-nest` rule runs against the facts you started with, which say nothing about water brothers yet, so it finds nobody; and the `outsider` rule, in the same round, sees no `in-nest` facts at all, so it decides that everyone is an outsider.  In the next round the `in-nest` facts arrive, but the `outsider` facts are already in the list, and naive evaluation never takes a fact back.  Until now, that never mattered: with only positive literals, more facts could only ever mean more conclusions, never fewer.  A language with that property is called *monotonic*, and `not` breaks it.  "Can't be derived" only makes sense once everything that can be derived has been, and `naive-eval` asks the question too early.

Nothing in the syntax warned you about this.  `(not (in-nest ?x))` is a perfectly well-formed literal; the trouble is entirely in what it means, and fixing it means changing how the whole program is evaluated.  That's the subject of the next exercise.

<ul class="pager">
  <li class="previous"><a href="/book/1-29-13-semi-naive-evaluation/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-29-15-stratified-evaluation/">Next &raquo;</a><li>
</ul>
