<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/2-0-0-overview/">Part Two: The Suffusion of Blue</a></li>
  <li><a href="/book/2-07-00-metaprogramming/">Metaprogramming</a></li>
  <li class="active">Functions, Macros, Inline Functions and Compiler Macros</li>
</ol>

## Exercise 2.7.10

# Functions, Macros, Inline Functions and Compiler Macros


There are four ways to give a name to a piece of computation, and they trade flexibility for speed in different ways.  An *ordinary function* is the most flexible: it can be passed around, redefined while the program runs, traced and debugged, and every call costs a function call.  An *inline function*, declared with `(declaim (inline name))` before its `defun`, lets the compiler copy its body into each caller, which saves the call, but callers compiled before a redefinition keep the old body.  A *macro* rewrites its calls into other code, which is the only way to control evaluation, as `when` and `with-open-file` must, but it isn't a function, so it can't be passed to `mapcar`.  A *compiler macro* adds a rewrite to an ordinary function, which keeps everything flexible about the function and speeds up the calls it recognizes.

Here's Minerva's conversion from Celsius to Fahrenheit in all four forms.

### In the REPL

```lisp
(defun c-to-f (celsius)
  "Return CELSIUS in degrees Fahrenheit."
  (+ 32 (* 9/5 celsius)))

(declaim (inline c-to-f-inline))

(defun c-to-f-inline (celsius)
  "Return CELSIUS in degrees Fahrenheit.  Inlined into its callers."
  (+ 32 (* 9/5 celsius)))

(defmacro c-to-f-macro (celsius)
  "Expand into code that converts CELSIUS to degrees Fahrenheit."
  `(+ 32 (* 9/5 ,celsius)))

(define-compiler-macro c-to-f (&whole form celsius)
  "Convert a constant CELSIUS at compile time."
  (if (numberp celsius)
      (+ 32 (* 9/5 celsius))
      form))

(list (c-to-f 100) (c-to-f-inline 100) (c-to-f-macro 100))

(mapcar #'c-to-f '(0 37 100))

(mapcar #'c-to-f-inline '(0 37 100))

(mapcar #'c-to-f-macro '(0 37 100))

(defun body-heat ()
  "Return body heat in Fahrenheit, using the inline function."
  (c-to-f-inline 37))

(defun c-to-f-inline (celsius)
  "Return CELSIUS in Fahrenheit, rounded, in a new version."
  (round (+ 32 (* 9/5 celsius))))

(list (body-heat) (c-to-f-inline 37))
```

### What You Should See

```lisp
* (defun c-to-f (celsius)
    "Return CELSIUS in degrees Fahrenheit."
    (+ 32 (* 9/5 celsius)))
C-TO-F

* (declaim (inline c-to-f-inline))
NIL

* (defun c-to-f-inline (celsius)
    "Return CELSIUS in degrees Fahrenheit.  Inlined into its callers."
    (+ 32 (* 9/5 celsius)))
C-TO-F-INLINE

* (defmacro c-to-f-macro (celsius)
    "Expand into code that converts CELSIUS to degrees Fahrenheit."
    `(+ 32 (* 9/5 ,celsius)))
C-TO-F-MACRO

* (define-compiler-macro c-to-f (&whole form celsius)
    "Convert a constant CELSIUS at compile time."
    (if (numberp celsius)
        (+ 32 (* 9/5 celsius))
        form))
C-TO-F

* (list (c-to-f 100) (c-to-f-inline 100) (c-to-f-macro 100))
(212 212 212)

* (mapcar #'c-to-f '(0 37 100))
(32 493/5 212)

* (mapcar #'c-to-f-inline '(0 37 100))
(32 493/5 212)

* (mapcar #'c-to-f-macro '(0 37 100))
;; Error (UNDEFINED-FUNCTION): COMMON-LISP-USER::C-TO-F-MACRO is a macro, not a function.

* (defun body-heat ()
    "Return body heat in Fahrenheit, using the inline function."
    (c-to-f-inline 37))
BODY-HEAT

* (defun c-to-f-inline (celsius)
    "Return CELSIUS in Fahrenheit, rounded, in a new version."
    (round (+ 32 (* 9/5 celsius))))
C-TO-F-INLINE

* (list (body-heat) (c-to-f-inline 37))
(493/5 99)
```

All four convert 100 to 212.  The function and the inline function can be mapped over a list; the macro can't, because it has no function definition, and `#'c-to-f-macro` is an error.

The last form shows the price of inlining.  `body-heat` was compiled with the first version of `c-to-f-inline` copied into it, so after the redefinition it still returns the exact fraction 493/5, while a fresh call to `c-to-f-inline` uses the new, rounding version and returns 99.  Redefining an inline function means recompiling its callers, which is easy to forget in a live image, as Chapter 2.11 discusses.

So the order to try them in is: a function first, always; then an inline declaration, if a profile shows that the call itself is the cost, and the function is small and stable; then a compiler macro, if some calls can be compiled much better than the general case; and a macro only when you need to control evaluation, or to write new syntax, which no function can do.

<ul class="pager">
  <li class="previous"><a href="/book/2-07-09-compiler-macros/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/2-07-11-reader-macros/">Next &raquo;</a><li>
</ul>
