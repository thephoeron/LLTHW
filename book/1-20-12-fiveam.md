<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-20-00-debugging-testing/">Debugging and Unit Testing</a></li>
  <li class="active">Your First FiveAM Tests</li>
</ol>

## Exercise 1.20.12

# Your First FiveAM Tests

`run-checks` is only a few lines long, and you could go a long way with it.  Sooner or later, though, you'll want to give your tests names, put them into groups, and get a report that's easier to read.  That's what a test framework is for.  There are many of them for Common Lisp, and `fiveam` is one of the most widely used.

### In the REPL

```lisp
(ql:quickload "fiveam" :silent t)

(defun runner-up (scores)
  (let ((best 0)
        (next 0))
    (dolist (score scores next)
      (cond ((> score best)
             (setf next best
                   best score))
            ((> score next)
             (setf next score))))))

(5am:def-suite tournament
  :description "Tests for the tournament.")

(5am:in-suite tournament)

(5am:test best-score-first
  "The best score comes before the second-best."
  (5am:is (= 7 (runner-up '(9 7))))
  (5am:is (= 7 (runner-up '(3 9 5 7)))))

(5am:test tie-for-first
  (5am:is (= 9 (runner-up '(9 9 5)))))

(5am:run! 'tournament)

(5am:test negative-scores
  (5am:is (= -5 (runner-up '(-2 -5)))))

(5am:run! 'tournament)
```

### What You Should See

```lisp
* (ql:quickload "fiveam" :silent t)
("fiveam")

* (defun runner-up (scores)
    (let ((best 0)
          (next 0))
      (dolist (score scores next)
        (cond ((> score best)
               (setf next best
                     best score))
              ((> score next)
               (setf next score))))))
RUNNER-UP

* (5am:def-suite tournament
    :description "Tests for the tournament.")
TOURNAMENT

* (5am:in-suite tournament)
TOURNAMENT

* (5am:test best-score-first
    "The best score comes before the second-best."
    (5am:is (= 7 (runner-up '(9 7))))
    (5am:is (= 7 (runner-up '(3 9 5 7)))))
BEST-SCORE-FIRST

* (5am:test tie-for-first
    (5am:is (= 9 (runner-up '(9 9 5)))))
TIE-FOR-FIRST

* (5am:run! 'tournament)

Running test suite TOURNAMENT
 Running test BEST-SCORE-FIRST ..
 Running test TIE-FOR-FIRST .
 Did 3 checks.
    Pass: 3 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
NIL
NIL

* (5am:test negative-scores
    (5am:is (= -5 (runner-up '(-2 -5)))))
NEGATIVE-SCORES

* (5am:run! 'tournament)

Running test suite TOURNAMENT
 Running test BEST-SCORE-FIRST ..
 Running test TIE-FOR-FIRST .
 Running test NEGATIVE-SCORES f
 Did 4 checks.
    Pass: 3 (75%)
    Skip: 0 ( 0%)
    Fail: 1 (25%)

 Failure Details:
 --------------------------------
 NEGATIVE-SCORES in TOURNAMENT []:

(RUNNER-UP '(-2 -5))

 evaluated to

0

 which is not

=

 to

-5


 --------------------------------

NIL
(#<IT.BESE.FIVEAM::TEST-FAILURE {1202A7D823}>)
NIL
```

The library's name is `fiveam`, and `5AM` is a nickname that it gives itself.

A *suite* is a named group of tests.  `in-suite` works like `in-package`: the tests that you define after it go into that suite.  `test` takes a name, a documentation string if you like, and a body with any number of checks.  The most common check is `is`, and it works best when you write it like the ones above, with a predicate, then the value you expect, and then the form that you're testing.  FiveAM uses those three parts to explain what happened when a check fails.

`run!` runs a suite, or a single test, and prints a report.  Each dot is a check that passed, and each `f` is one that failed.  In the second report, you can see the form, the value that it returned, and the value that it should have returned, which is usually all you need to get started.

`run!` also returns a value: true if everything passed, and `NIL` if anything didn't.  That's for programs, and you'll use it in Exercise 1.20.16.  The other values are lists of the checks that failed, and of the ones that were skipped.

<ul class="pager">
  <li class="previous"><a href="/book/1-20-11-own-tests/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-20-13-checking-errors/">Next &raquo;</a><li>
</ul>
