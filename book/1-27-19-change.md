<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-27-00-logic-and-more-math/">Logic and Advanced Math</a></li>
  <li class="active">Quantities of Change</li>
</ol>

## Exercise 1.27.19

# Quantities of Change

Calculus is the mathematics of change, and was discovered in the 17th century by two people who were working separately, Isaac Newton and Gottfried Wilhelm Leibniz.  Newton was the first to work it out, in terms of quantities that flow over time, and Leibniz was the first to publish, in terms of small differences between one value and the next.  We will be using both of their ideas, starting with something that you can calculate with ordinary arithmetic, which is how much the result of a function changes when you change its argument by a small amount.

### In the File

Create `calculus.lisp`:

```lisp
(defun change (function x dx)
  "Return the change in FUNCTION at X, when X changes by DX."
  (- (funcall function (+ x dx))
     (funcall function x)))

(defun remainder (function x dx slope)
  "Return the part of the change in FUNCTION that isn't SLOPE times DX."
  (- (change function x dx)
     (* slope dx)))
```

### In the REPL

```lisp
(load "calculus.lisp")

(defun square (x)
  (* x x))

(change #'square 3 1/10)

(defparameter *steps* '(1 1/10 1/100 1/1000))

(loop for dx in *steps*
      collect (change #'square 3 dx))

(loop for dx in *steps*
      collect (remainder #'square 3 dx 6))

(loop for dx in *steps*
      collect (/ (remainder #'square 3 dx 6) dx))

(loop for dx in *steps*
      collect (/ (remainder #'square 3 dx 5) dx))

(loop for dx in *steps*
      collect (/ (remainder #'square 10 dx 20) dx))

(defun cube (x)
  (* x x x))

(loop for dx in *steps*
      collect (/ (remainder #'cube 2 dx 12) dx))
```

### What You Should See

```lisp
* (load "calculus.lisp")
T

* (defun square (x)
    (* x x))
SQUARE

* (change #'square 3 1/10)
61/100

* (defparameter *steps* '(1 1/10 1/100 1/1000))
*STEPS*

* (loop for dx in *steps*
        collect (change #'square 3 dx))
(7 61/100 601/10000 6001/1000000)

* (loop for dx in *steps*
        collect (remainder #'square 3 dx 6))
(1 1/100 1/10000 1/1000000)

* (loop for dx in *steps*
        collect (/ (remainder #'square 3 dx 6) dx))
(1 1/10 1/100 1/1000)

* (loop for dx in *steps*
        collect (/ (remainder #'square 3 dx 5) dx))
(2 11/10 101/100 1001/1000)

* (loop for dx in *steps*
        collect (/ (remainder #'square 10 dx 20) dx))
(1 1/10 1/100 1/1000)

* (defun cube (x)
    (* x x x))
CUBE

* (loop for dx in *steps*
        collect (/ (remainder #'cube 2 dx 12) dx))
(7 61/100 601/10000 6001/1000000)
```

The change in the argument is traditionally called *dx*, where the *d* stands for "difference".  Because we are using ratios, every one of these results is exact.

When you move away from 3 by `dx`, the change in `square` is always very close to 6 times `dx`.  By taking that part away with `remainder`, you can see exactly what is left, which is `dx` multiplied by itself.  When `dx` becomes ten times smaller, the remainder becomes a hundred times smaller, so even after you divide it by `dx`, it's still shrinking towards zero.

This only works for one number.  If you try 5 in place of 6, the remainder divided by `dx` closes in on 1, and any other number would leave something behind in the same way.  For `square` at 10, the right number is 20, and for `cube` at 2, it's 12.

So you can separate the change in a function into two parts, one that is in proportion to `dx`, and a remainder that shrinks faster than `dx` does.  The part in proportion to `dx` is called the *differential*.

For `square` at 3, with a `dx` of 1, the two parts look like this:

<picture>![The curve of square from 3 to 4, with a straight line that touches it at 3.  The change of 7 is divided into 6, up to the straight line, and 1, from there to the curve](/static/img/1-27-19-differential.svg)</picture>

When Leibniz published his method in 1684, he described it in much the same way: you may choose any `dx` you like, and the differential is the change you would get by following a straight line in the direction of the curve.  For a small enough step, the straight line is all you need.

<ul class="pager">
  <li class="previous"><a href="/book/1-27-18-inverses/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-27-20-derivatives/">Next &raquo;</a><li>
</ul>
