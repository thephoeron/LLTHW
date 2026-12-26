<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-27-00-logic-and-more-math/">Logic and Advanced Math</a></li>
  <li class="active">Exact Real Numbers</li>
</ol>

## Extra Credit Exercise 1.27.29

# Exact Real Numbers

Ratios are exact, but there are many numbers that can't be written as a ratio, including π and the square root of 2.  With floats, you have to settle for the first sixteen digits or so.  The `computable-reals` library takes a different approach, and represents a number by a function that can calculate as many of its digits as you ask for.

### In the REPL

```lisp
(ql:quickload "computable-reals" :silent t)

(defpackage :exactly
  (:use :cl)
  (:local-nicknames (:cr :computable-reals)))

(in-package :exactly)

pi

(cr:print-r cr:+pi-r+ 50)

(cr:print-r (cr:sqrt-r 2) 50)

(defparameter *root* (cr:sqrt-r 2))

(cr:print-r (cr:*r *root* *root*) 50)

(* (sqrt 2d0) (sqrt 2d0))

(cr:print-r (cr:sin-r cr:+pi-r+) 50)

(sin pi)

(- (+ 1d20 1) 1d20)

(cr:print-r (cr:-r (cr:+r (expt 10 20) *root*) (expt 10 20)) 20)

(in-package :cl-user)
```

### What You Should See

```lisp
* (ql:quickload "computable-reals" :silent t)
("computable-reals")

* (defpackage :exactly
    (:use :cl)
    (:local-nicknames (:cr :computable-reals)))
#<PACKAGE "EXACTLY">

* (in-package :exactly)
#<PACKAGE "EXACTLY">

* pi
3.141592653589793d0

* (cr:print-r cr:+pi-r+ 50)

+3.14159265358979323846264338327950288419716939937510...

* (cr:print-r (cr:sqrt-r 2) 50)

+1.41421356237309504880168872420969807856967187537695...

* (defparameter *root* (cr:sqrt-r 2))
*ROOT*

* (cr:print-r (cr:*r *root* *root*) 50)

+2.00000000000000000000000000000000000000000000000000...

* (* (sqrt 2d0) (sqrt 2d0))
2.0000000000000004d0

* (cr:print-r (cr:sin-r cr:+pi-r+) 50)

+0.00000000000000000000000000000000000000000000000000...

* (sin pi)
1.2246467991473532d-16

* (- (+ 1d20 1) 1d20)
0.0d0

* (cr:print-r (cr:-r (cr:+r (expt 10 20) *root*) (expt 10 20)) 20)

+1.41421356237309504880...

* (in-package :cl-user)
#<PACKAGE "COMMON-LISP-USER">
```

`print-r` prints a number to the number of digits you ask for, and then returns `NIL`.  The dots at the end are there to tell you that the number goes on, even when the rest of the digits happen to be zeros.

The names in this library end in `-r`, with functions such as `+r` and `*r` in place of `+` and `*`.  Each one returns a new number that remembers how it was made, and nothing is calculated until you ask for some digits, at which point the number asks for as many digits as it needs from the numbers it depends on.  This is how it avoids the rounding errors in the examples with floats, including the last pair, where a float isn't able to hold the difference between 10²⁰ and the number after it.

There is a price for this, beyond the extra time that it takes.  The square of the square root of 2 is 2, and you can see fifty digits that agree, but no number of digits is enough to prove that the rest of them do.  Asking whether two of these numbers are equal is a question that can't always be answered, no matter how the library is written, because if they are equal, the search for a difference between them never ends.  With exact real numbers, you can have as much precision as you want, but not a test for equality, and for most purposes, you are still better off with a tolerance, as in Exercise 1.27.10.

<ul class="pager">
  <li class="previous"><a href="/book/1-27-28-magicl/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-28-00-number-theory/">Next &raquo;</a><li>
</ul>
