<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-08-00-series/">Series, Generators, and Gatherers</a></li>
  <li class="active">Altering Series</li>
</ol>

## Exercise 2.8.9

# Altering Series


Series can write back to what it scanned.  `alter` takes a series that came from a scanner, and a series of new values, and stores each new value where the old one came from: back into the list or the vector.  Scanners that can be altered say so in their documentation; `scan` is one.  `to-alter` makes a series alterable by giving it a function that does the storing, for scanners that can't do it themselves.

This is the first series code with side effects, and it brings back the cautions of Exercise 1.4.18: changing data where it lives changes it for everyone who shares it.

### In the REPL

```lisp
(ql:quickload "series" :silent t)

(load "sisu.lisp")

(in-package :sisu)

(defparameter *prices* (list 10 20 30)
  "Prices on Jubbul, in stellars.")

(let ((prices (scan *prices*)))
  (alter prices (#M* prices (series 2))))

*prices*

(defparameter *stock* (vector 5 0 3)
  "Stock on hand, by item number.")

(let ((stock (scan 'vector *stock*)))
  (alter stock (#Mmax stock (series 1))))

*stock*

(defparameter *shared* *prices*)

(let ((prices (scan *prices*)))
  (alter prices (#M1+ prices)))

*shared*
```

### What You Should See

```lisp
* (ql:quickload "series" :silent t)
("series")

* (load "sisu.lisp")
T

* (in-package :sisu)
#<PACKAGE "SISU">

* (defparameter *prices* (list 10 20 30)
    "Prices on Jubbul, in stellars.")
*PRICES*

* (let ((prices (scan *prices*)))
    (alter prices (#M* prices (series 2))))
NIL

* *prices*
(20 40 60)

* (defparameter *stock* (vector 5 0 3)
    "Stock on hand, by item number.")
*STOCK*

* (let ((stock (scan 'vector *stock*)))
    (alter stock (#Mmax stock (series 1))))
NIL

* *stock*
#(5 1 3)

* (defparameter *shared* *prices*)
*SHARED*

* (let ((prices (scan *prices*)))
    (alter prices (#M1+ prices)))
NIL

* *shared*
(21 41 61)
```

`alter` doubled every price in place, multiplying each by an unbounded series of 2s, since every argument of a mapped function has to be a series, and replaced every stock level below 1 with 1, writing into the list and the vector that were scanned.  `series` with one argument makes that unbounded series, repeating its argument forever; `#M*` and `#Mmax` stop at the shorter of their two series, which is the one that was scanned.  `alter` itself returns `nil`; what matters is what it did.

The last example is the familiar hazard.  `*shared*` is the same list as `*prices*`, not a copy, so altering one alters both, and the prices visible through `*shared*` went up by one too.  It's exactly Exercise 1.4.18 again, and Chapter 2.2's rule about destructive operations applies: only alter data your own code made and nobody else holds.

Everywhere else in this chapter, Series is in the pure frame of Chapter 2.4, making new data from old.  `alter` is the escape hatch to the imperative frame, and it's there because updating a large vector in place is sometimes what a program needs, as Exercise 2.2.19 measured.

<ul class="pager">
  <li class="previous"><a href="/book/2-08-08-unbounded/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-08-10-optimizable/">Next &raquo;</a><li>
</ul>
