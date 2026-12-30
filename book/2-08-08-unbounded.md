<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-08-00-series/">Series, Generators, and Gatherers</a></li>
  <li class="active">Unbounded Series</li>
</ol>

## Exercise 2.8.8

# Unbounded Series


`scan-range` with no upper bound, and `scan-fn`, which makes a series by applying a function over and over to a starting value, both make series with no end.  That's safe, because a series computes its elements only when a collector asks for them, and a series expression with a transducer that stops, like `subseries`, `until-if` or `choose` followed by a truncating collector, asks for only as many as it needs.

Collecting an unbounded series directly is the one mistake you can't recover from at the REPL without interrupting it: `(collect (scan-range :from 0))` never returns, because the collector keeps asking, and the scanner keeps answering.  It isn't run here, for the same reason.

### In the REPL

```lisp
(ql:quickload "series" :silent t)

(load "sisu.lisp")

(in-package :sisu)

(collect (subseries (scan-range :from 1 :by 2) 0 5))

(collect (subseries (scan-fn 'integer (lambda () 1) (lambda (n) (* 2 n))) 0 10))

(collect (until-if (lambda (n) (> n 100))
                   (scan-fn 'integer (lambda () 1) (lambda (n) (* 3 n)))))

(collect-first (choose-if (lambda (n) (zerop (mod n 7)))
                          (scan-range :from 100)))

(collect (subseries (scan-fn '(values integer integer)
                             (lambda () (values 0 1))
                             (lambda (a b) (values b (+ a b))))
                    0 10))
```

### What You Should See

```lisp
* (ql:quickload "series" :silent t)
("series")

* (load "sisu.lisp")
T

* (in-package :sisu)
#<PACKAGE "SISU">

* (collect (subseries (scan-range :from 1 :by 2) 0 5))
(1 3 5 7 9)

* (collect (subseries (scan-fn 'integer (lambda () 1) (lambda (n) (* 2 n))) 0 10))
(1 2 4 8 16 32 64 128 256 512)

* (collect (until-if (lambda (n) (> n 100))
                     (scan-fn 'integer (lambda () 1) (lambda (n) (* 3 n)))))
(1 3 9 27 81)

* (collect-first (choose-if (lambda (n) (zerop (mod n 7)))
                            (scan-range :from 100)))
105

* (collect (subseries (scan-fn '(values integer integer)
                               (lambda () (values 0 1))
                               (lambda (a b) (values b (+ a b))))
                      0 10))
(0 1 1 2 3 5 8 13 21 34)
```

`scan-range` from 1 by 2 is the odd numbers, and the first five are collected.  `scan-fn` takes the type of its elements, a function that returns the first one, and a function that makes the next from the last, so doubling from 1 gives the powers of two.  `until-if` stops the powers of three before the first one above 100.

`collect-first` on `choose-if` finds the first multiple of 7 from 100 up, and stops as soon as it has one, which is why an unbounded series is safe there.  It's the same search as the `loop` with `thereis` in Exercise 2.3.7.

The last form gives `scan-fn` two values of state, the Fibonacci pair from Exercise 2.4.13, and its result is the series of the first values.  These are the lazy streams of Chapter 2.4 again, but compiled: the whole expression becomes a loop that stops when the collector does, with no closures and no promises.

<ul class="pager">
  <li class="previous"><a href="/book/2-08-07-choosing/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-08-09-altering/">Next &raquo;</a><li>
</ul>
