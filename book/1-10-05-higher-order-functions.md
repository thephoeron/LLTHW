<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-10-00-closures/">Closures</a></li>
  <li class="active">Higher-Order Functions</li>
</ol>

## Exercise 1.10.5

# Higher-Order Functions

A function that takes a function as an argument, or returns one as its value, is a *higher-order function*.  You've used several already: `funcall` and `apply`, and `pick-voice` from the last exercise.  Common Lisp includes many more, and this exercise introduces two small but handy ones: `complement`, which takes a predicate and returns a function that gives the opposite answer, and `constantly`, which takes a value and returns a function that ignores its arguments and always returns that value.

### In the REPL

```lisp
(defun twice (function value)
  (funcall function (funcall function value)))

(twice #'1+ 5)

(twice (lambda (cats) (* cats 4)) 2)

(funcall (complement #'zerop) 0)

(funcall (complement #'zerop) 3)

(funcall (constantly "Luna City") 1 2 3)

(twice (constantly "Luna City") "Mars")
```

### What You Should See

```lisp
* (defun twice (function value)
    (funcall function (funcall function value)))
TWICE

* (twice #'1+ 5)
7

* (twice (lambda (cats) (* cats 4)) 2)
32

* (funcall (complement #'zerop) 0)
NIL

* (funcall (complement #'zerop) 3)
T

* (funcall (constantly "Luna City") 1 2 3)
"Luna City"

* (twice (constantly "Luna City") "Mars")
"Luna City"
```

`twice` takes any function of one argument and calls it twice, so `(twice #'1+ 5)` adds 1 twice, and the anonymous function quadruples two flat cats twice, to 32.  `twice` doesn't need to know anything about the function it's given; it only needs to know how to call it.

`(complement #'zerop)` returns a new function that's true whenever `zerop` is false.  `(constantly "Luna City")` returns a function that accepts any arguments at all and always returns `"Luna City"`, which is why `twice` gets the same answer whatever it starts with.  Now think about what `complement` and `constantly` must do to work: each returns a function that remembers something it was given, a predicate or a value.  A function that remembers values from the place where it was created is exactly what you'll write next.

<ul class="pager">
  <li class="previous"><a href="/book/1-10-04-functions-as-values/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-10-06-first-closure/">Next &raquo;</a><li>
</ul>
