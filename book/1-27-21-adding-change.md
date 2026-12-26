<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-27-00-logic-and-more-math/">Logic and Advanced Math</a></li>
  <li class="active">Adding Up Change</li>
</ol>

## Exercise 1.27.21

# Adding Up Change

If you know how much a quantity changes at every step along the way, you can add up the changes, and find out how much it has changed in total.  This is the other half of calculus, and it's the reverse of the half you have just seen.

### In the File

Add to the end of `calculus.lisp`:

```lisp
(defun total-change (function start end steps)
  "Add up the changes in FUNCTION from START to END."
  (loop with dx = (/ (- end start) steps)
        repeat steps
        for x = start then (+ x dx)
        sum (change function x dx)))

(defun total-differential (derivative start end steps)
  "Add up the differentials of a function from START to END.
DERIVATIVE is the derivative of the function."
  (loop with dx = (/ (- end start) steps)
        repeat steps
        for x = start then (+ x dx)
        sum (* (funcall derivative x) dx)))
```

### In the REPL

```lisp
(load "calculus.lisp")

(defun square (x)
  (* x x))

(loop for x from 0 to 2
      collect (change #'square x 1))

(total-change #'square 0 3 3)

(total-change #'square 0 3 1000)

(- (square 3) (square 0))

(defun twice (x)
  (* 2 x))

(loop for steps in '(3 30 300 3000)
      collect (total-differential #'twice 0 3 steps))

(loop for steps in '(3 30 300 3000)
      collect (- 9 (total-differential #'twice 0 3 steps)))

(total-differential #'cos 0d0 (/ pi 2) 100000)

(- (sin (/ pi 2)) (sin 0))
```

### What You Should See

```lisp
* (load "calculus.lisp")
T

* (defun square (x)
    (* x x))
SQUARE

* (loop for x from 0 to 2
        collect (change #'square x 1))
(1 3 5)

* (total-change #'square 0 3 3)
9

* (total-change #'square 0 3 1000)
9

* (- (square 3) (square 0))
9

* (defun twice (x)
    (* 2 x))
TWICE

* (loop for steps in '(3 30 300 3000)
        collect (total-differential #'twice 0 3 steps))
(6 87/10 897/100 8997/1000)

* (loop for steps in '(3 30 300 3000)
        collect (- 9 (total-differential #'twice 0 3 steps)))
(3 3/10 3/100 3/1000)

* (total-differential #'cos 0d0 (/ pi 2) 100000)
1.0000078539607593d0

* (- (sin (/ pi 2)) (sin 0))
1.0d0
```

No matter how many steps you divide it into, the total change in `square` from 0 to 3 is always exactly 9.  Each change is the difference between one value and the next, so when you add them together, every value in between is added once and subtracted once, and all of them cancel out.  Only the last value and the first are left.

The graph on the left shows the three changes, stacked on top of each other like stairs:

<picture>![On the left, the curve of square with changes of 1, 3 and 5, which add up to 9.  On the right, the same curve, with the totals of 3 and of 30 differentials, which end at 6 and at 8.7](/static/img/1-27-21-totals.svg)</picture>

In the second half of the example, and in the graph on the right, you are using much less information.  `total-differential` knows nothing about `square`, but only its derivative, which is `twice`, and it adds up the differentials in place of the actual changes.  At each step, it leaves out the remainder from Exercise 1.27.19, and since the remainders shrink faster than the steps do, the total of all of them shrinks to nothing as well.  With ten times as many steps, the error is ten times smaller, and with thirty steps, the line is already difficult to tell apart from the curve.

This is the *fundamental theorem of calculus*: when you add up the derivative of a function in small enough steps, you get back the total change in the function itself.  It works in the same way for `cos`, which is the derivative of `sin`.  If you know the speed of a ship at every moment, for example, you can find out how far it has travelled, without ever having measured its position.

The cancelling out in the middle, with only the two ends remaining, turns out to be a very general idea.  In more advanced mathematics, the differential becomes a *differential form*, which can be added up along a curve, across a surface, or throughout a volume, and *Stokes' theorem* says that the total change inside a region always depends on nothing but its boundary.  What you have here is the simplest case, where the region is a line, and its boundary is a pair of points.

<ul class="pager">
  <li class="previous"><a href="/book/1-27-20-derivatives/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-27-22-areas/">Next &raquo;</a><li>
</ul>
