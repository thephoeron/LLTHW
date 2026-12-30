<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-10-00-closures/">Closures</a></li>
  <li class="active">Your First Closure</li>
</ol>

## Exercise 1.10.6

# Your First Closure

A closure is a function that has captured the lexical environment it was created in.  The simplest useful one is a counter: a function that keeps a running total in a variable that nothing else can see.  To make one, write a function that binds a variable with `let` and returns an anonymous function that uses it.  Every call to the outer function makes a fresh binding, and a fresh closure over it.

### In the REPL

```lisp
(defun make-family-counter (start)
  (let ((children start))
    (lambda (births)
      (incf children births))))

(defparameter *hamiltons* (make-family-counter 1))

(funcall *hamiltons* 4)

(funcall *hamiltons* 4)

(defparameter *monroe-alphas* (make-family-counter 1))

(funcall *monroe-alphas* 2)

(funcall *hamiltons* 0)
```

### What You Should See

```lisp
* (defun make-family-counter (start)
    (let ((children start))
      (lambda (births)
        (incf children births))))
MAKE-FAMILY-COUNTER

* (defparameter *hamiltons* (make-family-counter 1))
*HAMILTONS*

* (funcall *hamiltons* 4)
5

* (funcall *hamiltons* 4)
9

* (defparameter *monroe-alphas* (make-family-counter 1))
*MONROE-ALPHAS*

* (funcall *monroe-alphas* 2)
3

* (funcall *hamiltons* 0)
9
```

`make-family-counter` binds `children` to its starting number and returns a function that adds each year's births to `children`.  The `let` returns at once, but the binding of `children` lives on inside the closure, so each call to `*hamiltons*` adds to the same count: 1, then 5, then 9.

`*monroe-alphas*` came from a separate call to `make-family-counter`, so it has a binding of its own, and counting its births leaves the Hamiltons' count alone.  No code outside the closures can read or change either count; only by calling a closure can you reach its `children`.  In fact, the `let` isn't strictly necessary.  A parameter is a binding too, as you learned in Exercise 1.8.8, so the closure could capture `start` directly; the `let` just makes the state easy to see.

<ul class="pager">
  <li class="previous"><a href="/book/1-10-05-higher-order-functions/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-10-07-sharing-state/">Next &raquo;</a><li>
</ul>
