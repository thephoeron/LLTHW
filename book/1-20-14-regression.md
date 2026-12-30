<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-20-00-debugging-testing/">Debugging and Unit Testing</a></li>
  <li class="active">Regression Tests</li>
</ol>

## Exercise 1.20.14

# Regression Tests

When you fix a bug, there's a good chance that you'll see it again.  Someone will tidy up that part of the code, and take out the odd-looking line that you put in to fix it.  When something that used to work stops working, it's called a *regression*, and the best protection against it is a test for every bug you've ever found.

`runner-up` still has the problems that you found in Exercise 1.20.11.  This time, write the tests before you fix it.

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

(5am:def-suite tournament)

(5am:in-suite tournament)

(5am:test best-score-first
  (5am:is (= 7 (runner-up '(9 7))))
  (5am:is (= 7 (runner-up '(3 9 5 7)))))

(5am:test tie-for-first
  (5am:is (= 9 (runner-up '(9 9 5)))))

(5am:test negative-scores
  (5am:is (= -5 (runner-up '(-2 -5)))))

(5am:test too-few-scores
  (5am:signals error (runner-up '(7)))
  (5am:signals error (runner-up '())))

(5am:run! 'tournament)

(defun runner-up (scores)
  (assert (<= 2 (length scores)) ()
          "A tournament needs at least 2 scores, but this one has ~D."
          (length scores))
  (second (sort (copy-list scores) #'>)))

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

* (5am:def-suite tournament)
TOURNAMENT

* (5am:in-suite tournament)
TOURNAMENT

* (5am:test best-score-first
    (5am:is (= 7 (runner-up '(9 7))))
    (5am:is (= 7 (runner-up '(3 9 5 7)))))
BEST-SCORE-FIRST

* (5am:test tie-for-first
    (5am:is (= 9 (runner-up '(9 9 5)))))
TIE-FOR-FIRST

* (5am:test negative-scores
    (5am:is (= -5 (runner-up '(-2 -5)))))
NEGATIVE-SCORES

* (5am:test too-few-scores
    (5am:signals error (runner-up '(7)))
    (5am:signals error (runner-up '())))
TOO-FEW-SCORES

* (5am:run! 'tournament)

Running test suite TOURNAMENT
 Running test BEST-SCORE-FIRST ..
 Running test TIE-FOR-FIRST .
 Running test NEGATIVE-SCORES f
 Running test TOO-FEW-SCORES ff
 Did 6 checks.
    Pass: 3 (50%)
    Skip: 0 ( 0%)
    Fail: 3 (50%)

 Failure Details:
 --------------------------------
 TOO-FEW-SCORES in TOURNAMENT []:
      Failed to signal a ERROR
 --------------------------------
 --------------------------------
 TOO-FEW-SCORES in TOURNAMENT []:
      Failed to signal a ERROR
 --------------------------------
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
(#<IT.BESE.FIVEAM::TEST-FAILURE {1203400BF3}>
 #<IT.BESE.FIVEAM::TEST-FAILURE {1203400CE3}>
 #<IT.BESE.FIVEAM::TEST-FAILURE {1203400CA3}>)
NIL

* (defun runner-up (scores)
    (assert (<= 2 (length scores)) ()
            "A tournament needs at least 2 scores, but this one has ~D."
            (length scores))
    (second (sort (copy-list scores) #'>)))
RUNNER-UP

* (5am:run! 'tournament)

Running test suite TOURNAMENT
 Running test BEST-SCORE-FIRST ..
 Running test TIE-FOR-FIRST .
 Running test NEGATIVE-SCORES .
 Running test TOO-FEW-SCORES ..
 Did 6 checks.
    Pass: 6 (100%)
    Skip: 0 ( 0%)
    Fail: 0 ( 0%)

T
NIL
NIL
```

The first run fails in all the places that you expected.  That's important.  A test that you've only ever seen pass may not be testing anything, as you found out in the last exercise.

Then came the fix.  Instead of adding a clause for each problem, you threw the old function away, and wrote a new one that's easier to understand: put the scores in order, from the highest down, and take the second.  `copy-list` is there because `sort` is allowed to destroy the list you give it, as you learned in Exercise 1.14.9.

Normally, it takes some courage to replace a function that mostly works.  Here, it took none, because the tests told you straight away that the new one does everything the old one did, and more.  This is what tests are really for.  They catch mistakes, but what they give you is the freedom to change your code.

So make it a habit.  When you find a bug, write a test that fails because of it.  Fix the bug, and watch the test pass.  Then leave the test where it is, for good.

<ul class="pager">
  <li class="previous"><a href="/book/1-20-13-checking-errors/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-20-15-easy-to-test/">Next &raquo;</a><li>
</ul>
