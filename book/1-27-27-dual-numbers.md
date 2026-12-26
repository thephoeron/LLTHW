<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-27-00-logic-and-more-math/">Logic and Advanced Math</a></li>
  <li class="active">Automatic Differentiation</li>
</ol>

## Extra Credit Exercise 1.27.27

# Automatic Differentiation

You have now seen two ways to calculate a derivative.  The numerical derivative works with any function, but it's only approximate, and the symbolic derivative is exact, but it needs the function as an S-Expression, written with operators it has rules for.  *Automatic differentiation* is a third way, which is both exact and works with ordinary functions.

The idea is to carry the differential along with every number.  Each value is paired with the rate at which it's changing, and each arithmetic function calculates both at the same time.  These pairs are called *dual numbers*.

### In the File

Create `dual.lisp`:

```lisp
(defun dual (value &optional (rate 0))
  "Return a dual number, made of VALUE and the RATE at which it changes."
  (cons value rate))

(defun as-dual (x)
  "Return X as a dual number.  An ordinary number doesn't change."
  (if (consp x) x (dual x)))

(defun d+ (x y)
  "Return the sum of X and Y, which can be dual numbers."
  (destructuring-bind ((x . dx) (y . dy)) (list (as-dual x) (as-dual y))
    (dual (+ x y) (+ dx dy))))

(defun d* (x y)
  "Return the product of X and Y, which can be dual numbers."
  (destructuring-bind ((x . dx) (y . dy)) (list (as-dual x) (as-dual y))
    (dual (* x y) (+ (* dx y) (* x dy)))))

(defun d-sin (x)
  "Return the sine of X, which can be a dual number."
  (destructuring-bind (x . dx) (as-dual x)
    (dual (sin x) (* dx (cos x)))))

(defun slope (function x)
  "Return the derivative at X of FUNCTION, which uses dual arithmetic."
  (cdr (as-dual (funcall function (dual x 1)))))
```

### In the REPL

```lisp
(load "dual.lisp")

(d* (dual 3 1) (dual 3 1))

(defun square (x)
  (d* x x))

(slope #'square 3)

(slope (lambda (x) (d+ (d* 5 x) 7)) 100)

(defun power (x n)
  "Multiply X by itself N times, with a loop."
  (let ((result 1))
    (dotimes (i n result)
      (setf result (d* result x)))))

(slope (lambda (x) (power x 3)) 2)

(slope (lambda (x) (power x 100)) 1)

(defun wave (x)
  (d-sin (d* x x)))

(slope #'wave 2d0)

(* 2 2d0 (cos 4d0))

(defun careless (x)
  (* x x))

(slope #'careless 3)
```

### What You Should See

```lisp
* (load "dual.lisp")
T

* (d* (dual 3 1) (dual 3 1))
(9 . 6)

* (defun square (x)
    (d* x x))
SQUARE

* (slope #'square 3)
6

* (slope (lambda (x) (d+ (d* 5 x) 7)) 100)
5

* (defun power (x n)
    "Multiply X by itself N times, with a loop."
    (let ((result 1))
      (dotimes (i n result)
        (setf result (d* result x)))))
POWER

* (slope (lambda (x) (power x 3)) 2)
12

* (slope (lambda (x) (power x 100)) 1)
100

* (defun wave (x)
    (d-sin (d* x x)))
WAVE

* (slope #'wave 2d0)
-2.6145744834544478d0

* (* 2 2d0 (cos 4d0))
-2.6145744834544478d0

* (defun careless (x)
    (* x x))
CARELESS

* (slope #'careless 3)
;; Error (TYPE-ERROR): The value (3 . 1) is not of type NUMBER
```

When you pass a function the dual number of 3 and 1, you are telling it that its argument is 3, and changing at a rate of 1.  Every step along the way calculates its own rate from the rates of its arguments, using the same rules as `derive`, and by the end, you have the derivative at that point, along with the value of the function.

`power` contains a loop, which `derive` would have no way to deal with.  A dual number simply goes around the loop with everything else, and it would work just as well with a conditional, or a call to another function.

The limitation is that the function has to use arithmetic that understands dual numbers.  The ordinary `*` only accepts numbers, so `careless` signals an error.  In Part Two, you will learn how to define generic functions that work on any type of object, which is how most libraries for this get around the problem.

Automatic differentiation is what makes it practical to train a neural network.  A large one can have billions of numbers to adjust, and the derivative tells you which way to adjust each of them.  Libraries for machine learning usually carry the rates backwards, from the result to the arguments, which is much faster when there are many arguments and only one result, but it's the same idea.

<ul class="pager">
  <li class="previous"><a href="/book/1-27-26-together/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-27-28-magicl/">Next &raquo;</a><li>
</ul>
