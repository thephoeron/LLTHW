<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-10-00-closures/">Closures</a></li>
  <li class="active">Pure Functions</li>
</ol>

## Exercise 1.10.3

# Pure Functions

A *pure function* depends only on its arguments and does nothing but return a value: given the same arguments, it always returns the same result, and calling it changes nothing else in your program.  Pure functions are the easiest kind to understand and test, because you can reason about each call on its own.  A function that changes something outside itself has a *side effect*, and a function whose result depends on a variable outside itself isn't pure either.

### In the REPL

```lisp
(defun fare (distance)
  (* distance 2))

(fare 10)

(fare 10)

(defparameter *fuel* 100)

(defun burn (distance)
  (decf *fuel* distance))

(burn 10)

(burn 10)

(defparameter *price* 3)

(defun cost (bicycles)
  (* bicycles *price*))

(cost 5)

(setf *price* 4)

(cost 5)
```

### What You Should See

```lisp
* (defun fare (distance)
    (* distance 2))
FARE

* (fare 10)
20

* (fare 10)
20

* (defparameter *fuel* 100)
*FUEL*

* (defun burn (distance)
    (decf *fuel* distance))
BURN

* (burn 10)
90

* (burn 10)
80

* (defparameter *price* 3)
*PRICE*

* (defun cost (bicycles)
    (* bicycles *price*))
COST

* (cost 5)
15

* (setf *price* 4)
4

* (cost 5)
20
```

`fare` is pure: whatever else is going on, `(fare 10)` is 20.  `burn` has a side effect: it changes `*fuel*` each time, so the same call returns 90 the first time and 80 the second.  `cost` changes nothing, but it depends on `*price*`, so when the price changes, the same call returns a different result.

Neither kind of impurity is wrong---a program that never changed anything couldn't do much---but each makes a function harder to reason about, because to know what a call will do, you have to know the state of the program around it.  Keep the distinction in mind: in Exercise 1.10.6, you'll write a function that keeps state of its own, which is impure in a new and much better contained way.

<ul class="pager">
  <li class="previous"><a href="/book/1-10-02-let-star/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-10-04-functions-as-values/">Next &raquo;</a><li>
</ul>
