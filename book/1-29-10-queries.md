<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-29-00-dsl/">Domain-Specific Languages</a></li>
  <li class="active">Queries</li>
</ol>

## Exercise 1.29.10

# Queries

A query is a pattern, and its answer is every set of bindings that makes the pattern fit a fact.  You already have everything you need to write it: run the rules to their fixpoint, then match the pattern against each fact.

Add this definition to the end of `datalog.lisp`.

### In the File

```lisp
(defun query (pattern facts)
  (loop for fact in facts
        for bindings = (match pattern fact '())
        unless (eq bindings :fail)
          collect bindings))
```

### In the REPL

```lisp
(load "datalog.lisp")

(load "circle.lisp")

(in-package :datalog)

(defparameter *answer* (naive-eval *circle-rules* *facts*))

(query '(circle ftaeml ?who) *answer*)

(query '(knows ?who lummox) *answer*)

(query '(circle ftaeml betty) *answer*)

(query '(circle ftaeml greenberg) *answer*)

(query '(circle ?who ?who) *answer*)

(query '(circle ftaeml ?who) *facts*)
```

### What You Should See

```lisp
* (load "datalog.lisp")
T

* (load "circle.lisp")
T

* (in-package :datalog)
#<PACKAGE "DATALOG">

* (defparameter *answer* (naive-eval *circle-rules* *facts*))
*ANSWER*

* (query '(circle ftaeml ?who) *answer*)
(((?WHO . KIKU)) ((?WHO . FTAEML)) ((?WHO . LUMMOX)) ((?WHO . BETTY))
 ((?WHO . JOHN)))

* (query '(knows ?who lummox) *answer*)
(((?WHO . KIKU)) ((?WHO . BETTY)) ((?WHO . JOHN)))

* (query '(circle ftaeml betty) *answer*)
(NIL)

* (query '(circle ftaeml greenberg) *answer*)
NIL

* (query '(circle ?who ?who) *answer*)
(((?WHO . KIKU)) ((?WHO . LUMMOX)) ((?WHO . FTAEML)) ((?WHO . BETTY))
 ((?WHO . JOHN)))

* (query '(circle ftaeml ?who) *facts*)
NIL
```

Each answer is a list of association lists, one for each way the pattern fits: Dr. Ftaeml's circle has five people in it, and Lummox knows three people.  You can pick a value out of each set of bindings with `assoc` and `cdr`, just as you did in Chapter 1.5.

A query with no variables is a yes-or-no question, and its answers need reading carefully.  `(circle ftaeml betty)` fits one fact without binding anything, so the answer is a list holding one empty set of bindings, which prints as `(NIL)`: *yes, in one way*.  `(circle ftaeml greenberg)` fits nothing, so its answer is the empty list, `NIL`: *no*.  Both are lists, and only the second is empty, so `(if (query ...) ...)` still does the right thing.  This is the same reason `match` needed `:fail`: the empty set of bindings is a success, and Lisp's `nil` can't mean both "nothing bound" and "no match".

The fifth query asks who is in their own circle, and the answer is everyone in the database.  That's what the rules say, as you saw at the end of the last exercise, and the language is right to say it.  If you meant a circle to leave yourself out, you'd need a way to say "X and Z are different people" in the body of a rule---and this Datalog has no way to say that.  Questions like this one, about what a language means rather than how it's written, are where most of the hard decisions in a DSL turn up.

The last query is a counterexample.  Run against `*facts*` instead of the evaluated answer, it finds nothing, because the facts on their own say nothing about circles: those are all derived by the rules.  Your Datalog always answers a query against the whole fixpoint, even when the question is about one person, because it works forwards from the facts and doesn't know in advance which facts the question will need.  That's the price of its simplicity, and for a small database it's no price at all.

<ul class="pager">
  <li class="previous"><a href="/book/1-29-09-naive-evaluation/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-29-11-surface-syntax/">Next &raquo;</a><li>
</ul>
