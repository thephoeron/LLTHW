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
(defun make-flat-cat-counter (start)
  (let ((cats start))
    (lambda (litter)
      (incf cats litter))))

(defparameter *fuzzy-britches* (make-flat-cat-counter 1))

(funcall *fuzzy-britches* 4)

(funcall *fuzzy-britches* 4)

(defparameter *bright-eyes* (make-flat-cat-counter 1))

(funcall *bright-eyes* 2)

(funcall *fuzzy-britches* 0)
```

### What You Should See

```lisp
* (defun make-flat-cat-counter (start)
    (let ((cats start))
      (lambda (litter)
        (incf cats litter))))
MAKE-FLAT-CAT-COUNTER

* (defparameter *fuzzy-britches* (make-flat-cat-counter 1))
*FUZZY-BRITCHES*

* (funcall *fuzzy-britches* 4)
5

* (funcall *fuzzy-britches* 4)
9

* (defparameter *bright-eyes* (make-flat-cat-counter 1))
*BRIGHT-EYES*

* (funcall *bright-eyes* 2)
3

* (funcall *fuzzy-britches* 0)
9
```

`make-flat-cat-counter` binds `cats` to its starting number and returns a function that adds each litter to `cats`.  The `let` returns at once, but the binding of `cats` lives on inside the closure, so each call to `*fuzzy-britches*` adds to the same count: 1, then 5, then 9.

`*bright-eyes*` came from a separate call to `make-flat-cat-counter`, so it has a binding of its own, and counting its litters leaves Fuzzy Britches's count alone.  No code outside the closures can read or change either count; only by calling a closure can you reach its `cats`.  In fact, the `let` isn't strictly necessary.  A parameter is a binding too, as you learned in Exercise 1.8.8, so the closure could capture `start` directly; the `let` just makes the state easy to see.

<ul class="pager">
  <li class="previous"><a href="/book/1-10-05-higher-order-functions/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-10-07-sharing-state/">Next &raquo;</a><li>
</ul>
