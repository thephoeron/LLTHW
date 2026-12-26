<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-29-00-dsl/">Domain-Specific Languages</a></li>
  <li class="active">Matching</li>
</ol>

## Exercise 1.29.8

# Matching

Everything Datalog does comes down to one question: does this pattern fit this fact, and if so, what do its variables stand for?  The pattern `(shared-water mike ?who)` fits the fact `(shared-water mike jill)` when `?who` stands for `jill`.  That pairing of a variable with a value is called a *binding*, and you'll keep bindings in an association list, as in Exercise 1.5.5.

Matching has to fail sometimes, and the failure needs a value of its own.  `nil` won't do, because `nil` is also the empty association list---the answer when a pattern with no variables fits a fact exactly.  So `match` returns the keyword `:fail` when there's no match.

Add these definitions to the end of `datalog.lisp`.

### In the File

```lisp
(defun match (pattern fact bindings)
  (cond ((eq bindings :fail) :fail)
        ((variable-p pattern)
         (let ((binding (assoc pattern bindings)))
           (cond ((null binding) (acons pattern fact bindings))
                 ((eq (cdr binding) fact) bindings)
                 (t :fail))))
        ((and (consp pattern) (consp fact))
         (match (rest pattern) (rest fact)
                (match (first pattern) (first fact) bindings)))
        ((eq pattern fact) bindings)
        (t :fail)))

(defun instantiate (pattern bindings)
  (sublis bindings pattern))
```

### In the REPL

```lisp
(load "datalog.lisp")

(in-package :datalog)

(match '(shared-water mike ?who) '(shared-water mike jill) '())

(match '(shared-water ?x ?y) '(shared-water mike jill) '())

(match '(shared-water mike jill) '(shared-water mike jill) '())

(match '(shared-water ?x ?x) '(shared-water mike jill) '())

(match '(shared-water ?x ?x) '(shared-water mike mike) '())

(match '(shared-water ?x ?y) '(shared-water mike jill) '((?x . mike)))

(match '(shared-water ?x ?y) '(shared-water mike jill) '((?x . jubal)))

(match '(water-brother ?x ?y) '(shared-water mike jill) '())

(match '(shared-water mike) '(shared-water mike jill) '())

(instantiate '(water-brother ?y ?x) '((?y . jill) (?x . mike)))
```

### What You Should See

```lisp
* (load "datalog.lisp")
T

* (in-package :datalog)
#<PACKAGE "DATALOG">

* (match '(shared-water mike ?who) '(shared-water mike jill) '())
((?WHO . JILL))

* (match '(shared-water ?x ?y) '(shared-water mike jill) '())
((?Y . JILL) (?X . MIKE))

* (match '(shared-water mike jill) '(shared-water mike jill) '())
NIL

* (match '(shared-water ?x ?x) '(shared-water mike jill) '())
:FAIL

* (match '(shared-water ?x ?x) '(shared-water mike mike) '())
((?X . MIKE))

* (match '(shared-water ?x ?y) '(shared-water mike jill) '((?x . mike)))
((?Y . JILL) (?X . MIKE))

* (match '(shared-water ?x ?y) '(shared-water mike jill) '((?x . jubal)))
:FAIL

* (match '(water-brother ?x ?y) '(shared-water mike jill) '())
:FAIL

* (match '(shared-water mike) '(shared-water mike jill) '())
:FAIL

* (instantiate '(water-brother ?y ?x) '((?y . jill) (?x . mike)))
(WATER-BROTHER JILL MIKE)
```

`match` walks the pattern and the fact together, like the tree recursion of Exercise 1.11.6, carrying the bindings along.  At a variable, it looks the variable up with `assoc`.  If it isn't bound yet, `acons` binds it to the value in the fact; if it's already bound to that same value, the bindings stand; if it's bound to something else, the match fails.  That's what makes the fourth and fifth forms come out differently: in `(shared-water ?x ?x)`, both arguments have to be the same person.  The third form is the case from the introduction: the match succeeds without binding anything, so it returns `NIL`, the empty association list.

The bindings you pass in matter, too.  The sixth form already knows `?x` is `mike`, so the fact fits and only `?y` is added; the seventh already knows `?x` is `jubal`, so it doesn't.  Passing bindings from one match into the next is how you'll join the conditions of a rule together in the next exercise.  Once a match has failed, `:fail` is passed along through the rest of the walk, and the first clause of the `cond` returns it straight away.

Anything that isn't a variable has to be the same in the pattern and the fact.  The predicate names are compared like any other constant, so `water-brother` never fits `shared-water`, and a pattern with fewer arguments than the fact fails when one runs out before the other.

`instantiate` goes the other way, putting values back in place of variables.  `sublis` does all the work: given an association list, it returns a copy of a tree with every key replaced by its value.  You'll use it to build new facts from the heads of rules.

<ul class="pager">
  <li class="previous"><a href="/book/1-29-07-facts/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-29-09-naive-evaluation/">Next &raquo;</a><li>
</ul>
