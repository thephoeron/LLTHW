<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-01-00-programming-paradigms/">Programming Paradigms</a></li>
  <li class="active">Probabilistic Programming</li>
</ol>

## Exercise 2.1.22

# Probabilistic Programming


In *probabilistic programming*, a value can be uncertain: instead of a number, a variable holds a *distribution*, every value it might have and how likely each one is.  You write the program as if the values were ordinary, and the system works out the distribution of the result.  It's the frame behind modern statistics and much of machine learning, and its simplest form is small enough to write in a few lines.

Here a distribution is an association list of values and their probabilities.  `die` is a fair die, and `combine` applies a function to every pair of values from two distributions, multiplying their probabilities, and adding together the probabilities of results that come out the same.  Because the probabilities are ratios, every answer is exact.

### In the REPL

```lisp
(defun die (sides)
  "Return the distribution of a fair die with SIDES sides."
  (loop for side from 1 to sides
        collect (cons side (/ 1 sides))))

(defun combine (function first second)
  "Return the distribution of FUNCTION applied to a value from FIRST and a
value from SECOND, chosen independently."
  (let ((result '()))
    (loop for (a . p) in first
          do (loop for (b . q) in second
                   do (let* ((value (funcall function a b))
                             (entry (assoc value result)))
                        (if entry
                            (incf (cdr entry) (* p q))
                            (push (cons value (* p q)) result)))))
    (sort result #'< :key #'car)))

(defun probability (predicate distribution)
  "Return the probability that a value from DISTRIBUTION satisfies PREDICATE."
  (loop for (value . p) in distribution
        when (funcall predicate value)
          sum p))

(defparameter *two-dice* (combine #'+ (die 6) (die 6)))

*two-dice*

(probability (lambda (total) (= total 7)) *two-dice*)

(probability (lambda (total) (>= total 10)) *two-dice*)

(reduce #'+ *two-dice* :key #'cdr)
```

### What You Should See

```lisp
* (defun die (sides)
    "Return the distribution of a fair die with SIDES sides."
    (loop for side from 1 to sides
          collect (cons side (/ 1 sides))))
DIE

* (defun combine (function first second)
    "Return the distribution of FUNCTION applied to a value from FIRST and a
value from SECOND, chosen independently."
    (let ((result '()))
      (loop for (a . p) in first
            do (loop for (b . q) in second
                     do (let* ((value (funcall function a b))
                               (entry (assoc value result)))
                          (if entry
                              (incf (cdr entry) (* p q))
                              (push (cons value (* p q)) result)))))
      (sort result #'< :key #'car)))
COMBINE

* (defun probability (predicate distribution)
    "Return the probability that a value from DISTRIBUTION satisfies PREDICATE."
    (loop for (value . p) in distribution
          when (funcall predicate value)
            sum p))
PROBABILITY

* (defparameter *two-dice* (combine #'+ (die 6) (die 6)))
*TWO-DICE*

* *two-dice*
((2 . 1/36) (3 . 1/18) (4 . 1/12) (5 . 1/9) (6 . 5/36) (7 . 1/6) (8 . 5/36)
 (9 . 1/9) (10 . 1/12) (11 . 1/18) (12 . 1/36))

* (probability (lambda (total) (= total 7)) *two-dice*)
1/6

* (probability (lambda (total) (>= total 10)) *two-dice*)
1/6

* (reduce #'+ *two-dice* :key #'cdr)
1
```

The distribution of two dice comes out exactly: one chance in 36 of a 2, six in 36, or 1/6, of a 7, and so on back down to 1/36 for a 12.  `probability` adds up the chances of the values that satisfy a test, so a total of at least 10 has a probability of 1/6 too, three ways to make 10, two to make 11 and one to make 12.  The last form checks the one thing every distribution must satisfy: the probabilities add up to exactly 1.

`combine` is what makes this a frame rather than a calculation.  It takes any function on ordinary values and lifts it to distributions, so `#'+` could just as well be `#'max`, or a function that scores a hand of cards, and the code that uses the distributions never has to think about the probabilities.  Exact enumeration like this stops working when there are too many combinations to list, and that's where real probabilistic languages use sampling and inference instead.  Chapter 2.18 covers probabilistic programming in full: distributions as a monad, sampling, conditioning on what you've observed, and a small probabilistic language of your own.

<ul class="pager">
  <li class="previous"><a href="/book/2-01-21-constraints/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-01-23-arrays/">Next &raquo;</a><li>
</ul>
