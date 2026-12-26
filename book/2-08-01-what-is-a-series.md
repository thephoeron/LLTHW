<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-08-00-series/">Series, Generators, and Gatherers</a></li>
  <li class="active">What Is a Series?</li>
</ol>

## Exercise 2.8.1

# What Is a Series?


A *series* is a sequence of values in order, like a list or a vector, with two differences.  Its elements are computed only when something asks for them, and there may be no end to them.  Richard C. Waters designed Series for Common Lisp in the 1980s, and described it in Appendix A of *Common Lisp the Language*, second edition; it didn't become part of the Standard, but it's still in Quicklisp, and it's the cleanest example in Lisp of a language for data processing that compiles into loops.

This first exercise just meets the data type.  The next one explains the package setup, which Series needs more than most libraries; for now, take `sisu.lisp`, named for Thorby's ship in the epigraph's novel, as given.

Create `sisu.lisp`:

```lisp
;;;; sisu.lisp -- a package for working with Series

(defpackage :sisu
  (:use :common-lisp :series)
  (:shadowing-import-from :series #:let #:let* #:multiple-value-bind #:funcall #:defun)
  (:documentation "Thorby's workspace aboard the Sisu, using Series."))

(series::install :pkg :sisu :shadow nil)
```

### In the REPL

```lisp
(ql:quickload "series" :silent t)

(load "sisu.lisp")

(in-package :sisu)

(scan '(thorby baslim krausa))

#Z(1 2 3)

(collect (scan '(thorby baslim krausa)))

(typep (scan '(1 2 3)) 'series)

(typep '(1 2 3) 'series)

(typep (scan '(1 2 3)) '(series integer))

(collect (subseries (scan-range :from 1) 0 5))
```

### What You Should See

```lisp
* (ql:quickload "series" :silent t)
("series")

* (load "sisu.lisp")
T

* (in-package :sisu)
#<PACKAGE "SISU">

* (scan '(thorby baslim krausa))
#Z(THORBY BASLIM KRAUSA)

* #Z(1 2 3)
#Z(1 2 3)

* (collect (scan '(thorby baslim krausa)))
(THORBY BASLIM KRAUSA)

* (typep (scan '(1 2 3)) 'series)
T

* (typep '(1 2 3) 'series)
NIL

* (typep (scan '(1 2 3)) '(series integer))
T

* (collect (subseries (scan-range :from 1) 0 5))
(1 2 3 4 5)
```

`scan` makes a series from a list, and `collect` turns a series back into a list.  At the REPL, a series prints as `#Z(...)`, the same syntax you can type to write one, and `#Z(1 2 3)` reads as a literal series.

`series` is a type, and only series belong to it: a list isn't a series, even though `scan` can make one from it.  `(series integer)` is a type specifier with an element type, like the compound specifiers of Chapter 2.6, and Series uses it in declarations to compile better code.

The last form is the second difference.  `(scan-range :from 1)` is the series of all the integers from 1 up, with no end, and `subseries` takes five of them.  Nothing tried to compute the rest, because a series computes its elements only when a collector asks for them, as the streams of Exercise 2.4.13 did.

The point of all this isn't the data type, though.  It's what Series does when a whole expression of series functions is compiled, which is to turn it into one loop with no series in it at all, and that starts to show from Exercise 2.8.10.

<ul class="pager">
  <li class="previous"><a href="/book/2-08-00-series/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-08-02-loading/">Next &raquo;</a><li>
</ul>
