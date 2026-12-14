<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-20-00-dsl/">Domain-Specific Languages</a></li>
  <li class="active">DSLs as Data</li>
</ol>

## Exercise 1.20.2

# DSLs as Data

The simplest way to give a language a meaning is to write a function that walks it.  A program in the language is quoted data, and the function, an *interpreter*, looks at each form and decides what to do with it.

Your first language is a small one: tests that pick people out of Jubal's household.  A test is `(is property value)`, or an `and`, `or` or `not` of other tests.  Each person is a property list, like the ones in Exercise 1.5.2.

Make a folder for this chapter called `dsl`, and start your Lisp from inside it, so that `load` can find the files you put there by name.  Then save this in a file called `household.lisp`.

### In the File

```lisp
(defparameter *household*
  '((:name mike :role martian)
    (:name jill :role nurse)
    (:name ben :role reporter)
    (:name jubal :role lawyer)
    (:name anne :role witness)
    (:name duke :role engineer)))

(defun holds-p (test person)
  (case (first test)
    (is (eq (getf person (second test)) (third test)))
    (and (every (lambda (sub) (holds-p sub person)) (rest test)))
    (or (some (lambda (sub) (holds-p sub person)) (rest test)))
    (not (not (holds-p (second test) person)))
    (t (error "Unknown test: ~S" test))))

(defun select (test people)
  (remove-if-not (lambda (person) (holds-p test person)) people))
```

### In the REPL

```lisp
(load "household.lisp")

(holds-p '(is :role nurse) (second *household*))

(select '(is :role nurse) *household*)

(select '(or (is :role nurse) (is :role lawyer)) *household*)

(select '(and (is :role reporter) (not (is :name ben))) *household*)

(select '(and) *household*)

(select '(is-not :name ben) *household*)
```

### What You Should See

```lisp
* (load "household.lisp")
T

* (holds-p '(is :role nurse) (second *household*))
T

* (select '(is :role nurse) *household*)
((:NAME JILL :ROLE NURSE))

* (select '(or (is :role nurse) (is :role lawyer)) *household*)
((:NAME JILL :ROLE NURSE) (:NAME JUBAL :ROLE LAWYER))

* (select '(and (is :role reporter) (not (is :name ben))) *household*)
NIL

* (select '(and) *household*)
((:NAME MIKE :ROLE MARTIAN) (:NAME JILL :ROLE NURSE) (:NAME BEN :ROLE REPORTER)
 (:NAME JUBAL :ROLE LAWYER) (:NAME ANNE :ROLE WITNESS)
 (:NAME DUKE :ROLE ENGINEER))

* (select '(is-not :name ben) *household*)
;; Error (SIMPLE-ERROR): Unknown test: (IS-NOT :NAME BEN)
```

`holds-p` is the whole interpreter.  It uses `case` on the first element of the test, the *operator*, to choose what to do, and calls itself on the rest of the test wherever a test contains other tests---the same recursion on trees you wrote in Exercise 1.11.6.  The symbols `is`, `and`, `or` and `not` mean whatever `holds-p` says they mean: the `and` in a test is never evaluated as Lisp's `and` macro, because a test is never evaluated at all.  It's only data.

Look at the last three tests.  A reporter who isn't Ben is nobody in this household, so the fourth test selects no one.  An `and` with no tests in it selects everyone, because `every` is true of an empty list, just as Lisp's own `(and)` is true.  And an operator the interpreter doesn't know signals an error, because the `t` clause catches it; without that clause, `case` would return `nil`, and a misspelled test would quietly select nobody.

If this reminds you of `eval` from Exercise 1.3.2, it should.  `eval` is an interpreter for Lisp, and `holds-p` is an interpreter for a much smaller language, built the same way.  It has the same cost, too: every time `select` checks a person, `holds-p` walks the whole test again, deciding afresh what `and` and `is` mean.  For six people that's nothing.  In the next exercise you'll see how to pay that cost once instead.

<ul class="pager">
  <li class="previous"><a href="/book/1-20-01-what-is-a-dsl/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-20-03-dsls-as-macros/">Next &raquo;</a><li>
</ul>
