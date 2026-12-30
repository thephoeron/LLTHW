<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-10-00-closures/">Closures</a></li>
  <li class="active">Partial Application</li>
</ol>

## Exercise 1.10.12

# Partial Application

*Partial application* means taking a function of several arguments, fixing some of them, and getting back a function of the rest.  A closure does it in a few lines: capture the function and the fixed arguments, and return a function that takes the remaining arguments and applies the original function to all of them together.  It brings together several things from Chapter 1.9: `&rest`, `apply`, and an anonymous function.

### In the REPL

```lisp
(defun partial (function &rest fixed)
  (lambda (&rest more)
    (apply function (append fixed more))))

(defparameter *double* (partial #'* 2))

(funcall *double* 21)

(funcall (partial #'+ 1 2) 3 4)

(defparameter *trade*
  (partial #'format nil "~A and ~A plan ~A with Mordan."))

(funcall *trade* "Felix" "Phyllis" "a family")
```

### What You Should See

```lisp
* (defun partial (function &rest fixed)
    (lambda (&rest more)
      (apply function (append fixed more))))
PARTIAL

* (defparameter *double* (partial #'* 2))
*DOUBLE*

* (funcall *double* 21)
42

* (funcall (partial #'+ 1 2) 3 4)
10

* (defparameter *trade*
    (partial #'format nil "~A and ~A plan ~A with Mordan."))
*TRADE*

* (funcall *trade* "Felix" "Phyllis" "a family")
"Felix and Phyllis plan a family with Mordan."
```

`partial` captures `function` and the list of `fixed` arguments, and returns a closure that appends the arguments it's called with to the fixed ones and applies the function to them all.  `(partial #'* 2)` is a doubling function, and `(partial #'+ 1 2)`, called with 3 and 4, adds all four.  Any function will do, even `format`: `*trade*` has its destination and its control string fixed, and needs only the twins' names and their cargo.

Partial application is often confused with *currying*, which turns a function of several arguments into a chain of functions of one argument each, whereas partial application fixes any number of arguments at once.  The popular Alexandria library, which you'll meet in Chapter 1.26, provides partial application as `curry`---despite its name---and `rcurry`, which fixes the arguments at the end instead.  Now you know there's no magic in either.

<ul class="pager">
  <li class="previous"><a href="/book/1-10-11-closures-objects/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-10-13-continuation-passing-style/">Next &raquo;</a><li>
</ul>
