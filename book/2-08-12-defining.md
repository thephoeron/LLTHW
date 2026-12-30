<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-08-00-series/">Series, Generators, and Gatherers</a></li>
  <li class="active">Defining Your Own Series Functions</li>
</ol>

## Exercise 2.8.12

# Defining Your Own Series Functions


A function that takes or returns series can be fused into the expressions that call it, if Series can see inside it.  That takes two things.  The function has to be defined with Series' `defun`, which is the `defun` in the `sisu` package, and it has to declare `(optimizable-series-function)`.  Then Series stores the function's definition, and when it compiles an expression that calls it, it expands the call in place, as if it were a macro, and fuses the result with the rest.

The definition can be any series expression, so new series functions are usually built from old ones.

### In the REPL

```lisp
(ql:quickload "series" :silent t)

(load "sisu.lisp")

(in-package :sisu)

(defun squares (numbers)
  "Return the series of the squares of NUMBERS, a series."
  (declare (optimizable-series-function))
  (#M(lambda (n) (* n n)) numbers))

(defun odd-elements (numbers)
  "Return the odd elements of NUMBERS, a series."
  (declare (optimizable-series-function))
  (choose-if #'oddp numbers))

(collect-sum (squares (odd-elements (scan-range :from 1 :upto 9))))

(macroexpand '(collect-sum (squares (odd-elements (scan-range :from 1 :upto 9)))))

(defun total-tonnage (manifest)
  "Return the total tonnage of MANIFEST, a list of (cargo . tonnes)."
  (collect-sum (#Mcdr (scan manifest))))

(total-tonnage '(("rugs" . 40) ("spices" . 12)))
```

### What You Should See

```lisp
* (ql:quickload "series" :silent t)
("series")

* (load "sisu.lisp")
T

* (in-package :sisu)
#<PACKAGE "SISU">

* (defun squares (numbers)
    "Return the series of the squares of NUMBERS, a series."
    (declare (optimizable-series-function))
    (#M(lambda (n) (* n n)) numbers))
SQUARES

* (defun odd-elements (numbers)
    "Return the odd elements of NUMBERS, a series."
    (declare (optimizable-series-function))
    (choose-if #'oddp numbers))
ODD-ELEMENTS

* (collect-sum (squares (odd-elements (scan-range :from 1 :upto 9))))
165

* (macroexpand '(collect-sum (squares (odd-elements (scan-range :from 1 :upto 9)))))
(COMMON-LISP:LET* ((#:NUMBERS-1529 (SERIES::COERCE-MAYBE-FOLD (- 1 1) 'NUMBER))
                   #:ITEMS-1521
                   (#:SUM-1520 0))
  (DECLARE (TYPE NUMBER #:NUMBERS-1529)
           (TYPE NUMBER #:SUM-1520))
  (TAGBODY
   #:LL-1533
    (SETQ #:NUMBERS-1529
            (+ #:NUMBERS-1529 (SERIES::COERCE-MAYBE-FOLD 1 'NUMBER)))
    (IF (> #:NUMBERS-1529 9)
        (GO SERIES::END))
    (IF (NOT (ODDP #:NUMBERS-1529))
        (GO #:LL-1533))
    (SETQ #:ITEMS-1521 ((LAMBDA (N) (* N N)) #:NUMBERS-1529))
    (SETQ #:SUM-1520 (+ #:SUM-1520 #:ITEMS-1521))
    (GO #:LL-1533)
   SERIES::END)
  #:SUM-1520)
T

* (defun total-tonnage (manifest)
    "Return the total tonnage of MANIFEST, a list of (cargo . tonnes)."
    (collect-sum (#Mcdr (scan manifest))))
TOTAL-TONNAGE

* (total-tonnage '(("rugs" . 40) ("spices" . 12)))
52
```

`squares` and `odd-elements` are series functions of your own, each one line of series code, and the expression that combines them gives 165 again.  The expansion is the same kind of single loop as in Exercise 2.8.10, with no calls to `squares` or `odd-elements` left in it: Series expanded both in place before it fused the expression.

`total-tonnage` takes a list and returns a number, so it isn't a series function at all, but it has a series expression inside it, which Series fuses when it compiles the function.  Most code that uses Series looks like this: ordinary functions on the outside, with a series expression in the middle.

The last exercise showed the counterexample: the same `squares` defined with `cl:defun` and no declaration works, but forces Series to build real series objects every time it's called, and warns about it.  Declaring a function optimizable is a promise that it's made only of things Series can fuse; for a function that needs something more, the next exercise writes one from scratch.

<ul class="pager">
  <li class="previous"><a href="/book/2-08-11-fusion-fails/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-08-13-producing/">Next &raquo;</a><li>
</ul>
