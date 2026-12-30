<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-20-00-debugging-testing/">Debugging and Unit Testing</a></li>
  <li class="active">Writing Your Own Tests</li>
</ol>

## Exercise 1.20.11

# Writing Your Own Tests

You've been testing your code since Chapter 1.1, every time you typed a call at the REPL and looked to see whether the answer was right.  The trouble is that you have to do it all over again after every change, and nobody does.  A *test* is one of those calls, written down together with the answer you expect, so that the computer can do the checking.

### In the REPL

```lisp
(defun runner-up (scores)
  (let ((best 0)
        (next 0))
    (dolist (score scores next)
      (cond ((> score best)
             (setf next best
                   best score))
            ((> score next)
             (setf next score))))))

(defun run-checks (checks)
  (loop for (form . expected) in checks
        for actual = (handler-case (eval form)
                       (error () :error))
        unless (equal actual expected)
          collect (list form :expected expected :got actual)))

(defparameter *checks*
  '(((runner-up '(3 9 5 7)) . 7)
    ((runner-up '(9 7)) . 7)
    ((runner-up '(9 9 5)) . 9)))

(run-checks *checks*)

(defparameter *harder-checks*
  '(((runner-up '(-2 -5)) . -5)
    ((runner-up '(7)) . :error)
    ((runner-up '()) . :error)
    ((runner-up '("nine" 7)) . :error)))

(run-checks *harder-checks*)
```

### What You Should See

```lisp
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

* (defun run-checks (checks)
    (loop for (form . expected) in checks
          for actual = (handler-case (eval form)
                         (error () :error))
          unless (equal actual expected)
            collect (list form :expected expected :got actual)))
RUN-CHECKS

* (defparameter *checks*
    '(((runner-up '(3 9 5 7)) . 7)
      ((runner-up '(9 7)) . 7)
      ((runner-up '(9 9 5)) . 9)))
*CHECKS*

* (run-checks *checks*)
NIL

* (defparameter *harder-checks*
    '(((runner-up '(-2 -5)) . -5)
      ((runner-up '(7)) . :error)
      ((runner-up '()) . :error)
      ((runner-up '("nine" 7)) . :error)))
*HARDER-CHECKS*

* (run-checks *harder-checks*)
(((RUNNER-UP '(-2 -5)) :EXPECTED -5 :GOT 0)
 ((RUNNER-UP '(7)) :EXPECTED :ERROR :GOT 0)
 ((RUNNER-UP 'NIL) :EXPECTED :ERROR :GOT 0))
```

A check is a cons of a form and the answer you expect.  `run-checks` evaluates each form, turns any error into the keyword `:ERROR`, and returns a list of the checks that failed.  For the first list, that's `NIL`: no news is good news.

The second list found three problems that you didn't know you had.  How do you come up with checks like that?  You try to break your own code, and for that, Bishop's four principles from Exercise 1.19.16 make a very good checklist.  Each one gives you a question to ask:

* *Paranoia.*  What if the input isn't what the function expects?  Try a string among the numbers.
* *Stupidity.*  What if somebody uses it wrongly?  Ask for the runner-up when only one person took part, or nobody did.
* *Dangerous implements.*  What if somebody changes something that the function relies on?  There's nothing like that here, but there will be in Exercise 1.20.13.
* *Can't happen.*  What have you taken for granted without noticing?  Whoever wrote `runner-up` was sure that no score could be less than zero.

Add an ordinary case, and the ones right at the edges, such as a tie for first place, and you have a good set of tests.

`runner-up` still has its three problems.  Leave them alone for now.  You'll fix them in Exercise 1.20.14, with some help.

<ul class="pager">
  <li class="previous"><a href="/book/1-20-10-time/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-20-12-fiveam/">Next &raquo;</a><li>
</ul>
