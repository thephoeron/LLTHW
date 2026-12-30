<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-29-00-dsl/">Domain-Specific Languages</a></li>
  <li class="active">Matching</li>
</ol>

## Exercise 1.29.8

# Matching

Everything Datalog does comes down to one question: does this pattern fit this fact, and if so, what do its variables stand for?  The pattern `(met lummox ?who)` fits the fact `(met lummox john)` when `?who` stands for `john`.  That pairing of a variable with a value is called a *binding*, and you'll keep bindings in an association list, as in Exercise 1.5.5.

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

(match '(met lummox ?who) '(met lummox john) '())

(match '(met ?x ?y) '(met lummox john) '())

(match '(met lummox john) '(met lummox john) '())

(match '(met ?x ?x) '(met lummox john) '())

(match '(met ?x ?x) '(met lummox lummox) '())

(match '(met ?x ?y) '(met lummox john) '((?x . lummox)))

(match '(met ?x ?y) '(met lummox john) '((?x . kiku)))

(match '(knows ?x ?y) '(met lummox john) '())

(match '(met lummox) '(met lummox john) '())

(instantiate '(knows ?y ?x) '((?y . john) (?x . lummox)))
```

### What You Should See

```lisp
* (load "datalog.lisp")
T

* (in-package :datalog)
#<PACKAGE "DATALOG">

* (match '(met lummox ?who) '(met lummox john) '())
((?WHO . JOHN))

* (match '(met ?x ?y) '(met lummox john) '())
((?Y . JOHN) (?X . LUMMOX))

* (match '(met lummox john) '(met lummox john) '())
NIL

* (match '(met ?x ?x) '(met lummox john) '())
:FAIL

* (match '(met ?x ?x) '(met lummox lummox) '())
((?X . LUMMOX))

* (match '(met ?x ?y) '(met lummox john) '((?x . lummox)))
((?Y . JOHN) (?X . LUMMOX))

* (match '(met ?x ?y) '(met lummox john) '((?x . kiku)))
:FAIL

* (match '(knows ?x ?y) '(met lummox john) '())
:FAIL

* (match '(met lummox) '(met lummox john) '())
:FAIL

* (instantiate '(knows ?y ?x) '((?y . john) (?x . lummox)))
(KNOWS JOHN LUMMOX)
```

`match` walks the pattern and the fact together, like the tree recursion of Exercise 1.11.6, carrying the bindings along.  At a variable, it looks the variable up with `assoc`.  If it isn't bound yet, `acons` binds it to the value in the fact; if it's already bound to that same value, the bindings stand; if it's bound to something else, the match fails.  That's what makes the fourth and fifth forms come out differently: in `(met ?x ?x)`, both arguments have to be the same person.  The third form is the case from the introduction: the match succeeds without binding anything, so it returns `NIL`, the empty association list.

The bindings you pass in matter, too.  The sixth form already knows `?x` is `lummox`, so the fact fits and only `?y` is added; the seventh already knows `?x` is `kiku`, so it doesn't.  Passing bindings from one match into the next is how you'll join the conditions of a rule together in the next exercise.  Once a match has failed, `:fail` is passed along through the rest of the walk, and the first clause of the `cond` returns it straight away.

Anything that isn't a variable has to be the same in the pattern and the fact.  The predicate names are compared like any other constant, so `knows` never fits `met`, and a pattern with fewer arguments than the fact fails when one runs out before the other.

`instantiate` goes the other way, putting values back in place of variables.  `sublis` does all the work: given an association list, it returns a copy of a tree with every key replaced by its value.  You'll use it to build new facts from the heads of rules.

<ul class="pager">
  <li class="previous"><a href="/book/1-29-07-facts/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-29-09-naive-evaluation/">Next &raquo;</a><li>
</ul>
