<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-12-00-namespaces/">Namespaces, Symbols, Packages, and Systems</a></li>
  <li class="active">First-Class Functions</li>
</ol>

## Exercise 1.12.4

# First-Class Functions

Functions in Common Lisp are *first-class* objects: you can pass them to other functions, return them, and store them in variables, like any other value.  But because functions and variables live in separate namespaces, a symbol in an argument position means its *variable* value.  To get the function a symbol names, use the special operator `function`, or its shorthand, the reader macro `#'`.  `(function scale)` and `#'scale` mean exactly the same thing.

Once you have a function object, `funcall` calls it, and functions like `mapcar` call it for you on every element of a list.

### In the REPL

```lisp
(defparameter scale 10)

(defun scale (n)
  (* n 2))

(scale scale)

(function scale)

#'scale

(funcall #'scale 5)

(mapcar #'scale '(1 2 3))

(mapcar scale '(1 2 3))
```

### What You Should See

```lisp
* (defparameter scale 10)
SCALE

* (defun scale (n)
    (* n 2))
SCALE

* (scale scale)
20

* (function scale)
#<FUNCTION SCALE>

* #'scale
#<FUNCTION SCALE>

* (funcall #'scale 5)
10

* (mapcar #'scale '(1 2 3))
(2 4 6)

* (mapcar scale '(1 2 3))
;; Error (TYPE-ERROR): The value 10 is not of type (OR SYMBOL FUNCTION)
```

`scale` is both a variable, whose value is `10`, and a function that doubles its argument, so `(scale scale)` returns `20`.  `(function scale)` and `#'scale` both return the function object itself, which SBCL prints as `#<FUNCTION SCALE>`.  You can call it with `funcall`, or hand it to `mapcar`, which calls it on each element of the list.

The last form is a counterexample.  Without the `#'`, `scale` in the argument position means the variable, so `mapcar` was given the number `10`, which isn't a function, and SBCL signals a `TYPE-ERROR`.

When you pass any argument to a function, Lisp evaluates the argument form and passes the resulting object itself, not a copy of it.  For numbers and characters, the difference rarely matters.  But a function object, a list or a string that you pass to a function is the very same object the caller has, so if the function changes it destructively, the caller sees the change---just as you saw with shared structure in Exercise 1.4.18.

<ul class="pager">
  <li class="previous"><a href="/book/1-12-03-namespaces/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-12-05-symbol-names/">Next &raquo;</a><li>
</ul>
