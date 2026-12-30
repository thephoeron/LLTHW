<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-28-00-number-theory/">Number Theory</a></li>
  <li class="active">Elliptic Curves</li>
</ol>

## Exercise 1.28.19

# Elliptic Curves

An *elliptic curve* is the set of points where `y` squared equals `x` cubed plus `a` times `x` plus `b`, for some fixed numbers `a` and `b`.  Despite the name, it has nothing to do with ellipses, apart from a long and complicated history.  What makes it remarkable is that you can add two of its points together, and get a third.

The rule is easiest to see on a graph.  Draw a straight line through the two points, and it crosses the curve in exactly one more place, because the equation is a cubic, and a cubic with two known roots has exactly one more.  Reflect that point in the `x` axis, and you have the sum.  To add a point to itself, you use the line that just touches the curve there, with the slope from the derivative, as in Exercise 1.27.20.  When the line is vertical, it never meets the curve again, so the sum is a special point that you can think of as being infinitely far away, and which acts as zero.

The formulas for the slope and the new point only use addition, multiplication and division, so they work in a prime modulus just as well, with the inverse from Exercise 1.28.7 for the division.  Lisp's exact ratios mean that one function can do both: without a modulus, it divides with `/`, and with one, it uses `inverse-mod`.  To multiply a point by a large number, you use the same doubling as `power-mod`, with additions in place of multiplications.

### In the File

Add to the end of `factors.lisp`:

```lisp
(defun curve-add (p q a &optional modulus)
  "Return the sum of the points P and Q on the curve y^2 = x^3 + Ax + B,
modulo MODULUS if there is one.  NIL is the point at infinity."
  (flet ((divide (x y)
           (if modulus
               (mod (* x (inverse-mod y modulus)) modulus)
               (/ x y)))
         (same (x y)
           (if modulus
               (zerop (mod (- x y) modulus))
               (= x y))))
    (cond ((null p) q)
          ((null q) p)
          (t (destructuring-bind ((x1 y1) (x2 y2)) (list p q)
               (if (and (same x1 x2) (same y1 (- y2)))
                   nil
                   (let* ((slope (if (same x1 x2)
                                     (divide (+ (* 3 x1 x1) a) (* 2 y1))
                                     (divide (- y2 y1) (- x2 x1))))
                          (x3 (- (* slope slope) x1 x2))
                          (y3 (- (* slope (- x1 x3)) y1)))
                     (if modulus
                         (list (mod x3 modulus) (mod y3 modulus))
                         (list x3 y3)))))))))

(defun curve-multiply (k point a &optional modulus)
  "Return POINT added to itself K times, on the curve with coefficient A."
  (loop with result = nil
        while (plusp k)
        do (when (oddp k)
             (setf result (curve-add result point a modulus)))
           (setf point (curve-add point point a modulus)
                 k (ash k -1))
        finally (return result)))
```

Add to the exports in `package.lisp`:

```lisp
#:curve-add #:curve-multiply
```

### In the REPL

```lisp
(ql:quickload "number-theory" :silent t)

(in-package :number-theory)

(defun on-curve-p (point a b)
  "Return true if POINT is on the curve y^2 = x^3 + Ax + B."
  (destructuring-bind (x y) point
    (= (* y y) (+ (* x x x) (* a x) b))))

(on-curve-p '(3 5) -1 1)

(curve-add '(0 1) '(3 5) -1)

(on-curve-p '(-11/9 17/27) -1 1)

(curve-add '(0 1) '(0 -1) -1)

(curve-add '(3 6) '(3 6) 2 97)

(loop for k from 1 to 6
      collect (curve-multiply k '(3 6) 2 97))

(1+ (loop for x below 97
          sum (loop for y below 97
                    count (= (mod (* y y) 97)
                             (mod (+ (* x x x) (* 2 x) 3) 97)))))
```

### What You Should See

```lisp
* (ql:quickload "number-theory" :silent t)
("number-theory")

* (in-package :number-theory)
#<PACKAGE "NUMBER-THEORY">

* (defun on-curve-p (point a b)
    "Return true if POINT is on the curve y^2 = x^3 + Ax + B."
    (destructuring-bind (x y) point
      (= (* y y) (+ (* x x x) (* a x) b))))
ON-CURVE-P

* (on-curve-p '(3 5) -1 1)
T

* (curve-add '(0 1) '(3 5) -1)
(-11/9 17/27)

* (on-curve-p '(-11/9 17/27) -1 1)
T

* (curve-add '(0 1) '(0 -1) -1)
NIL

* (curve-add '(3 6) '(3 6) 2 97)
(80 10)

* (loop for k from 1 to 6
        collect (curve-multiply k '(3 6) 2 97))
((3 6) (80 10) (80 87) (3 91) NIL (3 6))

* (1+ (loop for x below 97
            sum (loop for y below 97
                      count (= (mod (* y y) 97)
                               (mod (+ (* x x x) (* 2 x) 3) 97)))))
100
```

On the curve `y` squared equals `x` cubed minus `x` plus 1, the points (0, 1) and (3, 5) add up to (-11/9, 17/27), and exact ratios keep every step of the calculation exact.  On a graph, the line through the two points meets the curve again at (-11/9, -17/27), and the sum is its reflection:

<picture>![The curve y squared equals x cubed minus x plus 1, with a straight line through the points (0, 1) and (3, 5) that meets the curve again below the x axis, and the reflection of that third point above the axis](/static/img/1-28-19-curve.svg)</picture>

Adding a point to its own reflection gives `NIL`, the point at infinity, since the line through them is vertical.

Modulo 97, the curve `y` squared equals `x` cubed plus 2`x` plus 3 is no longer a curve, but a scattering of points, and the arithmetic still works.  The multiples of (3, 6) go round in a cycle of length 5, back to the point at infinity and around again.  Counting every point, along with the point at infinity, gives you 100, which is close to 97 + 1, but not equal to it.  In 1933, Helmut Hasse proved that the count is always within twice the square root of the prime of `p` + 1, and the exact number changes from one curve to the next, which is the key to the next exercise.

<ul class="pager">
  <li class="previous"><a href="/book/1-28-18-rho/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-28-20-lenstra/">Next &raquo;</a><li>
</ul>
