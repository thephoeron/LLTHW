<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-08-00-series/">Series, Generators, and Gatherers</a></li>
  <li class="active">When Fusion Fails</li>
</ol>

## Exercise 2.8.11

# When Fusion Fails


Series can only fuse an expression whose data flow it can see and arrange in one loop.  Its manual lists the restrictions, and three are easy to break.  A series passed through something Series can't follow, such as a global variable or an ordinary function, has to exist as a real series object.  A series used in two places where one of the uses is *off-line*, consuming elements at its own pace, like `choose-if`, and then combined with the other use, makes a *constraint cycle* that no single loop can satisfy.  And a function that returns a series, but wasn't declared for Series, as the next exercise does, hides its insides.

When an expression breaks a restriction, Series prints a warning at compile time, explaining which data flow it couldn't handle, and then runs the expression without fusing it, building real series objects, which is slower but gives the same answer.

### In the REPL

```lisp
(ql:quickload "series" :silent t)

(load "sisu.lisp")

(in-package :sisu)

(let ((x (scan (list 1 2 3 4))))
  (collect (#M+ x (choose-if #'oddp x))))

(cl:defun plain-squares (numbers)
  "Return the series of the squares of NUMBERS, a series, without telling Series."
  (#M(lambda (n) (* n n)) numbers))

(collect-sum (plain-squares (scan (list 1 2 3))))

(defparameter *readings* (scan (list 1 2 3))
  "A series kept in a global variable.")

(collect-sum *readings*)
```

### What You Should See

```lisp
* (ql:quickload "series" :silent t)
("series")

* (load "sisu.lisp")
T

* (in-package :sisu)
#<PACKAGE "SISU">

* (let ((x (scan (list 1 2 3 4))))
    (collect (#M+ x (choose-if #'oddp x))))
(2 5)

* (cl:defun plain-squares (numbers)
    "Return the series of the squares of NUMBERS, a series, without telling Series."
    (#M(lambda (n) (* n n)) numbers))
PLAIN-SQUARES

* (collect-sum (plain-squares (scan (list 1 2 3))))
14

* (defparameter *readings* (scan (list 1 2 3))
    "A series kept in a global variable.")
*READINGS*

* (collect-sum *readings*)
6
```

All three give the right answers, but at the REPL, each prints a warning before its result.  The first is a constraint cycle: Series reports that the cycle "passes through the off-line input" of `choose-if`, because `x` feeds both `choose-if`, which takes elements at its own pace, and `#M+`, which takes them in step, and the two are combined again, so no one loop can keep them in step.  The result pairs the first element of `x` with the first odd element, and the second with the second, giving 2 and 5.

The second warning is a *restriction violation*: series to non-series data flow, because `plain-squares` was defined with the standard `defun`, written here as `cl:defun` since `defun` in this package is Series' own, and so the expression has to pass a real series to it.  The third is non-series to series data flow: `*readings*` is a variable, and Series can't see where its value came from.  The warnings are long, with the offending expression printed in full, which is why they're described here rather than shown.

The rule they add up to is simple: keep a series expression in one place, from scanner to collector, and give names to series only with Series' `let`, inside the expression.  When you see a Series warning, the code still works; it's telling you where the performance went.

<ul class="pager">
  <li class="previous"><a href="/book/2-08-10-optimizable/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-08-12-defining/">Next &raquo;</a><li>
</ul>
