<ol class="breadcrumb">
  <li><a href="/">Home</a></li>
  <li><a href="/book/">Book</a></li>
  <li><a href="/book/1-0-0-overview/">Part One: Grokking Lisp</a></li>
  <li><a href="/book/1-13-00-namespaces/">Namespaces, Symbols, Packages, and Systems</a></li>
  <li class="active">Packages</li>
</ol>

## Exercise 1.13.6

# Packages

A *package* is a namespace for symbols.  Packages let you give your code an interface under a name of its own, and keep its symbols apart from those of the Common Lisp language and of other libraries, so that two libraries can use the same names without colliding.

`defpackage` defines a package, and `in-package` makes it the current package, so that the reader puts the symbols you type into it.  The package you start in at the REPL is `COMMON-LISP-USER`.

### In the REPL

```lisp
(defpackage :lowell-academy)

(package-use-list :lowell-academy)

(in-package :lowell-academy)

(cl:defparameter *hello-world*
  (cl:format cl:nil "Hello ~A!" 'jim))

(cl:export '*hello-world*)

(format nil "Hello ~A!" 'jim)

(cl:in-package :cl-user)

lowell-academy:*hello-world*
```

### What You Should See

```lisp
* (defpackage :lowell-academy)
#<PACKAGE "LOWELL-ACADEMY">

* (package-use-list :lowell-academy)
NIL

* (in-package :lowell-academy)
#<COMMON-LISP:PACKAGE "LOWELL-ACADEMY">

* (cl:defparameter *hello-world*
    (cl:format cl:nil "Hello ~A!" 'jim))
*HELLO-WORLD*

* (cl:export '*hello-world*)
COMMON-LISP:T

* (format nil "Hello ~A!" 'jim)
; in: FORMAT NIL
;     (LOWELL-ACADEMY::FORMAT LOWELL-ACADEMY::NIL "Hello ~A!" 'LOWELL-ACADEMY::JIM)
; 
; caught COMMON-LISP:WARNING:
;   undefined variable: LOWELL-ACADEMY::NIL
; 
; compilation unit finished
;   Undefined function:
;     FORMAT
;   Undefined variable:
;     NIL
;   caught 1 WARNING condition
;; Error (UNBOUND-VARIABLE): The variable NIL is unbound.

* (cl:in-package :cl-user)
#<PACKAGE "COMMON-LISP-USER">

* lowell-academy:*hello-world*
"Hello JIM!"
```

`package-use-list` shows the packages whose exported symbols a package can use without a prefix.  In SBCL, a package defined without a `:use` option uses no packages at all, so not even the Common Lisp language is available in `LOWELL-ACADEMY` without the `cl:` prefix.  The Standard leaves this default to the implementation, which is why you should always say which packages you want, as you'll see in Exercise 1.13.9.  Did you notice that the printer started adding `COMMON-LISP:` to things too?  It shows a symbol's package whenever the symbol isn't accessible in the current package.

The `format` form is the counterexample.  Without prefixes, the reader created new symbols `LOWELL-ACADEMY::FORMAT` and even `LOWELL-ACADEMY::NIL`, which have nothing to do with the real `format` and `nil`.  SBCL warns about both while compiling the form, then signals an `UNBOUND-VARIABLE` error for the impostor `nil`.

Back in `COMMON-LISP-USER`, you can get at the exported variable with the package prefix and a single colon.

<ul class="pager">
  <li class="previous"><a href="/book/1-13-05-symbol-names/">&laquo; Previous</a></li>
  <li><a href="/book/">Table of Contents</a></li>
  <li class="next"><a href="/book/1-13-07-nicknames/">Next &raquo;</a><li>
</ul>
