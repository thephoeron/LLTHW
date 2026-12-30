<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-27-00-logic-and-more-math/">Logic and Advanced Math</a></li>
  <li class="active">Derivatives</li>
</ol>

## Exercise 1.27.20

# Derivatives

In the last exercise, you already knew the number to multiply `dx` by.  To find it for yourself, you can divide the change in the function by the change in its argument, and see what happens as `dx` becomes smaller.

This is how Newton did it.  He imagined a quantity flowing from one value to the next, and called the speed of its flow a *fluxion*.  To compare the fluxions of `x` and a power of `x`, he let `x` flow on to a slightly larger value, compared the two changes as a ratio, and then let the changes vanish.  He called what the ratio was closing in on the *ultimate ratio*, and today, we call it the *limit*.

### In the File

Add to the end of `calculus.lisp`:

```lisp
(defun ratio-of-change (function x dx)
  "Return the change in FUNCTION at X, divided by the change in X."
  (/ (change function x dx) dx))

(defun derivative (function &key (dx 1/1000000))
  "Return a function for the approximate derivative of FUNCTION.
It uses the change from DX before its argument to DX after it."
  (lambda (x)
    (ratio-of-change function (- x dx) (* 2 dx))))
```

### In the REPL

```lisp
(load "calculus.lisp")

(defun square (x)
  (* x x))

(defun cube (x)
  (* x x x))

(loop for dx in '(1 1/10 1/100 1/1000)
      collect (ratio-of-change #'square 3 dx))

(funcall (derivative #'square) 3)

(mapcar (derivative #'square) '(0 1 2 3 4))

(funcall (derivative #'cube) 2)

(funcall (derivative (derivative #'cube)) 2)

(funcall (derivative #'sin) 0d0)

(loop for dx in '(1d-1 1d-4 1d-8 1d-12 1d-15 1d-17)
      collect (ratio-of-change #'exp 0d0 dx))

(ratio-of-change #'abs 0 1/1000)

(ratio-of-change #'abs 0 -1/1000)

(funcall (derivative #'abs) 0)
```

### What You Should See

```lisp
* (load "calculus.lisp")
T

* (defun square (x)
    (* x x))
SQUARE

* (defun cube (x)
    (* x x x))
CUBE

* (loop for dx in '(1 1/10 1/100 1/1000)
        collect (ratio-of-change #'square 3 dx))
(7 61/10 601/100 6001/1000)

* (funcall (derivative #'square) 3)
6

* (mapcar (derivative #'square) '(0 1 2 3 4))
(0 2 4 6 8)

* (funcall (derivative #'cube) 2)
12000000000001/1000000000000

* (funcall (derivative (derivative #'cube)) 2)
12

* (funcall (derivative #'sin) 0d0)
0.9999999999998334d0

* (loop for dx in '(1d-1 1d-4 1d-8 1d-12 1d-15 1d-17)
        collect (ratio-of-change #'exp 0d0 dx))
(1.0517091807564771d0 1.000050001667141d0 0.999999993922529d0
 1.000088900582341d0 1.1102230246251565d0 0.0d0)

* (ratio-of-change #'abs 0 1/1000)
1

* (ratio-of-change #'abs 0 -1/1000)
-1

* (funcall (derivative #'abs) 0)
0
```

The ratios are closing in on 6, and since you know from the last exercise that what's left over is exactly `dx`, you can be certain that they get as close to 6 as you like.  This number is the *derivative* of the function at that point.  It's a rate of change, and when you draw the function as a curve, it's also the slope of the curve.  If you draw a straight line through the two points on the curve that each ratio compares, starting with a `dx` of 2 so that the lines are far enough apart to see, it looks like this:

<picture>![The curve of square, with straight lines from the point at 3 through the points at 5 and at 4, and a third line that touches the curve at 3](/static/img/1-27-20-secants.svg)</picture>

Each of the blue lines starts from the point at 3, and its slope is the ratio for that `dx`.  As `dx` becomes smaller, the second point slides back along the curve towards the first, and the line turns towards the orange one, which only touches the curve at 3, and has the derivative as its slope.

A function has a derivative at every point where this works, so the derivative is itself a function.  `derivative` returns it as a closure, which you can call, pass to `mapcar`, or pass to `derivative` again, for the rate at which the rate of change is changing.  From the results for `square`, you can see that its derivative is twice its argument.

By measuring the change from a little before `x` to a little after it, `derivative` gets much closer than it would by starting at `x` itself.  For `square`, the errors on the two sides cancel out completely, and the result is exact.  For `cube`, there is still a remainder, but it's only a trillionth.

With floats, a smaller step isn't always better.  The derivative of `exp` at 0 is 1, and the results improve at first, but then get worse, because subtracting two numbers that are almost the same leaves you with little more than their rounding errors.  In the last one, `dx` is so small that adding it changes nothing at all.

Some functions have no derivative at certain points.  `abs` has a sharp corner at 0, where the ratio is 1 on one side, and -1 on the other, so there is no single number for it to close in on.  `derivative` isn't able to notice this, and returns 0, the average of the two.  It gives you the right answer for any smooth curve, but it's up to you to know whether you have one.

<ul class="pager">
  <li class="previous"><a href="/book/1-27-19-change/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-27-21-adding-change/">Next &raquo;</a><li>
</ul>
