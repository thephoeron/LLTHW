<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-09-00-lambda-lists/">Lambda Lists</a></li>
  <li class="active">FUNCTION and #'</li>
</ol>

## Exercise 1.9.3

# FUNCTION and #'

Because functions and variables live in separate namespaces, as you learned in Exercise 1.8.4, a symbol in an argument position means a variable.  To get hold of a function instead, use the special operator `function`.  Given a symbol, it returns the function the symbol names; given a lambda expression, it returns the function the lambda expression describes.  `function` is used so often that it has a shorthand, `#'`, which the Lisp reader turns into a `function` form, so `#'car` means `(function car)`.

### In the REPL

```lisp
(function car)

#'car

(function (lambda (x) (* x 2)))

(macroexpand-1 '(lambda (x) (* x 2)))

(function if)
```

### What You Should See

```lisp
* (function car)
#<FUNCTION CAR>

* #'car
#<FUNCTION CAR>

* (function (lambda (x) (* x 2)))
#<FUNCTION (LAMBDA (X)) {B800CD910B}>

* (macroexpand-1 '(lambda (x) (* x 2)))
#'(LAMBDA (X) (* X 2))
T

* (function if)
;; Error (UNDEFINED-FUNCTION): The function COMMON-LISP:IF is undefined.
```

`(function car)` and `#'car` return the same function object, the built-in function `car`.  `(function (lambda ...))` makes an anonymous function, exactly as a bare lambda expression did in Exercise 1.9.1, and its address will be different for you, as it was there.  That's because `lambda` is also a macro: where a lambda expression appears as a value, it expands into a `function` form, as `macroexpand-1` shows---SBCL even prints the expansion with the `#'` shorthand.  So the `(lambda ...)` you typed in Exercise 1.9.1 was really `#'(lambda ...)` all along.  You'll learn how macros work in Chapter 1.11.

`if` isn't a function at all but a special operator, so there's no function for `function` to return.  The Standard says it is an error to use `function` on the name of a special operator or a macro, and SBCL signals an `undefined-function` error.  Exercise 1.13.4 comes back to `function` and `#'`, alongside the separate namespaces they rely on.

<ul class="pager">
  <li class="previous"><a href="/book/1-09-02-lambda-forms/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-09-04-function-designators/">Next &raquo;</a><li>
</ul>
