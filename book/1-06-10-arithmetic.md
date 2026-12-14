<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-06-00-math/">Numbers and Math</a></li>
  <li class="active">Arithmetic</li>
</ol>

## Exercise 1.6.10

# Arithmetic

The arithmetic functions `+`, `-`, `*`, and `/` work like any other Lisp function: the operator comes first, and it takes any number of arguments.  There are also two shortcuts, `1+` and `1-`, which add or subtract one.

Some of these functions do something special when you give them only one argument, or none at all.

### In the REPL

```lisp
(+ 1 1)

(+ 1 2 3 4)

(1+ 1)

(- 10 1 2)

(1- 1)

(- 5)

(+)

(*)

(/ 2)

(/ 10 2)

(/ 9 2)

(/ 1 0)
```

### What You Should See

```lisp
* (+ 1 1)
2

* (+ 1 2 3 4)
10

* (1+ 1)
2

* (- 10 1 2)
7

* (1- 1)
0

* (- 5)
-5

* (+)
0

* (*)
1

* (/ 2)
1/2

* (/ 10 2)
5

* (/ 9 2)
9/2

* (/ 1 0)
;; Error (DIVISION-BY-ZERO): arithmetic error DIVISION-BY-ZERO signalled Operation was (/ 1 0).
```

`+` adds up all of its arguments, and `-` subtracts all the others from the first.  `1+` and `1-` return a new number one higher or lower; they don't change anything, so `(1+ x)` leaves `x` as it was.  Given one argument, `-` negates it, so `(- 5)` is `-5`; that works on any number, including one stored in a variable, which the `-5` syntax can't do.  With no arguments at all, `+` returns `0` and `*` returns `1`, the numbers that leave a sum or a product unchanged.  And `/` with one argument returns its reciprocal, `1/2`.

Division returns an exact rational: `(/ 10 2)` is the integer `5`, but `(/ 9 2)` is the ratio `9/2`, not `4` or `4.5`.  The last form is a counterexample.  SBCL signals a `DIVISION-BY-ZERO` error when you divide by zero; the Standard says that `/` *might* signal this error, so don't count on it in every Lisp, and check your divisors instead.

<ul class="pager">
  <li class="previous"><a href="/book/1-06-09-complex/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-06-11-more-arithmetic/">Next &raquo;</a><li>
</ul>
