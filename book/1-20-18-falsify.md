<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-20-00-debugging-testing/">Debugging and Unit Testing</a></li>
  <li class="active">Scientific Debugging with cl-falsify</li>
</ol>

## Extra Credit Exercise 1.20.18

# Scientific Debugging with cl-falsify

In Exercise 1.20.1, you debugged like a scientist, and kept track of it all in your head.  This exercise shows you how far that idea can go.  `cl-falsify`, a library that this book's author maintains, turns each step of the method into something that you can write down in Lisp, and run.

It's in Ultralisp, which you added to Quicklisp in Exercise 1.12.17.  You'll use it on the very first version of `runner-up`, bug and all.

### In the REPL

```lisp
(ql:quickload "cl-falsify" :silent t)

(defpackage :arena
  (:use :cl :cl-falsify))

(in-package :arena)

(defun runner-up (scores)
  (let ((best 0)
        (next 0))
    (dolist (score scores next)
      (when (> score best)
        (setf next best
              best score)))))

(deftest at-most-one-is-higher
    (:trials 100 :claim "At most one score beats the runner-up")
  (with-factors ((scores (list-of (integers 1 20)
                                  :min-length 2 :max-length 6)))
    (expect (<= (count-if (lambda (score)
                            (> score (runner-up scores)))
                          scores)
                1))))

(run 'at-most-one-is-higher :seed 1)

(values (reduce-trial (last-failure 'at-most-one-is-higher) 'scores))

(defun best-came-early-p (scores)
  (let* ((sorted (sort (copy-list scores) #'>))
         (best (position (first sorted) scores)))
    (not (member (second sorted) (subseq scores 0 best)))))

(with-diagnosis (diagnosis (last-failure 'at-most-one-is-higher))
  (hypothesize diagnosis :long-lists "It can't handle more than 3 scores"
               :predicts (fails-when (scores) (> (length scores) 3)))
  (hypothesize diagnosis :order "The best score comes before the second-best"
               :predicts (fails-when (scores) (best-came-early-p scores)))
  (test-hypothesis diagnosis :order :experiment (more-trials 100))
  (print-diagnosis diagnosis))

(in-package :cl-user)
```

### What You Should See

```lisp
* (ql:quickload "cl-falsify" :silent t)
("cl-falsify")

* (defpackage :arena
    (:use :cl :cl-falsify))
#<PACKAGE "ARENA">

* (in-package :arena)
#<PACKAGE "ARENA">

* (defun runner-up (scores)
    (let ((best 0)
          (next 0))
      (dolist (score scores next)
        (when (> score best)
          (setf next best
                best score)))))
RUNNER-UP

* (deftest at-most-one-is-higher
      (:trials 100 :claim "At most one score beats the runner-up")
    (with-factors ((scores (list-of (integers 1 20)
                                    :min-length 2 :max-length 6)))
      (expect (<= (count-if (lambda (score)
                              (> score (runner-up scores)))
                            scores)
                  1))))
AT-MOST-ONE-IS-HIGHER

* (run 'at-most-one-is-higher :seed 1)
cl-falsify: 1 test, 100 trials: 0 passed, 1 failed, 0 errored, 0 exited, 0 skipped, 0 pending; seed 1; 0.016 s
Verdicts: 1 falsified, 0 flaky, 0 inconclusive, 0 corroborated
Falsified:
  AT-MOST-ONE-IS-HIGHER  At most one score beats the runner-up
    61 of 100 trials failed; first in trial 0, seed 12296874796435689872, with SCORES = (12 6 16 14)
    (<= (COUNT-IF (LAMBDA (SCORE) (> SCORE #)) SCORES) 1), with arguments 2 1
    replayed from its seed: failed the same way
#<REPORT 1 test: 0 passed, 1 failed>

* (values (reduce-trial (last-failure 'at-most-one-is-higher) 'scores))
(16 14)

* (defun best-came-early-p (scores)
    (let* ((sorted (sort (copy-list scores) #'>))
           (best (position (first sorted) scores)))
      (not (member (second sorted) (subseq scores 0 best)))))
BEST-CAME-EARLY-P

* (with-diagnosis (diagnosis (last-failure 'at-most-one-is-higher))
    (hypothesize diagnosis :long-lists "It can't handle more than 3 scores"
                 :predicts (fails-when (scores) (> (length scores) 3)))
    (hypothesize diagnosis :order "The best score comes before the second-best"
                 :predicts (fails-when (scores) (best-came-early-p scores)))
    (test-hypothesis diagnosis :order :experiment (more-trials 100))
    (print-diagnosis diagnosis))
Diagnosis of AT-MOST-ONE-IS-HIGHER (seed 727375805452238613)
Observations: 100 trials, 61 failed
  first failure: trial 0, seed 12296874796435689872, with SCORES = (12 6 16 14)
    (<= (COUNT-IF (LAMBDA (SCORE) (> SCORE #)) SCORES) 1), with arguments 2 1
1. Hypothesis :LONG-LISTS: It can't handle more than 3 scores
   Prediction: (FAILS-WHEN (SCORES) (> (LENGTH SCORES) 3))
   Contradicted by observed trial 2 (SCORES = (20 16 14)), which failed: refuted
2. Hypothesis :ORDER: The best score comes before the second-best
   Prediction: (FAILS-WHEN (SCORES) (BEST-CAME-EARLY-P SCORES))
   Agrees with all 100 observations
   Experiment 1 on hypothesis 2: 100 new trials: 100 trials
     prediction held in all 100; it fails at most 3.0% of the time (95% bound): supported
Conclusion: :ORDER (2) supported
#<DIAGNOSIS AT-MOST-ONE-IS-HIGHER: 100 observations, 2 hypotheses>

* (in-package :cl-user)
#<PACKAGE "COMMON-LISP-USER">
```

Follow the steps, and you'll recognize every one of them.

*A claim.*  A test makes a claim about your code, and each run is an attempt to prove it wrong, with random scores, as in the last exercise.  Every trial starts from a number called a *seed*, so any one of them can be repeated exactly.  With the same seed, you should see the same scores that I did.

*A smaller example.*  `reduce-trial` takes the list that failed, and keeps removing things for as long as it goes on failing.  You did that by hand in Exercise 1.20.1.  The method is Zeller's, and it's called *delta debugging*.

*Two hypotheses.*  Each one comes with a prediction, which says when the test ought to fail.  Before any new experiment is done, the predictions are compared with the trials that you already have.  The first hypothesis doesn't agree with them, so it's *refuted*.  The second one does, and only then is it given a hundred new trials, which might have proved it wrong.  They didn't.

Look at how careful the conclusion is.  It says that the hypothesis is *supported*, and how sure of that you can be, but never that it's proven.  In the same way, a test that passes is only *corroborated*.  Scientists are careful like this for a good reason: no number of experiments can prove that you're right, but a single one can prove that you're wrong.  It's a healthy way to think about your programs, too.

To go further, read the library's own documentation, and then *The Debugging Book*, which is where many of these ideas are explained and built from scratch.

<ul class="pager">
  <li class="previous"><a href="/book/1-20-17-random-data/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-20-19-ldb/">Next &raquo;</a><li>
</ul>
