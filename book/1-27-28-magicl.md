<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-27-00-logic-and-more-math/">Logic and Advanced Math</a></li>
  <li class="active">Linear Algebra with `magicl`</li>
</ol>

## Extra Credit Exercise 1.27.28

# Linear Algebra with `magicl`

The functions you have written in this chapter are easy to understand, but they weren't designed for speed.  For matrices with thousands of rows, you need a library that has been optimized for it.  Most of them, in any programming language, are built on top of two very fast libraries written in Fortran and C, called *BLAS* and *LAPACK*.

`magicl` is a matrix library for Common Lisp that can use both of them.  It's divided into several systems, and `magicl/core` is the part that is written entirely in Lisp, so you can use it without installing anything else.

### In the REPL

```lisp
(ql:quickload "magicl/core" :silent t)

(defparameter *m* (magicl:from-list '(3d0 2d0 1d0 4d0) '(2 2)))

*m*

(magicl:tref *m* 0 1)

(magicl:transpose *m*)

(magicl:@ *m* (magicl:from-list '(3d0 2d0) '(2 1)))

(magicl:det *m*)

(magicl:eye '(2 2) :type 'double-float)

(handler-case (magicl:inv *m*)
  (error () :not-available))
```

### What You Should See

```lisp
* (ql:quickload "magicl/core" :silent t)
("magicl/core")

* (defparameter *m* (magicl:from-list '(3d0 2d0 1d0 4d0) '(2 2)))
*M*

* *m*
#<MAGICL:MATRIX/DOUBLE-FLOAT (2x2):
   3.000     2.000
   1.000     4.000>

* (magicl:tref *m* 0 1)
2.0d0

* (magicl:transpose *m*)
#<MAGICL:MATRIX/DOUBLE-FLOAT (2x2):
   3.000     1.000
   2.000     4.000>

* (magicl:@ *m* (magicl:from-list '(3d0 2d0) '(2 1)))
#<MAGICL:MATRIX/DOUBLE-FLOAT (2x1):
  13.000
  11.000>

* (magicl:det *m*)
10.0d0

* (magicl:eye '(2 2) :type 'double-float)
#<MAGICL:MATRIX/DOUBLE-FLOAT (2x2):
   1.000     0.000
   0.000     1.000>

* (handler-case (magicl:inv *m*)
    (error () :not-available))
:NOT-AVAILABLE
```

`from-list` takes the elements of the matrix, one row after another, and then its dimensions.  `@` is matrix multiplication, `det` is the determinant, and `eye` makes an identity matrix.  The results are the same as the ones you calculated in Exercises 1.27.17 and 1.27.18, but as floats, because `magicl` is designed for numerical work.

Unlike an ordinary array, a matrix in `magicl` holds elements of a single type, and is printed with its type and dimensions.  You can read one of its elements with `tref`, which works like `aref`.

The last example shows the limit of `magicl/core`.  It has no function of its own for calculating an inverse, or for solving a system of equations, and signals an error unless you have installed LAPACK, and loaded the system `magicl/ext-lapack` along with it.  We will be doing that in Chapter 3.13, where the matrices are large enough to need it.

<ul class="pager">
  <li class="previous"><a href="/book/1-27-27-dual-numbers/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-27-29-real-numbers/">Next &raquo;</a><li>
</ul>
