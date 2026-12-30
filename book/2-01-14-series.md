<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-01-00-programming-paradigms/">Programming Paradigms</a></li>
  <li class="active">Dataflow with Series</li>
</ol>

## Exercise 2.1.14

# Dataflow with Series


A *dataflow* program describes values flowing through a network of operations, rather than a sequence of steps.  Richard Waters' Series library, described in an appendix to *Common Lisp: The Language*, brings that frame to Lisp: you write a computation as operations on whole sequences, called *series*, the way you'd describe it on a whiteboard, and the Series macros turn it into a single loop, with no intermediate lists at all.

Here is the running cost of a list of orders, written as a series expression: scan the orders, map each one to its cost, and collect the running sum.  Series is in Quicklisp.

### In the REPL

```lisp
(ql:quickload "series" :silent t)

(defparameter *orders* '((flour 2 3) (eggs 12 1/2) (milk 1 2)))

(series:collect
  (series:collecting-fn 'integer
                        (lambda () 0)
                        #'+
                        (series:map-fn 'integer
                                       (lambda (order)
                                         (* (second order) (third order)))
                                       (series:scan *orders*))))

(series:collect-sum
  (series:map-fn 'integer
                 (lambda (order) (* (second order) (third order)))
                 (series:scan *orders*)))

(series:collect
  (series:choose-if #'evenp (series:scan-range :from 1 :upto 10)))
```

### What You Should See

```lisp
* (ql:quickload "series" :silent t)
("series")

* (defparameter *orders* '((flour 2 3) (eggs 12 1/2) (milk 1 2)))
*ORDERS*

* (series:collect
    (series:collecting-fn 'integer
                          (lambda () 0)
                          #'+
                          (series:map-fn 'integer
                                         (lambda (order)
                                           (* (second order) (third order)))
                                         (series:scan *orders*))))
(6 12 14)

* (series:collect-sum
    (series:map-fn 'integer
                   (lambda (order) (* (second order) (third order)))
                   (series:scan *orders*)))
14

* (series:collect
    (series:choose-if #'evenp (series:scan-range :from 1 :upto 10)))
(2 4 6 8 10)
```

Each expression reads from the inside out as a flow: `scan` turns a list into a series, `map-fn` transforms each element, and `collecting-fn` keeps a running value, here a running sum, so the first expression gives the total after each order.  `collect-sum` collects just the final total, and the last expression scans the numbers from 1 to 10 and chooses the even ones.  You never wrote a loop, a counter or an accumulator.

What makes Series more than a pretty way to write `mapcar` is what happens to those expressions when they're compiled.  The macros fuse the whole network into one loop that reads each order once, so nothing is built in between: no list of costs, no list of running sums before the last.  That's the property that dataflow languages are built for, and Series gets it with nothing but macros.  Chapter 2.8 covers Series in full, along with Waters' generators and gatherers, and compares them with the transducers you'll find in Clojure.

<ul class="pager">
  <li class="previous"><a href="/book/2-01-13-metaprogramming/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-01-15-concurrency/">Next &raquo;</a><li>
</ul>
