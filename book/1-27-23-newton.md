<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-27-00-logic-and-more-math/">Logic and Advanced Math</a></li>
  <li class="active">Newton's Method</li>
</ol>

## Exercise 1.27.23

# Newton's Method

Many problems come down to finding the argument that makes a function return zero.  The square root of 2, for example, is the number where `(- (* x x) 2)` is zero.  You can find it by guessing, and then improving the guess, and with the derivative, you can improve it very quickly.

From any starting point, the derivative tells you which way the curve is heading, and how steeply.  If you follow a straight line in that direction until it reaches zero, you will usually be a lot closer to the answer than you were before, and you can start again from there.  This is known as *Newton's method*.

### In the File

Add to the end of `calculus.lisp`:

```lisp
(define-condition zero-not-found (error)
  ((guess :initarg :guess :reader guess
          :documentation "The last guess before giving up."))
  (:documentation "Signalled when Newton's method doesn't reach a zero.")
  (:report (lambda (condition stream)
             (format stream "No zero found.  The last guess was ~A."
                     (guess condition)))))

(defun improve (function guess)
  "Return a better guess at where FUNCTION is zero, or NIL if it's flat."
  (let ((slope (funcall (derivative function) guess)))
    (if (zerop slope)
        nil
        (- guess (/ (funcall function guess) slope)))))

(defun find-zero (function guess &key (tolerance 1d-12) (limit 50))
  "Return a number where FUNCTION is within TOLERANCE of zero.
Start from GUESS, and signal ZERO-NOT-FOUND after LIMIT steps."
  (loop repeat limit
        when (<= (abs (funcall function guess)) tolerance)
          do (return guess)
        do (setf guess (or (improve function guess)
                           (error 'zero-not-found :guess guess)))
        finally (error 'zero-not-found :guess guess)))
```

### In the REPL

```lisp
(load "calculus.lisp")

(defun root-of-two (x)
  (- (* x x) 2))

(improve #'root-of-two 1)

(improve #'root-of-two 3/2)

(improve #'root-of-two 17/12)

(improve #'root-of-two 577/408)

(float 577/408 1d0)

(find-zero #'root-of-two 1d0)

(sqrt 2d0)

(find-zero #'root-of-two -1d0)

(find-zero #'cos 1d0)

(find-zero #'root-of-two 0d0)

(defun never-zero (x)
  (+ (* x x) 1))

(find-zero #'never-zero 2d0)

(defun restless (x)
  (+ (* x x x) (* -2 x) 2))

(float (improve #'restless 0) 1d0)

(float (improve #'restless 1) 1d0)
```

### What You Should See

```lisp
* (load "calculus.lisp")
T

* (defun root-of-two (x)
    (- (* x x) 2))
ROOT-OF-TWO

* (improve #'root-of-two 1)
3/2

* (improve #'root-of-two 3/2)
17/12

* (improve #'root-of-two 17/12)
577/408

* (improve #'root-of-two 577/408)
665857/470832

* (float 577/408 1d0)
1.4142156862745099d0

* (find-zero #'root-of-two 1d0)
1.4142135623730951d0

* (sqrt 2d0)
1.4142135623730951d0

* (find-zero #'root-of-two -1d0)
-1.4142135623730951d0

* (find-zero #'cos 1d0)
1.5707963267954843d0

* (find-zero #'root-of-two 0d0)
;; Error (ERROR): No zero found.  The last guess was 0.0d0.

* (defun never-zero (x)
    (+ (* x x) 1))
NEVER-ZERO

* (find-zero #'never-zero 2d0)
;; Error (ERROR): No zero found.  The last guess was -3.5677670464651414d0.

* (defun restless (x)
    (+ (* x x x) (* -2 x) 2))
RESTLESS

* (float (improve #'restless 0) 1d0)
1.0000000000005d0

* (float (improve #'restless 1) 1d0)
9.99999999999d-13
```

Starting from 1, the guesses are 3/2, 17/12, and 577/408, and the last of these is already within a few millionths of the square root of 2.  Once a guess is close, the number of correct digits roughly doubles with every step.

These guesses are too close together to see in a graph, so this one starts from 3 instead:

<picture>![The curve of root-of-two, with a straight line from the curve at 3 down to zero at 11/6, and another from the curve at 11/6 down to zero at 193/132](/static/img/1-27-23-newton.svg)</picture>

From each guess, you go up to the curve, and then follow the straight line back down to zero, to find the next one.

A function can be zero in more than one place, and the one you find depends on where you start.  From -1, you get the negative square root instead.

There are several ways for this to fail, so `find-zero` limits the number of steps, and signals a condition of its own, with the last guess in it.  At 0, the curve for `root-of-two` is flat, and a flat line never reaches zero, no matter how far you follow it.  `never-zero` is never zero, and the guesses jump around without settling down.

`restless` is the most surprising of the three.  It does have a zero, but from 0, the next guess is very nearly 1, and from 1, the next guess is very nearly 0, so without a limit, it would go back and forth between them forever:

<picture>![The curve of restless, which crosses zero to the left of -1, with a straight line from the curve at 0 down to 1, and another from the curve at 1 down to 0](/static/img/1-27-23-restless.svg)</picture>

The real zero is far to the left, on the other side of the hill.  A good starting point makes all the difference, and a rough sketch of the curve is often the best way to find one.

<ul class="pager">
  <li class="previous"><a href="/book/1-27-22-areas/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-27-24-symbolic/">Next &raquo;</a><li>
</ul>
